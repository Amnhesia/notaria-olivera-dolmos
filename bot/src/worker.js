// Servidor del bot de WhatsApp de la notaría (Cloudflare Workers).
//
// WhatsApp avisa aquí cada vez que llega un mensaje al número de la notaría; el servidor le pregunta
// al "cerebro" (cerebro.js, compilado desde lib/bot_whatsapp.dart) qué contestar y envía la respuesta.
//
// Privacidad: no guarda ni registra mensajes, nombres ni números de teléfono. Lo único que recuerda
// de cada chat (si una persona lo está atendiendo, el último trámite consultado) se guarda bajo una
// clave que no permite saber de quién es, y se borra solo a los 7 días.
//
// Inteligencia artificial (opcional): con la clave GEMINI_API_KEY usa Gemini, de Google; con
// ANTHROPIC_API_KEY, Claude, de Anthropic. Cuando el bot no entiende una pregunta concreta, se la pasa
// a la IA junto con la información pública de la notaría. La IA solo recibe el texto de esa pregunta
// (nunca el número ni el nombre) y responde únicamente si esa información alcanza; si no, el bot
// sigue como siempre y contesta una persona.
import Anthropic from '@anthropic-ai/sdk';
import './cerebro.js';

const TEXTO = { 'content-type': 'text/plain; charset=utf-8' };
const DIAS_MEMORIA = 7;

/** Un aviso más viejo que esto es un reintento atrasado: no se contesta a destiempo. */
const MAX_ATRASO = 10 * 60;

const CLAVES = ['WHATSAPP_TOKEN', 'WHATSAPP_APP_SECRET', 'WHATSAPP_VERIFY_TOKEN', 'WHATSAPP_PHONE_ID'];

/** Instrucciones e información de la notaría para la IA. Se arman una sola vez, al arrancar. */
const IA = JSON.parse(globalThis.notariaBotIA());

/** Modelo de cada proveedor si no se elige otro (MODELO_GEMINI, MODELO_CLAUDE). */
const MODELOS = { gemini: 'gemini-3.5-flash-lite', claude: 'claude-opus-5-5' };
const NOMBRES = { gemini: 'Gemini', claude: 'Claude' };

/** Versión de la API de Gemini con la que se probó el formato de pedidos y respuestas (diciembre de 2026). */
const GEMINI_REVISION = '2026-05-20';

/** Modelos a los que se les puede pedir que, si rechazan una consulta, la reintente otro modelo. */
const CON_RESPALDO = new Set(['claude-opus-5-5', 'claude-opus-5', 'claude-fable-5-2', 'claude-fable-5-1', 'claude-sonnet-5-5']);

/** Respuestas con IA por día en todo el número, como tope de gasto (se cambia con IA_MAX_DIA). */
const IA_MAX_DIA = 150;

/** Mensajes que el bot acaba de enviar, para no confundirlos con los de una persona de la notaría. */
const enviados = new Set();

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (url.pathname === '/') return new Response(resumen(env), { headers: TEXTO });
    if (url.pathname !== '/webhook') return new Response('No encontrado\n', { status: 404, headers: TEXTO });

    // WhatsApp comprueba que el servidor es nuestro (se hace una sola vez, al conectar).
    if (request.method === 'GET') {
      const q = url.searchParams;
      const ok = q.get('hub.mode') === 'subscribe' && env.WHATSAPP_VERIFY_TOKEN && (await iguales(q.get('hub.verify_token') ?? '', env.WHATSAPP_VERIFY_TOKEN));
      return ok ? new Response(q.get('hub.challenge') ?? '', { headers: TEXTO }) : new Response('Clave de verificación incorrecta\n', { status: 403, headers: TEXTO });
    }
    if (request.method !== 'POST') return new Response('Método no permitido\n', { status: 405, headers: TEXTO });

    // Solo se aceptan avisos firmados por Meta con la clave secreta de la aplicación.
    const bytes = await request.arrayBuffer();
    if (!(await firmaValida(bytes, request.headers.get('x-hub-signature-256'), env.WHATSAPP_APP_SECRET))) {
      return new Response('Firma no válida\n', { status: 401, headers: TEXTO });
    }
    let aviso;
    try {
      aviso = JSON.parse(new TextDecoder().decode(bytes));
    } catch {
      return new Response('Aviso ilegible\n', { status: 400, headers: TEXTO });
    }
    // Se contesta "recibido" de inmediato y se atiende después, para que WhatsApp no reintente.
    ctx.waitUntil(procesar(aviso, env).catch((e) => console.log(`error: ${e?.name ?? 'desconocido'}`)));
    return new Response('ok\n', { headers: TEXTO });
  },
};

function resumen(env) {
  const faltan = CLAVES.filter((c) => !env[c]);
  return [
    'Bot de WhatsApp de la notaría: en línea.',
    faltan.length ? `Faltan claves: ${faltan.join(', ')}.` : 'Claves: completas.',
    `Memoria de conversaciones: ${env.ESTADO ? 'sí' : 'no'}.`,
    `Inteligencia artificial: ${iaActiva(env) ? `activa (${NOMBRES[proveedorIA(env)]}, ${modeloIA(env)})` : 'apagada'}.`,
    `Modo: ${env.MODO === 'solo-bot' ? 'número solo del bot' : 'número compartido con el personal'}.`,
    `Estado: ${env.BOT_ACTIVO === 'no' ? 'en pausa' : 'activo'}.`,
    '',
  ].join('\n');
}

/** Recorre un aviso de WhatsApp. Devuelve qué hizo con cada mensaje (sin datos de las personas). */
export async function procesar(aviso, env, ahora = Math.floor(Date.now() / 1000)) {
  const hechos = [];
  if (aviso?.object !== 'whatsapp_business_account' || env.BOT_ACTIVO === 'no') return hechos;
  for (const entrada of aviso.entry ?? []) {
    for (const cambio of entrada.changes ?? []) {
      const v = cambio.value ?? {};
      if (env.WHATSAPP_PHONE_ID && v.metadata?.phone_number_id !== env.WHATSAPP_PHONE_ID) continue;
      if (cambio.field === 'smb_message_echoes') {
        // Alguien de la notaría escribió desde la app WhatsApp Business.
        for (const eco of v.message_echoes ?? []) {
          const chat = eco.to_user_id ?? eco.to;
          if (!chat || enviados.has(eco.id)) continue;
          hechos.push(await atender({ tipo: 'eco', texto: '' }, chat, null, env, ahora));
        }
      } else if (cambio.field === 'messages') {
        for (const m of v.messages ?? []) {
          const entra = leer(m);
          const chat = m.from_user_id ?? m.from;
          if (!entra || !chat || m.group_id) continue;
          if (ahora - (Number(m.timestamp) || ahora) > MAX_ATRASO) {
            hechos.push('atrasado');
            continue;
          }
          const destino = m.from ? { to: m.from } : { recipient: m.from_user_id };
          hechos.push(await atender(entra, chat, destino, env, ahora));
        }
      }
    }
  }
  if (hechos.length) console.log(`atendidos: ${hechos.join(', ')}`);
  return hechos;
}

/** Del mensaje de WhatsApp, lo único que necesita el cerebro: qué tipo de mensaje es y su texto. */
function leer(m) {
  switch (m.type) {
    case 'text':
      return { tipo: 'texto', texto: String(m.text?.body ?? '').slice(0, 2000) };
    case 'interactive':
      return { tipo: 'opcion', texto: String(m.interactive?.list_reply?.id ?? m.interactive?.button_reply?.id ?? '') };
    case 'button':
      return { tipo: 'texto', texto: String(m.button?.text ?? '').slice(0, 2000) };
    case 'audio':
      return { tipo: 'audio', texto: '' };
    case 'image':
    case 'document':
    case 'video':
      return { tipo: 'archivo', texto: '' };
    default:
      return null; // Reacciones, stickers, ubicaciones, contactos, avisos del sistema: no se contestan.
  }
}

async function atender(entra, chat, destino, env, ahora) {
  const clave = env.ESTADO ? await claveDe(chat, env) : null;
  let estado = null;
  if (clave) {
    try {
      estado = await env.ESTADO.get(clave, 'json');
    } catch {
      estado = null;
    }
  }
  const compartido = env.MODO !== 'solo-bot';
  let s = JSON.parse(
    globalThis.notariaBotAtender(
      JSON.stringify({ ...entra, ahora, memoria: clave !== null, estado, compartido, conIA: iaActiva(env) && !!destino }),
    ),
  );
  // El bot no entendió una pregunta: se consulta a la IA. Si no responde, vale la respuesta normal.
  if (s.ia && destino) {
    const r = await preguntarIA(s.ia.consulta, env, ahora);
    if (r?.responder) {
      const conIA = JSON.parse(
        globalThis.notariaBotRespuestaIA(JSON.stringify({ respuesta: r.respuesta, tramite: r.tramite, estado: s.ia.estado, compartido })),
      );
      if (conIA.mensajes) s = conIA;
    }
    if (s.motivo !== 'ia') s.motivo += r ? '(ia: no)' : '(ia: sin respuesta)';
  }
  if (s.estado && clave) {
    try {
      await env.ESTADO.put(clave, JSON.stringify(s.estado), { expirationTtl: DIAS_MEMORIA * 86400 });
    } catch {
      // Si no se puede guardar (por ejemplo, se agotó el cupo gratuito del día), el bot sigue respondiendo.
    }
  }
  let motivo = s.motivo;
  if (destino) {
    for (const mensaje of s.mensajes) {
      if (!(await enviar(mensaje, destino, env))) motivo += '(no enviado)';
    }
  }
  return motivo;
}

/** Envía un mensaje. Si WhatsApp rechaza el menú, lo envía como texto. */
async function enviar(mensaje, destino, env) {
  const { respaldo, ...contenido } = mensaje;
  const base = { messaging_product: 'whatsapp', recipient_type: 'individual', ...destino };
  let r = await llamar(env, { ...base, ...contenido });
  if (!r.ok && respaldo && r.status >= 400 && r.status < 500) {
    r = await llamar(env, { ...base, type: 'text', text: { preview_url: false, body: respaldo } });
  }
  return r.ok;
}

async function llamar(env, cuerpo) {
  const url = `${env.GRAPH_URL || 'https://graph.facebook.com'}/${env.GRAPH_VERSION || 'v26.0'}/${env.WHATSAPP_PHONE_ID}/messages`;
  try {
    const r = await fetch(url, {
      method: 'POST',
      headers: { authorization: `Bearer ${env.WHATSAPP_TOKEN}`, 'content-type': 'application/json' },
      body: JSON.stringify(cuerpo),
    });
    const j = await r.json().catch(() => null);
    if (r.ok) {
      const id = j?.messages?.[0]?.id;
      if (id) {
        enviados.add(id);
        if (enviados.size > 500) enviados.delete(enviados.values().next().value);
      }
    } else {
      // Solo el código del error: nunca el mensaje ni el número.
      console.log(`WhatsApp rechazó un envío: ${r.status} código ${j?.error?.code ?? '?'}`);
    }
    return { ok: r.ok, status: r.status };
  } catch {
    console.log('WhatsApp no respondió al envío');
    return { ok: false, status: 0 };
  }
}

// ───────────────────────────── Inteligencia artificial ─────────────────────────────

/** Qué IA se usa: la elegida en PROVEEDOR_IA si tiene su clave; si no, Gemini o Claude, según la clave que haya. */
function proveedorIA(env) {
  if (env.IA_ACTIVA === 'no' || !env.ESTADO) return null;
  const hay = { gemini: Boolean(env.GEMINI_API_KEY), claude: Boolean(env.ANTHROPIC_API_KEY) };
  if (hay[env.PROVEEDOR_IA]) return env.PROVEEDOR_IA;
  return hay.gemini ? 'gemini' : hay.claude ? 'claude' : null;
}

const iaActiva = (env) => proveedorIA(env) !== null;

function modeloIA(env) {
  const p = proveedorIA(env);
  return (p === 'gemini' ? env.MODELO_GEMINI : env.MODELO_CLAUDE) || MODELOS[p];
}

/** "2026-12-17" en hora de Perú: la clave del contador diario. */
const diaPeru = (ahora) => new Date((ahora - 5 * 3600) * 1000).toISOString().slice(0, 10);

/**
 * Le pasa la consulta a la IA. Devuelve `{responder, respuesta, tramite}`, o `null` si no hubo
 * respuesta (tope diario, error, rechazo o respuesta mal formada).
 */
export async function preguntarIA(consulta, env, ahora = Math.floor(Date.now() / 1000)) {
  const proveedor = proveedorIA(env);
  if (!proveedor) return null;
  const contador = `ia:dia:${diaPeru(ahora)}`;
  const tope = Number(env.IA_MAX_DIA) || IA_MAX_DIA;
  let usadas = 0;
  try {
    usadas = Number(await env.ESTADO.get(contador)) || 0;
  } catch {
    usadas = 0;
  }
  if (usadas >= tope) {
    console.log('ia: tope diario alcanzado');
    return null;
  }
  try {
    await env.ESTADO.put(contador, String(usadas + 1), { expirationTtl: 3 * 86400 });
  } catch {
    // Sin contador no se arriesga a pasar el tope.
    return null;
  }

  const texto = proveedor === 'gemini' ? await consultarGemini(consulta, env) : await consultarClaude(consulta, env);
  if (texto === null) return null;
  let j;
  try {
    j = JSON.parse(texto);
  } catch {
    return null;
  }
  if (typeof j?.responder !== 'boolean' || typeof j.respuesta !== 'string' || typeof j.tramite !== 'string') return null;
  return { responder: j.responder && j.respuesta.trim() !== '', respuesta: j.respuesta, tramite: j.tramite };
}

/** Claude, de Anthropic. Devuelve el texto de la respuesta (un JSON), o `null`. */
async function consultarClaude(consulta, env) {
  const modelo = env.MODELO_CLAUDE || MODELOS.claude;
  const cliente = new Anthropic({
    apiKey: env.ANTHROPIC_API_KEY,
    baseURL: env.ANTHROPIC_URL || 'https://api.anthropic.com',
    maxRetries: 1,
    timeout: 25_000,
    fetch: (...a) => fetch(...a),
  });
  const pedido = {
    model: modelo,
    max_tokens: 8000,
    // Las instrucciones son siempre las mismas: se guardan en caché una hora y cada consulta cuesta menos.
    system: [{ type: 'text', text: IA.instrucciones, cache_control: { type: 'ephemeral', ttl: '1h' } }],
    messages: [{ role: 'user', content: consulta }],
    output_config: { effort: env.IA_ESFUERZO || 'medium', format: { type: 'json_schema', schema: IA.esquema } },
  };
  if (CON_RESPALDO.has(modelo)) {
    // Si el modelo rechaza la consulta por sus filtros de seguridad, la reintenta el modelo que Anthropic recomienda.
    pedido.betas = ['server-side-fallback-2026-07-01'];
    pedido.fallbacks = 'default';
  }

  let r;
  try {
    r = await cliente.beta.messages.create(pedido);
  } catch (e) {
    if (e instanceof Anthropic.RateLimitError) console.log('ia: límite de uso de Anthropic (429)');
    else if (e instanceof Anthropic.AuthenticationError) console.log('ia: clave de Anthropic no válida (401)');
    else if (e instanceof Anthropic.APIError) console.log(`ia: error de Anthropic ${e.status ?? '(sin conexión)'}`);
    else console.log(`ia: error ${e?.name ?? 'desconocido'}`);
    return null;
  }

  const u = r.usage ?? {};
  console.log(
    `ia: ${r.stop_reason} · entrada ${u.input_tokens ?? 0}, caché leída ${u.cache_read_input_tokens ?? 0}, ` +
      `caché escrita ${u.cache_creation_input_tokens ?? 0}, salida ${u.output_tokens ?? 0}`,
  );
  if (r.stop_reason !== 'end_turn') return null; // rechazo ("refusal"), respuesta cortada, etc.
  return r.content
    .filter((b) => b.type === 'text')
    .map((b) => b.text)
    .join('');
}

/** Qué significa cada error de Gemini, para el registro (sin textos de la consulta). */
const ERRORES_GEMINI = {
  400: 'pedido no válido',
  401: 'clave no válida',
  402: 'sin saldo: cargue crédito en Google AI Studio',
  403: 'clave sin permiso para la API de Gemini',
  404: 'modelo no encontrado',
  429: 'límite de uso de Google',
};

/** Gemini, de Google (API "Interactions"). Devuelve el texto de la respuesta (un JSON), o `null`. */
async function consultarGemini(consulta, env) {
  const pedido = {
    model: env.MODELO_GEMINI || MODELOS.gemini,
    system_instruction: IA.instrucciones,
    input: consulta,
    response_format: { type: 'text', mime_type: 'application/json', schema: IA.esquema },
    generation_config: { thinking_level: env.IA_PENSAMIENTO || 'medium', max_output_tokens: 8000 },
    // Que Google no guarde la conversación (si no se pide, la guarda hasta 55 días).
    store: false,
  };
  const url = `${env.GEMINI_URL || 'https://generativelanguage.googleapis.com'}/v1beta/interactions`;
  for (let intento = 1; ; intento++) {
    let r, j;
    try {
      r = await fetch(url, {
        method: 'POST',
        headers: { 'x-goog-api-key': env.GEMINI_API_KEY, 'content-type': 'application/json', 'api-revision': GEMINI_REVISION },
        body: JSON.stringify(pedido),
        signal: AbortSignal.timeout(25_000),
      });
      j = await r.json().catch(() => null);
    } catch (e) {
      console.log(`ia: Gemini no respondió (${e?.name ?? 'error'})`);
      return null;
    }
    if (!r.ok) {
      // Un reintento si Google está saturado; nunca se registra el detalle (podría citar la consulta).
      if ((r.status === 429 || r.status >= 500) && intento === 1) {
        await new Promise((listo) => setTimeout(listo, 1500));
        continue;
      }
      const que = ERRORES_GEMINI[r.status] ?? 'error del servicio';
      console.log(`ia: Gemini ${[r.status, j?.error?.status].filter(Boolean).join(' ')} (${que})`);
      return null;
    }
    const u = j?.usage ?? {};
    console.log(
      `ia: ${j?.status ?? '?'} · entrada ${u.total_input_tokens ?? 0}, caché leída ${u.total_cached_tokens ?? 0}, ` +
        `razonamiento ${u.total_thought_tokens ?? 0}, salida ${u.total_output_tokens ?? 0}`,
    );
    if (j?.status !== 'completed') return null; // cortada ("incomplete"), fallida, etc.
    const texto = (j.steps ?? [])
      .filter((p) => p?.type === 'model_output')
      .flatMap((p) => p.content ?? [])
      .filter((c) => c?.type === 'text' && typeof c.text === 'string')
      .map((c) => c.text)
      .join('');
    return texto || (typeof j.output_text === 'string' ? j.output_text : null);
  }
}

// ───────────────────────────── Firmas y claves ─────────────────────────────

const codificar = (s) => new TextEncoder().encode(s);

async function hmac(secreto, datos) {
  const k = await crypto.subtle.importKey('raw', codificar(secreto), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return new Uint8Array(await crypto.subtle.sign('HMAC', k, datos));
}

const hex = (bytes) => [...bytes].map((b) => b.toString(16).padStart(2, '0')).join('');

/** Compara dos textos sin revelar, por el tiempo que tarda, en qué letra difieren. */
async function iguales(a, b) {
  const [x, y] = await Promise.all([hmac('comparar', codificar(a)), hmac('comparar', codificar(b))]);
  let dif = 0;
  for (let i = 0; i < x.length; i++) dif |= x[i] ^ y[i];
  return dif === 0;
}

/** La firma `X-Hub-Signature-256: sha256=…` que Meta calcula con la clave secreta de la aplicación. */
export async function firmaValida(bytes, cabecera, secreto) {
  if (!secreto || !cabecera?.startsWith('sha256=')) return false;
  return iguales(cabecera.slice(7).toLowerCase(), hex(await hmac(secreto, bytes)));
}

/** Clave con la que se recuerda un chat: no permite saber el número ni el usuario. */
async function claveDe(chat, env) {
  return `chat:${hex(await hmac(env.WHATSAPP_APP_SECRET || 'sin-clave', codificar(`chat:${chat}`))).slice(0, 40)}`;
}

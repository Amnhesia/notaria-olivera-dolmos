// Servidor del bot de WhatsApp de la notaría (Cloudflare Workers).
//
// WhatsApp avisa aquí cada vez que llega un mensaje al número de la notaría; el servidor le pregunta
// al "cerebro" (cerebro.js, compilado desde lib/bot_whatsapp.dart) qué contestar y envía la respuesta.
//
// Privacidad: no guarda ni registra mensajes, nombres ni números de teléfono. Lo único que recuerda
// de cada chat (si una persona lo está atendiendo, el último trámite consultado) se guarda bajo una
// clave que no permite saber de quién es, y se borra solo a los 7 días.
import './cerebro.js';

const TEXTO = { 'content-type': 'text/plain; charset=utf-8' };
const DIAS_MEMORIA = 7;

/** Un aviso más viejo que esto es un reintento atrasado: no se contesta a destiempo. */
const MAX_ATRASO = 10 * 60;

const CLAVES = ['WHATSAPP_TOKEN', 'WHATSAPP_APP_SECRET', 'WHATSAPP_VERIFY_TOKEN', 'WHATSAPP_PHONE_ID'];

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
  const s = JSON.parse(
    globalThis.notariaBotAtender(
      JSON.stringify({ ...entra, ahora, memoria: clave !== null, estado, compartido: env.MODO !== 'solo-bot' }),
    ),
  );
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

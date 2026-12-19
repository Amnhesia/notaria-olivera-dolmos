// Pruebas del servidor del bot, sin WhatsApp ni internet:  node --test bot/pruebas/*.test.mjs
// (antes hay que compilar el cerebro:  bash bot/compilar.sh)
import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import { beforeEach, test } from 'node:test';

globalThis.self = globalThis;
const { default: servidor } = await import('../src/worker.js');

const SECRETO = 'secreto-de-prueba';
const TELEFONO = '51900111222';
const USUARIO = 'PE.13491208655302741918';
const NUMERO_BOT = '100200300';

/** Lo que el bot "envió" a WhatsApp, y lo que escribió en el registro. */
let envios, registro, rechazarMenus;

/** Lo que se le pidió a la IA y lo que esta "responde" en las pruebas. */
let pedidosIA, respuestaIA;

function claude(contenido, { stop = 'end_turn' } = {}) {
  return {
    id: 'msg_prueba',
    type: 'message',
    role: 'assistant',
    model: 'claude-opus-5-5',
    content: stop === 'refusal' ? [] : [{ type: 'text', text: typeof contenido === 'string' ? contenido : JSON.stringify(contenido) }],
    stop_reason: stop,
    stop_details: null,
    usage: { input_tokens: 120, output_tokens: 300, cache_read_input_tokens: 24000, cache_creation_input_tokens: 0 },
  };
}
/** Respuesta de Gemini (API Interactions) como la documenta Google. */
function gemini(contenido, { estado = 'completed', pasos } = {}) {
  const texto = typeof contenido === 'string' ? contenido : JSON.stringify(contenido);
  return {
    id: 'v1_prueba',
    object: 'interaction',
    status: estado,
    model: 'gemini-3.8-flash',
    created: '2026-12-18T15:01:45Z',
    updated: '2026-12-18T15:01:46Z',
    steps: pasos ?? [
      { type: 'thought', summary: [] },
      { type: 'model_output', content: [{ type: 'text', text: texto }] },
    ],
    usage: { total_input_tokens: 24120, total_cached_tokens: 23900, total_thought_tokens: 210, total_output_tokens: 140, total_tokens: 24470 },
  };
}
const registroReal = console.log;

function memoria() {
  const datos = new Map();
  return {
    datos,
    get: async (k) => (datos.has(k) ? JSON.parse(datos.get(k).valor) : null),
    put: async (k, valor, opciones) => void datos.set(k, { valor, opciones }),
  };
}

function entorno(extra = {}) {
  return {
    WHATSAPP_TOKEN: 'token-de-prueba',
    WHATSAPP_APP_SECRET: SECRETO,
    WHATSAPP_VERIFY_TOKEN: 'frase-de-prueba',
    WHATSAPP_PHONE_ID: NUMERO_BOT,
    ESTADO: memoria(),
    ...extra,
  };
}

beforeEach(() => {
  envios = [];
  registro = [];
  rechazarMenus = false;
  pedidosIA = [];
  respuestaIA = { status: 200, cuerpo: claude({ responder: false, respuesta: '', tramite: '' }) };
  console.log = (...a) => registro.push(a.join(' '));
  globalThis.fetch = async (url, opciones) => {
    if (String(url).startsWith('https://ia.prueba/')) {
      const h = new Headers(opciones.headers);
      pedidosIA.push({ url: String(url), cabeceras: h, cuerpo: JSON.parse(opciones.body) });
      return new Response(JSON.stringify(respuestaIA.cuerpo), { status: respuestaIA.status, headers: { 'content-type': 'application/json' } });
    }
    const cuerpo = JSON.parse(opciones.body);
    envios.push({ url: String(url), cabeceras: opciones.headers, cuerpo });
    if (rechazarMenus && cuerpo.type === 'interactive') {
      return new Response(JSON.stringify({ error: { code: 131009, message: 'Parameter value is not valid' } }), { status: 400 });
    }
    return new Response(JSON.stringify({ messages: [{ id: `wamid.bot${envios.length}` }] }), { status: 200 });
  };
});

const ahora = () => Math.floor(Date.now() / 1000);

function aviso(mensajes, { campo = 'messages', lista = 'messages', numero = NUMERO_BOT } = {}) {
  return {
    object: 'whatsapp_business_account',
    entry: [{ id: '1', changes: [{ field: campo, value: { messaging_product: 'whatsapp', metadata: { phone_number_id: numero }, [lista]: mensajes } }] }],
  };
}

const texto = (cuerpo, mas = {}) => ({ from: TELEFONO, from_user_id: USUARIO, id: 'wamid.x', timestamp: String(ahora()), type: 'text', text: { body: cuerpo }, ...mas });
const opcion = (id) => ({ from: TELEFONO, from_user_id: USUARIO, id: 'wamid.x', timestamp: String(ahora()), type: 'interactive', interactive: { type: 'list_reply', list_reply: { id, title: '' } } });
const eco = (cuerpo, id = 'wamid.app') => aviso([{ from: '51938141215', to: TELEFONO, to_user_id: USUARIO, id, timestamp: String(ahora()), type: 'text', text: { body: cuerpo } }], { campo: 'smb_message_echoes', lista: 'message_echoes' });

/** Entrega un aviso firmado como lo haría Meta y espera a que el bot termine de atenderlo. */
async function entregar(env, datos, { firma } = {}) {
  const cuerpo = JSON.stringify(datos);
  const pendientes = [];
  const r = await servidor.fetch(
    new Request('https://bot.ejemplo/webhook', {
      method: 'POST',
      headers: { 'x-hub-signature-256': firma ?? `sha256=${createHmac('sha256', SECRETO).update(cuerpo).digest('hex')}` },
      body: cuerpo,
    }),
    env,
    { waitUntil: (p) => pendientes.push(p) },
  );
  await Promise.all(pendientes);
  return r;
}

test('verificación del servidor: solo con la frase correcta', async () => {
  const pedir = (q, env = entorno()) => servidor.fetch(new Request(`https://bot.ejemplo/webhook?${q}`), env, {});
  const bien = await pedir('hub.mode=subscribe&hub.verify_token=frase-de-prueba&hub.challenge=12345');
  assert.equal(bien.status, 200);
  assert.equal(await bien.text(), '12345');
  assert.equal((await pedir('hub.mode=subscribe&hub.verify_token=otra&hub.challenge=1')).status, 403);
  assert.equal((await pedir('hub.mode=subscribe&hub.verify_token=&hub.challenge=1', entorno({ WHATSAPP_VERIFY_TOKEN: '' }))).status, 403);
});

test('rechaza avisos sin la firma de Meta', async () => {
  const env = entorno();
  assert.equal((await entregar(env, aviso([texto('compraventa')]), { firma: 'sha256=00' })).status, 401);
  assert.equal((await entregar(env, aviso([texto('compraventa')]), { firma: '' })).status, 401);
  assert.equal((await entregar(entorno({ WHATSAPP_APP_SECRET: '' }), aviso([texto('compraventa')]))).status, 401);
  assert.equal(envios.length, 0);
});

test('envía los requisitos completos del trámite que se pide', async () => {
  const r = await entregar(entorno(), aviso([texto('Buenas, ¿qué necesito para una compraventa de terreno?')]));
  assert.equal(r.status, 200);
  assert.equal(envios.length, 1);
  const { url, cabeceras, cuerpo } = envios[0];
  assert.equal(url, `https://graph.facebook.com/v26.0/${NUMERO_BOT}/messages`);
  assert.equal(cabeceras.authorization, 'Bearer token-de-prueba');
  assert.equal(cuerpo.messaging_product, 'whatsapp');
  assert.equal(cuerpo.to, TELEFONO);
  assert.equal(cuerpo.type, 'text');
  assert.match(cuerpo.text.body, /^\*Compraventa de inmueble\*/);
  assert.match(cuerpo.text.body, /Comprobante de bancarización del precio/);
  assert.match(cuerpo.text.body, /\?tramite=compraventa-de-inmueble/);
  assert.equal(cuerpo.respaldo, undefined);
});

test('al saludo responde con el menú; si WhatsApp lo rechaza, lo envía como texto', async () => {
  const env = entorno();
  await entregar(env, aviso([texto('Hola buenas tardes')]));
  assert.equal(envios.length, 1);
  assert.equal(envios[0].cuerpo.type, 'interactive');
  assert.equal(envios[0].cuerpo.interactive.action.sections.flatMap((s) => s.rows).length, 10);

  envios = [];
  rechazarMenus = true;
  await entregar(env, aviso([texto('menú')]));
  assert.deepEqual(envios.map((e) => e.cuerpo.type), ['interactive', 'text']);
  assert.match(envios[1].cuerpo.text.body, /\*Escrituras\*[\s\S]*\*Horario\*[\s\S]*\*Asesor\*/);
});

test('tocar una opción del menú', async () => {
  const env = entorno();
  await entregar(env, aviso([opcion('c:6')]));
  assert.match(envios[0].cuerpo.text.body, /^\*Vehicular\* \(3 trámites\)[\s\S]*\d+\. Transferencia vehicular/);
  const numero = envios[0].cuerpo.text.body.match(/(\d+)\. Transferencia vehicular/)[1];
  await entregar(env, aviso([texto(numero)]));
  assert.match(envios[1].cuerpo.text.body, /^\*Transferencia vehicular\*/);
});

test('si escribe una persona de la notaría, el bot se calla en ese chat', async () => {
  const env = entorno();
  await entregar(env, eco('Buenos días, ya revisamos su minuta.'));
  assert.equal(envios.length, 0);
  await entregar(env, aviso([texto('compraventa')]));
  assert.equal(envios.length, 0, 'no interrumpe la conversación con el personal');
  await entregar(env, aviso([texto('menú')]));
  assert.equal(envios.length, 1, 'el cliente puede volver a usarlo con "menú"');
  await entregar(env, aviso([texto('compraventa')]));
  assert.equal(envios.length, 2);
});

test('no confunde sus propios mensajes con los del personal', async () => {
  const env = entorno();
  await entregar(env, aviso([texto('testamento')]));
  await entregar(env, eco('*Testamento* …', 'wamid.bot1'));
  await entregar(env, aviso([texto('poder por escritura pública')]));
  assert.equal(envios.length, 2);
});

test('pedir una persona pone el bot en pausa', async () => {
  const env = entorno();
  await entregar(env, aviso([texto('asesor')]));
  assert.match(envios[0].cuerpo.text.body, /Una persona de la notaría le atenderá por este mismo chat/);
  await entregar(env, aviso([texto('tengo una duda con mi escritura de compraventa')]));
  assert.equal(envios.length, 1);
});

test('lo que no entiende: avisa una sola vez y no insiste', async () => {
  const env = entorno();
  await entregar(env, aviso([texto('hola')]));
  await entregar(env, aviso([texto('ya le deposité ayer al doctor')]));
  await entregar(env, aviso([texto('xyz qwerty')]));
  assert.deepEqual(envios.map((e) => e.cuerpo.type), ['interactive', 'text']);
  assert.match(envios[1].cuerpo.text.body, /^No tengo una respuesta automática/);
});

test('audios y archivos: un solo aviso', async () => {
  const env = entorno();
  const audio = { from: TELEFONO, from_user_id: USUARIO, id: 'wamid.a', timestamp: String(ahora()), type: 'audio', audio: { id: '1' } };
  await entregar(env, aviso([audio]));
  await entregar(env, aviso([{ ...audio, type: 'image' }]));
  assert.equal(envios.length, 1);
  assert.match(envios[0].cuerpo.text.body, /no puede escuchar audios/);
});

test('no contesta: estados de entrega, reacciones, otro número, mensajes atrasados, bot en pausa', async () => {
  const env = entorno();
  await entregar(env, aviso([{ id: 'wamid.x', status: 'delivered' }], { lista: 'statuses' }));
  await entregar(env, aviso([{ ...texto(''), type: 'reaction', reaction: { emoji: '👍' } }]));
  await entregar(env, aviso([texto('compraventa')], { numero: '999' }));
  await entregar(env, aviso([texto('compraventa', { timestamp: String(ahora() - 3600) })]));
  await entregar(entorno({ BOT_ACTIVO: 'no' }), aviso([texto('compraventa')]));
  assert.equal(envios.length, 0);
});

test('si WhatsApp no da el número, responde al identificador del usuario', async () => {
  await entregar(entorno(), aviso([texto('horario', { from: undefined })]));
  assert.equal(envios[0].cuerpo.to, undefined);
  assert.equal(envios[0].cuerpo.recipient, USUARIO);
});

test('sin memoria: responde lo que sabe y calla lo demás', async () => {
  const env = entorno({ ESTADO: undefined });
  await entregar(env, aviso([texto('ya le deposité ayer al doctor')]));
  assert.equal(envios.length, 0);
  await entregar(env, aviso([texto('carta notarial')]));
  assert.match(envios[0].cuerpo.text.body, /^\*Carta notarial\*/);
});

test('privacidad: no guarda ni registra mensajes, números ni usuarios', async () => {
  const env = entorno();
  const secreto = 'mi caso es privado 987654';
  await entregar(env, aviso([texto('hola')]));
  await entregar(env, aviso([texto(secreto)]));
  await entregar(env, aviso([texto('sucesión intestada')]));
  await entregar(env, eco(secreto));
  rechazarMenus = true;
  await entregar(env, aviso([texto('menú')]));

  const guardado = JSON.stringify([...env.ESTADO.datos.entries()]);
  const todo = guardado + registro.join('\n');
  for (const dato of [TELEFONO, USUARIO, secreto, '987654', 'hola']) assert.ok(!todo.includes(dato), `no debe aparecer "${dato}"`);
  assert.equal(env.ESTADO.datos.size, 1, 'un solo registro por chat');
  const [clave, { valor, opciones }] = [...env.ESTADO.datos.entries()][0];
  assert.match(clave, /^chat:[0-9a-f]{40}$/);
  // Lo único que se recuerda: marcas de tiempo (números) y el último trámite consultado.
  const { u, ...tiempos } = JSON.parse(valor);
  assert.equal(u, 'sucesion-intestada');
  assert.deepEqual(Object.keys(tiempos).sort(), ['n', 'v']);
  assert.ok(Object.values(tiempos).every((x) => Number.isInteger(x)));
  assert.equal(opciones.expirationTtl, 7 * 86400, 'se borra solo a los 7 días');
  assert.ok(registro.some((l) => l.startsWith('atendidos: ')));
});

test('la página de estado no muestra claves', async () => {
  const r = await servidor.fetch(new Request('https://bot.ejemplo/'), entorno({ WHATSAPP_TOKEN: '' }), {});
  const t = await r.text();
  assert.match(t, /Faltan claves: WHATSAPP_TOKEN\./);
  assert.ok(!t.includes(SECRETO) && !t.includes('frase-de-prueba'));
  assert.equal((await servidor.fetch(new Request('https://bot.ejemplo/otra'), entorno(), {})).status, 404);
});

test.after?.(() => { console.log = registroReal; });

// ───────────────────────────── Inteligencia artificial ─────────────────────────────

const conIA = (extra = {}) => entorno({ ANTHROPIC_API_KEY: 'clave-ia', ANTHROPIC_URL: 'https://ia.prueba', ...extra });
const PREGUNTA = 'Si soy casado, ¿tengo que ir con mi esposa para vender mi casa?';
/** Lo que el bot responde a PREGUNTA sin IA (una respuesta general). */
const GENERAL = /^Las personas que otorgan el acto deben firmar personalmente/;

test('IA: solo se consulta lo que el bot no entiende, y responde con la información de la notaría', async () => {
  const env = conIA();
  await entregar(env, aviso([texto('compraventa de terreno')]));
  assert.equal(pedidosIA.length, 0, 'lo que el bot sabe no pasa por la IA');

  respuestaIA.cuerpo = claude({
    responder: true,
    respuesta: 'Sí: si está casado, su esposa también debe **firmar**, salvo separación de patrimonios inscrita.',
    tramite: 'Compraventa de inmueble',
  });
  await entregar(env, aviso([texto(PREGUNTA)]));
  assert.equal(pedidosIA.length, 1);
  const { url, cabeceras, cuerpo } = pedidosIA[0];
  assert.equal(url, 'https://ia.prueba/v1/messages');
  assert.match(cabeceras.get('x-api-key') ?? cabeceras.get('authorization'), /clave-ia/);
  assert.match(cabeceras.get('anthropic-beta'), /server-side-fallback-2026-07-01/);
  assert.equal(cuerpo.model, 'claude-opus-5-5');
  assert.equal(cuerpo.fallbacks, 'default');
  assert.equal(cuerpo.betas, undefined, 'el SDK envía los betas como cabecera');
  assert.deepEqual(cuerpo.system[0].cache_control, { type: 'ephemeral', ttl: '1h' });
  assert.match(cuerpo.system[0].text, /INFORMACIÓN DE LA NOTARÍA[\s\S]*Compraventa de inmueble[\s\S]*Sucesión intestada/);
  assert.equal(cuerpo.output_config.format.type, 'json_schema');
  assert.equal(cuerpo.output_config.effort, 'medium');
  assert.equal(cuerpo.messages.length, 1);
  assert.match(cuerpo.messages[0].content, /Respuesta general que encontró el otro programa[\s\S]*<mensaje>\nSi soy casado/);

  assert.equal(envios.length, 2, 'una sola respuesta: la de la IA, no también la general');
  const r = envios.at(-1).cuerpo.text.body;
  assert.match(r, /^Sí: si está casado, su esposa también debe \*firmar\*, salvo separación de patrimonios inscrita\./);
  assert.match(r, /Requisitos completos de \*Compraventa de inmueble\*: escriba \*1\*/);
  assert.match(r, /inteligencia artificial/);
  assert.ok(registro.some((l) => l.includes('atendidos: ia')));
});

test('IA: a Anthropic solo va la pregunta, nunca el número ni el usuario; el registro no guarda textos', async () => {
  const env = conIA();
  respuestaIA.cuerpo = claude({ responder: true, respuesta: 'Respuesta de prueba suficientemente larga.', tramite: '' });
  await entregar(env, aviso([texto(PREGUNTA)]));
  const enviado = JSON.stringify(pedidosIA[0].cuerpo);
  for (const dato of [TELEFONO, USUARIO, NUMERO_BOT, 'token-de-prueba', SECRETO]) assert.ok(!enviado.includes(dato), `no debe ir "${dato}"`);
  const todo = registro.join('\n');
  for (const dato of [TELEFONO, USUARIO, 'casado', 'Respuesta de prueba']) assert.ok(!todo.includes(dato), `no debe registrarse "${dato}"`);
  assert.ok(registro.some((l) => /^ia: end_turn · entrada 120, caché leída 24000/.test(l)));
});

test('IA: si no responde, falla o rechaza, el bot sigue como siempre', async () => {
  const casos = [
    { cuerpo: claude({ responder: false, respuesta: '', tramite: '' }) },
    { cuerpo: claude('esto no es JSON') },
    { cuerpo: claude({ responder: true, respuesta: 'ok', tramite: '' }) }, // demasiado corta
    { cuerpo: claude('', { stop: 'refusal' }) },
    { cuerpo: claude({ responder: true, respuesta: 'cortada…', tramite: '' }, { stop: 'max_tokens' }) },
    { status: 500, cuerpo: { type: 'error', error: { type: 'api_error', message: 'falla' } } },
    { status: 401, cuerpo: { type: 'error', error: { type: 'authentication_error', message: 'clave' } } },
  ];
  for (const caso of casos) {
    respuestaIA = { status: 200, ...caso };
    const nombre = JSON.stringify(caso).slice(0, 80);
    // Pregunta con respuesta general: se envía la general.
    envios = [];
    await entregar(conIA(), aviso([texto(PREGUNTA)]));
    assert.equal(envios.length, 1, nombre);
    assert.match(envios[0].cuerpo.text.body, GENERAL, nombre);
    // Pregunta que el bot no entiende: el aviso de siempre (lo atenderá una persona).
    envios = [];
    const env = conIA();
    await entregar(env, aviso([texto('hola')]));
    await entregar(env, aviso([texto('perdí mi título')]));
    assert.equal(envios.length, 2, nombre);
    assert.match(envios[1].cuerpo.text.body, /^No tengo una respuesta automática/, nombre);
  }
});

test('IA: no se usa con el personal atendiendo, con frases que no preguntan, sin clave o apagada', async () => {
  respuestaIA.cuerpo = claude({ responder: true, respuesta: 'Respuesta de prueba suficientemente larga.', tramite: '' });
  const env = conIA();
  await entregar(env, eco('Buenos días'));
  await entregar(env, aviso([texto(PREGUNTA)]));
  await entregar(conIA(), aviso([texto('ya le deposité ayer al doctor por lo de la escritura')]));
  await entregar(entorno(), aviso([texto(PREGUNTA)]));
  await entregar(conIA({ IA_ACTIVA: 'no' }), aviso([texto(PREGUNTA)]));
  await entregar(conIA({ ESTADO: undefined }), aviso([texto(PREGUNTA)]));
  assert.equal(pedidosIA.length, 0);
});

test('IA: topes por chat y por día', async () => {
  respuestaIA.cuerpo = claude({ responder: true, respuesta: 'Respuesta de prueba suficientemente larga.', tramite: '' });
  const env = conIA();
  for (let i = 0; i < 10; i++) await entregar(env, aviso([texto(`${PREGUNTA} (${i})`)]));
  assert.equal(pedidosIA.length, 8, 'como máximo 8 por chat al día');

  pedidosIA = [];
  const env2 = conIA({ IA_MAX_DIA: '2' });
  for (let i = 0; i < 4; i++) {
    await entregar(env2, aviso([{ ...texto(PREGUNTA), from: `5190000000${i}`, from_user_id: `PE.${i}` }]));
  }
  assert.equal(pedidosIA.length, 2, 'tope del número completo');
  assert.ok(registro.includes('ia: tope diario alcanzado'));
});

test('IA: otro modelo, sin respaldo si el modelo no lo admite', async () => {
  respuestaIA.cuerpo = claude({ responder: false, respuesta: '', tramite: '' });
  await entregar(conIA({ MODELO_CLAUDE: 'claude-haiku-5-5', IA_ESFUERZO: 'low' }), aviso([texto(PREGUNTA)]));
  const { url, cuerpo } = pedidosIA[0];
  assert.equal(cuerpo.model, 'claude-haiku-5-5');
  assert.equal(cuerpo.fallbacks, undefined);
  assert.equal(cuerpo.output_config.effort, 'low');
  assert.equal(url, 'https://ia.prueba/v1/messages');
});

test('IA: la página de estado dice si está activa', async () => {
  const t = await (await servidor.fetch(new Request('https://bot.ejemplo/'), conIA(), {})).text();
  assert.match(t, /Inteligencia artificial: activa \(Claude, claude-opus-5-5\)\./);
  assert.ok(!t.includes('clave-ia'));
  const t2 = await (await servidor.fetch(new Request('https://bot.ejemplo/'), entorno(), {})).text();
  assert.match(t2, /Inteligencia artificial: apagada\./);
});

test('IA: también responde lo que el bot no entiende', async () => {
  const env = conIA();
  await entregar(env, aviso([texto('hola')]));
  respuestaIA.cuerpo = claude({ responder: true, respuesta: 'Puede pedir una copia certificada en la notaría donde se otorgó.', tramite: '' });
  await entregar(env, aviso([texto('perdí mi título')]));
  assert.equal(pedidosIA.length, 1);
  assert.ok(!pedidosIA[0].cuerpo.messages[0].content.includes('Respuesta general'));
  assert.match(envios.at(-1).cuerpo.text.body, /^Puede pedir una copia certificada/);
});

// ───────────────────────────── Gemini, de Google ─────────────────────────────

const conGemini = (extra = {}) => entorno({ GEMINI_API_KEY: 'clave-gemini', GEMINI_URL: 'https://ia.prueba', ...extra });

test('Gemini: mismo comportamiento, con la información de la notaría y sin guardar la conversación', async () => {
  const env = conGemini();
  await entregar(env, aviso([texto('compraventa de terreno')]));
  assert.equal(pedidosIA.length, 0, 'lo que el bot sabe no pasa por la IA');

  respuestaIA.cuerpo = gemini({
    responder: true,
    respuesta: 'Sí: si está casado, su esposa también debe **firmar**, salvo separación de patrimonios inscrita.',
    tramite: 'Compraventa de inmueble',
  });
  await entregar(env, aviso([texto(PREGUNTA)]));
  assert.equal(pedidosIA.length, 1);
  const { url, cabeceras, cuerpo } = pedidosIA[0];
  assert.equal(url, 'https://ia.prueba/v1beta/interactions');
  assert.equal(cabeceras.get('x-goog-api-key'), 'clave-gemini');
  assert.equal(cabeceras.get('api-revision'), '2026-05-20');
  assert.equal(cuerpo.model, 'gemini-3.5-flash-lite');
  assert.equal(cuerpo.store, false, 'Google no debe guardar la conversación');
  assert.match(cuerpo.system_instruction, /INFORMACIÓN DE LA NOTARÍA[\s\S]*Compraventa de inmueble[\s\S]*Sucesión intestada/);
  assert.match(cuerpo.input, /Respuesta general que encontró el otro programa[\s\S]*<mensaje>\nSi soy casado/);
  assert.deepEqual(Object.keys(cuerpo.response_format), ['type', 'mime_type', 'schema']);
  assert.equal(cuerpo.response_format.mime_type, 'application/json');
  assert.deepEqual(cuerpo.response_format.schema.required, ['responder', 'respuesta', 'tramite']);
  assert.deepEqual(cuerpo.generation_config, { thinking_level: 'medium', max_output_tokens: 8000 });

  assert.equal(envios.length, 2, 'una sola respuesta: la de la IA');
  const r = envios.at(-1).cuerpo.text.body;
  assert.match(r, /^Sí: si está casado, su esposa también debe \*firmar\*/);
  assert.match(r, /Requisitos completos de \*Compraventa de inmueble\*: escriba \*1\*/);
  assert.match(r, /inteligencia artificial/);
});

test('Gemini: solo va la pregunta; el registro anota tokens y no textos', async () => {
  respuestaIA.cuerpo = gemini({ responder: true, respuesta: 'Respuesta de prueba suficientemente larga.', tramite: '' });
  await entregar(conGemini(), aviso([texto(PREGUNTA)]));
  const enviado = JSON.stringify(pedidosIA[0].cuerpo);
  for (const dato of [TELEFONO, USUARIO, NUMERO_BOT, 'token-de-prueba', SECRETO]) assert.ok(!enviado.includes(dato), `no debe ir "${dato}"`);
  const todo = registro.join('\n');
  for (const dato of [TELEFONO, USUARIO, 'casado', 'Respuesta de prueba', 'clave-gemini']) assert.ok(!todo.includes(dato), `no debe registrarse "${dato}"`);
  assert.ok(registro.includes('ia: completed · entrada 24120, caché leída 23900, razonamiento 210, salida 140'));
});

test('Gemini: si no responde, falla o se corta, el bot sigue como siempre', async () => {
  const casos = [
    { cuerpo: gemini({ responder: false, respuesta: '', tramite: '' }) },
    { cuerpo: gemini('esto no es JSON') },
    { cuerpo: gemini({ responder: true, respuesta: 'cortada…', tramite: '' }, { estado: 'incomplete' }) },
    { cuerpo: gemini('', { estado: 'failed', pasos: [] }) },
    { cuerpo: gemini('', { pasos: [] }) }, // sin texto (por ejemplo, bloqueada por seguridad)
    { status: 400, cuerpo: { error: { code: 400, status: 'INVALID_ARGUMENT', message: 'detalle' } } },
    { status: 402, cuerpo: { error: { code: 402, message: 'sin saldo' } } },
    { status: 503, cuerpo: { error: { code: 503, status: 'UNAVAILABLE' } } },
  ];
  for (const caso of casos) {
    respuestaIA = { status: 200, ...caso };
    const nombre = JSON.stringify(caso).slice(0, 80);
    envios = [];
    pedidosIA = [];
    await entregar(conGemini(), aviso([texto(PREGUNTA)]));
    assert.equal(envios.length, 1, nombre);
    assert.match(envios[0].cuerpo.text.body, GENERAL, nombre);
    assert.equal(pedidosIA.length, caso.status === 503 ? 2 : 1, `${nombre}: un solo reintento, y solo si Google está saturado`);
  }
  assert.ok(registro.includes('ia: Gemini 402 (sin saldo: cargue crédito en Google AI Studio)'));
  assert.ok(registro.includes('ia: Gemini 400 INVALID_ARGUMENT (pedido no válido)'));
  assert.ok(!registro.join('\n').includes('detalle'));
});

test('Gemini: modelo y razonamiento configurables; con las dos claves elige PROVEEDOR_IA', async () => {
  respuestaIA.cuerpo = gemini({ responder: false, respuesta: '', tramite: '' });
  await entregar(conGemini({ MODELO_GEMINI: 'gemini-3.8-flash', IA_PENSAMIENTO: 'minimal' }), aviso([texto(PREGUNTA)]));
  assert.equal(pedidosIA[0].cuerpo.model, 'gemini-3.8-flash');
  assert.equal(pedidosIA[0].cuerpo.generation_config.thinking_level, 'minimal');

  const ambas = (extra) => conGemini({ ANTHROPIC_API_KEY: 'clave-ia', ANTHROPIC_URL: 'https://ia.prueba', ...extra });
  pedidosIA = [];
  await entregar(ambas(), aviso([texto(PREGUNTA)]));
  assert.equal(pedidosIA[0].url, 'https://ia.prueba/v1beta/interactions', 'con las dos claves, Gemini por defecto');
  pedidosIA = [];
  respuestaIA.cuerpo = claude({ responder: false, respuesta: '', tramite: '' });
  await entregar(ambas({ PROVEEDOR_IA: 'claude' }), aviso([texto(PREGUNTA)]));
  assert.equal(pedidosIA[0].url, 'https://ia.prueba/v1/messages');
  pedidosIA = [];
  respuestaIA.cuerpo = gemini({ responder: false, respuesta: '', tramite: '' });
  await entregar(conGemini({ PROVEEDOR_IA: 'claude' }), aviso([texto(PREGUNTA)]));
  assert.equal(pedidosIA[0].url, 'https://ia.prueba/v1beta/interactions', 'si falta la clave elegida, usa la que hay');
});

test('Gemini: la página de estado lo dice, sin mostrar la clave', async () => {
  const t = await (await servidor.fetch(new Request('https://bot.ejemplo/'), conGemini(), {})).text();
  assert.match(t, /Inteligencia artificial: activa \(Gemini, gemini-3\.5-flash-lite\)\./);
  assert.ok(!t.includes('clave-gemini'));
});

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
  console.log = (...a) => registro.push(a.join(' '));
  globalThis.fetch = async (url, opciones) => {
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

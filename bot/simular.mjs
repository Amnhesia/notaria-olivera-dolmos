// Simulador: conversa con el bot en la terminal, sin WhatsApp ni internet.
//
//   node bot/simular.mjs                      (conversación; escriba y pulse Enter)
//   node bot/simular.mjs "hola" "compraventa"  (envía esos mensajes y termina)
//
// Mensajes especiales:  /opcion c:0   (tocar una opción del menú)   /audio   /archivo
//                       /persona      (escribe alguien de la notaría desde la app)
//                       /horas 13     (adelanta el reloj 13 horas)
// Antes hay que compilar el cerebro:  bash bot/compilar.sh
import { createInterface } from 'node:readline';

globalThis.self = globalThis;
await import('./src/cerebro.js');

let estado = {};
let ahora = Math.floor(Date.now() / 1000);
const compartido = process.env.SOLO_BOT !== 'si';

function mostrar(m) {
  if (m.type === 'text') return m.text.body;
  const i = m.interactive;
  const filas = i.action.sections.flatMap((s) => [`  — ${s.title} —`, ...s.rows.map((r) => `  [${r.id}] ${r.title}  ·  ${r.description}`)]);
  return `${i.body.text}\n\n  ( ${i.action.button} )\n${filas.join('\n')}\n  ${i.footer.text}`;
}

function enviar(linea) {
  let tipo = 'texto', texto = linea;
  const [orden, resto] = linea.split(/\s+(.*)/);
  if (orden === '/opcion') [tipo, texto] = ['opcion', resto ?? ''];
  else if (orden === '/audio') [tipo, texto] = ['audio', ''];
  else if (orden === '/archivo') [tipo, texto] = ['archivo', ''];
  else if (orden === '/persona') [tipo, texto] = ['eco', ''];
  else if (orden === '/horas') { ahora += Number(resto) * 3600; console.log(`(pasan ${resto} horas)\n`); return; }
  const s = JSON.parse(globalThis.notariaBotAtender(JSON.stringify({ tipo, texto, ahora, memoria: true, estado, compartido, conIA: true })));
  if (s.estado) estado = s.estado;
  console.log(`\x1b[2m[${s.motivo}]${s.ia ? ' (con la IA encendida, esta pregunta se le consultaría; si no responde, se envía esto:)' : ''}\x1b[0m`);
  if (process.env.VER_IA && s.ia) console.log(s.ia.consulta.replace(/^/gm, '   ¦ '));
  for (const m of s.mensajes) console.log(mostrar(m).replace(/^/gm, '   │ '));
  if (!s.mensajes.length) console.log('   (el bot no responde)');
  console.log();
}

const guion = process.argv.slice(2);
if (guion.length) {
  for (const linea of guion) { console.log(`> ${linea}`); enviar(linea); }
} else {
  const rl = createInterface({ input: process.stdin, output: process.stdout, prompt: '> ' });
  console.log('Simulador del bot de WhatsApp. Escriba como si fuera un cliente (Ctrl+C para salir).\n');
  rl.prompt();
  rl.on('line', (l) => { if (l.trim()) enviar(l.trim()); rl.prompt(); });
}

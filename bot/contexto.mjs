// Muestra, completo, lo que recibe la inteligencia artificial: las instrucciones con la información de
// la notaría, el formato de respuesta y un ejemplo de consulta. Sirve para revisarlo o corregirlo.
//
//   node bot/contexto.mjs > CONTEXTO-IA.md
//   node bot/contexto.mjs "¿Puedo hacer un poder si mi papá no sabe firmar?"   (otra pregunta de ejemplo)
//
// No hace falta copiarlo en ningún lado: el bot se lo envía solo a la IA en cada consulta. Se arma con
// los mismos datos de la página (lib/), así que al cambiar un requisito ahí, cambia también aquí.
// Antes hay que compilar el cerebro:  bash bot/compilar.sh
globalThis.self = globalThis;
await import('./src/cerebro.js');

const pregunta = process.argv[2] ?? 'Si soy casado, ¿tengo que ir con mi esposa para vender mi casa?';
const { instrucciones, esquema } = JSON.parse(globalThis.notariaBotIA());

// Un martes a las 10 de la mañana en Sicuani, para que el ejemplo no dependa de cuándo se ejecuta.
const ahora = Date.UTC(2026, 11, 15, 15, 0) / 1000;
const s = JSON.parse(globalThis.notariaBotAtender(JSON.stringify({ tipo: 'texto', texto: pregunta, ahora, memoria: true, estado: {}, compartido: true, conIA: true })));
const consulta = s.ia?.consulta;

const bloque = (texto, tipo = '') => `\`\`\`\`${tipo}\n${texto}\n\`\`\`\``;

console.log(`# Lo que recibe la inteligencia artificial del bot

Este archivo se genera solo (\`node bot/contexto.mjs\`) con los datos de la página. **No hay que copiarlo
en Google AI Studio ni en ningún otro lado:** el bot se lo envía a la IA en cada consulta.

En cada consulta van tres cosas:

1. **Instrucciones** (${instrucciones.length.toLocaleString('es-PE')} caracteres, unos ${Math.round(instrucciones.length / 3.5 / 1000)} mil "tokens"):
   las reglas y toda la información pública de la notaría. Son siempre las mismas, por eso Gemini y
   Claude las guardan en caché y cada consulta cuesta menos.
2. **Formato de respuesta:** la IA está obligada a contestar en este formato; si responde otra cosa, el
   bot la descarta y sigue como siempre.
3. **La consulta:** fecha y hora en Sicuani, el último trámite del que se habló en ese chat y el texto
   del mensaje. **Nada más:** ni el número de teléfono ni el nombre de la persona.

Con Gemini, además, se pide \`store: false\`: que Google no guarde la conversación.

## 1. Instrucciones

${bloque(instrucciones)}

## 2. Formato de respuesta

${bloque(JSON.stringify(esquema, null, 2), 'json')}

## 3. Ejemplo de consulta

Mensaje del cliente: «${pregunta}»

${consulta ? bloque(consulta) : `Este mensaje no se le consultaría a la IA (motivo: ${s.motivo}): el bot lo responde solo, o no es una pregunta.`}
`);

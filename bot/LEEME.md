# Bot de WhatsApp de la notaría

Responde solo, por WhatsApp, lo mismo que el asistente de la página: los **requisitos completos de los
62 trámites**, los pasos, el horario (con "abierto ahora / cerrado"), la ubicación y las dudas frecuentes.

No usa inteligencia artificial ni inventa respuestas: contesta únicamente con los datos de la página
(`lib/tramites.dart` y `lib/asistente_conocimiento.dart`). Si se corrige un requisito en la página,
cambia también en WhatsApp.

> **Estado: construido y probado, pero todavía apagado.** Para encenderlo hacen falta dos cuentas que
> solo la notaría puede crear (Meta y Cloudflare). Los pasos están más abajo.

## Cómo conversa

| El cliente escribe… | El bot… |
|---|---|
| "Hola", "buenas tardes", "menú" | Se presenta y muestra el menú: los 7 tipos de trámite, horario, ubicación y "Hablar con una persona". |
| El nombre de un trámite o su situación ("compraventa", "se murió mi papá y dejó una casa") | Envía los requisitos completos y el enlace a la página para marcarlos o imprimirlos. |
| Un número de las listas ("41") | Envía los requisitos de ese trámite. |
| "pasos", "costo", "cuánto demora" | Responde sobre el último trámite consultado. |
| "horario", "¿dónde quedan?" | Horario con el estado del momento; dirección y enlace de "Cómo llegar". |
| "asesor", "quiero hablar con una persona" | Avisa que le atenderá una persona y **se pone en pausa**. |
| Algo que no entiende | La primera vez se presenta; después avisa una sola vez que le responderá una persona y no insiste. |
| Un audio, una foto o un documento | Avisa una sola vez que eso lo verá una persona. |
| "Gracias", emojis, stickers | No contesta. |

Cada respuesta termina con "Respuesta automática", para que el cliente y el personal sepan que la escribió el bot.

### Para no estorbar al personal

El bot comparte el chat con las personas de la notaría. Reglas:

- **Si alguien de la notaría escribe en un chat, el bot se calla 12 horas en ese chat.** Cada mensaje del
  personal renueva ese plazo.
- Si el cliente pide una persona, el bot se calla 12 horas.
- El cliente puede volver a usarlo cuando quiera escribiendo **menú**.
- Un mensaje largo (más de 40 palabras) o que cuenta algo sin preguntar nada ("ya le deposité ayer")
  se deja para una persona.

### Privacidad

- No da datos personales del notario, del equipo ni de terceros, ni información de trámites de otras
  personas: solo los canales oficiales (igual que el asistente de la página).
- **No guarda ni registra mensajes, nombres ni números de teléfono.** Para saber si un chat lo está atendiendo
  una persona, recuerda unas marcas de tiempo y el último trámite consultado, bajo una clave que no permite
  saber de quién es; se borran solas a los 7 días.
- Solo acepta avisos firmados por Meta; las claves no están en este repositorio.

## Probarlo sin WhatsApp

Con Flutter y Node instalados:

```bash
bash bot/compilar.sh          # compila el "cerebro" a bot/src/cerebro.js
node bot/simular.mjs          # conversa en la terminal como si fuera un cliente
node bot/simular.mjs "hola" "compraventa de terreno" "pasos"
```

En el simulador, `/persona` imita un mensaje del personal, `/opcion c:0` tocar una opción del menú,
`/audio` un audio y `/horas 13` adelanta el reloj.

Pruebas automáticas: `flutter test test/bot_whatsapp_test.dart` (qué responde) y
`node --test bot/pruebas/*.test.mjs` (el servidor: firma, envíos, silencio, privacidad).

## Qué hace falta para encenderlo

WhatsApp solo permite bots por su sistema oficial para empresas (**WhatsApp Business Platform**, de Meta).
La app WhatsApp Business del celular, por sí sola, no puede ejecutar un bot. Los programas que "automatizan"
WhatsApp por fuera de ese sistema incumplen sus condiciones y pueden hacer que bloqueen el número: no se usan aquí.

Hacen falta tres cosas:

### 1. Una cuenta de Cloudflare (gratis)

Es donde vive el servidor del bot. El plan gratuito alcanza de sobra.

1. Cree la cuenta en <https://dash.cloudflare.com/sign-up>.
2. Anote el **Account ID** (aparece en la página "Workers & Pages").
3. Cree un **API token** con la plantilla "Edit Cloudflare Workers" (Mi perfil → API Tokens).

### 2. El número conectado a WhatsApp Business Platform (Meta)

Hay dos caminos:

- **El mismo número que usa hoy la notaría, sin dejar la app** (lo que Meta llama *coexistencia*): el personal
  sigue atendiendo desde la app WhatsApp Business y el bot responde en el mismo chat. Según la
  [documentación de Meta](https://developers.facebook.com/docs/whatsapp/embedded-signup/custom-flows/onboarding-business-app-users/),
  este enlace se hace a través de un proveedor autorizado por Meta (*Solution Partner* o *Tech Provider*), con la
  app WhatsApp Business en versión 2.24.17 o superior. Al enlazar, los dispositivos vinculados (WhatsApp Web) se
  desconectan y hay que volver a vincularlos. Meta indica que con este enlace no se admiten algunas funciones
  (grupos, listas de difusión, mensajes temporales, "ver una vez", llamadas y catálogo): si la notaría usa alguna,
  conviene revisar esa lista antes de enlazar.
- **Un número aparte solo para el bot**: más sencillo (se conecta directamente en Meta, sin proveedor), pero los
  clientes tendrían que escribir a ese otro número. En `bot/wrangler.toml` se pone `MODO = "solo-bot"` y el bot,
  en vez de ponerse en pausa, da el WhatsApp y el teléfono de la notaría a quien pida una persona.

De Meta se necesitan cuatro datos:

| Dato | Qué es |
|---|---|
| `WHATSAPP_TOKEN` | Token permanente de un "usuario del sistema" con los permisos `whatsapp_business_messaging` y `whatsapp_business_management`. |
| `WHATSAPP_APP_SECRET` | La "clave secreta de la app" (Configuración → Básica, en la app de Meta). |
| `WHATSAPP_PHONE_ID` | El identificador del número de teléfono (no es el número; aparece en la configuración de la API). |
| `WHATSAPP_VERIFY_TOKEN` | Una frase cualquiera que usted inventa; se escribe igual aquí y en Meta. |

Guía oficial: <https://developers.facebook.com/docs/whatsapp/cloud-api/get-started>.

Si el número se enlaza a través de un proveedor, esos datos (o sus equivalentes) los entrega el proveedor, y puede
hacer falta ajustar el servidor a su forma de conectarse. Es un cambio pequeño en `bot/src/worker.js`.

### 3. Guardar las claves y publicar

Las claves **nunca** se escriben en el código ni se envían por chat o correo. Se guardan en GitHub:
repositorio → *Settings* → *Secrets and variables* → *Actions* → *New repository secret*. Son seis:

`CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, `WHATSAPP_TOKEN`, `WHATSAPP_APP_SECRET`,
`WHATSAPP_PHONE_ID`, `WHATSAPP_VERIFY_TOKEN`.

Luego, en la pestaña *Actions*, ejecute **Bot de WhatsApp** (*Run workflow*). Ese proceso prueba el bot,
lo publica en Cloudflare y le entrega las claves. Desde entonces se vuelve a publicar solo cada vez que cambian
los trámites.

Por último, en la app de Meta (WhatsApp → Configuración → Webhook):

- **URL de devolución de llamada:** `https://notaria-bot.SU-SUBDOMINIO.workers.dev/webhook`
  (la dirección exacta aparece al final del proceso de publicación).
- **Token de verificación:** la frase de `WHATSAPP_VERIFY_TOKEN`.
- Suscriba los campos **`messages`** y, si usa el mismo número que el personal, **`smb_message_echoes`**
  (es el que avisa cuando escribe una persona de la notaría).

Al abrir `https://notaria-bot.SU-SUBDOMINIO.workers.dev/` debe leerse "en línea" y "Claves: completas".

### Primera prueba con el número real

1. Desde otro celular escriba "hola" al número: debe llegar el menú.
2. Escriba "compraventa de terreno": deben llegar los requisitos.
3. Escriba otra consulta: el bot debe seguir respondiendo.
4. Responda desde la app WhatsApp Business de la notaría y, desde el otro celular, pregunte algo más:
   **el bot no debe contestar** (está atendiendo una persona). Con "menú" vuelve.

## Cuánto cuesta

- **Cloudflare:** gratis (el plan gratuito admite 100 000 solicitudes por día).
- **WhatsApp:** según la [página de precios de Meta](https://developers.facebook.com/documentation/business-messaging/whatsapp/pricing),
  desde el 1 de octubre de 2026 las respuestas dentro de las 24 horas siguientes al mensaje del cliente son
  gratis hasta **1 000 por mes por número**; las que pasen de ahí se cobran por mensaje. La tarifa para Perú
  hay que confirmarla en esa página al activar. El bot está hecho para gastar pocas: una respuesta por consulta
  y ninguna a "gracias", emojis o conversaciones que ya atiende una persona.
- Los mensajes que el personal envía desde la app no se cobran.
- Si se usa un proveedor para enlazar el número, puede cobrar su propia mensualidad.

## Pausarlo o apagarlo

- **Pausa:** en `bot/wrangler.toml` cambie `BOT_ACTIVO = "si"` por `"no"` y súbalo; el bot deja de responder.
- **Apagado total:** en Meta, quite la URL del webhook.

## Mientras tanto: mensajes automáticos de la app (gratis, hoy mismo)

La app WhatsApp Business ya trae dos mensajes automáticos. En *Herramientas para la empresa*:

**Mensaje de bienvenida** (se envía al primer mensaje de cada cliente):

```
Gracias por escribir a la Notaría Jonathan Olivera Dolmos.

Los requisitos de todos los trámites, el horario y la ubicación están aquí:
https://amnhesia.github.io/notaria-olivera-dolmos/?ver=tramites

Si su consulta es sobre otro tema, le responderemos por este chat en horario de atención.
```

**Mensaje de ausencia** (fuera del horario de atención):

```
En este momento la notaría está cerrada. Atendemos de lunes a viernes de 9:00 a. m. a 1:00 p. m. y de
2:30 p. m. a 6:00 p. m., y los sábados de 9:00 a. m. a 1:00 p. m.

Puede revisar los requisitos de su trámite aquí:
https://amnhesia.github.io/notaria-olivera-dolmos/?ver=tramites

Le responderemos apenas volvamos a atender.
```

## Archivos

| Archivo | Para qué |
|---|---|
| `lib/bot_whatsapp.dart` | Qué responde el bot y cuándo calla (usa `lib/asistente_logica.dart`, el mismo del asistente de la página). |
| `bot/cerebro.dart` | Puente para usar esa lógica desde el servidor. |
| `bot/src/worker.js` | El servidor: recibe los avisos de WhatsApp, comprueba la firma y envía la respuesta. |
| `bot/wrangler.toml` | Configuración de Cloudflare (modo, pausa). |
| `bot/simular.mjs` | Simulador para conversar en la terminal. |
| `bot/pruebas/`, `test/bot_whatsapp_test.dart` | Pruebas automáticas. |
| `.github/workflows/bot.yml` | Prueba y publica el bot. |

# Notaría Jonathan Olivera Dolmos · Sitio web

Sitio web informativo en **Flutter Web** de la Notaría Jonathan Olivera Dolmos
(Jirón Tacna 104, Sicuani - Canchis - Cusco).

Orden de la página:

1. Portada: el sello de la notaría en grande (al bajar se desliza al otro lado y queda de
   fondo), el nombre en cobre con "Notario de Sicuani" debajo (como en la tarjeta de presentación), el buscador, los trámites más consultados y una franja con dirección,
   horario y WhatsApp. Ocupa justo el alto de la pantalla. Al costado, detrás del sello, un video
   de Sicuani desde el aire como fondo decorativo.
2. Trámites y requisitos: buscador y 62 trámites en 7 categorías. Cada trámite tiene
   "Consultar este trámite" (WhatsApp con el mensaje ya escrito) e "Imprimir requisitos",
   que abre una hoja con el logo y los requisitos lista para imprimir o guardar en PDF.
3. Horario en vivo (hora de Perú, se actualiza cada minuto): si está abierto, en refrigerio o cerrado,
   cuándo cierra o vuelve a abrir, la línea del día con la hora actual y el horario de la semana.
4. Ubicación: mapa de Google Maps con la notaría, puntos de interés cercanos y botón "Cómo llegar".
5. Lo demás: carrusel de entidades, biografía del notario, preguntas frecuentes (con una ventana en arco
   que muestra la Plaza de Armas del Cusco de noche, en video vertical) y pie de página.

Videos de fondo: son archivos propios en `web/videos/` (usados con autorización de sus autores, JAIJO y DRONE
CAPOS), sin sonido y en bucle. El de la portada se descarga junto con la página; el del arco, solo cuando el
visitante se acerca a esa sección. Mientras cargan se ve su imagen fija (`.jpg`); si el visitante tiene activado "reducir movimiento" o el ahorro de datos, queda solo esa imagen, igual que con
conexión lenta (2G/3G). En el celular se usa `sicuani-movil.mp4`, una versión de unos 2 MB.
La lógica está en `web/fondo_video.js` y el widget en `lib/video_fondo.dart`.

Para cambiarlos o volver a generarlos desde los originales:
`herramientas/preparar_videos.sh <sicuani_original> <cusco_original>` (necesita ffmpeg). Recorta el tramo,
comprime y crea `sicuani.mp4`, `sicuani.jpg`, `cusco.mp4` y `cusco.jpg`. En el de Sicuani también quita un
destello blanco del original (un fundido a blanco entre dos tomas) y une las tomas con un fundido suave. Si hay Python con `torch`
(`pip install torch numpy`), antes aumenta la resolución con IA (`herramientas/mejorar_videos.py`,
Real-ESRGAN): los originales de 640x360 pasan a 1280x720. En una computadora de 4 núcleos tarda unos 40 minutos.
Si se quita `archivo:` de `videoSicuani`/`videoCusco` en `lib/config.dart`, se vuelve a usar YouTube
(con `data-youtube="si"` en la etiqueta de `fondo_video.js` en `web/index.html`).

Páginas para buscadores: el texto de Flutter no lo pueden leer Google ni otros buscadores, así que al publicar se
crea una página sencilla por trámite (`tramites/compraventa-de-inmueble.html`), una lista (`tramites/`) y el
`sitemap.xml`. Salen de `lib/tramites.dart` con `dart run herramientas/paginas_tramites.dart build/web`; no se editan a mano.

Letra: Inter, reducida a los caracteres del español, en `assets/letras/` (`google_fonts` la usa en vez de descargarla).

Enlaces directos: cada trámite tiene su enlace (`?tramite=compraventa-de-inmueble`), que abre sus requisitos
al entrar. Aparece en la barra de direcciones al abrir un trámite y en el botón **Compartir**, que también envía
la lista completa por WhatsApp. `?ver=tramites` (o `horario`, `ubicacion`, `nosotros`, `preguntas`) baja a esa
sección, y `?ref=nombre` cuenta en las estadísticas de dónde llegó la visita (`llegada/nombre`).
La lógica está en `lib/enlaces.dart`.

Lista para marcar: en los requisitos de un trámite, la persona marca lo que ya tiene. Las marcas se guardan
solo en su navegador (`lib/marcas.dart`); no se envían a ningún lado. Si hay marcas, el botón
"Consultar este trámite" arma el mensaje de WhatsApp con dos listas, "Ya tengo" y "Me falta", para que el
personal sepa de inmediato qué orientar (`mensajeConsulta`, en `lib/marcas.dart`).

Búsqueda por situación: bajo el título de los trámites, el botón "Buscar por situación" pregunta "¿Cuál es
su situación?" ("Falleció un familiar y dejó bienes", "Mi hijo menor va a viajar"…) y muestra los trámites que
sirven para ese caso. Las situaciones y sus trámites se editan en `lib/situaciones.dart`; el título de cada
trámite debe estar escrito igual que en `lib/tramites.dart` (lo comprueba `flutter test`).

Explicación de términos: junto a cada requisito con una palabra poco conocida (minuta, CRI, vigencia de
poder, alcabala…) aparece un botón "¿Qué significa?" que explica qué es y dónde se consigue. Los textos están
en `lib/glosario.dart`; si corrige uno, revise que diga lo mismo que el asistente
(`lib/asistente_conocimiento.dart`). Para ocultarlas al público, cambie `explicacionesPublicadas` a `false` en
`lib/config.dart`; así solo se ven agregando `?vista=explicaciones` a la dirección.

Revisión automática diaria: cada mañana (6:23 a. m., hora de Perú) y después de cada publicación, GitHub
comprueba que el sitio funcione: que respondan la página, la aplicación, los videos, el cartel y la imagen para
compartir; que la página arranque en un navegador sin errores; que el video se reproduzca y que un enlace
directo abra los requisitos. Si algo falla (tras tres intentos), abre un aviso en la pestaña **Issues** del
repositorio, que GitHub envía por correo al dueño, y lo cierra solo cuando una revisión posterior sale bien.
Está en `.github/workflows/revision.yml` y `herramientas/revisar_sitio.mjs`. Para probarla a mano: pestaña
**Actions → Revisión diaria del sitio → Run workflow** (con la casilla "Probar el aviso" se simula un fallo).
GitHub pausa las revisiones programadas si el repositorio pasa 60 días sin cambios; avisa por correo y se
reactivan con un clic en esa misma pestaña.

Cartel con código QR: `web/cartel-qr.pdf` (A4, para imprimir y pegar en la notaría; también se descarga desde
la página agregando `cartel-qr.pdf` a la dirección). El código lleva a la lista de trámites con `?ref=cartel-qr`.
Para volver a generarlo (por ejemplo, con un dominio propio): `python3 herramientas/cartel_qr.py [dirección]`
(necesita `pip install segno` y, para el PDF, Chrome o Chromium).

Estadísticas de visitas (opcional): anónimas y sin cookies, con [GoatCounter](https://www.goatcounter.com)
(gratis para negocios pequeños). Cuentan las visitas, qué trámites se abren (`tramite/...`) y los clics en
WhatsApp, llamar, cómo llegar, correo, imprimir, compartir, atajos, buscador, asistente y si se usa la lista para marcar. Nunca envían lo que la persona
escribe (búsquedas o mensajes al asistente) ni datos personales. Para activarlas:
1. Cree una cuenta en <https://www.goatcounter.com/signup> y elija un código, por ejemplo `notariaolivera`
   (su panel quedará en `https://notariaolivera.goatcounter.com`).
2. Ponga ese código en `web/index.html`, en `data-codigo` de la etiqueta de `estadisticas.js`
   (ahora: `notariajhonathanolivera`, panel en <https://notariajhonathanolivera.goatcounter.com>).
3. Para que no se cuenten las visitas del personal, abra la página una vez con `?nocontar` al final de la
   dirección en cada navegador de la notaría (`?contar` lo revierte).
La lógica está en `web/estadisticas.js` (no carga código de terceros) y `lib/estadisticas.dart`.

Imagen al compartir el enlace (WhatsApp, Facebook): `web/compartir.jpg` (1200x630). Las etiquetas `og:` de
`web/index.html` llevan la dirección completa de la página; si se muda a un dominio propio, cámbielas ahí.

Asistente virtual (botón flotante sobre el de WhatsApp): responde al instante, sin servidor ni costo,
con los datos de la propia web: requisitos de los trámites (entiende palabras comunes como "vender mi casa"
o "herencia" y tolera errores de tipeo), los pasos de cada trámite, horario, ubicación, costos, tasas
registrales, impuestos y dudas frecuentes (firma, cónyuges, SUNARP, DNI, etc.). Ofrece ver o imprimir los
requisitos y, cuando hace falta, deriva a WhatsApp. Por privacidad, nunca da datos personales del notario,
del equipo ni de otras personas. La lógica está en `lib/asistente_logica.dart`, el conocimiento general y los
pasos en `lib/asistente_conocimiento.dart`, y sus pruebas en `test/asistente_test.dart` (`flutter test`).

Bot de WhatsApp (carpeta `bot/`, **construido y probado, pero aún apagado**): responde por WhatsApp lo mismo que
el asistente de la página (requisitos completos de los 62 trámites, pasos, horario, ubicación), con la misma lógica
y los mismos datos. Se calla 12 horas en un chat cuando escribe una persona de la notaría o cuando el cliente pide
que le atienda una persona, y no guarda mensajes ni números. Opcionalmente, una inteligencia artificial (Gemini,
de Google, o Claude, de Anthropic) limitada a la información de la página responde las preguntas concretas que el bot no sabe contestar,
y si no está segura deja la consulta para una persona. Para encenderlo hacen falta una cuenta de Cloudflare
(gratis) y el número conectado a WhatsApp Business Platform, de Meta: los pasos, los costos y cómo probarlo sin
WhatsApp están en [`bot/LEEME.md`](bot/LEEME.md).

El encabezado tiene un menú desplegable en "Trámites" con el catálogo de los más solicitados
(se editan en `_destacados`, en `lib/main.dart`). Además hay un botón flotante de WhatsApp.

## Cómo editar

| Qué cambiar | Archivo |
|---|---|
| Número de WhatsApp, dirección, mapa y puntos de interés | `lib/config.dart` |
| Trámites y requisitos | `lib/tramites.dart` |
| Respuestas y palabras que entiende el asistente | `lib/asistente_logica.dart` |
| Dudas generales y pasos de cada trámite (asistente) | `lib/asistente_conocimiento.dart` |
| Preguntas frecuentes | `lib/config.dart` (`preguntasFrecuentes`) |
| Horario de atención y feriados | `lib/config.dart` (`Horario.tramos`, `Horario.feriados`) |
| Videos de fondo (cuál y qué tramo se repite) | `lib/config.dart` (`videoSicuani`, `videoCusco`) |
| Foto del notario | `assets/img/notario.jpg` (vertical 3:4) |
| Imagen al compartir el enlace | `web/compartir.jpg` (1200x630) |
| Código de las estadísticas | `web/index.html` (`data-codigo`) |
| Cartel con código QR | `herramientas/cartel_qr.py` → `web/cartel-qr.pdf` |
| Situaciones de la "Búsqueda por situación" | `lib/situaciones.dart` |
| Explicaciones de términos ("¿Qué significa?") | `lib/glosario.dart`; se publican con `explicacionesPublicadas` en `lib/config.dart` |
| Qué comprueba la revisión diaria | `herramientas/revisar_sitio.mjs` |
| Cómo responde el bot de WhatsApp y cuándo calla | `lib/bot_whatsapp.dart` (guía: `bot/LEEME.md`) |
| Reglas de la inteligencia artificial del bot | `lib/bot_ia.dart`; modelo, esfuerzo y topes en `bot/wrangler.toml` |
| Dirección pública de la página (enlaces que envía el bot) | `lib/config.dart` (`Config.sitio`) |
| Colores (paleta del brandboard) y tipografía | `lib/theme.dart` |
| Logo, isotipo, greca y sello | `assets/svg/`, `assets/img/` |
| Textos de cada sección | `lib/sections.dart` |

Tipografía: el brandboard y la tarjeta de presentación indican **Helvetica Neue** (títulos en negrita, textos en
fina). Es una fuente de pago que no se puede incrustar en una web sin licencia, así que el sitio usa **Inter**, su
equivalente libre más parecido. Si la notaría compra la licencia web de Helvetica Neue, se cambia en un solo lugar:
`T.fuente` y `T.tema`, en `lib/theme.dart`. La hoja para imprimir (`lib/imprimir.dart`), el cartel
(`herramientas/cartel_qr.py`) y la imagen para compartir usan la misma letra.

Para mover el pin del mapa: en Google Maps haga clic derecho sobre el local,
copie las dos cifras (latitud, longitud) y péguelas en `Config.consultaMapa`.
Si la notaría tiene ficha en Google Maps, puede poner su nombre en su lugar.

## Publicación

Cada cambio que se sube a la rama `main` se compila y publica solo en
GitHub Pages (ver `.github/workflows/deploy.yml`).

Cuando cambian los trámites o el bot, `.github/workflows/bot.yml` prueba el bot de WhatsApp y, si ya están
guardadas sus claves, lo vuelve a publicar para que responda igual que la página.

## Probar en su computadora

```bash
flutter pub get
flutter run -d chrome
```

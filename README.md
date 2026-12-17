# Notaría Jonathan Olivera Dolmos · Sitio web

Sitio web informativo en **Flutter Web** de la Notaría Jonathan Olivera Dolmos
(Jirón Bolognesi 136, Sicuani - Canchis - Cusco).

Orden de la página:

1. Portada: el sello de la notaría en grande (al bajar se desliza al otro lado y queda de
   fondo), el nombre, el buscador, los trámites más consultados y una franja con dirección,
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

Videos de fondo: son archivos propios en `web/videos/` (usados con autorización de sus autores; el crédito va en
el pie de página), sin sonido y en bucle. El de la portada se descarga junto con la página; el del arco, solo
cuando el visitante se acerca a esa sección. Mientras cargan se ve su imagen fija (`.jpg`); si el visitante tiene
activado "reducir movimiento" o el ahorro de datos, queda solo esa imagen.
La lógica está en `web/fondo_video.js` y el widget en `lib/video_fondo.dart`.

Para cambiarlos o volver a generarlos desde los originales:
`herramientas/preparar_videos.sh <sicuani_original> <cusco_original>` (necesita ffmpeg). Recorta el tramo,
comprime y crea `sicuani.mp4`, `sicuani.jpg`, `cusco.mp4` y `cusco.jpg`. Si hay Python con `torch`
(`pip install torch numpy`), antes aumenta la resolución con IA (`herramientas/mejorar_videos.py`,
Real-ESRGAN): los originales de 640x360 pasan a 1280x720. En una computadora de 4 núcleos tarda unos 40 minutos.
Si se quita `archivo:` de `videoSicuani`/`videoCusco` en `lib/config.dart`, se vuelve a usar YouTube
(con `data-youtube="si"` en la etiqueta de `fondo_video.js` en `web/index.html`).

Enlaces directos: cada trámite tiene su enlace (`?tramite=compraventa-de-inmueble`), que abre sus requisitos
al entrar. Aparece en la barra de direcciones al abrir un trámite y en el botón **Compartir**, que también envía
la lista completa por WhatsApp. `?ver=tramites` (o `horario`, `ubicacion`, `nosotros`, `preguntas`) baja a esa
sección, y `?ref=nombre` cuenta en las estadísticas de dónde llegó la visita (`llegada/nombre`).
La lógica está en `lib/enlaces.dart`.

Lista para marcar: en los requisitos de un trámite, la persona marca lo que ya tiene. Las marcas se guardan
solo en su navegador (`lib/marcas.dart`); no se envían a ningún lado.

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
| Colores (paleta del brandboard) y tipografía Epilogue | `lib/theme.dart` |
| Logo, isotipo, greca y sello | `assets/svg/`, `assets/img/` |
| Textos de cada sección | `lib/sections.dart` |

Para mover el pin del mapa: en Google Maps haga clic derecho sobre el local,
copie las dos cifras (latitud, longitud) y péguelas en `Config.consultaMapa`.
Si la notaría tiene ficha en Google Maps, puede poner su nombre en su lugar.

## Publicación

Cada cambio que se sube a la rama `main` se compila y publica solo en
GitHub Pages (ver `.github/workflows/deploy.yml`).

## Probar en su computadora

```bash
flutter pub get
flutter run -d chrome
```

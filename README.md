# Notaría Jonathan Olivera Dolmos · Sitio web

Sitio web informativo en **Flutter Web** de la Notaría Jonathan Olivera Dolmos
(Jirón Bolognesi 136, Sicuani - Canchis - Cusco).

Orden de la página:

1. Portada: el sello de la notaría en grande (con un anillo de texto que gira), el nombre,
   el buscador, los trámites más consultados y los datos de contacto.
2. Trámites y requisitos: buscador y 62 trámites en 7 categorías, cada uno con su botón
   "Consultar este trámite" que abre WhatsApp con el mensaje ya escrito.
3. Horario: horario semanal con aviso de "Abierto / Cerrado ahora" (hora de Perú).
4. Ubicación: mapa de Google Maps con la notaría, puntos de interés cercanos y botón "Cómo llegar".
5. Lo demás: carrusel de entidades, biografía del notario, preguntas frecuentes y pie de página.

Además, un botón flotante de WhatsApp en toda la página.

## Cómo editar

| Qué cambiar | Archivo |
|---|---|
| Número de WhatsApp, dirección, mapa y puntos de interés | `lib/config.dart` |
| Trámites y requisitos | `lib/tramites.dart` |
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

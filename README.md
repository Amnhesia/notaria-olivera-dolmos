# Notaría Jonathan Olivera Dolmos · Sitio web

Sitio web informativo en **Flutter Web** de la Notaría Jonathan Olivera Dolmos
(Jirón Bolognesi 136, Sicuani - Canchis - Cusco).

- Buscador de trámites y 22 trámites con sus requisitos, por categoría.
- Botón "Consultar este trámite" que abre WhatsApp con el mensaje ya escrito.
- Horario semanal con aviso de "Abierto / Cerrado ahora" (hora de Perú).
- Preguntas frecuentes.
- Mapa interactivo (OpenStreetMap) con el pin de la notaría y botón "Cómo llegar".
- Botón flotante de WhatsApp.

## Cómo editar

| Qué cambiar | Archivo |
|---|---|
| Número de WhatsApp, dirección, ubicación del pin | `lib/config.dart` |
| Trámites y requisitos | `lib/tramites.dart` |
| Colores (paleta del brandboard) y tipografía Epilogue | `lib/theme.dart` |
| Logo, isotipo, greca y sello | `assets/svg/`, `assets/img/` |
| Textos de cada sección | `lib/sections.dart` |

Para mover el pin del mapa: en Google Maps haga clic derecho sobre el local,
copie las dos cifras (latitud, longitud) y péguelas en `Config.ubicacion`.

## Publicación

Cada cambio que se sube a la rama `main` se compila y publica solo en
GitHub Pages (ver `.github/workflows/deploy.yml`).

## Probar en su computadora

```bash
flutter pub get
flutter run -d chrome
```

// Mapa de Google Maps insertado (iframe), como en la web de referencia:
// muestra los puntos de interés del entorno y el botón "Ver mapa más grande".
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

class MapaGoogle extends StatefulWidget {
  const MapaGoogle({super.key, required this.url});
  final String url;
  @override
  State<MapaGoogle> createState() => _MapaGoogleState();
}

class _MapaGoogleState extends State<MapaGoogle> {
  static const _tipo = 'mapa-google';
  static bool _registrado = false;
  static web.HTMLIFrameElement? _iframe;
  static String _urlInicial = '';

  @override
  void initState() {
    super.initState();
    _urlInicial = widget.url;
    if (!_registrado) {
      _registrado = true;
      ui_web.platformViewRegistry.registerViewFactory(_tipo, (int _) {
        final f = web.HTMLIFrameElement()
          ..src = _urlInicial
          ..title = 'Mapa de ubicación de la notaría'
          ..loading = 'lazy'
          ..referrerPolicy = 'no-referrer-when-downgrade'
          ..allowFullscreen = true;
        f.style
          ..border = '0'
          ..width = '100%'
          ..height = '100%';
        _iframe = f;
        return f;
      });
    }
  }

  @override
  void didUpdateWidget(MapaGoogle old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _iframe?.src = widget.url;
  }

  @override
  Widget build(BuildContext context) => const HtmlElementView(viewType: _tipo);
}

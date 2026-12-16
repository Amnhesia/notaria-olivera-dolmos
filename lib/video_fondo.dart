// Video decorativo de fondo (archivo propio o YouTube; sin controles ni sonido, en
// bucle). La lógica está en web/fondo_video.js: el video aparece solo mientras se
// reproduce; si no carga, se ve el diseño de siempre.
import 'dart:convert';
import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import 'config.dart';

@JS('videoFondo')
external void _videoFondo(web.HTMLElement caja, String opciones);

class VideoFondo extends StatelessWidget {
  const VideoFondo({
    super.key,
    required this.video,
    this.zoom = 1.2,
    this.foco = const Offset(.5, .5),
    this.mascaras = const [],
    this.arco = false,
    this.filtro,
    this.velo,
    this.credito,
    this.posCredito = 'abajo',
    this.colorCredito,
    this.retraso = 0,
    this.espera,
    this.altoMax = 720,
  });

  final VideoDecorativo video;

  /// Zoom extra sobre el recorte "cover" (oculta los bordes del reproductor).
  final double zoom;

  /// Punto del video que queda centrado al recortar (0..1 en cada eje).
  final Offset foco;

  /// Degradados CSS usados como máscara para difuminar los bordes.
  final List<String> mascaras;

  /// Recorta en forma de arco (parte superior en semicírculo).
  final bool arco;
  final String? filtro, velo, credito, colorCredito;

  /// 'abajo' (centrado) o 'lado' (vertical, en el borde derecho).
  final String posCredito;

  /// Milisegundos de espera antes de cargar el reproductor.
  final int retraso;

  /// Milisegundos que espera, ya reproduciéndose, antes de aparecer (null: lo normal).
  final int? espera;

  /// Alto máximo (en píxeles reales) con que se dibuja el reproductor: menos es más rápido.
  final int altoMax;

  String get _opciones => jsonEncode({
    'archivo': ?video.archivo,
    'poster': ?video.poster,
    'id': video.id,
    'inicio': video.inicio,
    'fin': video.fin,
    'proporcion': video.proporcion,
    'zoom': zoom,
    'focoX': foco.dx,
    'focoY': foco.dy,
    'mascaras': mascaras,
    'arco': arco,
    'filtro': ?filtro,
    'velo': ?velo,
    'credito': ?credito,
    'posCredito': posCredito,
    'colorCredito': ?colorCredito,
    'retraso': retraso,
    'espera': ?espera,
    'altoMax': altoMax,
  });

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: HtmlElementView.fromTagName(
        tagName: 'div',
        onElementCreated: (Object e) {
          try {
            _videoFondo(e as web.HTMLElement, _opciones);
          } catch (_) {
            // Sin el script de videos la página se ve igual, solo sin el fondo.
          }
        },
      ),
    ),
  );
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'mapa_google.dart';
import 'models.dart';
import 'theme.dart';
import 'tramites.dart';
import 'widgets.dart';

bool esMovil(BuildContext c) => MediaQuery.sizeOf(c).width < 700;
bool esEscritorio(BuildContext c) => MediaQuery.sizeOf(c).width >= 1000;
double padSeccion(BuildContext c) => esMovil(c) ? 72 : 120;

// ═════════════════════════════ PORTADA ═════════════════════════════
class Portada extends StatelessWidget {
  const Portada({super.key, required this.onBuscar, required this.onVerTramites});
  final ValueChanged<String> onBuscar;
  final VoidCallback onVerTramites;

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final alto = MediaQuery.sizeOf(context).height;
    final amplio = MediaQuery.sizeOf(context).width >= 1280;
    final esc = esEscritorio(context);
    final ancho = MediaQuery.sizeOf(context).width;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A3A2B), C.cafe, Color(0xFF2B231C)],
          stops: [0, .55, 1],
        ),
      ),
      constraints: BoxConstraints(minHeight: m ? 0 : math.max(720, alto - 80)),
      child: Stack(
        children: [
          // Fondo propio con los colores de la marca: trama de grecas, luz cobre y sello gigante.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: const AssetImage('assets/img/trama.png'),
                  repeat: ImageRepeat.repeat,
                  scale: 2,
                  opacity: .04,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: m ? const Alignment(1.1, -.9) : const Alignment(.6, -.2),
                  radius: m ? 1.1 : .85,
                  colors: [C.cobre.withValues(alpha: .30), C.cobre.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, cons) {
                  final caja = math.min(ancho, 1200.0);
                  final pad = ancho < 600 ? 22.0 : 40.0;
                  final izquierda = (ancho - caja) / 2 + pad;
                  final double d, cx, cy;
                  if (esc) {
                    final hueco = amplio ? 64.0 : 40.0;
                    final colTexto = caja - 2 * pad - hueco - (amplio ? 450 : 400);
                    cx = izquierda + colTexto * .42;
                    // El anillo no debe cruzar hacia la columna de la trayectoria.
                    final radioMax = izquierda + colTexto + hueco * .5 - cx;
                    d = math.min(math.min(cons.maxHeight * .96, 2 * radioMax), 860);
                    cy = (cons.maxHeight - 110) / 2 + 8;
                  } else {
                    d = m ? 520 : 640;
                    cx = ancho * .9;
                    cy = m ? 250 : 320;
                  }
                  return Stack(
                    children: [
                      Positioned(
                        left: cx - d / 2,
                        top: cy - d / 2,
                        width: d,
                        height: d,
                        child: SelloGigante(diametro: d, tenue: !esc),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [C.cafe.withValues(alpha: 0), const Color(0xFF2B231C).withValues(alpha: .6)],
                  stops: const [.6, 1],
                ),
              ),
            ),
          ),
          const Positioned(left: 0, right: 0, top: 0, child: Greca(alto: 12, opacidad: .5)),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Contenedor(
                child: Padding(
                  padding: EdgeInsets.only(top: m ? 56 : 96, bottom: m ? 48 : 80),
                  child: esc
                      ? Row(
                          children: [
                            Expanded(
                              child: Aparecer(
                                child: _TextoPortada(onBuscar: onBuscar, onVerTramites: onVerTramites),
                              ),
                            ),
                            SizedBox(width: amplio ? 64 : 40),
                            SizedBox(
                              width: amplio ? 450 : 400,
                              child: const Aparecer(retraso: 250, child: Trayectoria()),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Aparecer(
                              child: _TextoPortada(onBuscar: onBuscar, onVerTramites: onVerTramites),
                            ),
                            SizedBox(height: m ? 48 : 64),
                            const Aparecer(retraso: 250, child: Trayectoria()),
                          ],
                        ),
                ),
              ),
              const Aparecer(retraso: 300, child: _FranjaDatos()),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sello de la notaría en grande, de fondo, con un anillo de texto que gira despacio.
class SelloGigante extends StatefulWidget {
  const SelloGigante({super.key, required this.diametro, this.tenue = false});
  final double diametro;
  final bool tenue;
  @override
  State<SelloGigante> createState() => _SelloGiganteState();
}

class _SelloGiganteState extends State<SelloGigante> with SingleTickerProviderStateMixin {
  late final AnimationController _giro = AnimationController(vsync: this, duration: const Duration(seconds: 140));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respeta la preferencia de "reducir movimiento" del sistema.
    if (MediaQuery.of(context).disableAnimations) {
      _giro.stop();
    } else if (!_giro.isAnimating) {
      _giro.repeat();
    }
  }

  @override
  void dispose() {
    _giro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.diametro;
    final t = widget.tenue;
    return RepaintBoundary(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  C.cobre.withValues(alpha: t ? .08 : .14),
                  C.cobre.withValues(alpha: 0),
                ],
                stops: const [0, .72],
              ),
            ),
          ),
          CustomPaint(
            size: Size(d, d),
            painter: _AnilloTexto(giro: _giro, alfa: t ? .16 : .32),
          ),
          Marca.sello(alto: d * .64, opacidad: t ? .07 : .11),
        ],
      ),
    );
  }
}

class _AnilloTexto extends CustomPainter {
  _AnilloTexto({required this.giro, required this.alfa}) : super(repaint: giro);
  final Animation<double> giro;
  final double alfa;

  static const _texto =
      'NOTARÍA JONATHAN OLIVERA DOLMOS   ·   SICUANI · CANCHIS · CUSCO   ·   '
      'TU TRANQUILIDAD, NUESTRA RESPONSABILIDAD   ·   ';

  List<TextPainter>? _letras;
  double _tam = 0;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = size.center(Offset.zero);
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = C.cobre.withValues(alpha: alfa * .8);
    canvas.drawCircle(c, r * .985, linea);
    canvas.drawCircle(c, r * .875, linea);

    final rt = r * .93;
    if (_letras == null || _tam != size.width) {
      _tam = size.width;
      final fs = (r * .042).clamp(10.0, 17.0);
      final estilo = T
          .etiqueta(
            color: C.cobre.withValues(alpha: alfa),
            size: fs,
          )
          .copyWith(letterSpacing: 0);
      _letras = [
        for (final ch in _texto.split(''))
          TextPainter(
            text: TextSpan(text: ch, style: estilo),
            textDirection: TextDirection.ltr,
          )..layout(),
      ];
    }
    final letras = _letras!;
    final total = letras.fold<double>(0, (a, l) => a + l.width);
    final espacio = (2 * math.pi * rt - total) / letras.length;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(giro.value * 2 * math.pi);
    var ang = -math.pi / 2;
    for (final l in letras) {
      final th = ang + (l.width / 2) / rt;
      canvas.save();
      canvas.rotate(th + math.pi / 2);
      l.paint(canvas, Offset(-l.width / 2, -rt - l.height / 2));
      canvas.restore();
      ang += (l.width + espacio) / rt;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AnilloTexto old) => old.alfa != alfa;
}

/// Trayectoria del notario (datos de su currículum): retrato en arco y hitos.
class Trayectoria extends StatelessWidget {
  const Trayectoria({super.key});

  static const _hitos = [
    ('2022', 'Maestro en Derecho Notarial', 'Universidad Inca Garcilaso de la Vega'),
    ('2022', 'Autor en Gaceta Notarial', '«El lavado de activos y su incidencia en la función notarial»'),
    ('2019–23', 'Abogado en notaría', 'Notaría Olivera Umeres, asistente desde 2014'),
    ('2015–18', 'Técnico registral', 'SUNARP · Registros Públicos'),
    ('2014', 'Abogado colegiado', 'Pontificia Universidad Católica del Perú'),
    ('+25', 'Cursos y diplomados', 'Derecho notarial y registral: SUNARP y Colegios de Notarios'),
  ];

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final amplio = MediaQuery.sizeOf(context).width >= 1280;
    final fw = m ? 132.0 : (amplio ? 186.0 : 160.0);

    final retrato = SizedBox(
      width: fw + 16,
      height: fw * 4 / 3 + 16,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // contorno desplazado (eco del arco del logo)
          Positioned(
            left: 14,
            top: 14,
            child: _Arco(ancho: fw, alto: fw * 4 / 3, borde: C.cobre.withValues(alpha: .45)),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(fw / 2)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 30, offset: const Offset(0, 16))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(fw / 2)),
                child: Image.asset(
                  'assets/img/notario.jpg',
                  width: fw,
                  height: fw * 4 / 3,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -.5),
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
          // sello sobre el retrato
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: m ? 46 : 56,
              height: m ? 46 : 56,
              padding: EdgeInsets.all(m ? 9 : 11),
              decoration: BoxDecoration(
                color: C.cafe,
                shape: BoxShape.circle,
                border: Border.all(color: C.cobre, width: 1.2),
              ),
              child: Marca.isotipo(color: C.cobre),
            ),
          ),
        ],
      ),
    );

    final datos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('TRAYECTORIA', style: T.etiqueta(color: C.cobre, size: 10.5)),
        const SizedBox(height: 12),
        Text(
          'Jonathan',
          style: T.display(m ? 24 : 29, color: C.crema, w: FontWeight.w300, height: 1.08),
        ),
        Text(
          'Olivera Dolmos',
          style: T.display(m ? 24 : 29, color: C.crema, w: FontWeight.w300, height: 1.08),
        ),
        const SizedBox(height: 10),
        Text('Notario de Sicuani', style: T.cuerpo(m ? 14.5 : 15.5, color: C.cobre, italic: true, height: 1.3)),
        const SizedBox(height: 14),
        const Greca(alto: 7, ancho: 54),
        const SizedBox(height: 14),
        for (final c in const ['Abogado · PUCP', 'Maestro en Derecho Notarial'])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(c, style: T.cuerpo(13, color: C.cremaSuave.withValues(alpha: .9), height: 1.4)),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            retrato,
            SizedBox(width: m ? 18 : 26),
            Expanded(
              child: Padding(padding: const EdgeInsets.only(bottom: 16), child: datos),
            ),
          ],
        ),
        SizedBox(height: m ? 34 : 40),
        LayoutBuilder(
          builder: (context, c) {
            const gap = 26.0;
            final w = (c.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: 4,
              children: [
                for (final h in _hitos)
                  SizedBox(
                    width: w,
                    child: _Hito(h: h),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Arco (rectángulo con la parte superior en semicírculo), solo contorno.
class _Arco extends StatelessWidget {
  const _Arco({required this.ancho, required this.alto, required this.borde});
  final double ancho, alto;
  final Color borde;
  @override
  Widget build(BuildContext context) => Container(
    width: ancho,
    height: alto,
    decoration: BoxDecoration(
      border: Border.all(color: borde),
      borderRadius: BorderRadius.vertical(top: Radius.circular(ancho / 2)),
    ),
  );
}

class _Hito extends StatelessWidget {
  const _Hito({required this.h});
  final (String, String, String) h;
  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 22, height: 1.5, color: C.cobre),
              Expanded(child: Container(height: 1, color: C.crema.withValues(alpha: .12))),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            h.$1,
            style: T.display(m ? 22 : 26, color: C.cobre, w: FontWeight.w200, height: 1),
          ),
          const SizedBox(height: 8),
          Text(
            h.$2,
            style: T.cuerpo(m ? 13.5 : 14.5, color: C.crema, w: FontWeight.w500, height: 1.3),
          ),
          const SizedBox(height: 3),
          Text(h.$3, style: T.cuerpo(m ? 12 : 12.5, color: C.cremaSuave.withValues(alpha: .78), height: 1.45)),
        ],
      ),
    );
  }
}

class _TextoPortada extends StatefulWidget {
  const _TextoPortada({required this.onBuscar, required this.onVerTramites});
  final ValueChanged<String> onBuscar;
  final VoidCallback onVerTramites;
  @override
  State<_TextoPortada> createState() => _TextoPortadaState();
}

class _TextoPortadaState extends State<_TextoPortada> {
  final ctrl = TextEditingController();
  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _buscar() => widget.onBuscar(ctrl.text.trim());

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final ancho = MediaQuery.sizeOf(context).width;
    final tit = m ? 46.0 : (ancho >= 1280 ? 74.0 : (ancho >= 1000 ? 58.0 : 66.0));
    final iso = m ? 58.0 : 76.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo y nombre de la notaría
        Row(
          children: [
            Marca.isotipo(alto: iso, color: C.cobre),
            SizedBox(width: m ? 16 : 22),
            Container(width: 1, height: iso * .8, color: C.cobre.withValues(alpha: .5)),
            SizedBox(width: m ? 16 : 22),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NOTARÍA',
                    style: T.etiqueta(color: C.cobre, size: m ? 13 : 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sicuani  ·  Canchis  ·  Cusco',
                    style: T.cuerpo(m ? 13 : 14, color: C.cremaSuave.withValues(alpha: .85), height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: m ? 26 : 34),
        Text('Jonathan', style: T.display(tit, color: C.crema, height: 1.02)),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) =>
              const LinearGradient(colors: [Color(0xFFF4D3A2), C.cobre, Color(0xFFE9AE6E)], stops: [0, .6, 1]).createShader(r),
          child: Text(
            'Olivera Dolmos',
            style: T.display(tit, color: Colors.white, italic: true, w: FontWeight.w300, height: 1.08),
          ),
        ),
        SizedBox(height: m ? 24 : 30),
        Row(
          children: [
            const Greca(alto: 10, ancho: 74),
            const SizedBox(width: 16),
            Flexible(
              child: Text(
                'Tu tranquilidad, nuestra responsabilidad',
                style: T.cuerpo(m ? 16 : 18, color: C.cobre, italic: true, height: 1.3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Atención notarial formal, confiable y cercana en Sicuani. '
          'Revise los requisitos de su trámite y consúltenos por WhatsApp antes de venir.',
          style: T.cuerpo(m ? 15.5 : 17, color: C.cremaSuave, height: 1.7),
        ),
        const SizedBox(height: 36),
        Container(
          height: 60,
          padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
          decoration: BoxDecoration(
            color: C.papel,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 30, offset: const Offset(0, 14))],
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: C.cobreTexto, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: ctrl,
                  onSubmitted: (_) => _buscar(),
                  cursorColor: C.cobre,
                  style: T.cuerpo(16, color: C.cafe, height: 1.3),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: m ? '¿Qué trámite necesita?' : '¿Qué trámite necesita? Ej.: compraventa, poder…',
                    hintStyle: T.cuerpo(15.5, color: C.cafeTexto.withValues(alpha: .75), height: 1.3),
                  ),
                ),
              ),
              Boton(texto: 'Buscar', estilo: EstiloBoton.cafe, compacto: true, onTap: _buscar),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            Boton(
              texto: 'Consultar por WhatsApp',
              onTap: () => abrir(whatsappUri('Hola, Notaría Jonathan Olivera Dolmos. Quisiera hacer una consulta sobre un trámite.')),
            ),
            Boton(
              texto: 'Ver trámites y requisitos',
              estilo: EstiloBoton.bordeClaro,
              icon: Icons.south_rounded,
              onTap: widget.onVerTramites,
            ),
          ],
        ),
      ],
    );
  }
}

class _FranjaDatos extends StatelessWidget {
  const _FranjaDatos();
  @override
  Widget build(BuildContext context) {
    final esc = esEscritorio(context);
    final items = [
      _DatoFranja(icon: Icons.location_on_outlined, titulo: Config.direccion, sub: Config.ciudad),
      const _DatoFranja(
        icon: Icons.schedule_outlined,
        titulo: 'Lun. a vie. 9:00 – 13:00 · 14:30 – 18:00',
        sub: 'Sábados 9:00 – 13:00',
        extra: Padding(padding: EdgeInsets.only(top: 6), child: EstadoAtencion(sobreOscuro: true)),
      ),
      _DatoFranja(
        iconWidget: const WaIcon(color: C.cobre, size: 21),
        titulo: 'WhatsApp ${Config.whatsappVisible}',
        sub: 'Teléfono ${Config.telefonoVisible}',
        onTap: () => abrir(whatsappUri(Config.mensajeGeneral)),
      ),
    ];
    return Container(
      decoration: BoxDecoration(
        color: C.cafe.withValues(alpha: .82),
        border: Border(top: BorderSide(color: C.cobre.withValues(alpha: .35))),
      ),
      child: Contenedor(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 26),
          child: esc
              ? IntrinsicHeight(
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0)
                          Container(width: 1, margin: const EdgeInsets.symmetric(horizontal: 32), color: C.crema.withValues(alpha: .15)),
                        Expanded(child: items[i]),
                      ],
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0)
                        Container(height: 1, margin: const EdgeInsets.symmetric(vertical: 16), color: C.crema.withValues(alpha: .12)),
                      items[i],
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _DatoFranja extends StatelessWidget {
  const _DatoFranja({this.icon, this.iconWidget, required this.titulo, required this.sub, this.extra, this.onTap});
  final IconData? icon;
  final Widget? iconWidget;
  final String titulo, sub;
  final Widget? extra;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final contenido = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        iconWidget ?? Icon(icon, color: C.cobre, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: T.cuerpo(15.5, color: C.crema, w: FontWeight.w500, height: 1.4),
              ),
              Text(sub, style: T.cuerpo(14, color: C.cremaSuave.withValues(alpha: .85), height: 1.5)),
              ?extra,
            ],
          ),
        ),
      ],
    );
    if (onTap == null) return contenido;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: contenido),
    );
  }
}

// ═════════════════════════════ TRÁMITES ═════════════════════════════
class SeccionTramites extends StatefulWidget {
  const SeccionTramites({super.key, required this.busqueda});
  final ValueNotifier<String> busqueda;
  @override
  State<SeccionTramites> createState() => _SeccionTramitesState();
}

class _SeccionTramitesState extends State<SeccionTramites> {
  Categoria? cat;
  bool todos = false;
  static const _inicial = 9;
  final ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.busqueda.addListener(_externa);
  }

  void _externa() => setState(() {
    ctrl.text = widget.busqueda.value;
    cat = null;
  });

  @override
  void dispose() {
    widget.busqueda.removeListener(_externa);
    ctrl.dispose();
    super.dispose();
  }

  static String _norm(String s) {
    const de = 'áéíóúüñÁÉÍÓÚÜÑ', a = 'aeiouunAEIOUUN';
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final i = de.indexOf(ch);
      b.write(i >= 0 ? a[i] : ch);
    }
    return b.toString().toLowerCase();
  }

  /// Coincide si están todas las palabras, o si coincide sin espacios ("compra venta" → "compraventa").
  static bool _coincide(String texto, String q) {
    final palabras = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (palabras.every(texto.contains)) return true;
    return texto.replaceAll(' ', '').contains(q.replaceAll(RegExp(r'\s+'), ''));
  }

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final q = _norm(ctrl.text.trim());
    final lista = tramites
        .where((t) => (cat == null || t.cat == cat) && (q.isEmpty || _coincide(_norm('${t.titulo} ${t.desc} ${t.req.join(' ')}'), q)))
        .toList();
    final recortar = !todos && lista.length > _inicial + 3;
    final visibles = recortar ? lista.take(_inicial).toList() : lista;

    return Container(
      color: C.papel,
      padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
      child: Contenedor(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const EncabezadoSeccion(
              etiqueta: 'Trámites y requisitos',
              titulo: '¿Qué trámite necesita realizar?',
              subtitulo: 'Seleccione un trámite para ver sus requisitos y consultarlo por WhatsApp con el mensaje ya escrito.',
            ),
            const SizedBox(height: 56),
            Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: C.linea)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                runSpacing: 18,
                spacing: 24,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Pestana(
                          texto: 'Todos',
                          activo: cat == null,
                          onTap: () => setState(() {
                            cat = null;
                            todos = false;
                          }),
                        ),
                        for (final c in Categoria.values)
                          _Pestana(
                            texto: c.corto,
                            activo: cat == c,
                            onTap: () => setState(() {
                              cat = c;
                              todos = false;
                            }),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      width: m ? double.infinity : 280,
                      child: TextField(
                        controller: ctrl,
                        onChanged: (_) => setState(() {}),
                        cursorColor: C.cobre,
                        style: T.cuerpo(15.5, color: C.cafe, height: 1.3),
                        decoration: InputDecoration(
                          hintText: 'Buscar trámite',
                          hintStyle: T.cuerpo(15, height: 1.3),
                          prefixIcon: const Icon(Icons.search_rounded, color: C.cobreTexto, size: 20),
                          suffixIcon: ctrl.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Limpiar',
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () => setState(ctrl.clear),
                                ),
                          filled: true,
                          fillColor: C.fondo,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(3),
                            borderSide: const BorderSide(color: C.linea),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(3),
                            borderSide: const BorderSide(color: C.cobre),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              lista.length == tramites.length ? '${lista.length} trámites disponibles' : '${lista.length} de ${tramites.length} trámites',
              style: T.cuerpo(13.5, w: FontWeight.w500),
            ),
            const SizedBox(height: 22),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: lista.isEmpty
                  ? _SinResultados(key: const ValueKey('vacio'), consulta: ctrl.text)
                  : Grilla(
                      key: ValueKey('$cat|$q'),
                      minAncho: 300,
                      maxCols: 3,
                      espacio: 24,
                      children: [for (final t in visibles) _TarjetaTramite(t: t)],
                    ),
            ),
            if (recortar) ...[
              const SizedBox(height: 36),
              Center(
                child: Boton(
                  texto: 'Ver los ${lista.length} trámites',
                  estilo: EstiloBoton.bordeOscuro,
                  icon: Icons.expand_more_rounded,
                  onTap: () => setState(() => todos = true),
                ),
              ),
            ],
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              decoration: const BoxDecoration(
                color: C.fondo,
                border: Border(left: BorderSide(color: C.cobre, width: 3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.verified_user_outlined, color: C.cobreTexto, size: 24),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: T.cuerpo(15),
                        children: [
                          TextSpan(
                            text: 'Importante. ',
                            style: T.cuerpo(15, color: C.cafe, w: FontWeight.w600),
                          ),
                          const TextSpan(
                            text:
                                'Los requisitos son referenciales y pueden variar según cada caso. '
                                'La documentación será evaluada por la Notaría: confirme por WhatsApp los documentos y el costo antes de venir.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pestana extends StatefulWidget {
  const _Pestana({required this.texto, required this.activo, required this.onTap});
  final String texto;
  final bool activo;
  final VoidCallback onTap;
  @override
  State<_Pestana> createState() => _PestanaState();
}

class _PestanaState extends State<_Pestana> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => h = true),
    onExit: (_) => setState(() => h = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(2, 12, 2, 14),
        margin: const EdgeInsets.only(right: 26),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: widget.activo ? C.cobre : (h ? C.linea : Colors.transparent), width: 2)),
        ),
        child: Text(
          widget.texto,
          style: T.cuerpo(
            15,
            color: widget.activo || h ? C.cafe : C.cafeTexto,
            w: widget.activo ? FontWeight.w600 : FontWeight.w400,
            height: 1.2,
          ),
        ),
      ),
    ),
  );
}

const iconosCat = {
  Categoria.escrituras: Icons.history_edu_outlined,
  Categoria.empresas: Icons.business_center_outlined,
  Categoria.familia: Icons.family_restroom_outlined,
  Categoria.poderes: Icons.handshake_outlined,
  Categoria.certificaciones: Icons.approval_outlined,
  Categoria.nocontenciosos: Icons.gavel_outlined,
  Categoria.vehicular: Icons.directions_car_outlined,
};

class _TarjetaTramite extends StatelessWidget {
  const _TarjetaTramite({required this.t});
  final Tramite t;
  @override
  Widget build(BuildContext context) {
    return TarjetaHover(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
      onTap: () => mostrarTramite(context, t),
      child: SizedBox(
        height: 222,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(iconosCat[t.cat], color: C.cobre, size: 26),
                const Spacer(),
                Text('${t.req.length} requisitos', style: T.cuerpo(12.5, w: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 22),
            Text(t.cat.nombre.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: T.etiqueta(size: 10.5)),
            const SizedBox(height: 8),
            Text(t.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: T.titulo(19.5)),
            const SizedBox(height: 10),
            Expanded(
              child: Text(t.desc, maxLines: 3, overflow: TextOverflow.ellipsis, style: T.cuerpo(14.5, height: 1.55)),
            ),
            Row(
              children: [
                Text(
                  'Ver requisitos',
                  style: T.cuerpo(14, color: C.cafe, w: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 16, color: C.cobre),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SinResultados extends StatelessWidget {
  const _SinResultados({super.key, required this.consulta});
  final String consulta;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      children: [
        Marca.isotipo(alto: 56),
        const SizedBox(height: 20),
        Text('No encontramos "$consulta" en la lista.', textAlign: TextAlign.center, style: T.titulo(19)),
        const SizedBox(height: 6),
        Text('Escríbanos y le orientamos sobre su caso.', textAlign: TextAlign.center, style: T.cuerpo(15.5)),
        const SizedBox(height: 22),
        Boton(
          texto: 'Consultarlo por WhatsApp',
          onTap: () => abrir(whatsappUri('Hola, Notaría Jonathan Olivera Dolmos. Quisiera consultar por el trámite: $consulta')),
        ),
      ],
    ),
  );
}

Future<void> mostrarTramite(BuildContext context, Tramite t) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar',
    barrierColor: C.cafe.withValues(alpha: .72),
    transitionDuration: const Duration(milliseconds: 320),
    transitionBuilder: (_, a, _, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: c,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(c),
          child: child,
        ),
      );
    },
    pageBuilder: (ctx, _, _) => _DialogoTramite(t: t),
  );
}

class _DialogoTramite extends StatelessWidget {
  const _DialogoTramite({required this.t});
  final Tramite t;
  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final pad = m ? 24.0 : 40.0;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(m ? 12 : 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 700, maxHeight: MediaQuery.sizeOf(context).height * .92),
          child: Material(
            color: C.papel,
            borderRadius: BorderRadius.circular(4),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: C.cafe,
                  child: Stack(
                    children: [
                      Positioned(right: -30, top: -20, child: Marca.sello(alto: 190, crema: true, opacidad: .07)),
                      Padding(
                        padding: EdgeInsets.fromLTRB(pad, 30, 16, 28),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(iconosCat[t.cat], color: C.cobre, size: 20),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: Text(t.cat.nombre.toUpperCase(), style: T.etiqueta(color: C.cobre, size: 11)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    t.titulo,
                                    style: T.display(m ? 26 : 34, color: C.crema, w: FontWeight.w300),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Cerrar',
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close_rounded, color: C.crema),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(pad, 28, pad, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.desc, style: T.cuerpo(16, height: 1.7)),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            Text('REQUISITOS', style: T.etiqueta()),
                            const SizedBox(width: 14),
                            const Expanded(child: Divider(color: C.linea, height: 1)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        for (var i = 0; i < t.req.length; i++)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              border: i == t.req.length - 1 ? null : const Border(bottom: BorderSide(color: C.linea)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    (i + 1).toString().padLeft(2, '0'),
                                    style: T.cuerpo(15, color: C.cobreTexto, w: FontWeight.w600),
                                  ),
                                ),
                                Expanded(
                                  child: Text(t.req[i], style: T.cuerpo(15.5, color: C.cafe, height: 1.55)),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                          decoration: const BoxDecoration(
                            color: C.fondo,
                            border: Border(left: BorderSide(color: C.cobre, width: 3)),
                          ),
                          child: Text.rich(
                            TextSpan(
                              style: T.cuerpo(14.5, height: 1.6),
                              children: [
                                TextSpan(
                                  text: 'Importante. ',
                                  style: T.cuerpo(14.5, color: C.cafe, w: FontWeight.w600),
                                ),
                                TextSpan(
                                  text:
                                      '${t.nota != null ? '${t.nota} ' : ''}'
                                      'La documentación será evaluada por la Notaría; según su caso podrían requerirse datos o documentos adicionales.',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            Boton(
                              texto: 'Consultar este trámite',
                              onTap: () => abrir(
                                whatsappUri(
                                  'Hola, Notaría Jonathan Olivera Dolmos. Quisiera información sobre el trámite de: *${t.titulo}*. ¿Me pueden indicar requisitos y costo?',
                                ),
                              ),
                            ),
                            Boton(texto: 'Cerrar', estilo: EstiloBoton.bordeOscuro, onTap: () => Navigator.of(context).pop()),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════ ENTIDADES (carrusel) ═════════════════════════════
class Entidades extends StatefulWidget {
  const Entidades({super.key});
  @override
  State<Entidades> createState() => _EntidadesState();
}

class _EntidadesState extends State<Entidades> with SingleTickerProviderStateMixin {
  // (archivo, nombre, enlace oficial o null)
  static const _lista = [
    ('sunarp', 'SUNARP', 'https://www.gob.pe/sunarp'),
    ('reniec', 'RENIEC', 'https://www.gob.pe/reniec'),
    ('sunat', 'SUNAT', 'https://www.sunat.gob.pe'),
    ('migraciones', 'Migraciones', 'https://www.gob.pe/migraciones'),
    ('elperuano', 'El Peruano', 'https://www.elperuano.pe'),
    ('colegio', 'Colegio de Notarios de Cusco y Madre de Dios', null),
  ];
  static const _anchoItem = 230.0;

  late final AnimationController _giro = AnimationController(vsync: this, duration: const Duration(seconds: 28))..repeat();

  @override
  void dispose() {
    _giro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    const total = _anchoItem * 6;
    final fila = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var k = 0; k < 3; k++)
          for (final e in _lista) _LogoEntidad(archivo: e.$1, nombre: e.$2, enlace: e.$3, ancho: _anchoItem),
      ],
    );
    return Container(
      color: C.fondo,
      padding: EdgeInsets.symmetric(vertical: m ? 56 : 76),
      child: Column(
        children: [
          Text('ENLACES DE INTERÉS', style: T.etiqueta(color: C.cobreTexto, size: 11.5)),
          const SizedBox(height: 10),
          Text(
            'Entidades con las que trabajamos a diario',
            textAlign: TextAlign.center,
            style: T.titulo(m ? 20 : 24, w: FontWeight.w400),
          ),
          const SizedBox(height: 14),
          const Greca(alto: 8, ancho: 60),
          SizedBox(height: m ? 30 : 40),
          MouseRegion(
            onEnter: (_) => _giro.stop(),
            onExit: (_) => _giro.repeat(),
            child: SizedBox(
              height: 112,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => const LinearGradient(
                  colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
                  stops: [0, .1, .9, 1],
                ).createShader(r),
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    maxWidth: double.infinity,
                    child: AnimatedBuilder(
                      animation: _giro,
                      builder: (_, child) => Transform.translate(offset: Offset(-_giro.value * total, 0), child: child),
                      child: fila,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoEntidad extends StatefulWidget {
  const _LogoEntidad({required this.archivo, required this.nombre, required this.enlace, required this.ancho});
  final String archivo, nombre;
  final String? enlace;
  final double ancho;
  @override
  State<_LogoEntidad> createState() => _LogoEntidadState();
}

class _LogoEntidadState extends State<_LogoEntidad> {
  bool hover = false;

  // Tono café monocromo de la marca; a color al pasar el cursor.
  static const _cafe = ColorFilter.matrix([
    0.16, 0.30, 0.06, 0, 24, //
    0.13, 0.25, 0.05, 0, 18, //
    0.10, 0.20, 0.04, 0, 12, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      'assets/img/entidades/${widget.archivo}.png',
      height: 62,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
    return MouseRegion(
      cursor: widget.enlace == null ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.enlace == null ? null : () => abrir(Uri.parse(widget.enlace!)),
        child: Tooltip(
          message: widget.nombre,
          child: Container(
            width: widget.ancho,
            padding: const EdgeInsets.symmetric(horizontal: 28),
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: C.cobre.withValues(alpha: .25))),
            ),
            alignment: Alignment.center,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: hover ? 1 : .72,
              child: hover ? img : ColorFiltered(colorFilter: _cafe, child: img),
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════ NOSOTROS ═════════════════════════════
class Nosotros extends StatelessWidget {
  const Nosotros({super.key});

  static const _servicios = [
    (
      Icons.verified_outlined,
      'Fe pública',
      'El notario da fe de la identidad de quienes firman, de su voluntad y de la legalidad de cada acto que autoriza.',
    ),
    (
      Icons.account_balance_outlined,
      'Listo para Registros Públicos',
      'Preparamos escrituras y partes notariales en el formato que exige SUNARP, para que su inscripción no se demore.',
    ),
    (
      Icons.fingerprint,
      'Identidad verificada',
      'Comprobamos la identidad de los otorgantes con consulta en línea a RENIEC, para prevenir suplantaciones y fraudes.',
    ),
    (
      Icons.forum_outlined,
      'Orientación previa',
      'Revise aquí los requisitos y envíenos sus documentos por WhatsApp antes de venir: le evitamos viajes innecesarios.',
    ),
    (
      Icons.lock_outline_rounded,
      'Confidencialidad',
      'Sus datos y documentos se tratan con reserva, bajo el secreto profesional que la ley impone al notario.',
    ),
    (
      Icons.inventory_2_outlined,
      'Archivo y testimonios',
      'Cada escritura queda guardada en el protocolo notarial. Puede pedir testimonios y copias certificadas cuando las necesite.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final esc = esEscritorio(context);
    final m = esMovil(context);

    // Biografía del notario (basada en su currículum).
    final parrafos = [
      'Abogado por la Pontificia Universidad Católica del Perú, colegiado desde 2014, y Maestro en Derecho Notarial '
          'por la Universidad Inca Garcilaso de la Vega.',
      'Su carrera une la función notarial y la registral. Inició en 2014 como asistente en la Notaría Olivera Umeres; '
          'entre 2015 y 2018 se desempeñó como técnico registral en la Superintendencia Nacional de los Registros Públicos '
          '(SUNARP), y de 2019 a 2023 volvió a la Notaría Olivera Umeres como abogado.',
      'Se capacita de forma permanente: ha participado en más de 25 cursos, diplomados y jornadas de derecho notarial, '
          'registral, inmobiliario y societario, organizados por SUNARP, los Colegios de Notarios del país y diversas '
          'universidades. Es autor de «El lavado de activos y su incidencia en la función notarial», publicado por '
          'Gaceta Notarial en 2022.',
      'Hoy está al frente de la notaría como Notario de Sicuani, con el compromiso de brindar a la provincia de Canchis '
          'un servicio notarial formal, confiable y cercano.',
    ];

    final historia = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EncabezadoSeccion(etiqueta: 'Nuestro notario', titulo: 'Jonathan Olivera Dolmos', centrado: false, claro: true),
        const SizedBox(height: 6),
        Text('Abogado · Notario de Sicuani', style: T.cuerpo(m ? 16 : 18, color: C.cobre, italic: true, height: 1.4)),
        const SizedBox(height: 28),
        for (var i = 0; i < parrafos.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          Text(
            parrafos[i],
            textAlign: m ? TextAlign.start : TextAlign.justify,
            style: T.cuerpo(i == 0 ? 17 : 16, color: i == 0 ? C.crema : C.cremaSuave, height: 1.8),
          ),
        ],
      ],
    );

    final fw = m ? 230.0 : 300.0;
    final sello = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: fw + 18,
            height: fw * 4 / 3 + 18,
            child: Stack(
              children: [
                Positioned(
                  left: 18,
                  top: 18,
                  child: _Arco(ancho: fw, alto: fw * 4 / 3, borde: C.cobre.withValues(alpha: .5)),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(fw / 2)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 40, offset: const Offset(0, 20))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(fw / 2)),
                    child: Image.asset(
                      'assets/img/notario.jpg',
                      width: fw,
                      height: fw * 4 / 3,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -.3),
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            Config.notario,
            style: T.titulo(17, color: C.crema, w: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text('Abogado – Notario', style: T.cuerpo(14.5, color: C.cobre, italic: true)),
        ],
      ),
    );

    final servicios = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LO QUE HACEMOS POR USTED', style: T.etiqueta(color: C.cobre)),
        const SizedBox(height: 10),
        Text(
          'Un servicio notarial serio, claro y cercano',
          style: T.titulo(m ? 22 : 28, color: C.crema, w: FontWeight.w400),
        ),
        const SizedBox(height: 34),
        Grilla(
          minAncho: 300,
          maxCols: 3,
          espacio: 0,
          children: [
            for (final s in _servicios)
              Container(
                padding: EdgeInsets.fromLTRB(0, 26, m ? 0 : 34, 30),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: C.crema.withValues(alpha: .16))),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: C.cobre.withValues(alpha: .55)),
                      ),
                      child: Icon(s.$1, color: C.cobre, size: 22),
                    ),
                    const SizedBox(height: 18),
                    Text(s.$2, style: T.titulo(18.5, color: C.crema)),
                    const SizedBox(height: 8),
                    Text(s.$3, style: T.cuerpo(14.5, color: C.cremaSuave.withValues(alpha: .88), height: 1.65)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );

    return Container(
      color: C.cafe,
      child: Column(
        children: [
          const Greca(alto: 16, opacidad: .55),
          Padding(
            padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
            child: Contenedor(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  esc
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: historia),
                            const SizedBox(width: 80),
                            SizedBox(width: 340, child: sello),
                          ],
                        )
                      : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [historia, const SizedBox(height: 56), sello]),
                  SizedBox(height: m ? 64 : 96),
                  servicios,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════ HORARIO Y CONTACTO ═════════════════════════════
class SeccionHorario extends StatelessWidget {
  const SeccionHorario({super.key});
  static const _dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
  static const _ini = 8 * 60, _fin = 19 * 60;

  String _hora(int m) => '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final hoy = Horario.diaHoy;

    final grafico = Container(
      padding: EdgeInsets.all(m ? 22 : 36),
      decoration: BoxDecoration(
        color: C.papel,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: C.linea),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              Text('Horario de atención', style: T.titulo(21)),
              const EstadoAtencion(),
            ],
          ),
          const SizedBox(height: 26),
          if (!m)
            Padding(
              padding: const EdgeInsets.only(left: 112, bottom: 8),
              child: Row(
                children: [
                  for (final h in [8, 10, 12, 14, 16, 18]) ...[Text('$h:00', style: T.cuerpo(12, height: 1)), if (h != 18) const Spacer()],
                ],
              ),
            ),
          for (var d = 1; d <= 7; d++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: d == 7 ? Colors.transparent : C.linea.withValues(alpha: .7))),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: m ? 100 : 112,
                    child: Row(
                      children: [
                        Text(
                          _dias[d - 1],
                          style: T.cuerpo(15, color: C.cafe, w: d == hoy ? FontWeight.w700 : FontWeight.w400, height: 1.3),
                        ),
                        if (d == hoy) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: C.cobre, shape: BoxShape.circle),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: m
                        ? Text(
                            Horario.tramos(d).isEmpty
                                ? 'Cerrado'
                                : Horario.tramos(d).map((r) => '${_hora(r.$1)} – ${_hora(r.$2)}').join('   '),
                            textAlign: TextAlign.right,
                            style: T.cuerpo(14.5, color: Horario.tramos(d).isEmpty ? C.cafeTexto : C.cafe, w: FontWeight.w500, height: 1.3),
                          )
                        : LayoutBuilder(
                            builder: (_, c) {
                              final tr = Horario.tramos(d);
                              return SizedBox(
                                height: 28,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Center(child: Container(height: 1, color: C.linea)),
                                    ),
                                    if (tr.isEmpty)
                                      Center(
                                        child: Container(
                                          color: C.papel,
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: Text('Cerrado', style: T.cuerpo(13, height: 1)),
                                        ),
                                      ),
                                    for (final r in tr)
                                      Positioned(
                                        left: c.maxWidth * (r.$1 - _ini) / (_fin - _ini),
                                        width: c.maxWidth * (r.$2 - r.$1) / (_fin - _ini),
                                        top: 0,
                                        bottom: 0,
                                        child: Container(
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: d == hoy ? C.cobre : C.cafe,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                          child: Text(
                                            '${_hora(r.$1)} – ${_hora(r.$2)}',
                                            maxLines: 1,
                                            style: T.cuerpo(12.5, color: d == hoy ? Colors.white : C.crema, w: FontWeight.w500, height: 1),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Text(
            'Domingos y feriados: cerrado. Los mensajes recibidos fuera de horario se responden el siguiente día hábil.',
            style: T.cuerpo(13.5, height: 1.6),
          ),
        ],
      ),
    );

    final contactos = Grilla(
      minAncho: 220,
      maxCols: 2,
      espacio: 16,
      children: [
        _Contacto(
          icono: const Icon(Icons.location_on_outlined, color: C.cobre, size: 24),
          titulo: 'Dirección',
          valor: Config.direccion,
          sub: Config.ciudad,
          accion: 'Cómo llegar',
          onTap: () => abrir(comoLlegarUri),
        ),
        _Contacto(
          icono: const WaIcon(color: C.cobre, size: 22),
          titulo: 'WhatsApp',
          valor: Config.whatsappVisible,
          sub: 'Consultas y documentos',
          accion: 'Abrir chat',
          onTap: () => abrir(whatsappUri(Config.mensajeGeneral)),
        ),
        _Contacto(
          icono: const Icon(Icons.call_outlined, color: C.cobre, size: 23),
          titulo: 'Teléfono',
          valor: Config.telefonoVisible,
          sub: 'En horario de atención',
          accion: 'Llamar',
          onTap: () => abrir(telefonoUri),
        ),
        _Contacto(
          icono: const Icon(Icons.mail_outline_rounded, color: C.cobre, size: 23),
          titulo: 'Correo',
          valor: Config.correo,
          sub: 'Respuesta en días hábiles',
          accion: 'Escribir correo',
          onTap: () => abrir(correoUri),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
      child: Contenedor(
        child: Column(
          children: [
            const EncabezadoSeccion(
              etiqueta: 'Horario y contacto',
              titulo: 'Le atendemos de lunes a sábado',
              subtitulo: 'Para los trámites que requieren firma, recuerde traer su DNI original vigente.',
            ),
            const SizedBox(height: 56),
            esEscritorio(context)
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: grafico),
                      const SizedBox(width: 24),
                      Expanded(flex: 9, child: contactos),
                    ],
                  )
                : Column(children: [grafico, const SizedBox(height: 16), contactos]),
          ],
        ),
      ),
    );
  }
}

class _Contacto extends StatelessWidget {
  const _Contacto({
    required this.icono,
    required this.titulo,
    required this.valor,
    required this.sub,
    required this.accion,
    required this.onTap,
  });
  final Widget icono;
  final String titulo, valor, sub, accion;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TarjetaHover(
    onTap: onTap,
    padding: const EdgeInsets.all(24),
    child: SizedBox(
      height: 168,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icono,
          const SizedBox(height: 16),
          Text(titulo.toUpperCase(), style: T.etiqueta(size: 10.5)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(valor, style: T.titulo(17)),
          ),
          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.cuerpo(13.5, height: 1.5)),
          const Spacer(),
          Row(
            children: [
              Text(
                accion,
                style: T.cuerpo(13.5, color: C.cafe, w: FontWeight.w600),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward, size: 15, color: C.cobre),
            ],
          ),
        ],
      ),
    ),
  );
}

// ═════════════════════════════ PREGUNTAS ═════════════════════════════
class Preguntas extends StatelessWidget {
  const Preguntas({super.key});
  static const _faq = [
    (
      '¿Cuánto cuesta mi trámite?',
      'El costo depende del tipo de trámite, del valor del acto y del número de partes o páginas. Escríbanos por WhatsApp indicando su trámite y le daremos un presupuesto sin compromiso.',
    ),
    (
      '¿Necesito sacar cita?',
      'Para trámites simples como legalizaciones de firma o copias puede acercarse en nuestro horario de atención. Para escrituras, asuntos no contenciosos y constataciones le recomendamos coordinar previamente por WhatsApp.',
    ),
    (
      '¿Puedo enviar mis documentos por WhatsApp para que los revisen?',
      'Sí. Puede enviarnos fotos o archivos PDF de sus documentos para una revisión previa. Esto evita observaciones y viajes innecesarios. Para la firma deberá presentar los originales.',
    ),
    (
      '¿Cuánto demora una escritura pública?',
      'Depende del trámite y de que la documentación esté completa. Una vez firmada, la notaría emite el parte notarial para su inscripción en SUNARP. Le informaremos el plazo estimado al momento de su consulta.',
    ),
    (
      '¿Ustedes redactan la minuta?',
      'Sí, podemos orientarle en la elaboración de la minuta con la firma de abogado. Consúltenos para indicarle qué información necesitamos.',
    ),
    (
      '¿Qué pasa si una de las partes no puede venir a firmar?',
      'Puede otorgar un poder por escritura pública a favor de un apoderado, o coordinar con nosotros otra fecha. Consúltenos su caso particular.',
    ),
    (
      '¿Qué medios de pago aceptan?',
      'Consulte por WhatsApp los medios de pago disponibles. Recuerde que, por ley de bancarización, ciertas operaciones (como compraventas) deben acreditar el pago a través de entidades financieras.',
    ),
    (
      '¿Atienden fuera del horario?',
      'Los mensajes recibidos fuera del horario de atención se responden el siguiente día hábil. Para casos urgentes, escríbanos y evaluaremos su situación.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final esc = esEscritorio(context);
    final cabecera = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EncabezadoSeccion(
          etiqueta: 'Preguntas frecuentes',
          titulo: 'Resolvemos sus dudas',
          subtitulo: '¿No encuentra su pregunta? Escríbanos y le respondemos.',
          centrado: !esc,
        ),
        if (esc) ...[
          const SizedBox(height: 30),
          Boton(texto: 'Preguntar por WhatsApp', onTap: () => abrir(whatsappUri(Config.mensajeGeneral))),
        ],
      ],
    );
    final lista = Column(
      children: [
        Container(height: 1, color: C.linea),
        for (final f in _faq) _Pregunta(p: f.$1, r: f.$2),
      ],
    );
    return Container(
      color: C.papel,
      padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
      child: Contenedor(
        child: esc
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: cabecera),
                  const SizedBox(width: 72),
                  Expanded(flex: 7, child: lista),
                ],
              )
            : Column(children: [cabecera, const SizedBox(height: 44), lista]),
      ),
    );
  }
}

class _Pregunta extends StatefulWidget {
  const _Pregunta({required this.p, required this.r});
  final String p, r;
  @override
  State<_Pregunta> createState() => _PreguntaState();
}

class _PreguntaState extends State<_Pregunta> {
  bool abierta = false;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.linea)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => abierta = !abierta),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 22),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(widget.p, style: T.titulo(17.5, color: abierta ? C.cobreTexto : C.cafe)),
                    ),
                    const SizedBox(width: 20),
                    AnimatedRotation(
                      turns: abierta ? .125 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(Icons.add, color: C.cobre, size: 22),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: abierta
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 24, right: 40),
                    child: Text(widget.r, style: T.cuerpo(15.5, height: 1.7)),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════ LLAMADO ═════════════════════════════
class LlamadoFinal extends StatelessWidget {
  const LlamadoFinal({super.key});
  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    return Container(
      color: C.cobre,
      child: Column(
        children: [
          Greca(alto: 14, color: C.crema, opacidad: .55),
          Padding(
            padding: EdgeInsets.symmetric(vertical: m ? 56 : 80),
            child: Contenedor(
              child: Flex(
                direction: m ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: m ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                children: [
                  Flexible(
                    fit: m ? FlexFit.loose : FlexFit.tight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '¿Tiene dudas sobre su trámite?',
                          style: T.display(m ? 30 : 42, color: C.cafe, w: FontWeight.w400),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Escríbanos y le orientamos antes de que venga a la notaría.',
                          style: T.cuerpo(17, color: C.cafe.withValues(alpha: .85)),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: m ? 0 : 32, height: m ? 28 : 0),
                  Boton(
                    texto: 'Escribir al ${Config.whatsappVisible}',
                    estilo: EstiloBoton.cafe,
                    wa: true,
                    onTap: () => abrir(whatsappUri('Hola, Notaría Jonathan Olivera Dolmos. Quisiera hacer una consulta sobre un trámite.')),
                  ),
                ],
              ),
            ),
          ),
          Greca(alto: 14, color: C.crema, opacidad: .55),
        ],
      ),
    );
  }
}

// ═════════════════════════════ MAPA ═════════════════════════════
class SeccionMapa extends StatefulWidget {
  const SeccionMapa({super.key});
  @override
  State<SeccionMapa> createState() => _SeccionMapaState();
}

class _SeccionMapaState extends State<SeccionMapa> {
  /// null = la notaría; si no, índice en Config.lugaresCercanos.
  int? sel;

  String get _url => sel == null ? mapaEmbebido(Config.consultaMapa) : mapaEmbebido(Config.lugaresCercanos[sel!].$3, zoom: 17);

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final esc = esEscritorio(context);

    final mapaWidget = Container(
      decoration: BoxDecoration(
        color: C.linea,
        border: Border.all(color: C.cobre.withValues(alpha: .35)),
      ),
      padding: const EdgeInsets.all(6),
      child: MapaGoogle(url: _url),
    );

    Widget lugar({required int? i, required String nombre, required String sub, required IconData icon}) {
      final activo = sel == i;
      return InkWell(
        onTap: () => setState(() => sel = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: activo ? C.cobre.withValues(alpha: .16) : Colors.transparent,
            border: Border(left: BorderSide(color: activo ? C.cobre : C.crema.withValues(alpha: .12), width: 2)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: activo ? C.cobre : C.cremaSuave.withValues(alpha: .7)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: T.cuerpo(14, color: C.crema, w: activo ? FontWeight.w600 : FontWeight.w500, height: 1.3),
                    ),
                    Text(sub, style: T.cuerpo(12, color: C.cremaSuave.withValues(alpha: .75), height: 1.35)),
                  ],
                ),
              ),
              if (activo) const Icon(Icons.chevron_right_rounded, size: 18, color: C.cobre),
            ],
          ),
        ),
      );
    }

    const iconos = [
      Icons.park_outlined,
      Icons.account_balance_outlined,
      Icons.description_outlined,
      Icons.badge_outlined,
      Icons.payments_outlined,
    ];

    final info = Container(
      width: esc ? 400 : double.infinity,
      color: C.cafe,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(m ? 24 : 30, m ? 26 : 30, m ? 24 : 30, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Marca.logo(claro: true, alto: 46),
                const SizedBox(height: 22),
                Text(Config.direccion, style: T.titulo(19, color: C.crema)),
                Text(Config.ciudad, style: T.cuerpo(14.5, color: C.cremaSuave)),
                const SizedBox(height: 10),
                const EstadoAtencion(sobreOscuro: true),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Boton(
                      texto: 'Cómo llegar',
                      estilo: EstiloBoton.cobre,
                      icon: Icons.near_me_outlined,
                      compacto: true,
                      onTap: () => abrir(comoLlegarUri),
                    ),
                    Boton(
                      texto: 'WhatsApp',
                      compacto: true,
                      onTap: () => abrir(
                        whatsappUri('Hola, Notaría Jonathan Olivera Dolmos. Quisiera confirmar su ubicación para ir a la notaría.'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(m ? 24 : 30, 8, m ? 24 : 30, 10),
            child: Text('PUNTOS DE INTERÉS', style: T.etiqueta(color: C.cobre, size: 10.5)),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: m ? 10 : 16),
            child: Column(
              children: [
                lugar(i: null, nombre: 'La notaría', sub: '${Config.direccion}, Sicuani', icon: Icons.location_on_outlined),
                for (var i = 0; i < Config.lugaresCercanos.length; i++)
                  lugar(i: i, nombre: Config.lugaresCercanos[i].$1, sub: Config.lugaresCercanos[i].$2, icon: iconos[i % iconos.length]),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Greca(alto: 10, opacidad: .7, completa: true),
        ],
      ),
    );

    return Container(
      color: C.fondo,
      padding: EdgeInsets.only(top: padSeccion(context), bottom: m ? 72 : 110),
      child: Contenedor(
        maxWidth: 1280,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const EncabezadoSeccion(
              etiqueta: 'Ubicación',
              titulo: 'Encuéntrenos en Sicuani',
              subtitulo: 'Vea la notaría y los lugares que suelen necesitarse para un trámite: municipalidad, SUNARP, RENIEC y banco.',
            ),
            const SizedBox(height: 52),
            if (esc)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    Expanded(
                      child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 600), child: mapaWidget),
                    ),
                  ],
                ),
              )
            else ...[
              SizedBox(height: m ? 380 : 460, child: mapaWidget),
              info,
            ],
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════ PIE (como el membrete) ═════════════════════════════
class Pie extends StatelessWidget {
  const Pie({super.key, required this.ir});
  final void Function(int) ir;
  static const secciones = ['Trámites y requisitos', 'Nosotros', 'Horario y contacto', 'Preguntas frecuentes', 'Ubicación'];

  @override
  Widget build(BuildContext context) {
    final esc = esEscritorio(context);
    final contacto = Column(
      crossAxisAlignment: esc ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text('${Config.direccion} - Sicuani', style: T.cuerpo(14.5, color: C.crema, height: 1.6)),
        _EnlacePie(texto: Config.telefonoVisible, onTap: () => abrir(telefonoUri), color: C.crema),
        _EnlacePie(texto: 'WhatsApp ${Config.whatsappVisible}', onTap: () => abrir(whatsappUri(Config.mensajeGeneral)), color: C.crema),
        _EnlacePie(texto: Config.correo, onTap: () => abrir(correoUri), color: C.crema),
      ],
    );

    return Container(
      color: C.cafe,
      child: Column(
        children: [
          Container(height: 1, color: C.cobre.withValues(alpha: .4)),
          Padding(
            padding: EdgeInsets.only(top: esc ? 64 : 52, bottom: 28),
            child: Contenedor(
              maxWidth: 1280,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  esc
                      ? Row(
                          children: [
                            Marca.logo(claro: true, alto: 70),
                            const SizedBox(width: 48),
                            const Expanded(child: Greca(alto: 22, completa: true)),
                            const SizedBox(width: 48),
                            contacto,
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Marca.logo(claro: true, alto: 60),
                            const SizedBox(height: 28),
                            const Greca(alto: 16, completa: true),
                            const SizedBox(height: 28),
                            contacto,
                          ],
                        ),
                  const SizedBox(height: 48),
                  Container(height: 1, color: C.crema.withValues(alpha: .12)),
                  const SizedBox(height: 22),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 14,
                    spacing: 20,
                    children: [
                      Wrap(
                        spacing: 26,
                        runSpacing: 8,
                        children: [for (var i = 0; i < secciones.length; i++) _EnlacePie(texto: secciones[i], onTap: () => ir(i + 1))],
                      ),
                      Text('© ${DateTime.now().year} ${Config.nombre}', style: T.cuerpo(13, color: C.cremaSuave.withValues(alpha: .6))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnlacePie extends StatefulWidget {
  const _EnlacePie({required this.texto, required this.onTap, this.color});
  final String texto;
  final VoidCallback onTap;
  final Color? color;
  @override
  State<_EnlacePie> createState() => _EnlacePieState();
}

class _EnlacePieState extends State<_EnlacePie> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => h = true),
    onExit: (_) => setState(() => h = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: Text(
        widget.texto,
        style: T.cuerpo(14, color: h ? C.cobre : (widget.color ?? C.cremaSuave.withValues(alpha: .8)), height: 1.7),
      ),
    ),
  );
}

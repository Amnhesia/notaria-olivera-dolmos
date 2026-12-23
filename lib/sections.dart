import 'dart:math' as math;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import 'abrir.dart';
import 'config.dart';
import 'enlaces.dart';
import 'estadisticas.dart';
import 'glosario.dart';
import 'imprimir.dart';
import 'mapa_google.dart';
import 'marcas.dart';
import 'models.dart';
import 'situaciones.dart';
import 'theme.dart';
import 'tramites.dart';
import 'video_fondo.dart';
import 'widgets.dart';

bool esMovil(BuildContext c) => MediaQuery.sizeOf(c).width < 700;
bool esEscritorio(BuildContext c) => MediaQuery.sizeOf(c).width >= 1000;
double padSeccion(BuildContext c) => esMovil(c) ? 72 : 120;

// ═════════════════════════════ PORTADA ═════════════════════════════
/// Portada: el logo (sello) en grande, el nombre de la notaría y lo más útil para el visitante.
/// Ocupa justo el alto de la pantalla para que la franja de datos se vea completa.
class Portada extends StatelessWidget {
  const Portada({super.key, required this.scroll, required this.onBuscar, required this.onVerTramites});
  final ScrollController scroll;
  final ValueChanged<String> onBuscar;
  final VoidCallback onVerTramites;

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final tam = MediaQuery.sizeOf(context);
    final ancho = tam.width;
    final amplio = ancho >= 1280;
    final esc = esEscritorio(context);
    final bajo = tam.height < 820;
    final muyBajo = esc && tam.height < 760;
    final altoSello = muyBajo
        ? 300.0
        : (esc ? (amplio ? (bajo ? 380.0 : 440.0) : (bajo ? 330.0 : 360.0)) : (m ? (tam.height * .165).clamp(112.0, 150.0) : 260.0));
    final anchoSello = altoSello * Marca.proporcionSello;
    final hueco = amplio ? 64.0 : 40.0;
    final pad = ancho < 600 ? 22.0 : 40.0;
    final colTexto = math.min(ancho, 1200.0) - 2 * pad - hueco - anchoSello;
    final padV = m ? 26.0 : (muyBajo ? 22.0 : (bajo ? 36.0 : 52.0));
    // Sicuani desde el aire, de fondo al costado (detrás del sello), difuminado hacia el texto.
    final finTexto = (ancho - math.min(ancho, 1200.0)) / 2 + pad + colTexto;
    final video = VideoFondo(
      key: ValueKey(esc),
      video: Config.videoSicuani,
      // Con YouTube se amplía un poco más para ocultar los bordes del reproductor.
      zoom: Config.videoSicuani.archivo == null ? 1.22 : 1.04,
      filtro: 'saturate(.72) sepia(.3) brightness(.8) contrast(1.05)',
      velo: 'radial-gradient(ellipse at 52% 46%, rgba(43,35,28,.62), rgba(43,35,28,.34) 72%)',
      mascaras: esc
          ? const [
              'linear-gradient(to right, transparent 0%, rgba(0,0,0,.35) 16%, #000 38%)',
              'linear-gradient(to bottom, transparent 0%, #000 14%, #000 76%, transparent 100%)',
            ]
          : const ['linear-gradient(to bottom, rgba(0,0,0,.5) 0%, #000 22%, #000 62%, transparent 100%)'],
    );
    final sello = _SelloPortada(
      alto: altoSello,
      scroll: scroll,
      // Al bajar, el sello se desliza hacia el otro lado y queda de fondo como decoración.
      desplazamiento: esc ? -(anchoSello / 2 + hueco + colTexto * .5) : ancho * .36,
    );
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A3A2B), C.cafe, Color(0xFF2B231C)],
          stops: [0, .55, 1],
        ),
      ),
      constraints: BoxConstraints(minHeight: m ? 0 : tam.height - 88),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Fondo propio con los colores de la marca: trama de grecas y luz cobre.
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
                  center: esc ? const Alignment(.55, -.12) : const Alignment(0, -.8),
                  radius: esc ? .8 : 1,
                  colors: [C.cobre.withValues(alpha: .2), C.cobre.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          if (esc)
            Positioned(top: 0, bottom: 0, right: 0, width: ancho - (finTexto - colTexto * .25), child: video)
          else
            Positioned(top: 0, left: 0, right: 0, height: padV + altoSello + 56, child: video),
          const Positioned(left: 0, right: 0, top: 0, child: Greca(alto: 12, opacidad: .5)),
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              Contenedor(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: padV),
                  child: esc
                      // Orden invertido para que el sello quede debajo del texto al desplazarse.
                      ? Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Aparecer(retraso: 200, child: sello),
                            SizedBox(width: hueco),
                            Expanded(
                              child: Aparecer(
                                child: _TextoPortada(onBuscar: onBuscar, onVerTramites: onVerTramites),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Aparecer(child: Center(child: sello)),
                            SizedBox(height: m ? 20 : 36),
                            Aparecer(
                              retraso: 150,
                              child: _TextoPortada(onBuscar: onBuscar, onVerTramites: onVerTramites),
                            ),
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

/// Sello de la notaría en grande. Al bajar por la página se desliza con suavidad hacia el
/// otro lado, crece un poco y se aclara hasta quedar como decoración de fondo.
class _SelloPortada extends StatelessWidget {
  const _SelloPortada({required this.alto, required this.scroll, required this.desplazamiento});
  final double alto;
  final ScrollController scroll;
  final double desplazamiento;

  @override
  Widget build(BuildContext context) {
    final vista = MediaQuery.sizeOf(context).height;
    final quieto = MediaQuery.disableAnimationsOf(context);
    final ancho = alto * Marca.proporcionSello;
    final sello = IgnorePointer(
      child: Semantics(
        image: true,
        label: 'Sello de la Notaría Jonathan Olivera Dolmos',
        child: SizedBox(
          width: ancho,
          height: alto,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                left: ancho / 2 - alto * .75,
                top: -alto * .25,
                width: alto * 1.5,
                height: alto * 1.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [C.cobre.withValues(alpha: .24), C.cobre.withValues(alpha: .06), C.cobre.withValues(alpha: 0)],
                      stops: const [0, .45, .7],
                    ),
                  ),
                ),
              ),
              Marca.sello(alto: alto),
            ],
          ),
        ),
      ),
    );
    if (quieto) return sello;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: scroll,
        child: sello,
        builder: (context, child) {
          final off = scroll.hasClients ? scroll.offset : 0.0;
          final t = (off / (vista * .8)).clamp(0.0, 1.0);
          final e = Curves.easeInOutCubic.transform(t);
          final f = Curves.easeOut.transform((t / .6).clamp(0.0, 1.0));
          return Transform.translate(
            offset: Offset(desplazamiento * e, off * .3),
            child: Transform.rotate(
              angle: -.12 * e,
              child: Transform.scale(
                scale: 1 + .3 * e,
                child: Opacity(opacity: 1 - .88 * f, child: child),
              ),
            ),
          );
        },
      ),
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

class _TextoPortada extends StatefulWidget {
  const _TextoPortada({required this.onBuscar, required this.onVerTramites});
  final ValueChanged<String> onBuscar;
  final VoidCallback onVerTramites;
  @override
  State<_TextoPortada> createState() => _TextoPortadaState();
}

class _TextoPortadaState extends State<_TextoPortada> {
  static const _masConsultados = [
    ('Compraventa', 'compraventa'),
    ('Poderes', 'poder'),
    ('Testamento', 'testamento'),
    ('Sucesión intestada', 'sucesión intestada'),
    ('Constituir empresa', 'constitución'),
    ('Viaje de menores', 'viaje de menor'),
  ];
  final ctrl = TextEditingController();
  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _buscar() {
    contarAccion('buscar'); // solo que se usó el buscador, nunca el texto
    widget.onBuscar(ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final ancho = MediaQuery.sizeOf(context).width;
    final altoVista = MediaQuery.sizeOf(context).height;
    final bajo = altoVista < 820;
    // En laptops de poca altura se omite el párrafo para que la franja de datos se vea completa.
    final muyBajo = esEscritorio(context) && altoVista < 760;
    // En celulares pequeños también, para que el botón de WhatsApp se vea sin bajar.
    final sinParrafo = muyBajo || (m && altoVista < 660);
    final tit = m ? 42.0 : (muyBajo ? 54.0 : (ancho >= 1280 ? (bajo ? 66.0 : 76.0) : (ancho >= 1000 ? 60.0 : 64.0)));
    // Como en la tarjeta de presentación: el nombre en cobre y en negrita, el cargo debajo en letra fina.
    final nombre = T.display(tit, color: C.cobre, w: FontWeight.w700, height: 1.04).copyWith(letterSpacing: -tit * .03);
    final cargo = m ? (ancho < 380 ? 17.5 : 20.0) : (muyBajo ? 22.0 : (tit >= 70 ? 28.0 : 25.0));
    final masConsultados = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Text('Más consultados:', style: T.cuerpo(13.5, color: C.cremaSuave.withValues(alpha: .8), height: 1.2)),
        ),
        for (final (texto, consulta) in _masConsultados)
          _Atajo(
            texto: texto,
            onTap: () {
              contarAccion('atajo/${rutaDe(texto)}', texto);
              widget.onBuscar(consulta);
            },
          ),
      ],
    );
    final consultar = Boton(
      texto: 'Consultar por WhatsApp',
      onTap: () => abrir(whatsappUri('Hola, Notaría Jonathan Olivera Dolmos. Quisiera hacer una consulta sobre un trámite.')),
    );
    final verTramites = Boton(
      texto: 'Ver trámites y requisitos',
      estilo: EstiloBoton.bordeClaro,
      icon: Icons.south_rounded,
      onTap: widget.onVerTramites,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nombre de la notaría
        Row(
          children: [
            Container(width: 36, height: 1, color: C.cobre),
            const SizedBox(width: 14),
            Text(
              'NOTARÍA',
              style: T
                  .etiqueta(color: C.crema, size: m ? 12.5 : 14)
                  .copyWith(fontWeight: FontWeight.w500, letterSpacing: (m ? 12.5 : 14) * .42),
            ),
          ],
        ),
        SizedBox(height: m ? 14 : 18),
        Text('Jonathan\nOlivera Dolmos', style: nombre),
        SizedBox(height: m ? 10 : 12),
        Text.rich(
          TextSpan(
            style: T.cuerpo(cargo, color: C.crema, w: FontWeight.w300, height: 1.25).copyWith(letterSpacing: -cargo * .01),
            children: [
              const TextSpan(text: 'Notario de Sicuani'),
              TextSpan(
                text: '  ·  Canchis, Cusco',
                style: TextStyle(color: C.cremaSuave.withValues(alpha: .7)),
              ),
            ],
          ),
        ),
        SizedBox(height: m ? 18 : 22),
        if (!sinParrafo) ...[
          Text(
            'Atención notarial formal, confiable y cercana. '
            'Revise los requisitos de su trámite y, si tiene alguna duda, escríbanos por WhatsApp.',
            style: T.cuerpo(m ? 15.5 : 17, color: C.cremaSuave, w: FontWeight.w300, height: 1.65),
          ),
        ],
        SizedBox(height: m ? 18 : (muyBajo ? 20 : (bajo ? 24 : 32))),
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
        // En el celular, WhatsApp va antes que los accesos rápidos para que se vea sin bajar.
        if (m) ...[
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: consultar),
          const SizedBox(height: 18),
          masConsultados,
          const SizedBox(height: 20),
          verTramites,
        ] else ...[
          const SizedBox(height: 16),
          masConsultados,
          SizedBox(height: bajo ? 20 : 26),
          Wrap(spacing: 14, runSpacing: 12, children: [consultar, verTramites]),
        ],
      ],
    );
  }
}

/// Botón pequeño de acceso directo a un trámite frecuente.
class _Atajo extends StatefulWidget {
  const _Atajo({required this.texto, required this.onTap});
  final String texto;
  final VoidCallback onTap;
  @override
  State<_Atajo> createState() => _AtajoState();
}

class _AtajoState extends State<_Atajo> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => h = true),
    onExit: (_) => setState(() => h = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: h ? C.cobre : C.crema.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: h ? C.cobre : C.cobre.withValues(alpha: .45)),
        ),
        child: Text(
          widget.texto,
          style: T.cuerpo(13.5, color: h ? C.cafe : C.crema, w: FontWeight.w500, height: 1.2),
        ),
      ),
    ),
  );
}

class _FranjaDatos extends StatelessWidget {
  const _FranjaDatos();
  @override
  Widget build(BuildContext context) {
    final esc = esEscritorio(context);
    final angosto = MediaQuery.sizeOf(context).width < 1280;
    final items = [
      _DatoFranja(icon: Icons.location_on_outlined, titulo: Config.direccion, sub: Config.ciudad),
      ListenableBuilder(
        listenable: Reloj.instancia,
        builder: (context, _) {
          final hoy = Horario.ahoraLima;
          final feriado = Horario.esFeriado(hoy);
          return _DatoFranja(
            icon: Icons.schedule_outlined,
            titulo: feriado ? 'Hoy es feriado: cerrado' : 'Hoy: ${Horario.resumen(hoy)}',
            extra: const EstadoAtencion(sobreOscuro: true, enLinea: true),
          );
        },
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
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: esc
              ? IntrinsicHeight(
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0)
                          Container(
                            width: 1,
                            margin: EdgeInsets.symmetric(horizontal: angosto ? 18 : 32),
                            color: C.crema.withValues(alpha: .15),
                          ),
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
  const _DatoFranja({this.icon, this.iconWidget, required this.titulo, this.sub, this.extra, this.onTap});
  final IconData? icon;
  final Widget? iconWidget;
  final String titulo;
  final String? sub;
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
                style: T.cuerpo(MediaQuery.sizeOf(context).width < 1280 ? 14.5 : 15.5, color: C.crema, w: FontWeight.w500, height: 1.4),
              ),
              Wrap(
                spacing: 14,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (sub case final sub?) Text(sub, style: T.cuerpo(14, color: C.cremaSuave.withValues(alpha: .85), height: 1.5)),
                  ?extra,
                ],
              ),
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
            const EncabezadoSeccion(etiqueta: 'Trámites y requisitos', titulo: '¿Qué trámite necesita realizar?'),
            const SizedBox(height: 26),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Text('¿No sabe cómo se llama su trámite?', style: T.cuerpo(15.5, color: C.cafe)),
                  Boton(
                    texto: 'Buscar por situación',
                    estilo: EstiloBoton.bordeOscuro,
                    icon: Icons.explore_outlined,
                    compacto: true,
                    onTap: () => elegirSituacion(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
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
                                'La documentación será evaluada por la Notaría. Si tiene dudas sobre los documentos o el costo, escríbanos por WhatsApp.',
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
  contarVista('tramite/${rutaDe(t.titulo)}', t.titulo);
  // Mientras está abierto, la barra de direcciones muestra el enlace directo a este trámite.
  fijarParametros({'tramite': rutaDe(t.titulo)});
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
  ).whenComplete(() => fijarParametros({'tramite': null}));
}

class _DialogoTramite extends StatefulWidget {
  const _DialogoTramite({required this.t});
  final Tramite t;
  @override
  State<_DialogoTramite> createState() => _DialogoTramiteState();
}

class _DialogoTramiteState extends State<_DialogoTramite> {
  late final marcas = Marcas(widget.t);
  bool _contado = false;

  void _alternar(int i) {
    if (!_contado) {
      _contado = true;
      contarAccion('lista/marcar', widget.t.titulo);
    }
    setState(() => marcas.alternar(i));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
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
                              tooltip: 'Compartir requisitos',
                              onPressed: () => compartirTramite(context, t),
                              icon: const Icon(Icons.share_outlined, color: C.crema),
                            ),
                            // En el celular la impresión queda en el botón de abajo, para no apretar el título.
                            if (!m)
                              IconButton(
                                tooltip: 'Imprimir requisitos',
                                onPressed: () => imprimirTramite(t),
                                icon: const Icon(Icons.print_outlined, color: C.crema),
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
                            if (marcas.cuantos > 0) ...[
                              const SizedBox(width: 14),
                              Text(
                                '${marcas.cuantos} de ${t.req.length} ${marcas.cuantos == 1 ? 'marcado' : 'marcados'}',
                                style: T.cuerpo(13.5, color: C.verdeOsc, w: FontWeight.w600),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Marque lo que ya tiene. Se guarda solo en este dispositivo.',
                                style: T.cuerpo(13, color: C.cafeTexto),
                              ),
                            ),
                            if (marcas.cuantos > 0) _EnlaceTexto(texto: 'Borrar marcas', onTap: () => setState(marcas.borrar)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < t.req.length; i++)
                          _Requisito(
                            numero: i + 1,
                            texto: t.req[i],
                            marcado: marcas.marcado(i),
                            ultimo: i == t.req.length - 1,
                            onTap: () => _alternar(i),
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
                                whatsappUri(mensajeConsulta(t, marcas)),
                                accion: marcas.cuantos > 0 ? 'clic/whatsapp-con-lista' : null,
                              ),
                            ),
                            Boton(
                              texto: 'Compartir',
                              estilo: EstiloBoton.bordeOscuro,
                              icon: Icons.share_outlined,
                              onTap: () => compartirTramite(context, t),
                            ),
                            Boton(
                              texto: 'Imprimir requisitos',
                              estilo: EstiloBoton.bordeOscuro,
                              icon: Icons.print_outlined,
                              onTap: () => imprimirTramite(t),
                            ),
                          ],
                        ),
                        if (marcas.cuantos > 0) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Al consultar por WhatsApp, su mensaje indicará qué requisitos ya tiene y cuáles le faltan.',
                            style: T.cuerpo(13, color: C.cafeTexto),
                          ),
                        ],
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

/// Un requisito de la lista: se toca para marcarlo como "ya lo tengo".
class _Requisito extends StatefulWidget {
  const _Requisito({required this.numero, required this.texto, required this.marcado, required this.ultimo, required this.onTap});
  final int numero;
  final String texto;
  final bool marcado;
  final bool ultimo;
  final VoidCallback onTap;
  @override
  State<_Requisito> createState() => _RequisitoState();
}

class _RequisitoState extends State<_Requisito> {
  bool hover = false;
  late final terminos = terminosEn(widget.texto);
  @override
  Widget build(BuildContext context) {
    final si = widget.marcado;
    return Semantics(
      checked: si,
      label: 'Requisito ${widget.numero}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: hover ? C.fondo : C.fondo.withValues(alpha: 0),
              border: widget.ultimo ? null : const Border(bottom: BorderSide(color: C.linea)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: si ? C.verde : C.papel,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: si ? C.verde : (hover ? C.cobre : C.cobre.withValues(alpha: .6)), width: 1.4),
                    ),
                    child: si ? const Icon(Icons.check_rounded, size: 17, color: Colors.white) : null,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 30,
                  child: Text(
                    widget.numero.toString().padLeft(2, '0'),
                    style: T.cuerpo(15, color: si ? C.cafeTexto.withValues(alpha: .7) : C.cobreTexto, w: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: Text(widget.texto, style: T.cuerpo(15.5, color: si ? C.cafeTexto : C.cafe, height: 1.55)),
                ),
                if (terminos.isNotEmpty)
                  Tooltip(
                    message: '¿Qué significa?',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => explicarTerminos(context, terminos),
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(12, 1, 2, 6),
                        child: Icon(Icons.help_outline_rounded, size: 21, color: C.cobreTexto),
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

/// Ventana que explica, en palabras sencillas, los términos de un requisito.
Future<void> explicarTerminos(BuildContext context, List<Termino> terminos) {
  contarAccion('glosario/${rutaDe(terminos.first.nombre)}', terminos.map((t) => t.nombre).join(', '));
  final m = esMovil(context);
  return showDialog(
    context: context,
    barrierColor: C.cafe.withValues(alpha: .55),
    builder: (ctx) => Center(
      child: Padding(
        padding: EdgeInsets.all(m ? 16 : 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 500, maxHeight: MediaQuery.sizeOf(ctx).height * .86),
          child: Material(
            color: C.papel,
            borderRadius: BorderRadius.circular(4),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: C.cobre, width: 3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(m ? 22 : 30, 18, m ? 10 : 18, 0),
                    child: Row(
                      children: [
                        Expanded(child: Text('¿QUÉ SIGNIFICA?', style: T.etiqueta(size: 11))),
                        IconButton(
                          tooltip: 'Cerrar',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close_rounded, color: C.cafe, size: 22),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(m ? 22 : 30, 6, m ? 22 : 30, m ? 22 : 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (i, t) in terminos.indexed) ...[
                            if (i > 0)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Divider(color: C.linea, height: 1),
                              ),
                            Text(t.nombre, style: T.titulo(m ? 18 : 19.5)),
                            const SizedBox(height: 7),
                            Text(t.que, style: T.cuerpo(15, color: C.cafe, height: 1.6)),
                            if (t.donde != null) ...[
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(Icons.place_outlined, size: 17, color: C.cobreTexto),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text.rich(
                                      TextSpan(
                                        style: T.cuerpo(14.5, height: 1.55),
                                        children: [
                                          TextSpan(
                                            text: 'Dónde se consigue: ',
                                            style: T.cuerpo(14.5, color: C.cafe, w: FontWeight.w600, height: 1.55),
                                          ),
                                          TextSpan(text: t.donde),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                          const SizedBox(height: 20),
                          Text(
                            'Es una explicación general. Si tiene dudas sobre su caso, escríbanos.',
                            style: T.cuerpo(13, color: C.cafeTexto),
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
      ),
    ),
  );
}

class _EnlaceTexto extends StatelessWidget {
  const _EnlaceTexto({required this.texto, required this.onTap});
  final String texto;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
        child: Text(
          texto,
          style: T
              .cuerpo(13, color: C.cobreTexto, w: FontWeight.w600)
              .copyWith(decoration: TextDecoration.underline, decorationColor: C.cobreTexto),
        ),
      ),
    ),
  );
}

/// Ventana de búsqueda por situación: primero la situación de la persona y luego los trámites que le sirven.
Future<void> elegirSituacion(BuildContext context) async {
  contarAccion('situacion/abrir');
  final t = await showDialog<Tramite>(
    context: context,
    barrierColor: C.cafe.withValues(alpha: .72),
    builder: (_) => const _DialogoSituaciones(),
  );
  if (t != null && context.mounted) await mostrarTramite(context, t);
}

class _DialogoSituaciones extends StatefulWidget {
  const _DialogoSituaciones();
  @override
  State<_DialogoSituaciones> createState() => _DialogoSituacionesState();
}

class _DialogoSituacionesState extends State<_DialogoSituaciones> {
  Situacion? elegida;

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final pad = m ? 22.0 : 34.0;
    final s = elegida;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(m ? 12 : 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 640, maxHeight: MediaQuery.sizeOf(context).height * .92),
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
                  padding: EdgeInsets.fromLTRB(pad, 24, 14, 22),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s == null ? 'BÚSQUEDA POR SITUACIÓN' : 'SU SITUACIÓN', style: T.etiqueta(color: C.cobre, size: 11)),
                            const SizedBox(height: 10),
                            Text(
                              s == null ? '¿Cuál es su situación?' : s.texto,
                              style: T.display(m ? 22 : 27, color: C.crema, w: FontWeight.w300),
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
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(pad, s == null ? 10 : 20, pad, 26),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: s == null
                          ? Column(
                              key: const ValueKey('lista'),
                              children: [
                                for (final (i, x) in situaciones.indexed)
                                  _FilaOpcion(
                                    icono: x.icono,
                                    titulo: x.texto,
                                    ultimo: i == situaciones.length - 1,
                                    onTap: () {
                                      contarAccion('situacion/${rutaDe(x.texto)}', x.texto);
                                      setState(() => elegida = x);
                                    },
                                  ),
                              ],
                            )
                          : Column(
                              key: ValueKey(s.texto),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.opciones.length == 1
                                      ? 'Este es el trámite que le sirve:'
                                      : 'Estos trámites le pueden servir. Elija uno para ver sus requisitos:',
                                  style: T.cuerpo(15, height: 1.55),
                                ),
                                const SizedBox(height: 8),
                                for (final (i, t) in s.opciones.indexed)
                                  _FilaOpcion(
                                    icono: iconosCat[t.cat]!,
                                    titulo: t.titulo,
                                    detalle: t.desc,
                                    ultimo: i == s.opciones.length - 1,
                                    onTap: () => Navigator.of(context).pop(t),
                                  ),
                                const SizedBox(height: 18),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    Boton(
                                      texto: 'Otra situación',
                                      estilo: EstiloBoton.bordeOscuro,
                                      icon: Icons.arrow_back_rounded,
                                      compacto: true,
                                      onTap: () => setState(() => elegida = null),
                                    ),
                                    Boton(
                                      texto: 'No es mi caso: consultar',
                                      compacto: true,
                                      onTap: () => abrir(
                                        whatsappUri(
                                          'Hola, Notaría Jonathan Olivera Dolmos. Mi situación es: ${s.texto}. ¿Qué trámite necesito?',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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

/// Fila que se puede tocar: un ícono, un título, un detalle opcional y una flecha.
class _FilaOpcion extends StatefulWidget {
  const _FilaOpcion({required this.icono, required this.titulo, required this.onTap, required this.ultimo, this.detalle});
  final IconData icono;
  final String titulo;
  final String? detalle;
  final bool ultimo;
  final VoidCallback onTap;
  @override
  State<_FilaOpcion> createState() => _FilaOpcionState();
}

class _FilaOpcionState extends State<_FilaOpcion> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: hover ? C.fondo : C.fondo.withValues(alpha: 0),
            border: widget.ultimo ? null : const Border(bottom: BorderSide(color: C.linea)),
          ),
          child: Row(
            children: [
              Icon(widget.icono, size: 23, color: C.cobreTexto),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.titulo,
                      style: T.cuerpo(16, color: C.cafe, w: widget.detalle == null ? FontWeight.w500 : FontWeight.w600, height: 1.4),
                    ),
                    if (widget.detalle != null) ...[const SizedBox(height: 3), Text(widget.detalle!, style: T.cuerpo(14, height: 1.5))],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.arrow_forward_rounded, size: 19, color: hover ? C.cobre : C.cobre.withValues(alpha: .6)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Ventana para enviar los requisitos de un trámite por WhatsApp o copiar su enlace directo.
Future<void> compartirTramite(BuildContext context, Tramite t) {
  contarAccion('compartir/abrir', t.titulo);
  return showDialog(
    context: context,
    barrierColor: C.cafe.withValues(alpha: .55),
    builder: (_) => _DialogoCompartir(t: t),
  );
}

class _DialogoCompartir extends StatefulWidget {
  const _DialogoCompartir({required this.t});
  final Tramite t;
  @override
  State<_DialogoCompartir> createState() => _DialogoCompartirState();
}

class _DialogoCompartirState extends State<_DialogoCompartir> {
  late final enlace = enlaceTramite(widget.t);
  bool copiado = false;

  Future<void> _copiar() async {
    contarAccion('compartir/copiar', widget.t.titulo);
    await Clipboard.setData(ClipboardData(text: enlace.toString()));
    if (!mounted) return;
    setState(() => copiado = true);
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => copiado = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(m ? 16 : 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Material(
            color: C.papel,
            borderRadius: BorderRadius.circular(4),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: C.cobre, width: 3)),
              ),
              padding: EdgeInsets.fromLTRB(m ? 22 : 30, 20, m ? 22 : 30, m ? 24 : 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('COMPARTIR REQUISITOS', style: T.etiqueta(size: 11))),
                      IconButton(
                        tooltip: 'Cerrar',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: C.cafe, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(widget.t.titulo, style: T.titulo(m ? 20 : 22)),
                  const SizedBox(height: 8),
                  Text(
                    'Envíe la lista de requisitos por WhatsApp o copie el enlace que abre directamente este trámite.',
                    style: T.cuerpo(14.5, height: 1.55),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                    decoration: BoxDecoration(
                      color: C.fondo,
                      border: Border.all(color: C.linea),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: SelectableText(enlace.toString(), style: T.cuerpo(13, color: C.cafe, height: 1.45)),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      Boton(
                        texto: 'Enviar por WhatsApp',
                        onTap: () => abrir(whatsappCompartir(mensajeRequisitos(widget.t, enlace)), accion: 'compartir/whatsapp'),
                      ),
                      Boton(
                        texto: copiado ? '¡Copiado!' : 'Copiar enlace',
                        estilo: copiado ? EstiloBoton.cafe : EstiloBoton.bordeOscuro,
                        icon: copiado ? Icons.check_rounded : Icons.link_rounded,
                        onTap: _copiar,
                      ),
                    ],
                  ),
                ],
              ),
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

  @override
  Widget build(BuildContext context) {
    const grafico = _HorarioEnVivo();

    final contactos = Grilla(
      minAncho: 220,
      maxCols: 2,
      espacio: 16,
      children: [
        _Contacto(
          icono: const Icon(Icons.location_on_outlined, color: C.cobre, size: 24),
          titulo: 'Dirección',
          valor: Config.direccion,
          sub: Config.referencia.split(',').first,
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

/// Horario de atención con el estado en vivo: hora actual, si está abierto y cuándo cierra o abre.
class _HorarioEnVivo extends StatelessWidget {
  const _HorarioEnVivo();

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Reloj.instancia, builder: (context, _) => _tarjeta(context));

  Widget _tarjeta(BuildContext context) {
    final m = esMovil(context);
    final ahora = Horario.ahoraLima;
    final hoyCierra = Horario.esFeriado(ahora) || ahora.weekday == DateTime.sunday;
    final grupoHoy = hoyCierra ? 2 : (ahora.weekday == DateTime.saturday ? 1 : 0);
    return Container(
      padding: EdgeInsets.all(m ? 20 : 32),
      decoration: BoxDecoration(
        color: C.papel,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: C.linea),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: Text('Horario de atención', style: T.titulo(m ? 19 : 21))),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('HORA EN SICUANI', style: T.etiqueta(size: 9.5, color: C.cafeTexto)),
                  const SizedBox(height: 3),
                  Text(Horario.sinCortes(Horario.hora12(ahora.hour * 60 + ahora.minute)), style: T.titulo(m ? 16 : 18)),
                ],
              ),
            ],
          ),
          SizedBox(height: m ? 16 : 20),
          _PanelEstado(ahora: ahora, compacto: m),
          SizedBox(height: m ? 22 : 28),
          _TablaHorario(grupoHoy: grupoHoy),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.info_outline_rounded, size: 17, color: C.cobreTexto),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Los mensajes que nos envíe fuera del horario se responden el siguiente día hábil.',
                  style: T.cuerpo(13.5, height: 1.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Recuadro oscuro con el estado de ahora y la línea del día con la hora actual.
class _PanelEstado extends StatelessWidget {
  const _PanelEstado({required this.ahora, required this.compacto});
  final DateTime ahora;
  final bool compacto;

  static const _ini = 8 * 60, _fin = 19 * 60;

  /// "9 a. m." o, si el tramo empieza y termina en la tarde, solo "2:30" (como en "2:30–6 p. m.").
  static String _etiquetaInicio((int, int) r) {
    final a = Horario.hora12(r.$1, corto: true);
    final mismo = (r.$1 < 12 * 60) == (r.$2 < 12 * 60) && r.$1 != 12 * 60;
    return mismo ? a.substring(0, a.length - 6) : a;
  }

  @override
  Widget build(BuildContext context) {
    final e = Horario.estado(ahora);
    final color = colorAtencion(e.atencion, sobreOscuro: true);
    final tramos = Horario.tramosDe(ahora);
    final minuto = ahora.hour * 60 + ahora.minute;
    final dia = Horario.dias[ahora.weekday - 1];

    return Container(
      padding: EdgeInsets.fromLTRB(compacto ? 18 : 24, compacto ? 18 : 22, compacto ? 18 : 24, compacto ? 14 : 16),
      decoration: BoxDecoration(color: C.cafe, borderRadius: BorderRadius.circular(4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PuntoVivo(color: color, latir: e.abierto, tam: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Text(e.titulo, style: T.titulo(compacto ? 19 : 22, color: C.crema)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 22),
            child: Text(Horario.sinCortes(e.detalle), style: T.cuerpo(compacto ? 14 : 15, color: C.cremaSuave, height: 1.45)),
          ),
          SizedBox(height: compacto ? 18 : 22),
          Text('HOY, ${dia.toUpperCase()} ${ahora.day}', style: T.etiqueta(size: 9.5, color: C.cobre)),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              double x(int min) => w * (min - _ini) / (_fin - _ini);
              final enRango = tramos.isNotEmpty && minuto >= _ini && minuto <= _fin;
              const barraArriba = 24.0, barraAlto = 12.0;
              return SizedBox(
                height: 60,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Fondo de la barra (horas sin atención).
                    Positioned(
                      left: 0,
                      right: 0,
                      top: barraArriba,
                      height: barraAlto,
                      child: Container(
                        decoration: BoxDecoration(color: C.crema.withValues(alpha: .1), borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                    if (tramos.isEmpty)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: barraArriba + barraAlto + 6,
                        child: Text(
                          'Hoy no hay atención',
                          textAlign: TextAlign.center,
                          style: T.cuerpo(12.5, color: C.cremaSuave, height: 1.2),
                        ),
                      ),
                    // Tramos de atención; lo que ya pasó, más tenue.
                    for (final r in tramos)
                      Positioned(
                        left: x(r.$1),
                        width: x(r.$2) - x(r.$1),
                        top: barraArriba,
                        height: barraAlto,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const ColoredBox(color: C.cobre),
                              if (minuto > r.$1)
                                FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: ((minuto.clamp(r.$1, r.$2) - r.$1) / (r.$2 - r.$1)).toDouble(),
                                  child: ColoredBox(color: C.cafe.withValues(alpha: .55)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    // Horas de apertura y cierre, dentro del borde de cada tramo ("2:30" … "6 p. m.").
                    for (final r in tramos) ...[
                      Positioned(
                        left: x(r.$1),
                        top: barraArriba + barraAlto + 6,
                        child: Text(
                          Horario.sinCortes(_etiquetaInicio(r)),
                          style: T.cuerpo(compacto ? 11 : 12, color: C.cremaSuave, height: 1.2),
                        ),
                      ),
                      Positioned(
                        right: w - x(r.$2),
                        top: barraArriba + barraAlto + 6,
                        child: Text(
                          Horario.sinCortes(Horario.hora12(r.$2, corto: true)),
                          style: T.cuerpo(compacto ? 11 : 12, color: C.cremaSuave, height: 1.2),
                        ),
                      ),
                    ],
                    // Marca de la hora actual.
                    if (enRango) ...[
                      Positioned(
                        left: (x(minuto) - 30).clamp(0, w - 60),
                        width: 60,
                        top: 2,
                        child: Text(
                          'Ahora',
                          textAlign: TextAlign.center,
                          style: T.cuerpo(11.5, color: C.crema, w: FontWeight.w600, height: 1.2),
                        ),
                      ),
                      Positioned(
                        left: x(minuto) - 1,
                        width: 2,
                        top: barraArriba - 6,
                        height: barraAlto + 12,
                        child: Container(
                          decoration: BoxDecoration(color: C.crema, borderRadius: BorderRadius.circular(1)),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Horario de la semana en tres grupos, resaltando el de hoy.
class _TablaHorario extends StatelessWidget {
  const _TablaHorario({required this.grupoHoy});
  final int grupoHoy;

  static String _rango((int, int) r) => Horario.sinCortes('${Horario.hora12(r.$1)} – ${Horario.hora12(r.$2)}');

  @override
  Widget build(BuildContext context) {
    final grupos = [
      ('Lunes a viernes', Horario.tramos(DateTime.monday)),
      ('Sábado', Horario.tramos(DateTime.saturday)),
      ('Domingos y feriados', Horario.tramos(DateTime.sunday)),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final angosto = c.maxWidth < 560;
        Widget valor(String t, {bool cerrado = false}) => Text(
          t,
          style: T.cuerpo(14.5, color: cerrado ? C.cafeTexto : C.cafe, w: cerrado ? FontWeight.w400 : FontWeight.w500, height: 1.35),
        );
        Widget etiqueta(String t) => Text(t.toUpperCase(), style: T.etiqueta(size: 9.5, color: C.cafeTexto));
        const hoyChip = _ChipHoy();

        final filas = <Widget>[
          if (!angosto)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  const SizedBox(width: 150),
                  Expanded(child: etiqueta('Mañana')),
                  Expanded(child: etiqueta('Tarde')),
                ],
              ),
            ),
          for (final (i, (dia, tramos)) in grupos.indexed)
            Container(
              padding: EdgeInsets.symmetric(horizontal: angosto ? 14 : 16, vertical: angosto ? 12 : 15),
              decoration: BoxDecoration(
                color: i == grupoHoy ? C.fondo : null,
                border: Border(
                  left: BorderSide(color: i == grupoHoy ? C.cobre : Colors.transparent, width: 3),
                  top: BorderSide(color: C.linea.withValues(alpha: i == 0 ? 1 : .7)),
                ),
              ),
              child: angosto
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                dia,
                                style: T.cuerpo(15, color: C.cafe, w: FontWeight.w600, height: 1.3),
                              ),
                            ),
                            if (i == grupoHoy) ...[const SizedBox(width: 8), hoyChip],
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (tramos.isEmpty)
                          valor('Cerrado', cerrado: true)
                        else
                          for (final (j, r) in tramos.indexed)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: [
                                  SizedBox(width: 64, child: Text(j == 0 ? 'Mañana' : 'Tarde', style: T.cuerpo(13, height: 1.35))),
                                  valor(_rango(r)),
                                ],
                              ),
                            ),
                        if (tramos.length == 1)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                SizedBox(width: 64, child: Text('Tarde', style: T.cuerpo(13, height: 1.35))),
                                valor('Cerrado', cerrado: true),
                              ],
                            ),
                          ),
                      ],
                    )
                  : Row(
                      children: [
                        SizedBox(
                          width: 150,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dia,
                                style: T.cuerpo(15, color: C.cafe, w: FontWeight.w600, height: 1.3),
                              ),
                              if (i == grupoHoy) ...[const SizedBox(height: 5), hoyChip],
                            ],
                          ),
                        ),
                        if (tramos.isEmpty)
                          Expanded(child: valor('Cerrado', cerrado: true))
                        else ...[
                          Expanded(child: valor(_rango(tramos[0]))),
                          Expanded(child: tramos.length > 1 ? valor(_rango(tramos[1])) : valor('Cerrado', cerrado: true)),
                        ],
                      ],
                    ),
            ),
          Container(height: 1, color: C.linea),
        ];
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: filas);
      },
    );
  }
}

class _ChipHoy extends StatelessWidget {
  const _ChipHoy();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(color: C.cobre, borderRadius: BorderRadius.circular(2)),
    child: Text('HOY', style: T.etiqueta(size: 9, color: C.cafe)),
  );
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
          const SizedBox(height: 56),
          const _VentanaCusco(ancho: 230),
        ],
      ],
    );
    final lista = Column(
      children: [
        Container(height: 1, color: C.linea),
        for (final f in preguntasFrecuentes) _Pregunta(p: f.$1, r: f.$2),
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
            : Column(children: [cabecera, const SizedBox(height: 44), lista, const SizedBox(height: 64), const _VentanaCusco(ancho: 220)]),
      ),
    );
  }
}

/// Ventana en forma de arco (como el del sello) con la Plaza de Armas del Cusco de noche,
/// en video vertical de fondo. Sin video, queda el arco con el isotipo de la notaría.
class _VentanaCusco extends StatelessWidget {
  const _VentanaCusco({required this.ancho});
  final double ancho;

  @override
  Widget build(BuildContext context) {
    final alto = ancho * 1.42;
    return SizedBox(
      width: ancho + 18,
      height: alto + 18,
      child: Stack(
        children: [
          Positioned(
            left: 18,
            top: 18,
            child: _Arco(ancho: ancho, alto: alto, borde: C.cobre.withValues(alpha: .55)),
          ),
          Container(
            width: ancho,
            height: alto,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(ancho / 2)),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF4A3A2B), C.cafe, Color(0xFF2B231C)],
              ),
              boxShadow: [BoxShadow(color: C.cafe.withValues(alpha: .28), blurRadius: 36, offset: const Offset(0, 18))],
            ),
            child: Marca.isotipo(alto: ancho * .34, color: C.cobre.withValues(alpha: .5)),
          ),
          SizedBox(
            width: ancho,
            height: alto,
            child: VideoFondo(
              video: Config.videoCusco,
              arco: true,
              // Con YouTube (un Short) se muestra solo la parte de arriba, para que no se vean
              // su botón de «me gusta» ni el nombre del canal; con el archivo propio, todo.
              zoom: Config.videoCusco.archivo == null ? 1.4 : 1.0,
              foco: Config.videoCusco.archivo == null ? const Offset(.5, .2) : const Offset(.5, .4),
              altoMax: 1600,
              espera: 2500,
              filtro: 'saturate(.88) sepia(.14) contrast(1.03)',
              velo: 'linear-gradient(180deg, rgba(56,46,37,.06) 0%, rgba(56,46,37,.12) 60%, rgba(43,35,28,.4) 100%)',
            ),
          ),
        ],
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
                        Text('Escríbanos y con gusto le orientamos.', style: T.cuerpo(17, color: C.cafe.withValues(alpha: .85))),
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
                const SizedBox(height: 4),
                Text(Config.referencia, style: T.cuerpo(13.5, color: C.cremaSuave.withValues(alpha: .85), height: 1.45)),
                const SizedBox(height: 10),
                const EstadoAtencion(sobreOscuro: true, conDetalle: true),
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
      color: C.papel,
      padding: EdgeInsets.only(top: padSeccion(context), bottom: m ? 72 : 110),
      child: Contenedor(
        maxWidth: 1280,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const EncabezadoSeccion(etiqueta: 'Ubicación', titulo: 'Encuéntrenos en Sicuani'),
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
  static const secciones = ['Trámites y requisitos', 'Horario y contacto', 'Ubicación', 'Nosotros', 'Preguntas frecuentes'];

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
            padding: EdgeInsets.only(top: esc ? 64 : 52, bottom: esMovil(context) ? 150 : 28),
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
                        children: [
                          for (var i = 0; i < secciones.length; i++) _EnlacePie(texto: secciones[i], onTap: () => ir(i + 1)),
                          _EnlacePie(texto: 'Privacidad', onTap: () => abrir(direccionSitio().resolve('privacidad.html'))),
                        ],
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

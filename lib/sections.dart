import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';

import 'config.dart';
import 'models.dart';
import 'theme.dart';
import 'tramites.dart';
import 'widgets.dart';

bool esMovil(BuildContext c) => MediaQuery.sizeOf(c).width < 700;
bool esEscritorio(BuildContext c) => MediaQuery.sizeOf(c).width >= 1000;
double padSeccion(BuildContext c) => esMovil(c) ? 64 : 96;

// ───────────────────────────── PORTADA ─────────────────────────────
class Portada extends StatelessWidget {
  const Portada({super.key, required this.onBuscar, required this.onVerTramites});
  final ValueChanged<String> onBuscar;
  final VoidCallback onVerTramites;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final ancho = esEscritorio(context);
    return Container(
      decoration: const BoxDecoration(
        color: C.blanco,
        gradient: RadialGradient(center: Alignment(.9, -1.1), radius: 1.3, colors: [Color(0x26D4682C), Color(0x00FFFDFA)]),
        border: Border(bottom: BorderSide(color: C.cobre, width: 1.5)),
      ),
      child: Stack(children: [
        if (w > 760)
          Positioned(
            right: 24,
            top: 0,
            bottom: 0,
            width: 110,
            child: CustomPaint(painter: RombosPainter(opacidad: .45)),
          ),
        Contenedor(
          child: Padding(
            padding: EdgeInsets.only(top: esMovil(context) ? 48 : 84, bottom: esMovil(context) ? 56 : 96, right: w > 760 ? 110 : 0),
            child: _Aparecer(
              child: ancho
                  ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                      Expanded(flex: 13, child: _TextoPortada(onBuscar: onBuscar, onVerTramites: onVerTramites)),
                      const SizedBox(width: 56),
                      const Expanded(flex: 9, child: _TarjetaPortada()),
                    ])
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _TextoPortada(onBuscar: onBuscar, onVerTramites: onVerTramites),
                      const SizedBox(height: 40),
                      const _TarjetaPortada(),
                    ]),
            ),
          ),
        ),
      ]),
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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('SICUANI · CANCHIS · CUSCO', style: T.etiqueta()),
      const SizedBox(height: 18),
      Text('Notaría Jhonatan', style: T.marca(m ? 40 : 62)),
      const SizedBox(height: 10),
      Text('OLIVERA DOLMOS', style: T.marca(m ? 17 : 24, spacing: m ? 7 : 11, w: FontWeight.w500)),
      const SizedBox(height: 22),
      const Divisor(width: 340),
      const SizedBox(height: 18),
      Text(Config.lema, style: T.lema(m ? 23 : 28)),
      const SizedBox(height: 18),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Text(
          'Seguridad jurídica y fe pública para sus actos y contratos. Revise los requisitos de su trámite y consúltenos por WhatsApp antes de venir: le ahorramos tiempo y viajes.',
          style: T.cuerpo(m ? 17 : 18.5),
        ),
      ),
      const SizedBox(height: 28),
      // Buscador rápido
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: C.linea, width: 1.5),
            boxShadow: [BoxShadow(color: C.oscuro.withValues(alpha: .07), blurRadius: 24, offset: const Offset(0, 10))],
          ),
          child: Row(children: [
            const Icon(Icons.search_rounded, color: C.cobre),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: ctrl,
                onSubmitted: (_) => _buscar(),
                style: T.cuerpo(16.5, color: C.oscuro, height: 1.3),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: m ? '¿Qué trámite necesita?' : '¿Qué trámite necesita? Ej.: compraventa, poder…',
                  hintStyle: T.cuerpo(16, color: C.suave.withValues(alpha: .8), height: 1.3),
                ),
              ),
            ),
            Boton(texto: 'Buscar', estilo: EstiloBoton.cobre, compacto: true, onTap: _buscar),
          ]),
        ),
      ),
      const SizedBox(height: 22),
      Wrap(spacing: 14, runSpacing: 12, children: [
        Boton(texto: 'Consultar por WhatsApp', onTap: () => abrir(whatsappUri('Hola, Notaría Olivera Dolmos. Quisiera hacer una consulta sobre un trámite.'))),
        Boton(texto: 'Ver todos los trámites', estilo: EstiloBoton.borde, icon: Icons.arrow_downward_rounded, onTap: widget.onVerTramites),
      ]),
      const SizedBox(height: 36),
      Wrap(spacing: 30, runSpacing: 16, children: [
        _Cifra(valor: '${tramites.length}', texto: 'trámites con\nrequisitos'),
        const _Cifra(valor: '3', texto: 'pasos para\nsu trámite'),
        const _Cifra(valor: '6', texto: 'días de\natención'),
      ]),
    ]);
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({required this.valor, required this.texto});
  final String valor, texto;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Text(valor, style: T.titulo(40, color: C.cobre)),
        const SizedBox(width: 10),
        Text(texto, style: T.cuerpo(14, height: 1.3, w: FontWeight.w600)),
      ]);
}

class _TarjetaPortada extends StatelessWidget {
  const _TarjetaPortada();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: C.blanco,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: C.linea, width: 1.5),
        boxShadow: [BoxShadow(color: C.oscuro.withValues(alpha: .10), blurRadius: 40, offset: const Offset(0, 18))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Image.asset('assets/img/icono.png', height: 128, filterQuality: FilterQuality.high)),
        const SizedBox(height: 14),
        Center(child: Text('NOTARÍA', style: T.marca(15, spacing: 6, color: C.cobre))),
        const SizedBox(height: 18),
        _Dato(icon: Icons.location_on_outlined, titulo: Config.direccion, sub: Config.ciudad),
        _Dato(
          icon: Icons.schedule_rounded,
          titulo: 'Lun. a Vie. 9:00 – 1:00 y 2:30 – 6:00',
          sub: 'Sábados 9:00 a.m. – 1:00 p.m.',
          extra: const Padding(padding: EdgeInsets.only(top: 8), child: EstadoAtencion()),
        ),
        _Dato(
          iconWidget: const WaIcon(color: C.cobre, size: 22),
          titulo: 'WhatsApp: ${Config.whatsappVisible}',
          sub: 'Respuesta en horario de atención',
        ),
      ]),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({this.icon, this.iconWidget, required this.titulo, required this.sub, this.extra});
  final IconData? icon;
  final Widget? iconWidget;
  final String titulo, sub;
  final Widget? extra;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.borde))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          iconWidget ?? Icon(icon, color: C.cobre, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: T.cuerpo(16, color: C.oscuro, w: FontWeight.w600, height: 1.35)),
              Text(sub, style: T.cuerpo(14.5, height: 1.4)),
              ?extra,
            ]),
          ),
        ]),
      );
}

class _Aparecer extends StatelessWidget {
  const _Aparecer({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: ch)),
        child: child,
      );
}

// ───────────────────────────── PASOS ─────────────────────────────
class Pasos extends StatelessWidget {
  const Pasos({super.key});
  static const _pasos = [
    (Icons.description_outlined, 'Revise los requisitos', 'Busque su trámite en la lista y vea los documentos que necesita reunir.'),
    (null, 'Consulte por WhatsApp', 'Escríbanos desde el botón del trámite. Le indicamos el costo y revisamos sus documentos.'),
    (Icons.draw_outlined, 'Venga a firmar', 'Acérquese a la notaría con sus documentos originales y DNI vigente para la firma.'),
  ];
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
      child: Contenedor(
        child: Column(children: [
          const EncabezadoSeccion(
            etiqueta: 'Así de simple',
            titulo: 'Su trámite en 3 pasos',
            subtitulo: 'Le ayudamos a llegar a la notaría con todo listo, para que no pierda tiempo ni viajes.',
          ),
          const SizedBox(height: 48),
          Grilla(minAncho: 300, espacio: 24, children: [
            for (var i = 0; i < _pasos.length; i++)
              TarjetaHover(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Circulo(
                      icon: _pasos[i].$1,
                      size: 56,
                      child: _pasos[i].$1 == null ? const WaIcon(color: C.cobre, size: 26) : null,
                    ),
                    const Spacer(),
                    Text('0${i + 1}', style: T.titulo(54, color: C.cobreClaro.withValues(alpha: 1))),
                  ]),
                  const SizedBox(height: 18),
                  Text(_pasos[i].$2.toUpperCase(), style: T.titulo(21, w: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(_pasos[i].$3, style: T.cuerpo(16)),
                ]),
              ),
          ]),
        ]),
      ),
    );
  }
}

// ───────────────────────────── TRÁMITES ─────────────────────────────
class SeccionTramites extends StatefulWidget {
  const SeccionTramites({super.key, required this.busqueda});
  final ValueNotifier<String> busqueda;
  @override
  State<SeccionTramites> createState() => _SeccionTramitesState();
}

class _SeccionTramitesState extends State<SeccionTramites> {
  Categoria? cat;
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

  @override
  Widget build(BuildContext context) {
    final q = _norm(ctrl.text.trim());
    final lista = tramites
        .where((t) => (cat == null || t.cat == cat) && (q.isEmpty || _norm('${t.titulo} ${t.desc}').contains(q)))
        .toList();

    return Container(
      decoration: const BoxDecoration(
        color: C.blanco,
        border: Border.symmetric(horizontal: BorderSide(color: C.borde, width: 1.5)),
      ),
      padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
      child: Contenedor(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const EncabezadoSeccion(
            etiqueta: 'Trámites y requisitos',
            titulo: '¿Qué trámite necesita realizar?',
            subtitulo: 'Toque un trámite para ver sus requisitos y consultarlo por WhatsApp con el mensaje ya escrito.',
          ),
          const SizedBox(height: 40),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 16,
            spacing: 16,
            children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                _Chip(texto: 'Todos', activo: cat == null, onTap: () => setState(() => cat = null)),
                for (final c in Categoria.values)
                  _Chip(texto: c.nombre, activo: cat == c, onTap: () => setState(() => cat = c)),
              ]),
              SizedBox(
                width: esMovil(context) ? double.infinity : 300,
                child: TextField(
                  controller: ctrl,
                  onChanged: (_) => setState(() {}),
                  style: T.cuerpo(16, color: C.oscuro, height: 1.3),
                  decoration: InputDecoration(
                    hintText: 'Buscar trámite…',
                    hintStyle: T.cuerpo(15.5, height: 1.3),
                    prefixIcon: const Icon(Icons.search_rounded, color: C.cobre),
                    suffixIcon: ctrl.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar',
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () => setState(ctrl.clear),
                          ),
                    filled: true,
                    fillColor: C.crema,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: C.borde, width: 1.5)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: C.cobre, width: 1.5)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            lista.length == tramites.length ? '${lista.length} trámites' : '${lista.length} de ${tramites.length} trámites',
            style: T.cuerpo(14, w: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: lista.isEmpty
                ? _SinResultados(key: const ValueKey('vacio'), consulta: ctrl.text)
                : Grilla(
                    key: ValueKey('$cat|$q'),
                    minAncho: 255,
                    children: [for (final t in lista) _TarjetaTramite(t: t)],
                  ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: C.crema,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: C.linea, width: 1.5),
            ),
            child: Row(children: [
              const Circulo(icon: Icons.verified_user_outlined, size: 46),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('IMPORTANTE', style: T.titulo(18, color: C.cobre)),
                  const SizedBox(height: 4),
                  Text(
                    'Los requisitos son referenciales y pueden variar según cada caso. La documentación será evaluada por la Notaría: confirme por WhatsApp los documentos y el costo antes de venir.',
                    style: T.cuerpo(15.5),
                  ),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.texto, required this.activo, required this.onTap});
  final String texto;
  final bool activo;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: activo ? C.cobre : C.crema,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: activo ? C.cobre : C.borde, width: 1.5),
            ),
            child: Text(texto, style: T.cuerpo(14.5, color: activo ? Colors.white : C.suave, w: FontWeight.w600, height: 1.2)),
          ),
        ),
      );
}

const _iconosCat = {
  Categoria.escrituras: Icons.gavel_rounded,
  Categoria.poderes: Icons.handshake_outlined,
  Categoria.legalizaciones: Icons.approval_outlined,
  Categoria.nocontenciosos: Icons.family_restroom_outlined,
  Categoria.vehicular: Icons.directions_car_outlined,
};

class _TarjetaTramite extends StatelessWidget {
  const _TarjetaTramite({required this.t});
  final Tramite t;
  @override
  Widget build(BuildContext context) {
    return TarjetaHover(
      color: C.crema,
      padding: const EdgeInsets.all(24),
      onTap: () => mostrarTramite(context, t),
      child: SizedBox(
        height: 236,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: C.cobreClaro, borderRadius: BorderRadius.circular(12)),
              child: Icon(_iconosCat[t.cat], color: C.cobreOsc, size: 23),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(t.cat.nombre.toUpperCase(),
                  maxLines: 2, style: T.cuerpo(11.5, color: C.cobreOsc, w: FontWeight.w700, height: 1.3).copyWith(letterSpacing: 1.2)),
            ),
          ]),
          const SizedBox(height: 16),
          Text(t.titulo.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: T.titulo(20, w: FontWeight.w600)),
          const SizedBox(height: 8),
          Expanded(child: Text(t.desc, maxLines: 3, overflow: TextOverflow.ellipsis, style: T.cuerpo(15))),
          Row(children: [
            Text('Ver ${t.req.length} requisitos', style: T.cuerpo(15, color: C.cobreOsc, w: FontWeight.w700)),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_rounded, size: 18, color: C.cobre),
          ]),
        ]),
      ),
    );
  }
}

class _SinResultados extends StatelessWidget {
  const _SinResultados({super.key, required this.consulta});
  final String consulta;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Column(children: [
          const Icon(Icons.search_off_rounded, size: 48, color: C.linea),
          const SizedBox(height: 12),
          Text('No encontramos "$consulta" en la lista.', textAlign: TextAlign.center, style: T.cuerpo(17, color: C.oscuro)),
          const SizedBox(height: 16),
          Boton(
            texto: 'Consultarlo por WhatsApp',
            onTap: () => abrir(whatsappUri('Hola, Notaría Olivera Dolmos. Quisiera consultar por el trámite: $consulta')),
          ),
        ]),
      );
}

Future<void> mostrarTramite(BuildContext context, Tramite t) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar',
    barrierColor: C.oscuro.withValues(alpha: .6),
    transitionDuration: const Duration(milliseconds: 260),
    transitionBuilder: (_, a, _, child) => FadeTransition(
      opacity: a,
      child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: child),
    ),
    pageBuilder: (ctx, _, _) => _DialogoTramite(t: t),
  );
}

class _DialogoTramite extends StatelessWidget {
  const _DialogoTramite({required this.t});
  final Tramite t;
  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(m ? 12 : 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 680, maxHeight: MediaQuery.sizeOf(context).height * .9),
          child: Material(
            color: C.blanco,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: EdgeInsets.fromLTRB(m ? 22 : 30, 26, 16, 20),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.cobre, width: 1.5))),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (!m) ...[Circulo(icon: _iconosCat[t.cat], size: 52), const SizedBox(width: 18)],
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.cat.nombre.toUpperCase(), style: T.etiqueta().copyWith(fontSize: 12, letterSpacing: 2.4)),
                      const SizedBox(height: 6),
                      Text(t.titulo.toUpperCase(), style: T.titulo(m ? 24 : 30)),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    style: IconButton.styleFrom(backgroundColor: C.cobreClaro, foregroundColor: C.cobreOsc),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ]),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(m ? 22 : 30, 22, m ? 22 : 30, 28),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.desc, style: T.cuerpo(16.5)),
                    const SizedBox(height: 22),
                    Text('REQUISITOS', style: T.titulo(24, color: C.cobre)),
                    Container(margin: const EdgeInsets.only(top: 4, bottom: 16), width: 120, height: 2, color: C.cobre),
                    for (var i = 0; i < t.req.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          SizedBox(width: 30, child: Text('${i + 1}.', style: T.cuerpo(16.5, color: C.cobre, w: FontWeight.w700))),
                          Expanded(child: Text(t.req[i], style: T.cuerpo(16.5, color: C.oscuro))),
                        ]),
                      ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: C.linea, width: 1.5)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('IMPORTANTE', style: T.titulo(17, color: C.cobre)),
                        const SizedBox(height: 4),
                        Text(
                          '${t.nota != null ? '${t.nota} ' : ''}La documentación será evaluada por la Notaría; según su caso podrían requerirse datos o documentos adicionales.',
                          style: T.cuerpo(15),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 22),
                    Boton(
                      texto: 'Consultar este trámite',
                      onTap: () => abrir(whatsappUri(
                          'Hola, Notaría Olivera Dolmos. Quisiera información sobre el trámite de: *${t.titulo}*. ¿Me pueden indicar requisitos y costo?')),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── NOSOTROS ─────────────────────────────
class Nosotros extends StatelessWidget {
  const Nosotros({super.key});
  static const _valores = [
    (Icons.verified_user_outlined, 'Seguridad jurídica', 'Cada documento es revisado con rigor para proteger sus derechos.'),
    (Icons.balance_rounded, 'Imparcialidad', 'Actuamos con objetividad y ética frente a todas las partes.'),
    (Icons.bolt_rounded, 'Agilidad', 'Orientación previa por WhatsApp para que su trámite avance sin demoras.'),
    (Icons.groups_2_outlined, 'Trato cercano', 'Le explicamos cada paso en un lenguaje claro y sencillo.'),
  ];

  @override
  Widget build(BuildContext context) {
    final texto = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const EncabezadoSeccion(
        etiqueta: 'Nosotros',
        titulo: 'Fe pública al servicio de Sicuani y Canchis',
        centrado: false,
        claro: true,
      ),
      const SizedBox(height: 20),
      Text.rich(
        TextSpan(style: T.cuerpo(17, color: const Color(0xFFD9CABD)), children: const [
          TextSpan(text: 'La Notaría Olivera Dolmos, a cargo del Notario '),
          TextSpan(text: 'Jhonatan Olivera Dolmos', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          TextSpan(text: ', brinda servicios notariales a personas, familias y empresas de Sicuani y la provincia de Canchis, en Cusco.'),
        ]),
      ),
      const SizedBox(height: 14),
      Text(
        'Nuestro compromiso es dar seguridad jurídica a cada acto que pasa por la notaría, con atención cercana, orientación clara sobre los requisitos y tiempos de entrega responsables.',
        style: T.cuerpo(17, color: const Color(0xFFD9CABD)),
      ),
      const SizedBox(height: 26),
      Wrap(spacing: 28, runSpacing: 20, children: const [
        _MV(t: 'Misión', d: 'Brindar servicios notariales confiables, oportunos y accesibles, otorgando seguridad jurídica a nuestros usuarios.'),
        _MV(t: 'Visión', d: 'Ser la notaría de referencia en la provincia de Canchis por nuestra calidad de atención y transparencia.'),
      ]),
    ]);

    final valores = Grilla(minAncho: 230, espacio: 18, children: [
      for (final v in _valores)
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: C.cobre.withValues(alpha: .35), width: 1.3),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Circulo(icon: v.$1, size: 50, fondo: C.oscuro),
            const SizedBox(height: 16),
            Text(v.$2.toUpperCase(), style: T.titulo(19, color: Colors.white, w: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(v.$3, style: T.cuerpo(15, color: const Color(0xFFC4B2A4))),
          ]),
        ),
    ]);

    return Container(
      color: C.oscuro,
      child: Stack(children: [
        Positioned(
          left: -40,
          top: 0,
          bottom: 0,
          width: 110,
          child: CustomPaint(painter: RombosPainter(opacidad: .18)),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
          child: Contenedor(
            child: esEscritorio(context)
                ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    Expanded(child: texto),
                    const SizedBox(width: 64),
                    Expanded(child: valores),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [texto, const SizedBox(height: 40), valores]),
          ),
        ),
      ]),
    );
  }
}

class _MV extends StatelessWidget {
  const _MV({required this.t, required this.d});
  final String t, d;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 250),
        child: Container(
          padding: const EdgeInsets.only(left: 16),
          decoration: const BoxDecoration(border: Border(left: BorderSide(color: C.cobre, width: 2))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.toUpperCase(), style: T.titulo(19, color: C.cobre)),
            const SizedBox(height: 4),
            Text(d, style: T.cuerpo(15, color: const Color(0xFFC4B2A4))),
          ]),
        ),
      );
}

// ───────────────────────────── HORARIO ─────────────────────────────
class SeccionHorario extends StatelessWidget {
  const SeccionHorario({super.key});
  static const _dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
  static const _ini = 8 * 60, _fin = 19 * 60;

  String _hora(int m) {
    final h = m ~/ 60, mm = m % 60;
    final h12 = h > 12 ? h - 12 : h;
    return '$h12:${mm.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final hoy = Horario.diaHoy;
    final grafico = Container(
      padding: EdgeInsets.all(m ? 20 : 30),
      decoration: BoxDecoration(
        color: C.blanco,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: C.borde, width: 1.5),
        boxShadow: [BoxShadow(color: C.oscuro.withValues(alpha: .05), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('HORARIO SEMANAL', style: T.titulo(20)),
          const Spacer(),
          const EstadoAtencion(),
        ]),
        const SizedBox(height: 20),
        if (!m)
          Padding(
            padding: const EdgeInsets.only(left: 110, bottom: 6),
            child: Row(children: [
              for (final h in [8, 10, 12, 14, 16, 18]) ...[
                Text(h > 12 ? '${h - 12} p.m.' : '$h ${h == 12 ? 'p.m.' : 'a.m.'}', style: T.cuerpo(12.5)),
                if (h != 18) const Spacer(),
              ],
            ]),
          ),
        for (var d = 1; d <= 7; d++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
              color: d == hoy ? C.cobreClaro : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: m
                ? Row(children: [
                    SizedBox(
                      width: 92,
                      child: Text(_dias[d - 1] + (d == hoy ? ' (hoy)' : ''),
                          style: T.cuerpo(15, color: C.oscuro, w: d == hoy ? FontWeight.w700 : FontWeight.w600)),
                    ),
                    Expanded(
                      child: Text(
                        Horario.tramos(d).isEmpty ? 'Cerrado' : Horario.tramos(d).map((r) => '${_hora(r.$1)} – ${_hora(r.$2)}').join('  ·  '),
                        textAlign: TextAlign.right,
                        style: T.cuerpo(15, color: Horario.tramos(d).isEmpty ? C.suave : C.oscuro, w: FontWeight.w600),
                      ),
                    ),
                  ])
                : Row(children: [
                    SizedBox(
                      width: 100,
                      child: Text(_dias[d - 1], style: T.cuerpo(15.5, color: C.oscuro, w: d == hoy ? FontWeight.w700 : FontWeight.w600)),
                    ),
                    Expanded(
                      child: LayoutBuilder(builder: (_, c) {
                        final tr = Horario.tramos(d);
                        return SizedBox(
                          height: 30,
                          child: Stack(children: [
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(color: C.crema, borderRadius: BorderRadius.circular(8), border: Border.all(color: C.borde)),
                              ),
                            ),
                            if (tr.isEmpty)
                              Center(child: Text('Cerrado', style: T.cuerpo(13.5, w: FontWeight.w600))),
                            for (final r in tr)
                              Positioned(
                                left: c.maxWidth * (r.$1 - _ini) / (_fin - _ini),
                                width: c.maxWidth * (r.$2 - r.$1) / (_fin - _ini),
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: d == hoy ? [C.cobreOsc, C.cobre] : [C.cobre, const Color(0xFFE08A55)]),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text('${_hora(r.$1)} – ${_hora(r.$2)}',
                                      maxLines: 1, style: T.cuerpo(13, color: Colors.white, w: FontWeight.w700, height: 1)),
                                ),
                              ),
                          ]),
                        );
                      }),
                    ),
                  ]),
          ),
        const SizedBox(height: 6),
        Text('Domingos y feriados: cerrado. Los mensajes de WhatsApp fuera de horario se responden el siguiente día hábil.',
            style: T.cuerpo(14)),
      ]),
    );

    final tarjetas = Column(children: [
      _TarjetaContacto(
        icono: const Icon(Icons.location_on_outlined, color: C.cobre, size: 26),
        titulo: 'Dirección',
        lineas: const [Config.direccion, Config.ciudad],
        boton: Boton(texto: 'Cómo llegar', estilo: EstiloBoton.borde, icon: Icons.directions_rounded, compacto: true, onTap: () => abrir(comoLlegarUri)),
      ),
      const SizedBox(height: 18),
      _TarjetaContacto(
        icono: const WaIcon(color: C.cobre, size: 24),
        titulo: 'WhatsApp',
        lineas: const [Config.whatsappVisible, 'Consultas, costos y revisión de documentos'],
        boton: Boton(texto: 'Abrir chat', compacto: true, onTap: () => abrir(whatsappUri(Config.mensajeGeneral))),
      ),
    ]);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
      child: Contenedor(
        child: Column(children: [
          const EncabezadoSeccion(
            etiqueta: 'Horario y contacto',
            titulo: 'Cuándo atendemos',
            subtitulo: 'Para trámites que requieren firma, recuerde traer su DNI original vigente.',
          ),
          const SizedBox(height: 44),
          esEscritorio(context)
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 3, child: grafico),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: tarjetas),
                ])
              : Column(children: [grafico, const SizedBox(height: 18), tarjetas]),
        ]),
      ),
    );
  }
}

class _TarjetaContacto extends StatelessWidget {
  const _TarjetaContacto({required this.icono, required this.titulo, required this.lineas, required this.boton});
  final Widget icono;
  final String titulo;
  final List<String> lineas;
  final Widget boton;
  @override
  Widget build(BuildContext context) => TarjetaHover(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [icono, const SizedBox(width: 10), Text(titulo.toUpperCase(), style: T.titulo(20))]),
          const SizedBox(height: 10),
          Text(lineas[0], style: T.cuerpo(18, color: C.oscuro, w: FontWeight.w600)),
          Text(lineas[1], style: T.cuerpo(15)),
          const SizedBox(height: 16),
          boton,
        ]),
      );
}

// ───────────────────────────── PREGUNTAS ─────────────────────────────
class Preguntas extends StatelessWidget {
  const Preguntas({super.key});
  static const _faq = [
    ('¿Cuánto cuesta mi trámite?', 'El costo depende del tipo de trámite, del valor del acto y del número de partes o páginas. Escríbanos por WhatsApp indicando su trámite y le daremos un presupuesto sin compromiso.'),
    ('¿Necesito sacar cita?', 'Para trámites simples como legalizaciones de firma o copias puede acercarse en nuestro horario de atención. Para escrituras, asuntos no contenciosos y constataciones le recomendamos coordinar previamente por WhatsApp.'),
    ('¿Puedo enviar mis documentos por WhatsApp para que los revisen?', 'Sí. Puede enviarnos fotos o archivos PDF de sus documentos para una revisión previa. Esto evita observaciones y viajes innecesarios. Para la firma deberá presentar los originales.'),
    ('¿Cuánto demora una escritura pública?', 'Depende del trámite y de que la documentación esté completa. Una vez firmada, la notaría emite el parte notarial para su inscripción en SUNARP. Le informaremos el plazo estimado al momento de su consulta.'),
    ('¿Ustedes redactan la minuta?', 'Sí, podemos orientarle en la elaboración de la minuta con la firma de abogado. Consúltenos para indicarle qué información necesitamos.'),
    ('¿Qué pasa si una de las partes no puede venir a firmar?', 'Puede otorgar un poder por escritura pública a favor de un apoderado, o coordinar con nosotros otra fecha. Consúltenos su caso particular.'),
    ('¿Qué medios de pago aceptan?', 'Consulte por WhatsApp los medios de pago disponibles. Recuerde que, por ley de bancarización, ciertas operaciones (como compraventas) deben acreditar el pago a través de entidades financieras.'),
    ('¿Atienden fuera del horario?', 'Los mensajes de WhatsApp recibidos fuera del horario de atención se responden el siguiente día hábil. Para casos urgentes, escríbanos y evaluaremos su situación.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.blanco,
      padding: EdgeInsets.symmetric(vertical: padSeccion(context)),
      child: Contenedor(
        maxWidth: 900,
        child: Column(children: [
          const EncabezadoSeccion(etiqueta: 'Preguntas frecuentes', titulo: 'Resolvemos sus dudas'),
          const SizedBox(height: 40),
          for (final f in _faq)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
                  childrenPadding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                  backgroundColor: C.crema,
                  collapsedBackgroundColor: C.crema,
                  iconColor: C.cobre,
                  collapsedIconColor: C.cobre,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: C.cobre, width: 1.5)),
                  collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: C.borde, width: 1.5)),
                  expandedAlignment: Alignment.centerLeft,
                  title: Text(f.$1, style: T.cuerpo(17, color: C.oscuro, w: FontWeight.w700, height: 1.35)),
                  children: [Text(f.$2, style: T.cuerpo(16))],
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

// ───────────────────────────── LLAMADO FINAL ─────────────────────────────
class LlamadoFinal extends StatelessWidget {
  const LlamadoFinal({super.key});
  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: m ? 56 : 80),
      child: Contenedor(
        child: Container(
          padding: EdgeInsets.all(m ? 28 : 48),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(colors: [C.cobreOsc, C.cobre, Color(0xFFE08A55)]),
            boxShadow: [BoxShadow(color: C.cobre.withValues(alpha: .3), blurRadius: 40, offset: const Offset(0, 18))],
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 24,
            spacing: 24,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text('¿TIENE DUDAS SOBRE SU TRÁMITE?', style: T.titulo(m ? 26 : 36, color: Colors.white)),
                const SizedBox(height: 8),
                Text('Escríbanos y le orientamos antes de que venga a la notaría.', style: T.cuerpo(17, color: Colors.white.withValues(alpha: .92))),
              ]),
              Boton(
                texto: 'Escribir al ${Config.whatsappVisible}',
                estilo: EstiloBoton.blanco,
                onTap: () => abrir(whatsappUri('Hola, Notaría Olivera Dolmos. Quisiera hacer una consulta sobre un trámite.')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── MAPA ─────────────────────────────
class SeccionMapa extends StatefulWidget {
  const SeccionMapa({super.key});
  @override
  State<SeccionMapa> createState() => _SeccionMapaState();
}

class _SeccionMapaState extends State<SeccionMapa> {
  final mapa = MapController();
  static const _zoomInicial = 17.0;

  void _zoom(double d) {
    final cam = mapa.camera;
    mapa.move(cam.center, (cam.zoom + d).clamp(5, 19));
  }

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final escritorio = esEscritorio(context);

    final mapaWidget = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(children: [
        FlutterMap(
          mapController: mapa,
          options: const MapOptions(
            initialCenter: Config.ubicacion,
            initialZoom: _zoomInicial,
            minZoom: 5,
            maxZoom: 19,
            interactionOptions: InteractionOptions(
              flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom | InteractiveFlag.flingAnimation,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'pe.notariaoliveradolmos.web',
              maxZoom: 19,
            ),
            const MarkerLayer(markers: [
              Marker(
                point: Config.ubicacion,
                width: 240,
                height: 120,
                alignment: Alignment.topCenter,
                child: PinNotaria(),
              ),
            ]),
          ],
        ),
        Positioned(
          right: 10,
          bottom: 8,
          child: GestureDetector(
            onTap: () => abrir(Uri.parse('https://www.openstreetmap.org/copyright')),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .85), borderRadius: BorderRadius.circular(6)),
              child: Text('© OpenStreetMap', style: T.cuerpo(12, color: C.suave, height: 1.2)),
            ),
          ),
        ),
        Positioned(
          right: 14,
          top: 14,
          child: Column(children: [
            _BotonMapa(icon: Icons.add_rounded, tip: 'Acercar', onTap: () => _zoom(1)),
            const SizedBox(height: 8),
            _BotonMapa(icon: Icons.remove_rounded, tip: 'Alejar', onTap: () => _zoom(-1)),
            const SizedBox(height: 8),
            _BotonMapa(icon: Icons.my_location_rounded, tip: 'Volver a la notaría', onTap: () => mapa.move(Config.ubicacion, _zoomInicial)),
          ]),
        ),
      ]),
    );

    final info = Container(
      width: escritorio ? 360 : double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: C.blanco,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.linea, width: 1.5),
        boxShadow: [BoxShadow(color: C.oscuro.withValues(alpha: .16), blurRadius: 40, offset: const Offset(0, 16))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Image.asset('assets/img/icono.png', height: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('NOTARÍA JHONATAN', style: T.marca(15)),
              Text('OLIVERA DOLMOS', style: T.marca(11, spacing: 3.5, w: FontWeight.w500)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.location_on_rounded, color: C.cobre, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(Config.direccion, style: T.cuerpo(17, color: C.oscuro, w: FontWeight.w700, height: 1.3)),
              Text(Config.ciudad, style: T.cuerpo(15, height: 1.4)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.schedule_rounded, color: C.cobre, size: 22),
          const SizedBox(width: 10),
          const EstadoAtencion(),
        ]),
        const SizedBox(height: 20),
        Wrap(spacing: 10, runSpacing: 10, children: [
          Boton(texto: 'Cómo llegar', estilo: EstiloBoton.cobre, icon: Icons.directions_rounded, compacto: true, onTap: () => abrir(comoLlegarUri)),
          Boton(texto: 'WhatsApp', compacto: true, onTap: () => abrir(whatsappUri('Hola, Notaría Olivera Dolmos. Quisiera confirmar su ubicación para ir a la notaría.'))),
        ]),
      ]),
    );

    return Container(
      color: C.crema,
      padding: EdgeInsets.only(top: padSeccion(context), bottom: m ? 56 : 80),
      child: Contenedor(
        maxWidth: 1240,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const EncabezadoSeccion(
            etiqueta: 'Ubicación',
            titulo: 'Encuéntrenos en Sicuani',
            subtitulo: 'Arrastre el mapa, acérquese con los botones + y – y toque "Cómo llegar" para abrir la ruta en su celular.',
          ),
          const SizedBox(height: 40),
          if (escritorio)
            SizedBox(
              height: 540,
              child: Stack(children: [
                Positioned.fill(child: mapaWidget),
                Positioned(left: 24, bottom: 40, child: info),
              ]),
            )
          else ...[
            SizedBox(height: m ? 380 : 460, child: mapaWidget),
            const SizedBox(height: 18),
            info,
          ],
        ]),
      ),
    );
  }
}

class _BotonMapa extends StatelessWidget {
  const _BotonMapa({required this.icon, required this.tip, required this.onTap});
  final IconData icon;
  final String tip;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: tip,
        child: Material(
          color: C.blanco,
          elevation: 3,
          shadowColor: C.oscuro.withValues(alpha: .3),
          shape: const CircleBorder(side: BorderSide(color: C.linea)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 46, height: 46, child: Icon(icon, color: C.cobreOsc)),
          ),
        ),
      );
}

/// Pin animado con la etiqueta de la notaría.
class PinNotaria extends StatefulWidget {
  const PinNotaria({super.key});
  @override
  State<PinNotaria> createState() => _PinNotariaState();
}

class _PinNotariaState extends State<PinNotaria> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: a,
      builder: (_, _) {
        final salto = math.sin(a.value * math.pi * 2).abs() * 6;
        return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: C.oscuro,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Text('Notaría Olivera Dolmos', style: T.cuerpo(13.5, color: Colors.white, w: FontWeight.w700, height: 1.2)),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 64,
            width: 80,
            child: Stack(alignment: Alignment.bottomCenter, clipBehavior: Clip.none, children: [
              // Onda que se expande en el punto exacto
              Positioned(
                bottom: -10 * (1 + a.value),
                child: Opacity(
                  opacity: (1 - a.value) * .7,
                  child: Container(
                    width: 20 + 40 * a.value,
                    height: (20 + 40 * a.value) * .45,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.elliptical(30 + 40 * a.value, 12 + 18 * a.value)),
                      border: Border.all(color: C.cobre, width: 2),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: salto,
                child: Container(
                  decoration: BoxDecoration(boxShadow: [BoxShadow(color: C.cobreOsc.withValues(alpha: .35), blurRadius: 14, offset: const Offset(0, 6))]),
                  child: const Icon(Icons.location_on, size: 54, color: C.cobre),
                ),
              ),
              Positioned(
                bottom: salto + 26,
                child: Container(width: 14, height: 14, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}

// ───────────────────────────── PIE ─────────────────────────────
class Pie extends StatelessWidget {
  const Pie({super.key, required this.ir});
  final void Function(int) ir;
  static const secciones = ['Trámites y requisitos', 'Nosotros', 'Horario y contacto', 'Preguntas frecuentes', 'Ubicación'];

  @override
  Widget build(BuildContext context) {
    final cols = [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Image.asset('assets/img/logo.png', height: 66),
        const SizedBox(height: 14),
        Text(Config.lema, style: T.lema(21, color: const Color(0xFFF1E3D8))),
        const SizedBox(height: 8),
        Text('Servicios notariales en Sicuani, provincia de Canchis, Cusco.', style: T.cuerpo(15, color: const Color(0xFFB8A597))),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ENLACES', style: T.titulo(17, color: Colors.white)),
        const SizedBox(height: 12),
        for (var i = 0; i < secciones.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _EnlacePie(texto: secciones[i], onTap: () => ir(i + 1)),
          ),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('CONTACTO', style: T.titulo(17, color: Colors.white)),
        const SizedBox(height: 12),
        Text('${Config.direccion}, ${Config.ciudad}', style: T.cuerpo(15, color: const Color(0xFFB8A597))),
        const SizedBox(height: 8),
        _EnlacePie(texto: 'WhatsApp: ${Config.whatsappVisible}', onTap: () => abrir(whatsappUri(Config.mensajeGeneral))),
        const SizedBox(height: 8),
        Text('L–V 9:00–13:00 y 14:30–18:00\nSáb. 9:00–13:00', style: T.cuerpo(15, color: const Color(0xFFB8A597))),
      ]),
    ];
    return Container(
      color: C.oscuro,
      child: Column(children: [
        const Greca(opacidad: .45),
        Padding(
          padding: const EdgeInsets.only(top: 52, bottom: 28),
          child: Contenedor(
            child: Column(children: [
              esEscritorio(context)
                  ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(flex: 4, child: cols[0]),
                      const SizedBox(width: 40),
                      Expanded(flex: 3, child: cols[1]),
                      const SizedBox(width: 40),
                      Expanded(flex: 3, child: cols[2]),
                    ])
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [cols[0], const SizedBox(height: 32), cols[1], const SizedBox(height: 24), cols[2]]),
              const SizedBox(height: 36),
              Container(height: 1, color: Colors.white.withValues(alpha: .1)),
              const SizedBox(height: 20),
              Text('© ${DateTime.now().year} Notaría Olivera Dolmos. Todos los derechos reservados.',
                  textAlign: TextAlign.center, style: T.cuerpo(13.5, color: const Color(0xFF9C8A7D))),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _EnlacePie extends StatefulWidget {
  const _EnlacePie({required this.texto, required this.onTap});
  final String texto;
  final VoidCallback onTap;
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
          child: Text(widget.texto, style: T.cuerpo(15, color: h ? C.cobre : const Color(0xFFB8A597))),
        ),
      );
}

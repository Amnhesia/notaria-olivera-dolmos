import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'abrir.dart';
import 'asistente.dart';
import 'config.dart';
import 'enlaces.dart';
import 'estadisticas.dart';
import 'glosario.dart';
import 'idioma.dart';
import 'models.dart';
import 'sections.dart';
import 'theme.dart';
import 'tramites.dart';
import 'widgets.dart';

void main() => runApp(const NotariaApp());

class NotariaApp extends StatelessWidget {
  const NotariaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Notaría Jonathan Olivera Dolmos | Sicuani - Cusco',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: idioma,
    supportedLocales: const [idioma],
    localizationsDelegates: textosEnEspanol,
    home: const Inicio(),
  );
}

class Inicio extends StatefulWidget {
  const Inicio({super.key});
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  final scroll = ScrollController();
  final busqueda = ValueNotifier('');
  final claves = List.generate(6, (_) => GlobalKey());
  final scaffold = GlobalKey<ScaffoldState>();
  bool conSombra = false;

  /// En el celular los botones flotantes aparecen al bajar: al inicio taparían el buscador y los
  /// accesos rápidos, y la portada ya tiene su propio botón de WhatsApp.
  bool pasoPortada = false;

  static const menu = ['Inicio', 'Trámites', 'Horario', 'Ubicación', 'Nosotros', 'Preguntas'];

  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      final s = scroll.offset > 8;
      final p = scroll.offset > MediaQuery.sizeOf(context).height * .85;
      if (s != conSombra || p != pasoPortada) {
        setState(() {
          conSombra = s;
          pasoPortada = p;
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _alLlegar());
  }

  /// Atiende los enlaces directos: `?tramite=...` abre ese trámite, `?ver=...` baja a una sección
  /// y `?ref=...` cuenta de dónde llegó la visita (por ejemplo, del cartel con el código QR).
  void _alLlegar() {
    final q = Uri.base.queryParameters;
    final ref = referenciaValida(q['ref']);
    if (ref != null) contarAccion('llegada/$ref');
    final pedido = (q['tramite'] ?? '').trim();
    final t = tramiteDeRuta(pedido);
    final seccion = seccionesPorNombre[rutaDe(q['ver'] ?? '')];
    // Vista previa de las explicaciones de términos, mientras se revisan.
    if (q['vista'] == 'explicaciones') explicacionesVisibles = true;
    // La dirección queda limpia, para que al copiarla no arrastre estos parámetros.
    fijarParametros({'ref': null, 'ver': null, 'vista': null, if (t == null) 'tramite': null});
    if (!mounted) return;
    if (t != null) {
      contarAccion('llegada/enlace-tramite', t.titulo);
      ir(1, animado: false); // al cerrar los requisitos, la persona queda en la lista de trámites
      mostrarTramite(context, t);
    } else if (pedido.isNotEmpty) {
      // Un enlace viejo o mal escrito: se busca por sus palabras en vez de mostrar un error.
      busqueda.value = rutaDe(pedido).replaceAll('-', ' ');
      ir(1, animado: false);
    } else if (seccion != null) {
      Future.delayed(const Duration(milliseconds: 500), () => ir(seccion));
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    busqueda.dispose();
    super.dispose();
  }

  void ir(int i, {bool animado = true}) {
    final ctx = claves[i].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, duration: animado ? const Duration(milliseconds: 800) : Duration.zero, curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffold,
      backgroundColor: C.fondo,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(esMovil(context) ? 72 : 88),
        child: _Barra(sombra: conSombra, menu: menu, ir: ir, abrirMenu: () => scaffold.currentState?.openEndDrawer()),
      ),
      endDrawer: _MenuMovil(
        menu: menu,
        ir: (i) {
          Navigator.of(context).pop();
          Future.delayed(const Duration(milliseconds: 250), () => ir(i));
        },
      ),
      floatingActionButton: _AlBajar(
        visible: !esMovil(context) || pasoPortada,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            BotonAsistente(ir: ir),
            const SizedBox(height: 14),
            const _WhatsAppFlotante(),
          ],
        ),
      ),
      body: SingleChildScrollView(
        controller: scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Portada(
              key: claves[0],
              scroll: scroll,
              onVerTramites: () => ir(1),
              onBuscar: (q) {
                // Se vacía primero para que la búsqueda se aplique aunque se repita la misma.
                busqueda.value = '';
                busqueda.value = q;
                ir(1);
              },
            ),
            SeccionTramites(key: claves[1], busqueda: busqueda),
            SeccionHorario(key: claves[2]),
            SeccionMapa(key: claves[3]),
            const Entidades(),
            Nosotros(key: claves[4]),
            Preguntas(key: claves[5]),
            const LlamadoFinal(),
            Pie(ir: ir),
          ],
        ),
      ),
    );
  }
}

/// Muestra u oculta los botones flotantes con suavidad (ocultos, no se pueden tocar ni leer).
class _AlBajar extends StatelessWidget {
  const _AlBajar({required this.visible, required this.child});
  final bool visible;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final duracion = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260);
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedSlide(
          duration: duracion,
          curve: Curves.easeOutCubic,
          offset: visible ? Offset.zero : const Offset(0, .25),
          child: AnimatedOpacity(duration: duracion, opacity: visible ? 1 : 0, child: child),
        ),
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({required this.sombra, required this.menu, required this.ir, required this.abrirMenu});
  final bool sombra;
  final List<String> menu;
  final void Function(int) ir;
  final VoidCallback abrirMenu;

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final escritorio = MediaQuery.sizeOf(context).width >= 1200;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: C.cafe,
        border: Border(bottom: BorderSide(color: C.cobre.withValues(alpha: .35))),
        boxShadow: [if (sombra) BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 24, offset: const Offset(0, 6))],
      ),
      child: SafeArea(
        bottom: false,
        child: Contenedor(
          maxWidth: 1280,
          child: SizedBox(
            height: m ? 71 : 87,
            child: Row(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => ir(0),
                    child: Marca.logo(claro: true, alto: m ? 46 : 56),
                  ),
                ),
                const Spacer(),
                if (escritorio) ...[
                  for (var i = 0; i < menu.length; i++)
                    if (i == 1) _MenuTramites(texto: menu[i], verTodo: () => ir(1)) else _EnlaceNav(texto: menu[i], onTap: () => ir(i)),
                  Container(
                    width: 1,
                    height: 30,
                    margin: const EdgeInsets.only(left: 14, right: 22),
                    color: C.crema.withValues(alpha: .18),
                  ),
                  Boton(texto: 'Escríbanos', compacto: true, onTap: () => abrir(whatsappUri(Config.mensajeGeneral))),
                ] else
                  IconButton(
                    tooltip: 'Menú',
                    onPressed: abrirMenu,
                    icon: const Icon(Icons.menu_rounded, size: 28, color: C.crema),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _estiloNav(bool activo) => T.etiqueta(color: activo ? C.cobre : C.crema, size: 12).copyWith(letterSpacing: 12 * .2);

class _EnlaceNav extends StatefulWidget {
  const _EnlaceNav({required this.texto, required this.onTap});
  final String texto;
  final VoidCallback onTap;
  @override
  State<_EnlaceNav> createState() => _EnlaceNavState();
}

class _EnlaceNavState extends State<_EnlaceNav> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => h = true),
    onExit: (_) => setState(() => h = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 7),
            Text(widget.texto.toUpperCase(), style: _estiloNav(h)),
            const SizedBox(height: 6),
            AnimatedContainer(duration: const Duration(milliseconds: 200), height: 1, width: h ? 22 : 0, color: C.cobre),
          ],
        ),
      ),
    ),
  );
}

/// "Trámites" en el menú: al pasar el mouse abre el catálogo con los trámites más solicitados.
class _MenuTramites extends StatefulWidget {
  const _MenuTramites({required this.texto, required this.verTodo});
  final String texto;
  final VoidCallback verTodo;
  @override
  State<_MenuTramites> createState() => _MenuTramitesState();
}

class _MenuTramitesState extends State<_MenuTramites> with SingleTickerProviderStateMixin {
  static const _destacados = [
    'Compraventa de inmueble',
    'Donación de bien inmueble',
    'Anticipo de legítima',
    'Constitución de sociedades',
    'Constitución de asociación',
    'Transferencia vehicular',
    'Sucesión intestada',
    'Testamento',
    'Poder por escritura pública',
    'Viaje de menor al exterior',
  ];
  final _portal = OverlayPortalController();
  final _grupo = Object();
  late final _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  Timer? _cierre;
  bool _abierto = false;

  void _abrir() {
    _cierre?.cancel();
    if (!_portal.isShowing) _portal.show();
    _anim.forward();
    if (!_abierto) setState(() => _abierto = true);
  }

  void _cerrarLuego() {
    _cierre?.cancel();
    _cierre = Timer(const Duration(milliseconds: 200), _cerrar);
  }

  void _cerrar() {
    _cierre?.cancel();
    if (!mounted) return;
    if (_abierto) setState(() => _abierto = false);
    _anim.reverse().whenComplete(() {
      if (mounted && _anim.isDismissed) _portal.hide();
    });
  }

  @override
  void dispose() {
    _cierre?.cancel();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _panel,
      child: TapRegion(
        groupId: _grupo,
        onTapOutside: (_) => _cerrar(),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _abrir(),
          onExit: (_) => _cerrarLuego(),
          child: GestureDetector(
            onTap: () => _abierto ? _cerrar() : _abrir(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 87,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              color: _abierto ? C.crema.withValues(alpha: .07) : Colors.transparent,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.texto.toUpperCase(), style: _estiloNav(_abierto)),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _abierto ? .5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _abierto ? C.cobre : C.crema),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final derecha = (w - math.min(w, 1280.0)) / 2 + 40;
    final lista = [for (final t in _destacados) ...tramites.where((x) => x.titulo == t)];
    final c = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    return Positioned(
      top: 86,
      right: derecha,
      width: math.min(900.0, w - 2 * derecha),
      child: FadeTransition(
        opacity: c,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, -.03), end: Offset.zero).animate(c),
          child: TapRegion(
            groupId: _grupo,
            child: MouseRegion(
              onEnter: (_) => _abrir(),
              onExit: (_) => _cerrarLuego(),
              child: Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: C.papel,
                  border: const Border(top: BorderSide(color: C.cobre, width: 2)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 40, offset: const Offset(0, 18))],
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 250,
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: C.fondo,
                          border: Border.all(color: C.linea),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Marca.isotipo(alto: 42, color: C.cobre),
                            const SizedBox(height: 18),
                            Text('Catálogo de trámites', style: T.display(25, w: FontWeight.w700, height: 1.12)),
                            const SizedBox(height: 10),
                            Text(
                              'Los trámites más solicitados en la notaría. Revise sus requisitos, imprímalos o consúltelos por WhatsApp.',
                              style: T.cuerpo(13.5, height: 1.6),
                            ),
                            const Spacer(),
                            const SizedBox(height: 18),
                            _ItemCatalogo(
                              texto: 'Ver los ${tramites.length} trámites',
                              onTap: () {
                                _cerrar();
                                widget.verTodo();
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        child: Column(
                          children: [
                            for (var i = 0; i < lista.length; i += 2)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final t in lista.skip(i).take(2))
                                    Expanded(
                                      child: _ItemMenu(
                                        t: t,
                                        onTap: () {
                                          _cerrar();
                                          mostrarTramite(context, t);
                                        },
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemMenu extends StatefulWidget {
  const _ItemMenu({required this.t, required this.onTap});
  final Tramite t;
  final VoidCallback onTap;
  @override
  State<_ItemMenu> createState() => _ItemMenuState();
}

class _ItemMenuState extends State<_ItemMenu> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => h = true),
    onExit: (_) => setState(() => h = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        color: h ? C.fondo : Colors.transparent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(Icons.description_outlined, size: 20, color: h ? C.cobreTexto : C.cobre),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.t.titulo.toUpperCase(),
                    style: T.etiqueta(color: h ? C.cobreTexto : C.cafe, size: 12).copyWith(letterSpacing: 12 * .08, height: 1.35),
                  ),
                  const SizedBox(height: 3),
                  Text(widget.t.cat.nombre, style: T.cuerpo(12.5, height: 1.3)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ItemCatalogo extends StatefulWidget {
  const _ItemCatalogo({required this.texto, required this.onTap});
  final String texto;
  final VoidCallback onTap;
  @override
  State<_ItemCatalogo> createState() => _ItemCatalogoState();
}

class _ItemCatalogoState extends State<_ItemCatalogo> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => h = true),
    onExit: (_) => setState(() => h = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: h ? C.cobre : C.cafe,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.texto,
              style: T.cuerpo(13.5, color: h ? C.cafe : C.crema, w: FontWeight.w600, height: 1.2),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 16, color: h ? C.cafe : C.cobre),
          ],
        ),
      ),
    ),
  );
}

class _MenuMovil extends StatelessWidget {
  const _MenuMovil({required this.menu, required this.ir});
  final List<String> menu;
  final void Function(int) ir;
  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: C.cafe,
    shape: const RoundedRectangleBorder(),
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Marca.logo(claro: true, alto: 46), const SizedBox(height: 28)],
            ),
          ),
          for (var i = 0; i < menu.length; i++)
            InkWell(
              onTap: () => ir(i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: C.crema.withValues(alpha: .1))),
                ),
                child: Row(
                  children: [
                    Text(
                      '0${i + 1}',
                      style: T.cuerpo(12, color: C.cobre, w: FontWeight.w600),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        menu[i],
                        style: T.titulo(19, color: C.crema, w: FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Boton(texto: 'Escribir por WhatsApp', onTap: () => abrir(whatsappUri(Config.mensajeGeneral))),
          ),
          const Greca(alto: 12, opacidad: .7),
        ],
      ),
    ),
  );
}

class _WhatsAppFlotante extends StatefulWidget {
  const _WhatsAppFlotante();
  @override
  State<_WhatsAppFlotante> createState() => _WhatsAppFlotanteState();
}

class _WhatsAppFlotanteState extends State<_WhatsAppFlotante> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
  bool hover = false;
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final burbuja = !esMovil(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: () => abrir(whatsappUri(Config.mensajeGeneral)),
        child: Semantics(
          button: true,
          label: 'Escríbanos por WhatsApp',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (burbuja)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: hover ? 1 : .0,
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: C.cafe,
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    child: Text(
                      '¿Consultas? Escríbanos',
                      style: T.cuerpo(14, color: C.crema, w: FontWeight.w500, height: 1.2),
                    ),
                  ),
                ),
              AnimatedBuilder(
                animation: a,
                builder: (_, child) {
                  final t = (a.value / .6).clamp(0.0, 1.0);
                  return Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hover ? C.verdeOsc : C.verde,
                      border: Border.all(color: C.crema.withValues(alpha: .9), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: C.verde.withValues(alpha: .45 * (1 - t)),
                          spreadRadius: 14 * t,
                        ),
                        BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 18, offset: const Offset(0, 8)),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: child,
                  );
                },
                child: const WaIcon(size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

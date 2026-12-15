import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'sections.dart';
import 'theme.dart';
import 'widgets.dart';

void main() => runApp(const NotariaApp());

class NotariaApp extends StatelessWidget {
  const NotariaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Notaría Jhonatan Olivera Dolmos | Sicuani - Cusco',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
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

  static const menu = ['Inicio', 'Trámites', 'Nosotros', 'Horario', 'Preguntas', 'Ubicación'];

  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      final s = scroll.offset > 8;
      if (s != conSombra) setState(() => conSombra = s);
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    busqueda.dispose();
    super.dispose();
  }

  void ir(int i) {
    final ctx = claves[i].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final escritorio = esEscritorio(context);
    return Scaffold(
      key: scaffold,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: _Barra(
          sombra: conSombra,
          escritorio: escritorio,
          menu: menu,
          ir: ir,
          abrirMenu: () => scaffold.currentState?.openEndDrawer(),
        ),
      ),
      endDrawer: _MenuMovil(menu: menu, ir: (i) {
        Navigator.of(context).pop();
        Future.delayed(const Duration(milliseconds: 250), () => ir(i));
      }),
      floatingActionButton: const _WhatsAppFlotante(),
      body: SingleChildScrollView(
        controller: scroll,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Portada(
            key: claves[0],
            onVerTramites: () => ir(1),
            onBuscar: (q) {
              busqueda.value = q;
              ir(1);
            },
          ),
          const Greca(),
          const Pasos(),
          SeccionTramites(key: claves[1], busqueda: busqueda),
          Nosotros(key: claves[2]),
          SeccionHorario(key: claves[3]),
          Preguntas(key: claves[4]),
          const LlamadoFinal(),
          SeccionMapa(key: claves[5]),
          Pie(ir: ir),
        ]),
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({required this.sombra, required this.escritorio, required this.menu, required this.ir, required this.abrirMenu});
  final bool sombra, escritorio;
  final List<String> menu;
  final void Function(int) ir;
  final VoidCallback abrirMenu;

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: C.blanco,
        border: const Border(bottom: BorderSide(color: C.cobre, width: 2)),
        boxShadow: [if (sombra) BoxShadow(color: C.oscuro.withValues(alpha: .10), blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: SafeArea(
        bottom: false,
        child: Contenedor(
          maxWidth: 1240,
          child: SizedBox(
            height: 78,
            child: Row(children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => ir(0),
                  child: Row(children: [
                    Image.asset('assets/img/icono.png', height: m ? 46 : 54),
                    const SizedBox(width: 12),
                    Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('NOTARÍA JHONATAN', style: T.marca(m ? 14 : 16.5)),
                      const SizedBox(height: 3),
                      Text('OLIVERA DOLMOS', style: T.marca(m ? 10 : 11.5, spacing: m ? 3.2 : 4.2, w: FontWeight.w500)),
                    ]),
                  ]),
                ),
              ),
              const Spacer(),
              if (escritorio) ...[
                for (var i = 0; i < menu.length; i++) _EnlaceNav(texto: menu[i], onTap: () => ir(i)),
                const SizedBox(width: 14),
                Boton(texto: 'Escríbenos', compacto: true, onTap: () => abrir(whatsappUri(Config.mensajeGeneral))),
              ] else
                IconButton(
                  tooltip: 'Menú',
                  onPressed: abrirMenu,
                  icon: const Icon(Icons.menu_rounded, size: 30, color: C.oscuro),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.texto, style: T.cuerpo(16, color: h ? C.cobre : C.oscuro, w: FontWeight.w600, height: 1.2)),
              const SizedBox(height: 4),
              AnimatedContainer(duration: const Duration(milliseconds: 180), height: 2, width: h ? 24 : 0, color: C.cobre),
            ]),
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
        backgroundColor: C.blanco,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Image.asset('assets/img/icono.png', height: 64),
              const SizedBox(height: 12),
              Text(Config.lema, style: T.lema(19)),
              const SizedBox(height: 18),
              const Divisor(width: 220),
              const SizedBox(height: 12),
              for (var i = 0; i < menu.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(menu[i].toUpperCase(), style: T.titulo(19, w: FontWeight.w500)),
                  trailing: const Icon(Icons.chevron_right_rounded, color: C.cobre),
                  onTap: () => ir(i),
                ),
              const Spacer(),
              Boton(texto: 'Escribir por WhatsApp', onTap: () => abrir(whatsappUri(Config.mensajeGeneral))),
            ]),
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
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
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
      child: GestureDetector(
        onTap: () => abrir(whatsappUri(Config.mensajeGeneral)),
        child: Semantics(
          button: true,
          label: 'Escríbenos por WhatsApp',
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (burbuja)
              Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: C.borde),
                  boxShadow: [BoxShadow(color: C.oscuro.withValues(alpha: .12), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Text('¿Consultas? Escríbenos', style: T.cuerpo(14.5, color: C.oscuro, w: FontWeight.w600, height: 1.2)),
              ),
            AnimatedBuilder(
              animation: a,
              builder: (_, child) {
                final t = (a.value / .7).clamp(0.0, 1.0);
                return Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: C.wa,
                    boxShadow: [
                      BoxShadow(color: C.wa.withValues(alpha: .5 * (1 - t)), spreadRadius: 16 * t),
                      BoxShadow(color: C.wa.withValues(alpha: .35), blurRadius: 18, offset: const Offset(0, 8)),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: child,
                );
              },
              child: const WaIcon(size: 32),
            ),
          ]),
        ),
      ),
    );
  }
}

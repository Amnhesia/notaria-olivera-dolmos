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
    title: 'Notaría Jonathan Olivera Dolmos | Sicuani - Cusco',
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

  static const menu = ['Inicio', 'Trámites', 'Horario', 'Ubicación', 'Nosotros', 'Preguntas'];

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
    Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 800), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffold,
      backgroundColor: C.fondo,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(88),
        child: _Barra(sombra: conSombra, menu: menu, ir: ir, abrirMenu: () => scaffold.currentState?.openEndDrawer()),
      ),
      endDrawer: _MenuMovil(
        menu: menu,
        ir: (i) {
          Navigator.of(context).pop();
          Future.delayed(const Duration(milliseconds: 250), () => ir(i));
        },
      ),
      floatingActionButton: const _WhatsAppFlotante(),
      body: SingleChildScrollView(
        controller: scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Portada(
              key: claves[0],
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

class _Barra extends StatelessWidget {
  const _Barra({required this.sombra, required this.menu, required this.ir, required this.abrirMenu});
  final bool sombra;
  final List<String> menu;
  final void Function(int) ir;
  final VoidCallback abrirMenu;

  @override
  Widget build(BuildContext context) {
    final m = esMovil(context);
    final escritorio = MediaQuery.sizeOf(context).width >= 1080;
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
            height: 87,
            child: Row(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => ir(0),
                    child: Marca.logo(claro: true, alto: m ? 46 : 58),
                  ),
                ),
                const Spacer(),
                if (escritorio) ...[
                  for (var i = 0; i < menu.length; i++) _EnlaceNav(texto: menu[i], onTap: () => ir(i)),
                  const SizedBox(width: 18),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.texto,
              style: T.cuerpo(14.5, color: h ? C.cobre : C.crema, w: FontWeight.w400, height: 1.2),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(duration: const Duration(milliseconds: 200), height: 1, width: h ? 22 : 0, color: C.cobre),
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
              children: [
                Marca.logo(claro: true, alto: 46),
                const SizedBox(height: 18),
                Text(Config.lema, style: T.cuerpo(15, color: C.cremaSuave, italic: true)),
                const SizedBox(height: 24),
              ],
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

import 'package:material_ui/material_ui.dart';

import 'abrir.dart';
import 'asistente_logica.dart';
import 'config.dart';
import 'estadisticas.dart';
import 'imprimir.dart';
import 'sections.dart' show esMovil, mostrarTramite;
import 'theme.dart';
import 'widgets.dart';

class _Mensaje {
  _Mensaje.bot(Respuesta r) : respuesta = r, texto = r.texto;
  _Mensaje.usuario(this.texto) : respuesta = null;
  final String texto;
  final Respuesta? respuesta;
  bool get deBot => respuesta != null;
}

/// Botón flotante del asistente virtual y su ventana de chat.
class BotonAsistente extends StatefulWidget {
  const BotonAsistente({super.key, required this.ir});
  final void Function(int seccion) ir;
  @override
  State<BotonAsistente> createState() => _BotonAsistenteState();
}

class _BotonAsistenteState extends State<BotonAsistente> with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  late final _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  final _asistente = Asistente();
  final _mensajes = <_Mensaje>[];
  final _entrada = TextEditingController();
  final _foco = FocusNode();
  final _lista = ScrollController();
  final _claveRespuesta = GlobalKey();
  bool _escribiendo = false;
  bool _visto = false;
  bool _hover = false;

  @override
  void dispose() {
    _anim.dispose();
    _entrada.dispose();
    _foco.dispose();
    _lista.dispose();
    super.dispose();
  }

  bool get _abierto => _portal.isShowing && _anim.status != AnimationStatus.reverse;

  void _abrir() {
    contarAccion('asistente/abrir');
    if (_mensajes.isEmpty) _mensajes.add(_Mensaje.bot(_asistente.saludo()));
    setState(() => _visto = true);
    _portal.show();
    _anim.forward();
    if (!esMovil(context)) Future.delayed(const Duration(milliseconds: 300), () => _foco.requestFocus());
  }

  void _cerrar() {
    _foco.unfocus();
    _anim.reverse().whenComplete(() {
      if (mounted && _anim.isDismissed) setState(_portal.hide);
    });
    setState(() {});
  }

  Future<void> _enviar(String texto) async {
    texto = texto.trim();
    if (texto.isEmpty || _escribiendo) return;
    contarAccion('asistente/pregunta'); // solo que se preguntó algo, nunca el texto
    _entrada.clear();
    setState(() {
      _mensajes.add(_Mensaje.usuario(texto));
      _escribiendo = true;
    });
    _alFinal();
    // Una pausa breve para que la respuesta se sienta natural.
    await Future.delayed(Duration(milliseconds: 450 + (texto.length * 6).clamp(0, 500)));
    if (!mounted) return;
    setState(() {
      _mensajes.add(_Mensaje.bot(_asistente.responder(texto)));
      _escribiendo = false;
    });
    // Muestra la respuesta desde su inicio, aunque sea larga.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _claveRespuesta.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx, alignment: 0, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
      }
    });
  }

  void _alFinal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_lista.hasClients) {
        _lista.animateTo(_lista.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _accion(Accion a) {
    switch (a.tipo) {
      case TipoAccion.whatsapp:
        abrir(whatsappUri(a.mensaje ?? Config.mensajeGeneral));
      case TipoAccion.verTramite:
        mostrarTramite(context, a.tramite!);
      case TipoAccion.imprimir:
        imprimirTramite(a.tramite!);
      case TipoAccion.comoLlegar:
        abrir(comoLlegarUri);
      case TipoAccion.llamar:
        abrir(telefonoUri);
      case TipoAccion.irSeccion:
        if (esMovil(context)) _cerrar();
        widget.ir(a.seccion!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final burbuja = !esMovil(context) && !_abierto;
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _ventana,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: () => _abierto ? _cerrar() : _abrir(),
          child: Semantics(
            button: true,
            label: _abierto ? 'Cerrar el asistente virtual' : 'Abrir el asistente virtual',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (burbuja)
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _hover ? 1 : 0,
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: C.cafe,
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 16, offset: const Offset(0, 6))],
                      ),
                      child: Text(
                        '¿Dudas? Pregúntele al asistente',
                        style: T.cuerpo(14, color: C.crema, w: FontWeight.w500, height: 1.2),
                      ),
                    ),
                  ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _hover ? C.cafe2 : C.cafe,
                        border: Border.all(color: C.cobre, width: 2),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 18, offset: const Offset(0, 8))],
                      ),
                      alignment: Alignment.center,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _abierto
                            ? const Icon(Icons.close_rounded, key: ValueKey('x'), color: C.cobre, size: 28)
                            : const Icon(Icons.forum_outlined, key: ValueKey('c'), color: C.cobre, size: 27),
                      ),
                    ),
                    if (!_visto)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: C.cobre,
                            shape: BoxShape.circle,
                            border: Border.all(color: C.cafe, width: 2),
                          ),
                          child: Text(
                            '1',
                            style: T.cuerpo(11, color: C.cafe, w: FontWeight.w700, height: 1),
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
    );
  }

  Widget _ventana(BuildContext context) {
    final tam = MediaQuery.sizeOf(context);
    final movil = tam.width < 600;
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    final c = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final panel = FadeTransition(
      opacity: c,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(c),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(movil ? 0 : 6),
            boxShadow: [if (!movil) BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 50, offset: const Offset(0, 20))],
          ),
          child: Material(
            color: C.fondo,
            borderRadius: BorderRadius.circular(movil ? 0 : 6),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _cabecera(movil),
                Expanded(child: _conversacion()),
                _caja(),
              ],
            ),
          ),
        ),
      ),
    );
    if (movil) {
      return Positioned.fill(
        child: Padding(
          padding: EdgeInsets.only(bottom: teclado),
          child: SafeArea(child: panel),
        ),
      );
    }
    // Junto a los botones flotantes, sin tapar el encabezado.
    return Positioned(right: 92, bottom: 16, width: 390, height: (tam.height - 88 - 36).clamp(360.0, 640.0), child: panel);
  }

  Widget _cabecera(bool movil) => Container(
    color: C.cafe,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 8, 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: C.cafe2,
                  border: Border.all(color: C.cobre.withValues(alpha: .6)),
                ),
                child: Marca.isotipo(alto: 26, color: C.cobre),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Asistente virtual',
                      style: T.titulo(16.5, color: C.crema, w: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(color: Color(0xFF9CCB91), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'En línea · responde al instante',
                            overflow: TextOverflow.ellipsis,
                            style: T.cuerpo(12, color: C.cremaSuave, height: 1.2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Cerrar',
                onPressed: _cerrar,
                icon: Icon(movil ? Icons.close_rounded : Icons.keyboard_arrow_down_rounded, color: C.crema),
              ),
            ],
          ),
        ),
        const Greca(alto: 8, opacidad: .55),
      ],
    ),
  );

  Widget _conversacion() {
    final ultimoBot = _mensajes.lastIndexWhere((m) => m.deBot);
    return ListView(
      controller: _lista,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
      children: [
        for (var i = 0; i < _mensajes.length; i++) ...[
          KeyedSubtree(
            key: i == ultimoBot ? _claveRespuesta : null,
            child: _mensajes[i].deBot
                ? _burbujaBot(_mensajes[i].respuesta!, i == ultimoBot && !_escribiendo)
                : _burbujaUsuario(_mensajes[i].texto),
          ),
          const SizedBox(height: 12),
        ],
        if (_escribiendo) const _Escribiendo(),
      ],
    );
  }

  Widget _avatar() => Container(
    width: 30,
    height: 30,
    margin: const EdgeInsets.only(right: 8, top: 2),
    alignment: Alignment.center,
    decoration: const BoxDecoration(color: C.cafe, shape: BoxShape.circle),
    child: Marca.isotipo(alto: 17, color: C.cobre),
  );

  Widget _burbujaUsuario(String texto) => Align(
    alignment: Alignment.centerRight,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 290),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: const BoxDecoration(
          color: C.cafe,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(14),
            topRight: Radius.circular(14),
            bottomLeft: Radius.circular(14),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Text(texto, style: T.cuerpo(14.5, color: C.crema, height: 1.45)),
      ),
    ),
  );

  Widget _burbujaBot(Respuesta r, bool conSugerencias) {
    final estilo = T.cuerpo(14.5, color: C.cafe, height: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatar(),
            Flexible(
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
                decoration: BoxDecoration(
                  color: C.papel,
                  border: Border.all(color: C.linea),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                    bottomRight: Radius.circular(14),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(_conNegrita(r.texto, estilo)),
                    if (r.lista.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      for (final (i, l) in r.lista.indexed)
                        Padding(
                          padding: EdgeInsets.only(top: r.numerada ? 8 : 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (r.numerada)
                                Container(
                                  width: 22,
                                  height: 22,
                                  margin: const EdgeInsets.only(right: 10),
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(color: C.cafe, shape: BoxShape.circle),
                                  child: Text(
                                    '${i + 1}',
                                    style: T.cuerpo(11.5, color: C.cobre, height: 1).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                )
                              else
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.only(top: 8, right: 10),
                                  decoration: const BoxDecoration(color: C.cobre, shape: BoxShape.circle),
                                ),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(top: r.numerada ? 1 : 0),
                                  child: Text.rich(_conNegrita(l, T.cuerpo(14, color: C.cafe, height: 1.45))),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (r.pie != null) ...[const SizedBox(height: 8), Text.rich(_conNegrita(r.pie!, T.cuerpo(13.5, height: 1.5)))],
                  ],
                ),
              ),
            ),
          ],
        ),
        if (r.acciones.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 38, top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final a in r.acciones) _BotonAccion(accion: a, onTap: () => _accion(a))],
            ),
          ),
        if (conSugerencias && r.sugerencias.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 38, top: 10),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final s in r.sugerencias) _Sugerencia(texto: s, onTap: () => _enviar(s))],
            ),
          ),
      ],
    );
  }

  Widget _caja() => Container(
    decoration: const BoxDecoration(
      color: C.papel,
      border: Border(top: BorderSide(color: C.linea)),
    ),
    padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _entrada,
                focusNode: _foco,
                onSubmitted: _enviar,
                // Mantiene el foco en la caja para seguir escribiendo.
                onEditingComplete: () {},
                textInputAction: TextInputAction.send,
                cursorColor: C.cobre,
                style: T.cuerpo(15, color: C.cafe, height: 1.3),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: 'Escriba su consulta…',
                  hintStyle: T.cuerpo(15, color: C.cafeTexto.withValues(alpha: .7), height: 1.3),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: C.cobre,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _enviar(_entrada.text),
                child: const SizedBox(width: 42, height: 42, child: Icon(Icons.send_rounded, color: C.cafe, size: 20)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Asistente automático. Para atención personalizada escríbanos por WhatsApp.',
          textAlign: TextAlign.center,
          style: T.cuerpo(11.5, color: C.cafeTexto.withValues(alpha: .8), height: 1.3),
        ),
      ],
    ),
  );
}

/// Convierte **texto** en negrita.
TextSpan _conNegrita(String texto, TextStyle estilo) {
  final partes = texto.split('**');
  return TextSpan(
    style: estilo,
    children: [
      for (var i = 0; i < partes.length; i++)
        TextSpan(
          text: partes[i],
          style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null,
        ),
    ],
  );
}

class _BotonAccion extends StatefulWidget {
  const _BotonAccion({required this.accion, required this.onTap});
  final Accion accion;
  final VoidCallback onTap;
  @override
  State<_BotonAccion> createState() => _BotonAccionState();
}

class _BotonAccionState extends State<_BotonAccion> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final a = widget.accion;
    final wa = a.tipo == TipoAccion.whatsapp;
    final lleno = a.principal;
    final fondo = lleno
        ? (wa ? (h ? C.verdeOsc : C.verde) : (h ? C.cafe2 : C.cafe))
        : (h ? C.crema.withValues(alpha: .5) : Colors.transparent);
    final texto = lleno ? (wa ? Colors.white : C.crema) : C.cafe;
    final icono = switch (a.tipo) {
      TipoAccion.whatsapp => null,
      TipoAccion.verTramite => Icons.description_outlined,
      TipoAccion.imprimir => Icons.print_outlined,
      TipoAccion.comoLlegar => Icons.directions_outlined,
      TipoAccion.irSeccion => Icons.south_rounded,
      TipoAccion.llamar => Icons.call_outlined,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: fondo,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: lleno ? fondo : C.cafe.withValues(alpha: .35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (wa)
                WaIcon(size: 15, color: lleno ? Colors.white : C.verdeOsc)
              else
                Icon(icono, size: 15, color: lleno ? C.cobre : C.cobreTexto),
              const SizedBox(width: 6),
              Text(
                a.texto,
                style: T.cuerpo(13, color: texto, w: FontWeight.w600, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sugerencia extends StatefulWidget {
  const _Sugerencia({required this.texto, required this.onTap});
  final String texto;
  final VoidCallback onTap;
  @override
  State<_Sugerencia> createState() => _SugerenciaState();
}

class _SugerenciaState extends State<_Sugerencia> {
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: h ? C.cobre : C.papel,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: h ? C.cobre : C.cobre.withValues(alpha: .55)),
        ),
        child: Text(
          widget.texto,
          style: T.cuerpo(13, color: h ? C.cafe : C.cobreTexto, w: FontWeight.w600, height: 1.2),
        ),
      ),
    ),
  );
}

/// Indicador de "escribiendo…" con tres puntos.
class _Escribiendo extends StatefulWidget {
  const _Escribiendo();
  @override
  State<_Escribiendo> createState() => _EscribiendoState();
}

class _EscribiendoState extends State<_Escribiendo> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat();
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        margin: const EdgeInsets.only(right: 8),
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: C.cafe, shape: BoxShape.circle),
        child: Marca.isotipo(alto: 17, color: C.cobre),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: C.papel,
          border: Border.all(color: C.linea),
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedBuilder(
          animation: _a,
          builder: (_, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Opacity(
                  opacity: .3 + .7 * (1 - ((_a.value * 3 - i) % 3 - .5).abs().clamp(0.0, 1.0)),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(color: C.cobre, shape: BoxShape.circle),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

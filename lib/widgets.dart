import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'theme.dart';

const _waSvg =
    '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path fill="#000" d="M17.47 14.38c-.3-.15-1.76-.87-2.03-.97-.27-.1-.47-.15-.67.15-.2.3-.77.97-.94 1.17-.17.2-.35.22-.64.07-.3-.15-1.26-.46-2.39-1.47-.88-.79-1.48-1.76-1.65-2.06-.17-.3-.02-.46.13-.6.13-.13.3-.35.45-.52.15-.17.2-.3.3-.5.1-.2.05-.37-.02-.52-.08-.15-.67-1.61-.92-2.2-.24-.58-.49-.5-.67-.51h-.57c-.2 0-.52.07-.79.37-.27.3-1.04 1.02-1.04 2.48s1.07 2.88 1.21 3.08c.15.2 2.1 3.2 5.08 4.49.71.31 1.26.49 1.69.63.71.23 1.36.2 1.87.12.57-.09 1.76-.72 2.01-1.41.25-.7.25-1.29.17-1.41-.07-.13-.27-.2-.57-.35M12.05 21.5h-.01a9.4 9.4 0 0 1-4.79-1.31l-.34-.2-3.56.93.95-3.47-.22-.36a9.4 9.4 0 0 1-1.44-5.01c0-5.2 4.23-9.43 9.44-9.43a9.4 9.4 0 0 1 9.43 9.44c0 5.2-4.24 9.43-9.44 9.43m8.03-17.46A11.3 11.3 0 0 0 12.05.71C5.79.7.7 5.8.7 12.06c0 2 .52 3.95 1.52 5.67L.6 23.6l6-1.57a11.3 11.3 0 0 0 5.43 1.38h.01c6.26 0 11.35-5.09 11.35-11.35 0-3.03-1.18-5.88-3.32-8.02"/></svg>';

class WaIcon extends StatelessWidget {
  const WaIcon({super.key, this.size = 20, this.color = Colors.white});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) =>
      SvgPicture.string(_waSvg, width: size, height: size, colorFilter: ColorFilter.mode(color, BlendMode.srcIn));
}

/// Recursos vectoriales de la marca (extraídos de la tarjeta de presentación).
class Marca {
  static Widget logo({bool claro = false, double alto = 52}) => SvgPicture.asset(
    claro ? 'assets/svg/logo_claro.svg' : 'assets/svg/logo_oscuro.svg',
    height: alto,
    semanticsLabel: 'Notaría Jonathan Olivera Dolmos',
  );

  static Widget isotipo({double alto = 48, Color? color}) => SvgPicture.asset(
    'assets/svg/isotipo.svg',
    height: alto,
    colorFilter: color == null ? null : ColorFilter.mode(color, BlendMode.srcIn),
  );

  /// Ancho / alto de las imágenes del sello (906 × 1018 px).
  static const proporcionSello = 906 / 1018;

  static Widget sello({double alto = 320, bool crema = false, double opacidad = 1}) => Opacity(
    opacity: opacidad,
    child: Image.asset(
      crema ? 'assets/img/sello_crema.png' : 'assets/img/sello_cobre.png',
      height: alto,
      filterQuality: FilterQuality.high,
    ),
  );
}

/// Franja de greca andina (patrón oficial de la marca).
/// Con [completa] solo dibuja piezas enteras, centradas (para ornamentos).
class Greca extends StatelessWidget {
  const Greca({super.key, this.alto = 18, this.color = C.cobre, this.opacidad = 1, this.ancho, this.completa = false});
  final double alto;
  final Color color;
  final double opacidad;
  final double? ancho;
  final bool completa;
  static const _proporcion = 32.5 / 7.855;

  Widget _pieza(double tile) =>
      SvgPicture.asset('assets/svg/greca.svg', width: tile, height: alto, colorFilter: ColorFilter.mode(color, BlendMode.srcIn));

  @override
  Widget build(BuildContext context) {
    final tile = alto * _proporcion;
    if (ancho != null) {
      final n = math.max(1, (ancho! / tile).round());
      return Opacity(
        opacity: opacidad,
        child: SizedBox(
          height: alto,
          width: n * tile,
          child: Row(children: [for (var i = 0; i < n; i++) _pieza(tile)]),
        ),
      );
    }
    return Opacity(
      opacity: opacidad,
      child: SizedBox(
        height: alto,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, c) {
            if (completa) {
              final n = math.max(1, (c.maxWidth / tile).floor());
              return Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < n; i++) _pieza(tile)]),
              );
            }
            final n = (c.maxWidth / tile).ceil() + 1;
            final sobra = (n * tile - c.maxWidth) / 2;
            return ClipRect(
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                maxWidth: n * tile,
                minWidth: n * tile,
                child: Transform.translate(
                  offset: Offset(-sobra, 0),
                  child: Row(children: [for (var i = 0; i < n; i++) _pieza(tile)]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Contenido centrado con ancho máximo y márgenes laterales.
class Contenedor extends StatelessWidget {
  const Contenedor({super.key, required this.child, this.maxWidth = 1200});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: w < 600 ? 22 : 40),
          child: child,
        ),
      ),
    );
  }
}

/// Encabezado de sección: etiqueta, título, ornamento de greca y subtítulo.
class EncabezadoSeccion extends StatelessWidget {
  const EncabezadoSeccion({
    super.key,
    required this.etiqueta,
    required this.titulo,
    this.subtitulo,
    this.centrado = true,
    this.claro = false,
  });
  final String etiqueta;
  final String titulo;
  final String? subtitulo;
  final bool centrado;
  final bool claro;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final align = centrado ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final ta = centrado ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          etiqueta.toUpperCase(),
          style: T.etiqueta(color: claro ? C.cobre : C.cobreTexto),
          textAlign: ta,
        ),
        const SizedBox(height: 16),
        Text(
          titulo,
          textAlign: ta,
          style: T.display(w < 600 ? 32 : 46, color: claro ? C.crema : C.cafe),
        ),
        const SizedBox(height: 22),
        const Greca(alto: 9, ancho: 74),
        if (subtitulo != null) ...[
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              subtitulo!,
              textAlign: ta,
              style: T.cuerpo(16.5, color: claro ? C.cremaSuave : C.cafeTexto),
            ),
          ),
        ],
      ],
    );
  }
}

enum EstiloBoton { whatsapp, cafe, cobre, bordeClaro, bordeOscuro, crema }

class Boton extends StatefulWidget {
  const Boton({
    super.key,
    required this.texto,
    required this.onTap,
    this.estilo = EstiloBoton.whatsapp,
    this.icon,
    this.compacto = false,
    this.wa = false,
  });
  final bool wa;
  final String texto;
  final VoidCallback onTap;
  final EstiloBoton estilo;
  final IconData? icon;
  final bool compacto;
  @override
  State<Boton> createState() => _BotonState();
}

class _BotonState extends State<Boton> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final (bg, fg, borde) = switch (widget.estilo) {
      EstiloBoton.whatsapp => (hover ? C.verdeOsc : C.verde, Colors.white, hover ? C.verdeOsc : C.verde),
      EstiloBoton.cafe => (hover ? C.cafe2 : C.cafe, C.crema, hover ? C.cafe2 : C.cafe),
      EstiloBoton.cobre => (hover ? C.cobreTexto : C.cobre, Colors.white, hover ? C.cobreTexto : C.cobre),
      EstiloBoton.bordeClaro => (hover ? C.crema : Colors.transparent, hover ? C.cafe : C.crema, C.crema.withValues(alpha: .7)),
      EstiloBoton.bordeOscuro => (hover ? C.cafe : Colors.transparent, hover ? C.crema : C.cafe, C.cafe),
      EstiloBoton.crema => (hover ? Colors.white : C.crema, C.cafe, hover ? Colors.white : C.crema),
    };
    final Widget? icono = widget.estilo == EstiloBoton.whatsapp || widget.wa
        ? WaIcon(size: widget.compacto ? 17 : 19, color: fg)
        : widget.icon != null
        ? Icon(widget.icon, size: 18, color: fg)
        : null;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: widget.compacto ? 18 : 26, vertical: widget.compacto ? 11 : 16),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: borde, width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icono != null) ...[icono, const SizedBox(width: 10)],
                Flexible(
                  child: Text(
                    widget.texto,
                    style: T.cuerpo(widget.compacto ? 14 : 15, color: fg, w: FontWeight.w600, height: 1.2).copyWith(letterSpacing: .3),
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

/// Tarjeta fina que se eleva al pasar el mouse y muestra una línea cobre.
class TarjetaHover extends StatefulWidget {
  const TarjetaHover({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(28), this.color = C.papel});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color color;
  @override
  State<TarjetaHover> createState() => _TarjetaHoverState();
}

class _TarjetaHoverState extends State<TarjetaHover> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, hover ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: hover ? C.cobre.withValues(alpha: .6) : C.linea),
            boxShadow: [
              BoxShadow(
                color: C.cafe.withValues(alpha: hover ? .10 : 0),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(padding: widget.padding, child: widget.child),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  height: 2,
                  color: hover ? C.cobre : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ícono de línea fina dentro de un círculo.
class Circulo extends StatelessWidget {
  const Circulo({super.key, this.icon, this.child, this.size = 56, this.color = C.cobre, this.fondo = Colors.transparent});
  final IconData? icon;
  final Widget? child;
  final double size;
  final Color color;
  final Color fondo;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fondo,
      border: Border.all(color: color.withValues(alpha: .7)),
    ),
    alignment: Alignment.center,
    child: child ?? Icon(icon, color: color, size: size * .42, weight: 300),
  );
}

/// Hora de Perú que avisa cada vez que cambia el minuto, para que el horario se vea siempre al día.
class Reloj extends ChangeNotifier {
  Reloj._();
  static final instancia = Reloj._();

  Timer? _timer;
  int _minuto = -1;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      final m = DateTime.now().minute;
      if (m != _minuto) {
        _minuto = m;
        notifyListeners();
      }
    });
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) {
      _timer?.cancel();
      _timer = null;
      _minuto = -1;
    }
  }
}

/// Color del estado de atención, sobre fondo claro u oscuro.
Color colorAtencion(Atencion a, {bool sobreOscuro = false}) => switch (a) {
  Atencion.abierto => sobreOscuro ? const Color(0xFF9CCB91) : C.verdeOsc,
  Atencion.refrigerio => sobreOscuro ? C.cobre : C.cobreTexto,
  Atencion.cerrado || Atencion.feriado => sobreOscuro ? const Color(0xFFE8A598) : const Color(0xFFA2402E),
};

/// Insignia "Abierto ahora / Cerrado ahora", que se actualiza sola.
class EstadoAtencion extends StatelessWidget {
  const EstadoAtencion({super.key, this.sobreOscuro = false, this.conDetalle = false, this.enLinea = false});
  final bool sobreOscuro;

  /// Agrega debajo cuándo cierra o cuándo abre.
  final bool conDetalle;

  /// Agrega al lado, en corto, cuándo cierra o cuándo abre: "Abierto ahora · cierra a la 1:00 p. m.".
  final bool enLinea;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Reloj.instancia,
    builder: (context, _) {
      final e = Horario.estado();
      final color = colorAtencion(e.atencion, sobreOscuro: sobreOscuro);
      final texto = switch (e.atencion) {
        Atencion.abierto => 'Abierto ahora',
        Atencion.refrigerio => 'En refrigerio',
        Atencion.cerrado => 'Cerrado ahora',
        Atencion.feriado => 'Feriado: cerrado',
      };
      final insignia = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PuntoVivo(color: color, latir: e.abierto),
          const SizedBox(width: 8),
          Text(
            texto,
            style: T.cuerpo(13.5, color: color, w: FontWeight.w600, height: 1.3),
          ),
          if (enLinea)
            Flexible(
              child: Text(
                ' · ${Horario.sinCortes(e.breve)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.cuerpo(13.5, color: sobreOscuro ? C.cremaSuave : C.cafeTexto, height: 1.3),
              ),
            ),
        ],
      );
      if (!conDetalle) return insignia;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          insignia,
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 2),
            child: Text(Horario.sinCortes(e.detalle), style: T.cuerpo(13, color: sobreOscuro ? C.cremaSuave : C.cafeTexto, height: 1.4)),
          ),
        ],
      );
    },
  );
}

/// Punto de color; si [latir], con un halo que se expande.
class PuntoVivo extends StatefulWidget {
  const PuntoVivo({super.key, required this.color, required this.latir, this.tam = 8});
  final Color color;
  final bool latir;
  final double tam;
  @override
  State<PuntoVivo> createState() => _PuntoState();
}

class _PuntoState extends State<PuntoVivo> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  @override
  void initState() {
    super.initState();
    if (widget.latir) a.repeat();
  }

  @override
  void didUpdateWidget(covariant PuntoVivo anterior) {
    super.didUpdateWidget(anterior);
    if (widget.latir && !a.isAnimating) a.repeat();
    if (!widget.latir && a.isAnimating) a.reset();
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: a,
    builder: (_, _) => Container(
      width: widget.tam,
      height: widget.tam,
      decoration: BoxDecoration(
        color: widget.color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: widget.color.withValues(alpha: .5 * (1 - a.value)),
            spreadRadius: 6 * a.value,
          ),
        ],
      ),
    ),
  );
}

/// Grilla responsiva simple: reparte hijos en columnas de igual ancho.
class Grilla extends StatelessWidget {
  const Grilla({super.key, required this.children, required this.minAncho, this.espacio = 20, this.maxCols = 6});
  final List<Widget> children;
  final double minAncho;
  final double espacio;
  final int maxCols;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = ((c.maxWidth + espacio) / (minAncho + espacio)).floor().clamp(1, maxCols);
        final ancho = (c.maxWidth - espacio * (cols - 1)) / cols;
        return Wrap(
          spacing: espacio,
          runSpacing: espacio,
          children: [for (final ch in children) SizedBox(width: ancho, child: ch)],
        );
      },
    );
  }
}

/// Aparece con un leve desplazamiento hacia arriba.
class Aparecer extends StatelessWidget {
  const Aparecer({super.key, required this.child, this.retraso = 0});
  final Widget child;
  final int retraso;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 900 + retraso),
    curve: Interval(retraso / (900 + retraso), 1, curve: Curves.easeOutCubic),
    builder: (_, v, ch) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 28 * (1 - v)), child: ch),
    ),
    child: child,
  );
}

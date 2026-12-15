import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'config.dart';
import 'theme.dart';

const _waSvg =
    '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path fill="#000" d="M17.47 14.38c-.3-.15-1.76-.87-2.03-.97-.27-.1-.47-.15-.67.15-.2.3-.77.97-.94 1.17-.17.2-.35.22-.64.07-.3-.15-1.26-.46-2.39-1.47-.88-.79-1.48-1.76-1.65-2.06-.17-.3-.02-.46.13-.6.13-.13.3-.35.45-.52.15-.17.2-.3.3-.5.1-.2.05-.37-.02-.52-.08-.15-.67-1.61-.92-2.2-.24-.58-.49-.5-.67-.51h-.57c-.2 0-.52.07-.79.37-.27.3-1.04 1.02-1.04 2.48s1.07 2.88 1.21 3.08c.15.2 2.1 3.2 5.08 4.49.71.31 1.26.49 1.69.63.71.23 1.36.2 1.87.12.57-.09 1.76-.72 2.01-1.41.25-.7.25-1.29.17-1.41-.07-.13-.27-.2-.57-.35M12.05 21.5h-.01a9.4 9.4 0 0 1-4.79-1.31l-.34-.2-3.56.93.95-3.47-.22-.36a9.4 9.4 0 0 1-1.44-5.01c0-5.2 4.23-9.43 9.44-9.43a9.4 9.4 0 0 1 9.43 9.44c0 5.2-4.24 9.43-9.44 9.43m8.03-17.46A11.3 11.3 0 0 0 12.05.71C5.79.7.7 5.8.7 12.06c0 2 .52 3.95 1.52 5.67L.6 23.6l6-1.57a11.3 11.3 0 0 0 5.43 1.38h.01c6.26 0 11.35-5.09 11.35-11.35 0-3.03-1.18-5.88-3.32-8.02"/></svg>';

class WaIcon extends StatelessWidget {
  const WaIcon({super.key, this.size = 20, this.color = Colors.white});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => SvgPicture.string(_waSvg,
      width: size, height: size, colorFilter: ColorFilter.mode(color, BlendMode.srcIn));
}

/// Contenido centrado con ancho máximo y márgenes laterales.
class Contenedor extends StatelessWidget {
  const Contenedor({super.key, required this.child, this.maxWidth = 1180});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: EdgeInsets.symmetric(horizontal: w < 600 ? 20 : 32), child: child),
      ),
    );
  }
}

/// Línea con rombo central, como en el afiche de la notaría.
class Divisor extends StatelessWidget {
  const Divisor({super.key, this.width = 320, this.color = C.cobre});
  final double width;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final linea = Expanded(child: Container(height: 1.5, color: color.withValues(alpha: .85)));
    return SizedBox(
      width: width,
      child: Row(children: [
        linea,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: .785398,
            child: Container(width: 9, height: 9, decoration: BoxDecoration(border: Border.all(color: color, width: 1.5))),
          ),
        ),
        linea,
      ]),
    );
  }
}

/// Ícono dentro de un doble círculo cobre.
class Circulo extends StatelessWidget {
  const Circulo({super.key, this.icon, this.child, this.size = 62, this.fondo = C.blanco});
  final IconData? icon;
  final Widget? child;
  final double size;
  final Color fondo;
  @override
  Widget build(BuildContext context) => Container(
        width: size + 12,
        height: size + 12,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.linea, width: 1.2)),
        alignment: Alignment.center,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: fondo, border: Border.all(color: C.cobre, width: 1.6)),
          alignment: Alignment.center,
          child: child ?? Icon(icon, color: C.cobre, size: size * .46),
        ),
      );
}

/// Encabezado de sección: etiqueta, título, divisor y subtítulo.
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
    return Column(crossAxisAlignment: align, children: [
      Text(etiqueta.toUpperCase(), style: T.etiqueta(), textAlign: ta),
      const SizedBox(height: 10),
      Text(titulo.toUpperCase(),
          textAlign: ta, style: T.titulo(w < 600 ? 30 : 44, color: claro ? Colors.white : C.oscuro)),
      const SizedBox(height: 16),
      const Divisor(width: 260),
      if (subtitulo != null) ...[
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Text(subtitulo!,
              textAlign: ta, style: T.cuerpo(17, color: claro ? const Color(0xFFCDBBAD) : C.suave)),
        ),
      ],
    ]);
  }
}

enum EstiloBoton { whatsapp, borde, cobre, blanco }

class Boton extends StatefulWidget {
  const Boton({super.key, required this.texto, required this.onTap, this.estilo = EstiloBoton.whatsapp, this.icon, this.compacto = false});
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
      EstiloBoton.whatsapp => (hover ? C.waOsc : C.wa, Colors.white, Colors.transparent),
      EstiloBoton.borde => (hover ? C.cobre : Colors.transparent, hover ? Colors.white : C.cobreOsc, C.cobre),
      EstiloBoton.cobre => (hover ? C.cobreOsc : C.cobre, Colors.white, Colors.transparent),
      EstiloBoton.blanco => (hover ? C.cobreClaro : Colors.white, C.oscuro, Colors.transparent),
    };
    final Widget icono = widget.estilo == EstiloBoton.whatsapp
        ? WaIcon(size: widget.compacto ? 18 : 20, color: fg)
        : widget.estilo == EstiloBoton.blanco && widget.icon == null
            ? const WaIcon(size: 20, color: C.wa)
            : (widget.icon != null ? Icon(widget.icon, size: 19, color: fg) : const SizedBox.shrink());
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          transform: Matrix4.translationValues(0, hover ? -2 : 0, 0),
          padding: EdgeInsets.symmetric(horizontal: widget.compacto ? 18 : 24, vertical: widget.compacto ? 11 : 15),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borde, width: 2),
            boxShadow: [
              if (widget.estilo == EstiloBoton.whatsapp && hover)
                BoxShadow(color: C.wa.withValues(alpha: .35), blurRadius: 18, offset: const Offset(0, 8)),
            ],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            icono,
            if (icono is! SizedBox) const SizedBox(width: 10),
            Flexible(
              child: Text(widget.texto,
                  style: T.cuerpo(widget.compacto ? 15 : 16, color: fg, w: FontWeight.w700, height: 1.2)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Tarjeta que se eleva al pasar el mouse.
class TarjetaHover extends StatefulWidget {
  const TarjetaHover({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(26), this.color = C.blanco});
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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, hover ? -5 : 0, 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: hover ? C.cobre : C.borde, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: C.oscuro.withValues(alpha: hover ? .12 : .04),
                blurRadius: hover ? 30 : 12,
                offset: Offset(0, hover ? 14 : 4),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Patrón de rombos andinos (como el borde derecho del afiche).
class RombosPainter extends CustomPainter {
  RombosPainter({this.color = C.cobre, this.opacidad = .5});
  final Color color;
  final double opacidad;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withValues(alpha: opacidad)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    const cell = 110.0;
    final cx = size.width / 2;
    for (double y = cell / 2; y < size.height + cell; y += cell) {
      for (final f in [1.0, .66, .32]) {
        final h = cell / 2 * f;
        final w = size.width / 2 * .92 * f;
        canvas.drawPath(
            Path()
              ..moveTo(cx, y - h)
              ..lineTo(cx + w, y)
              ..lineTo(cx, y + h)
              ..lineTo(cx - w, y)
              ..close(),
            p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RombosPainter old) => false;
}

/// Franja de grecas escalonadas (como el pie del afiche).
class Greca extends StatelessWidget {
  const Greca({super.key, this.height = 34, this.color = C.cobre, this.opacidad = .55});
  final double height;
  final Color color;
  final double opacidad;
  @override
  Widget build(BuildContext context) =>
      SizedBox(height: height, width: double.infinity, child: CustomPaint(painter: _GrecaPainter(color.withValues(alpha: opacidad))));
}

class _GrecaPainter extends CustomPainter {
  _GrecaPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    final h = size.height;
    canvas.drawLine(Offset(0, 2), Offset(size.width, 2), p);
    canvas.drawLine(Offset(0, h - 2), Offset(size.width, h - 2), p);
    final u = (h - 8) / 6;
    for (double x = 4; x < size.width; x += u * 5) {
      final top = 6.0, bot = h - 6;
      canvas.drawPath(
          Path()
            ..moveTo(x, bot)
            ..lineTo(x, top)
            ..lineTo(x + u * 3.4, top)
            ..lineTo(x + u * 3.4, top + u * 3.6)
            ..lineTo(x + u * 1.4, top + u * 3.6)
            ..lineTo(x + u * 1.4, top + u * 1.8)
            ..lineTo(x + u * 2.3, top + u * 1.8),
          p);
    }
  }

  @override
  bool shouldRepaint(covariant _GrecaPainter old) => false;
}

/// Insignia "Abierto ahora / Cerrado ahora".
class EstadoAtencion extends StatelessWidget {
  const EstadoAtencion({super.key});
  @override
  Widget build(BuildContext context) {
    final abierto = Horario.abierto;
    final color = abierto ? const Color(0xFF15803D) : const Color(0xFFB42318);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: abierto ? const Color(0xFFE3F8EA) : const Color(0xFFFDE8E6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(abierto ? 'Abierto ahora' : 'Cerrado ahora', style: T.cuerpo(13.5, color: color, w: FontWeight.w700, height: 1.3)),
      ]),
    );
  }
}

/// Grilla responsiva simple: reparte hijos en columnas de igual ancho.
class Grilla extends StatelessWidget {
  const Grilla({super.key, required this.children, required this.minAncho, this.espacio = 20});
  final List<Widget> children;
  final double minAncho;
  final double espacio;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = ((c.maxWidth + espacio) / (minAncho + espacio)).floor().clamp(1, 6);
      final ancho = (c.maxWidth - espacio * (cols - 1)) / cols;
      return Wrap(
        spacing: espacio,
        runSpacing: espacio,
        children: [for (final ch in children) SizedBox(width: ancho, child: ch)],
      );
    });
  }
}

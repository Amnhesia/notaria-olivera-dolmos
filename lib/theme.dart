import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Paleta oficial del brandboard "Raíz andina elegante".
class C {
  static const cobre = Color(0xFFDC9146); // Regional y social
  static const cafe = Color(0xFF382E25); // Ordenada y moderna
  static const verde = Color(0xFF699B5F); // Tranquilidad legal
  static const crema = Color(0xFFEFE0C7); // Humana y cercana

  static const cobreTexto = Color(0xFFA9682A); // cobre legible sobre fondos claros
  static const cafe2 = Color(0xFF433729);
  static const cafeTexto = Color(0xFF6B5D50);
  static const fondo = Color(0xFFF8F2E8);
  static const papel = Color(0xFFFFFCF6);
  static const linea = Color(0xFFE5D6BE);
  static const cremaSuave = Color(0xFFD9CBB4);
  static const verdeOsc = Color(0xFF557F4C);
}

/// Tipografía de la marca.
///
/// El brandboard y la tarjeta de presentación indican Helvetica Neue: títulos en negrita, subtítulos en
/// cursiva y textos en fina. Helvetica Neue es de pago y no se puede incrustar en una web sin licencia,
/// así que se usa Inter, su equivalente libre más parecido. Para cambiar la letra de todo el sitio basta
/// con cambiar [T.fuente] y [T.tema].
class T {
  static TextStyle fuente({
    required double fontSize,
    required Color color,
    required FontWeight fontWeight,
    required double height,
    double letterSpacing = 0,
    FontStyle? fontStyle,
  }) => GoogleFonts.inter(
    fontSize: fontSize,
    color: color,
    fontWeight: fontWeight,
    height: height,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );

  static TextTheme tema(TextTheme base) => GoogleFonts.interTextTheme(base);

  static TextStyle display(
    double size, {
    Color color = C.cafe,
    FontWeight w = FontWeight.w300,
    bool italic = false,
    double height = 1.08,
  }) => fuente(
    fontSize: size,
    color: color,
    fontWeight: w,
    height: height,
    letterSpacing: -size * .022,
    fontStyle: italic ? FontStyle.italic : null,
  );

  static TextStyle titulo(double size, {Color color = C.cafe, FontWeight w = FontWeight.w500}) =>
      fuente(fontSize: size, color: color, fontWeight: w, height: 1.2, letterSpacing: -size * .012);

  static TextStyle cuerpo(
    double size, {
    Color color = C.cafeTexto,
    FontWeight w = FontWeight.w400,
    double height = 1.65,
    bool italic = false,
  }) => fuente(fontSize: size, color: color, fontWeight: w, height: height, fontStyle: italic ? FontStyle.italic : null);

  static TextStyle etiqueta({Color color = C.cobreTexto, double size = 12}) =>
      fuente(fontSize: size, color: color, letterSpacing: size * .28, fontWeight: FontWeight.w600, height: 1.3);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.cobre, primary: C.cafe, secondary: C.cobre, surface: C.papel),
    scaffoldBackgroundColor: C.fondo,
  );
  return base.copyWith(
    textTheme: T.tema(base.textTheme).apply(bodyColor: C.cafe, displayColor: C.cafe),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: C.cafe, borderRadius: BorderRadius.circular(4)),
      textStyle: T.cuerpo(13, color: C.crema, height: 1.3),
    ),
  );
}

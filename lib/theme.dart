import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const cobre = Color(0xFFD4682C);
  static const cobreOsc = Color(0xFFB5531C);
  static const cobreClaro = Color(0xFFFBEADF);
  static const linea = Color(0xFFE7B597);
  static const oscuro = Color(0xFF2E2019);
  static const oscuro2 = Color(0xFF3D2B21);
  static const crema = Color(0xFFF8F5F0);
  static const blanco = Color(0xFFFFFDFA);
  static const suave = Color(0xFF6A5B52);
  static const borde = Color(0xFFEFD6C5);
  static const wa = Color(0xFF25D366);
  static const waOsc = Color(0xFF1DA851);
}

class T {
  static TextStyle marca(double size, {Color color = C.oscuro, double spacing = 0, FontWeight w = FontWeight.w600}) =>
      GoogleFonts.cinzel(fontSize: size, color: color, letterSpacing: spacing, fontWeight: w, height: 1.05);

  static TextStyle titulo(double size, {Color color = C.oscuro, FontWeight w = FontWeight.w700}) =>
      GoogleFonts.oswald(fontSize: size, color: color, fontWeight: w, height: 1.1);

  static TextStyle lema(double size, {Color color = C.oscuro}) =>
      GoogleFonts.cormorantGaramond(fontSize: size, color: color, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500);

  static TextStyle cuerpo(double size, {Color color = C.suave, FontWeight w = FontWeight.w400, double height = 1.6}) =>
      GoogleFonts.sourceSans3(fontSize: size, color: color, fontWeight: w, height: height);

  static TextStyle etiqueta({Color color = C.cobre}) =>
      GoogleFonts.cinzel(fontSize: 13, color: color, letterSpacing: 3.2, fontWeight: FontWeight.w600);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.cobre, primary: C.cobre, surface: C.blanco),
    scaffoldBackgroundColor: C.crema,
  );
  return base.copyWith(
    textTheme: GoogleFonts.sourceSans3TextTheme(base.textTheme).apply(bodyColor: C.oscuro, displayColor: C.oscuro),
    splashFactory: InkSparkle.splashFactory,
  );
}

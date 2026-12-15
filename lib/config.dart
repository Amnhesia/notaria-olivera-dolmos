// ===================================================================
//  DATOS DE LA NOTARÍA: cambie aquí el número, la dirección o el pin.
// ===================================================================
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class Config {
  static const nombre = 'Notaría Jonathan Olivera Dolmos';
  static const notario = 'Jonathan Olivera Dolmos';
  static const lema = 'Tu tranquilidad, nuestra responsabilidad';

  /// WhatsApp con código de país (51 = Perú), sin espacios ni "+".
  static const whatsapp = '51938141215';
  static const whatsappVisible = '938 141 215';

  static const telefono = '+51922547273';
  static const telefonoVisible = '+51 922 547 273';
  static const correo = 'info@jonathanoliveranotario.pe';
  /// Dominio propio (aún no activo; por ahora el sitio está en GitHub Pages).
  static const web = 'www.jonathanoliveranotario.pe';

  static const direccion = 'Jirón Bolognesi 136';
  static const ciudad = 'Sicuani - Canchis - Cusco';

  /// Ubicación del pin en el mapa (Jr. Bolognesi, Sicuani).
  /// Para afinarla: en Google Maps haga clic derecho sobre el local y
  /// copie las dos cifras que aparecen (latitud, longitud).
  static const ubicacion = LatLng(-14.27234, -71.22725);

  static const mensajeGeneral = 'Hola, Notaría Jonathan Olivera Dolmos. Quisiera hacer una consulta.';
}

Uri whatsappUri(String mensaje) =>
    Uri.parse('https://wa.me/${Config.whatsapp}?text=${Uri.encodeComponent(mensaje)}');

Uri get comoLlegarUri => Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=${Config.ubicacion.latitude},${Config.ubicacion.longitude}');

Uri get telefonoUri => Uri.parse('tel:${Config.telefono}');
Uri get correoUri => Uri.parse('mailto:${Config.correo}');

Future<void> abrir(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');

/// Horario en hora de Perú (UTC-5, sin horario de verano).
class Horario {
  static DateTime get ahoraLima => DateTime.now().toUtc().subtract(const Duration(hours: 5));

  static List<(int, int)> tramos(int weekday) {
    if (weekday >= DateTime.monday && weekday <= DateTime.friday) {
      return const [(9 * 60, 13 * 60), (14 * 60 + 30, 18 * 60)];
    }
    if (weekday == DateTime.saturday) return const [(9 * 60, 13 * 60)];
    return const [];
  }

  static bool get abierto {
    final t = ahoraLima;
    final m = t.hour * 60 + t.minute;
    return tramos(t.weekday).any((r) => m >= r.$1 && m < r.$2);
  }

  static int get diaHoy => ahoraLima.weekday;
}

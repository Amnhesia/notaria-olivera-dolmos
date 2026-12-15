// ===================================================================
//  DATOS DE LA NOTARÍA: cambie aquí el número, la dirección o el pin.
// ===================================================================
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

  /// Lo que busca Google Maps para ubicar la notaría en el mapa.
  /// Cuando la notaría tenga su ficha en Google (Perfil de Empresa), ponga aquí
  /// su nombre tal como aparece, p. ej. 'Notaría Jonathan Olivera Dolmos, Sicuani'.
  /// También acepta coordenadas: '-14.27234,-71.22725'.
  static const consultaMapa = '-14.27234,-71.22725';

  /// Lugares cercanos que se pueden ver en el mapa: (nombre, para qué, búsqueda en Google Maps).
  static const lugaresCercanos = [
    ('Plaza de Armas', 'Centro de Sicuani', 'Plaza Mayor de Sicuani'),
    ('Municipalidad Provincial de Canchis', 'Impuesto predial, HR y PU', 'Municipalidad Provincial de Canchis, Sicuani'),
    ('SUNARP Sicuani', 'Partidas, CRI y vigencias de poder', 'SUNARP Oficina Registral Sicuani'),
    ('RENIEC Sicuani', 'DNI y partidas', 'RENIEC Sicuani, Cusco'),
    ('Banco de la Nación', 'Pagos y bancarización', 'Banco de la Nación, Sicuani'),
  ];

  static const mensajeGeneral = 'Hola, Notaría Jonathan Olivera Dolmos. Quisiera hacer una consulta.';
}

Uri whatsappUri(String mensaje) => Uri.parse('https://wa.me/${Config.whatsapp}?text=${Uri.encodeComponent(mensaje)}');

Uri get comoLlegarUri => Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(Config.consultaMapa)}');

/// Mapa de Google para insertar (como en un iframe), centrado en [consulta].
String mapaEmbebido(String consulta, {int zoom = 17}) =>
    'https://maps.google.com/maps?q=${Uri.encodeComponent(consulta)}&t=m&z=$zoom&output=embed&iwloc=near&hl=es';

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

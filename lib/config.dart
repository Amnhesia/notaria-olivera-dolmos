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

/// Preguntas frecuentes (se muestran en la sección y las usa el asistente).
const preguntasFrecuentes = [
  (
    '¿Cuánto cuesta mi trámite?',
    'El costo depende del tipo de trámite, del valor del acto y del número de partes o páginas. Escríbanos por WhatsApp indicando su trámite y le daremos un presupuesto sin compromiso.',
  ),
  (
    '¿Necesito sacar cita?',
    'Para trámites simples como legalizaciones de firma o copias puede acercarse en nuestro horario de atención. Para escrituras, asuntos no contenciosos y constataciones le recomendamos coordinar previamente por WhatsApp.',
  ),
  (
    '¿Puedo enviar mis documentos por WhatsApp para que los revisen?',
    'Sí. Puede enviarnos fotos o archivos PDF de sus documentos para una revisión previa. Esto evita observaciones y viajes innecesarios. Para la firma deberá presentar los originales.',
  ),
  (
    '¿Cuánto demora una escritura pública?',
    'Depende del trámite y de que la documentación esté completa. Una vez firmada, la notaría emite el parte notarial para su inscripción en SUNARP. Le informaremos el plazo estimado al momento de su consulta.',
  ),
  (
    '¿Ustedes redactan la minuta?',
    'Sí, podemos orientarle en la elaboración de la minuta con la firma de abogado. Consúltenos para indicarle qué información necesitamos.',
  ),
  (
    '¿Qué pasa si una de las partes no puede venir a firmar?',
    'Puede otorgar un poder por escritura pública a favor de un apoderado, o coordinar con nosotros otra fecha. Consúltenos su caso particular.',
  ),
  (
    '¿Qué medios de pago aceptan?',
    'Consulte por WhatsApp los medios de pago disponibles. Recuerde que, por ley de bancarización, ciertas operaciones (como compraventas) deben acreditar el pago a través de entidades financieras.',
  ),
  (
    '¿Atienden fuera del horario?',
    'Los mensajes recibidos fuera del horario de atención se responden el siguiente día hábil. Para casos urgentes, escríbanos y evaluaremos su situación.',
  ),
];

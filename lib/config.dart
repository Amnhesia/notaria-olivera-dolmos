// ===================================================================
//  DATOS DE LA NOTARÍA: cambie aquí el número, la dirección o el pin.
// ===================================================================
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

  /// Dirección pública de esta página (la usa el bot de WhatsApp para enviar enlaces). Termina en "/".
  static const sitio = 'https://amnhesia.github.io/notaria-olivera-dolmos/';

  static const direccion = 'Jirón Tacna 104';

  /// Cómo reconocer el local al llegar.
  static const referencia = 'Al costado del Hotel Obada, ex local de la Coop. Santo Domingo de Guzmán';
  static const ciudad = 'Sicuani - Canchis - Cusco';

  /// Lo que busca Google Maps para ubicar la notaría en el mapa.
  /// Cuando la notaría tenga su ficha en Google (Perfil de Empresa), ponga aquí
  /// su nombre tal como aparece, p. ej. 'Notaría Jonathan Olivera Dolmos, Sicuani'.
  /// También acepta coordenadas. Las de ahora caen sobre Jirón Tacna, entre Bolognesi y Dos de Mayo; si el
  /// marcador no queda justo en la puerta, ponga aquí las exactas ("Compartir" en Google Maps).
  static const consultaMapa = '-14.27173,-71.22702';

  /// Lugares cercanos que se pueden ver en el mapa: (nombre, para qué, búsqueda en Google Maps).
  static const lugaresCercanos = [
    ('Plaza de Armas', 'Centro de Sicuani', 'Plaza Mayor de Sicuani'),
    ('Municipalidad Provincial de Canchis', 'Impuesto predial, HR y PU', 'Municipalidad Provincial de Canchis, Sicuani'),
    ('SUNARP Sicuani', 'Partidas, CRI y vigencias de poder', 'SUNARP Oficina Registral Sicuani'),
    ('RENIEC Sicuani', 'DNI y partidas', 'RENIEC Sicuani, Cusco'),
    ('Banco de la Nación', 'Pagos y bancarización', 'Banco de la Nación, Sicuani'),
  ];

  /// Explicación de términos ("¿Qué significa?") junto a cada requisito.
  /// Con `false` se oculta al público y solo se ve entrando con `?vista=explicaciones`.
  static const explicacionesPublicadas = true;

  static const mensajeGeneral = 'Hola, Notaría Jonathan Olivera Dolmos. Quisiera hacer una consulta.';

  /// Videos decorativos de fondo (con crédito a sus autores en el pie de página).
  /// Si [VideoDecorativo.archivo] está lleno se usa ese archivo del sitio (web/videos/),
  /// que carga mucho más rápido; si no, el video de YouTube en el tramo [inicio]–[fin].
  static const videoSicuani = VideoDecorativo(
    id: 'vN0j_GSUDHk',
    inicio: 12,
    fin: 141,
    proporcion: 16 / 9,
    autor: 'JAIJO',
    archivo: 'videos/sicuani.mp4',
    poster: 'videos/sicuani.jpg',
  );
  static const videoCusco = VideoDecorativo(
    id: 'hLGwlkGMxyE',
    inicio: 0,
    fin: 16.5,
    proporcion: 9 / 16,
    autor: 'DRONE CAPOS',
    archivo: 'videos/cusco.mp4',
    poster: 'videos/cusco.jpg',
  );
}

/// Video usado como fondo decorativo: un archivo propio o, si no hay, uno de YouTube.
class VideoDecorativo {
  const VideoDecorativo({
    required this.id,
    required this.inicio,
    required this.fin,
    required this.proporcion,
    required this.autor,
    this.archivo,
    this.poster,
  });

  /// Video de YouTube y tramo (en segundos) que se repite.
  final String id;
  final double inicio, fin;

  /// Archivo propio (p. ej. 'videos/sicuani.mp4') y su imagen fija (p. ej. 'videos/sicuani.jpg').
  final String? archivo, poster;

  /// Ancho / alto del video (16/9 horizontal, 9/16 vertical).
  final double proporcion;
  final String autor;
}

Uri whatsappUri(String mensaje) => Uri.parse('https://wa.me/${Config.whatsapp}?text=${Uri.encodeComponent(mensaje)}');

Uri get comoLlegarUri => Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(Config.consultaMapa)}');

/// Mapa de Google para insertar (como en un iframe), centrado en [consulta].
String mapaEmbebido(String consulta, {int zoom = 17}) =>
    'https://maps.google.com/maps?q=${Uri.encodeComponent(consulta)}&t=m&z=$zoom&output=embed&iwloc=near&hl=es';

Uri get telefonoUri => Uri.parse('tel:${Config.telefono}');
Uri get correoUri => Uri.parse('mailto:${Config.correo}');

/// Situación de la atención en un momento dado.
enum Atencion { abierto, refrigerio, cerrado, feriado }

class EstadoHorario {
  const EstadoHorario(this.atencion, this.titulo, this.detalle, this.breve);
  final Atencion atencion;

  /// Versión corta del detalle, para una sola línea: "cierra a la 1:00 p. m.".
  final String breve;

  /// "Abierto ahora", "Cerrado por refrigerio", "Cerrado ahora" u "Hoy es feriado".
  final String titulo;

  /// Cuándo cierra o cuándo vuelve a abrir: "Atendemos hasta la 1:00 p. m. · cierra en 2 h 18 min".
  final String detalle;

  bool get abierto => atencion == Atencion.abierto;
}

/// Horario en hora de Perú (UTC-5, sin horario de verano).
class Horario {
  static DateTime get ahoraLima => DateTime.now().toUtc().subtract(const Duration(hours: 5));

  /// Tramos de atención (en minutos desde las 0:00) de un día de la semana.
  static List<(int, int)> tramos(int weekday) {
    if (weekday >= DateTime.monday && weekday <= DateTime.friday) {
      return const [(9 * 60, 13 * 60), (14 * 60 + 30, 18 * 60)];
    }
    if (weekday == DateTime.saturday) return const [(9 * 60, 13 * 60)];
    return const [];
  }

  /// Feriados nacionales del Perú (mes, día). Jueves y Viernes Santo se calculan cada año.
  /// Agregue aquí otras fechas en que la notaría no atienda.
  static const feriados = [
    (1, 1), (5, 1), (6, 7), (6, 29), (7, 23), (7, 28), (7, 29), (8, 6), //
    (8, 30), (10, 8), (11, 1), (12, 8), (12, 9), (12, 25),
  ];

  static bool esFeriado(DateTime d) {
    if (feriados.contains((d.month, d.day))) return true;
    final pascua = _pascua(d.year);
    final dia = DateTime.utc(d.year, d.month, d.day);
    return dia == pascua.subtract(const Duration(days: 3)) || dia == pascua.subtract(const Duration(days: 2));
  }

  /// Domingo de Pascua (algoritmo de Meeus/Jones/Butcher).
  static DateTime _pascua(int y) {
    final a = y % 19, b = y ~/ 100, c = y % 100, d = b ~/ 4, e = b % 4, f = (b + 8) ~/ 25, g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30, i = c ~/ 4, k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451, n = h + l - 7 * m + 114;
    return DateTime.utc(y, n ~/ 31, n % 31 + 1);
  }

  /// Tramos de atención de una fecha concreta (vacío si es domingo o feriado).
  static List<(int, int)> tramosDe(DateTime fecha) => esFeriado(fecha) ? const [] : tramos(fecha.weekday);

  static const dias = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

  /// 9 * 60 → "9:00 a. m."; 13 * 60 → "1:00 p. m."; con [corto], "1 p. m.".
  static String hora12(int minutos, {bool corto = false}) {
    final h = minutos ~/ 60, m = minutos % 60;
    if (h == 12 && m == 0) return '12 m.';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final base = corto && m == 0 ? '$h12' : '$h12:${m.toString().padLeft(2, '0')}';
    return '$base ${h < 12 ? 'a. m.' : 'p. m.'}';
  }

  /// Une "9:00 a. m." con espacios sin corte, para que no se parta al final de una línea.
  static String sinCortes(String texto) =>
      texto.replaceAllMapped(RegExp(r'(\d) ([ap])\. m\.'), (m) => '${m[1]}\u00A0${m[2]}.\u00A0m.').replaceAll('12 m.', '12\u00A0m.');

  /// "la 1:00 p. m." o "las 9:00 a. m.".
  static String laHora(int minutos) => '${(minutos ~/ 60) % 12 == 1 ? 'la' : 'las'} ${hora12(minutos)}';

  static String _dentroDe(int minutos) {
    if (minutos < 60) return '$minutos min';
    final h = minutos ~/ 60, m = minutos % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }

  /// Horario de una fecha en pocas palabras y sin cortes raros: "9 a. m.–1 p. m. y 2:30–6 p. m.".
  static String resumen(DateTime fecha) {
    final tr = tramosDe(fecha);
    if (tr.isEmpty) return 'cerrado';
    String rango((int, int) r) {
      final a = hora12(r.$1, corto: true), b = hora12(r.$2, corto: true);
      final mismo = a.endsWith('p. m.') && b.endsWith('p. m.') || a.endsWith('a. m.') && b.endsWith('a. m.');
      // Espacios y guion sin corte de línea, para que "6 p. m." no quede partido.
      return '${mismo ? a.substring(0, a.length - 6) : a}\u2060–\u2060$b'.replaceAll(' ', '\u00A0');
    }

    return tr.map(rango).join(' y ');
  }

  static EstadoHorario estado([DateTime? ahora]) {
    final t = ahora ?? ahoraLima;
    final m = t.hour * 60 + t.minute;
    final hoy = tramosDe(t);
    for (final r in hoy) {
      if (m >= r.$1 && m < r.$2) {
        return EstadoHorario(
          Atencion.abierto,
          'Abierto ahora',
          'Atendemos hasta ${laHora(r.$2)} · cierra en ${_dentroDe(r.$2 - m)}',
          'cierra a ${laHora(r.$2)}',
        );
      }
    }
    final luego = hoy.where((r) => r.$1 > m);
    if (luego.isNotEmpty) {
      final abre = luego.first.$1;
      return hoy.any((r) => r.$2 <= m)
          ? EstadoHorario(
              Atencion.refrigerio,
              'Cerrado por refrigerio',
              'Volvemos a atender a ${laHora(abre)} · en ${_dentroDe(abre - m)}',
              'vuelve a ${laHora(abre)}',
            )
          : EstadoHorario(
              Atencion.cerrado,
              'Cerrado ahora',
              'Hoy abrimos a ${laHora(abre)} · en ${_dentroDe(abre - m)}',
              'abre a ${laHora(abre)}',
            );
    }
    final feriado = esFeriado(t);
    for (var i = 1; i <= 14; i++) {
      final dia = t.add(Duration(days: i));
      final tr = tramosDe(dia);
      if (tr.isEmpty) continue;
      final cuando = i == 1 ? 'mañana' : (i < 7 ? 'el ${dias[dia.weekday - 1]}' : 'el ${dias[dia.weekday - 1]} ${dia.day}');
      return EstadoHorario(
        feriado ? Atencion.feriado : Atencion.cerrado,
        feriado ? 'Hoy es feriado' : 'Cerrado ahora',
        'Abrimos $cuando a ${laHora(tr.first.$1)}',
        'abre $cuando a ${laHora(tr.first.$1)}',
      );
    }
    return const EstadoHorario(Atencion.cerrado, 'Cerrado ahora', 'Escríbanos por WhatsApp y le respondemos', 'escríbanos por WhatsApp');
  }

  static bool get abierto => estado().abierto;

  static int get diaHoy => ahoraLima.weekday;
}

/// Preguntas frecuentes (se muestran en la sección y las usa el asistente).
const preguntasFrecuentes = [
  (
    '¿Cuánto cuesta mi trámite?',
    'El costo depende del tipo de trámite, del valor del acto y del número de partes o páginas. Escríbanos por WhatsApp indicando su trámite y le daremos un presupuesto sin compromiso.',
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

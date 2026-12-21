import 'config.dart';
import 'models.dart';
import 'tramites.dart';

part 'asistente_conocimiento.dart';

/// Lógica del asistente virtual: entiende la consulta (sin internet ni servidor) y arma la respuesta
/// con los datos de la propia web: trámites, horario, ubicación y preguntas frecuentes.

enum TipoAccion { whatsapp, verTramite, imprimir, comoLlegar, irSeccion, llamar }

class Accion {
  const Accion(this.texto, this.tipo, {this.tramite, this.mensaje, this.seccion, this.principal = false});
  final String texto;
  final TipoAccion tipo;
  final Tramite? tramite;
  final String? mensaje;
  final int? seccion;
  final bool principal;
}

/// Qué clase de respuesta es. La página no lo usa; el bot de WhatsApp sí, para decidir cómo mostrarla.
enum Clase { normal, saludo, cortesia, requisitos, contacto, catalogo, noEntendido }

class Respuesta {
  const Respuesta(
    this.texto, {
    this.lista = const [],
    this.numerada = false,
    this.pie,
    this.acciones = const [],
    this.sugerencias = const [],
    this.tramite,
    this.clase = Clase.normal,
  });

  /// Texto principal. Admite **negrita**.
  final String texto;
  final List<String> lista;

  /// La lista son pasos en orden (se muestran numerados).
  final bool numerada;
  final String? pie;
  final List<Accion> acciones;
  final List<String> sugerencias;
  final Tramite? tramite;
  final Clase clase;
}

/// Secciones de la página, en el mismo orden que el menú.
class Seccion {
  static const tramites = 1, horario = 2, ubicacion = 3, nosotros = 4, preguntas = 5;
}

const sugerenciasIniciales = ['Requisitos de un trámite', 'Horario de atención', '¿Dónde están ubicados?', '¿Cuánto cuesta?'];

const _destacados = [
  'Compraventa de inmueble',
  'Sucesión intestada',
  'Poder por escritura pública',
  'Testamento',
  'Transferencia vehicular',
  'Constitución de sociedades',
];

String normalizar(String s) {
  const de = 'áéíóúüñÁÉÍÓÚÜÑ', a = 'aeiouunAEIOUUN';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = de.indexOf(ch);
    b.write(i >= 0 ? a[i] : ch);
  }
  return b.toString().toLowerCase().replaceAll('.', '').replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
}

/// Abreviaturas y errores de tipeo comunes en el chat.
const _abreviaturas = {
  'q': 'que',
  'k': 'que',
  'ke': 'que',
  'xq': 'porque',
  'pq': 'porque',
  'porq': 'porque',
  'x': 'por',
  'd': 'de',
  'tb': 'tambien',
  'tmb': 'tambien',
  'pa': 'para',
  'pal': 'para el',
  'xfa': 'por favor',
  'xfavor': 'por favor',
  'porfa': 'por favor',
  'ahce': 'hace',
  'hce': 'hace',
  'ase': 'hace',
  'aser': 'hacer',
  'acer': 'hacer',
  'kiero': 'quiero',
  'kisiera': 'quisiera',
  'kuanto': 'cuanto',
  'cuato': 'cuanto',
  'cunto': 'cuanto',
  'nesecito': 'necesito',
  'nesesito': 'necesito',
  'nececito': 'necesito',
  'nesecita': 'necesita',
  'sta': 'esta',
  'stan': 'estan',
  'dnd': 'donde',
  'dond': 'donde',
  'tramte': 'tramite',
  'requicitos': 'requisitos',
  'rekisitos': 'requisitos',
  'reqisitos': 'requisitos',
  'sunar': 'sunarp',
  'registarles': 'registrales',
};

/// Normaliza la consulta y corrige abreviaturas comunes ("q" → "que", "ahce" → "hace").
String _limpiar(String s) => normalizar(s).split(' ').where((p) => p.isNotEmpty).map((p) => _abreviaturas[p] ?? p).join(' ');

List<String> _palabras(String s) {
  final n = _limpiar(s);
  return n.isEmpty ? const [] : n.split(' ');
}

const _vacias = {
  'a',
  'al',
  'algo',
  'ayuda',
  'ayudar',
  'buen',
  'buenas',
  'buenos',
  'cual',
  'cuales',
  'como',
  'con',
  'consulta',
  'consultar',
  'de',
  'debo',
  'del',
  'desea',
  'deseo',
  'dias',
  'documento',
  'documentos',
  'el',
  'en',
  'es',
  'esa',
  'ese',
  'eso',
  'esta',
  'este',
  'favor',
  'hacer',
  'hay',
  'hola',
  'info',
  'informacion',
  'la',
  'las',
  'le',
  'les',
  'lo',
  'los',
  'mas',
  'me',
  'mi',
  'mis',
  'muy',
  'necesita',
  'necesito',
  'noches',
  'notaria',
  'o',
  'para',
  'pide',
  'piden',
  'por',
  'porfavor',
  'puede',
  'pueden',
  'puedo',
  'que',
  'quiero',
  'quisiera',
  'realizar',
  'requiere',
  'requieren',
  'requisito',
  'requisitos',
  'sacar',
  'saber',
  'se',
  'ser',
  'si',
  'sobre',
  'son',
  'su',
  'sus',
  'tal',
  'tardes',
  'tengo',
  'tiene',
  'tramite',
  'tramites',
  'tramitar',
  'un',
  'una',
  'unas',
  'unos',
  'usted',
  'ustedes',
  'y',
  'ya',
  'yo',
  // Palabras de la pregunta (no del trámite): "¿cuál es el procedimiento?", "¿cuánto cuesta?".
  'ahi',
  'bien',
  'cosa',
  'cosas',
  'costo',
  'cuanto',
  'cuesta',
  'demora',
  'dime',
  'digame',
  'estan',
  'etapas',
  'explica',
  'explicar',
  'explicame',
  'funciona',
  'general',
  'hace',
  'hacen',
  'hago',
  'pago',
  'paga',
  'pagar',
  'paso',
  'pasos',
  'plazo',
  'porque',
  'precio',
  'procedimiento',
  'proceso',
  'realiza',
  'tambien',
  'tarda',
  'tiempo',
  'todo',
  'tramito',
};

/// Palabras muy comunes en los nombres de trámites que, por sí solas, no identifican uno
/// (p. ej. "tasas registrales" no es "Inmovilización de partida registral").
const _debiles = {
  'registral',
  'registrales',
  'registro',
  'registros',
  'sunarp',
  'partida',
  'partidas',
  'escritura',
  'escrituras',
  'publica',
  'publicas',
  'publico',
  'notarial',
  'notariales',
  'notario',
};

const _sinonimos = <String, List<String>>{
  'vender': ['compraventa'],
  'vendo': ['compraventa'],
  'venta': ['compraventa'],
  'vendi': ['compraventa'],
  'comprar': ['compraventa'],
  'compro': ['compraventa'],
  'compra': ['compraventa'],
  'compre': ['compraventa'],
  'casa': ['inmueble'],
  'terreno': ['inmueble'],
  'lote': ['inmueble'],
  'departamento': ['inmueble'],
  'predio': ['inmueble'],
  'chacra': ['inmueble'],
  'propiedad': ['inmueble'],
  'carro': ['vehicular', 'transferencia'],
  'auto': ['vehicular', 'transferencia'],
  'vehiculo': ['vehicular', 'transferencia'],
  'moto': ['vehicular', 'transferencia'],
  'camioneta': ['vehicular', 'transferencia'],
  'mototaxi': ['vehicular', 'transferencia'],
  'camion': ['vehicular', 'transferencia'],
  'placa': ['vehicular', 'transferencia'],
  'herencia': ['sucesion', 'intestada'],
  'heredero': ['sucesion', 'intestada'],
  'herederos': ['sucesion', 'intestada'],
  'heredar': ['sucesion', 'intestada'],
  'fallecido': ['sucesion', 'intestada'],
  'fallecio': ['sucesion', 'intestada'],
  'murio': ['sucesion', 'intestada'],
  'difunto': ['sucesion', 'intestada'],
  'constituir': ['constitucion'],
  'formar': ['constitucion'],
  'crear': ['constitucion'],
  'empresa': ['constitucion', 'sociedades'],
  'sac': ['constitucion', 'sociedades'],
  'srl': ['constitucion', 'sociedades'],
  'negocio': ['constitucion', 'sociedades'],
  'sociedad': ['sociedades'],
  'divorciar': ['divorcio'],
  'divorciarme': ['divorcio'],
  'separarme': ['divorcio'],
  'casarme': ['matrimonio'],
  'casarnos': ['matrimonio'],
  'boda': ['matrimonio'],
  'casar': ['matrimonio'],
  'viajar': ['viaje'],
  'viaja': ['viaje'],
  'hijo': ['menor'],
  'hija': ['menor'],
  'hijos': ['menor'],
  'nino': ['menor'],
  'firma': ['certificacion', 'firmas'],
  'legalizar': ['certificacion', 'firmas'],
  'legalizacion': ['certificacion', 'firmas'],
  'copia': ['copias'],
  'fotocopia': ['copias'],
  'libro': ['libros'],
  'actas': ['libros'],
  'apoderado': ['poder'],
  'representar': ['poder'],
  'representante': ['poder'],
  'donar': ['donacion'],
  'regalar': ['donacion'],
  'usucapion': ['prescripcion'],
  'prescribir': ['prescripcion'],
  'prestamo': ['hipoteca'],
  'credito': ['hipoteca'],
  'testar': ['testamento'],
  'vivo': ['supervivencia'],
  'pension': ['supervivencia'],
  'alquiler': ['arrendamiento'],
  'alquilar': ['arrendamiento'],
  'arrendar': ['arrendamiento'],
  'desalojar': ['desalojo'],
  'inquilino': ['desalojo'],
  'conviviente': ['union', 'hecho'],
  'convivientes': ['union', 'hecho'],
  'convivencia': ['union', 'hecho'],
  'linderos': ['rectificacion', 'linderos'],
  'medidas': ['rectificacion', 'areas'],
  'traspaso': ['transferencia'],
  'traspasar': ['transferencia'],
  'transferir': ['transferencia'],
  'hipotecar': ['hipoteca'],
  'cancelar': ['levantamiento'],
  'levantar': ['levantamiento'],
  'inmovilizar': ['inmovilizacion'],
  'casamiento': ['matrimonio'],
  'casarse': ['matrimonio'],
  'adoptar': ['adopcion'],
  'apoyo': ['apoyos'],
  'discapacidad': ['apoyos'],
  'permiso': ['viaje'],
  'constatar': ['constatacion'],
  'herencias': ['sucesion', 'intestada'],
  'heredera': ['sucesion', 'intestada'],
  'herederas': ['sucesion', 'intestada'],
  'difunta': ['sucesion', 'intestada'],
  'fallecida': ['sucesion', 'intestada'],
  'motocicleta': ['vehicular', 'transferencia'],
};

bool _coincide(String palabra, String clave) =>
    palabra == clave || (clave.length >= 4 && palabra.startsWith(clave)) || (palabra.length >= 4 && clave.startsWith(palabra));

/// Palabras largas con un error de tipeo (o dos, si son muy largas): "trasferencia", "vehicualr".
bool _parecida(String a, String b) {
  if (a.length < 6 || b.length < 6 || a[0] != b[0] || (a.length - b.length).abs() > 2) return false;
  final corta = a.length < b.length ? a.length : b.length;
  return _distancia(a, b) <= (corta >= 12 ? 2 : 1);
}

/// Distancia de edición (con transposición de letras vecinas).
int _distancia(String a, String b) {
  final d = List.generate(a.length + 1, (i) => List.generate(b.length + 1, (j) => i == 0 ? j : (j == 0 ? i : 0)));
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      final costo = a[i - 1] == b[j - 1] ? 0 : 1;
      var v = d[i - 1][j] + 1;
      if (d[i][j - 1] + 1 < v) v = d[i][j - 1] + 1;
      if (d[i - 1][j - 1] + costo < v) v = d[i - 1][j - 1] + costo;
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] && d[i - 2][j - 2] + 1 < v) v = d[i - 2][j - 2] + 1;
      d[i][j] = v;
    }
  }
  return d[a.length][b.length];
}

List<String>? _sinonimo(String p) {
  final s = _sinonimos[p];
  if (s != null || p.length < 6) return s;
  for (final e in _sinonimos.entries) {
    if (_parecida(p, e.key)) return e.value;
  }
  return null;
}

class Asistente {
  /// Último trámite del que se habló, para entender preguntas como "¿y cuánto cuesta?".
  Tramite? ultimo;

  Respuesta saludo() => Respuesta(
    '¡Hola! Soy el asistente virtual de la **Notaría Jonathan Olivera Dolmos**. Puedo ayudarle con:',
    lista: [
      'Requisitos y pasos de los ${tramites.length} trámites',
      'Horario de atención y ubicación',
      'Costos, tasas registrales e impuestos',
      'Dudas frecuentes sobre trámites notariales',
    ],
    pie: 'Escriba su consulta con sus propias palabras o elija una opción.',
    sugerencias: sugerenciasIniciales,
    clase: Clase.saludo,
  );

  Respuesta responder(String entrada) {
    final palabras = _palabras(entrada);
    if (palabras.isEmpty) return saludo();
    final n = palabras.join(' ');

    /// ¿La consulta contiene alguna de estas claves? Una clave con espacios es una frase; con "=",
    /// una palabra exacta; si no, vale el comienzo de una palabra o la palabra con un error de tipeo.
    bool tiene(Iterable<String> claves) => claves.any((k) {
      if (k.startsWith('=')) return palabras.contains(k.substring(1));
      if (k.contains(' ')) return ' $n '.contains(' $k');
      return palabras.any(
        (p) => p == k || (k.length >= 4 && p.startsWith(k)) || (k.length >= 7 && !_vacias.contains(p) && _parecida(p, k)),
      );
    });

    const saludos = {'hola', 'buenas', 'buenos', 'dias', 'tardes', 'noches', 'saludos', 'buen', 'dia', 'que', 'tal', 'alo'};
    if (palabras.every(saludos.contains)) return saludo();
    if (tiene(['gracias', 'agradezco', 'agradecid']) && palabras.length <= 5) {
      return const Respuesta(
        '¡Con gusto! Si necesita algo más, aquí estoy. También puede escribirnos por WhatsApp y le atiende una persona del equipo.',
        sugerencias: sugerenciasIniciales,
        clase: Clase.cortesia,
      );
    }
    if (tiene(['adios', 'chau', 'hasta luego', 'hasta pronto'])) {
      return const Respuesta('¡Hasta pronto! Que tenga un buen día.', clase: Clase.cortesia);
    }

    // Por privacidad, primero: nunca se dan datos personales.
    for (final t in _privacidad) {
      if (t.grupos.every(tiene)) return _deTema(t, null);
    }

    final encontrados = buscarTramites(n);
    final tramite = encontrados.length == 1 ? encontrados.first : null;
    if (tramite != null) ultimo = tramite;
    // El trámite de la consulta o, si no nombra ninguno, el de la conversación.
    final actual = tramite ?? (encontrados.isEmpty ? ultimo : null);

    // Dudas generales: tasas, impuestos, SUNARP, firma, etc.
    for (final t in _temas) {
      if (t.grupos.every(tiene)) return _deTema(t, tramite);
    }

    // Procedimiento o pasos de un trámite.
    final pidePasos =
        tiene([
          'procedimiento',
          'proceso',
          'pasos',
          'primer paso',
          'paso a paso',
          'etapas',
          'como se hace',
          'como se realiza',
          'como se tramita',
          'como se lleva',
          'como tramito',
          'como lo tramito',
          'como es el tramite',
          'como es el proceso',
          'como funciona',
          'que se hace',
          'que hay que hacer',
          'que tengo que hacer',
          'que debo hacer',
          'que tenemos que hacer',
          'como inicio',
          'como empiezo',
          'por donde empiezo',
        ]) ||
        (tramite != null && tiene(['como hago', 'como hacer', 'como hacemos', 'como puedo', 'como saco', 'como se saca', 'como realizo']));
    if (pidePasos && !tiene(['llegar', 'ubica', 'direccion', 'mapa'])) {
      if (actual != null) {
        ultimo = actual;
        return _procedimiento(actual);
      }
      if (encontrados.length > 1) {
        return Respuesta(
          'Encontré varios trámites relacionados. ¿De cuál quiere conocer los pasos?',
          sugerencias: [for (final t in encontrados.take(4)) 'Pasos de ${t.titulo}'],
        );
      }
      return const Respuesta(
        'Con gusto le explico el procedimiento. ¿De qué trámite se trata?',
        pie: 'Escriba el nombre del trámite o elija uno de los más consultados.',
        sugerencias: [
          'Pasos de Compraventa de inmueble',
          'Pasos de Transferencia vehicular',
          'Pasos de Sucesión intestada',
          'Pasos de Constitución de sociedades',
        ],
      );
    }

    if (tiene([
      'cuanto cuesta',
      'cuesta',
      'costo',
      'precio',
      'tarifa',
      'cobran',
      'cobra',
      'presupuesto',
      'cotiza',
      'honorario',
      'cuanto sale',
      'cuanto se paga',
      'cuanto pago',
      'cuanto es',
    ])) {
      final t = actual;
      return Respuesta(
        t == null
            ? _faq(0)
            : 'El costo de **${t.titulo}** depende del valor del acto y del número de partes o páginas. '
                  'Escríbanos por WhatsApp y le damos un presupuesto sin compromiso.',
        pie: t == null ? null : 'Si el acto se inscribe en SUNARP, los derechos registrales se pagan aparte.',
        acciones: [
          Accion(
            'Pedir presupuesto',
            TipoAccion.whatsapp,
            principal: true,
            mensaje: t == null
                ? 'Hola, Notaría Jonathan Olivera Dolmos. Quisiera un presupuesto para un trámite.'
                : 'Hola, Notaría Jonathan Olivera Dolmos. Quisiera un presupuesto para el trámite: *${t.titulo}*.',
          ),
          if (t != null) Accion('Ver requisitos', TipoAccion.verTramite, tramite: t),
        ],
        sugerencias: t == null
            ? const ['¿Qué incluye el costo?', '¿Se pagan tasas registrales?']
            : const ['¿Cuál es el procedimiento?', '¿Cuánto demora?'],
        tramite: t,
      );
    }
    if (tiene([
      'demora',
      'tarda',
      'cuanto tiempo',
      'plazo',
      'rapido',
      'cuantos dias',
      'cuanto dura',
      'duracion',
      'cuando estara',
      'cuando esta listo',
    ])) {
      return actual == null ? Respuesta(_faq(2), acciones: [_whatsapp('Consultar plazo')]) : _plazo(actual);
    }
    if (tiene(['yape', 'plin', 'tarjeta', 'efectivo', 'medios de pago', 'formas de pago', 'forma de pago', 'metodo de pago', 'deposito'])) {
      return Respuesta(_faq(5), acciones: [_whatsapp('Consultar medios de pago')]);
    }
    if (tiene(['horario', 'hora', 'atienden', 'atencion', 'abren', 'abierto', 'cierran', 'cerrado', 'sabado', 'domingo', 'feriado'])) {
      return horario();
    }
    if (tiene([
      'donde',
      'direccion',
      'ubicacion',
      'ubicad',
      'ubican',
      'llegar',
      'mapa',
      'queda',
      'quedan',
      'local',
      'oficina',
      'bolognesi',
      'tacna',
    ])) {
      return const Respuesta(
        'Estamos en **${Config.direccion}**, ${Config.ciudad}. ${Config.referencia}.',
        pie: 'Puede ver el mapa con los lugares cercanos (SUNARP, RENIEC, municipalidad y bancos) o abrir la ruta en Google Maps.',
        acciones: [
          Accion('Cómo llegar', TipoAccion.comoLlegar, principal: true),
          Accion('Ver mapa', TipoAccion.irSeccion, seccion: Seccion.ubicacion),
        ],
      );
    }
    if (tiene(['cita', 'reservar', 'reserva', 'turno', 'agendar'])) {
      return const Respuesta(
        'Puede comunicarse con nosotros por WhatsApp o acercarse directamente a la notaría en nuestro horario de atención.',
        acciones: [
          Accion('Escribir por WhatsApp', TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral),
          Accion('Cómo llegar', TipoAccion.comoLlegar),
        ],
      );
    }
    if (tiene(['urgente', 'emergencia', 'fuera del horario', 'fuera de horario'])) {
      return Respuesta(_faq(6), acciones: [_whatsapp('Escribir por WhatsApp')]);
    }
    if (tiene(['minuta', 'redactan', 'redactar'])) {
      return Respuesta(_faq(3), acciones: [_whatsapp('Consultar por WhatsApp')]);
    }
    if (tiene([
      'no puede venir',
      'no puede firmar',
      'no puedo venir',
      'no puedo firmar',
      'no podra venir',
      'esta de viaje',
      'vive en otro',
      'vive lejos',
      'el extranjero',
      'otro pais',
      'fuera del pais',
    ])) {
      final poder = tramites.firstWhere((t) => t.titulo == 'Poder por escritura pública');
      return Respuesta(
        _faq(4),
        pie: 'Si la persona está fuera del Perú, puede otorgar el poder ante el consulado peruano.',
        acciones: [
          Accion('Requisitos del poder', TipoAccion.verTramite, tramite: poder, principal: true),
          _whatsapp('Consultar mi caso'),
        ],
      );
    }

    if (tiene([
      'hablar con',
      'comunicarme',
      'una persona',
      'asesor',
      'humano',
      'personalizada',
      'llamar',
      'telefono',
      'celular',
      'whatsapp',
    ])) {
      return contacto();
    }
    if (tramite != null) return _respuestaTramite(tramite);
    if (encontrados.length > 1) {
      return Respuesta(
        'Encontré varios trámites relacionados. ¿Cuál necesita?',
        sugerencias: [for (final t in encontrados.take(4)) t.titulo],
      );
    }
    // "¿Y qué documentos piden?" después de hablar de un trámite.
    if (ultimo != null &&
        !tiene(['un tramite', 'otro', 'algun']) &&
        tiene([
          'que documentos',
          'que necesito',
          'que llevo',
          'que debo llevar',
          'que tengo que llevar',
          'que piden',
          'que requisitos',
          'los requisitos',
        ])) {
      return _respuestaTramite(ultimo!);
    }

    if (tiene([
      'enviar mis',
      'enviar los',
      'enviar documentos',
      'mandar mis',
      'mandar los',
      'mandar documentos',
      'revisen',
      'revisar mis',
      'fotos',
    ])) {
      return Respuesta(_faq(1), acciones: [_whatsapp('Enviar documentos')]);
    }
    if (tiene([
      'whatsapp',
      'telefono',
      'celular',
      'numero',
      'llamar',
      'contacto',
      'contactar',
      'correo',
      'email',
      'persona',
      'asesor',
      'humano',
      'hablar',
      'comunicar',
    ])) {
      return contacto();
    }
    if (tiene(['notario', 'jonathan', 'olivera', 'dolmos', 'quien es', 'quienes son'])) {
      return const Respuesta(
        'El notario es **Jonathan Olivera Dolmos**, abogado por la Pontificia Universidad Católica del Perú y maestro en Derecho Notarial. '
        'Antes de ser Notario de Sicuani trabajó en notaría y como técnico registral en SUNARP.',
        acciones: [Accion('Conocer más', TipoAccion.irSeccion, seccion: Seccion.nosotros)],
      );
    }
    if (tiene(['requisit', 'tramit', 'servicio', 'que hacen', 'catalogo'])) {
      return const Respuesta(
        'Tenemos los requisitos de **62 trámites**. Escriba el nombre del suyo o elija uno de los más consultados:',
        sugerencias: _destacados,
        clase: Clase.catalogo,
        acciones: [Accion('Ver todos los trámites', TipoAccion.irSeccion, seccion: Seccion.tramites)],
      );
    }

    final faq = _buscarFaq(palabras);
    if (faq != null) return Respuesta(faq, acciones: [_whatsapp('Consultar por WhatsApp')]);

    return Respuesta(
      'No encontré una respuesta exacta para eso. Pruebe con otras palabras o con el nombre del trámite (por ejemplo: compraventa, '
      'poder o sucesión intestada). También puede escribirnos por WhatsApp y le atiende una persona del equipo.',
      acciones: const [Accion('Escribir por WhatsApp', TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral)],
      sugerencias: [
        if (ultimo case final t?) ...['Pasos de ${t.titulo}', 'Requisitos de ${t.titulo}'],
        ...sugerenciasIniciales.take(ultimo == null ? 4 : 2),
      ],
      clase: Clase.noEntendido,
    );
  }

  Respuesta horario() {
    final e = Horario.estado();
    return Respuesta(
      'Atendemos de **lunes a viernes** de 9:00 a. m. a 1:00 p. m. y de 2:30 p. m. a 6:00 p. m., y los **sábados** de 9:00 a. m. a '
      '1:00 p. m. Domingos y feriados no hay atención.',
      pie: '**${e.titulo}.** ${e.detalle}.${e.abierto ? '' : ' Puede dejarnos su mensaje por WhatsApp.'}',
      acciones: [
        _whatsapp('Escribir por WhatsApp'),
        const Accion('Ver horario', TipoAccion.irSeccion, seccion: Seccion.horario),
      ],
    );
  }

  Respuesta contacto() => const Respuesta(
    'Puede escribirnos por WhatsApp al **${Config.whatsappVisible}** o llamarnos al **${Config.telefonoVisible}**. Una persona del equipo le atenderá.',
    acciones: [
      Accion('Escribir por WhatsApp', TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral),
      Accion('Llamar', TipoAccion.llamar),
    ],
    clase: Clase.contacto,
  );

  Respuesta _respuestaTramite(Tramite t) {
    const max = 6;
    final resto = t.req.length - max;
    return Respuesta(
      '**${t.titulo}**. ${t.desc}',
      lista: t.req.take(max).toList(),
      pie: resto > 0 ? 'Y $resto requisito${resto == 1 ? '' : 's'} más. Véalos todos o imprímalos para traerlos a la mano.' : null,
      acciones: [
        Accion('Ver requisitos completos', TipoAccion.verTramite, tramite: t, principal: true),
        Accion('Imprimir', TipoAccion.imprimir, tramite: t),
        Accion('Consultar por WhatsApp', TipoAccion.whatsapp, mensaje: _mensajeTramite(t)),
      ],
      sugerencias: const ['¿Cuál es el procedimiento?', '¿Cuánto cuesta?', '¿Cuánto demora?'],
      tramite: t,
      clase: Clase.requisitos,
    );
  }

  Respuesta _procedimiento(Tramite t) {
    final pasos = pasosDe(t);
    final registral = pasos.any((p) => p.contains('SUNARP'));
    return Respuesta(
      'Estos son, en general, los pasos de **${t.titulo}**:',
      lista: pasos,
      numerada: true,
      pie: [
        if (registral) 'Los derechos registrales de SUNARP se pagan aparte de los honorarios.',
        'Los pasos pueden variar según su caso; le orientamos al revisar sus documentos.',
      ].join(' '),
      acciones: [
        Accion('Ver requisitos', TipoAccion.verTramite, tramite: t, principal: true),
        Accion('Consultar por WhatsApp', TipoAccion.whatsapp, mensaje: _mensajeTramite(t)),
      ],
      sugerencias: ['¿Cuánto cuesta?', '¿Cuánto demora?', if (registral) '¿Se pagan tasas registrales?' else 'Horario de atención'],
      tramite: t,
    );
  }

  Respuesta _plazo(Tramite t) {
    const sunarp = 'Luego, la inscripción en SUNARP toma algunos días hábiles más.';
    final texto = switch (t.titulo) {
      'Transferencia vehicular' => 'Con los documentos completos, el acta de transferencia se firma **en el día**. $sunarp',
      'Testamento' => 'El testamento se otorga **en un solo acto**, con la presencia del testador y dos testigos.',
      'Sucesión intestada' || 'Reconocimiento de unión de hecho' =>
        'Incluye la publicación de un aviso y un plazo de **15 días hábiles** para posibles oposiciones, por lo que suele tomar '
            '**algunas semanas**, más la inscripción en SUNARP.',
      'Separación convencional y divorcio' =>
        'La audiencia se realiza dentro de los **15 días** de presentada la solicitud. Declarada la separación, el divorcio puede '
            'pedirse **dos meses** después.',
      'Carta notarial' => 'Por lo general, la carta se recibe en el día y se entrega al destinatario **en los días hábiles siguientes**.',
      final s when s.startsWith('Viaje de menor') =>
        'Por lo general, el permiso de viaje se prepara y firma **en el día**, si los padres traen los documentos completos.',
      final s when s.startsWith('Constatación') || s == 'Inventario de bienes' =>
        'Se coordina la fecha y la hora de la diligencia; el acta se entrega una vez realizada.',
      _ => switch (t.cat) {
        Categoria.certificaciones ||
        Categoria.poderes => 'Por lo general se atiende **en el día** o al día siguiente, si trae sus documentos completos.',
        Categoria.nocontenciosos =>
          'Incluye notificaciones, publicaciones y un plazo legal para posibles oposiciones, por lo que suele tomar **varias semanas**.',
        Categoria.escrituras || Categoria.empresas || Categoria.vehicular =>
          'Con los documentos y la minuta completos, la escritura suele estar lista para firmar en **pocos días**. $sunarp',
        Categoria.familia => _faq(2),
      },
    };
    return Respuesta(
      '**${t.titulo}**: $texto',
      pie: 'Es un plazo referencial: le confirmamos el plazo exacto al revisar su caso.',
      acciones: [
        Accion('Consultar plazo', TipoAccion.whatsapp, principal: true, mensaje: _mensajeTramite(t)),
        Accion('Ver requisitos', TipoAccion.verTramite, tramite: t),
      ],
      sugerencias: const ['¿Cuál es el procedimiento?', '¿Cuánto cuesta?'],
      tramite: t,
    );
  }

  Respuesta _deTema(_Tema t, Tramite? deLaConsulta) {
    final tramite = t.conTramite ? deLaConsulta : null;
    return Respuesta(
      t.texto,
      lista: t.lista,
      pie: t.pie,
      acciones: [
        ...t.acciones,
        if (tramite != null) Accion('Requisitos: ${tramite.titulo}', TipoAccion.verTramite, tramite: tramite),
      ],
      sugerencias: tramite != null
          ? ['Pasos de ${tramite.titulo}', '¿Cuánto cuesta?']
          : const ['Requisitos de un trámite', 'Horario de atención', '¿Dónde están ubicados?'],
      tramite: tramite,
    );
  }

  static String _mensajeTramite(Tramite t) =>
      'Hola, Notaría Jonathan Olivera Dolmos. Quisiera información sobre el trámite de: *${t.titulo}*.';

  static Accion _whatsapp(String texto) => Accion(texto, TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral);

  static String _faq(int i) => preguntasFrecuentes[i].$2;

  static String? _buscarFaq(List<String> palabras) {
    final consulta = palabras.where((p) => !_vacias.contains(p) && p.length > 2).toSet();
    if (consulta.isEmpty) return null;
    String? mejor;
    var puntos = 0;
    for (final (p, r) in preguntasFrecuentes) {
      final claves = _palabras(p).where((w) => !_vacias.contains(w) && w.length > 2).toSet();
      final n = consulta.where((c) => claves.any((k) => _coincide(k, c) || _parecida(k, c))).length;
      if (n > puntos) {
        puntos = n;
        mejor = r;
      }
    }
    return puntos >= 2 ? mejor : null;
  }
}

/// Busca los trámites que mejor coinciden con la consulta. Devuelve uno si hay un claro ganador,
/// varios si están parejos, o ninguno.
List<Tramite> buscarTramites(String consulta) {
  final palabras = _palabras(consulta);
  final n = palabras.join(' ');
  final tokens = <String>{};
  for (final p in palabras) {
    if (!_vacias.contains(p)) tokens.add(p);
    tokens.addAll(_sinonimo(p) ?? const []);
  }
  if (tokens.isEmpty) return const [];
  final puntajes = <(Tramite, double)>[];
  for (final t in tramites) {
    final titulo = normalizar(t.titulo);
    final enTitulo = titulo.split(' ');
    final enDesc = normalizar(t.desc).split(' ');
    var p = ' $n '.contains(' $titulo ') ? 10.0 : 0.0;
    for (final tok in tokens) {
      final debil = _debiles.contains(tok);
      if (enTitulo.any((w) => _coincide(w, tok) || _parecida(w, tok))) {
        p += debil ? 1.5 : 5;
      } else if (enDesc.any((w) => _coincide(w, tok))) {
        p += debil ? .5 : 1.5;
      }
    }
    if (p > 0) puntajes.add((t, p));
  }
  if (puntajes.isEmpty) return const [];
  puntajes.sort((a, b) => b.$2.compareTo(a.$2));
  final mejor = puntajes.first.$2;
  if (mejor < 5) return const [];
  return [
    for (final (t, p) in puntajes)
      if (p >= mejor * .8) t,
  ].take(6).toList();
}

/// Las dudas generales que responde el asistente, como texto: (de qué trata, respuesta).
/// Las usa el bot de WhatsApp para darle contexto a la inteligencia artificial (lib/bot_ia.dart).
List<(String, String)> temasGenerales() => [
  for (final t in [..._privacidad, ..._temas])
    (t.grupos.first.take(4).join(', '), [t.texto, for (final l in t.lista) '- $l', ?t.pie].join('\n').replaceAll('**', '')),
];

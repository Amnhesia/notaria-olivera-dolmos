import 'config.dart';
import 'models.dart';
import 'tramites.dart';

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

class Respuesta {
  const Respuesta(this.texto, {this.lista = const [], this.pie, this.acciones = const [], this.sugerencias = const [], this.tramite});

  /// Texto principal. Admite **negrita**.
  final String texto;
  final List<String> lista;
  final String? pie;
  final List<Accion> acciones;
  final List<String> sugerencias;
  final Tramite? tramite;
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

List<String> _palabras(String s) => normalizar(s).split(' ').where((p) => p.isNotEmpty).toList();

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
};

bool _coincide(String palabra, String clave) =>
    palabra == clave || (clave.length >= 4 && palabra.startsWith(clave)) || (palabra.length >= 4 && clave.startsWith(palabra));

class Asistente {
  /// Último trámite del que se habló, para entender preguntas como "¿y cuánto cuesta?".
  Tramite? ultimo;

  Respuesta saludo() => Respuesta(
    '¡Hola! Soy el asistente virtual de la **Notaría Jonathan Olivera Dolmos**. Puedo ayudarle con:',
    lista: ['Requisitos de los ${tramites.length} trámites', 'Horario de atención y ubicación', 'Preguntas frecuentes y costos'],
    pie: 'Escriba su consulta o elija una opción.',
    sugerencias: sugerenciasIniciales,
  );

  Respuesta responder(String entrada) {
    final n = normalizar(entrada);
    final palabras = _palabras(entrada);
    if (palabras.isEmpty) return saludo();

    bool tiene(Iterable<String> claves) =>
        claves.any((k) => k.contains(' ') ? ' $n '.contains(' $k') : palabras.any((p) => p == k || (k.length >= 4 && p.startsWith(k))));

    const saludos = {'hola', 'buenas', 'buenos', 'dias', 'tardes', 'noches', 'saludos', 'buen', 'dia', 'que', 'tal', 'alo'};
    if (palabras.every(saludos.contains)) return saludo();
    if (tiene(['gracias', 'agradezco', 'agradecid']) && palabras.length <= 5) {
      return const Respuesta(
        '¡Con gusto! Si necesita algo más, aquí estoy. También puede escribirnos por WhatsApp y le atiende una persona del equipo.',
        sugerencias: sugerenciasIniciales,
      );
    }
    if (tiene(['adios', 'chau', 'hasta luego', 'hasta pronto'])) {
      return const Respuesta('¡Hasta pronto! Que tenga un buen día.');
    }

    final encontrados = buscarTramites(entrada);
    final tramite = encontrados.length == 1 ? encontrados.first : null;
    if (tramite != null) ultimo = tramite;

    if (tiene(['cuanto cuesta', 'cuesta', 'costo', 'precio', 'tarifa', 'cobran', 'cobra', 'presupuesto', 'cotiza'])) {
      final t = tramite ?? ultimo;
      return Respuesta(
        t == null
            ? _faq(0)
            : 'El costo de **${t.titulo}** depende del valor del acto y del número de partes o páginas. '
                  'Escríbanos por WhatsApp y le damos un presupuesto sin compromiso.',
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
        tramite: t,
      );
    }
    if (tiene(['demora', 'tarda', 'cuanto tiempo', 'plazo', 'rapido', 'cuantos dias'])) {
      return Respuesta(_faq(3), acciones: [_whatsapp('Consultar plazo')]);
    }
    if (tiene(['yape', 'plin', 'tarjeta', 'efectivo', 'medios de pago', 'formas de pago', 'forma de pago', 'metodo de pago', 'deposito'])) {
      return Respuesta(_faq(6), acciones: [_whatsapp('Consultar medios de pago')]);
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
    ])) {
      return const Respuesta(
        'Estamos en **${Config.direccion}**, ${Config.ciudad}.',
        pie: 'Puede ver el mapa con los lugares cercanos (SUNARP, RENIEC, municipalidad y bancos) o abrir la ruta en Google Maps.',
        acciones: [
          Accion('Cómo llegar', TipoAccion.comoLlegar, principal: true),
          Accion('Ver mapa', TipoAccion.irSeccion, seccion: Seccion.ubicacion),
        ],
      );
    }
    if (tiene(['cita', 'reservar', 'reserva', 'turno', 'agendar'])) {
      return Respuesta(_faq(1), acciones: [_whatsapp('Coordinar por WhatsApp')]);
    }
    if (tiene(['urgente', 'emergencia', 'fuera del horario', 'fuera de horario'])) {
      return Respuesta(_faq(7), acciones: [_whatsapp('Escribir por WhatsApp')]);
    }
    if (tiene(['minuta', 'redactan', 'redactar'])) {
      return Respuesta(_faq(4), acciones: [_whatsapp('Consultar por WhatsApp')]);
    }
    if (tiene(['no puede venir', 'no puede firmar', 'no puedo venir', 'no puedo firmar', 'esta de viaje', 'vive en otro', 'extranjero'])) {
      final poder = tramites.firstWhere((t) => t.titulo == 'Poder por escritura pública');
      return Respuesta(
        _faq(5),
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
      return Respuesta(_faq(2), acciones: [_whatsapp('Enviar documentos')]);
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
        acciones: [Accion('Ver todos los trámites', TipoAccion.irSeccion, seccion: Seccion.tramites)],
      );
    }

    final faq = _buscarFaq(palabras);
    if (faq != null) return Respuesta(faq, acciones: [_whatsapp('Consultar por WhatsApp')]);

    return const Respuesta(
      'No encontré una respuesta para eso. Pruebe escribiendo el nombre del trámite (por ejemplo: compraventa, poder o sucesión intestada) '
      'o escríbanos por WhatsApp y le atiende una persona del equipo.',
      acciones: [Accion('Escribir por WhatsApp', TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral)],
      sugerencias: sugerenciasIniciales,
    );
  }

  Respuesta horario() {
    final abierto = Horario.abierto;
    return Respuesta(
      'Atendemos de **lunes a viernes** de 9:00 a 13:00 y de 14:30 a 18:00, y los **sábados** de 9:00 a 13:00. Domingos y feriados no hay atención.',
      pie: abierto
          ? 'Ahora mismo estamos atendiendo.'
          : 'En este momento estamos fuera del horario. Puede dejarnos su mensaje por WhatsApp y le respondemos el siguiente día hábil.',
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
        Accion(
          'Consultar por WhatsApp',
          TipoAccion.whatsapp,
          mensaje: 'Hola, Notaría Jonathan Olivera Dolmos. Quisiera información sobre el trámite de: *${t.titulo}*.',
        ),
      ],
      sugerencias: const ['¿Cuánto cuesta?', '¿Necesito sacar cita?', 'Horario de atención'],
      tramite: t,
    );
  }

  static Accion _whatsapp(String texto) => Accion(texto, TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral);

  static String _faq(int i) => preguntasFrecuentes[i].$2;

  static String? _buscarFaq(List<String> palabras) {
    final consulta = palabras.where((p) => !_vacias.contains(p) && p.length > 2).toSet();
    if (consulta.isEmpty) return null;
    String? mejor;
    var puntos = 0;
    for (final (p, r) in preguntasFrecuentes) {
      final claves = _palabras(p).where((w) => !_vacias.contains(w) && w.length > 2).toSet();
      final n = consulta.where((c) => claves.any((k) => _coincide(k, c))).length;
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
  final n = normalizar(consulta);
  final tokens = <String>{};
  for (final p in _palabras(consulta)) {
    if (!_vacias.contains(p)) tokens.add(p);
    tokens.addAll(_sinonimos[p] ?? const []);
  }
  if (tokens.isEmpty) return const [];
  final puntajes = <(Tramite, double)>[];
  for (final t in tramites) {
    final titulo = normalizar(t.titulo);
    final enTitulo = titulo.split(' ');
    final enDesc = normalizar(t.desc).split(' ');
    var p = ' $n '.contains(' $titulo ') ? 10.0 : 0.0;
    for (final tok in tokens) {
      if (enTitulo.any((w) => _coincide(w, tok))) {
        p += 5;
      } else if (enDesc.any((w) => _coincide(w, tok))) {
        p += 1.5;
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

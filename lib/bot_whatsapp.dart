/// Bot de WhatsApp de la notaría.
///
/// Decide qué contestar a cada mensaje que llega al número de la notaría. Usa el mismo "cerebro"
/// que el asistente de la página (asistente_logica.dart): los dos responden igual, y basta corregir
/// un requisito en tramites.dart para que cambie en la página y en WhatsApp.
///
/// Este archivo no envía ni guarda nada, y nunca recibe el número ni el nombre de la persona:
/// recibe el texto del mensaje y devuelve las respuestas en el formato de la API de WhatsApp.
/// Lo usa el servidor de la carpeta bot/.
///
/// Reglas para no estorbar al personal, que atiende en el mismo chat:
///  · Si una persona de la notaría escribe en el chat, el bot se calla 12 horas en ese chat.
///  · Si el cliente pide que le atienda una persona, el bot se calla 12 horas.
///  · Si no entiende un mensaje, avisa una sola vez (cada 12 horas) y no insiste.
///  · Con "menú" el cliente vuelve a usarlo cuando quiera.
library;

import 'dart:convert';

import 'asistente_logica.dart';
import 'bot_ia.dart';
import 'config.dart';
import 'estadisticas.dart' show rutaDe;
import 'models.dart';
import 'tramites.dart';

/// Segundos que el bot guarda silencio en un chat después de que escribe una persona de la notaría.
const silencioHumano = 12 * 3600;

/// Cada cuánto puede repetir el aviso de "no tengo respuesta automática" o "no puedo ver archivos".
const avisoCada = 12 * 3600;

/// Un mensaje más largo que esto es un caso particular: lo debe leer una persona.
const maxPalabras = 40;

/// Límites de la API de WhatsApp (los comprueban las pruebas).
const maxTexto = 4096, maxFila = 24, maxDescripcion = 72, maxBoton = 20, maxPie = 60, maxFilas = 10;

const _pieLista = 'Respuesta automática';

enum TipoEntrada { texto, opcion, archivo, audio, eco }

/// Lo poco que el bot recuerda de un chat (se borra solo a los 7 días). No contiene mensajes ni números.
class Estado {
  Estado({
    this.humanoHasta = 0,
    this.avisoNoEntendi = 0,
    this.avisoArchivo = 0,
    this.visto = 0,
    this.ultimo,
    this.iaDia = 0,
    this.iaUsadas = 0,
  });

  factory Estado.deJson(Object? j) {
    if (j is! Map) return Estado();
    int n(String k) => j[k] is num ? (j[k] as num).toInt() : 0;
    return Estado(
      humanoHasta: n('h'),
      avisoNoEntendi: n('n'),
      avisoArchivo: n('a'),
      visto: n('v'),
      ultimo: j['u'] is String ? j['u'] as String : null,
      iaDia: n('d'),
      iaUsadas: n('i'),
    );
  }

  /// Hasta cuándo atiende una persona (segundos desde 1970).
  int humanoHasta;
  int avisoNoEntendi;
  int avisoArchivo;

  /// Última vez que escribió (0 = primera vez).
  int visto;

  /// Último trámite consultado, para entender "¿y cuánto cuesta?".
  String? ultimo;

  /// Respuestas con IA de hoy (día contado desde 1970, en hora de Perú), para no pasar de [maxIAPorChat].
  int iaDia;
  int iaUsadas;

  Map<String, Object> aJson() => {
    if (humanoHasta > 0) 'h': humanoHasta,
    if (avisoNoEntendi > 0) 'n': avisoNoEntendi,
    if (avisoArchivo > 0) 'a': avisoArchivo,
    if (visto > 0) 'v': visto,
    'u': ?ultimo,
    if (iaUsadas > 0) ...{'d': iaDia, 'i': iaUsadas},
  };
}

class Entrada {
  const Entrada(this.tipo, {this.texto = '', required this.ahora, this.estado, this.compartido = true, this.conIA = false});

  final TipoEntrada tipo;

  /// Lo que escribió la persona o, si tocó una opción del menú, el código de esa opción.
  final String texto;

  /// Momento del mensaje, en segundos desde 1970.
  final int ahora;

  /// Lo que se recuerda del chat. `null` si el servidor no tiene memoria.
  final Estado? estado;

  /// `true`: el personal atiende en este mismo número (la app WhatsApp Business y el bot a la vez).
  /// `false`: el número es solo del bot y nadie lee los chats.
  final bool compartido;

  /// `true`: el servidor puede consultar a la IA cuando el bot no entiende una pregunta.
  final bool conIA;
}

class Salida {
  const Salida(this.mensajes, this.motivo, [this.estado, this.ia]);

  /// Mensajes para enviar (ninguno = guardar silencio), en el formato de la API de WhatsApp.
  /// Los menús traen además `respaldo`: el mismo menú como texto, por si el menú no se pudiera enviar.
  final List<Map<String, Object?>> mensajes;

  /// Por qué respondió así (para contar, sin datos de la persona): "requisitos", "silencio-humano"…
  final String motivo;

  /// Lo que hay que recordar del chat, o `null` si no cambió.
  final Estado? estado;

  /// Si no entendió una pregunta y puede consultar a la IA: `consulta` (lo que se le envía) y `estado`
  /// (lo que hay que recordar si la IA responde). Si la IA no responde, valen [mensajes] y [estado].
  final Map<String, Object?>? ia;
}

/// Número de un trámite en las listas (1 a 62). Es fijo: "escriba 12" siempre lleva al mismo trámite.
int numeroDe(Tramite t) => tramites.indexOf(t) + 1;

Tramite? _tramiteDeRuta(String? ruta) {
  if (ruta == null) return null;
  for (final t in tramites) {
    if (rutaDe(t.titulo) == ruta) return t;
  }
  return null;
}

String enlaceDe(Tramite t) => '${Config.sitio}?tramite=${rutaDe(t.titulo)}';

/// Punto de entrada: qué responder a un mensaje.
Salida atender(Entrada e) {
  final memoria = e.estado != null;
  final antes = jsonEncode(e.estado?.aJson());
  final est = Estado.deJson(e.estado?.aJson());
  final primeraVez = memoria && est.visto == 0;
  final conPersona = e.compartido && est.humanoHasta > e.ahora;

  Salida fin(List<Map<String, Object?>> mensajes, String motivo) {
    // "visto" se actualiza como mucho cada 6 horas, para no escribir en cada mensaje.
    if (est.visto == 0 || e.ahora - est.visto > 6 * 3600) est.visto = e.ahora;
    final cambio = memoria && jsonEncode(est.aJson()) != antes;
    return Salida(mensajes, motivo, cambio ? est : null);
  }

  Salida conAsesor() {
    if (e.compartido) est.humanoHasta = e.ahora + silencioHumano;
    return fin([_texto(_pasarAPersona(e))], 'asesor');
  }

  Salida noEntendido() {
    if (!e.compartido) return fin([_texto(_sinRespuestaSoloBot)], 'no-entendido');
    if (primeraVez) {
      est.avisoNoEntendi = e.ahora;
      return fin([_menu(_bienvenida(e))], 'bienvenida');
    }
    if (!memoria || e.ahora - est.avisoNoEntendi < avisoCada) return fin(const [], 'silencio');
    est.avisoNoEntendi = e.ahora;
    return fin([_texto(_sinRespuesta)], 'no-entendido');
  }

  Salida requisitos(Tramite t) {
    est.ultimo = rutaDe(t.titulo);
    return fin([_texto(_requisitos(t, e))], 'requisitos');
  }

  switch (e.tipo) {
    case TipoEntrada.eco:
      // Escribió una persona de la notaría desde la app: el bot se hace a un lado.
      if (e.compartido) est.humanoHasta = e.ahora + silencioHumano;
      return fin(const [], 'eco');

    case TipoEntrada.archivo:
    case TipoEntrada.audio:
      if (conPersona) return fin(const [], 'silencio-humano');
      if (memoria && e.ahora - est.avisoArchivo < avisoCada) return fin(const [], 'silencio');
      if (!memoria && e.compartido) return fin(const [], 'silencio');
      est.avisoArchivo = e.ahora;
      return fin([_texto(_avisoArchivo(e))], 'archivo');

    case TipoEntrada.opcion:
      final id = e.texto;
      if (id == 'm:asesor') return conAsesor();
      // Tocar una opción del menú es pedirle algo al bot: deja de estar en pausa.
      est.humanoHasta = 0;
      if (id.startsWith('c:')) {
        final i = int.tryParse(id.substring(2)) ?? -1;
        if (i >= 0 && i < Categoria.values.length) return fin([_texto(_categoria(Categoria.values[i], e))], 'categoria');
      }
      if (id.startsWith('t:')) {
        final t = _tramiteDeRuta(id.substring(2));
        if (t != null) return requisitos(t);
      }
      final a = Asistente();
      if (id == 'm:horario') return fin([_texto(_deRespuesta(a.horario(), e))], 'horario');
      if (id == 'm:ubicacion') return fin([_texto(_deRespuesta(a.responder('ubicacion'), e))], 'ubicacion');
      return fin([_menu(_bienvenida(e))], 'menu');

    case TipoEntrada.texto:
      final n = normalizar(e.texto);
      // Solo emojis o signos: no hay nada que responder.
      if (n.isEmpty) return fin(const [], 'silencio');
      final palabras = n.split(' ');

      if (_pideMenu.contains(n)) {
        est.humanoHasta = 0;
        return fin([_menu(_bienvenida(e))], 'menu');
      }
      if (_pideAsesor.contains(n)) return conAsesor();
      if (conPersona) return fin(const [], 'silencio-humano');

      // "12" o "#12": el trámite con ese número en las listas.
      final numero = RegExp(r'^(?:n|nro|numero)? ?(\d{1,2})$').firstMatch(n);
      if (numero != null) {
        final i = int.parse(numero.group(1)!);
        if (i >= 1 && i <= tramites.length) return requisitos(tramites[i - 1]);
      }
      for (final c in Categoria.values) {
        if (n == normalizar(c.corto) || n == normalizar(c.nombre)) return fin([_texto(_categoria(c, e))], 'categoria');
      }
      // Un mensaje muy largo es un caso particular: lo debe leer una persona.
      if (palabras.length > maxPalabras) return noEntendido();

      final a = Asistente()..ultimo = _tramiteDeRuta(est.ultimo);
      final r = a.responder(e.texto);
      if (a.ultimo case final t?) est.ultimo = rutaDe(t.titulo);
      switch (r.clase) {
        case Clase.saludo:
          return fin([_menu(_bienvenida(e))], 'menu');
        case Clase.catalogo:
          return fin([_menu(_catalogo)], 'menu');
        case Clase.requisitos:
          // Una pregunta concreta ("si soy casado, ¿tengo que ir con mi esposa?") que el bot solo supo
          // relacionar con un trámite: la IA puede responderla; si no, se envían los requisitos.
          final ia = _preguntaConcreta(e.texto, palabras)
              ? _ofrecerIA(e, est, palabras, memoria, pista: 'el programa iba a enviar los requisitos de: ${r.tramite!.titulo}')
              : null;
          final s = requisitos(r.tramite!);
          return ia == null ? s : Salida(s.mensajes, s.motivo, s.estado, ia);
        case Clase.contacto:
          return conAsesor();
        case Clase.noEntendido:
          final ia = _ofrecerIA(e, est, palabras, memoria);
          final s = noEntendido();
          return ia == null ? s : Salida(s.mensajes, s.motivo, s.estado, ia);
        case Clase.cortesia:
          // "Gracias", "hasta luego": en el chat que atiende el personal no hace falta contestar.
          return fin(e.compartido ? const [] : [_texto(_formato(r.texto))], 'cortesia');
        case Clase.normal:
          // Una frase que cuenta algo sin preguntar nada ("ya le deposité ayer al doctor") y que no
          // nombra ningún trámite es para una persona, aunque alguna palabra suelta coincida.
          final nombraTramite = r.tramite != null || r.sugerencias.any((s) => tramites.any((t) => t.titulo == s));
          if (!nombraTramite && !_pareceConsulta(e.texto, palabras)) return noEntendido();
          final texto = _deRespuesta(r, e);
          // Para una pregunta concreta, la IA puede dar una respuesta más precisa que la general.
          final ia = _preguntaConcreta(e.texto, palabras)
              ? _ofrecerIA(e, est, palabras, memoria, pista: [_formato(r.texto), for (final l in r.lista) '- ${_formato(l)}'].join('\n'))
              : null;
          final s = fin([_texto(texto)], 'respuesta');
          return ia == null ? s : Salida(s.mensajes, s.motivo, s.estado, ia);
      }
  }
}

DateTime _horaPeru(int ahora) => DateTime.fromMillisecondsSinceEpoch(ahora * 1000, isUtc: true).subtract(const Duration(hours: 5));

int _diaPeru(int ahora) => (ahora - 5 * 3600) ~/ 86400;

/// ¿Se le puede pasar esta pregunta a la IA? Solo preguntas (no frases que cuentan algo), en chats
/// que no atiende una persona, con memoria (para el límite diario) y sin pasar de [maxIAPorChat].
/// ¿Es una pregunta concreta, más que un pedido de requisitos? Siete palabras o más, con signo de
/// pregunta o con forma de pregunta, y que no sea "¿qué necesito para…?" a secas.
bool _preguntaConcreta(String texto, List<String> palabras) {
  if (palabras.length < 7) return false;
  const inicios = {
    'que',
    'como',
    'cual',
    'cuales',
    'cuanto',
    'cuantos',
    'puedo',
    'puede',
    'pueden',
    'se',
    'si',
    'es',
    'hay',
    'tengo',
    'debo',
    'necesito',
    'mi',
    'mis',
    'el',
    'la',
    'cuando',
    'donde',
    'quien',
    'quienes',
  };
  final pregunta = texto.contains('?') || inicios.contains(palabras.first);
  if (!pregunta) return false;
  final n = palabras.join(' ');
  const pideRequisitos = ['requisit', 'que necesito para', 'que documentos', 'que piden para', 'que debo llevar', 'que tengo que llevar'];
  final soloRequisitos = pideRequisitos.any(n.contains) && palabras.length <= 10;
  return !soloRequisitos;
}

Map<String, Object?>? _ofrecerIA(Entrada e, Estado est, List<String> palabras, bool memoria, {String? pista}) {
  if (!e.conIA || !memoria || e.tipo != TipoEntrada.texto) return null;
  if (palabras.length > maxPalabras || !_pareceConsulta(e.texto, palabras)) return null;
  final copia = Estado.deJson(est.aJson());
  final hoy = _diaPeru(e.ahora);
  if (copia.iaDia != hoy) {
    copia
      ..iaDia = hoy
      ..iaUsadas = 0;
  }
  if (copia.iaUsadas >= maxIAPorChat) return null;
  copia.iaUsadas++;
  if (copia.visto == 0 || e.ahora - copia.visto > 6 * 3600) copia.visto = e.ahora;
  return {
    'consulta': consultaIA(e.texto, _horaPeru(e.ahora), ultimo: _tramiteDeRuta(e.estado?.ultimo), pista: pista),
    'estado': copia.aJson(),
  };
}

/// El mensaje de WhatsApp con la respuesta de la IA, o `null` si la respuesta no sirve
/// (entonces el servidor envía la respuesta normal del bot).
Salida? conRespuestaIA({required String respuesta, required String tramite, required Estado estado, required bool compartido}) {
  final limpio = limpiarRespuestaIA(respuesta);
  if (limpio == null) return null;
  final t = tramites.where((t) => t.titulo == tramite).firstOrNull;
  if (t != null) estado.ultimo = rutaDe(t.titulo);
  final cuerpo = [
    limpio,
    if (t != null) ...['', 'Requisitos completos de *${t.titulo}*: escriba *${numeroDe(t)}* o vea ${enlaceDe(t)}'],
    '',
    compartido
        ? '_Respuesta automática hecha con inteligencia artificial a partir de la información de la notaría. '
              'Para confirmarla con una persona escriba *asesor*; para ver opciones, *menú*._'
        : '_Respuesta automática hecha con inteligencia artificial a partir de la información de la notaría. '
              'La notaría confirma los detalles al revisar su caso. Escriba *menú* para ver opciones._',
  ].join('\n');
  return Salida([_texto(cuerpo)], 'ia', estado);
}

/// Lo mismo que [atender], con texto JSON de entrada y de salida (así lo llama el servidor).
///
/// Entrada: `{"tipo":"texto","texto":"…","ahora":1766000000,"memoria":true,"estado":{…},"compartido":true}`.
/// Con `"memoria":false` el servidor no puede recordar nada entre mensajes y el bot es más callado.
/// Salida: `{"mensajes":[…],"motivo":"…","estado":{…}|null}` (`estado` nulo = no cambió).
String atenderJson(String entrada) {
  final j = jsonDecode(entrada) as Map;
  final tipo = TipoEntrada.values.asNameMap()[j['tipo']] ?? TipoEntrada.archivo;
  final s = atender(
    Entrada(
      tipo,
      texto: j['texto'] is String ? j['texto'] as String : '',
      ahora: (j['ahora'] as num).toInt(),
      estado: j['memoria'] == false ? null : Estado.deJson(j['estado']),
      compartido: j['compartido'] != false,
      conIA: j['conIA'] == true,
    ),
  );
  return jsonEncode({'mensajes': s.mensajes, 'motivo': s.motivo, 'estado': s.estado?.aJson(), 'ia': ?s.ia});
}

/// Lo mismo que [conRespuestaIA], con JSON (así lo llama el servidor).
///
/// Entrada: `{"respuesta":"…","tramite":"…","estado":{…},"compartido":true}`.
/// Salida: `{"mensajes":[…],"motivo":"ia","estado":{…}}`, o `{"mensajes":null}` si la respuesta no sirve.
String respuestaIAJson(String entrada) {
  final j = jsonDecode(entrada) as Map;
  final s = conRespuestaIA(
    respuesta: j['respuesta'] is String ? j['respuesta'] as String : '',
    tramite: j['tramite'] is String ? j['tramite'] as String : '',
    estado: Estado.deJson(j['estado']),
    compartido: j['compartido'] != false,
  );
  return jsonEncode(s == null ? {'mensajes': null} : {'mensajes': s.mensajes, 'motivo': s.motivo, 'estado': s.estado?.aJson()});
}

// ─────────────────────────── Palabras que el bot reconoce tal cual ───────────────────────────

const _pideMenu = {
  'menu',
  'el menu',
  'ver menu',
  'menu principal',
  'inicio',
  'opciones',
  'ver opciones',
  'ayuda',
  'bot',
  'asistente',
  'empezar',
  'volver',
};

/// Palabras que delatan una pregunta o un pedido ("¿qué necesito…?", "quisiera…", "requisitos de…").
const _deConsulta = {
  'que', 'cual', 'cuales', 'cuanto', 'cuanta', 'cuantos', 'como', 'donde', 'cuando', //
  'quisiera', 'quiero', 'queremos', 'necesito', 'necesitamos', 'deseo', 'deseamos', 'busco', //
  'requisito', 'requisitos', 'requiere', 'requieren', 'informacion', 'info', 'informes', 'consulta', 'consultar', 'saber', //
  'puedo', 'puede', 'pueden', 'podria', 'podrian', 'hay', 'tienen', 'atienden', 'hacen', 'cobran', 'piden', //
  'tramite', 'tramites', 'tramitar', 'sacar', 'cuesta', 'costo', 'precio', 'horario', 'direccion', 'ubicacion', 'pasos', //
  'ayuda', 'ayudar', 'orientar', 'orientacion',
};

/// ¿Parece una consulta para el bot? Los mensajes cortos sí ("compraventa", "horario sábado"); los que
/// tienen seis palabras o más, solo si preguntan o piden algo ("ya le deposité ayer al doctor" no).
bool _pareceConsulta(String texto, List<String> palabras) =>
    palabras.length < 6 || texto.contains('?') || palabras.any(_deConsulta.contains);

const _pideAsesor = {'asesor', 'asesora', 'un asesor', 'persona', 'una persona', 'humano', 'operador', 'operadora', 'agente'};

// ─────────────────────────────────────── Mensajes ───────────────────────────────────────

Map<String, Object?> _texto(String cuerpo) => {
  'type': 'text',
  'text': {'preview_url': false, 'body': cuerpo},
};

/// Menú principal: una lista para tocar, con los tipos de trámite y los datos de la notaría.
Map<String, Object?> _menu(String cuerpo) => {
  'type': 'interactive',
  'interactive': {
    'type': 'list',
    'body': {'text': cuerpo},
    'footer': {'text': _pieLista},
    'action': {
      'button': 'Ver opciones',
      'sections': [
        {
          'title': 'Requisitos por trámite',
          'rows': [
            for (final c in Categoria.values) {'id': 'c:${c.index}', 'title': c.corto, 'description': _resumenCategoria(c)},
          ],
        },
        {
          'title': 'La notaría',
          'rows': [
            {'id': 'm:horario', 'title': 'Horario de atención', 'description': 'Días y horas, y si está abierto ahora'},
            {'id': 'm:ubicacion', 'title': 'Ubicación', 'description': '${Config.direccion}, Sicuani. Cómo llegar'},
            {'id': 'm:asesor', 'title': 'Hablar con una persona', 'description': 'Le atiende el personal de la notaría'},
          ],
        },
      ],
    },
  },
  'respaldo': [
    cuerpo,
    '',
    'Escriba una de estas palabras:',
    for (final c in Categoria.values) '• *${c.corto}*',
    '• *Horario*',
    '• *Ubicación*',
    '• *Asesor* (para que le atienda una persona)',
  ].join('\n'),
};

/// "16 trámites: Compraventa de inmueble, Donación de inmueble…" (sin pasar de 72 caracteres).
String _resumenCategoria(Categoria c) {
  final suyos = tramites.where((t) => t.cat == c).toList();
  var s = '${suyos.length} trámites';
  var primero = true;
  for (final t in suyos) {
    final mas = '${primero ? ': ' : ', '}${t.titulo}';
    if (s.length + mas.length > maxDescripcion - 1) return primero ? s : '$s…';
    s += mas;
    primero = false;
  }
  return s;
}

String _bienvenida(Entrada e) => [
  'Gracias por escribir a la *${Config.nombre}*.',
  '',
  'Soy el asistente automático. Le envío al instante los *requisitos* de cualquier trámite, el *horario* y la *ubicación*: '
      'escriba el nombre de su trámite (por ejemplo, _compraventa_, _poder_ o _testamento_) o elija una opción.',
  if (e.compartido) ...['', 'Para otros temas, una persona de la notaría le responderá por este mismo chat en horario de atención.'],
].join('\n');

const _catalogo =
    'Tenemos los requisitos de *62 trámites*.\n\n'
    'Escriba el nombre del suyo (por ejemplo: _compraventa_, _poder_ o _testamento_) o elija el tipo de trámite.';

const _sinRespuesta =
    'No tengo una respuesta automática para su mensaje. Una persona de la notaría lo leerá y le responderá por este mismo chat '
    'en horario de atención.\n\n'
    'Si busca los requisitos de un trámite, escriba su nombre (por ejemplo: _compraventa_, _poder_ o _sucesión intestada_) '
    'o escriba *menú*.';

const _sinRespuestaSoloBot =
    'No encontré una respuesta para eso. Pruebe con el nombre del trámite (por ejemplo: _compraventa_, _poder_ o '
    '_sucesión intestada_) o escriba *menú*.\n\n$_canalesPersona';

const _canalesPersona =
    'Para que le atienda una persona, escriba al WhatsApp de la notaría: https://wa.me/${Config.whatsapp} '
    'o llame al ${Config.telefonoVisible}.';

String _pie(Entrada e) => e.compartido
    ? 'Respuesta automática. Escriba *menú* para ver más opciones o *asesor* para que le atienda una persona.'
    : 'Respuesta automática. Escriba *menú* para ver más opciones.';

EstadoHorario _horarioEn(Entrada e) => Horario.estado(_horaPeru(e.ahora));

/// "Cerrado ahora: abrimos mañana a las 9:00 a. m."
String _situacion(Entrada e) {
  final h = _horarioEn(e);
  final d = h.detalle;
  return _limpio('${h.titulo}: ${d.isEmpty ? d : d[0].toLowerCase() + d.substring(1)}.');
}

String _pasarAPersona(Entrada e) {
  if (!e.compartido) return 'Este número responde de forma automática. $_canalesPersona\n\n${_situacion(e)}';
  final abierto = _horarioEn(e).abierto;
  return [
    'De acuerdo. Una persona de la notaría le atenderá por este mismo chat.',
    '',
    abierto
        ? 'En este momento la notaría está atendiendo; le responderemos apenas sea posible.'
        : '${_situacion(e)} Le responderemos cuando volvamos a atender.',
    'Si desea, vaya escribiendo su consulta.',
    '',
    'El asistente automático queda en pausa. Para volver a usarlo escriba *menú*.',
  ].join('\n');
}

String _avisoArchivo(Entrada e) {
  final que = e.tipo == TipoEntrada.audio ? 'escuchar audios' : 'revisar fotos ni documentos';
  if (!e.compartido) return 'Este número responde de forma automática y no puede $que. $_canalesPersona';
  return 'El asistente automático no puede $que. Una persona de la notaría lo verá y le responderá por este mismo chat '
      'en horario de atención.\n\n'
      'Si busca los requisitos de un trámite, escriba su nombre (por ejemplo: _compraventa_) o escriba *menú*.';
}

/// Los requisitos completos de un trámite, con el enlace para marcarlos o imprimirlos.
String _requisitos(Tramite t, Entrada e) {
  String armar(Iterable<String> req, {bool completo = true}) => [
    '*${t.titulo}*',
    t.desc,
    '',
    '*Requisitos*',
    for (final r in req) '• $r',
    if (!completo) '• … (la lista completa está en el enlace)',
    if (t.nota case final nota?) ...['', '*Importante:* $nota'],
    '',
    'Para marcar lo que ya tiene o imprimir la lista:',
    enlaceDe(t),
    '',
    'Los requisitos pueden variar según el caso; la notaría los confirma al revisar sus documentos. '
        'También puede escribir *pasos*, *costo* o *demora*.',
    '',
    _pie(e),
  ].join('\n');

  var s = armar(t.req);
  for (var n = t.req.length - 1; s.length > maxTexto && n > 0; n--) {
    s = armar(t.req.take(n), completo: false);
  }
  return _limpio(s);
}

/// Los trámites de un tipo, con su número para pedirlos.
String _categoria(Categoria c, Entrada e) {
  final suyos = tramites.where((t) => t.cat == c).toList();
  return [
    '*${c.nombre}* (${suyos.length} trámites)',
    '',
    for (final t in suyos) '${numeroDe(t)}. ${t.titulo}',
    '',
    'Escriba el *número* del trámite y le envío sus requisitos.',
    '',
    _pie(e),
  ].join('\n');
}

/// Una respuesta del asistente de la página, escrita para WhatsApp.
String _deRespuesta(Respuesta r, Entrada e) {
  final lineas = <String>[_formato(r.texto)];
  if (r.lista.isNotEmpty) {
    lineas.add('');
    for (var i = 0; i < r.lista.length; i++) {
      lineas.add('${r.numerada ? '${i + 1}.' : '•'} ${_formato(r.lista[i])}');
    }
  }

  // Cuando el asistente pregunta "¿cuál?", sus sugerencias son las opciones para elegir.
  final opciones = r.lista.isEmpty && r.texto.trimRight().endsWith('?') ? r.sugerencias : const <String>[];
  if (r.pie case final pie?) {
    lineas
      ..add('')
      ..add(_formato(pie));
  }
  if (opciones.isNotEmpty) {
    var conNumeros = false;
    lineas.add('');
    for (final s in opciones) {
      final t = tramites.where((t) => t.titulo == s).firstOrNull;
      if (t != null) conNumeros = true;
      lineas.add(t != null ? '${numeroDe(t)}. ${t.titulo}' : '• $s');
    }
    if (conNumeros) {
      lineas
        ..add('')
        ..add('Escriba el *número* del trámite y le envío sus requisitos.');
    } else if (r.pie == null) {
      lineas
        ..add('')
        ..add('Escriba, por ejemplo: _${opciones.first}_');
    }
  }

  final enlaces = <String>[];
  for (final a in r.acciones) {
    switch (a.tipo) {
      case TipoAccion.verTramite:
        if (a.tramite case final t?) enlaces.add('Requisitos de *${t.titulo}*: escriba *${numeroDe(t)}*.');
      case TipoAccion.comoLlegar:
        enlaces.add('Cómo llegar: $comoLlegarUri');
      case TipoAccion.irSeccion:
        final nombre = _seccion[a.seccion];
        if (nombre != null) enlaces.add('${a.texto}: ${Config.sitio}?ver=$nombre');
      case TipoAccion.llamar:
        if (!r.texto.contains(Config.telefonoVisible)) enlaces.add('Teléfono: ${Config.telefonoVisible}');
      case TipoAccion.whatsapp:
      case TipoAccion.imprimir:
        break; // Ya está en WhatsApp; para imprimir está el enlace del trámite.
    }
  }
  if (enlaces.isNotEmpty) {
    lineas
      ..add('')
      ..addAll(enlaces);
  }
  lineas
    ..add('')
    ..add(_pie(e));
  return _limpio(lineas.join('\n'));
}

/// Secciones de la página a las que vale la pena enviar desde WhatsApp.
const _seccion = {
  Seccion.tramites: 'tramites',
  Seccion.ubicacion: 'ubicacion',
  Seccion.nosotros: 'nosotros',
  Seccion.preguntas: 'preguntas',
};

/// Pasa el texto de la página al de WhatsApp: **negrita** → *negrita*, y "por WhatsApp" → "por este mismo chat".
String _formato(String s) => _limpio(
  s
      .replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => '*${m[1]}*')
      .replaceAllMapped(RegExp(r'por\s+WhatsApp(?! al\b)'), (m) => 'por este mismo chat')
      .replaceAll('. .', '.')
      .replaceAll('..', '.'),
);

/// Quita los espacios especiales que la página usa para que no se parta "6 p. m.".
String _limpio(String s) => s.replaceAll('\u2060', '').replaceAll('\u00A0', ' ');

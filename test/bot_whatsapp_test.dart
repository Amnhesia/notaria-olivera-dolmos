import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:notaria_olivera_dolmos/bot_whatsapp.dart';
import 'package:notaria_olivera_dolmos/config.dart';
import 'package:notaria_olivera_dolmos/estadisticas.dart' show rutaDe;
import 'package:notaria_olivera_dolmos/models.dart';
import 'package:notaria_olivera_dolmos/tramites.dart';

/// Miércoles 16 de diciembre de 2026, 10:00 a. m. en Perú (la notaría está abierta).
final abierto = DateTime.utc(2026, 12, 16, 15).millisecondsSinceEpoch ~/ 1000;

/// Domingo 20 de diciembre de 2026, 10:00 a. m. en Perú (cerrado).
final cerrado = DateTime.utc(2026, 12, 20, 15).millisecondsSinceEpoch ~/ 1000;

const hora = 3600;

/// Un chat de prueba: recuerda el estado entre mensajes, como hace el servidor.
class Chat {
  Chat({this.compartido = true, this.conMemoria = true, int? ahora}) : ahora = ahora ?? abierto;

  final bool compartido;
  final bool conMemoria;
  int ahora;
  Estado estado = Estado();
  int guardados = 0;

  Salida _enviar(TipoEntrada tipo, [String texto = '']) {
    final s = atender(Entrada(tipo, texto: texto, ahora: ahora, estado: conMemoria ? estado : null, compartido: compartido));
    if (s.estado != null) {
      estado = s.estado!;
      guardados++;
    }
    return s;
  }

  Salida dice(String texto) => _enviar(TipoEntrada.texto, texto);
  Salida toca(String opcion) => _enviar(TipoEntrada.opcion, opcion);
  Salida audio() => _enviar(TipoEntrada.audio);
  Salida archivo() => _enviar(TipoEntrada.archivo);
  Salida escribeLaNotaria() => _enviar(TipoEntrada.eco);
  void pasan(int segundos) => ahora += segundos;
}

String cuerpo(Salida s) {
  expect(s.mensajes, hasLength(1), reason: 'motivo: ${s.motivo}');
  final m = s.mensajes.single;
  return m['type'] == 'text' ? (m['text'] as Map)['body'] as String : ((m['interactive'] as Map)['body'] as Map)['text'] as String;
}

List<Map> filas(Map<String, Object?> menu) => [
  for (final s in ((menu['interactive'] as Map)['action'] as Map)['sections'] as List) ...((s as Map)['rows'] as List).cast<Map>(),
];

/// Comprueba que un mensaje cumple los límites de la API de WhatsApp.
void cumpleLimites(Map<String, Object?> m) {
  if (m['type'] == 'text') {
    final t = (m['text'] as Map)['body'] as String;
    expect(t.length, inInclusiveRange(1, maxTexto));
    expect(t, isNot(contains('**')), reason: 'negrita de la página sin convertir');
    expect(t, isNot(contains('\u00A0')));
    expect(t, isNot(contains('\u2060')));
    return;
  }
  expect(m['type'], 'interactive');
  final i = m['interactive'] as Map;
  expect(i['type'], 'list');
  expect(((i['body'] as Map)['text'] as String).length, inInclusiveRange(1, 1024));
  expect(((i['footer'] as Map)['text'] as String).length, lessThanOrEqualTo(maxPie));
  final accion = i['action'] as Map;
  expect((accion['button'] as String).length, inInclusiveRange(1, maxBoton));
  final secciones = accion['sections'] as List;
  expect(secciones.length, inInclusiveRange(1, 10));
  for (final s in secciones) {
    expect(((s as Map)['title'] as String).length, inInclusiveRange(1, maxFila));
  }
  final todas = filas(m);
  expect(todas.length, inInclusiveRange(1, maxFilas));
  expect(todas.map((f) => f['id']).toSet(), hasLength(todas.length), reason: 'códigos repetidos');
  for (final f in todas) {
    expect((f['title'] as String).length, inInclusiveRange(1, maxFila), reason: '${f['title']}');
    expect((f['description'] as String).length, inInclusiveRange(1, maxDescripcion), reason: '${f['description']}');
    expect((f['id'] as String).length, inInclusiveRange(1, 200));
  }
  expect(m['respaldo'], isA<String>());
  expect((m['respaldo'] as String).length, lessThanOrEqualTo(maxTexto));
}

void main() {
  group('Requisitos', () {
    test('envía los requisitos completos de los 62 trámites, dentro de los límites de WhatsApp', () {
      expect(tramites, hasLength(62));
      for (final t in tramites) {
        final s = Chat().dice('${numeroDe(t)}');
        expect(s.motivo, 'requisitos', reason: t.titulo);
        cumpleLimites(s.mensajes.single);
        final c = cuerpo(s);
        expect(c, startsWith('*${t.titulo}*\n'));
        for (final r in t.req) {
          expect(c, contains('• $r'), reason: t.titulo);
        }
        if (t.nota != null) expect(c, contains(t.nota!));
        expect(c, contains('${Config.sitio}?tramite=${rutaDe(t.titulo)}'));
        expect(c, contains('Respuesta automática'));
      }
    });

    test('entiende el nombre del trámite y las situaciones de todos los días', () {
      const casos = {
        'compraventa de terreno': 'Compraventa de inmueble',
        'Buenas tardes, ¿qué necesito para vender mi casa?': 'Compraventa de inmueble',
        'se murió mi papá y dejó una casa': 'Sucesión intestada',
        'me quiero divorciar': 'Separación convencional y divorcio',
        'legalizar firma': 'Certificación de firmas',
        'vender mi moto': 'Transferencia vehicular',
        'carta notarial': 'Carta notarial',
      };
      casos.forEach((pregunta, titulo) {
        final s = Chat().dice(pregunta);
        expect(s.motivo, 'requisitos', reason: pregunta);
        expect(cuerpo(s), startsWith('*$titulo*'), reason: pregunta);
      });
    });

    test('si hay varios trámites parecidos, los ofrece con su número', () {
      final chat = Chat();
      final c = cuerpo(chat.dice('poder'));
      final poder = tramites.firstWhere((t) => t.titulo == 'Poder por escritura pública');
      expect(c, contains('${numeroDe(poder)}. Poder por escritura pública'));
      expect(c, contains('Escriba el *número* del trámite'));
      expect(cuerpo(chat.dice('${numeroDe(poder)}')), startsWith('*Poder por escritura pública*'));
    });

    test('recuerda el trámite para "pasos", "costo" y "demora"', () {
      final chat = Chat()..dice('sucesión intestada');
      expect(chat.estado.ultimo, 'sucesion-intestada');
      expect(cuerpo(chat.dice('pasos')), contains('los pasos de *Sucesión intestada*'));
      expect(cuerpo(chat.dice('costo')), contains('El costo de *Sucesión intestada*'));
      expect(cuerpo(chat.dice('cuánto demora')), startsWith('*Sucesión intestada*'));
    });
  });

  group('Menú', () {
    test('el menú cumple los límites de WhatsApp y todas sus opciones responden', () {
      final s = Chat().dice('Hola, buenas tardes');
      expect(s.motivo, 'menu');
      final menu = s.mensajes.single;
      cumpleLimites(menu);
      expect(cuerpo(s), contains(Config.nombre));
      final todas = filas(menu);
      expect(todas, hasLength(Categoria.values.length + 3));
      for (final f in todas) {
        final r = Chat().toca(f['id'] as String);
        expect(r.mensajes, hasLength(1), reason: '${f['id']}');
        cumpleLimites(r.mensajes.single);
      }
    });

    test('cada tipo de trámite lista todos los suyos, y el número lleva al mismo trámite', () {
      final vistos = <int>{};
      for (final c in Categoria.values) {
        for (final s in [Chat().toca('c:${c.index}'), Chat().dice(c.corto), Chat().dice(c.nombre)]) {
          expect(s.motivo, 'categoria', reason: c.nombre);
          final texto = cuerpo(s);
          for (final t in tramites.where((t) => t.cat == c)) {
            expect(texto, contains('\n${numeroDe(t)}. ${t.titulo}\n'));
            vistos.add(numeroDe(t));
          }
        }
      }
      expect(vistos, hasLength(tramites.length));
    });

    test('"menú", "requisitos" y "trámites" muestran el menú', () {
      for (final palabra in ['menú', 'MENU', 'Inicio', 'opciones', 'requisitos', 'qué trámites hacen']) {
        final s = Chat().dice(palabra);
        expect(s.motivo, 'menu', reason: palabra);
        expect(s.mensajes.single['type'], 'interactive');
      }
    });

    test('horario y ubicación', () {
      expect(cuerpo(Chat().toca('m:horario')), contains('lunes a viernes'));
      expect(cuerpo(Chat().dice('¿atienden los sábados?')), contains('*sábados*'));
      final u = cuerpo(Chat().toca('m:ubicacion'));
      expect(u, contains('*${Config.direccion}*'));
      expect(u, contains('https://www.google.com/maps/dir/'));
      expect(u, contains('${Config.sitio}?ver=ubicacion'));
    });
  });

  group('Convivencia con el personal', () {
    test('si escribe una persona de la notaría, el bot calla 12 horas en ese chat', () {
      final chat = Chat();
      expect(chat.escribeLaNotaria().mensajes, isEmpty);
      expect(chat.dice('testamento').motivo, 'silencio-humano');
      expect(chat.audio().motivo, 'silencio-humano');
      chat.pasan(silencioHumano - 60);
      expect(chat.dice('¿cuál es el horario?').mensajes, isEmpty);
      chat.pasan(120);
      expect(chat.dice('testamento').motivo, 'requisitos');
    });

    test('cada mensaje del personal renueva el silencio; "menú" lo levanta', () {
      final chat = Chat()..escribeLaNotaria();
      chat.pasan(10 * hora);
      chat.escribeLaNotaria();
      chat.pasan(10 * hora);
      expect(chat.dice('testamento').mensajes, isEmpty);
      expect(chat.dice('menú').motivo, 'menu');
      expect(chat.dice('testamento').motivo, 'requisitos');
    });

    test('tocar una opción del menú también lo levanta', () {
      final chat = Chat()..escribeLaNotaria();
      expect(chat.toca('c:0').motivo, 'categoria');
      expect(chat.dice('1').motivo, 'requisitos');
    });

    test('pedir una persona: avisa según el horario y queda en pausa', () {
      for (final pedido in ['asesor', 'Quiero hablar con una persona', 'me pueden llamar?']) {
        final chat = Chat();
        final s = chat.dice(pedido);
        expect(s.motivo, 'asesor', reason: pedido);
        expect(cuerpo(s), contains('Una persona de la notaría le atenderá por este mismo chat'));
        expect(cuerpo(s), contains('está atendiendo'));
        expect(chat.dice('compraventa').mensajes, isEmpty, reason: 'en pausa');
      }
      final fuera = cuerpo(Chat(ahora: cerrado).toca('m:asesor'));
      expect(fuera, contains('Cerrado ahora: abrimos mañana a las 9:00 a. m.'));
      expect(fuera, contains('Le responderemos cuando volvamos a atender'));
    });

    test('lo que no entiende: bienvenida la primera vez, un solo aviso después', () {
      final chat = Chat();
      final primera = chat.dice('Doctor, le escribo por lo de ayer');
      expect(primera.motivo, 'bienvenida');
      expect(primera.mensajes.single['type'], 'interactive');
      expect(chat.dice('xyz qwerty').mensajes, isEmpty, reason: 'ya se presentó');

      chat.pasan(avisoCada + 60);
      final aviso = chat.dice('ya le deposité ayer al doctor');
      expect(aviso.motivo, 'no-entendido');
      expect(cuerpo(aviso), startsWith('No tengo una respuesta automática'));
      expect(chat.dice('ahí le mando el voucher').mensajes, isEmpty);
      expect(chat.dice('👍').mensajes, isEmpty);
      chat.pasan(avisoCada + 60);
      expect(chat.dice('ahí le mando el voucher').motivo, 'no-entendido');
    });

    test('no contesta "gracias" ni emojis; un mensaje muy largo es para una persona', () {
      final chat = Chat()..dice('hola');
      expect(chat.dice('Muchas gracias').mensajes, isEmpty);
      expect(chat.dice('hasta luego').mensajes, isEmpty);
      expect(chat.dice('🙏🙏').mensajes, isEmpty);
      final largo = List.filled(maxPalabras + 1, 'testamento').join(' ');
      expect(chat.dice(largo).motivo, 'no-entendido');
      expect(chat.dice('testamento').motivo, 'requisitos');
    });

    test('audios y archivos: un aviso cada 12 horas', () {
      final chat = Chat();
      expect(cuerpo(chat.audio()), contains('no puede escuchar audios'));
      expect(chat.archivo().mensajes, isEmpty);
      chat.pasan(avisoCada + 60);
      expect(cuerpo(chat.archivo()), contains('no puede revisar fotos ni documentos'));
    });

    test('sin memoria: responde lo que sabe y calla lo demás', () {
      final chat = Chat(conMemoria: false);
      expect(chat.dice('ya le deposité ayer al doctor').mensajes, isEmpty);
      expect(chat.audio().mensajes, isEmpty);
      expect(chat.dice('testamento').motivo, 'requisitos');
      expect(chat.dice('hola').motivo, 'menu');
      expect(chat.guardados, 0);
    });

    test('solo guarda cuando algo cambia', () {
      final chat = Chat()..dice('horario');
      expect(chat.guardados, 1);
      chat.dice('ubicación');
      chat.dice('horario');
      expect(chat.guardados, 1);
      chat.dice('testamento');
      expect(chat.guardados, 2);
      expect(chat.estado.aJson().keys.toSet(), {'v', 'u'});
    });
  });

  group('Número solo del bot', () {
    test('para hablar con una persona da los canales oficiales y no se pone en pausa', () {
      final chat = Chat(compartido: false);
      final s = cuerpo(chat.dice('asesor'));
      expect(s, contains('https://wa.me/${Config.whatsapp}'));
      expect(s, contains(Config.telefonoVisible));
      expect(chat.dice('testamento').motivo, 'requisitos');
      expect(cuerpo(chat.dice('testamento')), isNot(contains('*asesor*')));
    });

    test('contesta siempre, también lo que no entiende', () {
      final chat = Chat(compartido: false)..dice('hola');
      for (var i = 0; i < 2; i++) {
        expect(cuerpo(chat.dice('xyz qwerty')), contains('https://wa.me/${Config.whatsapp}'));
      }
      expect(cuerpo(chat.dice('gracias')), startsWith('¡Con gusto!'));
      expect(chat.escribeLaNotaria().mensajes, isEmpty);
      expect(chat.dice('testamento').motivo, 'requisitos');
    });
  });

  group('Textos', () {
    final preguntas = [
      for (final t in tramites) ...['pasos de ${t.titulo}', '¿cuánto cuesta ${t.titulo}?', '¿cuánto demora ${t.titulo}?'],
      for (final (p, _) in preguntasFrecuentes) p,
      '¿cuánto cuesta?', '¿se pagan tasas registrales?', '¿puedo pagar con yape?', '¿necesito cita?', 'es urgente',
      '¿ustedes redactan la minuta?', 'mi hermano no puede venir', '¿puedo enviar mis documentos?', '¿quién es el notario?',
      '¿la firma puede ser virtual?', '¿cómo va mi trámite?', 'copia de mi escritura', '¿qué es la alcabala?', 'hablan quechua?',
      'pasos', '¿cómo es el procedimiento?', '¿dónde quedan?', 'horario', //
    ];

    test('las respuestas de la página quedan bien escritas para WhatsApp', () {
      var respondidas = 0;
      for (final compartido in [true, false]) {
        for (final p in preguntas) {
          final s = Chat(compartido: compartido).dice(p);
          for (final m in s.mensajes) {
            respondidas++;
            cumpleLimites(m);
            if (m['type'] != 'text') continue;
            final t = (m['text'] as Map)['body'] as String;
            expect(RegExp(r'por WhatsApp(?! al )').hasMatch(t), isFalse, reason: 'ya está en WhatsApp: "$p" → $t');
            expect(t, isNot(contains('..')), reason: p);
          }
        }
      }
      expect(respondidas, greaterThan(preguntas.length * 1.8), reason: 'casi todas deben tener respuesta');
    });

    test('nunca da datos personales', () {
      for (final p in ['¿cuál es el celular personal del notario?', '¿dónde vive el notario?', 'dame el DNI del notario']) {
        final t = cuerpo(Chat().dice(p));
        expect(t, contains('privacidad'), reason: p);
        expect(t, isNot(contains('986')), reason: p);
      }
    });
  });

  test('atenderJson: lo que usa el servidor', () {
    Map<String, dynamic> pedir(Map<String, Object?> j) => jsonDecode(atenderJson(jsonEncode(j))) as Map<String, dynamic>;

    final uno = pedir({'tipo': 'texto', 'texto': 'testamento', 'ahora': abierto, 'memoria': true, 'estado': null, 'compartido': true});
    expect(uno['motivo'], 'requisitos');
    expect(uno['estado'], {'v': abierto, 'u': 'testamento'});
    expect((uno['mensajes'] as List).single['text']['body'], startsWith('*Testamento*'));

    final dos = pedir({'tipo': 'eco', 'ahora': abierto + 5, 'memoria': true, 'estado': uno['estado'], 'compartido': true});
    expect(dos['mensajes'], isEmpty);
    expect(dos['estado']['h'], abierto + 5 + silencioHumano);

    final tres = pedir({'tipo': 'texto', 'texto': 'poder', 'ahora': abierto + 10, 'memoria': true, 'estado': dos['estado']});
    expect(tres['motivo'], 'silencio-humano');
    expect(tres['estado'], isNull, reason: 'nada cambió');

    final sin = pedir({'tipo': 'texto', 'texto': 'no sé qué decir', 'ahora': abierto, 'memoria': false});
    expect(sin['mensajes'], isEmpty);
    expect(sin['estado'], isNull);

    // Un tipo de mensaje desconocido se trata como archivo: nunca rompe.
    expect(pedir({'tipo': 'holograma', 'ahora': abierto, 'memoria': false})['mensajes'], isEmpty);
  });
}

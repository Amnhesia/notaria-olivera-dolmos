import 'package:flutter_test/flutter_test.dart';
import 'package:notaria_olivera_dolmos/config.dart';
import 'package:notaria_olivera_dolmos/glosario.dart';
import 'package:notaria_olivera_dolmos/marcas.dart';
import 'package:notaria_olivera_dolmos/situaciones.dart';
import 'package:notaria_olivera_dolmos/tramites.dart';

void main() {
  final compraventa = tramites.firstWhere((t) => t.titulo == 'Compraventa de inmueble');

  group('explicación de términos', () {
    setUp(() => explicacionesVisibles = true);
    tearDown(() => explicacionesVisibles = Config.explicacionesPublicadas);
    List<String> nombres(String texto) => [for (final t in terminosEn(texto)) t.nombre];

    test('apagadas, ningún requisito muestra ayuda', () {
      explicacionesVisibles = false;
      expect(terminosEn('Minuta firmada por las partes y autorizada por abogado'), isEmpty);
    });

    test('reconoce los términos dentro de un requisito, con o sin tildes', () {
      expect(nombres('Minuta firmada por las partes y autorizada por abogado'), contains('Minuta'));
      expect(nombres('CRI del inmueble expedido por SUNARP'), contains('CRI (Certificado Registral Inmobiliario)'));
      expect(nombres('Declaración jurada de autoavalúo (HR y PU) del año'), contains('Formatos HR y PU'));
    });

    test('las siglas cortas solo cuentan como palabra completa', () {
      expect(nombres('Escritura pública'), isNot(contains('CRI (Certificado Registral Inmobiliario)')));
      expect(nombres('Descripción del bien'), isNot(contains('CRI (Certificado Registral Inmobiliario)')));
    });

    test('un requisito sin términos no muestra ayuda', () {
      expect(terminosEn('DNI original y vigente del solicitante'), isEmpty);
      expect(terminosEn(''), isEmpty);
    });

    test('todos los términos se usan en algún requisito y no se repiten', () {
      final usados = <String>{};
      for (final t in tramites) {
        for (final r in t.req) {
          usados.addAll(nombres(r));
        }
      }
      for (final t in glosario) {
        expect(usados, contains(t.nombre), reason: 'ningún requisito menciona "${t.nombre}"');
        expect(t.que.trim(), isNotEmpty);
      }
      expect({for (final t in glosario) t.nombre}.length, glosario.length);
    });

    test('las explicaciones no contienen datos personales ni teléfonos', () {
      for (final t in glosario) {
        final texto = '${t.que} ${t.donde ?? ''}';
        expect(RegExp(r'\d{6,}').hasMatch(texto), isFalse, reason: t.nombre);
        expect(texto.contains('@'), isFalse, reason: t.nombre);
      }
    });
  });

  group('búsqueda por situación', () {
    test('cada situación lleva a trámites que existen', () {
      final titulos = {for (final t in tramites) t.titulo};
      for (final s in situaciones) {
        expect(s.titulos, isNotEmpty, reason: s.texto);
        for (final titulo in s.titulos) {
          expect(titulos, contains(titulo), reason: '${s.texto} → $titulo');
        }
        expect(s.opciones.length, s.titulos.length, reason: s.texto);
        expect(s.titulos.toSet().length, s.titulos.length, reason: 'repetido en ${s.texto}');
      }
    });

    test('las opciones respetan el orden indicado', () {
      for (final s in situaciones) {
        expect([for (final t in s.opciones) t.titulo], s.titulos);
      }
    });

    test('no hay situaciones repetidas', () {
      expect({for (final s in situaciones) s.texto}.length, situaciones.length);
    });
  });

  group('consulta por WhatsApp con lo que falta', () {
    test('sin marcas, el mensaje es la consulta de siempre', () {
      final m = Marcas(compraventa)..borrar();
      expect(
        mensajeConsulta(compraventa, m),
        'Hola, Notaría Jonathan Olivera Dolmos. Quisiera información sobre el trámite de: *Compraventa de inmueble*. '
        '¿Me pueden indicar requisitos y costo?',
      );
    });

    test('con marcas, separa lo que ya tiene de lo que falta', () {
      final m = Marcas(compraventa)
        ..borrar()
        ..alternar(0)
        ..alternar(2);
      final texto = mensajeConsulta(compraventa, m);
      final tengo = texto.substring(texto.indexOf('*Ya tengo (2):*'), texto.indexOf('*Me falta'));
      final falta = texto.substring(texto.indexOf('*Me falta (${compraventa.req.length - 2}):*'));
      expect(tengo, contains('1. ${compraventa.req[0]}'));
      expect(tengo, contains('3. ${compraventa.req[2]}'));
      expect(tengo, isNot(contains('2. ${compraventa.req[1]}')));
      expect(falta, contains('2. ${compraventa.req[1]}'));
      expect(falta, isNot(contains('1. ${compraventa.req[0]}')));
      expect(texto, endsWith('¿Me pueden orientar con lo que me falta y el costo?'));
      m.borrar();
    });

    test('con todo marcado, pregunta el costo y cómo continuar', () {
      final m = Marcas(compraventa)..borrar();
      for (var i = 0; i < compraventa.req.length; i++) {
        m.alternar(i);
      }
      final texto = mensajeConsulta(compraventa, m);
      expect(texto, contains('Ya tengo los ${compraventa.req.length} requisitos de la lista'));
      expect(texto, isNot(contains('Me falta')));
      m.borrar();
    });

    test('el mensaje más largo cabe en un enlace de WhatsApp', () {
      for (final t in tramites) {
        final m = Marcas(t)
          ..borrar()
          ..alternar(0);
        final largo = Uri.encodeComponent(mensajeConsulta(t, m)).length;
        expect(largo, lessThan(6000), reason: t.titulo);
        m.borrar();
      }
    });
  });
}

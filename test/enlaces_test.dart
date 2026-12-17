import 'package:flutter_test/flutter_test.dart';
import 'package:notaria_olivera_dolmos/enlaces.dart';
import 'package:notaria_olivera_dolmos/estadisticas.dart';
import 'package:notaria_olivera_dolmos/marcas.dart';
import 'package:notaria_olivera_dolmos/tramites.dart';

void main() {
  final sitio = Uri.parse('https://amnhesia.github.io/notaria-olivera-dolmos/?ref=cartel-qr&tramite=otro#/');
  final compraventa = tramites.firstWhere((t) => t.titulo == 'Compraventa de inmueble');

  group('enlaces directos', () {
    test('el enlace de un trámite es limpio y vuelve al mismo trámite', () {
      final e = enlaceTramite(compraventa, sitio);
      expect(e.toString(), 'https://amnhesia.github.io/notaria-olivera-dolmos/?tramite=compraventa-de-inmueble');
      expect(tramiteDeRuta(e.queryParameters['tramite']), same(compraventa));
    });

    test('todos los trámites se pueden abrir con su enlace', () {
      for (final t in tramites) {
        expect(tramiteDeRuta(enlaceTramite(t, sitio).queryParameters['tramite']), same(t), reason: t.titulo);
      }
    });

    test('tolera mayúsculas y tildes; un enlace desconocido no abre nada', () {
      expect(tramiteDeRuta('Compraventa de Inmueble'), same(compraventa));
      expect(tramiteDeRuta('no-existe'), isNull);
      expect(tramiteDeRuta(''), isNull);
      expect(tramiteDeRuta(null), isNull);
    });

    test('el mensaje de WhatsApp lleva la lista completa y el enlace', () {
      final e = enlaceTramite(compraventa, sitio);
      final m = mensajeRequisitos(compraventa, e);
      expect(m, startsWith('*Notaría Jonathan Olivera Dolmos*\nRequisitos para *Compraventa de inmueble*:'));
      for (var i = 0; i < compraventa.req.length; i++) {
        expect(m, contains('${i + 1}. ${compraventa.req[i]}'));
      }
      expect(m, endsWith('Ver en línea: $e'));
      final w = whatsappCompartir(m);
      expect(w.host, 'wa.me');
      expect(w.queryParameters['text'], m);
      expect(w.toString().length, lessThan(6000));
    });

    test('la referencia de llegada solo admite letras, números y guiones', () {
      expect(referenciaValida('cartel-qr'), 'cartel-qr');
      expect(referenciaValida('Cartel QR'), 'cartel-qr');
      expect(referenciaValida(''), isNull);
      expect(referenciaValida(null), isNull);
      expect(referenciaValida('x' * 40), isNull);
    });

    test('las secciones de ?ver= existen', () {
      expect(seccionesPorNombre[rutaDe('Trámites')], 1);
      expect(seccionesPorNombre['ubicacion'], 3);
    });
  });

  group('lista para marcar', () {
    test('marca, desmarca y recuerda al volver a abrir', () {
      final m = Marcas(compraventa)..borrar();
      expect(m.cuantos, 0);
      m.alternar(0);
      m.alternar(2);
      expect([m.marcado(0), m.marcado(1), m.marcado(2)], [true, false, true]);
      expect(m.cuantos, 2);

      final otraVez = Marcas(compraventa);
      expect([otraVez.marcado(0), otraVez.marcado(1), otraVez.marcado(2)], [true, false, true]);
      otraVez.alternar(0);
      expect(Marcas(compraventa).cuantos, 1);

      otraVez.borrar();
      expect(Marcas(compraventa).cuantos, 0);
    });

    test('las marcas de un trámite no afectan a otro', () {
      final otro = tramites.firstWhere((t) => t != compraventa);
      Marcas(compraventa)
        ..borrar()
        ..alternar(1);
      expect(Marcas(otro).cuantos, 0);
      Marcas(compraventa).borrar();
    });

    test('dentro de un trámite, cada requisito tiene su propia huella', () {
      for (final t in tramites) {
        expect({for (final r in t.req) huella(r)}.length, t.req.toSet().length, reason: t.titulo);
      }
    });
  });
}

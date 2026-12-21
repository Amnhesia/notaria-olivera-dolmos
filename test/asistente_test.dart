import 'package:flutter_test/flutter_test.dart';
import 'package:notaria_olivera_dolmos/asistente_logica.dart';

void main() {
  final a = Asistente();
  String? tramite(String q) => a.responder(q).tramite?.titulo;
  List<String> opciones(String q) => a.responder(q).sugerencias;

  test('saludo y agradecimiento', () {
    expect(a.responder('Hola').texto, contains('asistente virtual'));
    expect(a.responder('buenas tardes').texto, contains('asistente virtual'));
    expect(a.responder('muchas gracias').texto, contains('Con gusto'));
  });

  test('trámites por nombre o en palabras comunes', () {
    expect(tramite('requisitos para sucesión intestada'), 'Sucesión intestada');
    expect(tramite('quiero vender mi casa'), 'Compraventa de inmueble');
    expect(tramite('mi papá falleció, herencia'), 'Sucesión intestada');
    expect(tramite('carta notarial'), 'Carta notarial');
    expect(tramite('testamento'), 'Testamento');
    expect(tramite('vender mi carro'), 'Transferencia vehicular');
    expect(tramite('constituir una EIRL'), 'Constitución de E.I.R.L.');
    expect(tramite('quiero divorciarme'), 'Separación convencional y divorcio');
  });

  test('varias opciones cuando la consulta es amplia', () {
    expect(opciones('poder'), contains('Poder por escritura pública'));
    expect(opciones('viaje de menor'), containsAll(['Viaje de menor al exterior', 'Viaje de menor al interior del país']));
  });

  test('horario, ubicación, costos y contacto', () {
    expect(a.responder('¿a qué hora atienden?').texto, contains('lunes a viernes'));
    expect(a.responder('¿atienden el sábado?').texto, contains('sábados'));
    expect(a.responder('¿dónde están ubicados?').texto, contains('Jirón Tacna 104'));
    expect(a.responder('¿Cuánto cuesta?').texto, contains('costo'));
    expect(a.responder('quiero hablar con una persona').texto, contains('938 141 215'));
    expect(a.responder('¿necesito sacar cita?').texto, contains('acercarse directamente'));
    expect(a.responder('¿aceptan yape?').texto, contains('medios de pago'));
  });

  test('recuerda el último trámite para el costo', () {
    final b = Asistente();
    b.responder('testamento');
    expect(b.responder('¿y cuánto cuesta?').texto, contains('Testamento'));
  });

  test('requisitos sin indicar el trámite muestra los más consultados', () {
    expect(a.responder('Requisitos de un trámite').sugerencias, contains('Compraventa de inmueble'));
  });

  test('respuesta por defecto', () {
    expect(a.responder('xyzzy qwerty').acciones.first.tipo, TipoAccion.whatsapp);
  });

  test('tasas registrales y costos relacionados', () {
    final r = Asistente().responder('se paga las tasas registrales?');
    expect(r.texto, contains('derechos registrales'));
    expect(r.tramite, isNull);
    expect(Asistente().responder('cuanto se paga en sunarp por la transferencia vehicular').texto, contains('derechos registrales'));
    expect(Asistente().responder('¿qué incluye el costo?').lista, isNotEmpty);
    expect(Asistente().responder('q impuestos pago al vender mi casa').lista.join(), contains('Alcabala'));
    expect(Asistente().responder('cuanto es la alcabala').texto, contains('comprador'));
    expect(Asistente().responder('quien paga los gastos notariales').texto, contains('comprador'));
    expect(Asistente().responder('pago impuesto al vender mi carro?').texto, contains('impuesto vehicular'));
  });

  test('procedimiento paso a paso', () {
    final r = Asistente().responder('que procedimiento se ahce en la transferencia vehicular');
    expect(r.numerada, isTrue);
    expect(r.tramite?.titulo, 'Transferencia vehicular');
    expect(r.lista.last, contains('SUNARP'));
    expect(Asistente().responder('pasos para la sucesion intestada').lista.join(), contains('15 días hábiles'));
    expect(Asistente().responder('como se hace un testamento').tramite?.titulo, 'Testamento');

    final b = Asistente()..responder('requisitos para constituir una EIRL');
    final pasos = b.responder('¿Cuál es el procedimiento?');
    expect(pasos.numerada, isTrue);
    expect(pasos.tramite?.titulo, 'Constitución de E.I.R.L.');
    expect(b.responder('¿Cuánto demora?').texto, contains('pocos días'));

    final sinTramite = Asistente().responder('cual es el procedimiento');
    expect(sinTramite.numerada, isFalse);
    expect(sinTramite.sugerencias, contains('Pasos de Transferencia vehicular'));
    expect(Asistente().responder('Pasos de Compraventa de inmueble').numerada, isTrue);
    expect(Asistente().responder('como hago para llegar').texto, contains('Jirón Tacna 104'));
  });

  test('plazos según el trámite', () {
    expect(Asistente().responder('cuanto demora la transferencia vehicular').texto, contains('en el día'));
    expect(Asistente().responder('cuanto tarda la inscripcion en sunarp').pie, contains('Síguelo'));
  });

  test('dudas frecuentes de trámites', () {
    expect(Asistente().responder('la notaria inscribe en sunarp o tengo que ir yo?').texto, contains('presentar el título'));
    expect(Asistente().responder('mi esposa tiene que firmar?').texto, contains('ambos esposos'));
    expect(Asistente().responder('necesito abogado?').lista, isNotEmpty);
    expect(Asistente().responder('mi dni esta vencido').texto, contains('RENIEC'));
    expect(Asistente().responder('que es el parte notarial').texto, contains('parte notarial'));
    expect(Asistente().responder('que es una minuta').texto, contains('minuta'));
    expect(Asistente().responder('se puede hacer virtual?').texto, contains('presencial'));
    expect(Asistente().responder('necesito una copia literal').texto, contains('SUNARP'));
    expect(Asistente().responder('mi papá está enfermo y no puede venir').texto, contains('domicilio'));
    expect(Asistente().responder('vivo en el extranjero, como firmo?').pie, contains('consulado'));
  });

  test('flexible con errores de tipeo y frases comunes', () {
    expect(tramite('requisitos de trasferencia vehicualr'), 'Transferencia vehicular');
    expect(tramite('requicitos sucecion intestada'), 'Sucesión intestada');
    expect(tramite('traspaso de moto'), 'Transferencia vehicular');
    expect(buscarTramites('partida registral'), isEmpty);
    expect(opciones('necesito un poder para mi esposo'), contains('Poder por escritura pública'));
    final b = Asistente()..responder('carta notarial');
    expect(b.responder('y que documentos piden?').tramite?.titulo, 'Carta notarial');
  });

  test('no da información privada', () {
    for (final q in [
      'cual es el numero personal del notario',
      'donde vive el notario',
      'quien es el dueño de la casa de al lado',
      'que tramites hizo mi vecino',
      'que dice el testamento de mi abuelo',
    ]) {
      final r = Asistente().responder(q);
      expect(r.texto, anyOf(contains('privacidad'), contains('protección de datos')), reason: q);
      expect(r.tramite, isNull, reason: q);
    }
  });
}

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
    expect(a.responder('¿dónde están ubicados?').texto, contains('Bolognesi'));
    expect(a.responder('¿Cuánto cuesta?').texto, contains('costo'));
    expect(a.responder('quiero hablar con una persona').texto, contains('938 141 215'));
    expect(a.responder('¿necesito sacar cita?').texto, contains('horario de atención'));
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
}

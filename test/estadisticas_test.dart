import 'package:flutter_test/flutter_test.dart';
import 'package:notaria_olivera_dolmos/config.dart';
import 'package:notaria_olivera_dolmos/estadisticas.dart';
import 'package:notaria_olivera_dolmos/tramites.dart';

void main() {
  test('la ruta de un trámite no lleva tildes, espacios ni signos', () {
    expect(rutaDe('Compraventa de inmueble (casa o terreno)'), 'compraventa-de-inmueble-casa-o-terreno');
    expect(rutaDe('  Sucesión intestada: declaración ¿de herederos?  '), 'sucesion-intestada-declaracion-de-herederos');
    expect(rutaDe('Autorización de viaje de niños'), 'autorizacion-de-viaje-de-ninos');
  });

  test('cada trámite tiene una ruta propia', () {
    final rutas = tramites.map((t) => rutaDe(t.titulo)).toList();
    expect(rutas.every((r) => RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(r)), isTrue);
    expect(rutas.toSet().length, tramites.length);
  });

  test('los enlaces se cuentan por su tipo y sin el mensaje', () {
    expect(accionDeEnlace(whatsappUri('Hola, soy Juan Pérez, DNI 12345678')), 'clic/whatsapp');
    expect(accionDeEnlace(telefonoUri), 'clic/llamar');
    expect(accionDeEnlace(correoUri), 'clic/correo');
    expect(accionDeEnlace(comoLlegarUri), 'clic/como-llegar');
    expect(accionDeEnlace(Uri.parse('https://www.sunarp.gob.pe/consultas?x=1')), 'clic/enlace/sunarp.gob.pe');
  });
}

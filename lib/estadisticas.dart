/// Estadísticas de visitas anónimas y sin cookies (ver `web/estadisticas.js`).
///
/// Solo se cuentan vistas y clics. Nunca se envía lo que la persona escribe
/// (búsquedas o mensajes al asistente) ni datos personales.
library;

import 'estadisticas_nulo.dart' if (dart.library.js_interop) 'estadisticas_web.dart' as impl;

/// Cuenta que se abrió algo que interesa saber cuánto se consulta (p. ej. un trámite).
void contarVista(String ruta, String titulo) => impl.enviar(ruta, titulo, false);

/// Cuenta una acción: un clic en WhatsApp, imprimir, abrir el asistente, etc.
void contarAccion(String nombre, [String titulo = '']) => impl.enviar(nombre, titulo, true);

/// "Compraventa de inmueble (casa o terreno)" -> "compraventa-de-inmueble-casa-o-terreno".
String rutaDe(String texto) {
  const con = 'áàäâéèëêíìïîóòöôúùüûñ';
  const sin = 'aaaaeeeeiiiioooouuuun';
  final b = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    final i = con.indexOf(c);
    b.write(i >= 0 ? sin[i] : c);
  }
  return b.toString().replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
}

/// Nombre de la acción según a dónde lleva un enlace.
String accionDeEnlace(Uri u) {
  if (u.host == 'wa.me') return 'clic/whatsapp';
  if (u.scheme == 'tel') return 'clic/llamar';
  if (u.scheme == 'mailto') return 'clic/correo';
  if (u.host.contains('google.') && u.path.contains('/maps')) return 'clic/como-llegar';
  return 'clic/enlace/${u.host.replaceFirst('www.', '')}';
}

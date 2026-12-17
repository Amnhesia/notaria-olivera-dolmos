import 'package:web/web.dart' as web;

String? leer(String clave) {
  try {
    return web.window.localStorage.getItem(clave);
  } catch (_) {
    return null; // p. ej. navegación privada con el almacenamiento bloqueado
  }
}

void guardar(String clave, String? valor) {
  try {
    valor == null ? web.window.localStorage.removeItem(clave) : web.window.localStorage.setItem(clave, valor);
  } catch (_) {}
}

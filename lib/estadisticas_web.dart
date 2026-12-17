import 'dart:js_interop';

@JS('estadistica')
external JSAny? _estadistica(String ruta, String titulo, bool evento);

void enviar(String ruta, String titulo, bool evento) {
  try {
    _estadistica(ruta, titulo, evento);
  } catch (_) {
    // Si el script no cargó, la página sigue igual: las estadísticas nunca deben estorbar.
  }
}

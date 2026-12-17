// Puente entre el servidor del bot (JavaScript) y el "cerebro" del asistente (Dart).
//
// Al compilarlo con `dart compile js` deja disponible la función `notariaBotAtender(json)`,
// que recibe un mensaje y devuelve qué responder. Vea lib/bot_whatsapp.dart.
import 'dart:js_interop';

import 'package:notaria_olivera_dolmos/bot_whatsapp.dart';

@JS('notariaBotAtender')
external set _atender(JSFunction f);

void main() {
  _atender = ((JSString entrada) => atenderJson(entrada.toDart).toJS).toJS;
}

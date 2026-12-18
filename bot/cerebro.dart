// Puente entre el servidor del bot (JavaScript) y el "cerebro" del asistente (Dart).
//
// Al compilarlo con `dart compile js` deja disponibles tres funciones (vea lib/bot_whatsapp.dart
// y lib/bot_ia.dart):
//   notariaBotAtender(json)       qué responder a un mensaje
//   notariaBotIA()                instrucciones y forma de respuesta para la inteligencia artificial
//   notariaBotRespuestaIA(json)   el mensaje de WhatsApp con la respuesta de la IA
import 'dart:convert';
import 'dart:js_interop';

import 'package:notaria_olivera_dolmos/bot_ia.dart';
import 'package:notaria_olivera_dolmos/bot_whatsapp.dart';

@JS('notariaBotAtender')
external set _atender(JSFunction f);

@JS('notariaBotIA')
external set _ia(JSFunction f);

@JS('notariaBotRespuestaIA')
external set _respuestaIA(JSFunction f);

void main() {
  _atender = ((JSString entrada) => atenderJson(entrada.toDart).toJS).toJS;
  _ia = (() => jsonEncode({'instrucciones': instruccionesIA, 'esquema': esquemaIA}).toJS).toJS;
  _respuestaIA = ((JSString entrada) => respuestaIAJson(entrada.toDart).toJS).toJS;
}

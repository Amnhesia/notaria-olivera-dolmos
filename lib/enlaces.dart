/// Enlaces directos para compartir: a un trámite (`?tramite=compraventa-de-inmueble`)
/// o a una sección (`?ver=tramites`). Con `?ref=cartel-qr` se cuenta de dónde llegó la visita.
library;

import 'enlaces_nulo.dart' if (dart.library.js_interop) 'enlaces_web.dart' as impl;
import 'estadisticas.dart' show rutaDe;
import 'models.dart';
import 'tramites.dart';

/// Secciones a las que se puede llegar con `?ver=...` (el número es su posición en el menú).
const seccionesPorNombre = {'tramites': 1, 'horario': 2, 'ubicacion': 3, 'nosotros': 4, 'preguntas': 5};

/// La dirección de la página sin parámetros: "https://…/notaria-olivera-dolmos/".
Uri direccionSitio([Uri? actual]) {
  final u = actual ?? Uri.base;
  return Uri(scheme: u.scheme, host: u.host, port: u.hasPort ? u.port : null, path: u.path);
}

/// Enlace que abre directamente los requisitos de [t].
Uri enlaceTramite(Tramite t, [Uri? actual]) => direccionSitio(actual).replace(queryParameters: {'tramite': rutaDe(t.titulo)});

/// El trámite al que apunta `?tramite=...`, si existe.
Tramite? tramiteDeRuta(String? ruta) {
  final r = rutaDe(ruta ?? '');
  if (r.isEmpty) return null;
  for (final t in tramites) {
    if (rutaDe(t.titulo) == r) return t;
  }
  return null;
}

/// Texto para enviar los requisitos por WhatsApp: la lista completa y el enlace.
String mensajeRequisitos(Tramite t, Uri enlace) {
  final b = StringBuffer()
    ..writeln('*Notaría Jonathan Olivera Dolmos*')
    ..writeln('Requisitos para *${t.titulo}*:')
    ..writeln();
  for (var i = 0; i < t.req.length; i++) {
    b.writeln('${i + 1}. ${t.req[i]}');
  }
  b
    ..writeln()
    ..writeln(
      '${t.nota != null ? '${t.nota} ' : ''}'
      'La documentación será evaluada por la Notaría; según su caso podrían requerirse datos o documentos adicionales.',
    )
    ..writeln()
    ..write('Ver en línea: $enlace');
  return b.toString();
}

/// Enlace de WhatsApp que deja elegir a quién enviar [mensaje].
Uri whatsappCompartir(String mensaje) => Uri.parse('https://wa.me/?text=${Uri.encodeComponent(mensaje)}');

/// Solo letras, números y guiones, para contar de dónde llegó una visita (`?ref=cartel-qr`).
String? referenciaValida(String? ref) {
  final r = rutaDe(ref ?? '');
  return r.isEmpty || r.length > 24 ? null : r;
}

/// Cambia parámetros de la barra de direcciones sin recargar la página (`null` quita el parámetro).
void fijarParametros(Map<String, String?> cambios) => impl.fijarParametros(cambios);

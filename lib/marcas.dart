/// Lista para marcar los requisitos que la persona ya tiene.
///
/// Las marcas se guardan solo en el navegador de la persona (no se envían a ningún lado).
/// Se guardan por el texto del requisito, así siguen valiendo aunque cambie el orden.
library;

import 'estadisticas.dart' show rutaDe;
import 'marcas_nulo.dart' if (dart.library.js_interop) 'marcas_web.dart' as impl;
import 'models.dart';

/// Huella corta y estable de un texto (igual en cualquier navegador).
String huella(String texto) {
  var h = 5381;
  for (final c in texto.trim().toLowerCase().codeUnits) {
    h = (h * 31 + c) & 0x3FFFFFFF;
  }
  return h.toRadixString(36);
}

class Marcas {
  Marcas(this.tramite) {
    final guardado = impl.leer(_clave);
    if (guardado != null && guardado.isNotEmpty) {
      final vigentes = {for (final r in tramite.req) huella(r)};
      _hechos.addAll(guardado.split(',').where(vigentes.contains));
    }
  }

  final Tramite tramite;
  final _hechos = <String>{};

  String get _clave => 'requisitos:${rutaDe(tramite.titulo)}';

  bool marcado(int i) => _hechos.contains(huella(tramite.req[i]));

  /// Cuántos requisitos están marcados.
  int get cuantos => _hechos.length;

  void alternar(int i) {
    final h = huella(tramite.req[i]);
    if (!_hechos.remove(h)) _hechos.add(h);
    _guardar();
  }

  void borrar() {
    _hechos.clear();
    _guardar();
  }

  void _guardar() => impl.guardar(_clave, _hechos.isEmpty ? null : _hechos.join(','));
}

/// Mensaje de consulta para la notaría. Si la persona marcó requisitos, detalla cuáles ya tiene
/// y cuáles le faltan, para que el personal sepa de inmediato en qué orientarla.
String mensajeConsulta(Tramite t, Marcas marcas) {
  final inicio = 'Hola, Notaría Jonathan Olivera Dolmos. Quisiera información sobre el trámite de: *${t.titulo}*.';
  if (marcas.cuantos == 0) return '$inicio ¿Me pueden indicar requisitos y costo?';
  final tengo = <String>[], falta = <String>[];
  for (var i = 0; i < t.req.length; i++) {
    (marcas.marcado(i) ? tengo : falta).add('${i + 1}. ${t.req[i]}');
  }
  if (falta.isEmpty) {
    return '$inicio\n\nYa tengo los ${tengo.length} requisitos de la lista. ¿Me pueden indicar el costo y cómo continuar?';
  }
  return '$inicio\n\n*Ya tengo (${tengo.length}):*\n${tengo.join('\n')}\n\n*Me falta (${falta.length}):*\n${falta.join('\n')}'
      '\n\n¿Me pueden orientar con lo que me falta y el costo?';
}

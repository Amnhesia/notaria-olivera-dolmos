import 'package:web/web.dart' as web;

void fijarParametros(Map<String, String?> cambios) {
  try {
    final u = Uri.parse(web.window.location.href);
    final q = Map<String, String>.from(u.queryParameters);
    cambios.forEach((k, v) => v == null ? q.remove(k) : q[k] = v);
    final n = Uri(
      scheme: u.scheme,
      host: u.host,
      port: u.hasPort ? u.port : null,
      path: u.path,
      queryParameters: q.isEmpty ? null : q,
      fragment: u.hasFragment ? u.fragment : null,
    );
    if (n.toString() != u.toString()) web.window.history.replaceState(web.window.history.state, '', n.toString());
  } catch (_) {
    // La barra de direcciones es un detalle: si falla, la página sigue igual.
  }
}

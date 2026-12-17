import 'package:url_launcher/url_launcher.dart';

import 'estadisticas.dart';

/// Abre un enlace en otra pestaña o aplicación. [accion] cambia el nombre con que se cuenta el clic.
Future<void> abrir(Uri uri, {String? accion}) {
  contarAccion(accion ?? accionDeEnlace(uri));
  return launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
}

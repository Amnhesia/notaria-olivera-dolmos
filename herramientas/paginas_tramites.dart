// Crea una página sencilla por trámite, para que Google y otros buscadores puedan leer los requisitos
// (la página principal se dibuja con Flutter y su texto no es legible para ellos).
//
//   dart run herramientas/paginas_tramites.dart build/web
//
// Se ejecuta sola al publicar (.github/workflows/deploy.yml), después de compilar. Los textos salen de
// lib/tramites.dart y lib/config.dart: no hay que editar nada aquí cuando cambia un requisito.
// Crea tramites/index.html, tramites/<trámite>.html y sitemap.xml, y agrega los datos del negocio y la
// lista de trámites a index.html.
import 'dart:convert';
import 'dart:io';

import 'package:notaria_olivera_dolmos/config.dart';
import 'package:notaria_olivera_dolmos/estadisticas.dart' show rutaDe;
import 'package:notaria_olivera_dolmos/models.dart';
import 'package:notaria_olivera_dolmos/tramites.dart';

const _e = HtmlEscape();
String _t(String s) => _e.convert(s);

void main(List<String> args) {
  final raiz = args.isEmpty ? 'build/web' : args.first;
  final carpeta = Directory('$raiz/tramites')..createSync(recursive: true);

  // Cabecera (logo y greca) y estilos: los mismos de la página de privacidad.
  final modelo = File('$raiz/privacidad.html').readAsStringSync();
  final estilo = _entre(modelo, '<style>', '</style>');
  final cabecera = '<header>${_entre(modelo, '<header>', '</header>')}</header>'.replaceFirst('href="./"', 'href="../"');

  final rutas = <String>{};
  for (final t in tramites) {
    final ruta = rutaDe(t.titulo);
    if (!rutas.add(ruta)) throw StateError('Dos trámites con la misma dirección: $ruta');
    File('${carpeta.path}/$ruta.html').writeAsStringSync(_paginaTramite(t, estilo, cabecera));
  }
  File('${carpeta.path}/index.html').writeAsStringSync(_paginaLista(estilo, cabecera));

  File('$raiz/sitemap.xml').writeAsStringSync(
    '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
    '${['', 'tramites/', for (final r in rutas) 'tramites/$r.html', 'privacidad.html'].map((r) => '  <url><loc>${Config.sitio}$r</loc></url>').join('\n')}\n'
    '</urlset>\n',
  );

  final inicio = File('$raiz/index.html');
  var html = inicio.readAsStringSync();
  if (!html.contains('</head>') || !html.contains('</noscript>')) throw StateError('index.html cambió: revise paginas_tramites.dart');
  html = html.replaceFirst('</head>', '  ${_datos(_negocio)}\n</head>');
  html = html.replaceFirst(
    '</noscript>',
    '<br>${tramites.map((t) => '<a href="tramites/${rutaDe(t.titulo)}.html">${_t(t.titulo)}</a>').join('<br>')}</noscript>',
  );
  inicio.writeAsStringSync(html);

  stdout.writeln('${rutas.length} páginas de trámites creadas en ${carpeta.path}');
}

String _entre(String s, String a, String b) {
  final i = s.indexOf(a), f = s.indexOf(b, i + a.length);
  if (i < 0 || f < 0) throw StateError('No se encontró "$a" en privacidad.html');
  return s.substring(i + a.length, f);
}

String _datos(Object o) => '<script type="application/ld+json">${jsonEncode(o).replaceAll('<', r'\u003c')}</script>';

String _hora(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

/// Datos del negocio como los entiende Google (schema.org).
Map<String, Object> get _negocio {
  const dias = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  final pin = Config.consultaMapa.split(',').map(double.tryParse).toList();
  return {
    '@context': 'https://schema.org',
    '@type': 'Notary',
    '@id': '${Config.sitio}#notaria',
    'name': Config.nombre,
    'url': Config.sitio,
    'image': '${Config.sitio}compartir.jpg',
    'telephone': Config.telefono,
    'email': Config.correo,
    'address': {
      '@type': 'PostalAddress',
      'streetAddress': Config.direccion,
      'addressLocality': 'Sicuani',
      'addressRegion': 'Cusco',
      'addressCountry': 'PE',
    },
    if (pin.length == 2 && !pin.contains(null)) 'geo': {'@type': 'GeoCoordinates', 'latitude': pin[0]!, 'longitude': pin[1]!},
    'openingHoursSpecification': [
      for (var d = 1; d <= 7; d++)
        for (final (abre, cierra) in Horario.tramos(d))
          {'@type': 'OpeningHoursSpecification', 'dayOfWeek': dias[d - 1], 'opens': _hora(abre), 'closes': _hora(cierra)},
    ],
  };
}

String _tramos(int dia) => Horario.tramos(dia).map((r) => '${Horario.hora12(r.$1)} a ${Horario.hora12(r.$2)}').join(' y ');

String _pagina({
  required String titulo,
  required String descripcion,
  required String ruta,
  required String estilo,
  required String cabecera,
  required String cuerpo,
  List<Object> datos = const [],
}) =>
    '''
<!DOCTYPE html>
<html lang="es-PE"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_t(titulo)}</title>
<meta name="description" content="${_t(descripcion)}">
<meta name="theme-color" content="#382E25">
<link rel="canonical" href="${Config.sitio}tramites/$ruta">
<meta property="og:type" content="article">
<meta property="og:locale" content="es_PE">
<meta property="og:site_name" content="${_t(Config.nombre)}">
<meta property="og:title" content="${_t(titulo)}">
<meta property="og:description" content="${_t(descripcion)}">
<meta property="og:url" content="${Config.sitio}tramites/$ruta">
<meta property="og:image" content="${Config.sitio}compartir.jpg">
<link rel="icon" href="../favicon.svg" type="image/svg+xml">
<style>
${[
      for (final (n, p) in [('Light', 300), ('Regular', 400), ('Medium', 500), ('SemiBold', 600)]) '@font-face{font-family:Inter;font-weight:$p;font-display:swap;src:url(../assets/assets/letras/Inter-$n.woff2) format("woff2")}',
    ].join('\n')}
$estilo
  .ruta { font-size: 14px; color: #6B5D50; margin-bottom: 26px; }
  .desc { font-size: 18px; color: #6B5D50; margin-top: 16px; }
  ol { margin-top: 18px; padding: 0; list-style: none; counter-reset: r; }
  ol li { counter-increment: r; position: relative; padding: 14px 0 14px 46px; margin: 0; border-bottom: 1px solid #E5D6BE; }
  ol li::before { content: counter(r); position: absolute; left: 0; top: 13px; width: 28px; height: 28px; border: 1px solid #DC9146; border-radius: 50%; text-align: center; line-height: 26px; font-size: 13px; font-weight: 600; color: #A9682A; }
  .botones { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 30px; }
  .boton { display: inline-block; padding: 15px 24px; border-radius: 3px; font-weight: 600; text-decoration: none; background: #4B7343; color: #FFFCF6; border: 1px solid #4B7343; }
  .boton.borde { background: none; color: #382E25; border-color: #C9B696; }
  .aviso { font-size: 14px; color: #6B5D50; margin-top: 18px; }
</style>
${datos.map(_datos).join('\n')}
</head>
<body>
$cabecera
<main>
$cuerpo
</main>
<footer><a href="../">Página principal</a><span>·</span><a href="./">Trámites</a><span>·</span>${_t(Config.direccion)}, Sicuani<span>·</span>WhatsApp ${Config.whatsappVisible}<span>·</span><a href="../privacidad.html">Privacidad</a></footer>
<script src="../estadisticas.js?v=2" data-codigo="notariajhonathanolivera" data-ruta="pagina/${ruta.isEmpty ? 'tramites' : ruta.replaceAll('.html', '')}" defer></script>
</body></html>
''';

String _paginaTramite(Tramite t, String estilo, String cabecera) {
  final ruta = '${rutaDe(t.titulo)}.html';
  final otros = tramites.where((o) => o.cat == t.cat && o != t).toList();
  final mensaje = 'Hola, ${Config.nombre}. Quisiera información sobre: ${t.titulo}.';
  return _pagina(
    titulo: '${t.titulo}: requisitos | Notaría en Sicuani, Cusco',
    descripcion: '${t.desc} Requisitos en la ${Config.nombre}, ${Config.direccion}, Sicuani.',
    ruta: ruta,
    estilo: estilo,
    cabecera: cabecera,
    datos: [
      {
        '@context': 'https://schema.org',
        '@type': 'BreadcrumbList',
        'itemListElement': [
          {'@type': 'ListItem', 'position': 1, 'name': 'Inicio', 'item': Config.sitio},
          {'@type': 'ListItem', 'position': 2, 'name': 'Trámites', 'item': '${Config.sitio}tramites/'},
          {'@type': 'ListItem', 'position': 3, 'name': t.titulo, 'item': '${Config.sitio}tramites/$ruta'},
        ],
      },
    ],
    cuerpo:
        '''
  <p class="ruta"><a href="../">Inicio</a> › <a href="./">Trámites</a> › ${_t(t.cat.nombre)}</p>
  <div class="et">${_t(t.cat.nombre)}</div>
  <h1>${_t(t.titulo)}</h1>
  <p class="desc">${_t(t.desc)}</p>
  <h2>Requisitos</h2>
  <ol>
${t.req.map((r) => '    <li>${_t(r)}</li>').join('\n')}
  </ol>
${t.nota == null ? '' : '  <p class="resumen">${_t(t.nota!)}</p>\n'}  <p class="aviso">La documentación será evaluada por la Notaría; según su caso podrían requerirse datos o documentos adicionales.</p>
  <div class="botones">
    <a class="boton" href="${_t(whatsappUri(mensaje).toString())}">Consultar por WhatsApp</a>
    <a class="boton borde" href="../?tramite=${rutaDe(t.titulo)}">Marcar lo que ya tengo o imprimir</a>
  </div>
$_visitenos
${otros.isEmpty ? '' : '  <h2>Otros trámites: ${_t(t.cat.nombre)}</h2>\n${_enlaces(otros)}'}''',
  );
}

String get _visitenos =>
    '''
  <h2>Dónde y cuándo</h2>
  <p><b>${_t(Config.direccion)}</b>, ${_t(Config.ciudad)}. ${_t(Config.referencia)}. <a href="${_t(comoLlegarUri.toString())}">Cómo llegar</a></p>
  <p>Lunes a viernes: ${_tramos(DateTime.monday)}. Sábados: ${_tramos(DateTime.saturday)}. Domingos y feriados: cerrado.</p>
  <p>WhatsApp <a href="https://wa.me/${Config.whatsapp}">${Config.whatsappVisible}</a> · Teléfono <a href="tel:${Config.telefono}">${Config.telefonoVisible}</a></p>''';

String _enlaces(Iterable<Tramite> lista) =>
    '  <ul>\n${lista.map((t) => '    <li><a href="${rutaDe(t.titulo)}.html">${_t(t.titulo)}</a></li>').join('\n')}\n  </ul>';

String _paginaLista(String estilo, String cabecera) => _pagina(
  titulo: 'Trámites notariales y requisitos en Sicuani | ${Config.nombre}',
  descripcion:
      'Requisitos de ${tramites.length} trámites notariales en Sicuani: escrituras, poderes, testamentos, sucesiones, empresas, certificaciones y vehículos.',
  ruta: '',
  estilo: estilo,
  cabecera: cabecera,
  cuerpo:
      '''
  <p class="ruta"><a href="../">Inicio</a> › Trámites</p>
  <div class="et">${_t(Config.nombre)}</div>
  <h1>Trámites y requisitos</h1>
  <p class="desc">Elija su trámite para ver qué documentos debe traer.</p>
${[for (final c in Categoria.values)
        if (tramites.any((t) => t.cat == c)) '  <h2>${_t(c.nombre)}</h2>\n${_enlaces(tramites.where((t) => t.cat == c))}'].join('\n')}
$_visitenos''',
);

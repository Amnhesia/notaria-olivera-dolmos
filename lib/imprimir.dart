import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'config.dart';
import 'estadisticas.dart';
import 'models.dart';

/// Abre una hoja lista para imprimir (o guardar en PDF) con los requisitos de un trámite.
void imprimirTramite(Tramite t) {
  contarAccion('imprimir/${rutaDe(t.titulo)}', t.titulo);
  final html = _hoja(t);
  final blob = web.Blob([html.toJS].toJS, web.BlobPropertyBag(type: 'text/html;charset=utf-8'));
  final url = web.URL.createObjectURL(blob);
  final ventana = web.window.open(url, '_blank');
  if (ventana == null) _imprimirEnMarco(html);
  Future.delayed(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}

/// Si el navegador bloquea la ventana nueva, se imprime desde un marco oculto en la misma página.
void _imprimirEnMarco(String html) {
  final marco = web.HTMLIFrameElement()
    ..style.position = 'fixed'
    ..style.right = '0'
    ..style.bottom = '0'
    ..style.width = '0'
    ..style.height = '0'
    ..style.border = '0'
    ..srcdoc = html.toJS;
  web.document.body?.append(marco);
  Future.delayed(const Duration(minutes: 2), () => marco.remove());
}

String _e(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _hoja(Tramite t) {
  final base = web.document.baseURI;
  final logo = Uri.parse(base).resolve('assets/assets/svg/logo_oscuro.svg').toString();
  final hoy = DateTime.now();
  final fecha = '${hoy.day.toString().padLeft(2, '0')}/${hoy.month.toString().padLeft(2, '0')}/${hoy.year}';
  final requisitos = [for (final r in t.req) '<li><span class="caja"></span><span>${_e(r)}</span></li>'].join();
  final nota = t.nota == null ? '' : '${_e(t.nota!)} ';
  return '''<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Requisitos: ${_e(t.titulo)} · Notaría Jonathan Olivera Dolmos</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<style>
  @page { size: A4; margin: 14mm 16mm; }
  * { box-sizing: border-box; }
  body { margin: 0; font-family: Inter, "Helvetica Neue", Arial, sans-serif; color: #382E25; background: #EFE0C7; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  .hoja { max-width: 800px; margin: 24px auto; background: #FFFCF6; padding: 40px 48px; box-shadow: 0 10px 40px rgba(0,0,0,.12); }
  header { display: flex; align-items: center; justify-content: space-between; gap: 24px; padding-bottom: 18px; border-bottom: 2px solid #DC9146; }
  header img { height: 58px; }
  header .datos { text-align: right; font-size: 12px; line-height: 1.6; color: #6B5D50; }
  header .datos b { color: #382E25; font-weight: 600; }
  .cat { margin-top: 30px; font-size: 11px; letter-spacing: .28em; font-weight: 600; color: #A9682A; text-transform: uppercase; }
  h1 { margin: 8px 0 10px; font-size: 30px; font-weight: 700; letter-spacing: -.02em; line-height: 1.15; }
  .desc { font-size: 14.5px; line-height: 1.65; color: #6B5D50; margin: 0 0 24px; }
  h2 { display: flex; align-items: center; gap: 14px; font-size: 11px; letter-spacing: .28em; font-weight: 600; color: #A9682A; margin: 0 0 6px; }
  h2::after { content: ""; flex: 1; height: 1px; background: #E5D6BE; }
  ol { list-style: none; counter-reset: r; margin: 0; padding: 0; }
  li { counter-increment: r; display: flex; gap: 14px; align-items: flex-start; padding: 11px 0; border-bottom: 1px solid #E5D6BE; font-size: 14.5px; line-height: 1.55; break-inside: avoid; }
  li:last-child { border-bottom: 0; }
  li::before { content: counter(r, decimal-leading-zero); min-width: 26px; font-weight: 600; color: #A9682A; }
  .caja { order: 2; flex: none; width: 15px; height: 15px; margin-top: 3px; border: 1.5px solid #A9682A; border-radius: 2px; }
  li span:last-child { order: 1; flex: 1; }
  .nota { margin-top: 20px; padding: 12px 16px; background: #F8F2E8; border-left: 3px solid #DC9146; font-size: 13px; line-height: 1.6; color: #6B5D50; break-inside: avoid; }
  .nota b { color: #382E25; }
  footer { margin-top: 28px; padding-top: 14px; border-top: 1px solid #E5D6BE; display: flex; justify-content: space-between; gap: 16px; font-size: 11.5px; color: #6B5D50; line-height: 1.5; }
  .barra { position: sticky; top: 0; display: flex; justify-content: center; gap: 10px; padding: 12px; background: #382E25; }
  .barra button { font: 600 14px Inter, "Helvetica Neue", Arial, sans-serif; padding: 11px 22px; border-radius: 3px; border: 1px solid #DC9146; cursor: pointer; }
  .barra .imp { background: #DC9146; color: #382E25; }
  .barra .cer { background: transparent; color: #EFE0C7; }
  @media print { body { background: #fff; } .barra { display: none; } .hoja { margin: 0; padding: 0; box-shadow: none; max-width: none; background: #fff; } }
  @media (max-width: 600px) { .hoja { margin: 0; padding: 24px 20px; } header { flex-direction: column; align-items: flex-start; } header .datos { text-align: left; } h1 { font-size: 24px; } }
</style></head>
<body>
<div class="barra"><button class="imp" onclick="window.print()">Imprimir o guardar en PDF</button><button class="cer" onclick="window.close()">Cerrar</button></div>
<div class="hoja">
  <header>
    <img src="$logo" alt="Notaría Jonathan Olivera Dolmos">
    <div class="datos">
      <b>${_e(Config.direccion)}</b> · ${_e(Config.ciudad)} · ${_e(Config.referencia.split(',').first)}<br>
      WhatsApp <b>${_e(Config.whatsappVisible)}</b> · Teléfono ${_e(Config.telefonoVisible)}<br>
      Lun. a vie. 9:00 a. m. – 1:00 p. m. y 2:30 – 6:00 p. m. · Sáb. 9:00 a. m. – 1:00 p. m.
    </div>
  </header>
  <div class="cat">${_e(t.cat.nombre)}</div>
  <h1>${_e(t.titulo)}</h1>
  <p class="desc">${_e(t.desc)}</p>
  <h2>REQUISITOS</h2>
  <ol>$requisitos</ol>
  <div class="nota"><b>Importante.</b> ${nota}La documentación será evaluada por la Notaría; según su caso podrían requerirse datos o documentos adicionales. Si tiene dudas, escríbanos por WhatsApp al ${_e(Config.whatsappVisible)}.</div>
  <footer><span>Notaría Jonathan Olivera Dolmos · Sicuani - Canchis - Cusco</span><span>Impreso el $fecha</span></footer>
</div>
<script>
  window.addEventListener('load', function () {
    var listo = document.fonts && document.fonts.ready ? document.fonts.ready : Promise.resolve();
    listo.then(function () { setTimeout(function () { window.print(); }, 350); });
  });
</script>
</body></html>''';
}

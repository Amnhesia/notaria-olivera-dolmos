#!/usr/bin/env python3
"""Genera el cartel con el código QR de la notaría (A4, para imprimir y pegar en el local).

Uso:
  python3 herramientas/cartel_qr.py [DIRECCIÓN]

Crea web/cartel-qr.html (se puede abrir e imprimir desde cualquier navegador) y, si
encuentra Chrome o Chromium, también web/cartel-qr.pdf.

DIRECCIÓN es a dónde lleva el código. Por defecto, la lista de trámites de la página,
con ?ref=cartel-qr para que las estadísticas cuenten cuánta gente llega por el cartel.
Si la página se muda a un dominio propio, vuelva a generar el cartel con la nueva dirección
(el código viejo seguirá funcionando mientras GitHub redirija la dirección anterior).

Requisitos: Python 3 con segno (pip install segno).
"""
import html
import os
import shutil
import subprocess
import sys

import segno

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SITIO = 'https://amnhesia.github.io/notaria-olivera-dolmos/'
DESTINO = SITIO + '?ver=tramites&ref=cartel-qr'

# Datos que se muestran en el cartel (los mismos de lib/config.dart).
DIRECCION = 'Jirón Bolognesi 136, Sicuani'
WHATSAPP = '938 141 215'
TELEFONO = '922 547 273'

CAFE, COBRE, COBRE_TEXTO, CREMA, PAPEL, LINEA = '#382E25', '#DC9146', '#A9682A', '#EFE0C7', '#FFFCF6', '#E5D6BE'


def svg(nombre):
    """El contenido de un SVG de la marca, para incrustarlo en la hoja."""
    with open(os.path.join(RAIZ, 'assets', 'svg', nombre), encoding='utf-8') as f:
        t = f.read()
    return t[t.index('<svg'):]


def codigo_qr(destino):
    """El código como SVG: módulos café sobre blanco, con el isotipo al centro.

    Usa la corrección de errores más alta (H, hasta 30 % dañado), así el isotipo
    del centro no impide leerlo.
    """
    qr = segno.make(destino, error='h', micro=False)
    m = [list(fila) for fila in qr.matrix]
    n, borde = len(m), 4
    lado = n + 2 * borde
    hueco = (n * 0.24) // 2 * 2 + (n % 2)  # ancho del recuadro central, centrado en la cuadrícula
    ini = (n - hueco) / 2
    rects = []
    for y in range(n):
        x = 0
        while x < n:
            if m[y][x]:
                x0 = x
                while x < n and m[y][x]:
                    x += 1
                rects.append(f'M{x0 + borde} {y + borde}h{x - x0}v1h-{x - x0}z')
            else:
                x += 1
    iso = svg('isotipo.svg').replace('<svg ', f'<svg x="{borde + ini + hueco * 0.16:.2f}" y="{borde + ini + hueco * 0.1:.2f}" '
                                               f'width="{hueco * 0.68:.2f}" height="{hueco * 0.8:.2f}" preserveAspectRatio="xMidYMid meet" ', 1)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {lado} {lado}" shape-rendering="crispEdges">'
            f'<rect width="{lado}" height="{lado}" fill="#fff"/>'
            f'<path fill="{CAFE}" d="{"".join(rects)}"/>'
            f'<rect x="{borde + ini:.2f}" y="{borde + ini:.2f}" width="{hueco}" height="{hueco}" fill="#fff"/>'
            f'<g shape-rendering="geometricPrecision">{iso}</g></svg>')


def hoja(destino):
    visible = html.escape(destino.split('?')[0].replace('https://', '').rstrip('/'))
    greca = svg('greca.svg').replace('<svg ', '<svg preserveAspectRatio="xMinYMid slice" ', 1)
    import base64
    greca_uri = 'data:image/svg+xml;base64,' + base64.b64encode(greca.encode()).decode()
    return f'''<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Cartel con código QR · Notaría Jonathan Olivera Dolmos</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Epilogue:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<style>
  @page {{ size: A4; margin: 0; }}
  * {{ box-sizing: border-box; margin: 0; }}
  html {{ background: #d9cbb4; }}
  body {{ font-family: Epilogue, "Helvetica Neue", Arial, sans-serif; color: {CAFE}; -webkit-print-color-adjust: exact; print-color-adjust: exact; }}
  .hoja {{ width: 210mm; height: 297mm; margin: 0 auto; background: {PAPEL}; display: flex; flex-direction: column; overflow: hidden; position: relative; }}
  .greca {{ height: 4.2mm; background: url("{greca_uri}") left center / auto 4.2mm repeat-x; }}
  header {{ background: {CAFE}; padding: 12mm 0 9mm; display: flex; flex-direction: column; align-items: center; gap: 8mm; }}
  header .logo svg {{ height: 25mm; width: auto; display: block; }}
  header .greca {{ width: 100%; opacity: .85; }}
  main {{ flex: 1; display: flex; flex-direction: column; align-items: center; padding: 11mm 20mm 0; text-align: center; }}
  .et {{ font-size: 10.5pt; font-weight: 600; letter-spacing: .34em; color: {COBRE_TEXTO}; padding-left: .34em; }}
  h1 {{ margin-top: 4.5mm; font-size: 29pt; font-weight: 300; line-height: 1.16; letter-spacing: -.012em; max-width: 160mm; }}
  h1 b {{ font-weight: 600; color: {COBRE_TEXTO}; }}
  .arco {{ margin-top: 9mm; position: relative; width: 96mm; }}
  .arco::before {{ content: ""; position: absolute; inset: 3.5mm -3.5mm -3.5mm 3.5mm; border: .35mm solid {COBRE}; border-radius: 48mm 48mm 0 0; }}
  .arco .dentro {{ position: relative; background: {CAFE}; border-radius: 48mm 48mm 0 0; padding: 18mm 10mm 10mm; }}
  .arco .apunte {{ color: {CREMA}; font-size: 9.5pt; font-weight: 600; letter-spacing: .3em; padding-left: .3em; margin-bottom: 5mm; }}
  .arco .qr {{ background: #fff; padding: 1.5mm; }}
  .arco .qr svg {{ display: block; width: 100%; height: auto; }}
  .pasos {{ margin-top: 10mm; display: flex; gap: 7mm; width: 100%; justify-content: center; }}
  .paso {{ flex: 1; max-width: 52mm; display: flex; flex-direction: column; align-items: center; gap: 2.6mm; font-size: 11.5pt; line-height: 1.4; }}
  .paso i {{ font-style: normal; width: 9mm; height: 9mm; border-radius: 50%; border: .4mm solid {COBRE}; color: {COBRE_TEXTO}; font-weight: 600; font-size: 12pt;
            display: flex; align-items: center; justify-content: center; padding-top: .5mm; }}
  footer {{ padding: 0 20mm 8mm; text-align: center; }}
  footer .linea {{ height: .3mm; background: {LINEA}; margin-bottom: 6mm; }}
  footer .web {{ font-size: 10pt; color: #6B5D50; }}
  footer .web b {{ color: {CAFE}; font-weight: 600; }}
  footer .datos {{ margin-top: 2.4mm; font-size: 10.5pt; font-weight: 500; }}
  footer .datos span {{ color: {COBRE}; padding: 0 2.2mm; }}
  .pie {{ opacity: .9; }}
  @media screen {{ .hoja {{ margin: 24px auto; box-shadow: 0 10px 40px rgba(0,0,0,.18); }} }}
</style></head>
<body><div class="hoja">
  <header><div class="logo">{svg('logo_claro.svg')}</div><div class="greca"></div></header>
  <main>
    <div class="et">REQUISITOS EN SU CELULAR</div>
    <h1>Revise los <b>requisitos de su trámite</b> antes de venir</h1>
    <div class="arco"><div class="dentro"><div class="apunte">ESCANEE EL CÓDIGO</div><div class="qr">{codigo_qr(destino)}</div></div></div>
    <div class="pasos">
      <div class="paso"><i>1</i>Abra la cámara de su celular</div>
      <div class="paso"><i>2</i>Apunte a este código</div>
      <div class="paso"><i>3</i>Toque el enlace y elija su trámite</div>
    </div>
  </main>
  <footer>
    <div class="linea"></div>
    <div class="web">También puede entrar en <b>{visible}</b></div>
    <div class="datos">{html.escape(DIRECCION)}<span>·</span>WhatsApp {WHATSAPP}<span>·</span>Teléfono {TELEFONO}</div>
  </footer>
  <div class="greca pie"></div>
</div></body></html>
'''


def main():
    destino = sys.argv[1] if len(sys.argv) > 1 else DESTINO
    salida_html = os.path.join(RAIZ, 'web', 'cartel-qr.html')
    salida_pdf = os.path.join(RAIZ, 'web', 'cartel-qr.pdf')
    with open(salida_html, 'w', encoding='utf-8') as f:
        f.write(hoja(destino))
    print('El código lleva a:', destino)
    print('Hoja:', salida_html)
    chrome = os.environ.get('CHROME') or next((c for c in ('chromium', 'chromium-browser', 'google-chrome', 'chrome') if shutil.which(c)), None)
    if not chrome:
        print('No se encontró Chrome: abra la hoja en su navegador e imprímala o guárdela como PDF (A4, sin márgenes).')
        return
    subprocess.run([chrome, '--headless', '--no-sandbox', '--disable-gpu', '--no-pdf-header-footer', '--virtual-time-budget=8000',
                    f'--print-to-pdf={salida_pdf}', 'file://' + salida_html], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print('PDF:', salida_pdf)


if __name__ == '__main__':
    main()

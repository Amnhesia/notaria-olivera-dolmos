#!/usr/bin/env node
// Revisión automática del sitio publicado.
//
// Comprueba que los archivos importantes respondan, que la página arranque en un
// navegador sin errores y que un enlace directo a un trámite abra sus requisitos.
// La ejecuta GitHub cada día (.github/workflows/revision.yml); también se puede
// ejecutar a mano:
//
//   node herramientas/revisar_sitio.mjs
//
// Variables opcionales:
//   SITIO          dirección a revisar (por defecto, la publicada)
//   INTENTOS       veces que repite si algo falla, por si es un corte pasajero (3)
//   ESPERA         segundos entre intentos (45)
//   INFORME        archivo donde deja el informe en Markdown
//   NAVEGADOR      ruta de Chrome/Chromium, si no se usa el instalado
//   SIN_NAVEGADOR  con 1, revisa solo los archivos
//   SIMULAR_FALLO  con 1, añade una comprobación que falla (para probar el aviso)

import { appendFileSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const cargar = createRequire(import.meta.url);

const SITIO = (process.env.SITIO || 'https://amnhesia.github.io/notaria-olivera-dolmos/').replace(/\/*$/, '/');
const INTENTOS = Number(process.env.INTENTOS || 3);
const ESPERA = Number(process.env.ESPERA || 45);
const SIMULAR = process.env.SIMULAR_FALLO === '1';

/** Archivos que deben existir: ruta, tipo esperado, tamaño mínimo en bytes y nombre para el informe. */
const ARCHIVOS = [
  ['', 'text/html', 2_000, 'Página principal'],
  ['flutter_bootstrap.js', 'javascript', 2_000, 'Arranque de la aplicación'],
  ['main.dart.js', 'javascript', 500_000, 'Aplicación'],
  ['fondo_video.js', 'javascript', 1_000, 'Videos de fondo (programa)'],
  ['estadisticas.js', 'javascript', 500, 'Estadísticas de visitas'],
  ['videos/sicuani.mp4', 'video/mp4', 3_000_000, 'Video de la plaza de Sicuani'],
  ['videos/sicuani-movil.mp4', 'video/mp4', 1_000_000, 'Video de Sicuani para celular'],
  ['videos/cusco.mp4', 'video/mp4', 500_000, 'Video de Cusco'],
  ['videos/sicuani.jpg', 'image/jpeg', 10_000, 'Imagen inicial del video de Sicuani'],
  ['videos/cusco.jpg', 'image/jpeg', 10_000, 'Imagen inicial del video de Cusco'],
  ['compartir.jpg', 'image/jpeg', 30_000, 'Imagen al compartir el enlace'],
  ['cartel-qr.pdf', 'application/pdf', 20_000, 'Cartel con código QR'],
  ['tramites/', 'text/html', 5_000, 'Lista de trámites para buscadores'],
  ['tramites/compraventa-de-inmueble.html', 'text/html', 5_000, 'Página de un trámite para buscadores'],
  ['sitemap.xml', 'xml', 3_000, 'Mapa del sitio para buscadores'],
  ['privacidad.html', 'text/html', 5_000, 'Política de privacidad'],
  ['favicon.png', 'image/png', 200, 'Ícono de la pestaña'],
  ['manifest.json', 'json', 50, 'Datos de instalación'],
];

/** Textos que debe traer la página principal. */
const TEXTOS = ['Notaría Jonathan Olivera Dolmos', 'og:image', 'flutter_bootstrap.js', 'estadisticas.js'];

const TRAMITE = 'compraventa-de-inmueble';
const esperar = (ms) => new Promise((r) => setTimeout(r, ms));

async function pedir(url, opciones = {}) {
  const control = new AbortController();
  const reloj = setTimeout(() => control.abort(), 30_000);
  try {
    return await fetch(url, { redirect: 'follow', cache: 'no-store', signal: control.signal, ...opciones });
  } finally {
    clearTimeout(reloj);
  }
}

async function revisarArchivos(anotar) {
  const lista = SIMULAR ? [...ARCHIVOS, ['prueba-del-aviso.txt', 'text/plain', 1, 'Prueba del aviso (fallo simulado)']] : ARCHIVOS;
  for (const [ruta, tipo, minimo, nombre] of lista) {
    const url = SITIO + ruta;
    try {
      // Los videos no se descargan: basta con saber que están y cuánto pesan.
      const pesado = ruta.endsWith('.mp4');
      const r = await pedir(url, { method: pesado ? 'HEAD' : 'GET' });
      if (!r.ok) {
        anotar(false, nombre, `no responde (código ${r.status})`, url);
        continue;
      }
      const recibido = r.headers.get('content-type') || '';
      if (!recibido.includes(tipo)) {
        anotar(false, nombre, `llegó con un tipo inesperado (${recibido || 'sin tipo'})`, url);
        continue;
      }
      let texto = '';
      let bytes;
      if (pesado) {
        bytes = Number(r.headers.get('content-length') || 0);
      } else {
        const datos = Buffer.from(await r.arrayBuffer());
        bytes = datos.length;
        if (ruta === '') texto = datos.toString('utf8');
      }
      if (bytes < minimo) {
        anotar(false, nombre, `está incompleto (${bytes} bytes; se esperaban al menos ${minimo})`, url);
        continue;
      }
      const falta = ruta === '' ? TEXTOS.filter((t) => !texto.includes(t)) : [];
      if (falta.length) {
        anotar(false, nombre, `no contiene: ${falta.join(', ')}`, url);
        continue;
      }
      anotar(true, nombre);
    } catch (e) {
      anotar(false, nombre, `no se pudo descargar (${e.name === 'AbortError' ? 'tardó más de 30 segundos' : e.message})`, url);
    }
  }
}

async function abrirNavegador() {
  let chromium;
  for (const paquete of ['playwright-core', 'playwright']) {
    try {
      ({ chromium } = cargar(paquete));
      break;
    } catch {
      // se prueba el siguiente
    }
  }
  if (!chromium) throw new Error('falta instalar playwright-core (npm install --no-save playwright-core)');
  const args = ['--autoplay-policy=no-user-gesture-required'];
  if (process.env.NAVEGADOR) return chromium.launch({ executablePath: process.env.NAVEGADOR, args });
  try {
    return await chromium.launch({ channel: 'chrome', args });
  } catch {
    return chromium.launch({ args });
  }
}

async function revisarNavegador(anotar) {
  let navegador;
  try {
    navegador = await abrirNavegador();
  } catch (e) {
    anotar(false, 'Navegador de prueba', `no se pudo abrir (${e.message.split('\n')[0]})`);
    return;
  }
  try {
    const pagina = await navegador.newPage({ viewport: { width: 1280, height: 800 } });
    const errores = [];
    const rotos = [];
    pagina.on('pageerror', (e) => errores.push(e.message.split('\n')[0]));
    pagina.on('response', (r) => {
      if (r.url().startsWith(SITIO) && r.status() >= 400) rotos.push(`${r.status()} ${r.url().slice(SITIO.length) || '/'}`);
    });
    const listo = () => pagina.waitForFunction(() => !document.getElementById('carga'), null, { timeout: 90_000 });

    // 1. La página arranca.
    await pagina.goto(SITIO, { waitUntil: 'domcontentloaded', timeout: 60_000 });
    try {
      await listo();
      anotar(true, 'La página arranca en el navegador');
    } catch {
      anotar(false, 'La página arranca en el navegador', 'se quedó en la pantalla de carga más de 90 segundos', SITIO);
      return;
    }

    // 2. El video de fondo se reproduce.
    const video = await pagina
      .waitForFunction(() => [...document.querySelectorAll('video')].some((v) => v.readyState >= 2 && !v.error), null, { timeout: 45_000 })
      .then(() => true, () => false);
    anotar(video, 'El video de fondo se reproduce', video ? '' : 'el video principal no llegó a mostrarse en 45 segundos', SITIO);

    // 3. Un enlace directo abre los requisitos del trámite y al cerrarlos la dirección queda limpia.
    const enlace = `${SITIO}?tramite=${TRAMITE}`;
    await pagina.goto(enlace, { waitUntil: 'domcontentloaded', timeout: 60_000 });
    await listo();
    const abierto = await pagina
      .waitForFunction((t) => new URLSearchParams(location.search).get('tramite') === t && !document.getElementById('carga'), TRAMITE, {
        timeout: 20_000,
      })
      .then(() => true, () => false);
    await esperar(3_000);
    const sigue = new URL(pagina.url()).searchParams.get('tramite') === TRAMITE;
    await pagina.keyboard.press('Escape');
    const cerrado = await pagina
      .waitForFunction(() => !new URLSearchParams(location.search).has('tramite'), null, { timeout: 15_000 })
      .then(() => true, () => false);
    const bien = abierto && sigue && cerrado;
    anotar(
      bien,
      'El enlace directo abre los requisitos de un trámite',
      bien ? '' : !abierto || !sigue ? 'no se abrió la ventana de requisitos' : 'la ventana de requisitos no se cerró',
      enlace,
    );

    anotar(errores.length === 0, 'Sin errores de programa', errores.length ? [...new Set(errores)].slice(0, 3).join(' · ') : '');
    anotar(rotos.length === 0, 'Sin archivos rotos al cargar', rotos.length ? [...new Set(rotos)].slice(0, 5).join(' · ') : '');
  } catch (e) {
    anotar(false, 'Prueba en el navegador', `se interrumpió (${e.message.split('\n')[0]})`);
  } finally {
    await navegador.close();
  }
}

async function revisar() {
  const resultados = [];
  const anotar = (bien, nombre, detalle = '', url = '') => resultados.push({ bien, nombre, detalle, url });
  await revisarArchivos(anotar);
  if (process.env.SIN_NAVEGADOR !== '1') await revisarNavegador(anotar);
  return resultados;
}

function informe(resultados, intento) {
  const fallos = resultados.filter((r) => !r.bien);
  const fecha = new Intl.DateTimeFormat('es-PE', { dateStyle: 'full', timeStyle: 'short', timeZone: 'America/Lima' }).format(new Date());
  const lineas = [];
  if (fallos.length) {
    lineas.push(SIMULAR ? '**Esto es una prueba del aviso: el sitio funciona con normalidad.**' : '**La revisión automática encontró un problema en el sitio web.**', '');
    lineas.push(`- Sitio: ${SITIO}`, `- Revisado: ${fecha} (hora de Perú), tras ${intento} ${intento === 1 ? 'intento' : 'intentos'}`);
    if (process.env.GITHUB_RUN_ID) {
      lineas.push(`- Detalle técnico: ${process.env.GITHUB_SERVER_URL}/${process.env.GITHUB_REPOSITORY}/actions/runs/${process.env.GITHUB_RUN_ID}`);
    }
    lineas.push('', '### Qué falló', '');
    for (const f of fallos) lineas.push(`- **${f.nombre}:** ${f.detalle}${f.url ? ` — ${f.url}` : ''}`);
    lineas.push('', '### Qué hacer', '');
    lineas.push('1. Abra el sitio en su celular o computadora y vea si carga con normalidad.');
    lineas.push('2. Si carga bien, puede ser un corte pasajero: la revisión de mañana cerrará este aviso sola.');
    lineas.push('3. Si no carga o algo se ve mal, avise a quien mantiene el sitio y muéstrele este aviso.');
    lineas.push('', `<details><summary>Lo que sí funcionó (${resultados.length - fallos.length})</summary>`, '');
    for (const r of resultados.filter((x) => x.bien)) lineas.push(`- ${r.nombre}`);
    lineas.push('', '</details>');
  } else {
    lineas.push(`**El sitio funciona con normalidad.** ${resultados.length} comprobaciones correctas.`, '', `- Sitio: ${SITIO}`, `- Revisado: ${fecha} (hora de Perú)`);
  }
  return lineas.join('\n') + '\n';
}

let resultados = [];
let intento = 0;
for (intento = 1; intento <= INTENTOS; intento++) {
  resultados = await revisar();
  const fallos = resultados.filter((r) => !r.bien);
  console.log(`\nIntento ${intento} de ${INTENTOS} — ${SITIO}`);
  for (const r of resultados) console.log(`  ${r.bien ? '✓' : '✗'} ${r.nombre}${r.detalle ? `: ${r.detalle}` : ''}`);
  // Un fallo simulado no se arregla esperando: no tiene sentido repetir.
  if (!fallos.length || intento === INTENTOS || fallos.every((f) => f.url.endsWith('prueba-del-aviso.txt'))) break;
  console.log(`  Se vuelve a intentar en ${ESPERA} segundos…`);
  await esperar(ESPERA * 1000);
}

const texto = informe(resultados, intento);
if (process.env.INFORME) writeFileSync(process.env.INFORME, texto);
if (process.env.GITHUB_STEP_SUMMARY) appendFileSync(process.env.GITHUB_STEP_SUMMARY, texto);
const mal = resultados.filter((r) => !r.bien).length;
console.log(mal ? `\nRESULTADO: ${mal} ${mal === 1 ? 'problema' : 'problemas'}.` : '\nRESULTADO: todo bien.');
process.exit(mal ? 1 : 0);

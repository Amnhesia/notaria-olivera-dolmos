// Estadísticas de visitas anónimas y sin cookies, con GoatCounter (https://www.goatcounter.com).
//
// Qué se cuenta: la visita a la página, qué trámite se abre y en qué botones se hace clic
// (WhatsApp, llamar, cómo llegar, imprimir, asistente). Nada más.
// Qué NO se envía: lo que la persona escribe (búsquedas, mensajes al asistente), ni nombres,
// ni ningún dato personal. No se guardan cookies ni se identifica a nadie.
//
// Se activa poniendo el código del sitio de GoatCounter en index.html:
//   <script src="estadisticas.js" data-codigo="minotaria" defer></script>
// Con data-codigo vacío no se envía nada.
//
// Para que no se cuenten las visitas del personal: abrir una vez la página con ?nocontar al
// final de la dirección (en cada navegador). Con ?contar se vuelven a contar.
(function () {
  'use strict';
  var yo = document.currentScript;
  var codigo = ((yo && yo.dataset.codigo) || '').trim();
  var CLAVE = 'sinEstadisticas';

  function aviso(texto) {
    var d = document.createElement('div');
    d.textContent = texto;
    d.style.cssText = 'position:fixed;left:50%;bottom:28px;transform:translateX(-50%);z-index:99999;max-width:86vw;' +
      'background:#382E25;color:#EFE0C7;border:1px solid #DC9146;padding:12px 18px;font:14px/1.4 Helvetica,Arial,sans-serif;' +
      'box-shadow:0 8px 30px rgba(0,0,0,.35);text-align:center';
    document.body.appendChild(d);
    setTimeout(function () { d.remove(); }, 6000);
  }

  try {
    var q = location.search;
    if (/[?&]nocontar\b/.test(q)) {
      localStorage.setItem(CLAVE, '1');
      aviso('Listo: las visitas desde este navegador ya no se cuentan en las estadísticas.');
    } else if (/[?&]contar\b/.test(q)) {
      localStorage.removeItem(CLAVE);
      aviso('Listo: las visitas desde este navegador se vuelven a contar.');
    }
  } catch (e) {}

  function excluido() {
    try { return localStorage.getItem(CLAVE) === '1'; } catch (e) { return false; }
  }
  function local() {
    var h = location.hostname;
    return location.protocol === 'file:' || /^(localhost$|127\.|10\.|192\.168\.|\[::1\])/.test(h) || /\.local$/.test(h);
  }
  function robot() {
    var w = window, d = document;
    return !!(w.callPhantom || w._phantom || w.phantom || w.__nightmare || d.__selenium_unwrapped ||
      d.__webdriver_evaluate || d.__driver_evaluate || navigator.webdriver);
  }

  // ruta: "/" o "tramite/compraventa" (vista) o "clic/whatsapp" (acción, con evento = true).
  window.estadistica = function (ruta, titulo, evento) {
    if (!codigo || !ruta || local() || robot() || excluido()) return false;
    var datos = {
      p: ruta,
      t: titulo || '',
      r: evento ? '' : document.referrer,
      e: evento ? 'true' : '',
      s: screen.width, // ancho de pantalla: solo para saber si es celular o computadora
      rnd: Math.random().toString(36).slice(2, 7)
    };
    var partes = [];
    for (var k in datos) if (datos[k] !== '') partes.push(k + '=' + encodeURIComponent(datos[k]));
    var url = 'https://' + codigo + '.goatcounter.com/count?' + partes.join('&');
    try {
      if (navigator.sendBeacon && navigator.sendBeacon(url)) return true;
    } catch (e) {}
    new Image().src = url;
    return true;
  };

  // La visita se cuenta al cargar, aunque la persona se vaya antes de que termine de abrir.
  // Las páginas sueltas de cada trámite indican su propia ruta con data-ruta.
  var propia = (yo && yo.dataset.ruta) || '';
  window.estadistica(propia || '/', propia ? document.title : 'Inicio', false);
})();

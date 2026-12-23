// Videos decorativos de fondo: un archivo propio del sitio (web/videos/, lo más rápido)
// o, si no hay archivo, el reproductor oficial de YouTube. Sin controles, sin sonido y
// en bucle, con recorte tipo "cover", velo de color de la marca y bordes difuminados.
// Si el video no carga, la página se ve igual que sin él; con "reducir movimiento" o
// ahorro de datos se muestra solo la imagen fija (poster), si la hay.
(function () {
  'use strict';

  var CSS =
    '.vf{position:relative;width:100%;height:100%;overflow:hidden;pointer-events:none}' +
    '.vf *{pointer-events:none}' +
    '.vf-marco{position:absolute;inset:0;overflow:hidden}' +
    '.vf-capa{position:absolute;left:0;top:0;opacity:0;transition:opacity .9s ease}' +
    '.vf-capa.on{opacity:1;transition-duration:1.1s}' +
    '.vf-lienzo{position:absolute;left:0;top:0;transform-origin:0 0}' +
    '.vf-lienzo iframe{position:absolute;inset:0;width:100%;height:100%;border:0}' +
    '.vf-capa video,.vf-capa img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;display:block}' +
    '.vf-velo{position:absolute;inset:0}' +
    '.vf-credito{position:absolute;font:500 10px/1.6 "Helvetica Neue",Helvetica,Arial,sans-serif;' +
    'letter-spacing:.22em;text-transform:uppercase;white-space:pre;opacity:0;transition:opacity 1.4s ease}' +
    '.vf.on .vf-credito{opacity:1}' +
    '.vf-credito.lado{right:18px;top:50%;writing-mode:vertical-rl;transform:translateY(-50%) rotate(180deg)}' +
    '.vf-credito.abajo{left:0;right:0;bottom:18px;text-align:center}';

  var estilo = false;
  function ponerEstilo() {
    if (estilo) return;
    estilo = true;
    var s = document.createElement('style');
    s.textContent = CSS;
    document.head.appendChild(s);
  }

  // Carga única de la API del reproductor de YouTube.
  var cola = [];
  var api = 0; // 0: sin cargar, 1: cargando, 2: lista
  function conApi(f) {
    if (api === 2) return f();
    cola.push(f);
    if (api === 1) return;
    api = 1;
    var previo = window.onYouTubeIframeAPIReady;
    window.onYouTubeIframeAPIReady = function () {
      api = 2;
      if (typeof previo === 'function') previo();
      cola.splice(0).forEach(function (g) {
        try { g(); } catch (e) { /* sin video */ }
      });
    };
    var s = document.createElement('script');
    s.src = 'https://www.youtube.com/iframe_api';
    s.async = true;
    document.head.appendChild(s);
  }

  function sinMovimiento() {
    var c = navigator.connection;
    var reducido = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    return reducido || !!(c && c.saveData);
  }

  // Conexión lenta (2G/3G): se deja la imagen fija y no se descarga el video.
  function conexionLenta() {
    var c = navigator.connection;
    return !!(c && /(^|-)[23]g$/.test(c.effectiveType || ''));
  }

  // En pantallas de celular se usa la versión liviana, si el video la tiene.
  var LIVIANOS = { 'videos/sicuani.mp4': 'videos/sicuani-movil.mp4' };
  function segunPantalla(src) {
    return window.matchMedia && window.matchMedia('(max-width: 760px)').matches ? LIVIANOS[src] || src : src;
  }

  // Lo que se adelanta mientras carga el resto del sitio (atributos de la etiqueta <script>):
  //  data-youtube="si": pide ya la API de YouTube.
  //  data-precarga="videos/a.mp4 videos/b.mp4": empieza a descargar esos archivos.
  var guion = document.currentScript;
  var precargados = {};
  if (guion && !sinMovimiento() && !conexionLenta()) {
    if (guion.getAttribute('data-youtube') === 'si') conApi(function () {});
    (guion.getAttribute('data-precarga') || '').split(/\s+/).forEach(function (src) {
      if (src) precargados[src] = nuevoVideo(segunPantalla(src));
    });
  }

  function nuevoVideo(src) {
    var v = document.createElement('video');
    v.muted = true;
    v.defaultMuted = true;
    v.loop = true;
    v.playsInline = true;
    v.autoplay = false;
    v.preload = 'auto';
    v.setAttribute('muted', '');
    v.setAttribute('playsinline', '');
    v.setAttribute('disablepictureinpicture', '');
    v.setAttribute('disableremoteplayback', '');
    v.setAttribute('aria-hidden', 'true');
    v.tabIndex = -1;
    v.src = src;
    return v;
  }

  /**
   * caja: elemento contenedor (lo crea Flutter con HtmlElementView).
   * json: { archivo, poster | id, inicio, fin; proporcion, zoom, focoX, focoY, mascaras[],
   *         arco, filtro, velo, credito, posCredito, colorCredito, espera, retraso, altoMax }
   */
  window.videoFondo = function (caja, json) {
    var o = JSON.parse(json);
    var quieto = sinMovimiento() || (o.archivo && conexionLenta()) || typeof IntersectionObserver === 'undefined';
    if (quieto && !(o.archivo && o.poster)) return;
    ponerEstilo();
    caja.classList.add('vf');
    caja.setAttribute('aria-hidden', 'true');
    caja.dataset.estado = 'espera';
    if (o.arco) caja.style.borderRadius = '9999px 9999px 0 0';

    // Cada máscara va en su propio nivel para que se combinen (multiplican).
    var padre = caja;
    (o.mascaras || []).forEach(function (m) {
      var d = document.createElement('div');
      d.className = 'vf-marco';
      d.style.webkitMaskImage = m;
      d.style.maskImage = m;
      padre.appendChild(d);
      padre = d;
    });

    var capa = document.createElement('div');
    capa.className = 'vf-capa';
    if (o.filtro) capa.style.filter = o.filtro;
    // El reproductor se dibuja más pequeño y se amplía con CSS: así YouTube elige una
    // calidad moderada (hasta altoMax píxeles de alto), que arranca mucho más rápido.
    var lienzo = document.createElement('div');
    lienzo.className = 'vf-lienzo';
    var lugar = document.createElement('div');
    lienzo.appendChild(lugar);
    capa.appendChild(lienzo);
    if (o.velo) {
      var velo = document.createElement('div');
      velo.className = 'vf-velo';
      velo.style.background = o.velo;
      capa.appendChild(velo);
    }
    padre.appendChild(capa);

    if (o.credito) {
      var c = document.createElement('div');
      c.className = 'vf-credito ' + (o.posCredito || 'abajo');
      c.textContent = o.credito;
      c.style.color = o.colorCredito || 'rgba(239,224,199,.55)';
      caja.appendChild(c);
    }

    // Recorte tipo "cover" con un poco de zoom (oculta los bordes del reproductor).
    function ajustar() {
      var W = caja.clientWidth, H = caja.clientHeight;
      if (!W || !H) return;
      var a = o.proporcion || 16 / 9, z = o.zoom || 1.2, w, h;
      if (W / H > a) { w = W; h = W / a; } else { h = H; w = H * a; }
      w *= z; h *= z;
      capa.style.width = w + 'px';
      capa.style.height = h + 'px';
      var k = Math.max(1, (h * (window.devicePixelRatio || 1)) / (o.altoMax || 720));
      lienzo.style.width = w / k + 'px';
      lienzo.style.height = h / k + 'px';
      lienzo.style.transform = k > 1 ? 'scale(' + k + ')' : '';
      capa.style.left = (W - w) * (o.focoX == null ? 0.5 : o.focoX) + 'px';
      capa.style.top = (H - h) * (o.focoY == null ? 0.5 : o.focoY) + 'px';
    }
    var ro = typeof ResizeObserver !== 'undefined' ? new ResizeObserver(ajustar) : null;
    if (ro) ro.observe(caja);
    ajustar();

    if (o.archivo) return archivoPropio(caja, capa, o, quieto, ro);

    var jugador = null, listo = false, enVista = false, creado = false;
    var saliendo = false, primera = true, tReloj = 0;
    // Momento y posición en que empezó a reproducirse (para mostrarlo solo cuando avanza de verdad).
    var desde = 0, t0 = 0;
    // Tras una pausa, YouTube muestra un instante su ícono de reproducir/pausar en el centro:
    // el video se mantiene oculto hasta que ese ícono desaparece.
    var reanudado = false, tPausa = 0;

    function mostrar(si) {
      capa.classList.toggle('on', si);
      caja.classList.toggle('on', si);
    }
    function reproduciendo() {
      return jugador && listo && jugador.getPlayerState && jugador.getPlayerState() === 1;
    }

    function tic() {
      if (!caja.isConnected) return limpiar();
      ajustar();
      if (saliendo || !reproduciendo()) return;
      var t = jugador.getCurrentTime();
      // Aparece cuando el video ya avanza (la primera vez, después de que se oculte el título).
      if (!capa.classList.contains('on')) {
        // En pantallas táctiles YouTube tarda más en ocultar su ícono de reproducir/pausar.
        var tactil = window.matchMedia && window.matchMedia('(pointer: coarse)').matches;
        var espera = primera ? Math.max(o.espera || 900, tactil ? 2600 : 0) : reanudado ? (tactil ? 3200 : 1800) : 700;
        if (enVista && desde && Date.now() - desde >= espera && t - t0 >= 0.4) {
          primera = false;
          reanudado = false;
          mostrar(true);
        }
        return;
      }
      // Bucle suave: antes del final se desvanece, vuelve al inicio del tramo y reaparece.
      if (t >= o.fin - 1 || t < o.inicio - 1.5) {
        saliendo = true;
        mostrar(false);
        setTimeout(function () {
          if (jugador) jugador.seekTo(o.inicio, true);
          desde = Date.now();
          t0 = o.inicio;
          saliendo = false;
        }, 950);
      }
    }

    function crear() {
      if (creado) return;
      creado = true;
      caja.dataset.estado = 'cargando';
      conApi(function () {
        jugador = new window.YT.Player(lugar, {
          videoId: o.id,
          width: '100%',
          height: '100%',
          playerVars: {
            autoplay: 1, mute: 1, controls: 0, disablekb: 1, fs: 0, iv_load_policy: 3,
            playsinline: 1, rel: 0, cc_load_policy: 0, enablejsapi: 1, hl: 'es',
            start: Math.floor(o.inicio), origin: location.origin
          },
          events: {
            onReady: function (e) {
              listo = true;
              caja.dataset.estado = 'listo';
              var f = e.target.getIframe();
              f.setAttribute('tabindex', '-1');
              f.setAttribute('aria-hidden', 'true');
              f.setAttribute('title', 'Video decorativo de fondo');
              e.target.mute();
              // Con autoplay ya arranca solo; llamar a playVideo de más mostraría el ícono.
              var st = e.target.getPlayerState();
              if (enVista && !document.hidden && st !== 1 && st !== 3) e.target.playVideo();
            },
            onStateChange: function (e) {
              if (e.data === 1) {
                caja.dataset.estado = 'reproduciendo';
                if (!desde) {
                  desde = Date.now();
                  t0 = jugador.getCurrentTime();
                }
              } else if (e.data === 0 || e.data === 2) {
                desde = 0;
                reanudado = true;
                mostrar(false);
                if (e.data === 0) {
                  jugador.seekTo(o.inicio, true);
                  jugador.playVideo();
                }
              }
            },
            onError: function () {
              caja.dataset.estado = 'error';
              mostrar(false);
            }
          }
        });
        tReloj = setInterval(tic, 250);
      });
    }

    function actualizar() {
      var ver = enVista && !document.hidden;
      if (ver && !creado) {
        setTimeout(function () { if (enVista && !document.hidden) crear(); }, o.retraso || 0);
        return;
      }
      if (!listo) return;
      clearTimeout(tPausa);
      if (ver) {
        var st = jugador.getPlayerState();
        if (st !== 1 && st !== 3) jugador.playVideo();
      } else {
        // Primero se desvanece y luego se pausa, para que no se vea el ícono de pausa.
        mostrar(false);
        tPausa = setTimeout(function () {
          if (!(enVista && !document.hidden) && jugador) jugador.pauseVideo();
        }, 1100);
      }
    }

    var io = new IntersectionObserver(function (es) {
      enVista = es[es.length - 1].isIntersecting;
      actualizar();
    }, { rootMargin: '120px 0px' });
    io.observe(caja);
    document.addEventListener('visibilitychange', actualizar);

    function limpiar() {
      clearInterval(tReloj);
      clearTimeout(tPausa);
      io.disconnect();
      if (ro) ro.disconnect();
      document.removeEventListener('visibilitychange', actualizar);
      if (jugador && jugador.destroy) jugador.destroy();
      jugador = null;
      listo = false;
    }
  };

  // Video propio (archivo del sitio): arranca al instante, sin nada de YouTube encima.
  function archivoPropio(caja, capa, o, quieto, ro) {
    function mostrar(si) {
      capa.classList.toggle('on', si);
      caja.classList.toggle('on', si);
    }
    // La imagen fija aparece de inmediato mientras el video empieza.
    if (o.poster) {
      var img = new Image();
      img.alt = '';
      img.decoding = 'async';
      img.onload = function () { mostrar(true); };
      img.src = o.poster;
      capa.insertBefore(img, capa.firstChild);
    }
    if (quieto) return;
    // El de la portada ya viene descargándose (data-precarga); los demás se piden
    // recién cuando están por aparecer en pantalla, para no gastar datos de más.
    var v = precargados[o.archivo] || null;
    delete precargados[o.archivo];
    caja.dataset.estado = 'espera';
    function colocar() {
      if (!v) v = nuevoVideo(segunPantalla(o.archivo));
      capa.insertBefore(v, o.poster ? capa.children[1] : capa.firstChild);
      v.style.opacity = '0';
      v.style.transition = 'opacity .8s ease';
      caja.dataset.estado = 'cargando';
      v.addEventListener('timeupdate', function () {
        if (v.currentTime > 0.05 && !v.paused) {
          v.style.opacity = '1';
          caja.dataset.estado = 'reproduciendo';
          mostrar(true);
        }
      });
      v.addEventListener('error', function () { caja.dataset.estado = 'error'; });
    }
    var colocado = false;

    var enVista = false;
    function actualizar() {
      if (!caja.isConnected) {
        io.disconnect();
        if (ro) ro.disconnect();
        if (v) v.pause();
        return;
      }
      if (enVista && !document.hidden) {
        if (!colocado) {
          colocado = true;
          colocar();
        }
        var p = v.play();
        if (p && p.catch) p.catch(function () { /* sin reproducción automática: queda la imagen */ });
      } else if (v) {
        v.pause();
      }
    }
    var io = new IntersectionObserver(function (es) {
      enVista = es[es.length - 1].isIntersecting;
      actualizar();
    }, { rootMargin: '300px 0px' });
    io.observe(caja);
    document.addEventListener('visibilitychange', actualizar);
  }
})();

#!/usr/bin/env bash
# Prepara los videos de fondo del sitio a partir de los archivos originales
# (usados con autorización de sus autores: JAIJO y DRONE CAPOS).
#
# Uso:   herramientas/preparar_videos.sh <sicuani_original> <cusco_original>
# Crea:  web/videos/sicuani.mp4 y .jpg (portada) y web/videos/cusco.mp4 y .jpg (arco).
#
# Si hay Python con torch (python3, o el que indique PYTHON=...), primero aumenta la
# resolución con IA (mejorar_videos.py: Sicuani a 1280x720, Cusco a 720x1280). Sin torch,
# o con SIN_IA=1, usa el original tal cual (hasta 960 / 540 px de ancho, sin agrandar).
# Con INTERMEDIOS=carpeta se guardan ahí los videos agrandados (sicuani.mp4, cusco.mp4) y,
# si ya existen, se reutilizan: así se puede ajustar la compresión sin repetir la IA.
#
# Los videos quedan sin sonido, comprimidos, con un fundido corto al inicio y al final
# (para que el bucle no salte) y con "faststart" para que empiecen a reproducirse apenas
# llega el primer fragmento. El póster (.jpg) se toma del video final, así coincide con él.
set -euo pipefail
cd "$(dirname "$0")/.."
SICUANI=${1:?Falta el video de Sicuani}
CUSCO=${2:?Falta el video del Cusco}
PY=${PYTHON:-python3}
mkdir -p web/videos

# Portada: Plaza de Armas de Sicuani, de 0:12 a 2:21 (129 s), horizontal.
INI=12; FIN=141; DUR=$((FIN - INI))
# El original tiene un destello blanco entre dos tomas (de 99,5 a 100,42 s del tramo, o sea
# hacia 1:51 del video). Se quita y las dos tomas se unen con un fundido de medio segundo.
D_INI=99.5; D_FIN=100.42; D_F=0.5
D_OFF=$(awk -v a=$D_INI -v f=$D_F 'BEGIN{printf "%.2f", a - f}')
DUR_S=$(awk -v d=$DUR -v a=$D_INI -v b=$D_FIN -v f=$D_F 'BEGIN{printf "%.2f", d - (b - a) - f}')
SAL_S=$(awk -v d="$DUR_S" 'BEGIN{printf "%.2f", d - 1}')
SIN_DESTELLO="fps=24,split[a][b];[a]trim=end=$D_INI,setpts=PTS-STARTPTS[a1];[b]trim=start=$D_FIN,setpts=PTS-STARTPTS[b1];[a1][b1]xfade=transition=fade:duration=$D_F:offset=$D_OFF"
# Arco: Plaza de Armas del Cusco, desde el inicio (sin los últimos 0,3 s), vertical.
DURC=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$CUSCO")
FINC=$(awk -v d="$DURC" 'BEGIN{printf "%.2f", d - 0.3}')
SALC=$(awk -v d="$FINC" 'BEGIN{printf "%.2f", d - 0.7}')

if [ -z "${SIN_IA:-}" ] && "$PY" -c 'import torch' 2>/dev/null; then
  if [ -n "${INTERMEDIOS:-}" ]; then T=$INTERMEDIOS; mkdir -p "$T"; else T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; fi
  [ -s "$T/sicuani.mp4" ] || "$PY" herramientas/mejorar_videos.py "$SICUANI" "$T/sicuani.mp4" --ancho 1280 --alto 720 --desde $INI --hasta $FIN --fps 24
  [ -s "$T/cusco.mp4" ] || "$PY" herramientas/mejorar_videos.py "$CUSCO" "$T/cusco.mp4" --ancho 720 --alto 1280 --fps 30
  S_IN=(-i "$T/sicuani.mp4"); C_IN="$T/cusco.mp4"
  S_VF="hqdn3d=0.8:0.8:3:3"; C_VF="hqdn3d=0.6:0.6:2:2"; S_CRF=35; C_CRF=31
else
  S_IN=(-ss $INI -to $FIN -i "$SICUANI"); C_IN="$CUSCO"
  S_VF="scale='min(960,iw)':-2:flags=lanczos,hqdn3d=1.5:1.5:4:4"; C_VF="scale='min(540,iw)':-2:flags=lanczos"; S_CRF=31; C_CRF=28
fi

ffmpeg -loglevel error -y "${S_IN[@]}" -an \
  -filter_complex "[0:v]$SIN_DESTELLO,$S_VF,fade=t=in:st=0:d=0.8,fade=t=out:st=$SAL_S:d=0.9,format=yuv420p[v]" -map "[v]" \
  -c:v libx264 -preset veryslow -crf $S_CRF -profile:v high -g 48 -movflags +faststart \
  web/videos/sicuani.mp4
# Versión liviana para celulares: 480p y los primeros 45 segundos (unos 2 MB).
ffmpeg -loglevel error -y -t 45 -i web/videos/sicuani.mp4 -an \
  -vf "scale=854:480:flags=lanczos,fade=t=out:st=44.1:d=0.9,format=yuv420p" \
  -c:v libx264 -preset slow -crf 35 -profile:v high -g 48 -movflags +faststart \
  web/videos/sicuani-movil.mp4
ffmpeg -loglevel error -y -ss 1.2 -i web/videos/sicuani.mp4 -frames:v 1 -q:v 6 web/videos/sicuani.jpg

ffmpeg -loglevel error -y -t "$FINC" -i "$C_IN" -an \
  -vf "$C_VF,fps=30,fade=t=in:st=0:d=0.6,fade=t=out:st=$SALC:d=0.7,format=yuv420p" \
  -c:v libx264 -preset veryslow -crf $C_CRF -profile:v high -g 60 -movflags +faststart \
  web/videos/cusco.mp4
ffmpeg -loglevel error -y -ss 1 -i web/videos/cusco.mp4 -frames:v 1 -q:v 6 web/videos/cusco.jpg

ls -lh web/videos

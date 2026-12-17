#!/usr/bin/env bash
# Prepara los videos de fondo del sitio a partir de los archivos originales
# (usados con autorización de sus autores: JAIJO y DRONE CAPOS).
#
# Uso:   herramientas/preparar_videos.sh <sicuani_original> <cusco_original>
# Crea:  web/videos/sicuani.mp4 y .jpg (portada) y web/videos/cusco.mp4 y .jpg (arco).
#
# Los videos quedan sin sonido, comprimidos, con un fundido corto al inicio y al final
# (para que el bucle no salte) y con "faststart" para que empiecen a reproducirse apenas
# llega el primer fragmento. No se agrandan: si el original es pequeño, queda de su tamaño.
set -euo pipefail
cd "$(dirname "$0")/.."
SICUANI=${1:?Falta el video de Sicuani}
CUSCO=${2:?Falta el video del Cusco}
mkdir -p web/videos

# Portada: Plaza de Armas de Sicuani, de 0:12 a 2:21 (129 s). Horizontal, hasta 960 px.
INI=12; FIN=141; DUR=$((FIN - INI))
ffmpeg -loglevel error -y -ss $INI -to $FIN -i "$SICUANI" -an \
  -vf "scale='min(960,iw)':-2:flags=lanczos,hqdn3d=1.5:1.5:4:4,fps=24,fade=t=in:st=0:d=0.8,fade=t=out:st=$((DUR - 1)):d=0.9,format=yuv420p" \
  -c:v libx264 -preset veryslow -crf 31 -profile:v high -g 48 -movflags +faststart \
  web/videos/sicuani.mp4
ffmpeg -loglevel error -y -ss $((INI + 1)) -i "$SICUANI" -frames:v 1 -vf "scale='min(960,iw)':-2" -q:v 4 web/videos/sicuani.jpg

# Arco: Plaza de Armas del Cusco, desde el inicio. Vertical, hasta 540 px de ancho.
DURC=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$CUSCO")
FINC=$(awk -v d="$DURC" 'BEGIN{printf "%.2f", d - 0.3}')
SALC=$(awk -v d="$FINC" 'BEGIN{printf "%.2f", d - 0.7}')
ffmpeg -loglevel error -y -t "$FINC" -i "$CUSCO" -an \
  -vf "scale='min(540,iw)':-2:flags=lanczos,fps=30,fade=t=in:st=0:d=0.6,fade=t=out:st=$SALC:d=0.7,format=yuv420p" \
  -c:v libx264 -preset veryslow -crf 28 -profile:v high -g 60 -movflags +faststart \
  web/videos/cusco.mp4
ffmpeg -loglevel error -y -ss 1 -i "$CUSCO" -frames:v 1 -vf "scale='min(540,iw)':-2" -q:v 4 web/videos/cusco.jpg

ls -lh web/videos

#!/usr/bin/env bash
# Prepara los videos de fondo del sitio a partir de los archivos originales
# (usados con autorización de sus autores: JAIJO y DRONE CAPOS).
#
# Uso:   herramientas/preparar_videos.sh <sicuani_original> <cusco_original>
# Crea:  web/videos/sicuani.mp4 y .jpg (portada) y web/videos/cusco.mp4 y .jpg (arco).
#
# Los videos quedan sin sonido, comprimidos y con "faststart" para que empiecen a
# reproducirse apenas llega el primer fragmento. Después, en lib/config.dart, ponga
# archivo: 'videos/….mp4' y poster: 'videos/….jpg' en videoSicuani y videoCusco.
set -euo pipefail
cd "$(dirname "$0")/.."
SICUANI=${1:?Falta el video de Sicuani}
CUSCO=${2:?Falta el video del Cusco}
mkdir -p web/videos

# Portada: Plaza de Armas de Sicuani, de 0:12 a 2:21. Horizontal, 960 px de ancho
# (de fondo y con velo, no necesita más), 24 cuadros por segundo.
ffmpeg -loglevel error -y -ss 12 -to 141 -i "$SICUANI" -an \
  -vf "scale=960:-2:flags=lanczos,fps=24,format=yuv420p" \
  -c:v libx264 -preset veryslow -crf 30 -profile:v high -g 48 -movflags +faststart \
  web/videos/sicuani.mp4
ffmpeg -loglevel error -y -ss 12 -i "$SICUANI" -frames:v 1 -vf "scale=960:-2" -q:v 6 web/videos/sicuani.jpg

# Arco: Plaza de Armas del Cusco desde el inicio. Vertical, 540 px de ancho.
ffmpeg -loglevel error -y -i "$CUSCO" -an \
  -vf "scale=540:-2:flags=lanczos,fps=30,format=yuv420p" \
  -c:v libx264 -preset veryslow -crf 28 -profile:v high -g 60 -movflags +faststart \
  web/videos/cusco.mp4
ffmpeg -loglevel error -y -i "$CUSCO" -frames:v 1 -vf "scale=540:-2" -q:v 5 web/videos/cusco.jpg

ls -lh web/videos

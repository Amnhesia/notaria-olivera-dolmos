#!/usr/bin/env python3
"""Aumenta la resolución de un video con IA (Real-ESRGAN, modelo general x4v3).

Uso:
  python3 mejorar_videos.py ENTRADA SALIDA --ancho 1280 --alto 720 [--desde 12 --hasta 141] [--fps 24] [--ruido 0.6]

Escala x4 con la red neuronal y luego reduce al tamaño pedido (sobremuestreo),
lo que da bordes más nítidos y menos artefactos de compresión que un escalado
normal. La SALIDA es un video intermedio de alta calidad: después se pasa por
preparar_videos.sh, que lo recorta, comprime y genera el póster.

Requisitos: ffmpeg, Python 3 con torch y numpy (pip install torch numpy).
Los pesos del modelo se descargan solos la primera vez en ~/.cache/real-esrgan.
"""
import argparse, os, subprocess, sys, time, urllib.request

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

PESOS = 'https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.5.0/'


class SRVGGNetCompact(nn.Module):
    """Arquitectura compacta de Real-ESRGAN (64 canales, 32 capas, x4)."""

    def __init__(self, num_feat=64, num_conv=32, upscale=4):
        super().__init__()
        self.upscale = upscale
        self.body = nn.ModuleList([nn.Conv2d(3, num_feat, 3, 1, 1), nn.PReLU(num_feat)])
        for _ in range(num_conv):
            self.body += [nn.Conv2d(num_feat, num_feat, 3, 1, 1), nn.PReLU(num_feat)]
        self.body.append(nn.Conv2d(num_feat, 3 * upscale * upscale, 3, 1, 1))
        self.upsampler = nn.PixelShuffle(upscale)

    def forward(self, x):
        out = x
        for m in self.body:
            out = m(out)
        return self.upsampler(out).float() + F.interpolate(x.float(), scale_factor=self.upscale, mode='nearest')


def pesos(nombre):
    carpeta = os.path.expanduser('~/.cache/real-esrgan')
    ruta = os.path.join(carpeta, nombre)
    if not os.path.exists(ruta):
        os.makedirs(carpeta, exist_ok=True)
        print('descargando', nombre, flush=True)
        urllib.request.urlretrieve(PESOS + nombre, ruta)
    d = torch.load(ruta, map_location='cpu', weights_only=True)
    return d['params'] if 'params' in d else d['params_ema']


def modelo(ruido):
    # ruido=1: limpia más (x4v3); ruido=0: conserva grano (wdn-x4v3).
    a, b = pesos('realesr-general-x4v3.pth'), pesos('realesr-general-wdn-x4v3.pth')
    red = SRVGGNetCompact()
    red.load_state_dict({k: ruido * a[k] + (1 - ruido) * b[k] for k in a})
    return red.eval().to(memory_format=torch.channels_last)


def medidas(ruta):
    s = subprocess.run(['ffprobe', '-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=width,height',
                        '-of', 'csv=p=0', ruta], capture_output=True, text=True, check=True).stdout
    w, h = s.strip().split(',')[:2]
    return int(w), int(h)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('entrada'); p.add_argument('salida')
    p.add_argument('--ancho', type=int, required=True); p.add_argument('--alto', type=int, required=True)
    p.add_argument('--desde', type=float); p.add_argument('--hasta', type=float)
    p.add_argument('--fps', type=float); p.add_argument('--ruido', type=float, default=0.6)
    p.add_argument('--fp32', action='store_true', help='más lento; sin bfloat16')
    a = p.parse_args()

    torch.set_num_threads(os.cpu_count() or 4)
    red = modelo(a.ruido)
    w, h = medidas(a.entrada)
    leer = ['ffmpeg', '-v', 'error']
    if a.desde is not None: leer += ['-ss', str(a.desde)]
    if a.hasta is not None: leer += ['-to', str(a.hasta)]
    leer += ['-i', a.entrada] + (['-vf', f'fps={a.fps}'] if a.fps else []) + ['-f', 'rawvideo', '-pix_fmt', 'rgb24', '-']
    fps = str(a.fps) if a.fps else subprocess.run(
        ['ffprobe', '-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=r_frame_rate', '-of', 'csv=p=0', a.entrada],
        capture_output=True, text=True, check=True).stdout.strip()
    escribir = ['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{a.ancho}x{a.alto}', '-r', fps,
                '-i', '-', '-c:v', 'libx264', '-preset', 'ultrafast', '-crf', '8', '-pix_fmt', 'yuv444p', a.salida]
    ent = subprocess.Popen(leer, stdout=subprocess.PIPE)
    sal = subprocess.Popen(escribir, stdin=subprocess.PIPE)
    tam, n, t0 = w * h * 3, 0, time.time()
    with torch.inference_mode(), torch.autocast('cpu', dtype=torch.bfloat16, enabled=not a.fp32):
        while True:
            buf = ent.stdout.read(tam)
            if len(buf) < tam: break
            x = torch.frombuffer(bytearray(buf), dtype=torch.uint8).view(h, w, 3).permute(2, 0, 1)[None].float().div(255)
            y = red(x.contiguous(memory_format=torch.channels_last)).float()
            y = F.interpolate(y, size=(a.alto, a.ancho), mode='bicubic', antialias=True, align_corners=False)
            sal.stdin.write(y.clamp(0, 1).mul(255).round().byte()[0].permute(1, 2, 0).contiguous().numpy().tobytes())
            n += 1
            if n % 50 == 0: print(f'{n} cuadros, {(time.time() - t0) / n:.2f} s/cuadro', flush=True)
    sal.stdin.close(); sal.wait(); ent.wait()
    print(f'listo: {n} cuadros en {time.time() - t0:.0f} s -> {a.salida}')
    return 0 if sal.returncode == 0 else 1


if __name__ == '__main__':
    sys.exit(main())

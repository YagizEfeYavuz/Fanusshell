#!/usr/bin/env python3
"""Fanusshell'in varsayılan duvar kağıdını üretir (wallpapers/default.jpg).

Derin indigo zemin, yumuşak mor ve camgöbeği ışık alanları ve sağ üstte bir fenerin
sıcak ışığı. Tamamı kodla çizilir, telif sorunu yoktur (MIT).
    python3 wallpapers/make_default.py
"""
import os
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

W, H = 2560, 1440
S = 4  # küçük tuvalde çiz, büyüt: yumuşak geçişler ve hızlı


def glow(canvas, center, radius, color, strength):
    layer = Image.new("RGB", canvas.size, (0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx, cy = center
    d.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=color)
    layer = layer.filter(ImageFilter.GaussianBlur(radius * 0.55))
    layer = layer.point(lambda v: int(v * strength))
    return ImageChops.add(canvas, layer)


small = Image.new("RGB", (W // S, H // S), (14, 11, 28))
w, h = small.size
small = glow(small, (int(w * 0.18), int(h * 0.85)), int(h * 0.55), (92, 62, 168), 0.9)
small = glow(small, (int(w * 0.55), int(h * 0.15)), int(h * 0.50), (34, 96, 120), 0.7)
small = glow(small, (int(w * 0.92), int(h * 0.95)), int(h * 0.50), (120, 52, 110), 0.6)
small = glow(small, (int(w * 0.80), int(h * 0.24)), int(h * 0.30), (255, 150, 70), 0.55)  # fener
small = glow(small, (int(w * 0.80), int(h * 0.24)), int(h * 0.08), (255, 214, 160), 0.6)

img = small.resize((W, H), Image.BICUBIC)

# Hafif tane: renk bantlanmasını önler.
random.seed(5)
noise = Image.frombytes("L", (W, H), random.randbytes(W * H))
noise = noise.point(lambda v: 128 + (v - 128) // 32)
img = ImageChops.add(img, Image.merge("RGB", (noise,) * 3), scale=1, offset=-128)

out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "default.jpg")
img.save(out, quality=90, optimize=True)
print(out, os.path.getsize(out) // 1024, "KB")

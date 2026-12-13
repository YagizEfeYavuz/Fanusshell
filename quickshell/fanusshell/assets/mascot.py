#!/usr/bin/env python3
"""Fanusshell maskotu: balık kapüşonlu küçük bir kız. Özgün çizim, repoyla paylaşılabilir.

mascot.webp dosyasını yeniden üretir (rsvg-convert ve ImageMagick gerekir):
    python3 mascot.py [kare_klasörü]
"""
import math
import subprocess
import sys
import tempfile
from pathlib import Path

FRAMES = 32  # döngü
DELAY = 6  # kare süresi (1/100 sn)

LINE = "#1f1b24"
SKIN = "#ffe3d1"
BLUSH = "#ff9d9d"
HAIR = "#ff8f70"
HAIR_DARK = "#e86f56"
HOOD = "#43c6c0"
HOOD_DARK = "#2fa29f"
BELLY = "#f4fbf7"
EYE = "#8a5a12"
EYE_LIGHT = "#f2b53c"


def shape(d, fill, width=7):
    return (f'<path d="{d}" fill="{fill}" stroke="{LINE}" stroke-width="{width}" '
            'stroke-linejoin="round" stroke-linecap="round"/>')


def ellipse(cx, cy, rx, ry, fill, width=0, opacity=1.0):
    stroke = f' stroke="{LINE}" stroke-width="{width}"' if width else ""
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}" opacity="{opacity}"{stroke}/>'


def group(body, *transforms):
    return f'<g transform="{" ".join(transforms)}">{body}</g>'


def eye(cx, closed):
    if closed:  # mutlu kapalı göz
        return (f'<path d="M{cx - 17} 190 q17 -17 34 0" fill="none" stroke="{LINE}" '
                'stroke-width="7" stroke-linecap="round"/>')
    return (ellipse(cx, 188, 18, 23, EYE, 6)
            + ellipse(cx, 196, 12, 12, EYE_LIGHT)
            + ellipse(cx, 186, 7, 9, LINE)
            + ellipse(cx - 6, 176, 6, 7, "#ffffff")
            + ellipse(cx + 7, 198, 3, 3, "#ffffff"))


def bubble(x, t, phase, size):
    p = (t + phase) % 1.0
    y = 300 - 260 * p
    drift = 9 * math.sin(2 * math.pi * (2 * p + phase))
    fade = min(1.0, 4 * p, 4 * (1 - p))
    return (f'<g opacity="{fade:.2f}">'
            f'<circle cx="{x + drift:.1f}" cy="{y:.1f}" r="{size}" fill="none" stroke="#bdf3ee" stroke-width="5"/>'
            f'<circle cx="{x + drift - size * 0.35:.1f}" cy="{y - size * 0.35:.1f}" r="{size * 0.22:.1f}" fill="#ffffff"/>'
            '</g>')


def frame(t):
    wave = math.sin(2 * math.pi * t)
    twice = math.sin(4 * math.pi * t)
    bob = -8 * abs(wave)  # yumuşak zıplama
    sway = 5 * wave  # sağa sola salınım (ayaklar etrafında)
    blink = 0.70 <= t < 0.80

    # Kapüşonun tepesindeki balık kuyruğu.
    tail = group(shape("M200 62 C168 46 150 14 166 8 C182 4 196 24 200 36 "
                       "C204 24 218 4 234 8 C250 14 232 46 200 62 Z", HOOD_DARK),
                 f"rotate({14 * twice:.1f} 200 62)")

    hood_back = shape("M200 50 C96 50 56 128 60 204 C62 252 86 276 112 280 "
                      "L288 280 C314 276 338 252 340 204 C344 128 304 50 200 50 Z", HOOD)
    fins = (group(shape("M70 164 C34 150 18 176 24 196 C44 196 62 206 76 214 Z", HOOD_DARK),
                  f"rotate({-9 * twice:.1f} 72 190)")
            + group(shape("M330 164 C366 150 382 176 376 196 C356 196 338 206 324 214 Z", HOOD_DARK),
                    f"rotate({9 * twice:.1f} 328 190)"))

    body = (shape("M146 250 C132 280 128 306 134 320 L266 320 C272 306 268 280 254 250 Z", HOOD)
            + ellipse(200, 294, 36, 28, BELLY)
            + ellipse(172, 324, 24, 14, HOOD_DARK, 7)
            + ellipse(228, 324, 24, 14, HOOD_DARK, 7))

    # Sol kol aşağıda, sağ kol el sallıyor.
    arm_left = shape("M150 260 C128 266 114 286 120 298 C130 306 146 296 156 282 Z", HOOD)
    arm_right = group(shape("M248 258 C274 256 302 244 316 224 C330 222 340 236 330 248 "
                            "C310 270 278 280 250 280 Z", HOOD)
                      + ellipse(330, 228, 17, 17, SKIN, 6),
                      f"rotate({-4 + 13 * twice:.1f} 252 268)")

    face = shape("M200 92 C136 92 104 136 106 188 C108 240 150 264 200 264 "
                 "C250 264 292 240 294 188 C296 136 264 92 200 92 Z", SKIN)

    hair = (shape("M104 190 C90 118 132 82 200 82 C268 82 310 118 296 190 "
                  "C290 166 280 150 268 142 C266 160 258 170 248 176 C248 160 242 146 234 138 "
                  "C222 164 196 176 168 178 C176 168 180 156 180 146 C162 166 140 172 126 170 "
                  "C114 172 108 180 104 190 Z", HAIR)
            + shape("M108 176 C96 208 98 238 112 256 C114 236 122 222 132 214 C122 204 116 190 116 176 Z", HAIR)
            + shape("M292 176 C304 208 302 238 288 256 C286 236 278 222 268 214 C278 204 284 190 284 176 Z", HAIR)
            + f'<path d="M150 108 q34 -16 76 -8" fill="none" stroke="{HAIR_DARK}" stroke-width="7" stroke-linecap="round"/>')

    # Kapüşonun alnı saran kenarı ve üstündeki balık gözleri.
    rim = shape("M92 186 C86 108 128 64 200 64 C272 64 314 108 308 186 "
                "C290 118 254 92 200 92 C146 92 110 118 92 186 Z", HOOD)
    fish_eyes = "".join(ellipse(x, 76, 15, 15, "#ffffff", 6) + ellipse(x + 3 * wave, 77, 7, 7, LINE)
                        for x in (146, 254))

    mouth = shape("M184 222 Q200 250 216 222 Q200 230 184 222 Z", "#d8566a", 6)
    features = (eye(162, blink) + eye(238, blink) + mouth
                + ellipse(132, 216, 17, 10, BLUSH, opacity=0.75)
                + ellipse(268, 216, 17, 10, BLUSH, opacity=0.75))

    character = group(tail + hood_back + fins + body + arm_left + face + features + hair + rim
                      + fish_eyes + arm_right,
                      f"translate(0 {bob:.1f})", f"rotate({sway:.1f} 200 330)")

    bubbles = bubble(48, t, 0.0, 14) + bubble(352, t, 0.45, 18) + bubble(330, t, 0.8, 9) + bubble(72, t, 0.6, 8)

    return ('<svg xmlns="http://www.w3.org/2000/svg" width="332" height="290" viewBox="0 -8 400 350">'
            f'{bubbles}{character}</svg>')


def main():
    here = Path(__file__).resolve().parent
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(tempfile.mkdtemp())
    out.mkdir(parents=True, exist_ok=True)
    frames = []
    for i in range(FRAMES):
        svg = out / f"{i:02}.svg"
        png = out / f"{i:02}.png"
        svg.write_text(frame(i / FRAMES))
        subprocess.run(["rsvg-convert", svg, "-o", png], check=True)
        frames.append(str(png))
    subprocess.run(["magick", "-delay", str(DELAY), "-dispose", "background", *frames,
                    "-loop", "0", "-define", "webp:lossless=true", str(here / "mascot.webp")], check=True)
    print(here / "mascot.webp")


if __name__ == "__main__":
    main()

"""Genera el ícono de la app con el nombre + matrícula.

Uso (desde la raíz del proyecto):
    python tool/generate_icon.py 20241234
    dart run flutter_launcher_icons

Requiere Pillow:  pip install pillow
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

APP = "cielo_obs"
MATRICULA = sys.argv[1] if len(sys.argv) > 1 else "20241234"
OUT = Path(__file__).resolve().parent.parent / "assets" / "icon"
S = 1024


def font(size, bold=True):
    for name in (["arialbd.ttf", "DejaVuSans-Bold.ttf"] if bold else ["arial.ttf", "DejaVuSans.ttf"]):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def sky(img, draw):
    top, bottom = (5, 8, 23), (59, 47, 107)
    for y in range(S):
        t = y / S
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        draw.line([(0, y), (S, y)], fill=c + (255,))
    rnd = random.Random(7)
    for _ in range(140):
        x, y, r = rnd.randrange(S), rnd.randrange(S), rnd.choice([1, 1, 2, 2, 3])
        a = rnd.randrange(120, 255)
        draw.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, a))


def art(img, cx, cy, scale):
    """Luna creciente + estrella (en capa aparte, con recorte transparente)."""
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    r = int(170 * scale)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 200, 87, 255))
    off = int(70 * scale)
    draw.ellipse([cx - r + off, cy - r - off // 2, cx + r + off, cy + r - off // 2], fill=(0, 0, 0, 0))
    # Estrella de 4 puntas
    sx, sy, sr = cx + int(150 * scale), cy - int(120 * scale), int(55 * scale)
    pts = []
    for i in range(8):
        ang = math.pi / 4 * i - math.pi / 2
        rr = sr if i % 2 == 0 else sr * 0.28
        pts.append((sx + rr * math.cos(ang), sy + rr * math.sin(ang)))
    draw.polygon(pts, fill=(255, 255, 255, 255))
    img.alpha_composite(layer)


def text(draw, cx, y, scale):
    f1, f2 = font(int(120 * scale)), font(int(92 * scale))
    for txt, f, col, dy in ((APP, f1, (255, 255, 255, 255), 0),
                            (MATRICULA, f2, (142, 168, 255, 255), int(140 * scale))):
        w = draw.textlength(txt, font=f)
        draw.text((cx - w / 2, y + dy), txt, font=f, fill=col)


def main():
    OUT.mkdir(parents=True, exist_ok=True)

    # Ícono completo (legacy)
    img = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(img)
    sky(img, d)
    art(img, S // 2 - 40, 330, 1.25)
    text(d, S // 2, 600, 1.0)
    img.save(OUT / "icon.png")

    # Primer plano adaptativo (zona segura ~66% central, fondo transparente)
    fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(fg)
    art(fg, S // 2 - 25, 400, 0.72)
    text(d, S // 2, 560, 0.62)
    fg.save(OUT / "icon_foreground.png")
    print(f"Ícono generado para {APP}_{MATRICULA} en {OUT}")


if __name__ == "__main__":
    main()

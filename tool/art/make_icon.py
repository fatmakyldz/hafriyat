#!/usr/bin/env python3
"""Ajan 5 — iOS uygulama simgesi ve açılış (LaunchImage) görselini üretir.

Kullanım:  python3 tool/art/make_icon.py   (deterministik; tekrar çalıştırılabilir)

- AppIcon.appiconset: 1024×1024 ana simge (sarı zemin, alt kısımda sarı-siyah ikaz
  şeridi, asfalt renginde ekskavatör silüeti). Şeffaflık YOK, köşeler yuvarlatılmaz
  (iOS kendisi yuvarlar). Diğer boyutlar Contents.json'daki dosya adlarıyla üretilir.
- LaunchImage.imageset: küçük logo (200 pt; 1x/2x/3x), şeffaf zeminli yuvarlak kare.
"""
import json
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from art_lib import *  # noqa: E402,F401,F403
from make_sprites import excavator_full  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
XCASSETS = ROOT / "ios" / "Runner" / "Assets.xcassets"
N = 1024


def hazard_band(s, y0, y1, stripe=110):
    s.rect(0, y0, N, y1, YELLOW)
    h = y1 - y0
    for k in range(-2, N // stripe + 3):
        x = k * stripe * 2
        s.poly([(x, y1), (x + stripe, y1), (x + stripe + h, y0), (x + h, y0)], ASPHALT)
    s.rect(0, y0 - 14, N, y0, ASPHALT)


def icon_art():
    s = Sprite(N, N, bg=YELLOW)
    hazard_band(s, 800, N)
    ex = excavator_full(1.55, 1.25, W=940, H=560)
    ex.tint(ASPHALT)
    big = ex.big()
    s.img.alpha_composite(big, (round(30 * SS), round(212 * SS)))
    # kabin camı: silüette sarı pencere (tanınırlık)
    return s


def write_app_icon():
    folder = XCASSETS / "AppIcon.appiconset"
    master = icon_art().final().convert("RGB")
    contents = json.loads((folder / "Contents.json").read_text())
    names = set()
    for img in contents["images"]:
        pts = float(img["size"].split("x")[0])
        scale = int(img["scale"].rstrip("x"))
        px = round(pts * scale)
        name = img["filename"]
        im = master if px == N else master.resize((px, px), Image.LANCZOS)
        im.save(folder / name, optimize=True)
        names.add(name)
    return len(names), master


def write_launch(master):
    folder = XCASSETS / "LaunchImage.imageset"
    pt = 200
    for scale, name in ((1, "LaunchImage.png"), (2, "LaunchImage@2x.png"), (3, "LaunchImage@3x.png")):
        px = pt * scale
        logo = master.resize((px, px), Image.LANCZOS).convert("RGBA")
        mask = Image.new("L", (px * SS, px * SS), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, px * SS - 1, px * SS - 1], px * SS * 0.22,
                                               fill=255)
        logo.putalpha(mask.resize((px, px), Image.LANCZOS))
        logo.save(folder / name, optimize=True)


def main():
    count, master = write_app_icon()
    write_launch(master)
    print(f"AppIcon: {count} dosya, LaunchImage: 3 dosya")


if __name__ == "__main__":
    main()

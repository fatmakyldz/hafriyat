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


def excavator_silhouette(s, color, hole, dx=0, dy=0):
    """Kalın, sade ekskavatör silüeti (sola bakar); küçük boyutta da okunur."""
    def P(pts):
        return [(x + dx, y + dy) for x, y in pts]
    # palet
    s.rect(420 + dx, 650 + dy, 940 + dx, 770 + dy, color, r=60)
    for x in (490, 600, 710, 820):
        s.circle(x + 30 + dx, 710 + dy, 24, hole)
    # döner tabla + gövde
    s.rect(520 + dx, 600 + dy, 860 + dx, 660 + dy, color)
    s.poly(P([(440, 610), (440, 420), (470, 370), (610, 370), (620, 470), (900, 470),
              (950, 500), (950, 610)]), color)
    s.rect(880 + dx, 470 + dy, 955 + dx, 615 + dy, color, r=36)
    s.rect(760 + dx, 420 + dy, 786 + dx, 480 + dy, color, r=6)  # egzoz
    s.poly(P([(470, 400), (590, 400), (596, 500), (466, 500)]), hole)  # cam
    # bom, kol, kova
    s.line(P([(600, 520), (390, 250)]), color, 86)
    s.line(P([(390, 250), (270, 560)]), color, 62)
    s.poly(P([(300, 530), (330, 590), (300, 660), (230, 690), (150, 650), (140, 600)]), color)
    for i in range(3):
        x, y = 150 + i * 30, 640 + i * 18
        s.poly(P([(x - 16, y), (x + 10, y + 6), (x - 18, y + 30)]), color)


def icon_art():
    s = Sprite(N, N, bg=YELLOW)
    hazard_band(s, 830, N)
    excavator_silhouette(s, ASPHALT, YELLOW, dx=-30, dy=0)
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

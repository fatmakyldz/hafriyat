#!/usr/bin/env python3
"""Ajan 5 — firma logoları (HAFRIYAT_PATRONU.md Bölüm 14.2, CONTRACTS §14.5).

assets/sprites/logo_<n>.png: 256×256, şeffaf zemin, kırık beyaz amblem + kalın koyu kontur.
Zemin rengi oyunda çizilir (AppColors.logoPalette); amblem her renkte okunur.
Harf monogramı yok (firma adı zaten metin). Çalıştır: python3 tool/art/make_logos.py
"""
import math
import pathlib

from art_lib import INK, OFFWHITE, STEEL_L, Sprite, regular, star

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "sprites"
S = 256
FILL = OFFWHITE
DETAIL = STEEL_L
OUTLINE = 9  # dış kontur (px)
LW = 7  # iç çizgi kalınlığı


def _finish(sp):
    sp.outline(OUTLINE, INK)
    return sp


def bucket():
    """Kepçe: dişli kova, yandan."""
    s = Sprite(S, S)
    s.poly([(58, 70), (196, 70), (206, 112), (176, 178), (82, 178), (50, 112)], FILL)
    for x in (88, 118, 148, 178):
        s.poly([(x - 14, 176), (x + 6, 176), (x - 4, 206)], FILL)
    s.rect(96, 40, 160, 74, FILL, r=10)
    s.circle(128, 56, 9, INK)
    s.line([(62, 104), (194, 104)], INK, LW)
    return _finish(s)


def hard_hat():
    """Baret."""
    s = Sprite(S, S)
    s.pie(128, 150, 82, 180, 360, FILL)
    s.rect(30, 146, 226, 172, FILL, r=12)
    s.rect(116, 64, 140, 150, DETAIL, r=8)
    s.line([(46, 148), (210, 148)], INK, LW)
    s.line([(128, 66), (128, 148)], INK, 4)
    return _finish(s)


def mountain():
    """İki tepeli dağ, karlı zirve."""
    s = Sprite(S, S)
    s.poly([(24, 200), (100, 78), (140, 136), (172, 96), (232, 200)], FILL)
    s.poly([(100, 78), (122, 113), (108, 106), (96, 120), (82, 107)], DETAIL)
    s.line([(24, 200), (232, 200)], INK, LW)
    s.line([(140, 136), (116, 176)], INK, LW)
    return _finish(s)


def gear():
    """Dişli çark."""
    s = Sprite(S, S)
    teeth = 10
    for i in range(teeth):
        a = math.radians(i * 360 / teeth)
        cx, cy = 128 + 82 * math.cos(a), 128 + 82 * math.sin(a)
        dx, dy = math.cos(a), math.sin(a)
        px, py = -dy, dx
        w, h = 17, 20
        s.poly([(cx + px * w - dx * h, cy + py * w - dy * h),
                (cx - px * w - dx * h, cy - py * w - dy * h),
                (cx - px * w * 0.8 + dx * h, cy - py * w * 0.8 + dy * h),
                (cx + px * w * 0.8 + dx * h, cy + py * w * 0.8 + dy * h)], FILL)
    s.circle(128, 128, 76, FILL)
    s.circle(128, 128, 30, INK)
    s.circle(128, 128, 18, DETAIL)
    return _finish(s)


def shield():
    """Kalkan + şerit."""
    s = Sprite(S, S)
    pts = [(48, 48), (208, 48), (208, 120)]
    for i in range(13):
        t = i / 12
        a = math.radians(t * 180)
        pts.append((128 + 80 * math.cos(a), 120 + 96 * math.sin(a) * (1 - 0.15 * t)))
    s.poly(pts, FILL)
    s.poly([(52, 112), (128, 152), (204, 112), (204, 140), (128, 180), (52, 140)], DETAIL)
    s.line([(128, 52), (128, 100)], INK, LW)
    return _finish(s)


def star_badge():
    """Beş köşeli yıldız, iç yıldız."""
    s = Sprite(S, S)
    s.poly(star(128, 136, 108, 46), FILL)
    s.poly(star(128, 136, 52, 22), DETAIL)
    return _finish(s)


def excavator():
    """Paletli ekskavatör silüeti."""
    s = Sprite(S, S)
    s.rect(30, 168, 170, 206, FILL, r=18)
    for x in (52, 84, 116, 148):
        s.circle(x, 187, 9, INK)
    s.rect(40, 118, 150, 166, FILL, r=8)
    s.rect(96, 82, 148, 122, FILL, r=6)
    s.rect(106, 90, 138, 112, DETAIL, r=4)
    s.line([(146, 128), (192, 58), (222, 110)], FILL, 22)
    s.poly([(206, 106), (238, 104), (232, 150), (204, 140)], FILL)
    return _finish(s)


def dump_truck():
    """Damperli kamyon."""
    s = Sprite(S, S)
    s.poly([(24, 92), (152, 92), (160, 158), (32, 158)], FILL)
    s.line([(48, 108), (138, 108)], INK, 5)
    s.line([(50, 126), (140, 126)], INK, 5)
    s.poly([(160, 112), (200, 112), (230, 142), (232, 170), (160, 170)], FILL)
    s.poly([(172, 120), (198, 120), (218, 142), (172, 142)], DETAIL)
    s.rect(24, 156, 232, 176, FILL, r=6)
    for x in (62, 118, 200):
        s.circle(x, 186, 24, FILL)
        s.circle(x, 186, 9, INK)
    return _finish(s)


def shovels():
    """Çapraz iki kürek."""
    s = Sprite(S, S)
    for flip in (1, -1):
        cx = 128
        x0, x1 = cx - flip * 78, cx + flip * 66
        s.line([(x0, 60), (x1, 196)], FILL, 16)
        # sap tutamağı
        s.rect(min(x0, x0 - flip * 24) - 4, 40, max(x0, x0 - flip * 24) + 20, 58, FILL, r=8)
        # kürek ağzı
        bx, by = x1, 196
        s.poly([(bx - 22, by - 24), (bx + 22, by - 24), (bx + 24, by + 10), (bx, by + 34),
                (bx - 24, by + 10)], FILL)
    return _finish(s)


def crane():
    """Kule vinç."""
    s = Sprite(S, S)
    s.rect(84, 60, 108, 216, FILL)
    for y in range(76, 210, 26):
        s.line([(86, y), (106, y + 22)], INK, 4, cap=False)
    s.rect(28, 56, 236, 76, FILL)
    for x in range(118, 230, 22):
        s.line([(x, 58), (x + 16, 74)], INK, 4, cap=False)
    s.rect(32, 76, 64, 104, DETAIL)
    s.poly([(96, 22), (112, 58), (80, 58)], FILL)
    s.line([(200, 76), (200, 150)], INK, 4)
    s.rect(186, 150, 214, 170, FILL, r=4)
    s.rect(60, 210, 132, 226, FILL, r=4)
    return _finish(s)


def skyscraper():
    """Gökdelen ve yan bina."""
    s = Sprite(S, S)
    s.rect(96, 36, 160, 220, FILL)
    s.rect(160, 100, 214, 220, FILL)
    s.rect(42, 130, 96, 220, FILL)
    for y in range(52, 210, 22):
        s.rect(106, y, 122, y + 12, INK)
        s.rect(134, y, 150, y + 12, INK)
    for y in range(116, 210, 22):
        s.rect(172, y, 202, y + 10, DETAIL)
    for y in range(144, 210, 22):
        s.rect(54, y, 84, y + 10, DETAIL)
    s.line([(128, 14), (128, 36)], FILL, 8)
    return _finish(s)


def bolt():
    """Yıldırım (hız)."""
    s = Sprite(S, S)
    s.poly([(150, 20), (62, 140), (118, 140), (96, 236), (196, 104), (138, 104), (170, 20)], FILL)
    s.poly([(150, 34), (156, 34), (128, 112), (122, 112)], DETAIL)
    return _finish(s)


def bricks():
    """Tuğla duvar."""
    s = Sprite(S, S)
    s.rect(30, 58, 226, 202, FILL, r=8)
    rows = [58, 94, 130, 166, 202]
    for i, y in enumerate(rows[1:-1]):
        s.line([(30, y), (226, y)], INK, LW, cap=False)
    for i in range(4):
        y0, y1 = rows[i], rows[i + 1]
        xs = (96, 160) if i % 2 == 0 else (64, 128, 192)
        for x in xs:
            s.line([(x, y0), (x, y1)], INK, LW, cap=False)
    s.rect(100, 98, 156, 126, DETAIL)
    return _finish(s)


def pickaxe():
    """Kazma."""
    s = Sprite(S, S)
    s.line([(76, 222), (170, 74)], FILL, 18)
    pts = []
    for i in range(15):
        a = math.radians(200 + i * (140 / 14))
        pts.append((160 + 110 * math.cos(a) * 0.9, 150 + 110 * math.sin(a) * 0.9))
    inner = []
    for i in range(15):
        a = math.radians(340 - i * (140 / 14))
        inner.append((160 + 84 * math.cos(a) * 0.9, 164 + 84 * math.sin(a) * 0.9))
    s.poly(pts + inner, FILL)
    s.rect(156, 54, 188, 92, DETAIL, r=6)
    return _finish(s)


def cone():
    """Trafik dubası."""
    s = Sprite(S, S)
    s.poly([(112, 28), (144, 28), (196, 196), (60, 196)], FILL)
    s.poly([(100, 74), (156, 74), (166, 108), (90, 108)], DETAIL)
    s.poly([(82, 138), (174, 138), (184, 170), (72, 170)], DETAIL)
    s.rect(30, 192, 226, 220, FILL, r=8)
    return _finish(s)


def crown():
    """Taç (patron)."""
    s = Sprite(S, S)
    s.poly([(36, 84), (86, 132), (128, 52), (170, 132), (220, 84), (204, 190), (52, 190)], FILL)
    s.rect(46, 184, 210, 214, FILL, r=8)
    for x, y in ((36, 76), (128, 44), (220, 76)):
        s.circle(x, y, 14, FILL)
    for x in (86, 128, 170):
        s.circle(x, 199, 8, INK)
    s.poly(regular(128, 150, 18, 4, 45), DETAIL)
    return _finish(s)


def hex_nut():
    """Altıgen somun + cıvata."""
    s = Sprite(S, S)
    s.poly(regular(128, 128, 104, 6, 30), FILL)
    s.poly(regular(128, 128, 76, 6, 30), DETAIL)
    s.circle(128, 128, 40, INK)
    s.circle(128, 128, 26, FILL)
    return _finish(s)


def road():
    """Perspektif yol."""
    s = Sprite(S, S)
    s.poly([(104, 40), (152, 40), (232, 216), (24, 216)], FILL)
    for y0, y1, w0, w1 in ((52, 82, 4, 6), (100, 140, 7, 10), (160, 206, 11, 15)):
        s.poly([(128 - w0, y0), (128 + w0, y0), (128 + w1, y1), (128 - w1, y1)], INK)
    s.line([(104, 40), (24, 216)], DETAIL, 6, cap=False)
    s.line([(152, 40), (232, 216)], DETAIL, 6, cap=False)
    return _finish(s)


LOGOS = [
    bucket, hard_hat, mountain, gear, shield, star_badge, excavator, dump_truck,
    shovels, crane, skyscraper, bolt, bricks, pickaxe, cone, crown, hex_nut, road,
]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for i, fn in enumerate(LOGOS):
        fn().save(OUT / f"logo_{i}.png")
    print(f"{len(LOGOS)} logo -> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

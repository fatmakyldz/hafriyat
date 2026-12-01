#!/usr/bin/env python3
"""Ajan 5 — oyun sprite'larını üretir (assets/sprites/*.png).

Kullanım:  python3 tool/art/make_sprites.py   (deterministik; tekrar çalıştırılabilir)

Üslup (HAFRIYAT_PATRONU.md Bölüm 6 ve 12): yandan görünüş, düz renk, kalın koyu kontur,
şeffaf zemin, Bölüm 6 paleti. 3D yok.

ÖNEMLİ — sahne sprite'ları lib/site/scene/site_game.dart'ta bir dikdörtgene GERİLEREK
çizilir; her sprite'ın en/boy oranı o dikdörtgene göre seçildi (site_tokens.dart):
  exc_body   0.30h × 0.14h  (excBodyW × (excBodyH − excTrackH)) → 2.143; boom pivotu
             gövdenin (0.30, 0.18·0.20/0.14 = 0.257) noktası. Altındaki palet kodda
             asfalt dikdörtgen olarak çizilir; gövde altı palet üst şeridiyle birleşir.
  exc_boom   uzunluk × 0.055h; pivot SOL-ORTA, kol eklemi SAĞ-ORTA. Uzunluk 0.36h ×
             (0.6…1) kısalma → oran 3.9…6.5; tasarım düz çubuk (sıkışınca bozulmaz).
  exc_arm    0.40h × 0.045h → 8.89; pivot sol-orta, kova eklemi sağ-orta.
  exc_bucket kare; pivot sol-orta.
  truck      0.46h × 0.17h → 2.706; kabin solda (genişliğin %28'i), alt kenar yol
             yüzeyi (tekerlekler resmin içinde). Yük yığını kasanın üstünde (kod çizer).
  golden_bucket genişlik × 0.75; sap kodda yay olarak çizilir.
  sky, ground_top, soil_tile sahne genişliğine gerilir (oran cihaza göre 3…8): yalnızca
  yatay bantlar / yatay lekeler — gerilince değişmez.
"""
import math
import pathlib
import random
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from art_lib import *  # noqa: E402,F401,F403

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "sprites"

OL = 4  # dış kontur (px, çıktı)


# ═════════════════════════════════ SAHNE ═════════════════════════════════

def sky():
    # Yalnızca yatay bantlar: her en/boy oranına gerilebilir.
    w, h = 32, 512
    s = Sprite(w, h)
    top, low = (0x7F, 0xA8, 0xC2), (0xD4, 0xE2, 0xE6)
    bands = 7
    for i in range(bands):
        c = mix(top, low, i / (bands - 1))
        y0 = h * (i / bands) ** 0.8
        s.rect(0, y0, w, h, c)
    # ufukta pus
    s.rect(0, h * 0.90, w, h, mix(low, OFFWHITE, 0.5))
    return s


def ground_top():
    # Zeminin üst şeridi: sıkıştırılmış toprak/çakıl; yatay bantlar.
    w, h = 32, 48
    s = Sprite(w, h)
    s.rect(0, 0, w, h, mix(SOIL_L, OFFWHITE, 0.18))
    s.rect(0, 0, w, 6, mix(SOIL_L, OFFWHITE, 0.42))
    s.rect(0, 6, w, 9, mix(SOIL_L, OFFWHITE, 0.30))
    s.rect(0, h * 0.55, w, h * 0.62, mix(SOIL_L, OFFWHITE, 0.08))
    s.rect(0, h - 5, w, h, SOIL_L)
    return s


def soil_tile():
    # Açık toprak katmanı: yatay katmanlar + yatay çakıl lekeleri (gerilince bozulmaz).
    # Sahnedeki dikdörtgen ≈ w × 0.26h (telefonda ~7:1, tablette ~4:1) → 6:1 tasarım.
    w, h = 1152, 192
    s = Sprite(w, h)
    rng = random.Random(7)
    s.rect(0, 0, w, h, SOIL_L)
    s.rect(0, h * 0.30, w, h * 0.36, mix(SOIL_L, SOIL_D, 0.18))
    s.rect(0, h * 0.62, w, h * 0.70, mix(SOIL_L, SOIL_D, 0.25))
    s.rect(0, h * 0.86, w, h, mix(SOIL_L, SOIL_D, 0.45))
    for _ in range(120):
        x = rng.uniform(0, w)
        y = rng.uniform(6, h - 6)
        rw = rng.uniform(5, 16)
        rh = rng.uniform(2.2, 4.2)
        c = rng.choice([mix(SOIL_L, SOIL_D, 0.55), mix(SOIL_L, OFFWHITE, 0.25),
                        mix(SOIL_L, STEEL, 0.5)])
        for dx in (-w, 0, w):  # yatay döşenebilir
            s.ellipse(x + dx, y, rw, rh, c)
    return s


def rock_tile():
    # Kaya damarı dokusu (kodda henüz kullanılmıyor): kare, iki yönde döşenebilir.
    n = 256
    s = Sprite(n, n)
    rng = random.Random(11)
    s.rect(0, 0, n, n, mix(SOIL_D, ASPHALT, 0.3))
    stones = []
    for _ in range(26):
        stones.append((rng.uniform(0, n), rng.uniform(0, n), rng.uniform(16, 34),
                       rng.randint(5, 8), rng.uniform(0, 360),
                       rng.choice([STEEL, STEEL_D, mix(STEEL, SOIL_L, 0.35)])))
    for x, y, r, k, rot, c in stones:
        for dx in (-n, 0, n):
            for dy in (-n, 0, n):
                pts = regular(x + dx, y + dy, r, k, rot)
                s.poly(pts, c, INK, 3)
                s.line([(x + dx - r * 0.45, y + dy - r * 0.35),
                        (x + dx + r * 0.1, y + dy - r * 0.55)], light(c, 0.35), 3)
    return s


# ═══════════════════════════════ EKSKAVATÖR ══════════════════════════════
# Parça boyutları (çıktı px). Oranlar site_tokens.dart'tan, bkz. modül başı.
BODY_W, BODY_H = 450, 210
BOOM_W, BOOM_H = 576, 88
ARM_W, ARM_H = 640, 72
BUCKET_N = 192
BOOM_PIVOT = (0.30 * BODY_W, 0.18 * 0.20 / 0.14 * BODY_H)  # (135, 54)


def exc_body(color=YELLOW, cw_scale=1.0):
    W, H = BODY_W, BODY_H
    s = Sprite(W, H)
    px, py = BOOM_PIVOT
    # Palet üst şeridi (kodun asfalt palet dikdörtgeniyle birleşir).
    s.rect(4, 180, W - 4, H + 40, ASPHALT, INK, 3, r=26)
    for x in range(26, W - 20, 26):
        s.rect(x, 182, x + 10, 189, (0x3C, 0x3E, 0x44))
    # Gövde şasesi + döner tabla
    s.rect(130, 164, 340, 182, STEEL_D, INK, 3)
    s.rect(8, 146, W - 6, 168, ANTHRACITE, INK, 3, r=4)
    # Karşı ağırlık
    cw_top = 70 - 18 * (cw_scale - 1)
    s.rect(322, cw_top, W - 6, 152, dark(color, 0.12), INK, 3, r=28)
    s.line([(338, cw_top + 26), (W - 22, cw_top + 26)], light(color, 0.3), 5)
    # Motor kaputu
    s.rect(150, 60, 336, 152, color, INK, 3, r=10)
    for x in range(252, 324, 16):
        s.rect(x, 80, x + 7, 120, dark(color, 0.45), r=3)
    s.rect(214, 26, 228, 62, STEEL_D, INK, 3)  # egzoz
    s.rect(210, 20, 232, 30, STEEL, INK, 3, r=3)
    # Kabin
    s.poly([(10, 46), (24, 6), (122, 6), (128, 40), (128, 150), (10, 150)], color, INK, 3)
    s.poly([(24, 20), (112, 20), (116, 96), (20, 96)], GLASS, INK, 3)
    s.poly([(34, 22), (56, 22), (34, 60)], GLASS_HI)
    s.line([(74, 104), (74, 146)], dark(color, 0.35), 3, cap=False)
    s.rect(84, 116, 104, 122, dark(color, 0.45), r=2)
    # Bom ayağı kulesi + pim
    s.poly([(px - 32, py - 26), (px + 30, py - 26), (px + 48, 150), (px - 22, 150)],
           dark(color, 0.12), INK, 3)
    s.circle(px, py, 20, STEEL, INK, 3)
    s.circle(px, py, 7, INK)
    s.outline(OL)
    return s


def _bar(W, H, r0, r1, color, shade, cyl):
    """Uçları yuvarlak, ortası kalın çubuk (bom/kol). Pivot sol-orta, eklem sağ-orta."""
    s = Sprite(W, H)
    cy = H / 2
    m = OL + 1
    x0, x1 = m + r0, W - m - r1
    half = H / 2 - m
    body = [(x0, cy - r0), ((x0 + x1) * 0.45, cy - half), (x1, cy - r1),
            (x1, cy + r1), ((x0 + x1) * 0.45, cy + half), (x0, cy + r0)]
    s.poly(body, color)
    s.circle(x0, cy, r0, color)
    s.circle(x1, cy, r1, color)
    # alt yarı gölge
    sh = s.layer()
    sh.rect(0, cy + half * 0.35, W, H, shade)
    sh.clip_to(s)
    s.paste(sh)
    if cyl:
        a, b, c = cyl
        s.inked_line([(a, cy), (b, cy)], STEEL_D, H * 0.26)
        s.inked_line([(b, cy), (c, cy)], STEEL_L, H * 0.13)
    for x, r in ((x0, r0), (x1, r1)):
        s.circle(x, cy, r * 0.55, STEEL, INK, 3)
        s.circle(x, cy, r * 0.2, INK)
    s.outline(OL)
    return s


def exc_boom(color=YELLOW):
    return _bar(BOOM_W, BOOM_H, 34, 28, color, dark(color, 0.12), (110, 290, 470))


def exc_arm(color=YELLOW):
    return _bar(ARM_W, ARM_H, 27, 22, color, dark(color, 0.12), (90, 260, 420))


def exc_bucket():
    n = BUCKET_N
    s = Sprite(n, n)
    cy = n / 2
    shell = [(16, cy - 20), (52, cy - 56), (104, cy - 70), (150, cy - 56), (176, cy - 18),
             (178, cy + 30), (166, cy + 64), (120, cy + 50), (60, cy + 30), (22, cy + 14)]
    s.poly(shell, STEEL)
    s.poly([(70, cy + 22), (118, cy + 36), (156, cy + 50), (160, cy + 6), (140, cy - 30),
            (100, cy - 40), (66, cy - 18)], STEEL_D)  # iç
    s.poly([(52, cy - 56), (104, cy - 70), (150, cy - 56), (140, cy - 44), (104, cy - 56),
            (60, cy - 44)], STEEL_L)
    # dişler
    for i in range(3):
        bx = 168 - i * 20
        by = cy + 62 - i * 6
        s.poly([(bx - 8, by - 6), (bx + 10, by - 2), (bx + 6, by + 16)], OFFWHITE, INK, 3)
    s.circle(22, cy, 16, STEEL, INK, 3)  # pim kulağı (pivot sol-orta)
    s.circle(22, cy, 6, INK)
    s.outline(OL)
    return s


def track(s, x0, x1, y0, y1, wheels=5):
    """Tam palet (yandan): asfalt kuşak, çelik makaralar."""
    r = (y1 - y0) / 2
    s.rect(x0, y0, x1, y1, ASPHALT, INK, 3, r=r)
    for k in range(int((x1 - x0) / 22)):
        x = x0 + 14 + k * 22
        s.rect(x, y0 + 2, x + 8, y0 + 8, (0x3C, 0x3E, 0x44))
        s.rect(x, y1 - 8, x + 8, y1 - 2, (0x3C, 0x3E, 0x44))
    s.rect(x0 + r * 0.6, y0 + r * 0.45, x1 - r * 0.6, y1 - r * 0.45, STEEL_D, INK, 2, r=r * 0.4)
    s.circle(x0 + r, (y0 + y1) / 2, r * 0.62, STEEL, INK, 3)
    s.circle(x1 - r, (y0 + y1) / 2, r * 0.62, STEEL, INK, 3)
    for i in range(1, wheels - 1):
        x = x0 + r + (x1 - x0 - 2 * r) * i / (wheels - 1)
        s.circle(x, y1 - r * 0.55, r * 0.3, STEEL_L, INK, 2)


def excavator_full(size_scale, cw_scale, W=560, H=320):
    """Filo kartı için tam ekskavatör: sahnedeki parçalarla aynı çizim, sabit kazı pozu.
    Bom/kol burada sahnedekinden kalın çizilir (küçük kartta okunsun diye)."""
    s = Sprite(W, H)
    bw = 290 * size_scale
    sc = bw / BODY_W
    bh = BODY_H * sc
    ground = H - OL - 2
    track_h = 0.26 * bh + 18 * sc
    left = W - bw - 14
    t = Sprite(W, H)
    track(t, left + 4, left + bw - 4, ground - track_h, ground, wheels=5)
    t.outline(OL)
    s.paste(t)
    body = exc_body(cw_scale=cw_scale)
    body_top = ground - track_h - bh + 30 * sc
    big = body.big().resize((round(BODY_W * sc * SS), round(BODY_H * sc * SS)), Image.LANCZOS)
    s.img.alpha_composite(big, (round(left * SS), round(body_top * SS)))
    pv = (left + BOOM_PIVOT[0] * sc, body_top + BOOM_PIVOT[1] * sc)
    boom_len, arm_len, bk = 0.78 * bw, 0.62 * bw, 0.30 * bw
    a_boom, a_arm, a_bucket = math.radians(-132), math.radians(104), math.radians(150)
    bx, by = pv[0] + boom_len * math.cos(a_boom), pv[1] + boom_len * math.sin(a_boom)
    ax, ay = bx + arm_len * math.cos(a_arm), by + arm_len * math.sin(a_arm)

    def part(sp, length, thick):
        return sp.big().resize((round(length * SS), round(thick * SS)), Image.LANCZOS)

    boom = part(exc_boom(), boom_len, 0.15 * bw)
    arm = part(exc_arm(), arm_len, 0.11 * bw)
    bucket = part(exc_bucket(), bk, bk)
    rot_paste(s, arm, (0, 0.055 * bw), (bx, by), a_arm)
    rot_paste(s, boom, (0, 0.075 * bw), pv, a_boom)
    rot_paste(s, bucket, (0, bk / 2), (ax, ay), a_bucket)
    return s


# ═══════════════════════════════ KAMYON ══════════════════════════════════
TRUCK_W, TRUCK_H = 432, 160  # 0.46 : 0.17


def wheel(s, cx, cy, r):
    s.circle(cx, cy, r, ASPHALT, INK, 3)
    s.circle(cx, cy, r * 0.55, STEEL, INK, 3)
    s.circle(cx, cy, r * 0.2, STEEL_D)
    for i in range(5):
        a = math.radians(i * 72 - 90)
        s.circle(cx + r * 0.38 * math.cos(a), cy + r * 0.38 * math.sin(a), r * 0.06, STEEL_D)


def dump_cab(s, x0, x1, y0, y1, color=OFFWHITE, stripe=YELLOW):
    """Sola bakan kamyon kabini: x0 ön tampon."""
    w = x1 - x0
    s.poly([(x0 + 6, y0 + 0.30 * (y1 - y0)), (x0 + 0.22 * w, y0), (x1, y0), (x1, y1),
            (x0, y1), (x0, y0 + 0.36 * (y1 - y0))], color, INK, 3)
    s.poly([(x0 + 0.26 * w, y0 + 10), (x1 - 12, y0 + 10), (x1 - 12, y0 + 0.42 * (y1 - y0)),
            (x0 + 0.12 * w, y0 + 0.42 * (y1 - y0))], GLASS, INK, 3)
    s.poly([(x0 + 0.32 * w, y0 + 12), (x0 + 0.46 * w, y0 + 12),
            (x0 + 0.26 * w, y0 + 0.40 * (y1 - y0))], GLASS_HI)
    sy = y0 + 0.56 * (y1 - y0)
    s.rect(x0 + 2, sy, x1 - 2, sy + 10, stripe)
    s.rect(x0 - 2, y1 - 18, x0 + 0.3 * w, y1 - 2, STEEL, INK, 3, r=3)  # tampon
    s.rect(x0 + 2, y1 - 34, x0 + 16, y1 - 24, (0xFF, 0xE6, 0x8A), INK, 2, r=2)  # far
    s.line([(x0 + 0.62 * w, sy + 16), (x0 + 0.62 * w, y1 - 8)], dark(color, 0.3), 3, cap=False)


def dump_bed(s, x0, x1, y0, y1, color=WARN):
    w = x1 - x0
    s.poly([(x0, y0), (x1, y0), (x1 - 8, y1), (x0 + 0.08 * w, y1)], color, INK, 3)
    s.rect(x0 + 2, y0 + 2, x1 - 2, y0 + 12, light(color, 0.25))
    for i in range(1, 5):
        x = x0 + w * i / 5
        s.line([(x, y0 + 16), (x - 2, y1 - 6)], dark(color, 0.2), 6, cap=False)
    s.line([(x0 + 0.06 * w, (y0 + y1) / 2 + 6), (x1 - 6, (y0 + y1) / 2 + 6)], dark(color, 0.2), 5,
           cap=False)


def truck(W=TRUCK_W, H=TRUCK_H):
    s = Sprite(W, H)
    cab_w = 0.28 * W
    r = 0.22 * H
    m = OL + 1
    wy = H - m - r
    # şase
    s.rect(m + 10, wy - 22, W - m - 6, wy + 2, ANTHRACITE, INK, 3)
    # kasa (üst kenarı resmin üstü: yük yığını kodda kasanın üstüne çizilir)
    dump_bed(s, cab_w + 4, W - m, m, wy - 18)
    # kabin koruma siperi
    s.poly([(cab_w - 18, m + 4), (cab_w + 8, m), (cab_w + 8, m + 14), (cab_w - 18, m + 14)],
           WARN, INK, 3)
    dump_cab(s, m + 2, cab_w + 2, m + 16, wy + 4)
    wheel(s, cab_w / 2, wy, r)
    wheel(s, W - cab_w / 2 - r * 1.05, wy, r)
    wheel(s, W - cab_w / 2 + r * 1.05 - 6, wy, r)
    s.outline(OL)
    return s


def tir(W=640, H=176):
    """Hafriyat çekicisi + damperli dorse (sola bakar)."""
    s = Sprite(W, H)
    m = OL + 1
    r = 30
    wy = H - m - r
    s.rect(m + 10, wy - 22, W - m - 4, wy + 2, ANTHRACITE, INK, 3)
    dump_bed(s, 170, W - m, m + 4, wy - 18, color=STEEL_L)
    s.rect(150, wy - 34, 190, wy - 18, STEEL_D, INK, 3)  # beşinci teker
    dump_cab(s, m + 2, 150, m + 18, wy + 4, color=WARN, stripe=OFFWHITE)
    s.rect(130, m + 20, 146, wy - 30, STEEL_D, INK, 3)  # egzoz
    for x in (62, 190, 254, 460, 526, 592):
        wheel(s, x, wy, r)
    s.outline(OL)
    return s


def loader(W=480, H=280):
    """Lastikli yükleyici (kepçe önde, solda)."""
    s = Sprite(W, H)
    m = OL + 1
    r = 58
    wy = H - m - r
    # kol + kova
    s.inked_line([(250, 150), (110, 120)], YELLOW_DARK, 26)
    s.inked_line([(250, 120), (150, 92)], STEEL_D, 12)
    s.poly([(30, 70), (120, 70), (128, 150), (60, 176), (18, 150)], STEEL, INK, 3)
    s.poly([(36, 84), (110, 82), (114, 140), (60, 160), (30, 140)], STEEL_D)
    s.line([(18, 150), (60, 176)], OFFWHITE, 6, cap=False)
    # gövde
    s.rect(170, 128, W - m - 6, wy + 10, YELLOW, INK, 3, r=12)
    s.rect(330, 96, W - m - 2, 170, YELLOW_DARK, INK, 3, r=18)  # motor/karşı ağırlık
    for x in range(352, 440, 16):
        s.rect(x, 112, x + 7, 150, dark(YELLOW, 0.45), r=3)
    # kabin
    s.poly([(220, 130), (226, m + 6), (322, m + 6), (330, 130)], YELLOW, INK, 3)
    s.poly([(236, m + 20), (312, m + 20), (316, 104), (234, 104)], GLASS, INK, 3)
    s.poly([(246, m + 22), (268, m + 22), (246, 64)], GLASS_HI)
    for x in (150, 380):
        wheel(s, x, wy, r)
        s.arc(x, wy, r + 10, 180, 360, YELLOW_DARK, 10)
    s.outline(OL)
    return s


def dozer(W=480, H=260):
    """Paletli dozer (bıçak solda)."""
    s = Sprite(W, H)
    m = OL + 1
    t = Sprite(W, H)
    track(t, 90, W - 40, H - m - 70, H - m, wheels=6)
    s.paste(t)
    # bıçak + itme kolu
    s.inked_line([(150, H - 60), (60, H - 90)], YELLOW_DARK, 20)
    s.poly([(18, 70), (56, 60), (64, H - m - 4), (14, H - m - 10), (30, 160)], YELLOW, INK, 3)
    s.line([(14, H - m - 10), (64, H - m - 4)], OFFWHITE, 7, cap=False)
    # gövde
    s.rect(110, 120, W - 70, H - 72, YELLOW, INK, 3, r=10)
    for x in range(140, 230, 16):
        s.rect(x, 138, x + 7, 170, dark(YELLOW, 0.45), r=3)
    s.rect(180, 96, 194, 124, STEEL_D, INK, 3)
    s.poly([(250, 124), (258, m + 10), (360, m + 10), (368, 124)], YELLOW, INK, 3)
    s.poly([(268, m + 24), (350, m + 24), (352, 104), (266, 104)], GLASS, INK, 3)
    s.poly([(278, m + 26), (300, m + 26), (278, 70)], GLASS_HI)
    # ripper
    s.inked_line([(W - 70, 150), (W - 22, 170)], STEEL_D, 14)
    s.poly([(W - 34, 160), (W - 18, 160), (W - 22, H - 30), (W - 32, H - 36)], STEEL, INK, 3)
    s.outline(OL)
    return s


# ═════════════════════════════ ALTIN KOVA ════════════════════════════════

def golden_bucket(W=192, H=144):
    # Kodda genişlik × 0.75'lik dikdörtgene çizilir; sap yayı uçları üst köşelerin
    # biraz üstünde biter → ağız tam genişlikte.
    s = Sprite(W, H)
    m = OL + 1
    gold, gold_d, gold_l = YELLOW, YELLOW_DARK, (0xFF, 0xE3, 0x7A)
    s.poly([(m + 8, m + 16), (W - m - 8, m + 16), (W - m - 28, H - m), (m + 28, H - m)], gold)
    sh = s.layer()
    sh.rect(W * 0.62, 0, W, H, gold_d)
    sh.clip_to(s)
    s.paste(sh)
    s.rect(m + 28, H * 0.55, W - m - 28, H * 0.62, gold_d)
    s.ellipse(W / 2, m + 16, W / 2 - m, 14, gold_l, INK, 3)
    s.ellipse(W / 2, m + 18, W / 2 - m - 14, 7, gold_d)
    s.poly([(m + 36, m + 34), (m + 54, m + 34), (m + 60, H - m - 12), (m + 44, H - m - 12)], gold_l)
    s.poly(star(W * 0.68, H * 0.44, 18, 7, 4, -90), WHITE)
    s.poly(star(W * 0.38, H * 0.78, 9, 3.5, 4, -90), WHITE)
    s.outline(OL)
    return s


def money():
    """Para simgesi: üstünde ₺ olan altın sikke (tek başına ya da yığın)."""
    n = 128
    s = Sprite(n, n)
    c = n / 2
    s.circle(c, c + 6, 54, YELLOW_DARK)
    s.circle(c, c, 54, YELLOW)
    s.circle(c, c, 42, YELLOW_DARK)
    s.circle(c, c - 2, 40, YELLOW)
    _lira(s, c, c, 34, INK)
    s.arc(c, c, 48, 200, 250, (0xFF, 0xE3, 0x7A), 6)
    s.outline(OL)
    return s


def _lira(s, cx, cy, h, color):
    """₺ işareti (yazı tipi gerektirmesin diye çizgiyle)."""
    lw = h * 0.16
    x = cx - h * 0.12
    s.line([(x, cy - h * 0.5), (x, cy + h * 0.45)], color, lw)
    s.line([(x - h * 0.22, cy - h * 0.02), (x + h * 0.26, cy - h * 0.22)], color, lw * 0.85)
    s.line([(x - h * 0.22, cy + h * 0.2), (x + h * 0.26, cy)], color, lw * 0.85)
    s.arc(x, cy - h * 0.05, h * 0.5, 0, 90, color, lw)
    s.line([(x, cy + h * 0.45), (x + h * 0.18, cy + h * 0.45)], color, lw)


# ═════════════════════════════ ŞANS KARTLARI ═════════════════════════════
CARD = 192


def card_extra_work():
    s = Sprite(CARD, CARD)
    s.rect(38, 26, 150, 170, OFFWHITE, INK, 4, r=10)
    s.rect(70, 16, 118, 40, STEEL, INK, 4, r=6)
    for i, y in enumerate((64, 88, 112)):
        s.line([(58, y), (130 - i * 14, y)], STEEL, 7)
    s.circle(138, 138, 34, GREEN, INK, 4)
    s.line([(138, 118), (138, 158)], WHITE, 10)
    s.line([(118, 138), (158, 138)], WHITE, 10)
    s.outline(OL)
    return s


def card_rush_bonus():
    s = Sprite(CARD, CARD)
    s.rect(84, 14, 108, 34, STEEL, INK, 4, r=4)
    s.circle(96, 106, 70, OFFWHITE, INK, 5)
    s.circle(96, 106, 56, (0xFF, 0xF3, 0xD0))
    s.pie(96, 106, 56, -90, 20, (0xFF, 0xD9, 0x6A))
    s.line([(96, 106), (96, 62)], INK, 7)
    s.line([(96, 106), (126, 116)], INK, 7)
    s.poly([(150, 36), (176, 36), (160, 70), (182, 70), (138, 128), (150, 82), (130, 82)], YELLOW,
           INK, 4)
    s.outline(OL)
    return s


def card_fill_buyer():
    s = Sprite(CARD, CARD)
    s.poly([(12, 164), (60, 82), (92, 70), (136, 108), (176, 164)], SOIL_L, INK, 4)
    s.poly([(60, 82), (92, 70), (110, 86), (74, 100)], mix(SOIL_L, OFFWHITE, 0.3))
    for x, y in ((70, 130), (110, 140), (130, 124), (92, 108)):
        s.ellipse(x, y, 8, 4, SOIL_D)
    s.circle(140, 62, 38, YELLOW, INK, 4)
    s.circle(140, 62, 28, YELLOW_DARK)
    _lira(s, 140, 62, 34, INK)
    s.outline(OL)
    return s


def card_rock_vein():
    s = Sprite(CARD, CARD)
    s.poly([(16, 150), (40, 70), (96, 34), (154, 56), (178, 132), (138, 172), (48, 172)], STEEL,
           INK, 4)
    s.poly([(40, 70), (96, 34), (154, 56), (110, 66), (60, 96)], STEEL_L)
    s.line([(40, 128), (80, 108), (104, 126), (150, 98)], YELLOW, 10)
    s.line([(40, 128), (80, 108), (104, 126), (150, 98)], (0xFF, 0xE3, 0x7A), 4)
    for pts in (regular(80, 108, 12, 6, 0), regular(150, 98, 10, 6, 30)):
        s.poly(pts, YELLOW, INK, 3)
    s.poly(star(120, 150, 12, 4, 4), WHITE)
    s.outline(OL)
    return s


def card_rain():
    s = Sprite(CARD, CARD)
    cloud = s.layer()
    for cx, cy, r in ((62, 92, 34), (100, 70, 44), (140, 92, 32), (96, 104, 30)):
        cloud.circle(cx, cy, r, STEEL_L)
    cloud.rect(32, 92, 168, 124, STEEL_L, r=16)
    sh = cloud.layer()
    sh.rect(0, 108, CARD, CARD, STEEL)
    sh.clip_to(cloud)
    cloud.paste(sh)
    cloud.outline(OL)
    for x, y in ((56, 146), (96, 160), (136, 146), (76, 178), (118, 178)):
        s.poly([(x, y - 18), (x + 9, y), (x, y + 8), (x - 9, y)], (0x5B, 0x9B, 0xD5), INK, 3)
    s.paste(cloud)
    s.outline(2)
    return s


def card_scrap():
    s = Sprite(CARD, CARD)
    # dişli
    teeth = []
    for i in range(16):
        a = math.radians(i * 22.5)
        r = 62 if i % 2 == 0 else 50
        for da in (-6, 6):
            b = a + math.radians(da)
            teeth.append((88 + r * math.cos(b), 92 + r * math.sin(b)))
    s.poly(teeth, (0xB0, 0x6A, 0x3A), INK, 4)
    s.circle(88, 92, 22, ASPHALT, INK, 4)
    s.circle(70, 74, 6, (0xD0, 0x8A, 0x55))
    # boru + civata
    s.poly([(110, 150), (178, 118), (186, 136), (118, 168)], STEEL, INK, 4)
    s.ellipse(182, 127, 6, 10, STEEL_D, INK, 3)
    s.poly(regular(40, 158, 18, 6, 0), STEEL_L, INK, 4)
    s.circle(40, 158, 7, STEEL_D)
    s.outline(OL)
    return s


# ═════════════════════════════ YÖNETİCİLER ═══════════════════════════════
PORTRAIT = 256


def _bust(s, shirt, hat, collar=None):
    n = PORTRAIT
    s.poly([(30, n - 6), (46, 196), (96, 176), (160, 176), (210, 196),
            (226, n - 6)], shirt, INK, 4)
    s.rect(110, 150, 146, 186, SKIN_D, INK, 4)
    if collar:
        s.poly([(96, 176), (128, 214), (160, 176), (146, 172), (128, 192), (110, 172)], collar, INK,
               3)
    s.ellipse(128, 112, 54, 60, SKIN, INK, 4)
    s.ellipse(72, 118, 10, 14, SKIN, INK, 3)
    s.ellipse(184, 118, 10, 14, SKIN, INK, 3)
    s.circle(108, 112, 6, INK)
    s.circle(148, 112, 6, INK)
    s.arc(128, 128, 22, 30, 150, INK, 5)
    if hat:
        s.pie(128, 86, 62, 180, 360, hat)
        s.arc(128, 86, 62, 180, 360, INK, 4)
        s.rect(56, 80, 200, 94, dark(hat, 0.12), INK, 4, r=6)
        s.rect(122, 26, 134, 82, light(hat, 0.3))


def manager_site_chief():
    """Şantiye şefi: beyaz baret, bıyık, telsiz."""
    s = Sprite(PORTRAIT, PORTRAIT)
    _bust(s, WARN, OFFWHITE, collar=YELLOW)
    s.poly([(100, 134), (128, 126), (156, 134), (150, 142), (128, 136), (106, 142)], ASPHALT)
    s.rect(196, 150, 226, 214, ASPHALT, INK, 4, r=6)
    s.line([(216, 150), (216, 120)], ASPHALT, 6)
    s.rect(202, 162, 220, 178, GREEN)
    s.outline(OL)
    return s


def manager_accountant():
    """Muhasebeci: gözlük, kravat, hesap makinesi."""
    s = Sprite(PORTRAIT, PORTRAIT)
    _bust(s, ANTHRACITE, None, collar=OFFWHITE)
    s.pie(128, 96, 56, 180, 360, SOIL_D)  # saç
    s.rect(72, 92, 184, 100, SOIL_D)
    s.poly([(122, 184), (134, 184), (140, 236), (128, 248), (116, 236)], GREEN, INK, 3)
    for x in (108, 148):
        s.circle(x, 112, 16, None, INK, 4)
    s.line([(124, 112), (132, 112)], INK, 4)
    s.rect(16, 176, 70, 244, STEEL_L, INK, 4, r=6)
    s.rect(24, 184, 62, 202, (0xBF, 0xE3, 0xC4))
    for i in range(3):
        for j in range(2):
            s.rect(26 + i * 12, 210 + j * 14, 34 + i * 12, 218 + j * 14, ASPHALT)
    s.outline(OL)
    return s


def manager_tender_expert():
    """İhale uzmanı: takım elbise, tokmak."""
    s = Sprite(PORTRAIT, PORTRAIT)
    _bust(s, (0x3A, 0x4A, 0x6A), None, collar=OFFWHITE)
    s.pie(128, 92, 58, 180, 360, ASPHALT)
    s.poly([(70, 92), (128, 70), (186, 92), (186, 100), (70, 100)], ASPHALT)
    s.poly([(122, 184), (134, 184), (140, 236), (128, 248), (116, 236)], RED, INK, 3)
    s.inked_line([(200, 240), (232, 176)], SOIL_L, 10)
    s.rect(206, 150, 252, 178, SOIL_D, INK, 4, r=6)
    s.outline(OL)
    return s


def manager_logistics_chief():
    """Lojistik şefi: turuncu yelek, sarı baret, pano."""
    s = Sprite(PORTRAIT, PORTRAIT)
    _bust(s, WARN, YELLOW, collar=None)
    s.rect(54, 214, 202, 224, OFFWHITE)
    s.rect(16, 168, 74, 246, SOIL_L, INK, 4, r=4)
    s.rect(24, 180, 66, 240, OFFWHITE)
    s.rect(34, 162, 56, 174, STEEL, INK, 3, r=3)
    for y in (192, 206, 220):
        s.line([(30, y), (60, y)], STEEL, 4)
    s.line([(98, 144), (158, 144)], INK, 5)  # sakal çizgisi
    s.outline(OL)
    return s


# ═════════════════════════════ SEKME SİMGELERİ ═══════════════════════════
# Beyaz silüet, şeffaf zemin: arayüz ImageIcon ile seçili/pasif renge boyar.
TAB = 144


def tab_tenders():
    s = Sprite(TAB, TAB)
    s.line([(28, 116), (78, 66)], WHITE, 16)  # sap
    s.d.polygon(Sprite._p(_rot_rect(88, 56, 84, 38, 45)), fill=(255, 255, 255, 255))  # baş
    for k in (-1, 1):  # baş bantları
        cx, cy = 88 + k * 24 * math.cos(math.radians(45)), 56 + k * 24 * math.sin(math.radians(45))
        s.d.polygon(Sprite._p(_rot_rect(cx, cy, 7, 46, 45)), fill=(0, 0, 0, 0))
    s.rect(70, 120, 136, 134, WHITE, r=5)  # örs
    return s


def _rot_rect(cx, cy, w, h, deg):
    a = math.radians(deg)
    ca, sa = math.cos(a), math.sin(a)
    pts = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    return [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in pts]


def tab_sites():
    s = Sprite(TAB, TAB)
    s.rect(56, 104, 136, 128, WHITE, r=12)
    s.rect(64, 70, 132, 100, WHITE, r=6)
    s.rect(98, 50, 128, 76, WHITE, r=5)
    s.line([(74, 76), (40, 34), (16, 76)], WHITE, 14)
    s.poly([(6, 72), (34, 72), (26, 100), (10, 96)], WHITE)
    return s


def tab_fleet():
    s = Sprite(TAB, TAB)
    s.poly([(52, 40), (138, 40), (132, 96), (52, 96)], WHITE)
    s.poly([(8, 70), (20, 50), (46, 50), (46, 104), (8, 104)], WHITE)
    s.rect(8, 94, 138, 108, WHITE)
    for x in (30, 100, 124):
        s.circle(x, 112, 15, WHITE)
    hole = Sprite(TAB, TAB)
    hole.poly([(22, 70), (28, 58), (38, 58), (38, 72)], WHITE)
    _cut(s, hole)
    return s


def _cut(s, hole):
    from PIL import ImageChops as C
    a = C.subtract(s.img.getchannel("A"), hole.img.getchannel("A"))
    s.img.putalpha(a)


def tab_workforce():
    s = Sprite(TAB, TAB)
    s.pie(72, 64, 44, 180, 360, WHITE)
    s.rect(18, 60, 126, 72, WHITE, r=6)
    s.circle(72, 82, 26, WHITE)
    s.pie(72, 150, 52, 180, 360, WHITE)
    hole = Sprite(TAB, TAB)
    hole.rect(18, 72, 126, 78, WHITE)
    _cut(s, hole)
    return s


def tab_company():
    s = Sprite(TAB, TAB)
    s.rect(24, 30, 88, 134, WHITE, r=4)
    s.rect(88, 64, 124, 134, WHITE, r=4)
    hole = Sprite(TAB, TAB)
    for i in range(2):
        for j in range(4):
            hole.rect(36 + i * 28, 42 + j * 20, 50 + i * 28, 54 + j * 20, WHITE)
    for j in range(2):
        hole.rect(100, 78 + j * 20, 112, 88 + j * 20, WHITE)
    hole.rect(48, 118, 64, 134, WHITE)
    _cut(s, hole)
    return s


def tab_dashboard():
    """Merkez: gösterge paneli — çerçeve içinde yükselen çubuklar ve trend çizgisi."""
    s = Sprite(TAB, TAB)
    s.rect(10, 18, 134, 126, WHITE, r=14)
    hole = Sprite(TAB, TAB)
    hole.rect(22, 30, 122, 114, WHITE, r=6)
    _cut(s, hole)
    for x0, top in ((32, 84), (56, 66), (80, 74), (104, 48)):
        s.rect(x0, top, x0 + 14, 104, WHITE, r=3)
    s.line([(30, 66), (56, 48), (80, 56), (114, 34)], WHITE, 7)
    return s


def tab_projects():
    """Projeler: vinç kolu altında yükselen bina (konut projesi)."""
    s = Sprite(TAB, TAB)
    s.rect(18, 22, 30, 134, WHITE)  # vinç kulesi
    s.rect(18, 22, 132, 32, WHITE)  # kol
    s.poly([(30, 22), (48, 8), (48, 22)], WHITE)  # tepe
    s.line([(104, 32), (104, 58)], WHITE, 4)  # halat
    s.rect(96, 56, 112, 64, WHITE, r=2)  # kanca yükü
    s.rect(52, 66, 126, 134, WHITE, r=4)  # bina
    hole = Sprite(TAB, TAB)
    for i in range(3):
        for j in range(3):
            hole.rect(62 + i * 22, 76 + j * 18, 74 + i * 22, 86 + j * 18, WHITE)
    hole.rect(82, 120, 96, 134, WHITE)
    _cut(s, hole)
    return s


# ═════════════════════════════ BÖLGE SİLÜETLERİ ══════════════════════════
# Yatay, yan yana döşenebilir (sol ve sağ kenar aynı yükseklikte biter).
REG_W, REG_H = 1536, 384
FAR = (0x5E, 0x66, 0x72)
NEAR = (0x3A, 0x3F, 0x48)


def _skyline(s, rng, color, base, items):
    """items: (x, w, h, kind). Kenarı aşan parçalar karşı kenarda tekrar çizilir."""
    for x, w, h, kind in items:
        for dx in (-REG_W, 0, REG_W):
            _building(s, x + dx, base, w, h, kind, color, rng)


def _building(s, x, base, w, h, kind, color, rng):
    top = base - h
    if kind == "box":
        s.rect(x, top, x + w, base, color)
    elif kind == "roof":
        s.rect(x, top + w * 0.3, x + w, base, color)
        s.poly([(x - 4, top + w * 0.3), (x + w / 2, top), (x + w + 4, top + w * 0.3)], color)
    elif kind == "tower":
        s.rect(x, top, x + w, base, color)
        s.rect(x + w * 0.35, top - h * 0.12, x + w * 0.65, top, color)
        s.rect(x + w * 0.47, top - h * 0.25, x + w * 0.53, top, color)
    elif kind == "slant":
        s.poly([(x, top + w * 0.5), (x + w, top), (x + w, base), (x, base)], color)
    elif kind == "minaret":
        s.rect(x, top, x + w, base, color)
        s.poly([(x - 2, top), (x + w / 2, top - w * 3), (x + w + 2, top)], color)
    elif kind == "dome":
        s.rect(x, top + w * 0.35, x + w, base, color)
        s.pie(x + w / 2, top + w * 0.5, w * 0.5, 180, 360, color)
    elif kind == "crane":  # liman vinci
        s.rect(x, top, x + 10, base, color)
        s.rect(x + w - 10, top, x + w, base, color)
        s.rect(x - w * 0.6, top - 14, x + w * 1.2, top, color)
        s.line([(x + w / 2, top - 14), (x + w / 2, top - 60)], color, 8, cap=False)
    elif kind == "tree":
        s.circle(x + w / 2, top + w / 2, w / 2, color)
        s.rect(x + w / 2 - 4, top + w / 2, x + w / 2 + 4, base, color)
    elif kind == "ship":
        s.poly([(x, base - h * 0.4), (x + w, base - h * 0.4), (x + w * 0.9, base), (x + w * 0.08, base)],
               color)
        s.rect(x + w * 0.65, top, x + w * 0.85, base - h * 0.4, color)
        for i in range(4):
            s.rect(x + w * 0.1 + i * w * 0.13, base - h * 0.62, x + w * 0.21 + i * w * 0.13,
                   base - h * 0.4, color)


def _hills(s, color, base, amp, waves, phase):
    pts = [(0, REG_H)]
    for i in range(0, REG_W + 1, 8):
        y = base - amp * (0.6 + 0.4 * math.sin(2 * math.pi * waves * i / REG_W + phase))
        pts.append((i, y))
    pts.append((REG_W, REG_H))
    s.poly(pts, color)


def _row(rng, n, kinds, wmin, wmax, hmin, hmax):
    items, x = [], 0.0
    step = REG_W / n
    for i in range(n):
        w = rng.uniform(wmin, wmax)
        items.append((i * step + rng.uniform(0, step - w * 0.5), w, rng.uniform(hmin, hmax),
                      rng.choice(kinds)))
    return items


def region(region_id, seed, far_kinds, near_kinds, hills=None, far_h=(90, 170),
           near_h=(60, 140), n_far=24, n_near=20, near_w=(50, 110)):
    s = Sprite(REG_W, REG_H)
    rng = random.Random(seed)
    if hills:
        _hills(s, mix(FAR, OFFWHITE, 0.15), REG_H - 60, hills, 3, seed)
    _skyline(s, rng, FAR, REG_H, _row(rng, n_far, far_kinds, 40, 90, *far_h))
    _skyline(s, rng, NEAR, REG_H, _row(rng, n_near, near_kinds, *near_w, *near_h))
    s.rect(0, REG_H - 18, REG_W, REG_H, NEAR)
    return s


def regions():
    return {
        # Kartal: tepeler, alçak yapılar, minare
        "region_kartal.png": region("kartal", 21, ["roof", "box", "minaret"], ["roof", "box", "tree"],
                                    hills=150, far_h=(50, 110), near_h=(40, 90)),
        # Pendik: liman vinçleri, gemiler
        "region_pendik.png": region("pendik", 22, ["box", "crane", "roof"], ["ship", "crane", "box"],
                                    hills=90, far_h=(70, 150), near_h=(60, 130), near_w=(70, 140)),
        # Maltepe: sahil parkı, orta katlı bloklar
        "region_maltepe.png": region("maltepe", 23, ["box", "slant", "box"], ["tree", "box", "tree"],
                                     far_h=(110, 200), near_h=(40, 100)),
        # Kadıköy: sık eski yapılar, kubbeler
        "region_kadikoy.png": region("kadikoy", 24, ["roof", "dome", "minaret", "box"],
                                     ["roof", "box", "dome"], far_h=(90, 180), near_h=(70, 150),
                                     n_far=30, n_near=26),
        # Şişli: gökdelenler
        "region_sisli.png": region("sisli", 25, ["tower", "box", "slant"], ["box", "tower", "slant"],
                                   far_h=(180, 320), near_h=(100, 220), n_far=22, n_near=18,
                                   near_w=(60, 120)),
    }


# ═════════════════════════════════ ÇIKIŞ ═════════════════════════════════

def all_sprites():
    out = {
        "sky.png": sky(),
        "ground_top.png": ground_top(),
        "soil_tile.png": soil_tile(),
        "rock_tile.png": rock_tile(),
        "exc_body.png": exc_body(),
        "exc_boom.png": exc_boom(),
        "exc_arm.png": exc_arm(),
        "exc_bucket.png": exc_bucket(),
        "truck.png": truck(),
        "tir.png": tir(),
        "excavator_20.png": excavator_full(0.80, 0.9),
        "excavator_30.png": excavator_full(0.90, 1.0),
        "excavator_50.png": excavator_full(1.00, 1.4),
        "loader.png": loader(),
        "dozer.png": dozer(),
        "golden_bucket.png": golden_bucket(),
        "money.png": money(),
        "card_extra_work.png": card_extra_work(),
        "card_rush_bonus.png": card_rush_bonus(),
        "card_fill_buyer.png": card_fill_buyer(),
        "card_rock_vein.png": card_rock_vein(),
        "card_rain.png": card_rain(),
        "card_scrap.png": card_scrap(),
        "manager_site_chief.png": manager_site_chief(),
        "manager_accountant.png": manager_accountant(),
        "manager_tender_expert.png": manager_tender_expert(),
        "manager_logistics_chief.png": manager_logistics_chief(),
        "tab_tenders.png": tab_tenders(),
        "tab_sites.png": tab_sites(),
        "tab_fleet.png": tab_fleet(),
        "tab_workforce.png": tab_workforce(),
        "tab_company.png": tab_company(),
        "tab_dashboard.png": tab_dashboard(),
        "tab_projects.png": tab_projects(),
    }
    out.update(regions())
    return out


def main():
    """Argüman verilirse yalnızca o adlarla başlayan sprite'lar yazılır
    (ör. `python3 tool/art/make_sprites.py tab_`)."""
    OUT.mkdir(parents=True, exist_ok=True)
    sprites = all_sprites()
    if len(sys.argv) > 1:
        sprites = {n: sp for n, sp in sprites.items() if n.startswith(tuple(sys.argv[1:]))}
    for name, sp in sprites.items():
        sp.save(OUT / name)
    print(f"{len(sprites)} sprite -> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

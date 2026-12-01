#!/usr/bin/env python3
"""Ajan 3 — şantiye sahnesinin zengin katman sprite'ları (assets/sprites/scene_*.png).

Kullanım:  python3 tool/art/site_scene/make_scene.py   (deterministik; tekrar çalıştırılabilir)

Üslup: Ajan 5'in art_lib.py yardımcıları (yalnızca okunur/çağrılır), yandan kesit, düz renk,
kalın koyu kontur, Bölüm 6 paleti. Dosya adları lib/site/scene/site_sprites.dart'ta tek yerde.

Sahnede nasıl çizildikleri (lib/site/scene/site_game.dart, ölçüler site_tokens.dart):
  scene_strata      toprak kesiti; yüksekliği toprak derinliğine gerilir, yatay döşenir
                    (en/boy korunur). Bantlar derinlik oranıdır: üst toprak 0–0.12, kil
                    0.12–0.32, çakıllı 0.32–0.50, kayalı 0.50–1 (çukur en fazla 0.6'ya iner).
  scene_building_*  komşu binalar (alt kenar zemin çizgisi).
  scene_crane       uzak kule vinç silüeti (saydam çizilir).
  scene_scaffold    iskele (komşu binanın önünde).
  scene_fence       şantiye çiti, yatay döşenir.
  scene_sign        şantiye levhası; yazı alanı (SIGN_FACE) boş, metni kod ARB'den yazar.
  scene_worker_*    baretli işçi: a = kürek aşağı, b = kürek yukarı, c = sevinç (bitiş).
  scene_rock / scene_root / scene_pipe  toprak içi ayrıntılar.
  scene_strata_<zemin>  işin zeminine göre kesit (Aşama 6, job.soil): soft = açık, gevşek
                    kum-toprak; clay = koyu, plastik kil; rock = sığdan başlayan belirgin kaya
                    katmanları. Ölçü ve döşeme scene_strata ile aynı.
  scene_breaker     kayalık zeminde kovanın yerine takılan hidrolik kırıcı (kol ekseninde,
                    bağlantı solda, keski ucu sağda).
"""
import math
import pathlib
import random
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
from art_lib import *  # noqa: E402,F401,F403

ROOT = pathlib.Path(__file__).resolve().parents[3]
OUT = ROOT / "assets" / "sprites"

OL = 5  # dış kontur (px, çıktı)

TOPSOIL = mix(SOIL_D, ASPHALT, 0.28)
CLAY = mix(SOIL_L, WARN, 0.10)
GRAVEL = mix(SOIL_D, STEEL, 0.22)
ROCK = mix(ANTHRACITE, SOIL_D, 0.45)
CONCRETE = (0xC9, 0xC4, 0xBA)
CONCRETE_D = (0x9E, 0x99, 0x90)
VEST = WARN
DENIM = (0x3B, 0x4A, 0x63)


# ═════════════════════════════ TOPRAK KESİTİ ═════════════════════════════

STRATA_W, STRATA_H = 1024, 512
BANDS = [0.12, 0.32, 0.50]  # bant sınırları (derinlik oranı) — site_tokens.dart ile aynı


def _wavy(y_frac, amp, waves, phase):
    w, h = STRATA_W, STRATA_H
    return [(x, h * y_frac + amp * math.sin(2 * math.pi * waves * x / w + phase))
            for x in range(0, w + 1, 8)]


def strata():
    w, h = STRATA_W, STRATA_H
    s = Sprite(w, h)
    rng = random.Random(31)
    s.rect(0, 0, w, h, ROCK)
    colors = [TOPSOIL, CLAY, GRAVEL]
    # sınırlar yukarıdan aşağı: her bant kendi alt sınırına kadar doldurulur (aşağıdan yukarı)
    for i in reversed(range(3)):
        edge = _wavy(BANDS[i], 7 + 3 * i, 2 + i, i * 1.7)
        s.poly([(0, 0), *edge, (w, 0)], colors[i])
    # bant içi çizgiler (kil: yatay damarlar)
    for k in range(5):
        y = h * (BANDS[0] + (BANDS[1] - BANDS[0]) * (k + 0.6) / 5.5)
        s.line(_wavy(y / h, 3, 3, k), mix(CLAY, SOIL_D, 0.25), 2.5, cap=False)
    # üst toprak: kökçükler ve küçük taşlar
    for _ in range(70):
        x, y = rng.uniform(0, w), rng.uniform(6, h * BANDS[0] - 8)
        for dx in (-w, 0, w):
            s.line([(x + dx, y), (x + dx + rng.uniform(-8, 8), y + rng.uniform(6, 14))],
                   mix(TOPSOIL, SOIL_L, 0.45), 2, cap=False)
    # çakıllı: yuvarlak çakıllar
    for _ in range(260):
        x = rng.uniform(0, w)
        y = rng.uniform(h * BANDS[1] + 10, h * BANDS[2] - 8)
        r = rng.uniform(3.5, 9)
        c = rng.choice([STEEL, STEEL_L, mix(STEEL, SOIL_L, 0.4), STEEL_D])
        for dx in (-w, 0, w):
            s.ellipse(x + dx, y, r * 1.25, r, c, INK, 1.6)
    # kayalı: köşeli taşlar
    for _ in range(46):
        x = rng.uniform(0, w)
        y = rng.uniform(h * BANDS[2] + 22, h - 14)
        r = rng.uniform(12, 30)
        k, rot = rng.randint(5, 7), rng.uniform(0, 360)
        c = rng.choice([STEEL_D, mix(STEEL_D, SOIL_D, 0.3), mix(STEEL, ASPHALT, 0.35)])
        for dx in (-w, 0, w):
            pts = regular(x + dx, y, r, k, rot)
            s.poly(pts, c, INK, 2.5)
            s.line([(x + dx - r * 0.4, y - r * 0.35), (x + dx + r * 0.15, y - r * 0.55)],
                   light(c, 0.3), 2.5)
    # bant sınır konturları
    for i in range(3):
        s.line(_wavy(BANDS[i], 7 + 3 * i, 2 + i, i * 1.7), INK, 3, cap=False)
    return s


# ── Zemine göre kesit (Aşama 6) ──────────────────────────────────────────

SAND = mix(SOIL_L, OFFWHITE, 0.30)
SAND_D = mix(SOIL_L, OFFWHITE, 0.12)
CLAY_D = mix(SOIL_D, RED, 0.18)
CLAY_P = mix(dark(SOIL_D, 0.15), RED, 0.12)
SLATE = mix(STEEL_D, ANTHRACITE, 0.35)
SLATE_L = mix(STEEL, SOIL_D, 0.25)


def _fill_band(s, top_edge, bottom_edge, color):
    s.poly([*top_edge, *reversed(bottom_edge)], color)


def _edge(y_frac, amp, waves, phase):
    return _wavy(y_frac, amp, waves, phase)


def strata_soft():
    # Yumuşak: açık renkli gevşek dolgu/kum, iri taneler; kaya derinde.
    w, h = STRATA_W, STRATA_H
    s = Sprite(w, h)
    rng = random.Random(41)
    s.rect(0, 0, w, h, ROCK)
    bands = [0.10, 0.42, 0.68]
    colors = [mix(TOPSOIL, SOIL_L, 0.45), SAND, mix(SAND_D, STEEL, 0.15)]
    for i in reversed(range(3)):
        s.poly([(0, 0), *_edge(bands[i], 6 + 3 * i, 2 + i, i * 1.3), (w, 0)], colors[i])
    # gevşek kum: tanecikler ve çapraz serpinti çizgileri
    for _ in range(900):
        x = rng.uniform(0, w)
        y = rng.uniform(h * bands[0] + 6, h * bands[1] - 4)
        r = rng.uniform(1.2, 3.2)
        c = rng.choice([SAND_D, light(SAND, 0.2), mix(SAND, SOIL_D, 0.3)])
        s.circle(x, y, r, c)
    for k in range(9):
        y0 = h * (bands[0] + (bands[1] - bands[0]) * (k + 0.5) / 9)
        x0 = rng.uniform(0, w)
        s.line([(x0, y0), (x0 + 120, y0 + 8)], mix(SAND, SOIL_D, 0.2), 2, cap=False)
    for _ in range(160):
        x = rng.uniform(0, w)
        y = rng.uniform(h * bands[1] + 8, h * bands[2] - 6)
        r = rng.uniform(3, 7)
        c = rng.choice([STEEL_L, STEEL, mix(STEEL, SOIL_L, 0.4)])
        s.ellipse(x, y, r * 1.2, r, c, INK, 1.4)
    for _ in range(18):
        x, y = rng.uniform(0, w), rng.uniform(h * bands[2] + 24, h - 14)
        pts = regular(x, y, rng.uniform(12, 24), rng.randint(5, 7), rng.uniform(0, 360))
        s.poly(pts, mix(STEEL_D, SOIL_D, 0.3), INK, 2.5)
    for _ in range(40):
        x, y = rng.uniform(0, w), rng.uniform(6, h * bands[0] - 6)
        s.line([(x, y), (x + rng.uniform(-6, 6), y + rng.uniform(5, 12))],
               mix(TOPSOIL, SOIL_L, 0.8), 2, cap=False)
    for i in range(3):
        s.line(_edge(bands[i], 6 + 3 * i, 2 + i, i * 1.3), INK, 3, cap=False)
    return s


def strata_clay():
    # Killi: koyu, yoğun, plastik kil; parlak sıvanmış izler, yapışkan topaklar.
    w, h = STRATA_W, STRATA_H
    s = Sprite(w, h)
    rng = random.Random(43)
    s.rect(0, 0, w, h, ROCK)
    bands = [0.09, 0.40, 0.74]
    colors = [dark(TOPSOIL, 0.1), CLAY_D, CLAY_P]
    for i in reversed(range(3)):
        s.poly([(0, 0), *_edge(bands[i], 5 + 2 * i, 1 + i, i * 2.1), (w, 0)], colors[i])
    # plastik kil: kalın, yumuşak kıvrımlı damarlar ve parlak sıvama çizgileri
    for k in range(8):
        yf = bands[0] + (bands[2] - bands[0]) * (k + 0.5) / 8
        base = CLAY_D if yf < bands[1] else CLAY_P
        s.line(_edge(yf, 5, 1.5 + (k % 3) * 0.5, k * 0.9), dark(base, 0.22), 6, cap=False)
        s.line(_edge(yf - 0.012, 4, 1.5 + (k % 3) * 0.5, k * 0.9), light(base, 0.18), 2,
               cap=False)
    for _ in range(26):
        x = rng.uniform(0, w)
        y = rng.uniform(h * bands[0] + 16, h * bands[2] - 16)
        rx, ry = rng.uniform(14, 34), rng.uniform(6, 12)
        base = CLAY_D if y < h * bands[1] else CLAY_P
        for dx in (-w, 0, w):
            s.ellipse(x + dx, y, rx, ry, dark(base, 0.12), INK, 1.6)
            s.ellipse(x + dx - rx * 0.3, y - ry * 0.35, rx * 0.35, ry * 0.25, light(base, 0.3))
    for _ in range(16):
        x, y = rng.uniform(0, w), rng.uniform(h * bands[2] + 22, h - 14)
        pts = regular(x, y, rng.uniform(12, 22), rng.randint(5, 7), rng.uniform(0, 360))
        s.poly(pts, mix(STEEL_D, SOIL_D, 0.3), INK, 2.5)
    for i in range(3):
        s.line(_edge(bands[i], 5 + 2 * i, 1 + i, i * 2.1), INK, 3, cap=False)
    return s


def strata_rock():
    # Kayalık: ince toprak örtüsünün hemen altında tabakalı kaya — belirgin katmanlar,
    # çatlaklar ve derz çizgileri.
    w, h = STRATA_W, STRATA_H
    s = Sprite(w, h)
    rng = random.Random(47)
    s.rect(0, 0, w, h, SLATE)
    top = 0.08
    layers = [top, 0.16, 0.29, 0.40, 0.55, 0.68, 0.84, 1.02]
    tones = [SLATE_L, SLATE, mix(SLATE_L, SOIL_D, 0.3), dark(SLATE, 0.1), SLATE_L,
             mix(SLATE, SOIL_D, 0.2), dark(SLATE_L, 0.12)]
    edges = [_edge(f, 4 + (i % 3) * 3, 1 + (i % 2), i * 1.9) for i, f in enumerate(layers)]
    for i in range(len(layers) - 1):
        _fill_band(s, edges[i], edges[i + 1], tones[i])
    s.poly([(0, 0), *edges[0], (w, 0)], dark(TOPSOIL, 0.05))
    # her katmanda düşey derzler ve üst kenarda açık ışık çizgisi
    for i in range(len(layers) - 1):
        y0, y1 = h * layers[i], h * min(layers[i + 1], 1.0)
        x = rng.uniform(0, 80)
        while x < w:
            jx = x + rng.uniform(-10, 10)
            s.line([(x, y0 + 4), (jx, (y0 + y1) / 2), (x + rng.uniform(-6, 6), y1 - 3)],
                   INK, 2.5, cap=False)
            x += rng.uniform(90, 190)
        s.line(_edge(layers[i] + 0.012, 4 + (i % 3) * 3, 1 + (i % 2), i * 1.9),
               light(tones[i], 0.22), 3, cap=False)
    # ince çatlaklar
    for _ in range(40):
        x, y = rng.uniform(0, w), rng.uniform(h * 0.2, h - 10)
        pts = [(x, y)]
        for _k in range(3):
            x += rng.uniform(8, 22)
            y += rng.uniform(-8, 8)
            pts.append((x, y))
        s.line(pts, dark(SLATE, 0.35), 1.8, cap=False)
    # üst örtüde çakıl
    for _ in range(50):
        x, y = rng.uniform(0, w), rng.uniform(8, h * top - 4)
        s.ellipse(x, y, rng.uniform(3, 6), rng.uniform(2, 4), STEEL, INK, 1.2)
    for e in edges[:-1]:
        s.line(e, INK, 3, cap=False)
    return s


def breaker():
    # Hidrolik kırıcı: solda kol bağlantısı (pim), ortada gövde, sağda keski.
    W, H = 384, 160
    s = Sprite(W, H)
    cy = H / 2
    s.rect(18, cy - 46, 86, cy + 46, mix(YELLOW_DARK, ASPHALT, 0.15), INK, 4, r=8)
    s.circle(44, cy, 14, STEEL_L, INK, 4)
    s.circle(44, cy, 5, ASPHALT)
    s.rect(80, cy - 40, 262, cy + 40, YELLOW, INK, 4, r=10)
    s.rect(92, cy - 30, 250, cy - 18, light(YELLOW, 0.3))
    for x in (120, 200):
        s.rect(x, cy - 44, x + 14, cy + 44, STEEL_D, INK, 3)
    s.rect(256, cy - 22, 296, cy + 22, STEEL_D, INK, 4)
    s.poly([(294, cy - 13), (350, cy - 10), (372, cy), (350, cy + 10), (294, cy + 13)],
           STEEL_L, INK, 4)
    s.line([(300, cy - 6), (352, cy - 4)], WHITE, 2.5)
    s.outline(3)
    return s


# ═══════════════════════════════ ARKA PLAN ═══════════════════════════════

def _windows(s, x0, x1, y0, y1, cols, rows, frame=CONCRETE_D, lit=None):
    gw = (x1 - x0) / cols
    gh = (y1 - y0) / rows
    for r in range(rows):
        for c in range(cols):
            wx, wy = x0 + c * gw + gw * 0.2, y0 + r * gh + gh * 0.22
            glass = GLASS if lit is None or (r * 7 + c * 3) % 5 else lit
            s.rect(wx, wy, wx + gw * 0.6, wy + gh * 0.58, glass, INK, 2.5)
            s.rect(wx + 3, wy + 3, wx + gw * 0.25, wy + gh * 0.2, GLASS_HI)


def building_a():
    # Eski apartman (komşu): 6 kat, balkonlar, çatıda su deposu.
    W, H = 400, 600
    s = Sprite(W, H)
    s.rect(30, 70, 370, H, mix(CONCRETE, SOIL_L, 0.18))
    s.rect(30, 70, 370, 92, CONCRETE_D)
    for f in range(6):
        y = 100 + f * 82
        _windows(s, 40, 360, y, y + 74, 4, 1, lit=YELLOW)
        if f % 2 == 0:
            s.rect(150, y + 58, 250, y + 70, CONCRETE_D, INK, 2.5)
            for k in range(6):
                s.line([(156 + k * 18, y + 40), (156 + k * 18, y + 58)], INK, 2, cap=False)
            s.line([(150, y + 40), (250, y + 40)], INK, 3)
    s.rect(70, 30, 150, 70, STEEL_L)  # su deposu
    s.rect(270, 44, 290, 70, STEEL)
    s.outline(OL)
    return s


def building_b():
    # Yandaki yeni blok: modern, yüksek, uzak.
    W, H = 300, 640
    s = Sprite(W, H)
    s.rect(20, 40, 280, H, mix(STEEL_L, OFFWHITE, 0.25))
    s.rect(20, 40, 280, 64, STEEL)
    for f in range(9):
        y = 80 + f * 62
        s.rect(34, y, 266, y + 40, mix(GLASS, STEEL, 0.25), INK, 2.5)
        for c in range(1, 4):
            s.line([(34 + c * 58, y), (34 + c * 58, y + 40)], INK, 2, cap=False)
        s.rect(40, y + 4, 80, y + 12, GLASS_HI)
    s.outline(OL)
    return s


def crane():
    # Kule vinç silüeti: kafes kule, bom, karşı ağırlık, kanca. Tek renk (kod saydam çizer).
    W, H = 640, 720
    s = Sprite(W, H)
    c = (0x5E, 0x66, 0x72)
    tx0, tx1 = 430, 470
    top = 110
    lw = 6
    s.line([(tx0, H), (tx0, top)], c, lw, cap=False)
    s.line([(tx1, H), (tx1, top)], c, lw, cap=False)
    y = H
    while y > top + 30:
        s.line([(tx0, y), (tx1, y - 34)], c, 3.5, cap=False)
        s.line([(tx0, y - 34), (tx1, y - 34)], c, 3.5, cap=False)
        y -= 34
    # kabin ve tepe
    s.rect(410, top - 10, 490, top + 30, c)
    s.poly([(440, top - 10), (450, 30), (460, top - 10)], c)
    # bom (sola uzanır) ve karşı kol (sağa)
    s.line([(20, top), (630, top)], c, lw, cap=False)
    s.line([(20, top + 26), (430, top + 26)], c, lw - 2, cap=False)
    x = 20
    while x < 420:
        s.line([(x, top + 26), (x + 26, top)], c, 3, cap=False)
        x += 26
    s.line([(450, 30), (40, top)], c, 3, cap=False)
    s.line([(450, 30), (620, top)], c, 3, cap=False)
    s.rect(560, top + 2, 630, top + 52, c)  # karşı ağırlık
    # araba + halat + kanca
    s.rect(150, top + 26, 186, top + 38, c)
    s.line([(168, top + 38), (168, 420)], c, 2.5, cap=False)
    s.rect(156, 420, 180, 440, c)
    s.arc(168, 452, 12, 0, 200, c, 5)
    return s


def scaffold():
    # İskele: dikmeler, yatay kuşaklar, çapraz, ahşap tahta, turuncu file.
    W, H = 200, 420
    s = Sprite(W, H)
    pipe = STEEL
    for x in (20, 100, 180):
        s.inked_line([(x, 10), (x, H - 6)], pipe, 7, 2.5)
    for k in range(5):
        y = 30 + k * 92
        s.inked_line([(14, y), (186, y)], pipe, 6, 2.5)
        s.rect(14, y - 14, 186, y - 4, SOIL_L, INK, 2.5)  # tahta
        if k < 4:
            s.inked_line([(20, y), (100, y + 92)], STEEL_L, 4, 2)
            s.inked_line([(100, y), (180, y + 92)], STEEL_L, 4, 2)
    net = s.layer()
    net.rect(104, 30, 178, 300, (*WARN, 120))
    s.paste(net)
    s.outline(3)
    return s


def fence():
    # Şantiye çiti (paneller), yatay döşenir: kenarlarda yarım dikme.
    W, H = 512, 96
    s = Sprite(W, H)
    pw = W / 4
    for i in range(4):
        x0 = i * pw
        s.rect(x0 + 4, 12, x0 + pw - 4, H - 6, ANTHRACITE, INK, 3)
        s.rect(x0 + 4, 20, x0 + pw - 4, 30, YELLOW, INK, 2.5)
        s.rect(x0 + 14, 40, x0 + pw - 14, H - 18, mix(ANTHRACITE, STEEL, 0.2))
    for x in (0, pw, 2 * pw, 3 * pw, W):
        s.rect(x - 5, 4, x + 5, H, STEEL, INK, 2.5)
    return s


SIGN_W, SIGN_H = 420, 250
SIGN_FACE = (0.07, 0.08, 0.93, 0.66)  # yazı alanı (oran) — site_tokens.dart signFace*


def sign():
    s = Sprite(SIGN_W, SIGN_H)
    x0, y0, x1, y1 = (SIGN_FACE[0] * SIGN_W, SIGN_FACE[1] * SIGN_H,
                      SIGN_FACE[2] * SIGN_W, SIGN_FACE[3] * SIGN_H)
    for x in (80, SIGN_W - 80):
        s.rect(x - 9, y1, x + 9, SIGN_H, STEEL, INK, 3)
    s.rect(x0 - 14, y0 - 14, x1 + 14, y1 + 14, YELLOW, INK, 4, r=6)
    s.rect(x0, y0, x1, y1, OFFWHITE, INK, 3)
    s.rect(x0 - 14, y1 - 4, x1 + 14, y1 + 14, YELLOW_DARK, INK, 3)
    s.outline(3)
    return s


# ═══════════════════════════════ İŞÇİLER ═════════════════════════════════

WORKER_W, WORKER_H = 120, 180


def _worker(pose):
    s = Sprite(WORKER_W, WORKER_H)
    cx = 54
    # bacaklar
    s.inked_line([(cx - 8, 112), (cx - 12, 168)], DENIM, 12, 2.5)
    s.inked_line([(cx + 8, 112), (cx + 12, 168)], DENIM, 12, 2.5)
    s.rect(cx - 22, 162, cx - 4, 174, ASPHALT, INK, 2)
    s.rect(cx + 4, 162, cx + 22, 174, ASPHALT, INK, 2)
    # kollar + kürek / bayrak
    if pose == "a":  # kürek aşağıda
        s.inked_line([(cx + 30, 40), (cx + 52, 166)], SOIL_L, 6, 2.5)
        s.poly([(cx + 44, 156), (cx + 64, 152), (cx + 66, 176), (cx + 46, 178)], STEEL, INK, 2.5)
        hands = [(cx + 36, 82), (cx + 42, 112)]
    elif pose == "b":  # kürek yukarıda
        s.inked_line([(cx + 2, 100), (cx + 44, 32)], SOIL_L, 6, 2.5)
        s.poly([(cx + 38, 26), (cx + 52, 10), (cx + 62, 24), (cx + 50, 40)], STEEL, INK, 2.5)
        hands = [(cx + 18, 78), (cx + 34, 52)]
    else:  # sevinç: kollar havada
        hands = [(cx - 34, 28), (cx + 34, 28)]
    # gövde (yelek)
    s.rect(cx - 20, 58, cx + 20, 118, VEST, INK, 3, r=6)
    s.rect(cx - 20, 82, cx + 20, 90, OFFWHITE)
    s.rect(cx - 20, 100, cx + 20, 106, OFFWHITE)
    for hx, hy in hands:
        sx = cx - 14 if hx < cx else cx + 14
        s.inked_line([(sx, 66), (hx, hy)], VEST, 10, 2.5)
        s.circle(hx, hy, 6, SKIN, INK, 2)
    # baş + baret
    s.circle(cx, 42, 15, SKIN, INK, 3)
    s.pie(cx, 36, 18, 180, 360, YELLOW)
    s.arc(cx, 36, 18, 180, 360, INK, 3)
    s.rect(cx - 24, 34, cx + 24, 40, YELLOW_DARK, INK, 2.5)
    s.circle(cx + 6, 44, 2.2, INK)
    s.outline(3)
    return s


# ═════════════════════════════ TOPRAK AYRINTI ════════════════════════════

def rock():
    s = Sprite(200, 150)
    pts = [(14, 120), (30, 54), (74, 22), (130, 18), (178, 54), (190, 112), (150, 138), (52, 140)]
    s.poly(pts, mix(STEEL, ASPHALT, 0.3))
    s.poly([(30, 54), (74, 22), (130, 18), (100, 60), (52, 74)], STEEL)
    s.poly([(130, 18), (178, 54), (190, 112), (140, 80), (100, 60)], mix(STEEL, ASPHALT, 0.15))
    s.line([(52, 74), (100, 60), (140, 80), (150, 138)], INK, 3, cap=False)
    s.line([(100, 60), (96, 128)], INK, 2.5, cap=False)
    s.outline(OL)
    return s


def root():
    s = Sprite(280, 170)
    rng = random.Random(41)
    c = mix(SOIL_D, ASPHALT, 0.15)

    def branch(x, y, a, length, lw, depth):
        if depth == 0 or lw < 2:
            return
        x2 = x + length * math.cos(a)
        y2 = y + length * math.sin(a)
        s.inked_line([(x, y), ((x + x2) / 2 + rng.uniform(-6, 6), (y + y2) / 2), (x2, y2)],
                     c, lw, 2)
        for _ in range(2):
            branch(x2, y2, a + rng.uniform(-0.7, 0.7), length * 0.68, lw * 0.62, depth - 1)

    branch(140, 0, math.pi / 2, 54, 18, 5)
    branch(140, 4, math.pi * 0.25, 46, 12, 4)
    branch(140, 4, math.pi * 0.75, 46, 12, 4)
    return s


def pipe():
    # Eski boru: paslı çelik gövde, flanş, açık uçta koyu iç.
    s = Sprite(340, 100)
    body = mix(STEEL_D, WARN, 0.22)
    s.rect(20, 22, 300, 78, body, INK, 4)
    s.rect(20, 30, 300, 40, light(body, 0.25))
    for x in (90, 200):
        s.rect(x, 14, x + 16, 86, mix(body, ASPHALT, 0.2), INK, 3)
    for x, w in ((120, 30), (240, 22)):
        s.ellipse(x, 66, w, 7, mix(WARN, SOIL_D, 0.45))
    s.ellipse(306, 50, 18, 32, ASPHALT, INK, 4)
    s.ellipse(306, 50, 10, 22, (0x0C, 0x0C, 0x0E))
    s.outline(3)
    return s


# ═════════════════════════════════ ÇIKIŞ ═════════════════════════════════

def all_sprites():
    return {
        "scene_strata.png": strata(),
        "scene_strata_soft.png": strata_soft(),
        "scene_strata_clay.png": strata_clay(),
        "scene_strata_rock.png": strata_rock(),
        "scene_breaker.png": breaker(),
        "scene_building_a.png": building_a(),
        "scene_building_b.png": building_b(),
        "scene_crane.png": crane(),
        "scene_scaffold.png": scaffold(),
        "scene_fence.png": fence(),
        "scene_sign.png": sign(),
        "scene_worker_a.png": _worker("a"),
        "scene_worker_b.png": _worker("b"),
        "scene_worker_c.png": _worker("c"),
        "scene_rock.png": rock(),
        "scene_root.png": root(),
        "scene_pipe.png": pipe(),
    }


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    sprites = all_sprites()
    for name, sp in sprites.items():
        sp.save(OUT / name)
    print(f"{len(sprites)} sahne sprite'ı -> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

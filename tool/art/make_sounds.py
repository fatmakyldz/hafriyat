#!/usr/bin/env python3
"""Ajan 5 — kısa oyun seslerini numpy ile sentezler (assets/sounds/*.wav).

Kullanım:  python3 tool/art/make_sounds.py   (deterministik; tekrar çalıştırılabilir)

Hepsi kısa, yumuşak zarflı (tık/çatırtı yok), düşük seviyeli (tepe ≈ −10 dBFS),
44.1 kHz mono 16 bit. Çalan taraf: lib/ui/feedback/app_feedback.dart.
  dig.wav   kazma: alçak "güm" + kısa toprak hışırtısı      (~0.16 sn)
  coin.wav  para: iki notalı yumuşak zil (B5 → E6)           (~0.35 sn)
  win.wav   ihale kazanma: yükselen arpej (C5 E5 G5 C6)      (~0.75 sn)
  tick.wav  eksiltme sayacı tiki: kısa tahta tık             (~0.04 sn)
  tap.wav   düğme: yumuşak "pop"                             (~0.05 sn)
"""
import pathlib
import wave

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "sounds"
SR = 44100
PEAK = 0.32  # ≈ −10 dBFS


def t_axis(sec):
    return np.arange(int(SR * sec)) / SR


def env(n, attack=0.004, release=0.02, decay=None):
    """Yumuşak giriş/çıkış; decay verilirse üstel sönüm (sn)."""
    t = np.arange(n) / SR
    e = np.ones(n)
    a = max(1, int(attack * SR))
    e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    if decay:
        e *= np.exp(-t / decay)
    r = max(1, int(release * SR))
    e[-r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return e


def lowpass(x, cutoff):
    # tek kutuplu alçak geçiren (iki kez: daha yumuşak)
    a = np.exp(-2 * np.pi * cutoff / SR)
    for _ in range(2):
        y = np.empty_like(x)
        acc = 0.0
        for i, v in enumerate(x):
            acc = (1 - a) * v + a * acc
            y[i] = acc
        x = y
    return x


def tone(freq, sec, harmonics=((1, 1.0),), decay=None, attack=0.004, release=0.02):
    t = t_axis(sec)
    x = sum(g * np.sin(2 * np.pi * freq * h * t) for h, g in harmonics)
    return x * env(len(t), attack, release, decay)


def normalize(x, peak=PEAK):
    m = np.max(np.abs(x))
    return x if m == 0 else x / m * peak


def write(name, x):
    OUT.mkdir(parents=True, exist_ok=True)
    data = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def dig():
    rng = np.random.default_rng(1)
    sec = 0.16
    t = t_axis(sec)
    f = 140 * np.exp(-t / 0.05) + 60  # aşağı kayan güm
    thump = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.002, 0.03, 0.05)
    noise = lowpass(rng.standard_normal(len(t)), 1400) * env(len(t), 0.003, 0.04, 0.045)
    return normalize(thump * 1.0 + normalize(noise, 0.55), PEAK * 0.9)


def coin():
    a = tone(987.8, 0.09, ((1, 1), (2, 0.25), (3, 0.08)), decay=0.06, release=0.01)
    b = tone(1318.5, 0.28, ((1, 1), (2, 0.25), (3, 0.08)), decay=0.11, release=0.05)
    out = np.zeros(len(a) // 2 + len(b))
    out[: len(a)] += a
    out[len(a) // 2:] += b
    return normalize(out, PEAK * 0.85)


def win():
    notes = [523.25, 659.25, 783.99, 1046.5]
    step = 0.085
    tail = 0.42
    out = np.zeros(int(SR * (step * 3 + tail)) + 10)
    for i, f in enumerate(notes):
        sec = tail if i == 3 else step * 1.6
        x = tone(f, sec, ((1, 1), (2, 0.3), (3, 0.12), (4, 0.05)),
                 decay=0.25 if i == 3 else 0.08, release=0.06 if i == 3 else 0.02)
        s = int(SR * step * i)
        out[s:s + len(x)] += x
    return normalize(out, PEAK)


def tick():
    rng = np.random.default_rng(2)
    sec = 0.04
    t = t_axis(sec)
    x = np.sin(2 * np.pi * 1750 * t) * 0.8 + np.sin(2 * np.pi * 2900 * t) * 0.25
    x += lowpass(rng.standard_normal(len(t)), 5000) * 0.3
    return normalize(x * env(len(t), 0.001, 0.008, 0.008), PEAK * 0.7)


def tap():
    sec = 0.05
    t = t_axis(sec)
    f = 620 * np.exp(-t / 0.03) + 260
    x = np.sin(2 * np.pi * np.cumsum(f) / SR)
    return normalize(x * env(len(t), 0.002, 0.012, 0.018), PEAK * 0.6)


def main():
    sounds = {"dig.wav": dig(), "coin.wav": coin(), "win.wav": win(), "tick.wav": tick(),
              "tap.wav": tap()}
    for name, x in sounds.items():
        write(name, x)
    print(f"{len(sounds)} ses -> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

"""Ajan 5 — sprite/simge betiklerinin ortak çizim yardımcıları (Pillow).

Her şey SS kat büyük çizilir, sonra LANCZOS ile küçültülür (kenar yumuşatma).
Koordinatlar ÇIKTI pikselidir; SS ile çarpma burada yapılır.
Üslup (HAFRIYAT_PATRONU.md Bölüm 6/12): yandan görünüş, düz renk, kalın koyu kontur.
"""
import math

from PIL import Image, ImageChops, ImageDraw, ImageFilter

SS = 4  # süper örnekleme katı

# ── Bölüm 6 paleti ──────────────────────────────────────────────────────
YELLOW = (0xFF, 0xC2, 0x0E)
YELLOW_DARK = (0xE0, 0xA8, 0x00)
ASPHALT = (0x1E, 0x1F, 0x22)
ANTHRACITE = (0x2B, 0x2D, 0x31)
STEEL = (0x8A, 0x8F, 0x98)
SOIL_L = (0xA9, 0x74, 0x4F)
SOIL_D = (0x6B, 0x42, 0x26)
WARN = (0xFF, 0x6A, 0x00)
GREEN = (0x3D, 0xBE, 0x5A)
RED = (0xE5, 0x48, 0x3F)
OFFWHITE = (0xF4, 0xF1, 0xEA)

INK = (0x14, 0x15, 0x18)  # kontur
GLASS = (0xA6, 0xC4, 0xD4)
GLASS_HI = (0xD6, 0xE6, 0xEE)
STEEL_D = (0x5C, 0x60, 0x68)
STEEL_L = (0xB8, 0xBC, 0xC4)
SKIN = (0xE2, 0xA8, 0x7E)
SKIN_D = (0xC0, 0x84, 0x5C)
WHITE = (0xFF, 0xFF, 0xFF)


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def dark(c, t=0.25):
    return mix(c, (0, 0, 0), t)


def light(c, t=0.25):
    return mix(c, (255, 255, 255), t)


def _rgba(c):
    if c is None:
        return None
    return c if len(c) == 4 else (*c, 255)


class Sprite:
    """SS kat büyük RGBA tuval; çıktı boyutu (w, h)."""

    def __init__(self, w, h, bg=None):
        self.w, self.h = w, h
        self.img = Image.new("RGBA", (w * SS, h * SS), _rgba(bg) if bg else (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    # ── temel şekiller ──
    @staticmethod
    def _p(pts):
        return [(x * SS, y * SS) for x, y in pts]

    def poly(self, pts, fill, ol=None, lw=3):
        self.d.polygon(self._p(pts), fill=_rgba(fill), outline=_rgba(ol),
                       width=max(1, round(lw * SS)) if ol else 1)

    def rect(self, x0, y0, x1, y1, fill, ol=None, lw=3, r=0):
        box = [x0 * SS, y0 * SS, x1 * SS, y1 * SS]
        if r > 0:
            self.d.rounded_rectangle(box, r * SS, fill=_rgba(fill), outline=_rgba(ol),
                                     width=max(1, round(lw * SS)) if ol else 1)
        else:
            self.d.rectangle(box, fill=_rgba(fill), outline=_rgba(ol),
                             width=max(1, round(lw * SS)) if ol else 1)

    def circle(self, cx, cy, r, fill, ol=None, lw=3):
        self.ellipse(cx, cy, r, r, fill, ol, lw)

    def ellipse(self, cx, cy, rx, ry, fill, ol=None, lw=3):
        box = [(cx - rx) * SS, (cy - ry) * SS, (cx + rx) * SS, (cy + ry) * SS]
        self.d.ellipse(box, fill=_rgba(fill), outline=_rgba(ol),
                       width=max(1, round(lw * SS)) if ol else 1)

    def line(self, pts, color, lw, cap=True):
        self.d.line(self._p(pts), fill=_rgba(color), width=max(1, round(lw * SS)),
                    joint="curve")
        if cap:
            for x, y in (pts[0], pts[-1]):
                self.circle(x, y, lw / 2, color)

    def inked_line(self, pts, color, lw, ink=3):
        """Konturlu kalın çizgi (hidrolik silindir, kol vb.)."""
        self.line(pts, INK, lw + 2 * ink)
        self.line(pts, color, lw)

    def arc(self, cx, cy, r, a0, a1, color, lw):
        box = [(cx - r) * SS, (cy - r) * SS, (cx + r) * SS, (cy + r) * SS]
        self.d.arc(box, a0, a1, fill=_rgba(color), width=max(1, round(lw * SS)))

    def pie(self, cx, cy, r, a0, a1, fill):
        box = [(cx - r) * SS, (cy - r) * SS, (cx + r) * SS, (cy + r) * SS]
        self.d.pieslice(box, a0, a1, fill=_rgba(fill))

    # ── katmanlar ──
    def layer(self):
        """Aynı boyutta boş katman (ayrı konturlanacak parça için)."""
        return Sprite(self.w, self.h)

    def paste(self, other):
        self.img.alpha_composite(other.img)

    def outline(self, px, color=INK):
        """Görünen her şeyin dışına px kalınlığında kontur (yuvarlak köşeli genleşme)."""
        a = self.img.getchannel("A").point(lambda v: 255 if v > 40 else 0)
        rad = px * SS
        # MaxFilter kare genleşme yapar; küçük adımlarla bulanık eşik daha yuvarlak.
        blur = a.filter(ImageFilter.GaussianBlur(rad / 2))
        grown = blur.point(lambda v: 255 if v > 6 else 0)
        grown = ImageChops.lighter(grown, a)
        base = Image.new("RGBA", self.img.size, _rgba(color))
        base.putalpha(grown)
        base.alpha_composite(self.img)
        self.img = base
        self.d = ImageDraw.Draw(self.img)

    def clip_to(self, mask_sprite):
        """Bu katmanı başka bir katmanın alfa'sıyla kırp (gölge/desen için)."""
        a = ImageChops.multiply(self.img.getchannel("A"), mask_sprite.img.getchannel("A"))
        self.img.putalpha(a)
        self.d = ImageDraw.Draw(self.img)

    def tint(self, color):
        """Alfa korunur, tüm pikseller tek renk (sekme simgesi / silüet)."""
        a = self.img.getchannel("A")
        self.img = Image.new("RGBA", self.img.size, _rgba(color))
        self.img.putalpha(a)
        self.d = ImageDraw.Draw(self.img)

    def big(self):
        """SS ölçekli ham görüntü (döndürüp başka tuvale yapıştırmak için)."""
        return self.img

    def final(self, size=None):
        w, h = size or (self.w, self.h)
        im = self.img.convert("RGBa").resize((w, h), Image.LANCZOS).convert("RGBA")
        return im

    def save(self, path, size=None):
        self.final(size).save(path, optimize=True)


def rot_paste(dst, src_big, pivot_src, pivot_dst, angle_rad, scale=1.0):
    """src_big'i (SS ölçekli) pivot_src etrafında açıyla döndürüp dst'de pivot_dst'ye koyar.
    pivot'lar çıktı pikseli; açı saat yönü pozitif (ekran koordinatı)."""
    im = src_big
    if scale != 1.0:
        im = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))),
                       Image.LANCZOS)
    px, py = pivot_src[0] * SS * scale, pivot_src[1] * SS * scale
    # pivot merkezli olacak şekilde genişlet
    w, h = im.size
    half_w = max(px, w - px)
    half_h = max(py, h - py)
    canvas = Image.new("RGBA", (round(2 * half_w), round(2 * half_h)), (0, 0, 0, 0))
    canvas.paste(im, (round(half_w - px), round(half_h - py)))
    r = canvas.rotate(-math.degrees(angle_rad), resample=Image.BICUBIC, expand=True)
    x = round(pivot_dst[0] * SS - r.width / 2)
    y = round(pivot_dst[1] * SS - r.height / 2)
    _composite_at(dst.img, r, x, y)


def _composite_at(dst, src, x, y):
    # alpha_composite hedef dışına taşmayı desteklemez; kırp.
    sx0, sy0 = max(0, -x), max(0, -y)
    dx0, dy0 = max(0, x), max(0, y)
    w = min(src.width - sx0, dst.width - dx0)
    h = min(src.height - sy0, dst.height - dy0)
    if w <= 0 or h <= 0:
        return
    dst.alpha_composite(src.crop((sx0, sy0, sx0 + w, sy0 + h)), (dx0, dy0))


def star(cx, cy, r_out, r_in, n=5, rot=-90):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        a = math.radians(rot + i * 180 / n)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def regular(cx, cy, r, n, rot=0):
    return [(cx + r * math.cos(math.radians(rot + i * 360 / n)),
             cy + r * math.sin(math.radians(rot + i * 360 / n))) for i in range(n)]

#!/usr/bin/env python3
"""Ana karakterin goz duzeltmesi (GDD §13, karar 9 Aralik 2026): gozun ici bos (saydam) kalan kareleri doldurur ve gozleri
yesil yapar. Butun ana karakter gorsellerine (duran sprite, 8 yon, animasyon kareleri) uygulanir; yinelenebilir (duzeltilmis
gorsele yeniden uygulaninca hicbir sey degismez).

Yuz, ten rengindeki en buyuk bagli bolgedir. Goz bolgesi yuzun icinde aranir:
- Iris: gri tonlu pikseller (doygunluk dusuk) ve onlara degen camgobegi artiklar -> parlakliga gore yesil tonlari.
  Yalnizca EYE_MIN pikselden buyuk gri kumeler goz sayilir (sakal, sac kenari gibi tek tuk gri pikseller degismez).
- Bosluk: yuzun icinde kalan, disariya baglanmayan kucuk saydam bolgeler -> goz aki.
Oyunda kullanilmayan yon gorsellerinde (south, east, south-west, west) iris kahverengidir ve renkten ayirt edilemez;
onlarda goz kutulari elle verilir (ROTATION_EYES).

Kullanim:  python3 art_hero.py giris.png cikis.png
"""
import sys
from collections import deque

import numpy as np
from PIL import Image

EYE_WHITE = (244, 244, 245)        # goz aki (animasyon karelerindeki renk)
# iris tonlari: parlaklik (0-1) -> yesil; aradaki degerler dogrusal karisir
IRIS_RAMP = ((0.20, (16, 58, 36)), (0.38, (26, 104, 58)), (0.51, (38, 140, 74)), (0.69, (62, 186, 100)), (0.85, (136, 226, 152)))
SKIN_HUE = (18.0, 32.0)            # yuz teni: renk tonu araligi (derece)
SKIN_SAT = (0.30, 0.55)
SKIN_VAL = 0.90
GREY_SAT = 0.28                    # iris grisi: doygunluk bunun altinda
GREY_VAL = (0.20, 0.85)
TEAL_HUE = (165.0, 210.0)          # goze bulasmis camgobegi artiklar
FACE_MIN = 120                     # bundan kucuk ten bolgesi yuz sayilmaz (el vb.)
HOLE_MAX = 40                      # bundan buyuk kapali bosluk goz degildir
EYE_BAND = (0.28, 0.60)            # goz, yuz kutusunun bu dikey araliginda aranir
BROWN_SAT = 0.60                   # iris kahvesi: doygunluk GREY_SAT ile bunun arasinda
BROWN_VAL = (0.30, 0.80)           # kirpik ve kas (daha koyu) ile ten golgesi (daha acik) disarida kalir
EYE_MIN = 8                        # bundan kucuk gri kume goz sayilmaz
# Elle verilen goz kutulari (x0, y0, x1, y1; uclar dahil), 192x240 yon tuvalinde
ROTATION_EYES = {
    "south": ((72, 58, 81, 63), (95, 59, 105, 63)),
    "east": ((90, 58, 92, 63),),
    "south-west": ((73, 58, 75, 60), (91, 58, 93, 60)),
    "west": ((76, 58, 77, 62),),
}


def _hsv(a):
    """(hue derece, saturation, value) dizileri."""
    rgb = a[..., :3].astype(np.float32) / 255.0
    mx, mn = rgb.max(-1), rgb.min(-1)
    d = mx - mn
    s = np.where(mx > 0, d / np.maximum(mx, 1e-6), 0)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    dd = np.maximum(d, 1e-6)
    h = np.where(mx == r, ((g - b) / dd) % 6, np.where(mx == g, (b - r) / dd + 2, (r - g) / dd + 4)) * 60.0
    return np.where(d > 0, h, 0), s, mx


def _components(mask, diag=False):
    """Bagli bolgeler: [(piksel listesi), ...]."""
    h, w = mask.shape
    seen = np.zeros_like(mask)
    steps = ((1, 0), (-1, 0), (0, 1), (0, -1)) + (((1, 1), (1, -1), (-1, 1), (-1, -1)) if diag else ())
    out = []
    for y, x in zip(*np.nonzero(mask)):
        if seen[y, x]:
            continue
        comp, q = [], deque([(y, x)])
        seen[y, x] = True
        while q:
            cy, cx = q.popleft()
            comp.append((cy, cx))
            for dy, dx in steps:
                ny, nx = cy + dy, cx + dx
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
        out.append(comp)
    return out


def _near(mask, r=1):
    """Maskenin r piksel cevresi (capraz dahil)."""
    out = mask.copy()
    p = np.pad(mask, r, constant_values=False)
    h, w = mask.shape
    for dy in range(2 * r + 1):
        for dx in range(2 * r + 1):
            out |= p[dy:dy + h, dx:dx + w]
    return out


def _green(v):
    for (v0, c0), (v1, c1) in zip(IRIS_RAMP, IRIS_RAMP[1:]):
        if v <= v1 or (v1, c1) == IRIS_RAMP[-1]:
            t = min(1.0, max(0.0, (v - v0) / (v1 - v0)))
            return tuple(int(round(c0[i] + (c1[i] - c0[i]) * t)) for i in range(3))


def face_box(a):
    """Yuz kutusu (x0, y0, x1, y1) ya da None: ten rengindeki en buyuk bagli bolge."""
    h, s, v = _hsv(a)
    skin = (a[..., 3] > 0) & (h >= SKIN_HUE[0]) & (h <= SKIN_HUE[1]) & (s >= SKIN_SAT[0]) & (s <= SKIN_SAT[1]) & (v >= SKIN_VAL)
    comps = _components(skin)
    if not comps:
        return None
    best = max(comps, key=len)
    if len(best) < FACE_MIN:
        return None
    ys, xs = [p[0] for p in best], [p[1] for p in best]
    return min(xs), min(ys), max(xs) + 1, max(ys) + 1


def fix_eyes(im, boxes=None):
    """Gozleri duzeltir. (yeni gorsel, {filled, green}) dondurur. boxes verilirse (ROTATION_EYES) iris o kutularda
    aranir: ten, beyaz ve cok koyu olmayan her piksel iristir."""
    a = np.array(im.convert("RGBA"))
    if boxes:
        h, s, v = _hsv(a)
        n = 0
        for x0, y0, x1, y1 in boxes:
            for y in range(y0, y1 + 1):
                for x in range(x0, x1 + 1):
                    skin = SKIN_HUE[0] <= h[y, x] <= SKIN_HUE[1] and v[y, x] >= 0.85
                    green = 80 <= h[y, x] <= 160 and s[y, x] > 0.3
                    if a[y, x, 3] and 0.2 <= v[y, x] < 0.9 and not skin and not green:
                        a[y, x, :3] = _green(float(v[y, x]))
                        n += 1
        return Image.fromarray(a, "RGBA"), {"filled": 0, "green": n}
    box = face_box(a)
    if box is None:
        return Image.fromarray(a, "RGBA"), {"filled": 0, "green": 0}
    x0, y0, x1, y1 = box
    fh = y1 - y0
    band = np.zeros(a.shape[:2], bool)
    band[y0 + int(fh * EYE_BAND[0]):y0 + int(fh * EYE_BAND[1]), x0:x1] = True
    h, s, v = _hsv(a)
    vis = a[..., 3] > 0
    grey = vis & band & (s < GREY_SAT) & (v > GREY_VAL[0]) & (v < GREY_VAL[1])
    keep = np.zeros_like(grey)
    brown = vis & (s >= GREY_SAT) & (s < BROWN_SAT) & (v >= BROWN_VAL[0]) & (v < BROWN_VAL[1]) & ((h < SKIN_HUE[0]) | (h > 300))
    for comp in _components(_near(grey, 1)):   # yakin gri pikseller tek kume sayilir
        own = [p for p in comp if grey[p]]
        if len(own) >= EYE_MIN:
            for p in own:
                keep[p] = True
            # bazi karelerde irisin bir kismi kahverengi cizilmistir: gri kumenin kutusundaki kahverengiler de iristir
            ys, xs = [p[0] for p in own], [p[1] for p in own]
            box_mask = np.zeros_like(grey)
            box_mask[min(ys):max(ys) + 1, min(xs):max(xs) + 1] = True
            keep |= brown & box_mask
    grey = keep
    teal = vis & band & (h >= TEAL_HUE[0]) & (h <= TEAL_HUE[1]) & (s > 0.5)
    for _ in range(3):   # camgobegi artik yalnizca irise degiyorsa goze aittir
        grey_or = grey | (teal & _near(grey, 1))
        if (grey_or == grey).all():
            break
        grey = grey_or
    # kapali bosluklar: disariya baglanmayan saydam bolgeler
    outside = np.zeros(a.shape[:2], bool)
    clear = ~vis
    q = deque()
    H, W = clear.shape
    for y in range(H):
        for x in (0, W - 1):
            if clear[y, x] and not outside[y, x]:
                outside[y, x] = True
                q.append((y, x))
    for x in range(W):
        for y in (0, H - 1):
            if clear[y, x] and not outside[y, x]:
                outside[y, x] = True
                q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < H and 0 <= nx < W and clear[ny, nx] and not outside[ny, nx]:
                outside[ny, nx] = True
                q.append((ny, nx))
    filled = 0
    for comp in _components(clear & ~outside & band):
        if len(comp) <= HOLE_MAX:
            for y, x in comp:
                a[y, x] = EYE_WHITE + (255,)
            filled += len(comp)
    ys, xs = np.nonzero(grey)
    for y, x in zip(ys, xs):
        a[y, x, :3] = _green(float(v[y, x]))
    return Image.fromarray(a, "RGBA"), {"filled": filled, "green": int(len(ys))}


if __name__ == "__main__":
    out, st = fix_eyes(Image.open(sys.argv[1]))
    out.save(sys.argv[2])
    print(sys.argv[2].split("/")[-1], "doldurulan", st["filled"], "yesil", st["green"])

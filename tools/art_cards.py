"""Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler.

Kart gorseli = cerceve + resim + uc kutu (nadirlik plakasi, isim plakasi, aciklama kutusu). Oyundaki butun yazilar
Godot'tan yazilir (tr()); bu yuzden referanstaki nadirlik kelimesi plakadan silinir ve uc kutunun yeri
game/art/cards/layout.json dosyasina oran olarak yazilir (card_picker.gd okur).
"""
from collections import deque

import numpy as np
from PIL import Image

# kutularin arandigi bolgeler: (x0, y0, x1, y1) kart olcusunun orani
SEARCH = {"rarity": (0.30, 0.02, 0.70, 0.17), "name": (0.25, 0.50, 0.75, 0.63), "desc": (0.25, 0.68, 0.75, 0.86)}
TOL = {"rarity": 26, "name": 26, "desc": 22}
# kutunun kabul edilen olculeri: (en az genislik, en cok genislik, en az yukseklik, en cok yukseklik), kart orani
SHAPE = {"rarity": (0.28, 0.66, 0.025, 0.10), "name": (0.55, 0.95, 0.05, 0.15), "desc": (0.55, 0.95, 0.14, 0.32)}
UPSCALE_MIN_H = 800     # kartlar tam sayi katla bu yukseklige buyutulur (oyunda kucultulurken pikseller esit kalir)


def _flood(near, seen, sy, sx):
    """near maskesinde (sy, sx)'ten baslayan 4-komsu bagli alan."""
    h, w = near.shape
    mask = np.zeros((h, w), dtype=bool)
    q = deque([(sy, sx)])
    seen[sy, sx] = True
    while q:
        y, x = q.popleft()
        mask[y, x] = True
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < h and 0 <= nx < w and near[ny, nx] and not seen[ny, nx]:
                seen[ny, nx] = True
                q.append((ny, nx))
    return mask


def _component(rgb, alpha, part):
    """Arama bolgesindeki koyu renklerden birinin, kutu olcusune uyan ve ortalanmis en buyuk bagli alani: (maske, renk)."""
    h, w, _ = rgb.shape
    box = SEARCH[part]
    wmin, wmax, hmin, hmax = SHAPE[part]
    x0, y0, x1, y1 = int(box[0] * w), int(box[1] * h), int(box[2] * w), int(box[3] * h)
    region = rgb[y0:y1, x0:x1].reshape(-1, 3)
    keys = (region[:, 0].astype(np.int64) << 16) | (region[:, 1].astype(np.int64) << 8) | region[:, 2]
    vals, counts = np.unique(keys, return_counts=True)
    best = (None, None, 0)
    tried = 0
    for v, c in sorted(zip(vals, counts), key=lambda t: -t[1]):
        col = np.array([(v >> 16) & 255, (v >> 8) & 255, v & 255])
        if col.sum() >= 330:        # plakalar koyudur; acik renkler cerceve ya da yazidir
            continue
        tried += 1
        if tried > 10:
            break
        d = rgb.astype(np.int32) - col
        near = (np.abs(d).sum(axis=2) <= TOL[part]) & (alpha > 0)
        seen = np.zeros((h, w), dtype=bool)
        for sy in range(y0, y1, 2):
            for sx in range(x0, x1, 2):
                if not near[sy, sx] or seen[sy, sx]:
                    continue
                mask = _flood(near, seen, sy, sx)
                bx0, by0, bx1, by1 = _bbox(mask)
                bw, bh = (bx1 - bx0) / w, (by1 - by0) / h
                if not (wmin <= bw <= wmax and hmin <= bh <= hmax):
                    continue
                if abs((bx0 + bx1) / 2 / w - 0.5) > 0.05:
                    continue
                if part == "rarity" and by1 / h > 0.21:
                    continue
                n = int(mask.sum())
                if n > best[2]:
                    best = (mask, col, n)
    return best[0], best[1]


def _bbox(mask):
    ys, xs = np.where(mask)
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def finish(im):
    """Kesilmis kart gorselini temizler ve buyutur; (gorsel, yerlesim) dondurur. Yerlesim oranlari [x, y, w, h]."""
    im = im.convert("RGBA")
    arr = np.array(im)
    rgb, alpha = arr[:, :, :3], arr[:, :, 3]
    h, w = alpha.shape
    layout = {}
    for part in ("rarity", "name", "desc"):
        mask, col = _component(rgb, alpha, part)
        if mask is None:
            continue
        x0, y0, x1, y1 = _bbox(mask)
        if part == "rarity":
            # yaziyi sil: her satirda plakanin ilk ve son pikseli arasini plaka rengiyle doldur
            for y in range(y0, y1):
                xs = np.where(mask[y])[0]
                if len(xs) >= 2:
                    rgb[y, xs.min():xs.max() + 1] = col
        layout[part] = [round(x0 / w, 4), round(y0 / h, 4), round((x1 - x0) / w, 4), round((y1 - y0) / h, 4)]
    out = Image.fromarray(np.dstack([rgb, alpha]), "RGBA")
    k = max(1, -(-UPSCALE_MIN_H // h))
    if k > 1:
        out = out.resize((w * k, h * k), Image.NEAREST)
    return out, layout

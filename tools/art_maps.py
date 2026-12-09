"""Bolge konsept gorselini (gercek piksele indirilmis hali) oyunun uc harita katmanina boler (GDD 13.1).

Girdi : tools/art_raw/region_NN.png  (PixelLab unzoom_image ciktisi, ~421x236)
Cikti : game/art/regions/rNN_top.png    ust manzara seridi (opak; alt satirlari zemine kesintisiz baglanir)
        game/art/regions/rNN_ground.png zemin karosu (yatay ve dikey kesintisiz)
        game/art/regions/rNN_front.png  alt on plan seridi (zemin kismi saydam)
Uc katmanin yatay periyodu aynidir; oyun ucunu de ayni hizla sola kaydirir (world_view.gd).

Yontem (uretim hakki harcamaz):
  1. Yatay kesintisizlik: sol kenar ile sag kenar OX sutun ust uste bindirilir, en az farkli dikey dikis
     (dinamik programlama) boyunca birlestirilir.
  2. Zemin bandi [y1, y2) kendisinin yarim periyot kaydirilmis kopyasiyla alt alta dikilir (dikey tekrar goze
     batmaz), sonra dikey periyodik yapilir.
  3. Alt serit, oyunda altina gelecek zemine karsi yatay dikisle kesilir; dikisin ustu saydam olur.
Yerlesim sabitleri game/scripts/systems/visuals.gd ile ayni olmalidir (VIEW_H, FRONT_TOP, MAP_SCALE).

Bolgeye ozel ayarlar: tools/art_maps.json  {"region_01": {"y1": 80, "y2": 188, "ox": 96, ...}}
"""
import json
import os

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "tools", "art_raw")
OUT = os.path.join(ROOT, "game", "art", "regions")
CFG = os.path.join(ROOT, "tools", "art_maps.json")

VIEW_H = 256        # dunya gorunumu yuksekligi, harita pikseli (512 dunya px / MAP_SCALE 2)
FRONT_TOP = 192     # alt seridin ust satirinin gorunumdeki yeri, harita pikseli (Visuals.MAP_FRONT_TOP / 2); ordunun altinda kalir
OX = 96             # yatay bindirme (sutun)
OY = 20             # dikey bindirme (satir)
OYF = 8             # alt seridin zemine dikis bandi (satir); bandin ustu saydamdir


def _diff(a, b):
    """Iki RGB dizisinin piksel basina renk farki (kare toplami)."""
    d = a.astype(np.int32) - b.astype(np.int32)
    return (d * d).sum(axis=2).astype(np.float64)


def _smooth(cost):
    """Dikis maliyeti: pikselin ve komsularinin farki (ince ayrintilarin ortasindan kesmeyi pahali yapar)."""
    c = cost.copy()
    c[:, 1:] += cost[:, :-1]
    c[:, :-1] += cost[:, 1:]
    c[1:, :] += cost[:-1, :]
    c[:-1, :] += cost[1:, :]
    return c


def _vseam(cost, step=1):
    """Yukaridan asagi en ucuz yol; satir basina sutun indeksi dondurur."""
    h, w = cost.shape
    acc = cost.copy()
    back = np.zeros((h, w), dtype=np.int32)
    for y in range(1, h):
        best = acc[y - 1].copy()
        arg = np.arange(w)
        for s in range(1, step + 1):
            for sh in (-s, s):
                cand = np.full(w, np.inf)
                if sh < 0:
                    cand[-sh:] = acc[y - 1][:sh]
                else:
                    cand[:-sh] = acc[y - 1][sh:]
                m = cand < best
                best[m] = cand[m]
                arg[m] = (np.arange(w) + sh)[m]
        acc[y] += best
        back[y] = arg
    x = int(np.argmin(acc[-1]))
    out = [0] * h
    for y in range(h - 1, -1, -1):
        out[y] = x
        x = int(back[y][x])
    return out


def _hseam_periodic(cost):
    """Soldan saga en ucuz yol, basladigi satirda biter (yatay periyodik); sutun basina satir indeksi."""
    h, w = cost.shape
    c3 = np.concatenate([cost, cost, cost], axis=1).T   # uc periyot; ortadaki alinir
    path = _vseam(c3)
    mid = path[w:2 * w]
    if abs(mid[0] - path[2 * w]) > 1:                   # kapanmiyorsa sona dogru yumusat
        target = mid[0]
        for i in range(w - 1, -1, -1):
            lim = (w - i)
            if abs(mid[i] - target) <= lim:
                break
            mid[i] = target + int(np.sign(mid[i] - target)) * lim
    return mid


def seamless_x(img, ox):
    """Goruntuyu yatay periyodik yapar; genislik ox kadar kisalir."""
    h, w, _ = img.shape
    left = img[:, :ox]
    right = img[:, w - ox:]
    cost = _smooth(_diff(left, right))
    cost[:, 0] += 1e9       # dikis kenara yapismasin
    cost[:, -1] += 1e9
    seam = _vseam(cost, step=2)
    out = img[:, :w - ox].copy()
    for y in range(h):
        out[y, :seam[y]] = right[y, :seam[y]]
    return out, seam


def stack_y(a, b, oy):
    """a'nin altina b'yi oy satir bindirerek diker (ikisi de yatay periyodik)."""
    ha = a.shape[0]
    top = a[ha - oy:]
    bot = b[:oy]
    seam = _hseam_periodic(_smooth(_diff(top, bot)))
    mix = bot.copy()
    for x in range(a.shape[1]):
        mix[:seam[x], x] = top[:seam[x], x]
    return np.concatenate([a[:ha - oy], mix, b[oy:]], axis=0)


def periodic_y(m, oy):
    """m'yi dikey periyodik yapar (yukseklik oy kisalir); ilk oy satir karisimdir."""
    hm = m.shape[0]
    tail = m[hm - oy:]
    head = m[:oy]
    seam = _hseam_periodic(_smooth(_diff(tail, head)))
    out = m[:hm - oy].copy()
    for x in range(m.shape[1]):
        out[:seam[x], x] = tail[:seam[x], x]
    return out


def detect_bands(img):
    """Zemin bandinin [y1, y2) satirlarini bulur: orta bandin paletine uyan piksel orani yuksek satirlar."""
    h, w, _ = img.shape
    key = (img[:, :, 0].astype(np.int32) << 16) | (img[:, :, 1].astype(np.int32) << 8) | img[:, :, 2]
    mid = key[int(h * 0.42):int(h * 0.68)]
    vals, counts = np.unique(mid, return_counts=True)
    pal = vals[counts >= max(3, mid.size * 0.0005)]
    frac = np.isin(key, pal).mean(axis=1)
    y1 = int(h * 0.42)
    while y1 > 0 and frac[y1 - 1] >= 0.97:
        y1 -= 1
    y2 = int(h * 0.68)
    while y2 < h and frac[y2] >= 0.97:
        y2 += 1
    return y1, y2


def build(key, debug_dir=None):
    """Bir bolgenin uc katmanini uretir; olculeri dondurur."""
    cfg = {}
    if os.path.exists(CFG):
        cfg = json.load(open(CFG)).get(key, {})
    src = np.array(Image.open(os.path.join(RAW, key + ".png")).convert("RGB"))
    ox = int(cfg.get("ox", OX))
    oy = int(cfg.get("oy", OY))
    img, seam = seamless_x(src, ox)
    h, w, _ = img.shape
    y1, y2 = detect_bands(img)
    y1 = int(cfg.get("y1", y1 + 2))
    y2 = int(cfg.get("y2", y2 - 2))
    band = img[y1:y2]
    shifted = np.roll(band, w // 2, axis=1)
    tile = periodic_y(stack_y(band, shifted, oy), oy)
    tile = np.roll(tile, -oy, axis=0)                 # karo, serit sonunun devami olan satirla baslar
    top = img[:y1 + oy]
    # alt serit: oyunda altina gelen zemine karsi dikis
    oyf = int(cfg.get("oyf", OYF))
    front_src = img[y2 - oyf:]
    hf = front_src.shape[0]
    y_front = FRONT_TOP                               # gorunumde alt seridin ust satiri (alti gorunumden tasabilir)
    rows = (np.arange(y_front, y_front + oyf) - top.shape[0]) % tile.shape[0]
    under = tile[rows]
    fseam = _hseam_periodic(_smooth(_diff(under, front_src[:oyf])))
    front = np.dstack([front_src, np.full((hf, w), 255, dtype=np.uint8)])
    for x in range(w):
        front[:fseam[x], x, 3] = 0
    os.makedirs(OUT, exist_ok=True)
    n = key.split("_")[1]
    Image.fromarray(top).save(os.path.join(OUT, "r%s_top.png" % n))
    Image.fromarray(tile).save(os.path.join(OUT, "r%s_ground.png" % n))
    Image.fromarray(front, "RGBA").save(os.path.join(OUT, "r%s_front.png" % n))
    info = {"w": w, "top_h": int(top.shape[0]), "tile_h": int(tile.shape[0]), "front_h": hf, "y1": y1, "y2": y2}
    if debug_dir:
        preview(key, debug_dir)
    return info


def scene(key, view_w=320):
    """Uc katmani oyundaki yerlesimle birlestirir (view_w x VIEW_H); PixelLab haritasi ve onizleme icin."""
    n = key.split("_")[1]
    top = Image.open(os.path.join(OUT, "r%s_top.png" % n)).convert("RGBA")
    tile = Image.open(os.path.join(OUT, "r%s_ground.png" % n)).convert("RGBA")
    front = Image.open(os.path.join(OUT, "r%s_front.png" % n)).convert("RGBA")
    w = top.width
    full = Image.new("RGBA", (w * 2, VIEW_H))
    for k in range(2):
        y = top.height
        while y < VIEW_H:
            full.paste(tile, (k * w, y))
            y += tile.height
        full.paste(top, (k * w, 0))
        full.alpha_composite(front, (k * w, FRONT_TOP))
    return full.crop((0, 0, view_w, VIEW_H))


def preview(key, out_dir, view_w=320, shift=0):
    """Oyundaki yerlesimle iki periyotluk onizleme uretir (dikisleri gozle denetlemek icin)."""
    n = key.split("_")[1]
    top = Image.open(os.path.join(OUT, "r%s_top.png" % n)).convert("RGBA")
    tile = Image.open(os.path.join(OUT, "r%s_ground.png" % n)).convert("RGBA")
    front = Image.open(os.path.join(OUT, "r%s_front.png" % n)).convert("RGBA")
    w = top.width
    full = Image.new("RGBA", (w * 2, VIEW_H))
    for k in range(2):
        y = top.height
        while y < VIEW_H:
            full.paste(tile, (k * w, y))
            y += tile.height
        full.paste(top, (k * w, 0))
        full.alpha_composite(front, (k * w, FRONT_TOP))
    full = full.crop((w // 2, 0, w // 2 + w + 60, VIEW_H))       # dikis ortada
    full = full.resize((full.width * 3, full.height * 3), Image.NEAREST)
    path = os.path.join(out_dir, "map_%s_preview.png" % n)
    full.convert("RGB").save(path)
    return path

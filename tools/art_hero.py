#!/usr/bin/env python3
"""Ana karakterin gozleri (kullanici karari, GDD 13.1 / 18): goz aki BEYAZ, iris YESIL, goz bebegi SIYAH.

PixelLab'in urettigi karelerde gozler gri / kahverengi / mor piksellerden olusur, bazilarinda gozun ici bostur
(seffaf pikseller) ve kareden kareye renk tutmaz. Tahmine dayali boyama ("gri pikseli yesile cevir") bir gozu yesil,
otekini kahverengi birakabiliyordu; bu yuzden goz HER KAREDE BASTAN CIZILIR:

  1. tools/art_hero_eyes.json "zones": kare anahtari -> gozun dar kutusu (ham kare koordinati; elle, kare kare
     denetlenerek yazildi). Listede olmayan karede goz yoktur (kapali goz, arkadan gorunus).
  2. `python3 art_hero.py detect`: kutunun icindeki goz renkli piksellerin (gri, mor, beyaz, seffaf delik) disbukey
     zarfi = goz acikligi; iris yeri ve boyu acikliktan hesaplanir. Sonuc ayni dosyanin "eyes" bolumune yazilir.
     Olcum DUZELTME ONCESI ozgun karelerden yapilir (depo surumu EYE_REV); boylece yeniden calistirmak ayni tabloyu verir.
  3. `redraw(im, key)`: tablodaki aciklik beyaza boyanir, ustune yesil iris (buyuk gozde koyu yesil halka) ve siyah
     goz bebegi cizilir. Yalnizca geometri: ayni kareye iki kez uygulamak ayni sonucu verir.

Anahtarlar: "<klip>/<NN>" (tools/art_raw/hero_character/anim), "rot/<yon>" (rotations), "sprite" (tools/art_raw/hero.png).
Bir klip PixelLab'de yeniden uretilirse o klibin kutulari yeniden yazilmali ve detect calistirilmalidir.

Komutlar:
  python3 art_hero.py detect            # "zones" -> "eyes" (ozgun karelerden)
  python3 art_hero.py sheet OUT_DIR     # denetim tablolari: ustte ozgun kare + kutular, altta yeni goz
  python3 art_hero.py check             # tools/art_raw'daki her kare icin: goz pikselleri yalniz beyaz / yesil / siyah mi
"""
import io
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "tools", "art_raw")
EYES_FILE = os.path.join(ROOT, "tools", "art_hero_eyes.json")
EYE_REV = "c85fcf1"   # duzeltme oncesi ozgun karelerin depo surumu (detect bunlari olcer)

WHITE = (244, 244, 245)   # goz aki
GREEN = (50, 176, 96)     # iris
RIM = (24, 116, 62)       # buyuk irisin koyu dis halkasi
PUPIL = (12, 12, 16)      # goz bebegi

_table = None


def table():
    """art_hero_eyes.json: {"zones": {anahtar: [kutu, ...]}, "eyes": {anahtar: {"size": [w, h], "eyes": [...]}}}."""
    global _table
    if _table is None:
        _table = json.load(open(EYES_FILE)) if os.path.exists(EYES_FILE) else {"zones": {}, "eyes": {}}
    return _table


def raw_path(key):
    """Bir anahtarin tools/art_raw altindaki dosyasi (depo kokune gore)."""
    if key == "sprite":
        return "tools/art_raw/hero.png"
    if key.startswith("rot/"):
        return "tools/art_raw/hero_character/rotations/%s.png" % key[4:]
    return "tools/art_raw/hero_character/anim/%s.png" % key


def original(key):
    """Duzeltme oncesi ozgun kare (EYE_REV surumunden)."""
    data = subprocess.run(["git", "-C", ROOT, "show", "%s:%s" % (EYE_REV, raw_path(key))], capture_output=True, check=True).stdout
    return Image.open(io.BytesIO(data)).convert("RGBA")


def _hsv(a):
    """RGBA dizisinden (h derece, s, v)."""
    rgb = a[..., :3].astype(float) / 255.0
    mx, mn = rgb.max(-1), rgb.min(-1)
    d = mx - mn
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    h = np.zeros_like(mx)
    ok = d > 1e-9
    i = ok & (mx == r)
    h[i] = (60 * ((g - b)[i] / d[i])) % 360
    i = ok & (mx == g) & (mx != r)
    h[i] = 60 * ((b - r)[i] / d[i]) + 120
    i = ok & (mx == b) & (mx != r) & (mx != g)
    h[i] = 60 * ((r - g)[i] / d[i]) + 240
    s = np.where(mx > 0, d / np.maximum(mx, 1e-9), 0.0)
    return h, s, mx


def holes(a):
    """Figurun icinde kalan seffaf pikseller (kenardan ulasilamayan bosluk)."""
    from collections import deque
    clear = a[..., 3] == 0
    hh, ww = clear.shape
    out = np.zeros_like(clear)
    q = deque()
    for y in range(hh):
        for x in (0, ww - 1):
            if clear[y, x] and not out[y, x]:
                out[y, x] = True
                q.append((y, x))
    for x in range(ww):
        for y in (0, hh - 1):
            if clear[y, x] and not out[y, x]:
                out[y, x] = True
                q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < hh and 0 <= nx < ww and clear[ny, nx] and not out[ny, nx]:
                out[ny, nx] = True
                q.append((ny, nx))
    return clear & ~out


def seeds(a):
    """Bir goz kutusunun icinde goz sayilan pikseller: gri, mor / pembe / camgobegi, beyaz ve seffaf delik
    (ten, turuncu golge, koyu cizgi ve kahverengi sayilmaz)."""
    h, s, v = _hsv(a)
    vis = a[..., 3] > 0
    grey = vis & (s < 0.28) & (v >= 0.25) & (v < 0.9)
    white = vis & (s < 0.2) & (v >= 0.9)
    tint = vis & (h >= 165) & (h <= 345) & (s >= 0.12) & (v >= 0.25)
    return grey | white | tint | holes(a)


def box_rows(zone):
    """Kutu modunda aciklik: kutunun kendisi, koseleri yuvarlatilmis."""
    x0, y0, x1, y1 = zone[:4]
    rows = []
    for y in range(y0, y1 + 1):
        cut = 1 if y in (y0, y1) and x1 - x0 >= 3 else 0
        rows.append([y, x0 + cut, x1 - cut])
    return rows


def opening(a, zone):
    """Goz acikligi: kutudaki goz piksellerinin disbukey zarfi, satir araliklari olarak [[y, x0, x1], ...]."""
    x0, y0, x1, y1 = zone[:4]
    m = np.zeros(a.shape[:2], bool)
    m[y0:y1 + 1, x0:x1 + 1] = True
    m &= seeds(a)
    ys, xs = np.nonzero(m)
    if not len(ys):
        return None
    pts = sorted(set((int(x), int(y)) for y, x in zip(ys, xs)))

    def cross(o, p, q):
        return (p[0] - o[0]) * (q[1] - o[1]) - (p[1] - o[1]) * (q[0] - o[0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], p) <= 0:
            lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cross(up[-2], up[-1], p) <= 0:
            up.pop()
        up.append(p)
    hull = lo[:-1] + up[:-1]
    im = Image.new("L", (a.shape[1], a.shape[0]), 0)
    if len(hull) >= 3:
        ImageDraw.Draw(im).polygon(hull, fill=1, outline=1)
    filled = np.array(im).astype(bool)
    for x, y in pts:
        filled[y, x] = True
    rows = []
    for y in range(y0, y1 + 1):
        r = np.nonzero(filled[y])[0]
        if len(r):
            start = prev = r[0]
            for x in r[1:]:
                if x != prev + 1:
                    rows.append([int(y), int(start), int(prev)])
                    start = x
                prev = x
            rows.append([int(y), int(start), int(prev)])
    return rows


def iris_d(w):
    """Iris capi, acikligin genisliginden: yakin goz 8, uzak goz 4, cok dar goz 3 / 2 piksel."""
    return 8 if w >= 11 else 4 if w >= 6 else 3 if w >= 4 else 2


def pupil_d(d):
    """Goz bebegi capi, iris capindan."""
    return {8: 4, 7: 3, 6: 2, 5: 1, 4: 2, 3: 1, 2: 1}[d]


def geometry(rows, d=None):
    """Aciklik -> iris [cx, cy, rx, ry] (piksel kenari koordinati): yatayda acikligin agirlik merkezi, dusey ortasi;
    goz bebegi tam piksellere otursun diye merkez yarim ya da tam piksele yuvarlanir."""
    xs0, xs1 = min(r[1] for r in rows), max(r[2] for r in rows)
    ys0, ys1 = min(r[0] for r in rows), max(r[0] for r in rows)
    d = d or iris_d(xs1 - xs0 + 1)
    n = sum(r[2] - r[1] + 1 for r in rows)
    mx = sum((r[1] + r[2] + 1) / 2 * (r[2] - r[1] + 1) for r in rows) / n
    cx = round(mx) if d % 2 == 0 else round(mx - 0.5) + 0.5
    my = (ys0 + ys1 + 1) / 2
    cy = round(my) if pupil_d(d) % 2 == 0 else round(my - 0.5) + 0.5
    rx = d / 2
    return [cx, cy, rx, min(rx + 1.5, (ys1 - ys0 + 1) / 2 + 0.5)]


def paint(a, eyes):
    """Gozleri bir RGBA dizisine cizer (yerinde): aciklik beyaz, iris yesil, goz bebegi siyah."""
    for e in eyes:
        cx, cy, rx, ry = e["iris"]
        d = int(round(rx * 2))
        rp = pupil_d(d) / 2
        for y, x0, x1 in e["rows"]:
            for x in range(x0, x1 + 1):
                dx, dy = x + 0.5 - cx, y + 0.5 - cy
                col = WHITE
                if (dx / rx) ** 2 + (dy / ry) ** 2 <= 1:
                    col = GREEN
                    if d >= 6 and (dx / (rx - 1)) ** 2 + (dy / (ry - 1)) ** 2 > 1:
                        col = RIM
                    if dx * dx + dy * dy <= rp * rp:
                        col = PUPIL
                a[y, x] = col + (255,)
    return a


def redraw(im, key):
    """Bir kareyi gozleri bastan cizilmis olarak dondurur. Tabloda yoksa (goz kapali) ya da kare boyu tabloyla
    tutmuyorsa (klip yeniden uretilmis) kare degismez; ikinci durumda uyari yazar."""
    rec = table()["eyes"].get(key)
    im = im.convert("RGBA")
    if not rec or not rec["eyes"]:
        return im
    if list(im.size) != rec["size"]:
        print("UYARI: goz tablosu bu kareye uymuyor (boy degismis), goz cizilmedi:", key, file=sys.stderr)
        return im
    return Image.fromarray(paint(np.array(im), rec["eyes"]))


def detect():
    """"zones" -> "eyes": her anahtarin ozgun karesinde aciklik ve iris olculur. Kutu: [x0, y0, x1, y1] ve istege
    bagli ekler: tam sayi = iris capi, "box" = aciklik kutunun kendisi; {"rows": ..., "iris": ...} = elle verilmis goz."""
    t = table()
    out = {}
    for key, zones in sorted(t["zones"].items()):
        im = original(key)
        a = np.array(im)
        eyes = []
        for z in zones:
            if isinstance(z, dict):
                eyes.append({"rows": z["rows"], "iris": z["iris"]})
                continue
            opt = z[4:]
            rows = box_rows(z) if "box" in opt else opening(a, z)
            if not rows:
                raise SystemExit("goz bulunamadi: %s %s" % (key, z))
            eyes.append({"rows": rows, "iris": geometry(rows, next((o for o in opt if isinstance(o, int)), None))})
        out[key] = {"size": list(im.size), "eyes": eyes}
    t["eyes"] = out
    with open(EYES_FILE, "w") as fh:
        fh.write("{\n \"zones\": {\n" + ",\n".join("  %s: %s" % (json.dumps(k), json.dumps(v)) for k, v in sorted(t["zones"].items()))
                 + "\n },\n \"eyes\": {\n" + ",\n".join("  %s: %s" % (json.dumps(k), json.dumps(v)) for k, v in sorted(out.items())) + "\n }\n}\n")
    print(len(out), "karede", sum(len(v["eyes"]) for v in out.values()), "goz olculdu ->", os.path.relpath(EYES_FILE, ROOT))


def keys_on_disk():
    """tools/art_raw'daki butun ana karakter kareleri: [(anahtar, dosya yolu)]."""
    import glob
    out = [("sprite", os.path.join(RAW, "hero.png"))]
    for f in sorted(glob.glob(os.path.join(RAW, "hero_character", "rotations", "*.png"))):
        out.append(("rot/" + os.path.basename(f)[:-4], f))
    for f in sorted(glob.glob(os.path.join(RAW, "hero_character", "anim", "*", "*.png"))):
        out.append(("%s/%s" % (os.path.basename(os.path.dirname(f)), os.path.basename(f)[:-4]), f))
    return out


def sheet(out_dir, zoom=8, cw=44, ch=34):
    """Denetim tablolari (grup basina bir PNG): ustte ozgun kare ve kutulari, altta yeni goz."""
    os.makedirs(out_dir, exist_ok=True)
    t = table()
    groups = {}
    for key, _f in keys_on_disk():
        groups.setdefault(key.split("/")[0], []).append(key)
    for name, keys in sorted(groups.items()):
        cols = 5
        sh = Image.new("RGBA", (cols * cw * zoom, ((len(keys) + cols - 1) // cols) * 2 * ch * zoom), (40, 40, 40, 255))
        dr = ImageDraw.Draw(sh)
        for i, key in enumerate(keys):
            src = original(key)
            zones = [z for z in t["zones"].get(key, []) if not isinstance(z, dict)]
            rec = t["eyes"].get(key, {"eyes": []})
            pts = [(r[1], r[0]) for e in rec["eyes"] for r in e["rows"]] + [(r[2], r[0]) for e in rec["eyes"] for r in e["rows"]]
            if pts:
                cx = (min(p[0] for p in pts) + max(p[0] for p in pts)) // 2
                cy = (min(p[1] for p in pts) + max(p[1] for p in pts)) // 2 + 2
            else:
                bb = src.getbbox()
                cx, cy = (bb[0] + bb[2]) // 2, bb[1] + (bb[3] - bb[1]) // 4
            ox, oy = cx - cw // 2, cy - ch // 2
            for k, im in enumerate((src, redraw(src, key))):
                c = Image.new("RGBA", (cw, ch), (255, 0, 255, 255))
                c.alpha_composite(im.crop((ox, oy, ox + cw, oy + ch)))
                x, y = (i % cols) * cw * zoom, (i // cols) * 2 * ch * zoom + k * ch * zoom
                sh.paste(c.resize((cw * zoom, ch * zoom), Image.NEAREST), (x, y))
                if k == 0:
                    for z in zones:
                        dr.rectangle(((z[0] - ox) * zoom + x, (z[1] - oy) * zoom + y, (z[2] + 1 - ox) * zoom + x - 1, (z[3] + 1 - oy) * zoom + y - 1),
                                     outline=(0, 255, 0, 255))
                    for gx in range(ox, ox + cw):
                        if gx % 5 == 0:
                            dr.text(((gx - ox) * zoom + x + 2, y + ch * zoom - 12), str(gx), fill=(0, 0, 0, 255))
                    for gy in range(oy, oy + ch):
                        if gy % 5 == 0:
                            dr.text((x + 2, (gy - oy) * zoom + y - 5), str(gy), fill=(0, 0, 0, 255))
                    dr.text((x + 4, y + 2), key, fill=(255, 255, 0, 255))
        sh.save(os.path.join(out_dir, name + ".png"))
    print(len(groups), "tablo ->", out_dir)


def audit(im, key):
    """Bir karede kurala uymayan goz pikseli sayisi: tablodaki aciklikta, cizilmesi gereken renkten (beyaz / yesil /
    siyah) farkli ya da seffaf piksel."""
    rec = table()["eyes"].get(key)
    if not rec or not rec["eyes"] or list(im.size) != rec["size"]:
        return 0
    a = np.array(im.convert("RGBA"))
    want = paint(a.copy(), rec["eyes"])
    bad = 0
    for e in rec["eyes"]:
        for y, x0, x1 in e["rows"]:
            bad += int((a[y, x0:x1 + 1] != want[y, x0:x1 + 1]).any(-1).sum())
    return bad


def check():
    """tools/art_raw'daki ana karakter karelerini tablodan gecirir ve kurala uymayan goz pikseli kalmadigini dogrular."""
    t = table()
    bad = eyes = 0
    for key, f in keys_on_disk():
        n = audit(redraw(Image.open(f), key), key)
        bad += n
        eyes += len(t["eyes"].get(key, {"eyes": []})["eyes"])
        if n:
            print("HATA", key, n)
    missing = sorted(set(t["eyes"]) - {k for k, _f in keys_on_disk()})
    print(len(keys_on_disk()), "kare,", eyes, "goz; kurala uymayan piksel:", bad, "; diskte olmayan anahtar:", missing or "yok")
    return bad + len(missing)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "detect":
        detect()
    elif cmd == "sheet":
        sheet(sys.argv[2])
    elif cmd == "check":
        sys.exit(1 if check() else 0)
    else:
        print(__doc__)

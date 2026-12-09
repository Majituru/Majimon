#!/usr/bin/env python3
"""Dis cizgi duzeltmesi (GDD §13, karar 9 Aralik 2026): PixelLab ciktilarinin cevresinde kalan acik renkli noktalari temizler.

Tanimlar (kullanicinin kurali, outline_v2):
- Kenar pikseli: saydam alana yukari, asagi, sola ya da saga degen gorunur piksel (capraz sayilmaz; tuvalin disi saydamdir;
  figurun icindeki kapali bosluklarin kenarlari da dahildir).
- Koyu: parlaklik (0.299R + 0.587G + 0.114B) LUM_DARK'in altinda. Acik: LUM_DARK ya da ustu.
- Ic komsu: bir kenar pikselinin, kendisi kenar pikseli olmayan gorunur komsusu.

Adimlar (fix):
  a) Yari saydam pikseller (alfa < 255) silinir; gorunur yapilmaz.
  b) TEK TUR: acik renkli, en az bir ic komsusu olan ve ic komsularinin HEPSI koyu olan kenar pikseli silinir
     (koyu cizginin disina yapismis pikseller; sivri uclar ve ince parcalar korunur).
  c) Kalan kenar pikselleri YERINDE dis cizgi rengine boyanir; yeni piksel eklenmez, cizgi kalinlasmaz.

Dis cizgi rengi (pick): verilen gorsellerdeki koyu kenar pikselleri arasinda en sik gorulen renk; bir karakterin butun
gorsellerinde bu tek renk kullanilir.

Kullanim:  python3 art_outline.py giris.png cikis.png "#0a1121"     (renk verilmezse gorselden secilir)
"""
import sys
from collections import Counter

import numpy as np
from PIL import Image

LUM_DARK = 45  # parlaklik esigi: altindaki piksel koyudur


def _visible(a):
    return a[..., 3] > 0


def _open_side(vis):
    """Her piksel icin: dort komsusundan en az biri saydam mi (tuvalin disi saydam sayilir)."""
    p = np.pad(vis, 1, constant_values=False)
    return ~(p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:])


def edge(a):
    """Kenar pikseli maskesi."""
    vis = _visible(a)
    return vis & _open_side(vis)


def dark(a):
    """Koyu piksel maskesi (parlaklik < LUM_DARK)."""
    rgb = a[..., :3].astype(np.int32)
    return rgb[..., 0] * 299 + rgb[..., 1] * 587 + rgb[..., 2] * 114 < LUM_DARK * 1000


def clear_soft(a):
    """Adim a: yari saydam pikselleri siler. Silinen piksel sayisini dondurur."""
    soft = (a[..., 3] > 0) & (a[..., 3] < 255)
    a[a[..., 3] < 255] = 0   # tam saydam piksellerin altindaki renk de sifirlanir
    return int(soft.sum())


def _count4(mask):
    """Her piksel icin: dort komsusundan kaci maskede."""
    p = np.pad(mask, 1, constant_values=False).astype(np.int8)
    return p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]


def strip_stuck(a):
    """Adim b (tek tur): koyu cizginin disina yapismis acik kenar piksellerini siler. Silinen piksel sayisini dondurur."""
    e = edge(a)
    d = dark(a)
    inner = _visible(a) & ~e
    rm = e & ~d & (_count4(inner) > 0) & (_count4(inner & ~d) == 0)
    a[rm] = 0
    return int(rm.sum())


def edge_colors(a, only_dark=False):
    """Kenar piksellerinin renk sayimi."""
    e = edge(a)
    if only_dark:
        e &= dark(a)
    cols, n = np.unique(a[e][:, :3], axis=0, return_counts=True)
    return Counter({tuple(int(v) for v in c): int(k) for c, k in zip(cols, n)})


def pick(images):
    """Dis cizgi rengi: gorsellerdeki (yari saydamlar silindikten sonra) koyu kenar pikselleri arasinda en sik gorulen
    renk. Hic koyu kenar yoksa None."""
    total = Counter()
    for im in images:
        a = np.array(im.convert("RGBA"))
        clear_soft(a)
        total.update(edge_colors(a, only_dark=True))
    return total.most_common(1)[0][0] if total else None


def fix(im, color):
    """Uc adimi uygular. (yeni gorsel, {soft, erased, painted}) dondurur. color = (r, g, b)."""
    a = np.array(im.convert("RGBA"))
    soft = clear_soft(a)
    erased = strip_stuck(a)
    e = edge(a)
    a[e] = (color[0], color[1], color[2], 255)
    return Image.fromarray(a, "RGBA"), {"soft": soft, "erased": erased, "painted": int(e.sum())}


def check(im):
    """Kontrol: (kenardaki farkli renk sayisi, yari saydam piksel sayisi). Duzeltilmis gorselde (1, 0) olmalidir;
    bos gorselde (0, 0)."""
    a = np.array(im.convert("RGBA"))
    soft = int(((a[..., 3] > 0) & (a[..., 3] < 255)).sum())
    return len(edge_colors(a)), soft


def to_hex(c):
    return "#%02x%02x%02x" % tuple(c)


def from_hex(s):
    return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))


if __name__ == "__main__":
    src, dst = sys.argv[1], sys.argv[2]
    im = Image.open(src)
    col = from_hex(sys.argv[3]) if len(sys.argv) > 3 else pick([im])
    out, st = fix(im, col)
    out.save(dst)
    print(dst.split("/")[-1], "renk", to_hex(col), "yari saydam silinen", st["soft"], "silinen dis piksel", st["erased"],
          "yerinde boyanan", st["painted"])

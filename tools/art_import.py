"""Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/.

PixelLab uretimi MCP araclariyla yapilir (unzoom_image vb.); bu betik onun oncesini ve sonrasini yapar:
  python3 art_import.py plan                 # art_manifest.json: her referansin hedef dosyasi, grubu, yonu
  python3 art_import.py upload GRUP [URL]    # gruptaki referanslari PixelLab'e yukler (ref kaydeder)
  python3 art_import.py unzoom GRUP          # yuklenenler icin PixelLab unzoom_image baslatir (0.1 hak / gorsel)
  python3 art_import.py maps [GRUP|ANAHTAR]  # bolge konseptlerini uc katmana boler (art_maps.py; hak harcamaz)
  python3 art_import.py library [GRUP]       # islenmis gorselleri PixelLab hesabina kaydeder (Objects / galeri + klasor)
  python3 art_import.py balance              # kalan uretim hakki
  python3 art_import.py pending GRUP         # is baslatilmamis girdiler (anahtar + upload ref)
  python3 art_import.py job ANAHTAR=JOB ...  # baslatilan islerin kimliklerini kaydeder
  python3 art_import.py fetch                # biten islerin ham ciktisini tools/art_raw/ altina indirir
  python3 art_import.py process [GRUP]       # ham cikti -> arka plan temizligi, kirpma, ayna -> game/art/
  python3 art_import.py sheet GRUP [raw]     # inceleme tablosu (scratch klasorune)
Ham ciktilar saklanir: son islem (kesme, ayna) uretim hakki harcamadan yeniden yapilabilir.
"""
import glob
import json
import os
import re
import subprocess
import sys
from collections import deque

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REF = os.path.join(ROOT, "Majimon Character & Maps")
RAW = os.path.join(ROOT, "tools", "art_raw")
ART = os.path.join(ROOT, "game", "art")
MANIFEST = os.path.join(ROOT, "tools", "art_manifest.json")
DATA = os.path.join(ROOT, "game", "data")
DOWNLOAD = "https://api.pixellab.ai/mcp/images/%s/download"

# Referansta SOLA bakanlar (ordu saga bakmali -> ayna) ve SAGA bakan yaratiklar (sola bakmali -> ayna).
# Elle isaretlenir (inceleme tablolarindan); listede olmayan oldugu gibi kalir.
FLIP = set()
FLIP_FILE = os.path.join(ROOT, "tools", "art_flip.json")
# Kapali beyaz bolgeleri (bacak arasi vb.) seffaf yapma: beyaz govdeli yaratiklar icin kapatilir.
KEEP_POCKETS = set()


def slug(name):
    """'Timber Wolf' -> 'timber_wolf' (dosya adi)."""
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


def load():
    """Manifest sozlugu (anahtar -> girdi)."""
    return json.load(open(MANIFEST)) if os.path.exists(MANIFEST) else {}


def save(m):
    """Manifesti yazar."""
    json.dump(m, open(MANIFEST, "w"), indent=1, ensure_ascii=False, sort_keys=True)


def plan():
    """Referans dosyalarini oyun verisindeki kimliklerle esler; var olan girdilerin is bilgisini korur."""
    m = load()
    classes = json.load(open(os.path.join(DATA, "classes.json")))
    fusions = json.load(open(os.path.join(DATA, "fusions.json")))
    regions = json.load(open(os.path.join(DATA, "regions.json")))
    cards = json.load(open(os.path.join(DATA, "cards.json")))
    cards = cards["cards"] if isinstance(cards, dict) else cards

    def add(key, group, src, out, kind, face=""):
        assert os.path.exists(os.path.join(REF, src)), src
        e = m.get(key, {})
        e.update({"group": group, "src": src, "out": out, "kind": kind, "face": face})
        m[key] = e

    add("hero", "1_core", "Main Character & Lunamon/Main-Character.png", "hero/hero.png", "sprite", "right")
    add("lunamon", "1_core", "Main Character & Lunamon/LunaMon.png", "companion/lunamon.png", "sprite", "right")
    low = lambda s: s.lower()
    base_files = {low(os.path.basename(f)[:-4]): f for f in glob.glob(os.path.join(REF, "Temel Majimon", "*.png")) if "-Q" not in f}
    evo_files = {low(os.path.basename(f)[:-4]): f for f in glob.glob(os.path.join(REF, "Evolved Majimon", "*.png"))}
    fus_files = {low(os.path.basename(f)[:-4]): f for f in glob.glob(os.path.join(REF, "Fusion Majimon", "*.png"))}
    for c in classes:
        add("base_" + c["id"], "1_core", os.path.relpath(base_files[low(c["base"])], REF), "majimon/%s.png" % c["id"], "sprite", "right")
        add("evo_" + c["id"], "1_core", os.path.relpath(evo_files[low(c["evo"])], REF), "majimon/%s_evo.png" % c["id"], "sprite", "right")
    for f in fusions:
        add("fusion_" + f["id"].replace("+", "_"), "5_fusion", os.path.relpath(fus_files[low(f["name"])], REF),
            "fusion/%s.png" % f["id"].replace("+", "_"), "sprite", "right")
    mon_files = {low(os.path.basename(f)[:-4]): f for f in glob.glob(os.path.join(REF, "Act * Monster", "*", "*.png"))}
    for r in regions:
        for mo in r["monsters"]:
            add("enemy_" + slug(mo["name"]), "3_act1_monsters" if r["act"] == 1 else "6_act2_monsters",
                os.path.relpath(mon_files[low(mo["name"])], REF), "enemy/%s.png" % slug(mo["name"]), "sprite", "left")
    card_files = {low(os.path.basename(f)[:-4].split("_", 1)[1]).replace("_", " "): f
                  for f in glob.glob(os.path.join(REF, "Cards", "Nameless Card Designs", "*", "*.png"))}
    norm = lambda s: re.sub(r"[^a-z0-9]", "", s.lower())
    card_files = {norm(k): v for k, v in card_files.items()}
    for c in cards:
        add("card_" + c["id"], "4_cards", os.path.relpath(card_files[norm(c["name"])], REF), "cards/%s.png" % c["id"], "card")
    reg_files = sorted(glob.glob(os.path.join(REF, "Act * Regions", "*.png")), key=os.path.basename)
    for r, f in zip(regions, reg_files):
        assert norm(r["name"]) in norm(os.path.basename(f)), (r["name"], f)
        add("region_%02d" % r["idx"], "2_act1_maps" if r["act"] == 1 else "7_act2_maps", os.path.relpath(f, REF),
            "regions/r%02d" % r["idx"], "map")
    save(m)
    groups = {}
    for e in m.values():
        groups[e["group"]] = groups.get(e["group"], 0) + 1
    print(len(m), "girdi", dict(sorted(groups.items())))


MCP_URL = "https://api.pixellab.ai/mcp"
_mcp = {}


def _mcp_post(body, timeout=120):
    """PixelLab MCP sunucusuna tek JSON-RPC istegi (anahtar ~/.claude.json'daki bu projenin ayarindan okunur)."""
    if "auth" not in _mcp:
        cfg = json.load(open(os.path.expanduser("~/.claude.json")))
        _mcp["auth"] = cfg["projects"][ROOT]["mcpServers"]["pixellab"]["headers"]["Authorization"]
    import tempfile
    # curl sistem sertifikalarini kullanir; anahtar komut satirinda gorunmesin diye ayarlar stdin'den verilir
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as fb:
        json.dump(body, fb)
    hdr = tempfile.NamedTemporaryFile("r", suffix=".hdr", delete=False)
    hdr.close()
    cfg = ['header = "Authorization: %s"' % _mcp["auth"], 'header = "Content-Type: application/json"',
           'header = "Accept: application/json, text/event-stream"', 'data-binary = "@%s"' % fb.name,
           'dump-header = "%s"' % hdr.name, 'max-time = %d' % timeout, 'url = "%s"' % MCP_URL]
    if _mcp.get("session"):
        cfg.append('header = "Mcp-Session-Id: %s"' % _mcp["session"])
    try:
        text = subprocess.run(["curl", "-sS", "-X", "POST", "-K", "-"], input="\n".join(cfg), capture_output=True, text=True).stdout
        for line in open(hdr.name):
            if line.lower().startswith("mcp-session-id:"):
                _mcp["session"] = line.split(":", 1)[1].strip()
    finally:
        os.remove(fb.name)
        os.remove(hdr.name)
    if not text.strip():
        return None
    if text.lstrip().startswith("{"):
        return json.loads(text)
    out = None
    for line in text.splitlines():
        if line.startswith("data:"):
            try:
                d = json.loads(line[5:].strip())
            except Exception:
                continue
            if "result" in d or "error" in d:
                out = d
    return out


def mcp_call(tool, args, timeout=600):
    """Bir PixelLab aracini cagirir; donen metni verir."""
    if not _mcp.get("ready"):
        _mcp_post({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {
            "protocolVersion": "2025-03-26", "capabilities": {}, "clientInfo": {"name": "majimon-art-import", "version": "1.0"}}})
        _mcp_post({"jsonrpc": "2.0", "method": "notifications/initialized"})
        _mcp["ready"] = True
        _mcp["id"] = 1
    _mcp["id"] += 1
    d = _mcp_post({"jsonrpc": "2.0", "id": _mcp["id"], "method": "tools/call", "params": {"name": tool, "arguments": args}}, timeout)
    if d is None or "error" in d:
        raise RuntimeError("%s: %s" % (tool, d))
    return "\n".join(c.get("text", "") for c in d["result"].get("content", []) if c.get("type") == "text")


def unzoom(group):
    """Gruptaki yuklenmis ama isi baslatilmamis girdiler icin unzoom_image baslatir (0.1 hak / gorsel)."""
    m = load()
    n = 0
    for k in sorted(m):
        e = m[k]
        if e["group"] != group or e.get("job") or not e.get("upload"):
            continue
        text = mcp_call("unzoom_image", {"image_url": e["upload"]})
        j = re.search(r"job_id: ([0-9a-f-]{36})", text)
        if not j:
            print("HATA", k, text[:200])
            continue
        e["job"] = j.group(1)
        e["tool"] = "unzoom_image"
        save(m)
        n += 1
    print(n, "is baslatildi")


FOLDERS = {"1_core": "Majimon 1 - Hero, LunaMon, Majimon", "2_act1_maps": "Majimon 2 - Act 1 Maps",
           "3_act1_monsters": "Majimon 3 - Act 1 Monsters", "4_cards": "Majimon 4 - Cards", "5_fusion": "Majimon 5 - Fusion Majimon",
           "6_act2_monsters": "Majimon 6 - Act 2 Monsters", "7_act2_maps": "Majimon 7 - Act 2 Maps"}
LIB_FILE = os.path.join(ROOT, "tools", "art_library.json")
OBJECT_MAX = 256        # PixelLab nesneleri en cok 256x256; daha buyukleri Creator galerisine gider
MAP_TILE = 64           # bolge sahnesi PixelLab haritasina bu boyda kare karolarla aktarilir


def display_name(k, e):
    """PixelLab kutuphanesinde gorunen ad (referans dosya adindan)."""
    base = os.path.splitext(os.path.basename(e["src"]))[0]
    if k == "hero":
        return "Hero"
    if k == "lunamon":
        return "LunaMon"
    if k.startswith("base_"):
        return "Base - " + base
    if k.startswith("evo_"):
        return "Evolved - " + base
    if k.startswith("fusion_"):
        return "Fusion - " + base
    if k.startswith("enemy_"):
        mm = re.search(r"Act (\d+) - Region (\d+)", e["src"])
        return "A%s R%02d - %s" % (mm.group(1), int(mm.group(2)), base)
    if k.startswith("card_"):
        return "Card - %s (%s)" % (re.sub(r"^\d+_", "", base).replace("_", " "), e["src"].split("/")[-2])
    if k.startswith("region_"):
        return "Map R%s - %s" % (k.split("_")[1], re.sub(r"^\d+_|_Concept$", "", base).replace("_", " "))
    return base


def _lib_upload(path, state):
    """Bir dosyayi PixelLab'e yukler; upload:<id> dondurur (yukleme adresi 10 dakikada bir yenilenir)."""
    import time
    if time.time() - state.get("t", 0) > 600:
        state["url"] = re.search(r"https://api\.pixellab\.ai/v2/uploads/\S+", mcp_call("get_upload_url", {})).group(0)
        state["t"] = time.time()
    with open(path, "rb") as fh:
        out = subprocess.run(["curl", "-sS", "-F", "file=@-;filename=upload.png", state["url"]], stdin=fh, capture_output=True, text=True).stdout
    return json.loads(out)["ref"]


def library(group=None):
    """Islenmis gorselleri PixelLab hesabina kaydeder: sprite -> Objects (animate_object ile sonradan canlandirilir),
    256 px'i asan sprite, kart ve harita katmanlari -> Creator galerisi; hepsi grup klasorune dosyalanir. Uretim hakki harcamaz."""
    import tempfile
    m = load()
    lib = json.load(open(LIB_FILE)) if os.path.exists(LIB_FILE) else {"folders": {}, "assets": {}}
    state = {}

    def keep():
        with open(LIB_FILE, "w") as fh:
            json.dump(lib, fh, indent=1, sort_keys=True)

    def folder(g):
        if g not in lib["folders"]:
            text = mcp_call("manage_project", {"action": "create_folder", "name": FOLDERS[g]})
            lib["folders"][g] = re.search(r"project_id: ([0-9a-f-]{36})", text).group(1)
            keep()
        return lib["folders"][g]

    def put(key, path, name, desc, g, as_object):
        if key in lib["assets"]:
            return
        ref = _lib_upload(path, state)
        if as_object:
            text = mcp_call("import_object", {"image_url": ref, "name": name})
            mm = re.search(r"imported object ([0-9a-f-]{36})", text)
            kind = "object"
        else:
            text = mcp_call("save_to_asset", {"image": ref, "target": "gallery:new", "name": name, "description": desc})
            mm = re.search(r"gallery:([0-9a-f-]{36})", text)
            kind = "gallery"
        if not mm:
            print("HATA", key, text[:200])
            return
        try:
            mcp_call("add_to_project", {"project_id": folder(g), "asset_id": mm.group(1)})
        except Exception as ex:
            print("klasor HATA", key, str(ex)[:160])
        lib["assets"][key] = {"kind": kind, "id": mm.group(1), "name": name}
        keep()
        print(kind, name, flush=True)

    for k in sorted(m):
        e = m[k]
        if group and e["group"] != group:
            continue
        name = display_name(k, e)
        try:
            if e["kind"] == "sprite" and e.get("size"):
                facing = "facing right" if e["face"] == "right" else "facing left"
                put(k, os.path.join(ART, e["out"]), name, "%s, side view %s, pixel art sprite, transparent background" % (name, facing),
                    e["group"], max(e["size"]) <= OBJECT_MAX)
            elif e["kind"] == "card" and e.get("size"):
                im = Image.open(os.path.join(ART, e["out"]))
                f = max(1, round(im.height / e["raw_size"][1]))     # oyun dosyasi tam sayi katla buyutulmustur
                small = im.resize((im.width // f, im.height // f), Image.NEAREST)
                with tempfile.NamedTemporaryFile(suffix=".png", delete=False) as tf:
                    small.save(tf.name)
                put(k, tf.name, name, "%s, card frame with art, empty name and description boxes, pixel art" % name, e["group"], False)
                os.remove(tf.name)
            elif e["kind"] == "map" and e.get("raw"):
                n = k.split("_")[1]
                for layer, what in (("top", "top scenery strip"), ("ground", "seamless ground tile"), ("front", "foreground strip, transparent")):
                    path = os.path.join(ART, "regions", "r%s_%s.png" % (n, layer))
                    if os.path.exists(path):
                        put(k + ":" + layer, path, "%s - %s" % (name, layer), "%s, %s, horizontally seamless, top-down pixel art" % (name, what),
                            e["group"], False)
        except Exception as ex:
            print("HATA", k, str(ex)[:200])
    # bolge sahneleri: oyundaki yerlesimle birlestirilir, 64 px karolara bolunur ve PixelLab haritasi (Maps) olarak kurulur
    import art_maps
    for k in sorted(m):
        e = m[k]
        if e["kind"] != "map" or not e.get("raw") or (group and e["group"] != group) or (k + ":map") in lib["assets"]:
            continue
        try:
            name = display_name(k, e)
            sc = art_maps.scene(k)
            cols, rows = sc.width // MAP_TILE, sc.height // MAP_TILE
            refs = []
            for r in range(rows):
                for q in range(cols):
                    with tempfile.NamedTemporaryFile(suffix=".png", delete=False) as tf:
                        sc.crop((q * MAP_TILE, r * MAP_TILE, (q + 1) * MAP_TILE, (r + 1) * MAP_TILE)).save(tf.name)
                    refs.append(_lib_upload(tf.name, state))
                    os.remove(tf.name)
            text = mcp_call("import_tiles", {"kind": "tiles", "images": refs, "tile_size": MAP_TILE, "tile_type": "square_topdown",
                                             "tile_view": "high top-down", "name": name,
                                             "description": "%s battlefield, top-down pixel art scene cut into tiles" % name})
            gid = re.search(r"id: ([0-9a-f-]{36})", text).group(1)
            text = mcp_call("create_map", {"name": name, "tile_group_id": gid})
            mid = re.search(r"\(([0-9a-f-]{36})\)", text).group(1)
            ops = [{"op": "place", "layer": 0, "tile": r * cols + q, "cells": [[q, r]], "level": 0, "stack": 1}
                   for r in range(rows) for q in range(cols)]
            mcp_call("place_map_tiles", {"map_id": mid, "ops": ops})
            for aid in (mid, gid):
                try:
                    mcp_call("add_to_project", {"project_id": folder(e["group"]), "asset_id": aid})
                except Exception as ex:
                    print("klasor HATA", k, str(ex)[:160])
            lib["assets"][k + ":map"] = {"kind": "map", "id": mid, "tiles": gid, "name": name}
            keep()
            print("map", name, flush=True)
        except Exception as ex:
            print("HATA", k, str(ex)[:200])
    print(len(lib["assets"]), "varlik PixelLab kutuphanesinde")


def upload(group, url=None):
    """Gruptaki henuz yuklenmemis referanslari yukler."""
    m = load()
    if url is None:
        url = re.search(r"https://api\.pixellab\.ai/v2/uploads/\S+", mcp_call("get_upload_url", {})).group(0)
    for k in sorted(m):
        e = m[k]
        if e["group"] != group or e.get("upload") or e.get("job"):
            continue
        with open(os.path.join(REF, e["src"]), "rb") as fh:
            out = subprocess.run(["curl", "-sS", "-F", "file=@-;filename=upload.png", url], stdin=fh, capture_output=True, text=True).stdout
        try:
            e["upload"] = json.loads(out)["ref"]
        except Exception:
            print("HATA", k, out[:200])
            continue
        save(m)
    pending(group)


def pending(group):
    """Is baslatilmamis girdileri yazar."""
    m = load()
    for k in sorted(m):
        e = m[k]
        if e["group"] == group and not e.get("job"):
            print(k, e.get("upload", "-"))


def set_jobs(pairs):
    """ANAHTAR=JOB ciftlerini kaydeder."""
    m = load()
    for p in pairs:
        k, j = p.split("=")
        assert k in m, k
        m[k]["job"] = j
        m[k].pop("raw", None)
    save(m)


def fetch():
    """Is kimligi olup ham dosyasi olmayanlari indirir."""
    m = load()
    n = 0
    for k in sorted(m):
        e = m[k]
        if not e.get("job") or e.get("raw"):
            continue
        dst = os.path.join(RAW, k + ".png")
        code = subprocess.run(["curl", "-sS", "-L", "-o", dst, "-w", "%{http_code}", DOWNLOAD % e["job"]], capture_output=True, text=True).stdout
        if code == "200":
            e["raw"] = os.path.relpath(dst, ROOT)
            im = Image.open(dst)
            e["raw_size"] = list(im.size)
            n += 1
        else:
            print("bekliyor", k, code)
            if os.path.exists(dst):
                os.remove(dst)
    save(m)
    print(n, "indirildi")


def cutout(im, keep_pockets=False, tol=14, pocket_min=10):
    """Kenardan baslayan beyaz zemini seffaf yapar; kapali beyaz cepleri (>= pocket_min piksel) de temizler."""
    im = im.convert("RGBA")
    w, h = im.size
    px = im.load()
    border = [px[x, y][:3] for x in range(w) for y in (0, h - 1)] + [px[x, y][:3] for y in range(h) for x in (0, w - 1)]
    bg = max(set(border), key=border.count)
    is_bg = lambda c: max(abs(c[0] - bg[0]), abs(c[1] - bg[1]), abs(c[2] - bg[2])) <= tol
    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            q.append((x, y))
    while q:
        x, y = q.popleft()
        if x < 0 or y < 0 or x >= w or y >= h or seen[y * w + x] or not is_bg(px[x, y]):
            continue
        seen[y * w + x] = 1
        px[x, y] = (0, 0, 0, 0)
        q.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    if not keep_pockets:
        strict = lambda c: max(abs(c[0] - bg[0]), abs(c[1] - bg[1]), abs(c[2] - bg[2])) <= 4
        for y0 in range(h):
            for x0 in range(w):
                if seen[y0 * w + x0] or px[x0, y0][3] == 0 or not strict(px[x0, y0]):
                    continue
                comp = []
                q.append((x0, y0))
                while q:
                    x, y = q.popleft()
                    if x < 0 or y < 0 or x >= w or y >= h or seen[y * w + x] or px[x, y][3] == 0 or not strict(px[x, y]):
                        continue
                    seen[y * w + x] = 1
                    comp.append((x, y))
                    q.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
                if len(comp) >= pocket_min:
                    for x, y in comp:
                        px[x, y] = (0, 0, 0, 0)
    return im


def process(group=None):
    """Ham ciktilari oyun dosyalarina cevirir (sprite: kesme + kirpma + ayna; kart: yalniz dis zemin)."""
    m = load()
    flip = set(json.load(open(FLIP_FILE))) if os.path.exists(FLIP_FILE) else set()
    opts = json.load(open(os.path.join(ROOT, "tools", "art_opts.json"))) if os.path.exists(os.path.join(ROOT, "tools", "art_opts.json")) else {}
    import art_cards
    card_layout = {}
    n = 0
    for k in sorted(m):
        e = m[k]
        if (group and e["group"] != group) or not e.get("raw") or e["kind"] == "map":
            continue
        im = Image.open(os.path.join(ROOT, e["raw"]))
        o = opts.get(k, {})
        im = cutout(im, keep_pockets=e["kind"] == "card" or o.get("keep_pockets", False), tol=o.get("tol", 14),
                    pocket_min=o.get("pocket_min", 10))
        box = im.getbbox()
        if box:
            im = im.crop(box)
        if k in flip:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        if e["kind"] == "card":
            im, card_layout[os.path.splitext(os.path.basename(e["out"]))[0]] = art_cards.finish(im)
        dst = os.path.join(ART, e["out"])
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        im.save(dst)
        e["size"] = list(im.size)
        n += 1
    save(m)
    if card_layout:
        path = os.path.join(ART, "cards", "layout.json")
        old = json.load(open(path)) if os.path.exists(path) else {}
        old.update(card_layout)
        # bulunamayan kutu, ayni nadirlikteki (ayni cerceve) kartlarin ortancasindan alinir
        rarity_of = {os.path.splitext(os.path.basename(e["out"]))[0]: e["src"].split("/")[-2] for e in m.values() if e["kind"] == "card"}
        for cid, lay in old.items():
            for part in ("rarity", "name", "desc"):
                if part in lay:
                    continue
                same = [o[part] for c2, o in old.items() if part in o and rarity_of.get(c2) == rarity_of.get(cid)]
                if same:
                    lay[part] = [sorted(v[i] for v in same)[len(same) // 2] for i in range(4)]
                    print("ortanca kullanildi:", cid, part)
        with open(path, "w") as fh:
            json.dump(old, fh, indent=1, sort_keys=True)
    print(n, "dosya islendi")


def sheet(group, raw=False, out_dir="/private/tmp/claude-501/s/861880102722/scratchpad/px"):
    """Grup icin etiketli inceleme tablosu (koyu damali zemin; ham ya da islenmis)."""
    m = load()
    keys = [k for k in sorted(m) if m[k]["group"] == group and m[k].get("raw") and m[k]["kind"] != "map"]
    cell, cols, per = 250, 5, 25
    for s in range(0, len(keys), per):
        part = keys[s:s + per]
        rows = (len(part) + cols - 1) // cols
        im = Image.new("RGB", (cols * cell, rows * (cell + 14)), (52, 56, 70))
        d = ImageDraw.Draw(im)
        for i, k in enumerate(part):
            e = m[k]
            a = Image.open(os.path.join(ROOT, e["raw"]) if raw else os.path.join(ART, e["out"])).convert("RGBA")
            f = min((cell - 6) / a.width, (cell - 6) / a.height)
            f = max(1, int(f)) if f >= 1 else f
            a = a.resize((max(1, int(a.width * f)), max(1, int(a.height * f))), Image.NEAREST)
            x0, y0 = (i % cols) * cell, (i // cols) * (cell + 14)
            for cy in range(0, cell, 25):
                for cx in range(0, cell, 25):
                    if (cx // 25 + cy // 25) % 2:
                        d.rectangle([x0 + cx, y0 + cy, x0 + cx + 24, y0 + cy + 24], fill=(66, 72, 90))
            im.paste(a, (x0 + (cell - a.width) // 2, y0 + (cell - a.height) // 2), a)
            d.text((x0 + 3, y0 + cell), "%s %dx%d" % (k[:26], *Image.open(os.path.join(ROOT, e["raw"])).size), fill=(255, 235, 90))
        name = os.path.join(out_dir, "sheet_%s_%d%s.png" % (group, s // per, "_raw" if raw else ""))
        im.save(name)
        print(name, len(part))


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "plan":
        plan()
    elif cmd == "upload":
        upload(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else None)
    elif cmd == "maps":
        import art_maps
        m = load()
        for k in sorted(m):
            if m[k]["kind"] == "map" and m[k].get("raw") and (len(sys.argv) < 3 or sys.argv[2] in (k, m[k]["group"])):
                print(k, art_maps.build(k, "/private/tmp/claude-501/s/861880102722/scratchpad/px"))
    elif cmd == "library":
        library(sys.argv[2] if len(sys.argv) > 2 else None)
    elif cmd == "unzoom":
        unzoom(sys.argv[2])
    elif cmd == "balance":
        print(mcp_call("get_balance", {}))
    elif cmd == "pending":
        pending(sys.argv[2])
    elif cmd == "job":
        set_jobs(sys.argv[2:])
    elif cmd == "fetch":
        fetch()
    elif cmd == "process":
        process(sys.argv[2] if len(sys.argv) > 2 else None)
    elif cmd == "sheet":
        sheet(sys.argv[2], len(sys.argv) > 3 and sys.argv[3] == "raw")
    else:
        print(__doc__)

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
  python3 art_import.py characters [ANAHTAR] # PixelLab Character'larinin yon ve animasyon karelerini indirir (hak harcamaz)
  python3 art_import.py chars-create [ANAHTAR ...]            # sprite'tan PixelLab Character kurar (0,25 hak; yon uretmez)
  python3 art_import.py chars-animate [ANAHTAR ...] [--only=Ad] [--redo]  # animasyonlari siraya koyar (1 hak / animasyon)
  python3 art_import.py anims [ANAHTAR ...]  # Character kareleri -> game/art/<tur>/anim/<kimlik>_<klip>.png sayfalari (hak harcamaz)
  python3 art_import.py fx                   # atmosfer partikulleri: tools/art_raw/fx -> game/art/fx (hak harcamaz)
  python3 art_import.py vfx-fetch            # vurus / skill efektlerinin sayfalarini indirir (art_vfx.json; hak harcamaz)
  python3 art_import.py vfx                  # efekt sayfalari -> game/art/vfx/<anahtar>.png seritleri + index.json
Ham ciktilar saklanir: son islem (kesme, ayna) uretim hakki harcamadan yeniden yapilabilir.
"""
import glob
import json
import os
import re
import subprocess
import sys
from collections import deque

from PIL import Image, ImageChops, ImageDraw, ImageStat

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
           "6_act2_monsters": "Majimon 6 - Act 2 Monsters", "7_act2_maps": "Majimon 7 - Act 2 Maps",
           "8_ui": "Majimon 8 - UI", "9_fx": "Majimon 9 - FX"}   # 8_ui: PixelLab'te dogrudan uretilen arayuz gorselleri (konsepti yok; ornek: imlec)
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


CHAR_DOWNLOAD = "https://api.pixellab.ai/mcp/characters/%s/download"


def characters(key=None):
    """PixelLab Character'larinin (art_library.json "characters") yon ve animasyon karelerini
    tools/art_raw/<anahtar>_character/ altina indirir: rotations/<yon>.png, anim/<ad>/NN.png (yalniz bakis yonu). Hak harcamaz."""
    import shutil
    import tempfile
    import zipfile
    lib = json.load(open(LIB_FILE))
    for k, c in sorted(lib.get("characters", {}).items()):
        if key and k != key:
            continue
        with tempfile.TemporaryDirectory() as tmp:
            z = os.path.join(tmp, "c.zip")
            code = subprocess.run(["curl", "-sS", "-L", "-o", z, "-w", "%{http_code}", CHAR_DOWNLOAD % c["id"]], capture_output=True, text=True).stdout
            if code != "200":
                print("bekliyor", k, code)   # 423: bitmemis is var
                continue
            dst = os.path.join(RAW, k + "_character")
            for part in ("rotations", "anim"):   # ref.png (bizim tuvale oturtulmus sprite'imiz) kalir
                shutil.rmtree(os.path.join(dst, part), ignore_errors=True)
            count = {}
            with zipfile.ZipFile(z) as zf:
                for name in sorted(zf.namelist()):
                    part = name.split("/")
                    if not name.endswith(".png") or ".." in part:
                        continue
                    if len(part) == 3 and part[1] == "rotations":
                        out = os.path.join(dst, "rotations", slug(part[2][:-4]) + ".png")
                    elif len(part) == 5 and part[1] == "animations" and part[3] == c["facing"]:
                        anim = slug(part[2])
                        out = os.path.join(dst, "anim", anim, "%02d.png" % count.get(anim, 0))
                        count[anim] = count.get(anim, 0) + 1
                    else:
                        continue
                    os.makedirs(os.path.dirname(out), exist_ok=True)
                    with open(out, "wb") as fh:
                        fh.write(zf.read(name))
            print(k, "->", os.path.relpath(dst, ROOT), count)
    hero_anims()
    unit_anims([key] if key else None)


ANIM_FILE = os.path.join(ROOT, "tools", "art_anims.json")
CHAR_CANVAS = 256    # Character tuvali (PixelLab animasyon tuvaliyle ayni; en cok 256)
CHAR_FIT = 232       # figurun en uzun kenari bundan buyukse tuvale sigmasi icin kucultulur (hareket payi kalir)
CHAR_FOOT = 12       # figurun altinda birakilan bosluk
CHAR_OPEN_CLIPS = ("Run", "Death")   # bitis karesi verilmeyen klipler: kosu dongude kalir, olum duran poza donmez
CHAR_ENEMY_FACING = "south-west"   # dusmanlar sola bakar
CHAR_ENEMY_ACTS = (1,)             # animasyonu uretilen Act'ler (regions.json "act")
CHAR_ENEMY_CLIPS = ("Walk", "Attack", "Death")
CHAR_BOSS_CLIPS = ("Idle", "Walk", "Attack", "Skill", "Death")
CHAR_FACING = "south-east"   # oyundaki bakis yonu (saga bakan 3/4 gorunum); animasyon yalnizca bu yonde uretilir


def char_plan():
    """Canlandirilacak formlar: anahtar -> {name, sprite (game/art yolu), subject, body, anims: {ad: hareket}}.
    9 temel + 9 Evolved form (Idle, Walk, Run, Attack, Skill) ve LunaMon (Idle, Walk, Run). Tarif: art_anims.json."""
    spec = json.load(open(ANIM_FILE))
    classes = json.load(open(os.path.join(DATA, "classes.json")))
    plan = {}
    for c in classes:
        s = spec["classes"][c["id"]]
        for form, suffix in (("base", ""), ("evo", "_evo")):
            anims = dict(spec["moves"][s["body"]])
            for name in ("Idle", "Walk", "Run", "Attack", "Skill"):   # sinifa ozel tarif govde tarifinin yerine gecer
                anims[name] = s.get(name, anims.get(name))
            plan["%s_%s" % (form, c["id"])] = {"name": c[form], "sprite": "majimon/%s%s.png" % (c["id"], suffix),
                                              "subject": s[form], "body": s["body"], "anims": anims}
    plan["lunamon"] = {"name": "LunaMon", "sprite": "companion/lunamon.png", "subject": spec["lunamon"]["subject"],
                       "body": spec["lunamon"]["body"], "anims": dict(spec["moves"][spec["lunamon"]["body"]])}
    plan.update(enemy_plan(spec))
    return plan


def enemy_plan(spec=None):
    """Canlandirilacak dusmanlar (CHAR_ENEMY_ACTS): "enemy_<kimlik>" -> char_plan ile ayni bicim + facing, folder.
    Normal dusman Walk, Attack, Death; Region Boss Idle, Walk, Attack, Skill, Death. Sola bakarlar."""
    spec = spec or json.load(open(ANIM_FILE))
    plan = {}
    for r in json.load(open(os.path.join(DATA, "regions.json"))):
        if r["act"] not in CHAR_ENEMY_ACTS:
            continue
        for m in r["monsters"]:
            s = spec["enemies"][slug(m["name"])]
            moves = spec["enemy_moves"][s["body"]]
            clips = CHAR_BOSS_CLIPS if m["role"] == "boss" else CHAR_ENEMY_CLIPS
            plan["enemy_" + slug(m["name"])] = {
                "name": "A%d R%02d - %s" % (r["act"], r["idx"], m["name"]), "sprite": "enemy/%s.png" % slug(m["name"]),
                "subject": s["subject"], "body": s["body"], "role": m["role"], "region": r["idx"],
                "anims": {c: s.get(c, moves.get(c)) for c in clips},
                "facing": CHAR_ENEMY_FACING, "folder": "3_act1_monsters" if r["act"] == 1 else "6_act2_monsters"}
    return plan


def char_ref(k, p):
    """Formun sprite'ini CHAR_CANVAS tuvale oturtur (gerekirse CHAR_FIT'e kucultur) ve tools/art_raw/<k>_character/
    altina ref.png ile aynasini yazar. (klasor, tuvaldeki figur, olcek) dondurur."""
    im = Image.open(os.path.join(ART, p["sprite"])).convert("RGBA")
    scale = min(1.0, CHAR_FIT / float(max(im.size)))
    if scale < 1.0:
        im = im.resize((round(im.width * scale), round(im.height * scale)), Image.NEAREST)
    c = Image.new("RGBA", (CHAR_CANVAS, CHAR_CANVAS), (0, 0, 0, 0))
    c.paste(im, ((CHAR_CANVAS - im.width) // 2, CHAR_CANVAS - CHAR_FOOT - im.height), im)
    d = os.path.join(RAW, k + "_character")
    os.makedirs(d, exist_ok=True)
    c.save(os.path.join(d, "ref.png"))
    c.transpose(Image.FLIP_LEFT_RIGHT).save(os.path.join(d, "ref_mirror.png"))
    return d, im, scale


def chars_create(keys):
    """Oyundaki sprite'tan PixelLab Character kurar (uretim yok: butun yonler bizden, 0,25 hak). Sprite CHAR_CANVAS
    tuvale oturtulur (gerekirse CHAR_FIT'e kucultulur). Kullanici yalnizca bakis yonunu istedigi icin oteki yonler
    uretilmez: saga bakanlara ayni sprite, sola bakanlara aynasi konur. Kimlik art_library.json "characters"a yazilir."""
    lib = json.load(open(LIB_FILE))
    plan = char_plan()
    st = {}
    for k in keys:
        if k in lib["characters"]:
            print("var:", k)
            continue
        p = plan[k]
        d, im, scale = char_ref(k, p)
        right = _lib_upload(os.path.join(d, "ref.png"), st)
        left = _lib_upload(os.path.join(d, "ref_mirror.png"), st)
        facing = p.get("facing", CHAR_FACING)
        folder = p.get("folder", "1_core")
        own, other = (("south-east", "east", "north-east", "north"), ("south-west", "west", "north-west"))
        if facing.endswith("west"):   # sprite sola bakiyor: sola bakan yonlere kendisi, saga bakanlara aynasi
            own, other = ("south-west", "west", "north-west", "north"), ("south-east", "east", "north-east")
        dirs = {x: right for x in own}
        dirs.update({x: left for x in other})
        text = mcp_call("create_character", {"name": p["name"], "description": p["subject"], "mode": "v3", "n_directions": 8,
                                             "view": "low top-down", "reference_image_url": right, "direction_images": dirs})
        mm = re.search(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}", text)
        if not mm:
            print("HATA", k, text[:400])
            continue
        lib["characters"][k] = {"id": mm.group(0), "name": p["name"], "facing": facing, "folder": folder,
                                "canvas": [CHAR_CANVAS, CHAR_CANVAS], "figure": list(im.size), "scale": round(scale, 4),
                                "animations": {}}
        with open(LIB_FILE, "w") as fh:
            json.dump(lib, fh, indent=1, sort_keys=True)
        try:
            mcp_call("add_to_project", {"project_id": lib["folders"][folder], "asset_id": mm.group(0)})
        except RuntimeError as ex:
            print("klasor:", k, str(ex)[:200])
        print("kuruldu:", k, mm.group(0), "figur", im.size, "olcek", round(scale, 3))


def chars_animate(keys, only=None, redo=False):
    """Formlarin animasyonlarini siraya koyar (pixminimax, 8 kare, yalnizca bakis yonu: animasyon basina 1 hak).
    Baslangic ve bitis karesi duran pozdur; boylece klip kendi basina doner (CHAR_OPEN_CLIPS haric: kosu dongude kalir).
    Grup kimlikleri kutuphaneye yazilir; --redo eskisini siler."""
    lib = json.load(open(LIB_FILE))
    plan = char_plan()
    st = {}
    for k in keys:
        c = lib["characters"][k]
        ref = None
        for name, action in plan[k]["anims"].items():
            if (only and name not in only) or (name in c["animations"] and not redo):
                continue
            if ref is None:
                ref = _lib_upload(os.path.join(char_ref(k, plan[k])[0], "ref.png"), st)
            args = {"character_id": c["id"], "directions": [c["facing"]], "mode": "pixminimax", "frame_count": 8,
                    "animation_name": name, "action_description": action, "subject_description": plan[k]["subject"]}
            closed = name not in CHAR_OPEN_CLIPS
            if closed:
                args["end_frame_url"] = ref
            old = c["animations"].get(name, {}).get("group")
            if old:   # yeniden uretim: eskisi hesapta kalmasin
                try:
                    mcp_call("delete_animation", {"character_id": c["id"], "animation_group_id": old})
                except RuntimeError as ex:
                    print("silinemedi:", k, name, str(ex)[:160])
            import time
            mm = None
            for attempt in range(40):   # PixelLab ayni anda sinirli sayida is alir: dolu ise bekleyip yeniden dener
                try:
                    text = mcp_call("animate_character", args)
                except RuntimeError as ex:
                    text = "HATA " + str(ex)
                mm = re.search(r"group[^0-9a-f]*([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})", text)
                if mm:
                    break
                if attempt == 0:
                    print("bekliyor:", k, name, " ".join(text.split())[:260], flush=True)
                time.sleep(45)
            if not mm:
                print("HATA", k, name, " ".join(text.split())[:300])
                continue
            c["animations"][name] = {"group": mm.group(1), "frames": 9,
                                     "made_with": "pixminimax custom" + (", ends at the rest pose" if closed else ", open cycle")}
            with open(LIB_FILE, "w") as fh:
                json.dump(lib, fh, indent=1, sort_keys=True)
            print("sirada:", k, name, " ".join(l.strip() for l in text.splitlines() if l.strip().startswith(("cost", "status", "group")))[:200], flush=True)


HERO_CELL = 256      # animasyon karesinin kenari (PixelLab tuvali); game/scripts/systems/visuals.gd HERO_CELL ile ayni
HERO_ANCHOR = "cast"  # ilk karesi duran poz olan (ozel) animasyon: figurun yeri ve boyu bundan olculur


def hero_anims():
    """Ana karakterin animasyon karelerini oyun sayfalarina cevirir: tools/art_raw/hero_character/anim/<ad>/NN.png ->
    game/art/hero/anim/<ad>.png (yan yana HERO_CELL karelik hucreler). Duran figurun merkezi hucre merkezine kaydirilir;
    boylece oyun, kareyi duragan sprite ile ayni noktaya cizer. Hak harcamaz."""
    src = os.path.join(RAW, "hero_character", "anim")
    if not os.path.isdir(src):
        return
    ref = Image.open(os.path.join(src, HERO_ANCHOR, "00.png")).convert("RGBA")
    box = ref.getbbox()
    dx = HERO_CELL // 2 - (box[0] + box[2]) // 2
    dy = HERO_CELL // 2 - (box[1] + box[3]) // 2
    static = Image.open(os.path.join(ART, "hero", "hero.png")).size
    if abs((box[3] - box[1]) - static[1]) > 2:
        print("UYARI: animasyondaki figur boyu", box[3] - box[1], "duragan sprite", static[1])
    out_dir = os.path.join(ART, "hero", "anim")
    os.makedirs(out_dir, exist_ok=True)
    for name in sorted(os.listdir(src)):
        frames = sorted(glob.glob(os.path.join(src, name, "*.png")))
        if not frames:
            continue
        sheet_im = Image.new("RGBA", (HERO_CELL * len(frames), HERO_CELL), (0, 0, 0, 0))
        for i, f in enumerate(frames):
            im = Image.open(f).convert("RGBA")
            if im.size != (HERO_CELL, HERO_CELL):
                print("UYARI: beklenmeyen kare boyu", f, im.size)
            cell = Image.new("RGBA", (HERO_CELL, HERO_CELL), (0, 0, 0, 0))
            cell.paste(im, (dx, dy))
            sheet_im.paste(cell, (i * HERO_CELL, 0))
        sheet_im.save(os.path.join(out_dir, name + ".png"))
    print("hero animasyon sayfalari:", os.path.relpath(out_dir, ROOT), "figur boyu", box[3] - box[1], "kaydirma", (dx, dy))


UNIT_DEATH_FROM = 3   # olum klibinin oyuna giren ilk karesi: ilk kareler duran poz ve (cogu klipte) tuvalden tasan vurus izi
UNIT_LOOP_SEARCH = 4  # acik kosu klibinde son karenin eslestigi kare ilk bu kadar kare icinde aranir


def _frame_diff(a, b):
    """Iki karenin ortalama piksel farki (0 = ayni)."""
    return sum(ImageStat.Stat(ImageChops.difference(a, b)).mean) / 4.0


def unit_anims(keys=None):
    """Majimon, LunaMon ve canavar Character karelerini oyun sayfalarina cevirir (hak harcamaz):
    tools/art_raw/<anahtar>_character/anim/<klip>/NN.png -> game/art/<tur>/anim/<kimlik>_<klip>.png (yan yana
    CHAR_CANVAS karelik hucreler; kareler tuvaldeki yeriyle kalir, oyun figuru CHAR_FOOT / CHAR_FIT ile hizalar:
    game/scripts/systems/visuals.gd UNIT_CELL / UNIT_FOOT / UNIT_FIT ayni degerlerdir).
    - Kapali klip (son kare = ilk kare): son kare atilir; sayfa bastan sona dongudur.
    - Acik kosu (Run): ilk kareler duran pozdan kosuya gecistir; son karenin en cok benzedigi kareden sonrasi alinir,
      boylece sayfa temiz bir dongudur.
    - Olum (Death): UNIT_DEATH_FROM karesinden baslar, son kare bostur."""
    plan = char_plan()
    n = 0
    for k in sorted(plan):
        if keys and k not in keys:
            continue
        src = os.path.join(RAW, k + "_character", "anim")
        if not os.path.isdir(src):
            continue
        sprite = plan[k]["sprite"]
        out_dir = os.path.join(ART, os.path.dirname(sprite), "anim")
        os.makedirs(out_dir, exist_ok=True)
        base = os.path.splitext(os.path.basename(sprite))[0]
        for clip in sorted(os.listdir(src)):
            frames = [Image.open(f).convert("RGBA") for f in sorted(glob.glob(os.path.join(src, clip, "*.png")))]
            if len(frames) < 4:
                continue
            if any(im.size != (CHAR_CANVAS, CHAR_CANVAS) for im in frames):
                print("UYARI: beklenmeyen kare boyu", k, clip)
            step = sum(_frame_diff(frames[i], frames[i + 1]) for i in range(len(frames) - 1)) / (len(frames) - 1)
            if clip == "death":
                use = frames[UNIT_DEATH_FROM:]
            elif _frame_diff(frames[0], frames[-1]) <= max(1.5, 0.5 * step):
                use = frames[:-1]
            elif clip == "run":
                j = min(range(1, UNIT_LOOP_SEARCH + 1), key=lambda i: _frame_diff(frames[-1], frames[i]))
                use = frames[j + 1:]
            else:
                print("UYARI: kapanmayan klip (son kare atildi)", k, clip, round(_frame_diff(frames[0], frames[-1]), 1))
                use = frames[:-1]
            sheet_im = Image.new("RGBA", (CHAR_CANVAS * len(use), CHAR_CANVAS), (0, 0, 0, 0))
            for i, im in enumerate(use):
                sheet_im.paste(im, (i * CHAR_CANVAS, 0))
            sheet_im.save(os.path.join(out_dir, "%s_%s.png" % (base, clip)))
            n += 1
    print("birim animasyon sayfalari:", n)


def fx():
    """Atmosfer partikulleri (GDD 13.1): tools/art_raw/fx/*.png (PixelLab'te uretilen 32 px nesneler, klasor
    "Majimon 9 - FX") -> game/art/fx/. Yalnizca bos kenarlar kirpilir; piksel degismez."""
    src = os.path.join(RAW, "fx")
    n = 0
    for f in sorted(os.listdir(src)) if os.path.isdir(src) else []:
        if not f.endswith(".png"):
            continue
        im = Image.open(os.path.join(src, f)).convert("RGBA")
        box = im.getbbox()
        if box:
            im = im.crop(box)
        os.makedirs(os.path.join(ART, "fx"), exist_ok=True)
        im.save(os.path.join(ART, "fx", f))
        n += 1
    print(n, "partikul islendi")


VFX = os.path.join(ROOT, "tools", "art_vfx.json")
VFX_URL = "https://api.pixellab.ai/mcp/pixel-tools/%s/%s.%s"


def vfx_fetch():
    """Vurus ve skill efektleri (GDD 13.1): PixelLab VFX aracinda kurulup "My effects"e kaydedilen efektlerin
    disa aktarimini (sayfa PNG + kare JSON) tools/art_raw/vfx/ altina indirir. Tarif: tools/art_vfx.json."""
    out = os.path.join(RAW, "vfx")
    os.makedirs(out, exist_ok=True)
    n = 0
    for e in json.load(open(VFX, encoding="utf-8"))["effects"]:
        for ext in ("png", "json"):
            dst = os.path.join(out, "%s.%s" % (e["key"], ext))
            r = subprocess.run(["curl", "-sS", "-f", "--max-time", "60", "-o", dst, VFX_URL % (e["image"], e["slug"], ext)],
                               capture_output=True, text=True)
            if r.returncode:
                print("  indirilemedi:", e["key"], ext, r.stderr.strip()[:120])
            else:
                n += 1
    print(n, "dosya indirildi")


def vfx():
    """Efekt sayfalari -> game/art/vfx/<anahtar>.png (kareler tek sirada) ve index.json (kare sayisi, hucre
    boyutu, pivot, hiz, zemine oturma). Sondaki bos kareler atilir; `last` verilmisse o kareden sonrasi
    kullanilmaz. Piksel degismez."""
    src = os.path.join(RAW, "vfx")
    dst = os.path.join(ART, "vfx")
    os.makedirs(dst, exist_ok=True)
    index = {}
    for e in json.load(open(VFX, encoding="utf-8"))["effects"]:
        k = e["key"]
        png, meta = os.path.join(src, k + ".png"), os.path.join(src, k + ".json")
        if not (os.path.exists(png) and os.path.exists(meta)):
            print("  eksik:", k)
            continue
        im = Image.open(png).convert("RGBA")
        frames = json.load(open(meta, encoding="utf-8"))["frames"]
        cells = [im.crop((f["frame"]["x"], f["frame"]["y"], f["frame"]["x"] + f["frame"]["w"],
                          f["frame"]["y"] + f["frame"]["h"])) for f in frames]
        if int(e.get("last", 0)) > 0:
            cells = cells[:int(e["last"])]
        while len(cells) > 1 and cells[-1].getbbox() is None:
            cells.pop()
        w, h = cells[0].size
        strip = Image.new("RGBA", (w * len(cells), h), (0, 0, 0, 0))
        for i, c in enumerate(cells):
            strip.paste(c, (i * w, 0))
        strip.save(os.path.join(dst, k + ".png"))
        pv = frames[0].get("pivot", {"x": 0.5, "y": 0.5})
        index[k] = {"frames": len(cells), "w": w, "h": h, "px": round(pv["x"] * w), "py": round(pv["y"] * h),
                    "fps": e["fps"], "ground": bool(e.get("ground", False))}
    with open(os.path.join(dst, "index.json"), "w", encoding="utf-8") as f:
        json.dump(index, f, indent=1, sort_keys=True)
        f.write("\n")
    print(len(index), "efekt islendi")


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
    if group in (None, "1_core"):
        hero_anims()
    if group is None:
        unit_anims()
    if group in (None, "9_fx"):
        fx()
    if group is None:
        vfx()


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
    elif cmd == "characters":
        characters(sys.argv[2] if len(sys.argv) > 2 else None)
    elif cmd == "chars-create":
        chars_create(sys.argv[2:] or sorted(char_plan()))
    elif cmd == "chars-animate":
        chars_animate([a for a in sys.argv[2:] if not a.startswith("--")] or sorted(char_plan()),
                      only=[a[7:] for a in sys.argv[2:] if a.startswith("--only=")] or None, redo="--redo" in sys.argv)
    elif cmd == "anims":
        unit_anims(sys.argv[2:] or None)
    elif cmd == "vfx-fetch":
        vfx_fetch()
    elif cmd == "vfx":
        vfx()
    elif cmd == "fx":
        fx()
    elif cmd == "sheet":
        sheet(sys.argv[2], len(sys.argv) > 3 and sys.argv[3] == "raw")
    else:
        print(__doc__)

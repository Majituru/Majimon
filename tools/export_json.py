# -*- coding: utf-8 -*-
"""
export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv)

Godot yerlesimi (GDD §14.1, §15.1):
  godot_data/*.json            → res://data/
  godot_data/test_vectors.json → res://tests/test_vectors.json
  godot_data/i18n/strings.csv  → res://i18n/strings.csv

Kurallar
- Godot JSON.parse_string() tum sayilari float dondurur; GameData int alanlari int() ile cevirir (GDD §15.1).
- Bu dosyalar elle duzenlenmez. Bir sayi degisecekse content.py degisir ve scriptler yeniden calistirilir.
- Yalnizca simulasyona ait alanlar (sim_w, sim_value) disa aktarilmaz.
- Script once veri butunlugunu dogrular; bir hata bulursa hicbir dosya yazmadan durur.
- OYUN TAMAMEN INGILIZCEDIR (GDD §0.2, §14.6): i18n/strings.csv yalnizca "keys,en" sutunlarini tasir; Turkce tasarim
  alanlari (desc_tr, text_tr, name_tr, hit_type_tr, theme) oyuncuya giden hicbir dosyaya yazilmaz. Ingilizce metinde
  Turkce harf veya izin verilmeyen bir karakter bulunursa script dosya yazmadan durur.
"""
import csv
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import content as C  # noqa: E402
import sim as S  # noqa: E402

P = C.PARAMS
OUT = os.path.join(os.path.dirname(HERE), "godot_data")
SCHEMA_VERSION = C.VERSION  # GameData: params.version == "2.0" degilse hata verir

ERR = []


def check(cond, msg):
    if not cond:
        ERR.append(msg)


# ---------------------------------------------------------------------------
# 1) Butunluk kontrolleri
# ---------------------------------------------------------------------------
CLASS_IDS = [c["id"] for c in C.CLASSES]
ELEM_TO_CLASS = {c["element"]: c["id"] for c in C.CLASSES}


def stat_ok(stat):
    base, _, arg = stat.partition(":")
    if base not in C.STAT_DEFS:
        return False
    if arg:
        return all(a in CLASS_IDS for a in arg.split("+"))
    return True


check(C.VERSION == "2.0", "content.VERSION 2.0 degil")
check(len(C.NODES) == 79, "Node sayisi 79 degil: %d" % len(C.NODES))
check(len(C.CARDS) == 42, "kart sayisi 42 degil: %d" % len(C.CARDS))
check(len(C.FUSIONS) == 28, "Fusion sayisi 28 degil")
check(len(C.REGIONS) == 20, "bolge sayisi 20 degil")
check(len(C.BOSS_ABILITIES) == 10, "Boss yetenek sayisi 10 degil")
check(len(C.CLASSES) == 9, "sinif sayisi 9 degil")
check(len(C.REBIRTH_NODES) == 18, "Rebirth kaydi 18 degil")
check(len({n["id"] for n in C.NODES}) == len(C.NODES), "yinelenen Node id")
check(len({c["id"] for c in C.CARDS}) == len(C.CARDS), "yinelenen kart id")
check([g["idx"] for g in C.REGIONS] == list(range(1, 21)), "bolge idx 1..20 sirali degil")

for n in C.NODES:
    nid = n["id"]
    check(n["parent"] is None or n["parent"] in C.NODE_BY_ID, "%s: ust Node yok (%s)" % (nid, n["parent"]))
    check(len(n["costs"]) == n["max_lv"], "%s: costs uzunlugu max_lv degil" % nid)
    check(len(n["level_tf"]) == n["max_lv"], "%s: level_tf uzunlugu max_lv degil" % nid)
    check(all(isinstance(c, int) and c >= 1 for c in n["costs"]), "%s: fiyat pozitif tam sayi degil" % nid)
    if n["currency"] == "nc" and nid != "awakening":
        for a, b in zip(n["costs"], n["costs"][1:]):
            check(b >= a * 1.10 - 1e-9 or C.round_price(a * 1.10) == b, "%s: seviye fiyati x1.10 kuralini bozuyor (%s→%s)" % (nid, a, b))
    check(n["currency"] in ("nc", "mc"), "%s: bilinmeyen para birimi" % nid)
    for s, v in n["effects"]:
        check(stat_ok(s), "%s: bilinmeyen stat %s" % (nid, s))
        check(isinstance(v, (int, float)), "%s: efekt degeri sayi degil" % nid)
    for u in n["unlocks"]:
        kind, _, arg = u.partition(":")
        check((kind in ("class", "evolve") and arg in CLASS_IDS) or (kind == "passive" and arg in C.PASSIVES),
              "%s: gecersiz unlock %s" % (nid, u))
for c in C.CARDS:
    for s, v in c["effects"]:
        check(stat_ok(s), "kart %s: bilinmeyen stat %s" % (c["id"], s))
    check(c["rarity"] in C.RARITIES, "kart %s: nadirlik" % c["id"])
    req = c["req"]
    if req:
        ok = (req.startswith("class:") and req[6:] in CLASS_IDS) or \
             (req.startswith("classes:") and all(x in CLASS_IDS for x in req[8:].split("+"))) or \
             req.startswith("elements>=") or req.startswith("mythic_awakening") or req.startswith("fusions>=")
        check(ok, "kart %s: gecersiz req %s" % (c["id"], req))
for n in C.REBIRTH_NODES:
    check(n["parent"] is None or any(m["id"] == n["parent"] for m in C.REBIRTH_NODES), "rb %s: ust yok" % n["id"])
check(sum(n["cost"] for n in C.REBIRTH_NODES if n["path"] != "hidden") == 25, "RC agaci toplami 25 degil")
for g in C.REGIONS:
    for k in g["boss_kit"]:
        check(k in C.BOSS_ABILITIES, "bolge %d: bilinmeyen Boss yetenegi %s" % (g["idx"], k))
    check(g["advantage"] in CLASS_IDS, "bolge %d: avantaj sinifi yok" % g["idx"])
    check({r for r, _ in g["monsters"]} == {"front", "tank", "back", "swarm", "boss"}, "bolge %d: rol eksik" % g["idx"])
for a, b, *_ in C.FUSIONS:
    check(a in ELEM_TO_CLASS and b in ELEM_TO_CLASS and a != b, "Fusion %s+%s: gecersiz element" % (a, b))
for el, p in C.PASSIVES.items():
    check(stat_ok(p["stat"]), "pasif %s: stat yok" % el)
for k, (kind, cap, desc) in C.STAT_DEFS.items():
    check(kind in ("pct", "add", "flag", "count"), "stat %s: tur %s" % (k, kind))
for r in C.WAVE_PATTERN:
    check(r in C.ENEMY_ROLES, "dalga deseni: rol %s" % r)
check(C.GAME_LANGUAGE == "en", "GAME_LANGUAGE 'en' degil")
check(len(C.ACHIEVEMENTS) == 31, "basarim sayisi 31 degil")
check(len({a[0] for a in C.ACHIEVEMENTS}) == len(C.ACHIEVEMENTS), "yinelenen basarim id")
for _aid, _an, _ad, _cond in C.ACHIEVEMENTS:
    _kind = _cond.split(":")[0] if ":" in _cond else "counter"
    check(_kind in ("node", "boss", "flag", "counter"), "basarim %s: kosul turu %s" % (_aid, _cond))
    if _kind == "node":
        check(_cond[5:] in C.NODE_BY_ID, "basarim %s: Node yok %s" % (_aid, _cond))
    if _kind == "boss":
        check(S.is_boss_floor(int(_cond[5:])), "basarim %s: %s Boss kati degil" % (_aid, _cond))
    if _kind == "counter":
        check(re.fullmatch(r"[a-z_]+ (>=|<=) [0-9]+", _cond) is not None, "basarim %s: sayac kosulu %s" % (_aid, _cond))

# Ingilizce metin tablosu da yazmadan ONCE dogrulanir (GDD §0.2, §14.6)
TR_LETTERS = re.compile(r"[çğıöşüÇĞİÖŞÜâîûÂÎÛ]")
ALLOWED_NON_ASCII = set(C.EN_ALLOWED_NON_ASCII)
rows = []


def s(key, en):
    if not isinstance(en, str) or not en.strip():
        ERR.append("strings.csv: %s bos" % key)
        return
    if TR_LETTERS.search(en):
        ERR.append("strings.csv: %s Turkce harf iceriyor: %r" % (key, en))
    bad = sorted({ch for ch in en if ord(ch) > 127 and ch not in ALLOWED_NON_ASCII})
    if bad:
        ERR.append("strings.csv: %s izinsiz karakter %s" % (key, "".join(bad)))
    rows.append((key, en))


for _key, _en, _cat in C.game_strings():
    s(_key, _en)
keys = [r[0] for r in rows]
if len(keys) != len(set(keys)):
    ERR.append("yinelenen i18n anahtari: %s" % sorted({k for k in keys if keys.count(k) > 1}))
for k in keys:
    if not re.fullmatch(r"[a-z0-9_]+(\.[a-z0-9_+]+)+", k):
        ERR.append("gecersiz i18n anahtari: %s" % k)
if ERR:
    print("BUTUNLUK HATALARI (%d):" % len(ERR))
    for e in ERR:
        print("  -", e)
    raise SystemExit(1)

# ---------------------------------------------------------------------------
# 2) Dosyalar
# ---------------------------------------------------------------------------
os.makedirs(os.path.join(OUT, "i18n"), exist_ok=True)
WRITTEN = []


def dump(name, obj):
    path = os.path.join(OUT, name)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, indent=1, allow_nan=False)
        f.write("\n")
    WRITTEN.append((name, os.path.getsize(path)))


params = {"version": SCHEMA_VERSION, "language": C.GAME_LANGUAGE}
params.update(P)
dump("params.json", params)

dump("enemy_roles.json", {
    "roles": {k: {f: v for f, v in r.items() if f not in ("name_tr", "name_en")} for k, r in C.ENEMY_ROLES.items()},
    "wave_pattern": C.WAVE_PATTERN,
    "role_unlock_floor": C.ROLE_UNLOCK_FLOOR,
})

dump("regions.json", [dict(idx=g["idx"], act=g["act"], name=g["name"], theme=g["theme_en"], element=g["element"],
                           advantage=g["advantage"], monsters=[dict(role=r, name=m) for r, m in g["monsters"]],
                           boss_kit=g["boss_kit"]) for g in C.REGIONS])

# Oyuncuya gorunen ad/aciklama strings.csv'dedir (boss_ability.<id>.name/.desc); JSON yalnizca sayilari tasir.
dump("boss_abilities.json", {k: {f: v for f, v in a.items() if f not in ("desc_tr", "name_en", "desc_en")}
                             for k, a in C.BOSS_ABILITIES.items()})

dump("classes.json", [{k: v for k, v in c.items() if k not in ("hit_type_tr", "hit_type_en")} for c in C.CLASSES])

dump("passives.json", {el: dict(stat=p["stat"], base=p["base"]) for el, p in C.PASSIVES.items()})

dump("upgrade_lines.json", {k: dict(base_cost=u["base_cost"], kind=u["kind"]) for k, u in C.UPGRADE_LINES.items()})

nodes_out = []
for n in C.NODES:
    gx, gy = C.node_grid_pos(n)
    nodes_out.append(dict(
        id=n["id"], name=n["name"], branch=n["branch"], tier=n["tier"], d=n["d"], l=n["l"], grid=[gx, gy],
        parent=n["parent"], max_lv=n["max_lv"], currency=n["currency"], costs=n["costs"], level_tf=n["level_tf"],
        effects=[[s, v] for s, v in n["effects"]], unlocks=n["unlocks"], sealed_until_rebirth=n["sealed_until_rebirth"]))
dump("nodes.json", nodes_out)

dump("rebirth_nodes.json", [dict(id=n["id"], name=n["name"], path=n["path"], cost=n["cost"], parent=n["parent"],
                                 special_cost=n.get("special_cost"), repeatable=bool(n.get("repeatable", False)))
                            for n in C.REBIRTH_NODES])

dump("cards.json", dict(
    rarities=C.RARITIES,
    rarity_weights=C.RARITY_BASE_WEIGHTS,
    luck1_delta=C.CARD_LUCK_1_DELTA,
    luck2_delta=C.CARD_LUCK_2_DELTA,
    mythic_awakening_mult=C.MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT,
    rarity_colors=C.RARITY_COLORS,
    cards=[dict(id=c["id"], rarity=c["rarity"], name=c["name"], req=c["req"], max_stack=c["max_stack"],
                effects=[[s, v] for s, v in c["effects"]]) for c in C.CARDS],
))

dump("fusions.json", [dict(id="%s+%s" % (a, b), a=a, b=b, name=nm, theme=th, skill=sk) for a, b, nm, th, sk in C.FUSIONS])

# stats.json: StatSystem icin tur + tavan. Turkce aciklama (STAT_DEFS desc) yalnizca GDD §3'tedir, oyuna girmez.
dump("stats.json", {k: dict(kind=kind, cap=cap) for k, (kind, cap, _desc) in C.STAT_DEFS.items()})

# achievements.json: Steamworks'te ayni API adlariyla tanimlanir; ad/aciklama strings.csv'de (ach.<id>.name/.desc)
dump("achievements.json", [dict(id=a, steam_api_name="ACH_" + a.upper(), condition=cond)
                           for a, _n, _d, cond in C.ACHIEVEMENTS])

# ---------------------------------------------------------------------------
# 3) Test vektorleri (Formulas.gd, GDD §15.2 / §15.6-A) — simulatorun KENDI fonksiyonlarindan
# ---------------------------------------------------------------------------
TV = []


def tv(fn, args, expect):
    if isinstance(expect, float):
        assert math.isfinite(expect)
    TV.append(dict(fn=fn, args=args, expect=expect))


def with_asc(asc, f, *a):
    old = S.ENDLESS_SHIFT
    S.ENDLESS_SHIFT = P["endless_asc_floors"] * asc
    try:
        return f(*a)
    finally:
        S.ENDLESS_SHIFT = old


FLOORS = [1, 2, 5, 6, 10, 17, 30, 49, 50, 51, 60, 99, 100, 101, 150, 190, 199, 200, 201, 202, 250, 333, 500, 777, 998, 999]
for F in FLOORS:
    for asc in ([0, 3, 50, 300] if F > 200 else [0]):
        tv("enemy_floor", [F, asc], with_asc(asc, S.enemy_floor, F))
        tv("hp", [F, asc], with_asc(asc, S.hp_base, F))
        tv("dmg", [F, asc], with_asc(asc, S.dmg_base, F))
    tv("moncoin", [F], S.moncoin_base(F))
    tv("nodecoin", [F, False], S.nodecoin_base(F, False))
    tv("nodecoin", [F, True], S.nodecoin_base(F, True))
    tv("is_boss_floor", [F], bool(S.is_boss_floor(F)))
    tv("is_milestone_floor", [F], bool(S.is_milestone_floor(F)))
    tv("region_index", [F], S.region_index(F))
for L in [0, 1, 2, 5, 9, 10, 11, 20, 25, 50, 99, 100, 101, 250, 600]:
    tv("M", [L], S.upg_dmg_mult(L))
    tv("V", [L], S.upg_hp_mult(L))
for k, u in C.UPGRADE_LINES.items():
    for L in [0, 1, 10, 37, 100, 250]:
        tv("upgrade_cost", [u["base_cost"], L], S.upgrade_cost(k, L))
    for L, n in [(0, 1), (0, 10), (37, 25), (100, 100)]:
        tv("upgrade_cost_bulk", [u["base_cost"], L, n], sum(S.upgrade_cost(k, L + i) for i in range(n)))
for k in [0, 1, 2, 9, 10, 19, 30, 60]:
    tv("unit_cost", [k], S.unit_cost(k))
for dens in range(0, 6):
    for F in [1, 2, 3, 4, 5, 6, 999]:
        tv("floor_coin_units", [dens, F], S.floor_coin_units(dens, F))
# Momentum Climb (GDD §2.4): Blitz son kati, Trail Memory dalga sayisi ve coin telafisi
for B in [0, 10, 20, 30, 50, 100, 200, 340, 990]:
    for lv in range(0, 7):
        for sw in (False, True):
            tv("blitz_last_floor", [B, lv, sw], S.blitz_last_floor(B, lv, sw))
for thin in [0.0, 0.06, 0.12, 0.18, 0.24, 0.30, 0.36]:
    tv("trail_waves", [thin], S.trail_waves(thin))
for dens in range(0, 6):
    for F in [1, 4, 12, 999]:
        for w in range(1, 11):
            tv("trail_coin_scale", [dens, F, w], S.trail_coin_scale(dens, F, w))
for bal, price, exp in [(100.0, 100.0, True), (99.9999999999, 100.0, True), (99.99, 100.0, False), (1e90, 1e90 * (1 + 1e-12), True),
                        (0.0, 1.0, False)]:
    got = bool(bal >= price * (1.0 - 1e-9))
    assert got == exp, (bal, price)
    tv("can_afford", [bal, price], got)
# bulk kapali form = dongu toplami (Formulas.upgrade_cost_bulk)
for t in TV:
    if t["fn"] == "upgrade_cost_bulk":
        b, L, n = t["args"]
        g = P["upgrade_cost_growth"]
        closed = b * g ** L * (g ** n - 1) / (g - 1)
        assert abs(closed - t["expect"]) <= 1e-9 * max(1.0, abs(t["expect"])), t
dump("test_vectors.json", dict(version=SCHEMA_VERSION, tolerance_rel=1e-9,
                               note="abs(a-b) <= 1e-9 * max(1, |b|). Uretici: tools/export_json.py (sim.py fonksiyonlari).",
                               vectors=TV))

# ---------------------------------------------------------------------------
# 4) i18n/strings.csv (keys,en) — OYUN YALNIZCA INGILIZCE (GDD §0.2, §14.6)
# ---------------------------------------------------------------------------
path = os.path.join(OUT, "i18n", "strings.csv")
with open(path, "w", encoding="utf-8", newline="") as f:
    w = csv.writer(f)
    w.writerow(["keys", "en"])
    w.writerows(rows)
WRITTEN.append(("i18n/strings.csv", os.path.getsize(path)))

# ---------------------------------------------------------------------------
# 5) README
# ---------------------------------------------------------------------------
readme = """# godot_data (Majimon v%s)

Bu klasör `tools/export_json.py` tarafından `tools/content.py`'den üretilir. **Elle düzenlemeyin.**

| Dosya | Godot'taki yeri |
|---|---|
| `*.json` (test_vectors hariç) | `res://data/` |
| `test_vectors.json` | `res://tests/test_vectors.json` |
| `achievements.json` | `res://data/` (Steam başarımları: `id`, `steam_api_name`, `condition`) |
| `i18n/strings.csv` | `res://i18n/strings.csv` (TranslationServer CSV içe aktarımı, tek dil: `en`) |

- `JSON.parse_string()` tüm sayıları float döndürür. `GameData` int alanlarını (`max_lv`, `cost` (RC), `max_stack`,
  `idx`, `d`, `l`, `adds`, `hits`, `tier`, `grid`) `int()` ile çevirir (GDD §15.1).
- `params.version` "%s" değilse `GameData` hata verir.
- `test_vectors.json`: her vektör `Formulas.<fn>(args...)` çağrısıdır; `abs(a-b) <= 1e-9 * max(1, |b|)` (GDD §15.6-A).
- **Oyun tamamen İngilizcedir** (GDD §0.2, §14.6). `i18n/strings.csv` başlığı `keys,en`; Project Settings →
  Localization'a yalnızca `strings.en.translation` eklenir, `locale/fallback = "en"`. Oyuncuya görünen her metin
  `tr("anahtar")` ile gelir; `.gd`/`.tscn` içinde sabit oyuncu metni yazılmaz. Değişkenli metinler
  `tr(key).format({...})` kullanır (ör. `ui.hud.floor` → `"Floor {floor}"`).
- Metinler yalnızca ASCII ve `★×→–—…·` sembollerini içerir; pixel font bu sembolleri de içermelidir (GDD §13).
- `res://data/` altındaki hiçbir dosyada Türkçe metin yoktur; stat açıklamaları yalnızca GDD §3'tedir.

Yeniden üretmek için: `python tools/sim_report.py && python tools/build_gdd.py && node tools/md2docx.js && python tools/build_excel.py && python tools/export_json.py && python3 tools/build_map.py && python tools/crosscheck.py`
""" % (SCHEMA_VERSION, SCHEMA_VERSION)
open(os.path.join(OUT, "README.md"), "w", encoding="utf-8").write(readme)

for nm, sz in WRITTEN:
    print("  %-22s %8d bayt" % (nm, sz))
print("yazildi: %s (%d dosya, %d test vektoru, %d metin satiri)" % (OUT, len(WRITTEN), len(TV), len(rows)))

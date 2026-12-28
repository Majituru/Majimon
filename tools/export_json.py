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
check(len(C.NODES) == 128, "Node sayisi 128 degil: %d" % len(C.NODES))
for _n in C.NODES:
    _ic = C.node_icon(_n)   # simge: PixelLab simgesi (ham dosya var olmali) ya da bir formun sprite'i
    check(os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), "art_raw", "icons", _ic + ".png")) if ":" not in _ic
          else _ic.split(":")[1] in [c["id"] for c in C.CLASSES], "Node simgesi yok: %s -> %s" % (_n["id"], _ic))
    for _x in _n["excludes"]:
        check(_x in C.NODE_BY_ID and _n["id"] in C.NODE_BY_ID[_x]["excludes"], "Node dislama karsiliksiz: %s -> %s" % (_n["id"], _x))
    for _c in _n["needs"]:
        check(_c in C.CLASS_BY_ID, "Node sinif bagi bilinmeyen sinif: %s -> %s" % (_n["id"], _c))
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
            check(b > a and (b >= a * 1.10 - 1e-9 or C.round_price(a * 1.10) == b),
                  "%s: seviye fiyati x1.10 / +1 kuralini bozuyor (%s→%s)" % (nid, a, b))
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
    check(r in C.ENEMY_ROLES, "kat deseni: rol %s" % r)
check(C.GAME_LANGUAGE == "en", "GAME_LANGUAGE 'en' degil")
check(len(C.ACHIEVEMENTS) == 31, "basarim sayisi 31 degil")
_ALL_ACH = C.ACHIEVEMENTS + C.GAME_ACHIEVEMENTS
check(len({a[0] for a in _ALL_ACH}) == len(_ALL_ACH), "yinelenen basarim id")
for _aid in [a[0] for a in _ALL_ACH]:
    check(_aid in C.ACH_ICON, "basarim %s: simge yok (ACH_ICON)" % _aid)
    check(os.path.exists(os.path.join(HERE, "art_raw", "icons", C.ACH_ICON.get(_aid, "") + ".png")), "basarim %s: simge dosyasi yok" % _aid)
for _aid, _an, _ad, _cond in _ALL_ACH:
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
                           boss_kit=g["boss_kit"], boss_dmg=g.get("boss_dmg", 1.0)) for g in C.REGIONS])

# Oyuncuya gorunen ad/aciklama strings.csv'dedir (boss_ability.<id>.name/.desc); JSON yalnizca sayilari tasir.
dump("boss_abilities.json", {k: {f: v for f, v in a.items() if f not in ("desc_tr", "name_en", "desc_en")}
                             for k, a in C.BOSS_ABILITIES.items()})

dump("classes.json", [{k: v for k, v in c.items() if k not in ("hit_type_tr", "hit_type_en")} for c in C.CLASSES])

dump("passives.json", {el: dict(stat=p["stat"], base=p["base"]) for el, p in C.PASSIVES.items()})

dump("upgrade_lines.json", {k: dict(base_cost=u["base_cost"], kind=u["kind"], growth=u.get("growth", 0.0))
                            for k, u in C.UPGRADE_LINES.items()})      # growth 0 = params.upgrade_cost_growth
dump("wares.json", [dict(id=w["id"], name=w["name"], price=w["price"], stats=[[s, v] for s, v in w["stats"]]) for w in C.WARES])

nodes_out = []
for n in C.NODES:
    gx, gy = C.node_grid_pos(n)
    nodes_out.append(dict(
        id=n["id"], name=n["name"], branch=n["branch"], tier=n["tier"], d=n["d"], l=n["l"], grid=[gx, gy],
        parent=n["parent"], max_lv=n["max_lv"], currency=n["currency"], costs=n["costs"], level_tf=n["level_tf"],
        effects=[[s, v] for s, v in n["effects"]], unlocks=n["unlocks"], sealed_until_rebirth=n["sealed_until_rebirth"],
        excludes=n["excludes"], needs=n["needs"], per_class=n["per_class"], req_rebirth=n["req_rebirth"],
        slot=list(n["slot"]) if n["slot"] else None, icon=C.node_icon(n)))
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
# Steam'e gitmeyen oyun ici basarimlarda steam_api_name bostur; icon = art/icons anahtari; reveal = ne zaman gorunur
dump("achievements.json", [dict(id=a, steam_api_name=("ACH_" + a.upper()) if i < len(C.ACHIEVEMENTS) else "", condition=cond,
                                icon=C.ACH_ICON[a], reveal=C.ACH_REVEAL.get(a, ""))
                           for i, (a, _n, _d, cond) in enumerate(C.ACHIEVEMENTS + C.GAME_ACHIEVEMENTS)])

# dev_profiles.json: F12 test profilleri (GDD §12.5) — sim oyuncusunun Rekor Boss F50 / F90'daki, ilk Rebirth'ten
# sonraki, Act 2'de F150'yi ilk gectigi (Rebirth'ten once) ve Crown anindaki hali (sim_report.py::dev_profiles)
_simr = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "sim_results.json")))
_devp = _simr.get("dev_profiles") or {}
check(set(_devp) == {"f50", "f100", "r1", "act2", "crown"},
      "dev_profiles: sim_results.json'da f50 / f100 / r1 / act2 / crown yok (sim_report.py'yi calistir)")
_rb_ids = {n["id"] for n in C.REBIRTH_NODES}
for _k, _v in _devp.items():
    for _nid, _lv in _v["nodes"].items():
        check(_nid in C.NODE_BY_ID and 1 <= _lv <= C.NODE_BY_ID[_nid]["max_lv"],
              "dev_profiles: %s Node %s:%s gecersiz (sim_report.py'yi yeniden calistir)" % (_k, _nid, _lv))
    for _rid in _v.get("rb", []):
        check(_rid in _rb_ids, "dev_profiles: %s Rebirth Node %s gecersiz" % (_k, _rid))
dump("dev_profiles.json", _devp)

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


FLOORS = [1, 2, 5, 6, 10, 17, 30, 49, 50, 51, 60, 99, 100, 101, 150, 185, 186, 187, 190, 199, 200, 201, 202, 250, 333, 500, 777, 998, 999]
ASC_FROM = C.PARAMS["endless_enemy_floor_min"]     # Ascension bu katin ustundeki katlari geri ceker (Crown sonrasi)
for F in FLOORS:
    for asc in ([0, 1, 3, 50, 300] if F > ASC_FROM else [0, 3]):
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
for L in [0, 1, 2, 5, 10, 25]:
    tv("skill_mastery_mult", [L], S.skill_mastery_mult(L))
    tv("upgrade_cost", [C.UPGRADE_LINES["skill_mastery"]["base_cost"], L, C.UPGRADE_LINES["skill_mastery"]["growth"]],
       S.upgrade_cost("skill_mastery", L))                                           # kendi fiyat carpani olan satir
    tv("upgrade_cost_bulk", [C.UPGRADE_LINES["skill_mastery"]["base_cost"], L, 3, C.UPGRADE_LINES["skill_mastery"]["growth"]],
       sum(S.upgrade_cost("skill_mastery", L + i) for i in range(3)))
for F in [1, 4, 5, 6, 10, 15, 20, 95, 100, 105, 195, 205, 995]:
    tv("shop_floor", [F], bool(S.shop_floor(F)))
for unit, price, count in [(51.0, 1.0, 0), (51.0, 0.8, 1), (1234.5, 1.5, 3), (8.3e9, 1.2, 2), (2.0e15, 1.0, 7)]:
    tv("ware_price", [unit, price, count], S.ware_price(unit, price, count))
for k, u in C.UPGRADE_LINES.items():
    if "growth" in u:
        continue
    for L in [0, 1, 10, 37, 100, 250]:
        tv("upgrade_cost", [u["base_cost"], L], S.upgrade_cost(k, L))
    for L, n in [(0, 1), (0, 10), (37, 25), (100, 100)]:
        tv("upgrade_cost_bulk", [u["base_cost"], L, n], sum(S.upgrade_cost(k, L + i) for i in range(n)))
for L in [0, 1, 2, 5, 10, 19, 20, 40, 100]:
    tv("class_units", [L], S.class_units(L))
# Round 56 E: Evolve tek alim (yildiz yok); Evolved guc toplam seviyenin fonksiyonu; Fusion tek alim + Fusion Power satiri
for L in [0, 1, 5, 10, 20, 40, 100, 140, 290]:
    tv("evolve_row_mult", [L], S.evolve_row_mult(L))
    tv("evolved_units", [L], S.evolved_units(L))
    tv("fusion_units", [L], S.fusion_units(L))
for F, d, pr_, m in [(5, 0, 1.0, 1.0), (12, 1, 1.5, 0.8), (30, 0, 0.8, 1.0), (75, 2, 1.75, 0.6), (150, 0, 1.1, 3.5)]:
    tv("evolve_cost", [F, d, pr_, m], S.evolve_cost(F, d, pr_, m))
    tv("fusion_cost", [F, d, m], S.fusion_cost(F, d, m))
    for L in [0, 1, 7, 30]:
        tv("fusion_power_cost", [F, d, L, m], S.fusion_power_cost(F, d, L, m))
for lv in range(0, 6):
    for sp in [1.0, 1.5, 2.4, 4.0]:
        tv("auto_strike_rate", [lv, sp], S.auto_strike_rate(lv, sp))
        tv("mouse_rate", [lv, sp], S.mouse_rate(lv, sp))
# Kat basina duzgun zorluk (karar 13 Aralik 2026 (4)): bolge sayaci, ortalama suru uyesi, yuvanin paket boyu, Act 2 basamagi
for F in [1, 2, 5, 6, 10, 11, 15, 16, 25, 55, 99, 100, 101, 105, 110, 150, 191, 195, 196, 200, 201, 500, 999]:
    tv("region_pos", [F], S.region_pos(F))
    tv("horde_members", [F], S.horde_members(F))
    tv("act2_steps", [F], S.act2_steps(F))
    tv("mouse_floor_area", [F], S.mouse_floor_area(F))
    tv("shop_price_scale", [F], S.shop_price_scale(F))
    tv("floor_groups", [F], S.floor_groups(F))
    for i in [0, 1, 2, 3, 7, 19, 27, 50, 99]:
        tv("horde_size", [F, i], S.horde_size(F, i))
for dens in range(0, 6):
    for F in [1, 2, 3, 4, 5, 6, 999]:
        tv("floor_coin_units", [dens, F], S.floor_coin_units(dens, F))
# Kat akisi ve harita (GDD §2.3): yuva sayisi, dogus mesafesi, harita kapasitesi
for dens in range(0, 6):
    tv("floor_slots", [dens], S.floor_slots(dens))
for F in [1, 5, 6, 9, 10, 11, 16, 25, 51, 91, 100, 101, 150, 191, 200, 201, 500, 999]:
    tv("map_spawn_distance", [F], S.map_spawn_distance(F))
    tv("map_cap", [F], S.map_cap(F))
    tv("map_speed_mult", [F], S.map_speed_mult(F))
# Kalabalik akis (karar 10 Aralik 2026 (7)): grup boyu (ilk katlarda kucuk) ve yuvanin dogus zamani (Suru grubun arkasindan)
for F in [1, 2, 3, 4, 5, 6, 8, 10, 13, 15, 18, 20, 21, 25, 101, 200, 201, 999]:   # grup sayisi F1 -> F21 artar; 200 / 201 Endless siniri
    for slots in [1, 5, 20, 21, 50, 98]:
        tv("group_size", [F, slots], S.group_size(F, slots))
    for slots in [20, 50]:
        for i in [0, 1, 2, 3, 6, 7, 8, 12, 19, 33, 49]:
            if i < slots:
                tv("slot_spawn_s", [i, F, slots], S.slot_spawn_s(i, F, slots))
for dens in range(0, 3):
    for F in [1, 6, 999]:
        for cnt in [1, 7, 14, 19]:
            tv("floor_coin_units", [dens, F, cnt], S.floor_coin_units(dens, F, cnt))
# Momentum Climb (GDD §2.4): en yuksek baslangic kati, Trail Memory canavar sayisi ve coin telafisi
for B in [0, 9, 10, 11, 19, 20, 30, 50, 100, 110, 200, 340, 990]:
    tv("top_start_floor", [B], S.top_start_floor(B))
for slots in [20, 30, 70]:
    for thin in [0.0, 0.06, 0.12, 0.18, 0.24, 0.30, 0.36]:
        tv("trail_count", [slots, thin], S.trail_count(slots, thin))
    for F in (9, 10, 50, 100):
        tv("boss_floor_count", [F, slots], S.boss_floor_count(F, slots))
for dens in range(0, 6):
    for F in [1, 4, 12, 999]:
        for cnt in [1, 5, 13, 14, 17, 20, 30]:
            tv("trail_coin_scale", [dens, F, cnt], S.trail_coin_scale(dens, F, cnt))
for bal, price, exp in [(100.0, 100.0, True), (99.9999999999, 100.0, True), (99.99, 100.0, False), (1e90, 1e90 * (1 + 1e-12), True),
                        (0.0, 1.0, False)]:
    got = bool(bal >= price * (1.0 - 1e-9))
    assert got == exp, (bal, price)
    tv("can_afford", [bal, price], got)
# Vektorsuz kalan sim fonksiyonlari (TECHNICAL §5, §11): Boss, pasif, kritik, tavanlar, kapi
class _St:
    """sim.Stats yerine gecen tek statli sahte nesne (yalnizca .a())."""
    def __init__(self, **kw):
        self.kw = kw

    def a(self, k):
        return self.kw.get(k, 0.0)


for F in [10, 20, 50, 100, 110, 120, 150, 190, 200, 210, 250, 500, 999]:
    for asc in ([0, 3, 50] if F > 200 else [0]):
        tv("boss_hp", [F, asc], with_asc(asc, S.boss_hp, F))
    tv("boss_coin_mult", [F], S.boss_coin_mult(F))
# Denge v4 (GDD 2.4, 3.4, 7.1): Act 2 Boss carpani, Head Start, Rebirth dusman hasari, Resolve
for F in [1, 100, 101, 105, 110, 111, 150, 200, 201, 999]:
    tv("boss_act2_mult", [F], S.boss_act2_mult(F))
for F in [1, 5, 10, 11, 15, 20, 21, 50, 99, 100, 101, 105, 110, 111, 150, 191, 200, 201, 500, 999]:
    tv("horde_hp_mult", [F], S.horde_hp_mult(F))
    tv("pack_hp_mult", [F], S.pack_hp_mult(F))
# Round 56 C: tehdit rampasi, gec Act 1 Stamina tuketimi, Act 1 Boss can carpani
for F in [1, 5, 6, 10, 15, 24, 25, 26, 60, 100, 150, 201, 999]:
    tv("threat_hp", [F], S.threat_hp(F))
    tv("threat_dmg", [F], S.threat_dmg(F))
for F in [1, 50, 51, 55, 60, 75, 99, 100, 101, 105, 110, 119, 120, 121, 200, 500]:
    tv("stamina_late_mult", [F], S.stamina_late_mult(F))
# Round 56 D: alim sirasina gore Node fiyati (sinifin yuvasi + yuva tablosu)
for order, cid in [([], "fire"), (["fire"], "fire"), (["fire"], "water"), (["light", "fire", "water"], "water"),
                   (["light", "fire", "water"], "death"), (["fire", "water", "earth", "air", "light", "void", "life", "death"], "death"),
                   (["fire", "water", "earth", "air", "light", "void", "life"], "death")]:
    tv("class_slot", [order, cid], S.class_slot(order, cid))
for slot in range(8):
    for kind in ["unlock", "passive", "evo_start"]:
        tv("node_slot_cost", [kind, slot, 1], S.node_slot_cost(kind, slot, 1))
    for L in range(1, 6):
        tv("node_slot_cost", ["affinity", slot, L], S.node_slot_cost("affinity", slot, L))
for F in [1, 10, 11, 20, 30, 45, 50, 60, 70, 80, 90, 100, 101, 110, 200, 210, 300]:
    tv("boss_hp_region", [F], S.boss_hp_region(F))
    tv("act2_ward", [F], S.act2_ward(F))
for F, d, n in [(1, 0, 1.0), (1, 2, 3.0), (11, 0, 0.5), (51, 1, 5.0), (121, 3, 2.0), (191, 0, 4.0)]:
    tv("head_start_moncoin", [F, d, n], S.head_start_moncoin(F, d, n))
for rb in [0, 1, 3, 10]:
    tv("rebirth_enemy_dmg_mult", [rb], S.rebirth_enemy_dmg_mult(rb))
for F, S0 in [(1, 1), (10, 1), (11, 1), (25, 11), (31, 11), (41, 11), (60, 11), (81, 11), (95, 51), (150, 101), (250, 101)]:
    tv("run_fatigue_mult", [F, S0], S.run_fatigue_mult(F, S0))
# Bolge basi rampasi (karar 13 Aralik 2026)
for F, S0, cut in [(1, 1, 0.5), (2, 1, 0.5), (11, 11, 0.5), (12, 11, 0.5), (13, 11, 0.5), (14, 11, 0.5), (21, 21, 0.25),
                   (23, 21, 0.25), (10, 11, 0.5), (25, 24, 0.5), (101, 101, 0.5), (191, 191, 0.0), (30, 21, 0.5)]:
    tv("start_ramp", [F, S0, cut], S.start_ramp(F, S0, cut))
for t in [0.0, 120.0, 599.0, 600.0, 630.0, 660.0, 780.0, 900.0]:
    tv("late_fatigue_mult", [t], S.late_fatigue_mult(t))
# Boss'un sakin acilis evresi (Round 56 B)
for F in [10, 50, 60, 70, 90, 100, 110, 200, 260]:
    tv("boss_calm_s", [F], S.boss_calm_s(F))
# Endless'in Overrun penceresi (karar 12 Aralik 2026 (7))
for F in [1, 100, 200, 201, 999]:
    tv("overrun_window", [F], S.overrun_window(F))
for res, new_boss, lost in [(0, False, True), (3, False, True), (29, False, True), (30, False, True), (12, True, True),
                            (12, True, False), (5, False, False), (0, False, False), (0, True, False)]:
    tv("resolve_after_run", [res, new_boss, lost], S.resolve_after_run(res, new_boss, lost))
for s in [0, 1, 3, 4, 7, 30]:
    tv("resolve_bonus", [s], S.resolve_bonus(s))
for L in [0, 1, 5, 10, 30, 250]:
    tv("passive_mult", [L], S.upg_passive_mult(L))
for ch, cd in [(0.0, 1.5), (0.05, 1.5), (0.3, 2.0), (0.95, 3.1), (1.4, 2.5), (-0.2, 1.5)]:
    tv("crit_factor", [ch, cd], S.crit_factor(ch, cd))
for add, rb in [(0.0, 0), (80.0, 0), (230.0, 3), (0.0, 10)]:
    tv("upgrade_cap", [add, rb], S.upgrade_cap(_St(upgrade_cap=add), type("Pr", (), {"rebirths": rb})()))
for rb in [0, 1, 5, 9, 10]:
    for crown in (False, True):
        pr = type("Pr", (), {"rebirths": rb, "crown": crown})()
        tv("gate_floor", [rb], S.Profile.gate_floor(pr))
        tv("max_floor", [rb, crown], S.Profile.max_floor(pr))
# Act 2 (GDD §7.3): Remembered Path kati (Fusion fiyati Round 56 E'de fusion_cost oldu: yukarida)
for rb in [1, 2, 5, 10]:
    tv("remembered_path_floor", [rb], S.remembered_path_floor(rb))
# Biriken Rebirth haklari (GDD 7.1): yapilmis Rebirth, bu dongunun Rekor Boss'u
for rb, rec in [(0, 0), (0, 90), (0, 100), (1, 50), (1, 100), (1, 110), (1, 119), (1, 130), (2, 110), (4, 170), (4, 190),
                (3, 200), (9, 190), (10, 190), (10, 200)]:
    tv("rebirth_rights", [rb, rec], S.rebirth_rights(rb, rec))
# Endless (GDD §8.1–8.2): RC esikleri, Ascension yuku, Upgrade tavaninin esnemesi
for F, rew in [(190, 0), (200, 200), (210, 200), (230, 200), (230, 230), (240, 230), (500, 340), (990, 980),
               (999, 990), (999, 999)]:
    tv("endless_rc_gain", [F, rew], S.endless_rc_gain(F, rew))
for F, rec in [(150, 200), (200, 200), (210, 200), (290, 300), (289, 300), (280, 300), (400, 300), (999, 999)]:
    tv("asc_charge", [F, rec], S.asc_charge(F, rec))
for F in [1, 100, 200, 201, 250, 999]:
    tv("endless_cap_bonus", [F], S.endless_cap_bonus(F))
# Denge v3 (GDD §2.6, §3.9, §18): tam sayi kurallari ve Stamina
for x in [0.0, 0.2, 0.49, 0.5, 1.0, 1.5, 2.49, 2.5, 7.5, 999.4, 999.5, 1000.0, 1234.56, 1e12]:
    tv("round_coin", [x], S.round_coin(x))
    tv("round_stat", [x], S.round_stat(x))
for x, roll in [(0.0, 0.5), (0.3, 0.0), (0.3, 0.9), (1.0, 0.0), (2.5, 0.49), (2.5, 0.5), (5.13, 0.12), (5.13, 0.13), (5.13, 0.99),
                (41.999, 0.5), (1e9 + 0.25, 0.2), (1e9 + 0.25, 0.3)]:
    tv("roll_int", [x, roll], S.roll_int(x, roll))
for F in [1, 2, 5, 10, 11, 30, 100, 186, 190, 200, 201, 250, 999]:
    for asc in ([0, 3] if F > ASC_FROM else [0]):
        for rm in [1.0, 2.5, 0.7, 0.3]:
            tv("enemy_hp", [F, asc, rm], with_asc(asc, S.enemy_hp, F, rm))
for add, L, m in [(0.0, 0, 1.0), (5.0, 0, 1.0), (25.0, 3, 1.0), (25.0, 12, 1.35), (0.0, 100, 2.5), (25.0, 250, 7.77)]:
    tv("hero_max_hp", [add, L, m], S.hero_max_hp(add, L, m))
for F in [1, 2, 5, 6, 10, 11, 15, 16, 20, 21, 31, 50, 91, 100, 101, 150, 191, 195, 196, 200, 201, 500, 999]:
    tv("region_number", [F], S.region_number(F))
    tv("stamina_drain", [F], S.stamina_drain(F))
    tv("region_advantage", [F], S.region_advantage(F))
for B in [0, 10, 50, 90, 100, 110, 150, 190, 200, 210, 500, 990]:
    tv("stamina_steps", [B], S.stamina_steps(B))
for add, m, steps in [(0.0, 1.0, 0), (8.0, 1.0, 0), (220.0, 1.0, 0), (220.0, 5.0, 0), (220.0, 5.0 * 3.0 ** 8, 0), (40.0, 1.8, 3),
                      (220.0, 5.0 * 3.0 ** 8, 10)]:
    tv("max_stamina", [add, m, steps], S.max_stamina(add, m, steps))
for m in [1.0, 0.8, 0.6, 0.4, 0.3, 0.0]:
    tv("stamina_drain_mult", [m], S.stamina_drain_mult(m))
# Saldiran siniri (MC Round 18)
for n in [0, 1, 4, 5, 8, 20]:
    tv("crowd_hit_mult", [n], S.crowd_hit_mult(n))
# Armor (GDD 3.5, karar 12 Aralik 2026 (3)): katin olagan vurusuna gore kesilen pay, en cok cap
for pts, hp, hit, cap in [(0.0, 100.0, 5.0, 0.75), (0.05, 100.0, 1.0, 0.75), (0.15, 300.0, 3.0, 0.75), (0.15, 300.0, 12.0, 0.75),
                          (1.0, 100.0, 1.0, 0.75), (5.0, 1e6, 10.0, 0.8), (0.3, 0.5, 2.0, 0.75), (0.2, 50.0, 0.0, 0.75)]:
    tv("armor_reduction", [pts, hp, hit, cap], S.armor_reduction(pts, hp, hit, cap))

# Savas senaryolari (GDD §15.6-B test 7): sabit ordu, F30/F60/F100'de SCEN_FLOORS tam kat (tek canavar akisi), her kat
# tam canla. Ordular katlar Kat Ofkesi'ne girmeden bitecek ve dusmanlar menzilde anlamli sure kalacak sekilde
# secildi: esikteki (varmadan olen) ya da Ofkeye giren katlarda hasar sureyle orantisiz degisir ve olcum anlamsizlasir.
# "power": sim.compute_power ciktisi (Godot Army.expected ile 1e-9 esit olmali);
# "avg_time"/"avg_dmg": sim.fight ortalamalari (Godot ayrik savasi +-%15 icinde olmali).
COMBAT_SCENARIOS = [
    (30, {"awakening": 1, "auto_strike": 1, "unlock_fire": 1, "unlock_water": 1, "water_passive": 1},
     {"mouse_attack": 38, "hero_vitality": 46, "cp:naji": 36, "cp:fire": 36, "cp:water": 36, "pas:water": 3},
     {"naji": 10, "fire": 8, "water": 6}, {}),
    (60, {"awakening": 1, "auto_strike": 1, "unlock_fire": 1, "unlock_earth": 1, "unlock_light": 1, "novaji_evolve": 1,
          "fire_passive": 1, "earth_passive": 1},
     {"mouse_attack": 90, "hero_vitality": 102, "cp:naji": 99, "cp:fire": 99, "cp:earth": 99, "cp:light": 99, "pas:fire": 5, "pas:earth": 5},
     {"naji": 6, "fire": 14, "earth": 10, "light": 8}, {"naji": (2, 20.0)}),
    (100, {"awakening": 1, "auto_strike": 1, "unlock_fire": 1, "unlock_void": 1, "unlock_death": 1, "unlock_life": 1,
           "novaji_evolve": 1, "evolve_fire": 1, "evolve_death": 1, "life_passive": 1, "death_passive": 1},
     {"mouse_attack": 174, "hero_vitality": 161, "cp:naji": 201, "cp:fire": 201, "cp:void": 201, "cp:death": 201,
      "cp:life": 201, "pas:life": 10, "pas:death": 10},
     {"naji": 8, "fire": 9, "void": 15, "death": 7, "life": 12}, {"naji": (3, 30.0), "fire": (2, 20.0), "death": (2, 20.0)}),
]
# Round 47 A (17 Aralik 2026): sinif basina tek MajiMon. Senaryonun eski birim sayilari yalnizca hangi sinifin temel
# formda sahnede oldugunu, Evolved kayitlari yalnizca yildizi verir (gucu MajiMon Power seviyesi tasir); Evolved sinifin
# temel formu sahnede olmaz.
COMBAT_SCENARIOS = [(F, nodes, upg, {c: 1 for c in base if c not in evo}, {c: 1 for c in evo})
                    for F, nodes, upg, base, evo in COMBAT_SCENARIOS]
COMBAT = []
SCEN_FLOORS = 4
SCEN_RELOAD_S = 2.0   # Godot run_tests.gd SCENARIO_RELOAD_S: her kattan once bos sahnede Majimon yetenek sayaclari dolar
# Hasar toleransi: Majimon yetenekleri patlama oldugu icin (sim.fight, 10 Aralik 2026 (7)) kalabalik akista ana karaktere
# vuran canavar sayisi yetenek zamanlamasina cok duyarlidir; SCEN_FLOORS kat ortalamasi alinir. F100'de (10 serit, buyuk
# Evolved ordusu) Godot'un ayrik savasi sim'den ~%50-70 fazla hasar aliyor (bilinen model farki, TECHNICAL §9.3); yetenek
# alanlari (12 Aralik 2026 (3): canavarlar seritlere dagilinca yetenek yalnizca yakindakilere vurur) ~%10-15 daha ekledi,
# bu yuzden F100 siniri 0.70 -> 1.00. Sure toleransi (%15) her senaryoda gecerlidir. F100 ordusunun Vitality'si 158 -> 161:
# ilk tohumun ilk kati alansiz hedeflemede de canin %10'uyla bitiyordu (esik testi degil, sapma testi). F60 ordusu Mouse 87 -> 90,
# sinif gucu 95 -> 99 (13 Aralik 2026 (4): kat basina suru / kapasite ile F60 kati 46 sn surup Kat Ofkesi'ne giriyordu);
# F100 ordusu Mouse 172 -> 174, sinif gucu 198 -> 201 (paket uyesi 10 -> 10.45: Godot hasari sim'in +%119'u oluyordu, simdi -%6).
SCEN_DMG_TOL = {30: 0.30, 60: 0.30, 100: 1.00}
for F, nodes, upg, base, evo in COMBAT_SCENARIOS:
    pr = S.Profile()
    pr.nodes = dict(nodes)
    run = S.RunState(F)
    run.upg = dict(upg)
    for c, n in base.items():
        run.base[c] = n
    for c in evo:
        run.evolved[c] = 1
    st = S.build_stats(pr, run)
    pw = S.compute_power(pr, run, st, F)
    pwb = S.compute_power(pr, run, st, F, vs_boss=True)
    times, dmgs = [], []
    for k in range(SCEN_FLOORS):
        run.hero_hp = pw["max_hp"]
        run.skill_idle += SCEN_RELOAD_S
        en = S.make_floor(F, int(st.a("wave_density")), st.mult("enemy_speed_pct"), pw["execute"])
        res, t, _ = S.fight(en, pw, run, pr, st, F)
        check(res == "win", "savas senaryosu F%d kat %d: sim '%s' (ordu ayari degismeli)" % (F, k, res))
        check(t < P["floor_rage_start_s"], "savas senaryosu F%d: kat %.1f sn, Kat Ofkesi'ne giriyor (ordu ayari degismeli)" % (F, t))
        times.append(t)
        dmgs.append(pw["max_hp"] - run.hero_hp)
    power = {k: pw[k] for k in ("mouse_st", "maj_st", "mark", "shred", "execute", "cc_factor", "max_hp", "regen", "dr")}
    power["maj_aoe_sum"] = sum(pw["maj_aoe"])
    power["mouse_aoe_sum"] = sum(pw["mouse_aoe"])
    power["maj_st_boss"] = pwb["maj_st"]
    COMBAT.append(dict(floor=F, nodes=nodes, upg=upg, base=base, evo=evo,
                       power=power, floors=SCEN_FLOORS, avg_time=sum(times) / SCEN_FLOORS, avg_dmg=sum(dmgs) / SCEN_FLOORS,
                       tolerance=0.15, dmg_tolerance=SCEN_DMG_TOL[F]))
# Act 2 guc senaryolari (GDD §4.5, §7.3): Fusion formlari, Star Resonance, Fusion Overdrive, Passive Mastery, bolge
# avantaji (bir kez), Eternal Power. Yalnizca "power" karsilastirilir (Godot Army.expected, 1e-9); savas yok.
POWER_SCENARIOS = [
    (150, {"awakening": 1, "auto_strike": 1, "unlock_fire": 1, "unlock_water": 1, "unlock_light": 1, "novaji_evolve": 1,
           "evolve_fire": 1, "evolve_water": 1, "evolve_light": 1, "fire_passive": 1, "water_passive": 1,
           "fusion_synergy": 5},
     ["rb_elemental_fusion", "rb_star_resonance", "rb_fusion_overdrive", "rb_passive_mastery"], 3,
     {"mouse_attack": 160, "hero_vitality": 170, "cp:naji": 150, "cp:fire": 150, "cp:water": 150, "cp:light": 150,
      "pas:fire": 12, "pas:water": 12},
     {"naji": 4, "fire": 6, "water": 3, "light": 2}, {"naji": (1, 10.0), "fire": (2, 25.0), "water": (1, 10.0), "light": (1, 10.0)},
     {"fire+water": (2, 20.0, 22.0, 18.0), "fire+light": (1, 10.0, 12.0, 10.0)}),
    (125, {"awakening": 1, "unlock_fire": 1, "unlock_air": 1, "unlock_earth": 1, "novaji_evolve": 1, "evolve_fire": 1,
           "evolve_air": 1, "earth_passive": 1, "air_passive": 1, "fusion_synergy": 2},
     ["rb_elemental_fusion"], 0,
     {"mouse_attack": 120, "hero_vitality": 130, "cp:naji": 110, "cp:fire": 110, "cp:air": 110, "cp:earth": 110,
      "pas:air": 8, "pas:earth": 4},
     {"naji": 2, "fire": 1, "air": 0, "earth": 7}, {"naji": (1, 10.0), "fire": (1, 10.0), "air": (1, 10.0)},
     {"fire+air": (1, 10.0, 10.0, 10.0)}),
]
POWER = []
for F, nodes, rbs, eternal, upg, base, evo, fus in POWER_SCENARIOS:
    pr = S.Profile()
    pr.nodes = dict(nodes)
    pr.rb = set(rbs)
    pr.eternal = eternal
    run = S.RunState(F)
    run.upg = dict(upg)
    for c in base:
        if c not in evo:
            run.base[c] = 1      # Round 47 A: tek MajiMon (eski birim sayisi yalnizca sahnede oldugunu soyler)
    for c in evo:
        run.evolved[c] = 1
    for fid, (fp_level, _un, _ua, _ub) in fus.items():   # Round 56 E: ilk sayi Fusion Power seviyesi (parcalar Evolved kalir)
        a, b = fid.split("+")
        run.fusions[(a, b)] = 1
        run.upg["fp:" + fid] = fp_level
    st = S.build_stats(pr, run)
    pw = S.compute_power(pr, run, st, F)
    pwb = S.compute_power(pr, run, st, F, vs_boss=True)
    power = {k: pw[k] for k in ("mouse_st", "maj_st", "mark", "shred", "execute", "cc_factor", "max_hp", "regen", "dr")}
    power["maj_aoe_sum"] = sum(pw["maj_aoe"])
    power["mouse_aoe_sum"] = sum(pw["mouse_aoe"])
    power["maj_st_boss"] = pwb["maj_st"]
    POWER.append(dict(floor=F, nodes=nodes, rb=rbs, eternal=eternal, upg=upg, base={c: 1 for c in base if c not in evo},
                      evo={c: 1 for c in evo},
                      fusions={k: v[0] for k, v in fus.items()}, power=power))
if ERR:
    for e in ERR:
        print("HATA:", e)
    sys.exit(1)
dump("test_vectors.json", dict(version=SCHEMA_VERSION, tolerance_rel=1e-9,
                               note="abs(a-b) <= 1e-9 * max(1, |b|). Uretici: tools/export_json.py (sim.py fonksiyonlari).",
                               vectors=TV, combat=COMBAT, power=POWER))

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

# ---------------------------------------------------------------------------
# 6) game/ kopyasi (Godot projesi = res://; TECHNICAL §6). game/ yoksa atlanir.
# ---------------------------------------------------------------------------
GAME = os.path.join(os.path.dirname(HERE), "game")


def sync_to_game():
    """godot_data ciktisini game/data, game/i18n ve game/tests altina kopyalar."""
    import shutil
    if not os.path.isfile(os.path.join(GAME, "project.godot")):
        print("game/ yok: kopyalama atlandi")
        return
    n = 0
    for sub in ("data", "i18n", "tests"):
        os.makedirs(os.path.join(GAME, sub), exist_ok=True)
    for nm in sorted(os.listdir(OUT)):
        if not nm.endswith(".json"):
            continue
        dst = "tests" if nm == "test_vectors.json" else "data"
        shutil.copyfile(os.path.join(OUT, nm), os.path.join(GAME, dst, nm))
        n += 1
    shutil.copyfile(os.path.join(OUT, "i18n", "strings.csv"), os.path.join(GAME, "i18n", "strings.csv"))
    print("kopyalandi: game/ (%d json + strings.csv)" % n)


sync_to_game()

# -*- coding: utf-8 -*-
"""
crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı.

Üç çıktı aynı content.py'den üretilir; bu script, üretimden sonra hiçbirinin geride kalmadığını
(ör. content.py değişip Excel yeniden üretilmediyse) yakalar. Bir fark bulursa çıkış kodu 1'dir.
Çalıştırma: python tools/crosscheck.py   (build_gdd.py, build_excel.py, export_json.py ve build_map.py'den sonra)
"""
import csv
import json
import os
import re
import sys

from openpyxl import load_workbook

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import content as C  # noqa: E402
import sim as S  # noqa: E402
from build_gdd import num  # noqa: E402  (GDD sayı biçimi)

GDD_MD = os.path.join(ROOT, "GDD & Balance", "Majimon_GDD_v2.0.md")
GDD_DOCX = os.path.join(ROOT, "GDD & Balance", "Majimon_GDD_v2.0.docx")
XLSX = os.path.join(ROOT, "GDD & Balance", "Majimon_Balance_v2.0.xlsx")
JD = os.path.join(ROOT, "godot_data")

FAIL = []
OKS = []


def ok(cond, label, detail=""):
    (OKS if cond else FAIL).append(label + ("" if cond else (" — " + detail)))


def close(a, b, rel=1e-9):
    if isinstance(a, bool) or isinstance(b, bool):
        return a == b
    if isinstance(a, (int, float)) and isinstance(b, (int, float)):
        return abs(a - b) <= rel * max(1.0, abs(b))
    return a == b


def J(name):
    return json.load(open(os.path.join(JD, name), encoding="utf-8"))


# ---------------------------------------------------------------------------
# 1) JSON ↔ content.py
# ---------------------------------------------------------------------------
params = J("params.json")
ok(params.get("version") == C.VERSION, "params.version = %s" % C.VERSION)
bad = [k for k, v in C.PARAMS.items() if params.get(k) != v]
ok(not bad, "params.json = content.PARAMS (%d anahtar)" % len(C.PARAMS), "farklı: %s" % bad[:5])
nodes = J("nodes.json")
NJ = {n["id"]: n for n in nodes}
bad = [n["id"] for n in C.NODES if NJ.get(n["id"], {}).get("costs") != n["costs"]]
ok(not bad and len(nodes) == len(C.NODES) == 128, "nodes.json fiyatları = content (128 Node)", "farklı: %s" % bad[:5])
cards = J("cards.json")
ok(len(cards["cards"]) == 42, "cards.json 42 kart")
fus = J("fusions.json")
ok(len(fus) == 28, "fusions.json 28 tarif")
tv = J("test_vectors.json")["vectors"]
# test vektörleri simülatörle yeniden hesaplanır
fns = {"hp": lambda F, a: _asc(a, S.hp_base, F), "dmg": lambda F, a: _asc(a, S.dmg_base, F),
       "enemy_floor": lambda F, a: _asc(a, S.enemy_floor, F), "moncoin": S.moncoin_base,
       "nodecoin": S.nodecoin_base, "M": S.upg_dmg_mult, "V": S.upg_hp_mult, "class_units": S.class_units,
       "evolve_row_mult": S.evolve_row_mult, "evolved_units": S.evolved_units, "fusion_units": S.fusion_units,
       "fusion_cost": S.fusion_cost, "fusion_power_cost": S.fusion_power_cost, "evolve_cost": S.evolve_cost, "auto_strike_rate": S.auto_strike_rate, "mouse_rate": S.mouse_rate, "horde_size": S.horde_size,
       "region_pos": S.region_pos, "horde_members": S.horde_members, "act2_steps": S.act2_steps, "floor_groups": S.floor_groups,
       "floor_coin_units": S.floor_coin_units, "region_index": S.region_index,
       "is_boss_floor": lambda F: bool(S.is_boss_floor(F)), "is_milestone_floor": lambda F: bool(S.is_milestone_floor(F)),
       "round_coin": S.round_coin, "round_stat": S.round_stat, "roll_int": S.roll_int,
       "enemy_hp": lambda F, a, m: _asc(a, lambda f: S.enemy_hp(f, m), F), "hero_max_hp": S.hero_max_hp,
       "region_number": S.region_number, "stamina_drain": S.stamina_drain,
       "region_advantage": S.region_advantage, "stamina_steps": S.stamina_steps,
       "max_stamina": S.max_stamina, "stamina_drain_mult": S.stamina_drain_mult,
       "boss_act2_mult": S.boss_act2_mult, "head_start_moncoin": S.head_start_moncoin,
       "horde_hp_mult": S.horde_hp_mult, "crowd_hit_mult": S.crowd_hit_mult, "pack_hp_mult": S.pack_hp_mult, "act2_ward": S.act2_ward,
       "rebirth_enemy_dmg_mult": S.rebirth_enemy_dmg_mult, "resolve_after_run": S.resolve_after_run, "resolve_bonus": S.resolve_bonus,
       "skill_mastery_mult": S.skill_mastery_mult, "shop_floor": lambda F: bool(S.shop_floor(F)), "ware_price": S.ware_price,
       "boss_calm_s": S.boss_calm_s, "threat_hp": S.threat_hp, "threat_dmg": S.threat_dmg,
       "stamina_late_mult": S.stamina_late_mult, "boss_hp_region": S.boss_hp_region,
       "class_slot": S.class_slot, "node_slot_cost": S.node_slot_cost}


def _asc(a, f, F):
    old = S.ENDLESS_SHIFT
    S.ENDLESS_SHIFT = C.PARAMS["endless_asc_floors"] * a
    try:
        return f(F)
    finally:
        S.ENDLESS_SHIFT = old


bad = []
for t in tv:
    f = fns.get(t["fn"])
    if f and not close(f(*t["args"]), t["expect"]):
        bad.append(t)
ok(not bad, "test_vectors.json = sim.py (%d vektör)" % len(tv), str(bad[:3]))

# ---------------------------------------------------------------------------
# 2) Excel ↔ JSON (önbellek değerleri; Excel açılışta aynı formülleri yeniden hesaplar)
# ---------------------------------------------------------------------------
wb = load_workbook(XLSX, data_only=True)
wf = load_workbook(XLSX)
ws = wb["Parametreler"]
bad, n_par = [], 0
for r in range(5, ws.max_row + 1):
    k, v = ws.cell(row=r, column=2).value, ws.cell(row=r, column=3).value
    if k in C.PARAMS and not isinstance(C.PARAMS[k], (list, dict)):
        n_par += 1
        if not close(v, params[k]):
            bad.append((k, v, params[k]))
ok(not bad and n_par == sum(1 for v in C.PARAMS.values() if not isinstance(v, (list, dict))),
   "Excel Parametreler = params.json (%d)" % n_par, str(bad[:5]))
ws = wb["Node_Seviyeleri"]
bad, n_lv = [], 0
for r in range(5, ws.max_row + 1):
    nid, L, H = ws.cell(row=r, column=1).value, ws.cell(row=r, column=2).value, ws.cell(row=r, column=8).value
    if nid in NJ:
        n_lv += 1
        if not close(H, NJ[nid]["costs"][L - 1]):
            bad.append((nid, L, H, NJ[nid]["costs"][L - 1]))
ok(not bad and n_lv == sum(n["max_lv"] for n in nodes), "Excel Node fiyat formülleri = nodes.json (%d seviye)" % n_lv, str(bad[:5]))
# Kat tablosu ↔ test vektörleri
vec = {(t["fn"], tuple(t["args"])): t["expect"] for t in tv
       if not any(isinstance(x, list) for x in t["args"])}   # liste argumanlari anahtar olamaz
ws = wb["Kat_Tablosu"]
bad, n_f = [], 0
for r in range(8, ws.max_row + 1):
    F = ws.cell(row=r, column=1).value
    if not isinstance(F, int):
        continue
    for col, key in ((6, ("hp", (F, 0))), (7, ("dmg", (F, 0))), (10, ("moncoin", (F,))), (11, ("nodecoin", (F, False))),
                     (17, ("top_start_floor", (F,)))):
        if col == 17 and F % C.PARAMS["boss_every"]:
            continue   # en yuksek baslangic kati sutunu yalnizca Boss katlarinda doludur (Rekor Boss bu kat)
        if key in vec:
            n_f += 1
            if not close(ws.cell(row=r, column=col).value, vec[key]):
                bad.append((F, key[0], ws.cell(row=r, column=col).value, vec[key]))
    if ws.cell(row=r, column=2).value != S.region_index(F):
        bad.append((F, "region"))
ok(not bad and n_f > 50, "Excel Kat_Tablosu = test vektörleri (%d karşılaştırma)" % n_f, str(bad[:5]))
ws = wb["Upgrade"]
bad = []
for r in range(1, ws.max_row + 1):
    L = ws.cell(row=r, column=1).value
    if isinstance(L, int) and ("M", (L,)) in vec:
        if not close(ws.cell(row=r, column=7).value, vec[("M", (L,))]) or not close(ws.cell(row=r, column=8).value, vec[("V", (L,))]):
            bad.append(L)
ok(not bad, "Excel Upgrade M(L)/V(L) = test vektörleri", str(bad))
ws = wb["Siniflar"]
CJ = {c["id"]: c for c in J("classes.json")}
hdr = [ws.cell(row=4, column=j).value for j in range(1, ws.max_column + 1)]
bad = []
for r in range(5, 14):
    cid = ws.cell(row=r, column=1).value
    for j, h in enumerate(hdr, start=1):
        if h in CJ.get(cid, {}) and not close(ws.cell(row=r, column=j).value, CJ[cid][h]):
            bad.append((cid, h))
ok(not bad and len(CJ) == 9, "Excel Siniflar = classes.json", str(bad[:5]))
ws = wb["Kartlar"]
KJ = {c["id"]: c for c in cards["cards"]}
bad, n_c = [], 0
for r in range(17, ws.max_row + 1):
    cid = ws.cell(row=r, column=1).value
    if cid:
        n_c += 1
        c = KJ.get(cid)
        if not c or c["rarity"] != ws.cell(row=r, column=2).value or c["max_stack"] != ws.cell(row=r, column=5).value:
            bad.append(cid)
for r in range(8, 14):
    rar = ws.cell(row=r, column=1).value
    if cards["rarity_weights"].get(rar) != ws.cell(row=r, column=2).value:
        bad.append(rar)
ok(not bad and n_c == 42, "Excel Kartlar = cards.json (42 + nadirlik ağırlıkları)", str(bad[:5]))
ws = wb["Fusion"]
bad = [r for r in range(5, 33) if ws.cell(row=r, column=4).value != fus[r - 5]["name"]]
ok(not bad, "Excel Fusion = fusions.json")
ws = wb["Rebirth"]
RJ = {n["id"]: n for n in J("rebirth_nodes.json")}
bad, n_r = [], 0
for r in range(1, ws.max_row + 1):
    rid = ws.cell(row=r, column=2).value
    if rid in RJ:
        n_r += 1
        exp = RJ[rid]["special_cost"] or RJ[rid]["cost"]
        if ws.cell(row=r, column=4).value != exp:
            bad.append(rid)
ok(not bad and n_r == 18, "Excel Rebirth = rebirth_nodes.json (18)", str(bad))
ws = wb["Bolgeler"]
RG = J("regions.json")
bad = [g["idx"] for g in RG if ws.cell(row=4 + g["idx"], column=3).value != g["name"]]
ok(not bad, "Excel Bolgeler = regions.json (20)", str(bad))
ws = wb["Akis_Kontrol"]
st = [(ws.cell(row=r, column=1).value, ws.cell(row=r, column=5).value) for r in range(5, ws.max_row + 1) if ws.cell(row=r, column=1).value]
ok(all(s == "✔" for _, s in st), "Excel Akis_Kontrol: %d kontrolün hepsi ✔" % len(st), str([x for x in st if x[1] != "✔"]))
nform = sum(1 for w in wf.worksheets for row in w.iter_rows() for c in row if isinstance(c.value, str) and c.value.startswith("="))
XL_ERRORS = {"#DIV/0!", "#N/A", "#NAME?", "#NULL!", "#NUM!", "#REF!", "#VALUE!", "#SPILL!", "#CALC!"}
nerr = sum(1 for w in wb.worksheets for row in w.iter_rows() for c in row if isinstance(c.value, str) and c.value in XL_ERRORS)
ok(nerr == 0, "Excel: %d formül, 0 hata değeri" % nform, "%d hata" % nerr)

# ---------------------------------------------------------------------------
# 3) GDD ↔ JSON
# ---------------------------------------------------------------------------
md = open(GDD_MD, encoding="utf-8").read()
ok(not re.search(r"\{\{[A-Z0-9_]+:", md), "GDD: doldurulmamış yer tutucu yok", str(re.findall(r"\{\{[A-Z0-9_]+:[^}]*", md)[:3]))
bad = []
for n in nodes:
    line = next((ln for ln in md.splitlines()
                 if ln.startswith("|") and len(ln.split("|")) > 3 and ln.split("|")[2].strip() == "`%s`" % n["id"]), None)
    if line is None:
        bad.append((n["id"], "satır yok"))
        continue
    if n["currency"] == "nc":
        want = " / ".join(num(c, 2) for c in n["costs"])
        if want not in line:
            bad.append((n["id"], want))
ok(not bad, "GDD Node tabloları = nodes.json fiyatları (128)", str(bad[:4]))
missing = [c["id"] for c in cards["cards"] if c["name"] not in md]
missing += [f["name"] for f in fus if f["name"] not in md]
missing += [g["name"] for g in RG if g["name"] not in md]
missing += [x for c in J("classes.json") for x in (c["base"], c["evo"]) if x not in md]
missing += [n["id"] for n in J("rebirth_nodes.json") if n["id"] not in md and n["name"].split(" (")[0] not in md]
ok(not missing, "GDD: tüm kart, Fusion, bölge, sınıf ve Rebirth adları geçiyor", str(missing[:6]))
for k in ("hp_growth", "moncoin_growth", "nodecoin_growth", "upgrade_cost_growth", "fp_cost_growth", "node_cost_scale",
          "overrun_s", "fusion_cost_floors", "endless_asc_floors"):
    v = C.PARAMS[k]
    s = ("%g" % v)
    ok(s in md, "GDD: %s = %s geçiyor" % (k, s), "bulunamadı")
SIMR = json.load(open(os.path.join(HERE, "sim_results.json")))
for key in ("act1_h", "f200_h"):
    a = SIMR["aggregate"][key]
    s = "%s – %s" % (num(a["min"]), num(a["max"]))
    ok(s in md, "GDD §16: %s aralığı %s = sim_results.json" % (key, s), "bulunamadı")

# ---------------------------------------------------------------------------
# 4) GDD docx ↔ md
# ---------------------------------------------------------------------------
try:
    import docx  # python-docx
    d = docx.Document(GDD_DOCX)
    blocks = json.load(open(os.path.join(HERE, "gdd_blocks.json"), encoding="utf-8"))
    n_tab = sum(1 for b in blocks if b["k"] == "table")
    n_h = sum(1 for b in blocks if b["k"] == "h" and b["level"] >= 2)
    dh = sum(1 for p in d.paragraphs if p.style.name.startswith("Heading"))
    ok(len(d.tables) == n_tab and dh == n_h, "GDD docx = md (%d tablo, %d başlık)" % (n_tab, n_h),
       "docx %d tablo / %d başlık" % (len(d.tables), dh))
    ok(os.path.getmtime(GDD_DOCX) >= os.path.getmtime(GDD_MD) - 1, "GDD docx md'den sonra üretilmiş", "docx eski: md2docx.js çalıştırın")
except ImportError:
    print("(python-docx yok: docx denetimi atlandı)")

# ---------------------------------------------------------------------------
# 5) Dil: OYUN TAMAMEN İNGİLİZCE (GDD §0.2, §14.6, §15.6 test 11, §21)
# ---------------------------------------------------------------------------
TR_LETTERS = re.compile(r"[çğıöşüÇĞİÖŞÜâîûÂÎÛ]")
ALLOWED = set(C.EN_ALLOWED_NON_ASCII)


def bad_chars(t):
    return sorted({ch for ch in t if ord(ch) > 127 and ch not in ALLOWED})


ok(C.GAME_LANGUAGE == "en" and params.get("language") == "en", "Dil: content.GAME_LANGUAGE = params.language = \"en\"")
with open(os.path.join(JD, "i18n", "strings.csv"), encoding="utf-8", newline="") as f:
    rows = list(csv.reader(f))
ok(rows and rows[0] == ["keys", "en"], "Dil: strings.csv başlığı tam olarak keys,en (tek dil)", str(rows[0] if rows else None))
STR = {r[0]: r[1] for r in rows[1:]}
GS = C.game_strings()
ok([(r[0], r[1]) for r in rows[1:]] == [(k, v) for k, v, _ in GS],
   "Dil: strings.csv = content.game_strings() (%d anahtar, aynı sıra)" % len(GS), "farklı ya da eski: export_json.py çalıştırın")
empty = [k for k, v in STR.items() if not v.strip()]
ok(not empty and all(len(r) == 2 for r in rows), "Dil: her anahtarın İngilizce metni dolu", str(empty[:5]))
tr_hits = [k for k, v in STR.items() if TR_LETTERS.search(v)]
ok(not tr_hits, "Dil: strings.csv'de Türkçe harf yok", str(tr_hits[:5]))
glyph = [(k, "".join(bad_chars(v))) for k, v in STR.items() if bad_chars(v)]
ok(not glyph, "Dil: yalnızca ASCII + izinli semboller (%s)" % C.EN_ALLOWED_NON_ASCII, str(glyph[:5]))
ph_bad = [k for k, v in STR.items() if re.search(r"\{(?![a-z_]+\})", v) or v.count("{") != v.count("}")]
ok(not ph_bad, "Dil: değişken yer tutucuları {ad} biçiminde (tr().format)", str(ph_bad[:5]))
tr_json = [nm for nm in sorted(os.listdir(JD)) if nm.endswith(".json")
           and TR_LETTERS.search(open(os.path.join(JD, nm), encoding="utf-8").read())]
ok(not tr_json, "Dil: res://data JSON dosyalarında Türkçe metin yok", str(tr_json))
need = ["node.%s.name" % n["id"] for n in nodes] + ["node.%s.desc" % n["id"] for n in nodes]
need += ["card.%s.%s" % (c["id"], f) for c in cards["cards"] for f in ("name", "desc")]
need += ["rarity.%s.name" % r for r in cards["rarities"]]
need += ["rb.%s.%s" % (n["id"], f) for n in J("rebirth_nodes.json") for f in ("name", "desc")]
need += ["class.%s.%s" % (c["id"], f) for c in J("classes.json")
         for f in ("base", "evo", "hit_type", "basic", "basic_fx", "skill", "evo_basic", "evo_fx", "evo_skill")]
need += ["element.%s.name" % e for e in {c["element"] for c in J("classes.json")} | {g["element"] for g in RG}]
need += ["region.%d.%s" % (g["idx"], f) for g in RG for f in ("name", "theme", "front", "tank", "back", "swarm", "boss")]
need += ["fusion.%s.%s" % (x["id"], f) for x in fus for f in ("name", "theme", "skill")]
need += ["boss_ability.%s.%s" % (k, f) for k in J("boss_abilities.json") for f in ("name", "desc")]
need += ["passive.%s.text" % e for e in J("passives.json")]
need += ["upgrade.%s.name" % k for k in J("upgrade_lines.json")]
need += ["ware.%s.%s" % (w["id"], f) for w in J("wares.json") for f in ("name", "desc")]
need += ["role.%s.name" % k for k in J("enemy_roles.json")["roles"]]
ACH = J("achievements.json")
need += ["ach.%s.%s" % (a["id"], f) for a in ACH for f in ("name", "desc")]
miss = [k for k in need if k not in STR]
ok(not miss, "Dil: her JSON kaydının metin anahtarı var (%d gerekli anahtar)" % len(need), str(miss[:6]))
STEAM_ACH = [a for a in ACH if a["steam_api_name"]]
ok(len(STEAM_ACH) == len(C.ACHIEVEMENTS) == 31 and all(a["steam_api_name"] == "ACH_" + a["id"].upper() for a in STEAM_ACH)
   and len(ACH) == 31 + len(C.GAME_ACHIEVEMENTS),
   "Dil: achievements.json 31 Steam başarımı (API adı ACH_<ID>) + %d oyun içi başarım" % len(C.GAME_ACHIEVEMENTS))
ws = wb["Oyun_Metinleri"]
xl = [(ws.cell(row=r, column=2).value, ws.cell(row=r, column=3).value) for r in range(1, ws.max_row + 1)
      if isinstance(ws.cell(row=r, column=2).value, str) and "." in ws.cell(row=r, column=2).value]
ok(xl == [(r[0], r[1]) for r in rows[1:]], "Dil: Excel Oyun_Metinleri = strings.csv (%d satır)" % len(xl))
sec21 = md[md.find("# 21."):] if "# 21." in md else ""
miss = [k for k in list(C.UI_STRINGS) + list(C.STORY_STRINGS) if k not in sec21]
miss += [a[1] for a in C.ACHIEVEMENTS + C.GAME_ACHIEVEMENTS if a[1] not in sec21]
ok(sec21 and not miss, "Dil: GDD §21 tüm ui.*/story.* anahtarlarını ve 31 başarımı listeliyor", str(miss[:6]))
# Godot projesi oluştuğunda: .gd/.tscn içinde oyuncuya görünen sabit metin olmamalı (GDD §15.6 test 11)
proj = [dp for dp, _dn, fn in os.walk(ROOT) if "project.godot" in fn and "godot_data" not in dp]
if proj:
    gd_bad, tscn_bad = [], []
    for base in proj:
        for dp, _dn, fn in os.walk(base):
            if "/addons" in dp or "/.godot" in dp:
                continue
            for nm in fn:
                pth = os.path.join(dp, nm)
                if nm.endswith((".gd", ".tscn", ".tres")):
                    txt = open(pth, encoding="utf-8", errors="replace").read()
                    if TR_LETTERS.search(txt):
                        gd_bad.append(os.path.relpath(pth, ROOT))
                    if nm.endswith(".tscn"):
                        for m in re.finditer(r'^text = "(.*)"$', txt, re.M):
                            if m.group(1) and m.group(1) not in STR:
                                tscn_bad.append((os.path.relpath(pth, ROOT), m.group(1)[:40]))
    ok(not gd_bad, "Dil: Godot .gd/.tscn/.tres dosyalarında Türkçe harf yok", str(gd_bad[:5]))
    ok(not tscn_bad, "Dil: .tscn Label/Button text alanları yalnızca strings.csv anahtarı", str(tscn_bad[:5]))
else:
    print("(Godot projesi henüz yok: .gd/.tscn sabit metin taraması proje oluşunca otomatik çalışır)")

# ---------------------------------------------------------------------------
# 6) Proje haritasi: docs/CODE_MAP.md guncel ve docs/TECHNICAL.md referanslari cozuluyor
# ---------------------------------------------------------------------------
import subprocess  # noqa: E402

bm = subprocess.run([sys.executable, os.path.join(HERE, "build_map.py"), "--check"],
                    capture_output=True, text=True, encoding="utf-8")
ok(bm.returncode == 0, "Harita: docs/CODE_MAP.md güncel, TECHNICAL.md referansları çözülüyor",
   (bm.stdout + bm.stderr).strip().replace("\n", " | ")[:300])

# ---------------------------------------------------------------------------
print("\n".join("  ✔ " + x for x in OKS))
if FAIL:
    print("\n".join("  ✘ " + x for x in FAIL))
    print("SONUÇ: %d kontrol, %d HATA" % (len(OKS) + len(FAIL), len(FAIL)))
    raise SystemExit(1)
print("SONUÇ: %d kontrolün hepsi geçti" % len(OKS))

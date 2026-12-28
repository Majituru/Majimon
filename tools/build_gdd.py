# -*- coding: utf-8 -*-
"""
GDD v2.0 ureticisi.

gdd_src/*.md sablonlarini birlestirir ve yer tutuculari doldurur:
  {{P:param}}         -> content.PARAMS degeri
  {{X:ad}}            -> hesaplanan / simulasyon skaleri
  {{T:tablo}}         -> uretilen markdown tablosu

Ciktilar:
  GDD & Balance/Majimon_GDD_v2.0.md
  GDD & Balance/Majimon_GDD_v2.0.blocks.json  (md2docx.js girdisi; gecici)
Kullanim:  python tools/build_gdd.py
"""
import sys, os, re, json, math, glob, statistics
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import content as C
import sim
from content import PARAMS as P

OUT_DIR = os.path.join(ROOT, "GDD & Balance")
SIM = json.load(open(os.path.join(HERE, "sim_results.json")))

# ---------------------------------------------------------------------------
# Sayi bicimleri
# ---------------------------------------------------------------------------
SUFFIX = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]


def num(x, sig=3):
    """Oyunun sayi bicimi (§12.3): <1000 tam/ondalik, sonra K..Dc, sonra bilimsel."""
    if x is None:
        return "—"
    if isinstance(x, bool):
        return "evet" if x else "hayır"
    ax = abs(x)
    if ax < 1000:
        if float(x).is_integer():
            return str(int(x))
        if ax >= 100:
            return "%.0f" % x
        if ax >= 10:
            return ("%.1f" % x).rstrip("0").rstrip(".")
        return ("%.2f" % x).rstrip("0").rstrip(".")
    e = int(math.floor(math.log10(ax) / 3))
    if e < len(SUFFIX):
        v = x / 1000 ** e
        s = ("%.*g" % (sig, v))
        if "e" in s:
            s = "%.0f" % v
        return s + SUFFIX[e]
    m, ex = ("%.2e" % x).split("e")
    return "%se%d" % (m, int(ex))


def pval(v):
    if isinstance(v, bool):
        return str(v)
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        if v.is_integer():
            return str(int(v))
        return ("%.6f" % v).rstrip("0").rstrip(".")
    return str(v)


def pct(v, d=0):
    return ("%." + str(d) + "f") % (100 * v)


def md_table(header, rows):
    def cell(c):
        s = str(c) if c is not None else ""
        return s.replace("|", "\\|").replace("\n", " ")
    out = ["| " + " | ".join(cell(h) for h in header) + " |", "|" + "---|" * len(header)]
    for r in rows:
        out.append("| " + " | ".join(cell(c) for c in r) + " |")
    return "\n".join(out)


# ---------------------------------------------------------------------------
# Yardimci veri
# ---------------------------------------------------------------------------
ROLE_TR = {k: v["name_tr"] for k, v in C.ENEMY_ROLES.items()}
ROLE_SHORT = {"front": "Ön", "tank": "Tank", "back": "Arka", "swarm": "Sürü", "boss": "Boss"}
EL_TR = {"normal": "Normal", "neutral": "Nötr", "fire": "Fire", "water": "Water", "earth": "Earth", "air": "Air",
         "light": "Light", "void": "Void", "life": "Life", "death": "Death"}
BRANCH_TR = {"root": "Root", "naji": "NajiMon", "stamina": "Stamina", "health": "Health", "attack": "Attack", "utility": "Utility", "chance": "Chance",
             "pact": "Pact", "echo": "Echo"}
RARITY_TR = {"common": "Common", "uncommon": "Uncommon", "rare": "Rare", "epic": "Epic", "legendary": "Legendary", "mythic": "Mythic"}
agg = SIM["aggregate"]
END = SIM["endless_probe"]


def class_name(cid):
    c = C.CLASS_BY_ID[cid]
    return c["base"]


def req_tr(req):
    if req is None:
        return "—"
    if req.startswith("class:"):
        return class_name(req[6:]) + " sahnede"
    if req.startswith("classes:"):
        a, b = req[8:].split("+")
        return class_name(a) + " + " + class_name(b)
    if req == "elements>=3":
        return "≥3 element sahnede"
    if req.startswith("mythic_awakening+fusions>="):
        return "Mythic Awakening + ≥%s Fusion" % req.split(">=")[1]
    return req


# ---------------------------------------------------------------------------
# X: skalerler
# ---------------------------------------------------------------------------
def endless_first(floor):
    for r in END["all_runs"]:
        if r["end"] >= floor and (floor < P["endless_last_floor"] or r["reason"] == "cap"):
            return r
    return None


X = {
    "run_len": num(agg["run_len_min_median"]["mean"]),
    "run_floors": num(agg["floors_per_run_median"]["mean"]),
    "act1_h": num(agg["act1_h"]["mean"]),
    "f200_h": num(agg["f200_h"]["mean"]),
    "endless_h": num(END["hours_to_best"]),
    "endless_runs": str(END["runs"]),
    "endless_run_len": num(END["run_minutes_median"]),
    "endless_asc": str(END["ascension"]),
    "eternal_power": str(END["eternal_power"]),
    "boss_heal_pct": pct(P["boss_kill_heal_pct"]),
    "resolve_pct": pct(P["resolve_per_stack"]),
    "node_lift_end": "%d" % round(10 + P["node_cost_lift_span"]),
    "ward_pct": pct(P["act2_ward_per_region"]),
    "ward_max_pct": pct(P["act2_ward_max"]),
    "skill_mastery_pct": pct(P["skill_mastery_bonus"]),
    "skill_mastery_growth": num(C.UPGRADE_LINES["skill_mastery"]["growth"]),
    "sim_shop_save_pct": pct(P["sim_shop_save"]),
    "stagger_pct": pct(P["boss_stagger_bonus"]),
    "charge_pct": pct(P["boss_charge_hp_pct"]),
    "boss_hp_act1": " / ".join("×" + pval(float(v)) for v in P["boss_hp_act1"]),
    "slot_unlock_nc": " / ".join(num(v) for v in P["slot_unlock_nc"]),
    "slot_passive_nc": " / ".join(num(v) for v in P["slot_passive_nc"]),
    "slot_evo_start_nc": " / ".join(num(v) for v in P["slot_evo_start_nc"]),
    "slot_affinity_first": " / ".join(num(v) for v in P["slot_affinity_nc"][0]),
    "slot_affinity_last": " / ".join(num(v) for v in P["slot_affinity_nc"][-1]),
    "novaji_evolve_nc": num(C.NODE_BY_ID["novaji_evolve"]["costs"][0]),
    "stamina_late_top": num(P["stamina_late_growth"] ** ((P["act1_last_floor"] - P["stamina_late_from"]) / 10.0)),
    "start_ramp_pct": pct(1 - P["start_ramp_cut"]),
    "back_dmg": num(C.ENEMY_ROLES["back"]["dmg"]),
    "chest_pct": pct(P["chest_chance"]),
    "chest_share_pct": pct(P["chest_floor_share"]),
    "sim_interrupt_pct": pct(P["sim_interrupt"]),
    "sim_chest_pct": pct(P["sim_chest_collect"]),
    "floor_coin_units": num(sim.floor_coin_units(0)),
    "head_start_1": num(C.HEAD_START_FLOORS[0]),
    "head_start_2": num(C.HEAD_START_FLOORS[1]),
    "head_start_3": num(C.HEAD_START_FLOORS[2]),
    "reclimb_min": num(agg["reclimb_min_median"]["mean"]),
    "endless_reclimb": num(END["reclimb_minutes_median"]),
    "role_unlock": ", ".join("%s F%d" % (ROLE_TR[r].split(" (")[0], f) for r, f in
                             sorted(C.ROLE_UNLOCK_FLOOR.items(), key=lambda kv: kv[1])),
    "boss_interval": pval(C.ENEMY_ROLES["boss"]["interval"]),
    "boss_resist": pval(C.ENEMY_ROLES["boss"]["resist"]),
    "boss_speed": pval(C.ENEMY_ROLES["boss"]["speed"]),
    "boss_stop": pval(C.ENEMY_ROLES["boss"]["stop"]),
    "second_wind_pct": pct(P["second_wind_hp"]),
    "node_anchors": ", ".join("F%d → 10^%.2f" % (a, b) for a, b in P["node_cost_anchors"]),
    "rc_tree_cost": str(sum(r["cost"] for r in C.REBIRTH_NODES if r["path"] != "hidden")),
    "armor_cap_pct": pct(P["armor_cap"]),
    "armor_cap_endless_pct": pct(P["armor_cap_endless"]),
    "regen_cap_pct": pct(P["regen_cap"]),
    "regen_cap_endless_pct": pct(P["regen_cap_endless"]),
    "double_card_pct": pct(P["double_card_chance"]),
    "region_adv_pct": pct(P["region_advantage_bonus"]),
    "region_adv_step_pct": pct(P["region_advantage_step"]),
    "idle_max_s": num(agg["idle_max_s"]["max"]),
    "idle_target_s": num(SIM["targets"]["idle_seconds_max"]),
    "run_max_min": num(agg["run_len_min_max"]["max"]),
    "run_target_min": num(C.TARGETS["run_minutes_max"]),
    "run_target_act2_min": num(C.TARGETS["run_minutes_max_act2"]),
    "pt_run_max_min": num(max(r["run_min_max"] for r in SIM["playtest"] if r["crown_h"])),
    "endless_run_max_min": num(END["run_minutes_max"]),
    "endless_first_run_min": num(END["all_runs"][0]["minutes"]),
    "playtest_seeds": str(SIM["playtest"][0]["seeds"]),
    "playtest_hours": "40",
    "first_run_s": num(agg["first_run_s"]["mean"]),
    "first_boss_min": num(agg["first_boss_min"]["mean"]),
    "first_boss_run": num(agg["first_boss_run"]["mean"]),
    "act1_runs": num(agg["act1_runs"]["mean"]),
    "act1_boss_runs": num(agg["act1_normal_boss_runs_mean"]["mean"]),
    "act1_run_len": num(agg["act1_run_len_min_median"]["mean"]),
    "exhausted_pct": num(agg["exhausted_pct"]["mean"]),
    "stamina_min_mult_pct": pct(P["stamina_drain_min_mult"]),
    "node_count": str(len(C.NODES)),
    "node_level_mix": ", ".join("%d seviyeli %d" % (m, sum(1 for n in C.NODES if n["max_lv"] == m)) for m in range(1, 6)),
    "hs1": num(C.HEAD_START_FLOORS[0]), "hs2": num(C.HEAD_START_FLOORS[1]), "hs3": num(C.HEAD_START_FLOORS[2]),
    "tf_auto_strike": str(C.NODE_BY_ID["auto_strike"]["level_tf"][0]),
    "tf_auto_upgrade": str(C.NODE_BY_ID["auto_upgrade"]["level_tf"][0]),
    "tf_auto_pick": str(C.NODE_BY_ID["auto_pick_cards"]["level_tf"][0]),
    "f1_enemy_hp": num(sim.enemy_hp(1, 1.0)),
    "f1_enemy_dmg": num(sim.dmg_base(1)),
    "fusion_reserve_max_pct": pct(P["fusion_reserve_max"]),
    "en_glyphs": " ".join(C.EN_ALLOWED_NON_ASCII),
    "ui_count": str(len(C.UI_STRINGS)),
    "story_count": str(len(C.STORY_STRINGS)),
    "ach_count": str(len(C.ACHIEVEMENTS)),
    "game_ach_count": str(len(C.GAME_ACHIEVEMENTS)),
}


# ---------------------------------------------------------------------------
# T: tablolar
# ---------------------------------------------------------------------------
def T_identity():
    n_nodes = len(C.NODES)
    n_rb = len([r for r in C.REBIRTH_NODES if r["path"] != "hidden"])
    return md_table(["Özellik", "Tanım"], [
        ["Oyun Adı", "Majimon (çalışma başlığı)"],
        ["Tür", "2D Top-Down Elemental-Fusion Roguelite Node-Base Incremental"],
        ["Platform", "PC — Steam (offline kazanç yok; aktif oturum odaklı premium PC oyunu), Steam Deck uyumlu"],
        ["Motor", "Godot 4.x, GDScript; dahili çözünürlük 640×360, integer scaling"],
        ["Görsel stil", "2D pixel art, yukarıdan bakış, sola akan 3 katmanlı harita"],
        ["İçerik", "2 Act (F1–F200) + Endless (F201–F999), 20 bölge, 100 Monster, 9 temel + 9 Evolved Majimon, "
                   "%d Fusion, %d kart, %d Normal Node, %d Rebirth Node + Crown of Eternity + Eternal Power"
         % (len(C.FUSIONS), len(C.CARDS), n_nodes, n_rb)],
        ["Oynanış süresi (simülasyon)", "Act 1 ≈ %s sa · F200 ≈ %s sa · Endless (F201–F999) ≈ %s sa; gerçek oyuncu ≈ ×1.3–1.5"
         % (X["act1_h"], X["f200_h"], X["endless_h"])],
        ["Denge kaynağı", "tools/content.py → Majimon_Balance_v2.0.xlsx ve godot_data/*.json (tek kaynak)"],
        ["Oyun dili", "Yalnızca İngilizce: oyunda görünen her metin İngilizcedir (§0.2, §21). Bu tasarım belgesi Türkçedir."],
    ])


def T_climb():
    rows = []
    for r in SIM["climb"]:
        rows.append([r["band"], r["runs"], "—" if r["reclimb_min_median"] is None else num(r["reclimb_min_median"]),
                     "—" if r["reclimb_min_max"] is None else num(r["reclimb_min_max"]), num(r["blitz_floors_median"]),
                     num(r["overrun_floors_median"]), num(r["passed_median"]), "%%%s" % num(r["reached_pct"])])
    return md_table(["Rekor Boss", "Run", "Tırmanış (dk, medyan)", "Tırmanış (dk, en çok)", "Atlanan kat (medyan)",
                     "Overrun kat (medyan)", "Boss Pass (medyan)", "Rekoru aşan run"], rows)


def T_head_start():
    """Head Start zinciri (GDD 2.4, karar 10 Aralik 2026 (4)): seviye basina kac katlik MonCoin, toplam ve fiyatlar."""
    rows, total = [], 0.0
    for nid in ("head_start", "head_start_2", "head_start_3"):
        n = C.NODE_BY_ID[nid]
        per = sum(v for k, v in n["effects"] if k == "head_start")
        total += per * n["max_lv"]
        rows.append([n["name"], str(n["max_lv"]), num(per), num(total), " / ".join(num(c) for c in n["costs"])])
    rows.append(["Swift Return (RC)", "1", num(P["swift_return_head_start"]), num(total + P["swift_return_head_start"]), "1 RC"])
    return md_table(["Node", "Seviye", "Seviye başına (kat geliri)", "Toplam (hepsi alınınca)", "Fiyat (NC)"], rows)


def T_stamina():
    rows = []
    for g in range(1, 21):
        F = (g - 1) * 10 + 1
        rows.append([g, "F%d–F%d" % (F, F + 9), C.REGIONS[g - 1]["name"], num(sim.stamina_drain(F)), pct(sim.region_advantage(F))])
    return md_table(["Bölge", "Katlar", "Ad", "Tüketim (Stamina/sn)", "Element avantajı"], rows)


POLICY_TR = {
    "planned": ("Planlı", "fiyat / değer sırasıyla alır (sim oyuncusu)"),
    "cheapest": ("En ucuzu alan", "her zaman en ucuz seviyeyi alır"),
    "random": ("Rastgele", "alabildiklerinden rastgele alır; MutateCoin'i de rastgele harcar"),
    "priciest": ("En pahalıyı alan", "alabildiğinin en pahalısını alır"),
    "attack_first": ("Saldırıya yüklenen", "önce Attack + NajiMon dalları, artanla diğerleri"),
    "health_first": ("Cana yüklenen", "önce Health dalı, artanla diğerleri"),
    "stamina_heavy": ("Stamina'ya yüklenen", "Stamina ×2, can / zırh ×0.25 ağırlık (Boss'ta ölmeli)"),
    "hp_heavy": ("Cana / zırha yüklenen", "can / zırh ×2, Stamina ×0.25 ağırlık (Stamina'sı bitmeli)"),
    "no_stamina": ("Stamina almayan", "Stamina gövdesine hiç dokunmaz"),
    "no_build": ("Build yapmayan", "MutateCoin harcamaz: element sınıfı ve Evolve açmaz"),
}


def T_playtest():
    rows = []
    for r in SIM["playtest"]:
        name, how = POLICY_TR[r["policy"]]
        done = r["crown_n"] == r["seeds"]
        rows.append([name, how,
                     "—" if r["boss10_min"] is None else num(r["boss10_min"]) + " dk",
                     "—" if r["act1_h"] is None else "%s sa, %s run" % (num(r["act1_h"]), num(r["act1_runs"])),
                     num(r["crown_h"]) + " sa" if done else "ulaşamadı (R%d F%d)" % (r["end_rb"], r["end_floor"]),
                     "%d run / %s sa (R%d F%d)" % (r["stuck_runs"], num(r["stuck_h"]), r["stuck_rb"], r["stuck_floor"]),
                     num(r["zero_node_pct"]) + " %"])
    return md_table(["Oyuncu tipi", "Node alışkanlığı", "İlk Boss", "Act 1", "Crown (F200)", "En uzun tıkanma", "Node'suz run"], rows)


def T_stamina_steps():
    rows = []
    every = P["boss_every"]
    for st in range(0, int(P["stamina_step_max"]) + 1):
        B = P["stamina_step_from_boss"] + (st - 1) * every
        lab = "F%d ve altı" % B if st == 0 else ("F%d ve üstü (Endless dahil)" % B if st == P["stamina_step_max"] else "F%d" % B)
        rows.append([lab, st, num(sim.max_stamina(0.0, 1.0, st))])
    return md_table(["Rekor Boss", "Basamak", "Node'suz Max Stamina"], rows)


def T_enemy_roles():
    rows = []
    for k in ("front", "tank", "back", "swarm", "boss"):
        r = C.ENEMY_ROLES[k]
        rows.append([r["name_tr"], "×%s" % pval(r["hp"]) if r["hp"] else "§3.4", "×%s" % pval(r["dmg"]) if r["dmg"] else "§3.4",
                     pval(r["interval"]), r["speed"], r["stop"], pval(r["resist"]),
                     "×%s" % pval(r["coin"]) if r["coin"] else "§2.3", "evet" if r["ranged"] else "hayır",
                     "F%d" % C.ROLE_UNLOCK_FLOOR[k] if k in C.ROLE_UNLOCK_FLOOR else "her 10. kat"])
    return md_table(["Rol", "hp", "dmg", "interval (sn)", "hız (px/sn)", "durma (px)", "resist", "coin", "menzilli", "açılış"], rows)


def T_wave_pattern():
    n = int(P["floor_slots"] + P["density_slots"])
    rows = []
    for start in range(0, n, 10):
        rows.append(["%d–%d" % (start, start + 9)] + [ROLE_SHORT[C.WAVE_PATTERN[(3 * i) % 10]] for i in range(start, start + 10)])
    return md_table(["Yuva"] + ["+%d" % k for k in range(10)], rows) + (
        "\n\nİlk %d yuva temeldir; Crowd Density her seviyede %d yuva ekler. Rol, açılış katından önce Ön Sıra'dır."
        % (P["floor_slots"], P["density_slots"]))


def T_map_table():
    """Harita buyuklugu (GDD 2.3, karar 10 Aralik 2026 (5)): bolge basina dogus mesafesi, kapasite, serit ve paket."""
    rows = []
    for r in range(1, 21):
        F = (r - 1) * 10 + 1
        cap = sim.map_cap(F)
        lanes = min(11, max(P["map_lanes_min"], r))
        rows.append(["%d (F%d–F%d)" % (r, F, F + 9), C.REGIONS[sim.region_index(F) - 1]["name"], num(sim.map_spawn_distance(F)),
                     "×%s" % num(sim.map_speed_mult(F)), str(cap), str(lanes), str(sim.horde_size(F))])
    return md_table(["Bölge", "Harita", "Doğuş mesafesi (px)", "Hız", "Kapasite (gövde)", "Şerit", "Paket üyesi"], rows) + (
        "\n\nF200'ün üstünde (Endless) harita bölge 20'ninkidir. Kamera uzaklığı bölge boyunca sabittir (§13.1). "
        "Grup boyu katın yuvasına bağlıdır: ⌈yuva / %d⌉ (Crowd Density 0'da %d, 5'te %d yuva), F1'de en çok %d."
        % (P["floor_groups"], sim.group_size(99, sim.floor_slots(0)), sim.group_size(99, sim.floor_slots(5)), sim.group_size(1, 99)))


def T_floor_table():
    rows = []
    for F in (1, 2, 5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 150, 190, 200, 250, 300, 500, 750, 999):
        boss = sim.boss_hp(F) if sim.is_boss_floor(F) else None
        rows.append(["F%d" % F, num(sim.hp_base(F)), num(sim.dmg_base(F)), num(boss) if boss else "—",
                     num(sim.moncoin_base(F)), num(sim.nodecoin_base(F)), num(sim.nodecoin_base(F, True)),
                     C.REGIONS[sim.region_index(F) - 1]["name"]])
    return md_table(["Kat", "Ön Sıra HP", "Ön Sıra hasar", "Boss HP", "MonCoin (Ön)", "NodeCoin (Ön)", "NodeCoin (Overflow)", "Bölge"], rows) + \
        "\n\nEndless satırları Ascension 0 içindir; Ascension L'de düşman değerleri `F − 4L` katından okunur."


def T_boss_abilities():
    rows = []
    for k, a in C.BOSS_ABILITIES.items():
        rows.append([k, a["name_en"], pval(a.get("cd", 0)) if a.get("cd") else "sürekli", a["desc_tr"]])
    return md_table(["id", "oyundaki ad (EN)", "bekleme (sn)", "etki"], rows)


def T_stats():
    rows = []
    for k, (kind, cap, desc) in C.STAT_DEFS.items():
        rows.append(["`%s`" % k, kind, pval(cap) if cap is not None else "—", desc])
    return md_table(["stat", "tür", "tavan", "açıklama"], rows)


def T_classes():
    rows = []
    for c in C.CLASSES:
        sp = []
        if c["mark"]:
            sp.append("Mark %s" % pval(c["mark"]))
        if c["shred"]:
            sp.append("Shred %s" % pval(c["shred"]))
        if c["execute"]:
            sp.append("İnfaz %s" % pval(c["execute"]))
        rows.append(["%s (%s)" % (c["base"], EL_TR[c["element"]]), c["dmg"], pval(c["rate"]), pct(c["crit"]) + "%",
                     c["targets"], pval(c["sec"]), pval(c["dot"]), ", ".join(sp) or "—", pval(c["cc"]),
                     "%s× / %d / %ss" % (pval(c["skill_mult"]), c["skill_targets"], pval(c["skill_cd"])), c["hit_type_tr"]])
    t1 = md_table(["Temel form", "dmg", "hız", "krit", "hedef", "ikincil", "dot", "özel", "cc", "skill x / hedef / cd", "vuruş tipi"], rows)
    rows = []
    for c in C.CLASSES:
        sp = []
        if c["evo_mark"]:
            sp.append("Mark %s" % pval(c["evo_mark"]))
        if c["evo_shred"]:
            sp.append("Shred %s" % pval(c["evo_shred"]))
        if c["evo_execute"]:
            sp.append("İnfaz %s" % pval(c["evo_execute"]))
        if c["evo_crit_bonus"]:
            sp.append("krit +%s, krit hasarı +%s" % (pval(c["evo_crit_bonus"]), pval(c["evo_critdmg_bonus"])))
        rows.append([c["evo"], c["evo_targets"], pval(c["evo_sec"]), pval(c["evo_dot"]), ", ".join(sp) or "—", pval(c["evo_cc"]),
                     "%s× / %d" % (pval(c["evo_skill_mult"]), c["evo_skill_targets"]),
                     "%s → %s → %s" % (c["evo_basic"], c["evo_fx"], c["evo_skill"])])
    t2 = md_table(["Evolved form", "hedef", "ikincil", "dot", "özel", "cc", "skill x / hedef", "vuruş → etki → skill"], rows)
    return t1 + "\n\n**Evolved formlar** (dmg, hız ve skill bekleme süresi temel formla aynıdır; güç §4.3):\n\n" + t2


def T_passives():
    rows = []
    for el, p in C.PASSIVES.items():
        c = C.CLASS_BY_ID[el]
        scale = 100 if ("%" in p["text_tr"] or p["stat"] == "armor_pts") else 1   # armor: 0.01 = 1 puan
        rows.append([EL_TR[el], c["base"] + " / " + c["evo"], "`%s`" % p["stat"], pval(p["base"]), p["text_tr"].replace("{v}", pval(p["base"] * scale))])
    return md_table(["Element", "Sınıf", "stat", "taban (L=0)", "metin (taban değerle)"], rows)


def T_fusions():
    rows = []
    for i, (a, b, name, theme, skill) in enumerate(C.FUSIONS, 1):
        ca, cb = C.CLASS_BY_ID[a], C.CLASS_BY_ID[b]
        rows.append([i, "NovajiMon + %s + %s" % (ca["evo"], cb["evo"]), name, theme, skill,
                     "%s+%s" % (a, b)])
    return md_table(["#", "Tarif", "Fusion", "Tema", "Skill", "id"], rows)


def T_upgrade_lines():
    kind_tr = {"dmg": "hasar × M(L)", "hp": "Max HP × V(L)", "passive": "pasif × P(L)", "skill": "skill hasarı × (1 + %s·L); fiyat ×%s / seviye"
               % (num(P["skill_mastery_bonus"]), num(C.UPGRADE_LINES["skill_mastery"]["growth"]))}
    vis = {"mouse_attack": "her zaman", "hero_vitality": "her zaman", "class_power": "sınıf sahnedeyken",
           "passive": "pasif Node'u alınmış ve sınıf sahnedeyken", "skill_mastery": "sınıf sahnedeyken (tavansız)"}
    rows = [[v["name_tr"], num(v["base_cost"]), kind_tr[v["kind"]], vis[k], "`%s`" % k] for k, v in C.UPGRADE_LINES.items()]
    return md_table(["Satır", "Taban fiyat (MonCoin)", "Etki", "Görünürlük", "id"], rows)


def T_upgrade_curve():
    rows = []
    for L in (0, 1, 5, 10, 20, 30, 50, 100, 150, 250):
        rows.append([L, num(sim.upg_dmg_mult(L)), num(sim.upg_hp_mult(L)), num(sim.upg_passive_mult(L)),
                     num(P["upgrade_cost_growth"] ** L)])
    return md_table(["L", "M(L) hasar", "V(L) Max HP", "P(L) pasif", "fiyat çarpanı 1.25^L"], rows)


def T_unit_cost():
    """Round 47 A: MajiMon Power seviyesinin birim esdegeri (eski ordunun birim sayisi) ve Evolve fiyati (NajiMon, Wave
    Density 0, Rebirth'siz)."""
    rows = []
    for L in (0, 1, 3, 5, 10, 20, 40, 60, 100):
        rows.append([L, num(sim.class_units(L))])
    t1 = md_table(["MajiMon Power seviyesi", "Birim eşdeğeri"], rows)
    rows = []
    for F in (5, 12, 25, 50, 75, 100, 150):
        rows.append([F, num(sim.evolve_cost(F, 0)), num(sim.fusion_cost(F, 0))] + [num(sim.fusion_power_cost(F, 0, L)) for L in (0, 5, 10)])
    t2 = md_table(["Başlangıç katı", "Evolve", "Fusion tarifi", "Fusion Power L1", "L6", "L11"], rows)
    rows = []
    for L in (0, 10, 20, 40, 60, 100, 140):
        rows.append([L, num(sim.class_units(L)), num(sim.evolved_units(L)), "×" + num(sim.evolved_units(L) / sim.class_units(L))])
    t3 = md_table(["Toplam Power seviyesi", "Temel form", "Evolved form", "Evolved / temel"], rows)
    return t1 + "\n\n" + t2 + "\n\n" + t3


def T_wares():
    rows = [[w["name"], "`%s`" % w["id"], w["desc_tr"], num(w["price"])] for w in C.WARES]
    return md_table(["Mal", "id", "Etki (run boyu; üst üste alınırsa toplanır)", "Fiyat çarpanı"], rows)


def T_node_summary():
    rows = []
    for b in ("root", "naji", "stamina", "health", "attack", "utility", "chance", "pact", "echo"):
        ns = [n for n in C.NODES if n["branch"] == b]
        mc = [n for n in ns if n["currency"] == "mc"]
        nc = [n for n in ns if n["currency"] == "nc"]
        rows.append([BRANCH_TR[b], len(ns), len(mc), sum(n["max_lv"] for n in nc), num(sum(sum(n["costs"]) for n in nc))])
    ns = C.NODES
    rows.append(["**Toplam**", len(ns), len([n for n in ns if n["currency"] == "mc"]),
                 sum(n["max_lv"] for n in ns if n["currency"] == "nc"),
                 num(sum(sum(n["costs"]) for n in ns if n["currency"] == "nc"))])
    return md_table(["Dal", "Node", "MC Node", "NC seviyesi", "Tüm NC seviyeleri toplam bedeli"], rows)


def eff_tr(n):
    if not n["effects"]:
        return ""
    return ", ".join("`%s` +%s" % (s, pval(v)) for s, v in n["effects"])


def T_nodes(branches):
    rows = []
    for b in branches.split("+"):
        for n in C.NODES:
            if n["branch"] != b:
                continue
            if n["currency"] == "mc":
                costs, tfs = "1 MC", "—"
            else:
                costs = " / ".join(num(c, 2) for c in n["costs"])
                tfs = " / ".join(str(t) if t is not None else "—" for t in n["level_tf"])
            par = C.NODE_BY_ID[n["parent"]]["name"] if n["parent"] else "—"
            gx, gy = C.node_grid_pos(n)
            name = n["name"] + (" (Act 1'de mühürlü)" if n["sealed_until_rebirth"] else "")
            if n["req_rebirth"] > 0 and not n["sealed_until_rebirth"]:
                name += " (R%d)" % n["req_rebirth"]
            if n["excludes"]:
                name += " (dışlar: %s)" % ", ".join(C.NODE_BY_ID[x]["name"] for x in n["excludes"])
            rows.append([name, "`%s`" % n["id"], par, n["max_lv"], n["currency"].upper(), costs, tfs, n["desc_tr"],
                         "(%d,%d)" % (gx, gy)])
    return md_table(["Node", "id", "üst", "sv", "para", "fiyatlar (L1…)", "hedef kat", "etki", "ızgara"], rows)


def T_rebirth_gates():
    cyc_h = {}
    cyc_r = {}
    for s in SIM["per_seed"].values():
        for k, v in s["summary"]["cycle_hours"].items():
            cyc_h.setdefault(int(k), []).append(v)
        for k, v in s["summary"]["cycle_runs"].items():
            cyc_r.setdefault(int(k), []).append(v)
    rows = []
    for R in range(0, 11):
        gate = "F%d" % (100 + 10 * R) if R < 10 else "— (F200 = Crown)"
        top = "F%d" % (P["act1_last_floor"] if R == 0 else P["act2_last_floor"])
        rows.append([R, top, gate, "×" + num(P["rebirth_moncoin_mult"] ** R),
                     "×" + num(P["rebirth_nodecoin_mult"] ** R), R * P["rebirth_rc_per_rebirth"]])
    return md_table(["R", "Çıkılabilen son kat", "Sıradaki hakkı veren Boss", "MonCoin çarpanı", "NodeCoin çarpanı", "Toplam RC (Rebirth'ten)"], rows)


def T_cycles():
    cyc_h, cyc_r = {}, {}
    for s in SIM["per_seed"].values():
        for k, v in s["summary"]["cycle_hours"].items():
            cyc_h.setdefault(int(k), []).append(v)
        for k, v in s["summary"]["cycle_runs"].items():
            cyc_r.setdefault(int(k), []).append(v)
    rows = []
    seeds_n = len(SIM["per_seed"])
    for R in range(0, 11):
        if R not in cyc_h:
            rows.append(["R%d" % R, "0 / %d" % seeds_n, "—", "—"])
            continue
        rows.append(["R%d" % R, "%d / %d" % (len(cyc_h[R]), seeds_n), num(statistics.mean(cyc_h[R])), num(statistics.mean(cyc_r[R]))])
    return md_table(["Döngü", "Bu döngüyü oynayan tohum", "Döngü süresi (sa, ort.)", "Döngüdeki run (ort.)"], rows) + \
        "\n\nAct 2'de kat sınırı olmadığı için bir run birden çok Rebirth basamağı Boss'unu kesebilir; Rebirth o hakların " \
        "hepsini birden kullanır ve aradaki R değerleri atlanır (ör. R1 → R3). Bu yüzden her tohum yalnızca bazı döngüleri " \
        "oynar. R0 ≈ %s sa sürer; Act 2 döngüleri çok daha kısadır. Pecorella'nın prestige ölçütü (prestige sonrası eski " \
        "rekora dönüş süresi) bu tabloyla izlenir." % num(statistics.mean(cyc_h.get(0, [0])))


def T_rebirth_nodes():
    path_tr = {"root": "Kök", "automation": "Otomasyon", "economy": "Ekonomi", "power": "Füzyon & Güç", "hidden": "Gizli"}
    rows = []
    for r in C.REBIRTH_NODES:
        par = next((x["name"] for x in C.REBIRTH_NODES if x["id"] == r["parent"]), "—")
        cost = "Relic" if r.get("special_cost") == "relic" else ("%d RC%s" % (r["cost"], " / alım" if r.get("repeatable") else ""))
        rows.append([r["name"], "`%s`" % r["id"], path_tr[r["path"]], cost, par, r["desc_tr"]])
    return md_table(["Node", "id", "yol", "bedel", "üst", "etki"], rows)


def T_rarity():
    rows = []
    full = {}
    for r in C.RARITIES:
        w = C.RARITY_BASE_WEIGHTS[r] + 5 * C.CARD_LUCK_1_DELTA[r] + 5 * C.CARD_LUCK_2_DELTA[r]
        full[r] = max(0.0, w)
    full_m = dict(full)
    full_m["mythic"] *= C.MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT
    tf, tm = sum(full.values()), sum(full_m.values())
    for r in C.RARITIES:
        n = len([c for c in C.CARDS if c["rarity"] == r])
        rows.append([RARITY_TR[r], n, C.RARITY_COLORS[r], pval(C.RARITY_BASE_WEIGHTS[r]), pval(C.CARD_LUCK_1_DELTA[r]),
                     pval(C.CARD_LUCK_2_DELTA[r]), "%s%%" % pct(full[r] / tf, 1), "%s%%" % pct(full_m[r] / tm, 1)])
    return md_table(["Nadirlik", "Kart", "Renk", "Taban ağırlık (=%)", "Card Luck I Δ / sv", "Card Luck II Δ / sv",
                     "Tam şans (I5+II5)", "Tam şans + Mythic Awakening"], rows)


def T_cards():
    rows = []
    for c in C.CARDS:
        rows.append([c["name"], "`%s`" % c["id"], RARITY_TR[c["rarity"]], req_tr(c["req"]), c["max_stack"], c["desc_tr"],
                     ", ".join("`%s` %s" % (s, pval(v)) for s, v in c["effects"])])
    return md_table(["Kart", "id", "nadirlik", "koşul", "maks yığın", "etki", "stat (yığın başı)"], rows)


def T_regions():
    rows = []
    for r in C.REGIONS:
        lo = (r["idx"] - 1) * 10 + 1
        boss = next(m for role, m in r["monsters"] if role == "boss")
        adv = C.CLASS_BY_ID[r["advantage"]]["base"]
        rows.append([r["idx"], "F%d–F%d" % (lo, lo + 9), r["name"], r["theme_en"], adv, boss, ", ".join(r["boss_kit"])])
    return md_table(["#", "Katlar", "Bölge", "Tema (oyunda, EN)", "Avantajlı", "Region Boss", "Boss kiti"], rows)


def mm(k, f=num):
    a = agg[k]
    return "%s – %s (ort. %s)" % (f(a["min"]), f(a["max"]), f(a["mean"]))


def T_sim_summary():
    t = SIM["targets"]
    ok = lambda b: "✔" if b else "✘"
    rows = [
        ["Act 1 (F100 kapısı) süresi", "%s–%s sa" % tuple(t["act1_hours"]), mm("act1_h") + " sa",
         ok(t["act1_hours"][0] <= agg["act1_h"]["mean"] <= t["act1_hours"][1])],
        ["F200 (Crown) süresi", "%s–%s sa" % tuple(t["f200_hours"]), mm("f200_h") + " sa",
         ok(t["f200_hours"][0] <= agg["f200_h"]["mean"] <= t["f200_hours"][1])],
        ["İlk run süresi", "%s–%s sn" % tuple(t["first_run_seconds"]), mm("first_run_s") + " sn",
         ok(t["first_run_seconds"][0] <= agg["first_run_s"]["mean"] <= t["first_run_seconds"][1])],
        ["İlk Boss (F10) kesimi", "%s–%s dk" % tuple(t["first_boss_minutes"]),
         "%s dk, %s. run" % (mm("first_boss_min"), num(agg["first_boss_run"]["mean"])),
         ok(t["first_boss_minutes"][0] <= agg["first_boss_min"]["mean"] <= t["first_boss_minutes"][1])],
        ["Node alamadan biten run (alınacak Node varken)", "≤ %10", mm("zero_node_pct") + " %", ok(agg["zero_node_pct"]["max"] <= 10)],
        ["Normal Boss başına run, Act 1 (ort.)", "—", mm("act1_normal_boss_runs_mean"), "bilgi"],
        ["Normal Boss başına run, tüm oyun (ort.)", "—", mm("normal_boss_runs_mean"), "bilgi"],
        ["Normal Boss başına run (en kötü)", "≤ %d" % t["runs_per_normal_boss"][1], mm("normal_boss_runs_max"),
         ok(agg["normal_boss_runs_max"]["max"] <= t["runs_per_normal_boss"][1])],
        ["Milestone Boss başına run", "≤ %d" % t["runs_per_milestone_boss"][1], mm("milestone_runs"),
         ok(agg["milestone_runs"]["max"] <= t["runs_per_milestone_boss"][1])],
        ["Rekor Boss'a yeniden tırmanış (medyan)", "≤ %s dk" % num(t["reclimb_minutes"][1]), mm("reclimb_min_median") + " dk",
         ok(agg["reclimb_min_median"]["max"] <= t["reclimb_minutes"][1])],
        ["Run içinde en uzun alımsız süre", "≤ %s sn" % num(t["idle_seconds_max"]), mm("idle_max_s") + " sn",
         ok(agg["idle_max_s"]["max"] <= t["idle_seconds_max"] and END["idle_max_s"] <= t["idle_seconds_max"])],
        ["En uzun run (Act 1 / Act 2 / Endless)", "≤ %s / %s / %s dk" % (num(t["run_minutes_max"]), num(t["run_minutes_max_act2"]), num(t["run_minutes_max"])),
         "%s dk / %s dk / %s dk" % (num(agg["run_len_min_max_act1"]["max"]), num(agg["run_len_min_max"]["max"]), num(END["run_minutes_max"])),
         ok(agg["run_len_min_max_act1"]["max"] <= t["run_minutes_max"] and agg["run_len_min_max"]["max"] <= t["run_minutes_max_act2"]
            and END["run_minutes_max"] <= t["run_minutes_max"])],
        ["Stamina bitince sona eren run", "—", mm("exhausted_pct") + " %", "bilgi"],
        ["Act 1 run sayısı", "—", mm("act1_runs"), "bilgi"],
        ["Endless: Crown → F999 Final Boss", "%s–%s sa" % tuple(t["endless_hours"]),
         "%s sa, %d run, Final Boss: %s" % (num(END["hours_to_best"]), END["runs"], "kesildi" if END.get("final_boss_killed") else "—"),
         ok(t["endless_hours"][0] <= END["hours_to_best"] <= t["endless_hours"][1] and END.get("final_boss_killed"))],
        ["Run süresi (medyan)", "—", mm("run_len_min_median") + " dk", "bilgi"],
        ["Run başına kat (medyan)", "—", mm("floors_per_run_median"), "bilgi"],
        ["F200'e kadar toplam run", "—", mm("runs"), "bilgi"],
    ]
    return md_table(["Ölçüt", "Hedef", "Sonuç (6 tohum: min – maks)", "Durum"], rows)


def T_boss_runs():
    by = {}
    for s in SIM["per_seed"].values():
        for r in s["boss_runs"]:
            by.setdefault((r["rb"], r["boss"]), []).append(r)
    rows = []
    for (rb, f) in sorted(by):
        if rb > 0 and f < 90 + 10 * rb and f % 50 != 0:
            continue   # Act 2 dongulerinde yalnizca Milestone ve yeni kapilari goster
        v = by[(rb, f)]
        runs = [x["runs"] for x in v]
        kind = "Milestone" if f % 50 == 0 else ("Kapı" if f == 100 + 10 * rb else "Normal")
        rows.append(["R%d" % rb, "F%d" % f, kind, num(statistics.mean(runs)), max(runs),
                     num(statistics.mean(x["hours"] for x in v))])
    return md_table(["Döngü", "Boss", "Tür", "Run (ort.)", "Run (en kötü)", "İlk kesim (sa, ort.)"], rows) + \
        "\n\nAct 2 döngülerinde (R1+) eski bölgelerin normal Boss'ları tabloda gösterilmez; kabul ölçütüne dahildir."


def T_endless_progress():
    rows = []
    for F in (210, 250, 300, 350, 400, 500, 600, 700, 800, 900, 990, 999):
        r = endless_first(F)
        if not r:
            rows.append(["F%d" % F, "—", "—", "—", "—"])
            continue
        rows.append(["F%d%s" % (F, " (Final Boss)" if F == 999 else ""), num(r["hours_after_crown"]), r["ascension"], r["rc_earned"],
                     r["eternal"]])
    return md_table(["İlk ulaşılan kat", "Crown'dan sonra (sa)", "Ascension", "Toplam kazanılan RC", "Eternal Power"], rows)


def T_glossary():
    return md_table(["Tasarım terimi (GDD)", "Oyundaki terim (EN)"], [[a, b] for a, b in C.GLOSSARY])


def T_ui_strings():
    return md_table(["Anahtar", "Oyundaki metin (EN)"], [["`%s`" % k, v.replace("|", "\\|")] for k, v in C.UI_STRINGS.items()])


def T_story_strings():
    return md_table(["Anahtar", "Oyundaki metin (EN)"], [["`%s`" % k, v] for k, v in C.STORY_STRINGS.items()])


def T_achievements():
    return md_table(["#", "id", "Ad (EN)", "Açıklama (EN)", "Koşul"],
                    [[i, "`%s`" % a[0], a[1], a[2], "`%s`" % a[3]] for i, a in enumerate(C.ACHIEVEMENTS, start=1)])


def T_class_prices():
    rows = []
    for c in C.CLASSES:
        pr = [num(sim.class_power_cost(c["id"], L)) for L in (0, 5, 10, 20)] + [num(sim.evolve_cost(25, 0, c["price"]))]
        rows.append([c["base"], "×%.2f" % c["price"], "×%.4f" % sim.class_power_growth(c["price_step"])] + pr)
    return md_table(["Sınıf", "Taban çarpan", "Power büyümesi", "Power L1", "Power L6", "Power L11", "Power L21",
                     "Evolve (F25)"], rows)


def T_game_achievements():
    return md_table(["#", "id", "Ad (EN)", "Açıklama (EN)", "Koşul"],
                    [[i, "`%s`" % a[0], a[1], a[2], "`%s`" % a[3]] for i, a in enumerate(C.GAME_ACHIEVEMENTS, start=1)])


def T_strings_nodes():
    return md_table(["Node", "Açıklama (EN)"], [[n["name"], n["desc_en"]] for n in C.NODES])


def T_strings_rb():
    return md_table(["Rebirth Node", "Açıklama (EN)"], [[n["name"], n["desc_en"]] for n in C.REBIRTH_NODES])


def T_strings_cards():
    return md_table(["Kart", "Nadirlik", "Açıklama (EN)"], [[c["name"], C.RARITY_NAME_EN[c["rarity"]], c["desc_en"]] for c in C.CARDS])


def T_strings_misc():
    rows = []
    for el, p in C.PASSIVES.items():
        sc = 100 if ("%" in p["text_tr"] or p["stat"] == "armor_pts") else 1
        rows.append(["`passive.%s.text`" % el, p["text_en"].replace("{v}", pval(p["base"] * sc))])
    for k, a in C.BOSS_ABILITIES.items():
        rows.append(["`boss_ability.%s`" % k, "%s: %s" % (a["name_en"], a["desc_en"])])
    for k, r in C.ENEMY_ROLES.items():
        rows.append(["`role.%s.name`" % k, r["name_en"]])
    for c in C.CLASSES:
        rows.append(["`class.%s.hit_type`" % c["id"], c["hit_type_en"]])
    for g in C.REGIONS:
        rows.append(["`region.%d.theme`" % g["idx"], g["theme_en"]])
    for k, v in C.ELEMENT_NAME_EN.items():
        rows.append(["`element.%s.name`" % k, v])
    for k, v in C.RARITY_NAME_EN.items():
        rows.append(["`rarity.%s.name`" % k, v])
    return md_table(["Anahtar", "Oyundaki metin (EN)"], rows)


AUDIO = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "audio.json")))
# Sesin ne zaman caldigi (game/autoload/audio.gd::_connect_events ile ayni; belge metni)
SFX_WHEN = {
    "cast": "Oyuncunun tıklamasıyla Mouse büyüsü ana karakterden çıkar (Auto-Strike'ınki sessiz)",
    "hit": "Büyü hedefe değer (Auto-Strike'ınki 6 dB kısık)",
    "crit": "Mouse büyüsü kritik vurur (vuruş sesinin yerine; ordunun kritikleri sessiz)", "enemy_die": "Bir canavar (ya da paket üyesi) düşer", "hero_hurt": "Ana karakter hasar alır",
    "skill_normal": "NajiMon yeteneği ana hedefe değer", "skill_fire": "Fire Majimon yeteneği", "skill_water": "Water Majimon yeteneği",
    "skill_air": "Air Majimon yeteneği", "skill_earth": "Earth Majimon yeteneği", "skill_life": "Life Majimon yeteneği",
    "skill_death": "Death Majimon yeteneği", "skill_light": "Light Majimon yeteneği", "skill_void": "Void Majimon yeteneği",
    "boss_appear": "Boss savaşı başlar", "boss_charge": "Boss yüklü saldırıya başlar", "boss_stagger": "Oyuncu zayıf noktayı vurur, yükleme kırılır",
    "boss_slam": "Yüklü saldırı kırılmadan iner", "boss_skill": "Boss bir yeteneğini kullanır", "boss_die": "Boss ölür",
    "skill_nova": "Kullanılmıyor (Nova kalktı)", "skill_rally": "Kullanılmıyor (Rally kalktı)", "skill_guard": "Kullanılmıyor (Guard kalktı)", "chest_drop": "Sandık düşer",
    "chest_open": "Sandık açılır", "floor_clear": "Kat temizlenir", "wave_start": "Revive durağında Start Floor",
    "notify": "Kart hakkı ya da Rebirth hakkı gelir", "card_flip": "Kart ekranı açılır", "card_pick": "Oyuncu kart seçer (otomatik seçim sessiz)",
    "merchant": "Tüccar gelir", "buy": "Oyuncunun kendi alımı (Upgrade, birim, Evolve, mal; otomatik alım sessiz)",
    "deny": "Alınamayan Node'a tıklama", "evolve": "Bir sınıf Evolve olur", "fusion": "Fusion yapılır", "node_buy": "Node alınır",
    "revive": "Revive / yerden kalkma", "defeat": "Run ölüm, yorulma ya da Boss yenilgisiyle biter", "victory": "F100 kapısı ya da Crown",
    "achievement": "Başarım açılır", "ui_click": "Herhangi bir düğme (daha anlamlı bir ses çalmadıysa)", "rebirth": "Rebirth yapılır",
    "coin_lump": "Revive'da atlanan katların coin'i gelir",
}
PRIO_NAME = {1: "1 savaş dokusu", 2: "2 geri bildirim", 3: "3 önemli an"}


def T_sfx():
    rows = []
    for k, v in sorted(AUDIO["sfx"].items(), key=lambda kv: (-kv[1]["prio"], kv[0])):
        rows.append(["`%s`" % k, SFX_WHEN.get(k, ""), PRIO_NAME[v["prio"]], "%d dB" % v["db"], str(v["voices"]),
                     "%d ms" % round(v["cooldown"] * 1000), "±%d%%" % round(v["pitch"] * 100) if v["pitch"] else "—",
                     "−%d dB" % v["duck"] if v["duck"] else "—"])
    return md_table(["Ses", "Ne zaman", "Katman", "Seviye", "Kopya", "Bekleme", "Perde", "Müziği kısar"], rows)


def T_music():
    rows = []
    for k, v in AUDIO["music"].items():
        regs = [C.REGIONS[i]["name"] for i, t in enumerate(AUDIO["region_music"]) if t == k]
        names = {"menu": "Ana Menü", "story": "ara sahneler", "nodes": "Node ağacı", "summary": "Özet", "rebirth": "Rebirth",
                 "achievements": "Achievements", "settings": "Ayarlar"}
        scr = [names.get(s, s) for s, t in AUDIO["screen_music"].items() if t == k]
        where = ", ".join(regs) if regs else ("Boss savaşları" if k == AUDIO["boss_music"] else ", ".join(scr))
        rows.append(["`%s`" % k, where, str(v["bpm"]), v["style"]])
    return md_table(["Parça", "Nerede", "BPM", "Tarif (PixelLab)"], rows)


TABLES = {
    "identity": T_identity, "climb": T_climb, "head_start": T_head_start, "enemy_roles": T_enemy_roles,
    "wave_pattern": T_wave_pattern, "map_table": T_map_table, "floor_table": T_floor_table, "boss_abilities": T_boss_abilities, "stats": T_stats,
    "classes": T_classes, "passives": T_passives, "fusions": T_fusions, "upgrade_lines": T_upgrade_lines,
    "upgrade_curve": T_upgrade_curve, "unit_cost": T_unit_cost, "node_summary": T_node_summary, "wares": T_wares,
    "rebirth_gates": T_rebirth_gates, "rebirth_nodes": T_rebirth_nodes, "rarity": T_rarity, "cards": T_cards,
    "regions": T_regions, "sim_summary": T_sim_summary, "boss_runs": T_boss_runs, "cycles": T_cycles,
    "endless_progress": T_endless_progress,
    "stamina": T_stamina, "stamina_steps": T_stamina_steps, "playtest": T_playtest,
    "glossary": T_glossary, "ui_strings": T_ui_strings, "story_strings": T_story_strings, "achievements": T_achievements, "game_achievements": T_game_achievements, "class_prices": T_class_prices,
    "sfx": T_sfx, "music": T_music,
    "strings_nodes": T_strings_nodes, "strings_rb": T_strings_rb, "strings_cards": T_strings_cards, "strings_misc": T_strings_misc,
}


# ---------------------------------------------------------------------------
# Birlestirme
# ---------------------------------------------------------------------------
def fill(text):
    def rep(m):
        kind, arg = m.group(1), m.group(2)
        if kind == "P":
            if arg not in P:
                raise KeyError("P bulunamadi: " + arg)
            return pval(P[arg])
        if kind == "X":
            if arg not in X:
                raise KeyError("X bulunamadi: " + arg)
            return X[arg]
        if kind == "T":
            if arg.startswith("nodes:"):
                return T_nodes(arg[6:])
            if arg not in TABLES:
                raise KeyError("T bulunamadi: " + arg)
            return TABLES[arg]()
        raise KeyError(kind)
    return re.sub(r"\{\{(P|X|T):([^}]*)\}\}", rep, text)


def build_md():
    parts = []
    for f in sorted(glob.glob(os.path.join(HERE, "gdd_src", "*.md"))):
        parts.append(fill(open(f, encoding="utf-8").read()).strip())
    md = "\n\n".join(parts) + "\n"
    left = re.findall(r"\{\{[^}]*\}\}", md)
    if left:
        raise ValueError("Doldurulmamis yer tutucu: %s" % left[:5])
    return md


# ---------------------------------------------------------------------------
# Markdown -> blok JSON (md2docx.js girdisi)
# ---------------------------------------------------------------------------
def inline(s):
    """'**kalin**' ve '`kod`' -> [{t, b, c}]"""
    runs = []
    pos = 0
    for m in re.finditer(r"(\*\*(.+?)\*\*|`([^`]+)`)", s):
        if m.start() > pos:
            runs.append(dict(t=s[pos:m.start()]))
        if m.group(2) is not None:
            for r in inline(m.group(2)):
                r["b"] = True
                runs.append(r)
        else:
            runs.append(dict(t=m.group(3), c=True))
        pos = m.end()
    if pos < len(s):
        runs.append(dict(t=s[pos:]))
    for r in runs:
        r["t"] = r["t"].replace("\\|", "|")
    return runs


def split_row(line):
    s = line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|"):
        s = s[:-1]
    cells = re.split(r"(?<!\\)\|", s)
    return [c.strip() for c in cells]


def md_to_blocks(md):
    lines = md.split("\n")
    blocks = []
    i = 0
    para = []

    def flush():
        if para:
            blocks.append(dict(k="p", runs=inline(" ".join(x.strip() for x in para))))
            para.clear()
    while i < len(lines):
        ln = lines[i]
        if ln.startswith("```"):
            flush()
            code = []
            i += 1
            while i < len(lines) and not lines[i].startswith("```"):
                code.append(lines[i])
                i += 1
            blocks.append(dict(k="code", lines=code))
            i += 1
            continue
        m = re.match(r"^(#{1,4})\s+(.*)$", ln)
        if m:
            flush()
            blocks.append(dict(k="h", level=len(m.group(1)), runs=inline(m.group(2))))
            i += 1
            continue
        if ln.strip().startswith("|"):
            flush()
            rows = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                if not re.match(r"^\|(\s*-+\s*\|)+\s*$", lines[i].strip()):
                    rows.append([inline(c) for c in split_row(lines[i])])
                i += 1
            blocks.append(dict(k="table", rows=rows))
            continue
        m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", ln)
        if m:
            flush()
            level = len(m.group(1)) // 2
            blocks.append(dict(k="li", ordered=m.group(2)[0].isdigit(), level=min(level, 2), runs=inline(m.group(3))))
            i += 1
            continue
        if ln.startswith(">"):
            flush()
            blocks.append(dict(k="quote", runs=inline(ln.lstrip("> ").strip())))
            i += 1
            continue
        if not ln.strip():
            flush()
            i += 1
            continue
        para.append(ln)
        i += 1
    flush()
    return blocks


if __name__ == "__main__":
    md = build_md()
    os.makedirs(OUT_DIR, exist_ok=True)
    md_path = os.path.join(OUT_DIR, "Majimon_GDD_v2.0.md")
    open(md_path, "w", encoding="utf-8").write(md)
    blocks = md_to_blocks(md)
    bj = os.path.join(HERE, "gdd_blocks.json")
    json.dump(blocks, open(bj, "w", encoding="utf-8"), ensure_ascii=False)
    print("yazildi:", md_path, "(%d satir, %d blok)" % (md.count("\n"), len(blocks)))
    print("bloklar:", bj)

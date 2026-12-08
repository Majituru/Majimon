# -*- coding: utf-8 -*-
"""
MAJIMON denge simulatoru (referans uygulama).
Formuller GDD v2.0 Bolum 5 ve Excel 'Formuller' sayfasi ile birebir aynidir.
Godot'ta ayni formuller scripts/core/formulas.gd icinde uygulanir.

Calistirma:  python sim.py            -> ozet + rapor (sim_out/*.json)
"""
import math
import random
import json
import os
import sys
import time as _time

sys.path.insert(0, os.path.dirname(__file__))
from content import (PARAMS as P, BOSS_ABILITIES, ENEMY_ROLES, WAVE_PATTERN, ROLE_UNLOCK_FLOOR, CLASSES, CLASS_BY_ID, ELEMENTS,
                     PASSIVES, UPGRADE_LINES, NODES, NODE_BY_ID, REBIRTH_NODES, RARITIES, RARITY_BASE_WEIGHTS,
                     CARD_LUCK_1_DELTA, CARD_LUCK_2_DELTA, MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT, CARDS, CARD_BY_ID,
                     REGIONS, TARGETS, round_price)

# ===========================================================================
# 1) TEMEL FORMULLER (Godot: Formulas.gd)
# ===========================================================================

ENDLESS_SHIFT = 0   # = endless_asc_floors * Eternal Ascension seviyesi (do_run basinda ayarlanir)

def enemy_floor(F):
    """Dusman statlarinin hesaplandigi kat. Endless'ta Eternal Ascension egriyi 4L kat geri ceker."""
    if F > P["act2_last_floor"]:
        return max(P["act2_last_floor"] + 1, F - ENDLESS_SHIFT)   # Ascension dusmani asla F201'in altina cekmez
    return F

def hp_base(F):
    """Normal dusman taban HP'si: hp_base * hp_growth^(enemy_floor-1)."""
    return P["hp_base"] * P["hp_growth"] ** (enemy_floor(F) - 1)

def dmg_base(F):
    """Normal dusman taban hasari; F200 ustunde endless_dmg_growth ile devam eder."""
    A = P["act2_last_floor"]
    if F > A:
        return P["dmg_base"] * P["dmg_growth"] ** (A - 1) * P["endless_dmg_growth"] ** (enemy_floor(F) - A)
    return P["dmg_base"] * P["dmg_growth"] ** (F - 1)

def moncoin_base(F):
    """Gercek kattaki carpansiz On Sira MonCoin dusumu (MonCoinBase(F))."""
    return P["moncoin_base"] * P["moncoin_growth"] ** (F - 1)

def nodecoin_base(F, overflow=False):
    """Kat basina carpansiz NodeCoin; overflow=True ise Node Overflow egimi kullanilir."""
    g = P["nodecoin_growth_overflow"] if overflow else P["nodecoin_growth"]
    return P["nodecoin_base"] * g ** (F - 1)

def fusion_fee(F):
    """Fusion ucreti: o katin carpansiz taban On Sira dusumunun fusion_fee_front_drops kati (Rebirth/Coin Gain yok)."""
    return P["fusion_fee_front_drops"] * moncoin_base(F)

def remembered_path_floor(rebirths):
    """Remembered Path: Rebirth sonrasi (yeni R) kesilmis sayilan en yuksek Boss kati = az once kesilen kapi - 50."""
    return max(0, P["act1_last_floor"] + P["boss_every"] * (rebirths - 1) - P["remembered_path_below_gate"])

def endless_rc_gain(F, rewarded):
    """Endless RC (GDD §8.1): F200 ustu her yeni 10'luk Boss esiginin ilk kesimi endless_rc_per_threshold RC verir.
    rewarded = odenmis en yuksek Endless Boss kati; tekrar kesim ayni esigi yeniden odullendirmez."""
    if F <= P["act2_last_floor"] or F <= rewarded:
        return 0
    return (F - rewarded) // P["boss_every"] * P["endless_rc_per_threshold"]

def asc_charge(F, record_at_start):
    """Eternal Ascension yuku (GDD §8.2): run basindaki Endless rekorunun en fazla endless_asc_band kat altindaki
    (veya ustundeki) her Endless Boss kesimi ya da Boss Pass'i 1 yuk verir."""
    return 1 if F > P["act2_last_floor"] and F >= record_at_start - P["endless_asc_band"] else 0

def endless_cap_bonus(F):
    """Endless'ta Realm Upgrade tavaninin esnemesi: + endless_upgrade_cap_per_floor x (F - 200)."""
    return P["endless_upgrade_cap_per_floor"] * max(0, F - P["act2_last_floor"])

def is_boss_floor(F):
    """Her 10. kat ve F999 Boss katidir."""
    return F % P["boss_every"] == 0 or F == P["endless_last_floor"]      # F999 = Final Boss

def is_milestone_floor(F):
    """Her 50. kat ve F999 Milestone Boss katidir."""
    return F % P["milestone_every"] == 0 or F == P["endless_last_floor"]

def region_index(F):
    """1..20; Endless (F201+) bolgeleri 1'den itibaren dongusel tekrar eder."""
    idx = (F - 1) // 10 + 1
    return (idx - 1) % 20 + 1

def boss_hp(F):
    """Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan)."""
    m = P["boss_hp_mult"] * (P["milestone_boss_hp_mult"] if is_milestone_floor(F) else 1.0)
    return hp_base(F) * m

def boss_coin_mult(F):
    """Boss coin carpani (Milestone ise ek carpan)."""
    return P["boss_coin_mult"] * (P["milestone_boss_coin_mult"] if is_milestone_floor(F) else 1.0)

def upg_dmg_mult(L):
    """Upgrade hasar egrisi M(L) (Mouse Attack / Majimon Damage)."""
    return (1 + P["upg_dmg_linear"] * L) * P["upg_dmg_step"] ** (L / 10.0)

def upg_hp_mult(L):
    """Hero Vitality egrisi V(L)."""
    return (1 + P["upg_hp_linear"] * L) * P["upg_hp_step"] ** (L / 10.0)

def upg_passive_mult(L):
    """Pasif Upgrade egrisi P(L) = 1 + linear*L."""
    return 1 + P["upg_passive_linear"] * L

def upgrade_cost(line, L):
    """Realm Upgrade satirinin L. seviye fiyati."""
    return UPGRADE_LINES[line]["base_cost"] * P["upgrade_cost_growth"] ** L

def unit_cost(k):
    """Bir sinifin k. biriminin MonCoin fiyati."""
    return P["unit_cost_base"] * P["unit_cost_growth"] ** k * P["unit_cost_accel"] ** (k * k)

def node_level_cost(node, L):
    """L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi)."""
    if node["currency"] == "mc":
        return 1
    return node["costs"][L - 1]

def floor_coin_units(density=0, F=999, waves=None):
    """Bir kattaki ilk `waves` dalganin (varsayilan 10) toplam coin carpani (Front = 1.0). Temel yuva sayisi + Wave Density."""
    tot = 0.0
    n_slots = P["wave_base_slots"] + density
    for w in range(P["waves_per_floor"] if waves is None else waves):
        for i in range(n_slots):
            role = WAVE_PATTERN[(w + 3 * i) % 10]
            if F < ROLE_UNLOCK_FLOOR[role]:
                role = "front"
            r = ENEMY_ROLES[role]
            cnt = P["swarm_group_size"] if role == "swarm" else 1
            tot += r["coin"] * cnt
    return tot

def blitz_cruise_len(blitz_level, swift_return=False):
    """Blitz'in Rekor Boss'un kac kat altinda bittigi (Cruise uzunlugu); Blitz Path seviyesi 0..5 tabloya bakar."""
    tbl = P["blitz_cruise_floors"]
    n = tbl[min(max(0, int(blitz_level)), len(tbl) - 1)]
    if swift_return:
        n = max(P["blitz_min_cruise"], n - P["swift_return_reach"])
    return n


def blitz_last_floor(record_boss, blitz_level, swift_return=False):
    """Blitz bolgesinin son kati (0 = Blitz yok). Blitz F1..bu kat arasindadir."""
    return max(0, record_boss - blitz_cruise_len(blitz_level, swift_return))


def trail_waves(trail_thin):
    """Trail Memory ile gecilmis bir katin dalga sayisi: round_half_up(10 x (1 - azaltma)), azaltma tavanli."""
    thin = min(max(0.0, trail_thin), P["trail_thin_cap"])
    return max(1, int(math.floor(P["waves_per_floor"] * (1.0 - thin) + 0.5 + 1e-9)))


def trail_coin_scale(density, F, waves):
    """Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i 10 dalgadaki ile ayni kalir."""
    if waves >= P["waves_per_floor"]:
        return 1.0
    return floor_coin_units(density, F) / floor_coin_units(density, F, waves)


# ===========================================================================
# 2) PROFIL ve RUN DURUMU
# ===========================================================================
class Profile:
    def __init__(self):
        self.nodes = {}            # id -> level
        self.nc = 0.0
        self.mc = 0
        self.rc = 0
        self.rc_earned = 0
        self.rebirths = 0
        self.rb = set()            # alinmis rebirth node id'leri
        self.eternal = 0
        self.asc = 0                 # Eternal Ascension seviyesi (Crown sonrasi, Endless Boss kesimleriyle)
        self.endless_record = 200    # Endless'ta ulasilan en yuksek kat
        self.boss_killed_cycle = set()
        self.boss_killed_ever = set()
        self.crown = False
        self.endless_rewarded = 200
        self.time = 0.0
        self.runs = 0
        self.log = []
        self.region_first_seen = {}
        self.region_runs = {}
        self.boss_kill_time = {}
        self.boss_kill_run = {}
        self.nodes_bought_per_run = []
        self.cycle_best = 0           # bu Rebirth dongusunde ulasilan en yuksek kat

    def record_boss(self):
        """Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir."""
        return max(self.boss_killed_cycle) if self.boss_killed_cycle else 0

    def lv(self, nid):
        """Node seviyesi (alinmamissa 0)."""
        return self.nodes.get(nid, 0)

    def max_floor(self):
        """Bu dongude cikilabilecek en yuksek kat (Rebirth kapisi / F200 / F999)."""
        if self.crown:
            return P["endless_last_floor"]
        return min(P["act2_last_floor"], 100 + 10 * self.rebirths)

    def gate_floor(self):
        """Bir sonraki Rebirth icin kesilmesi gereken Boss katı: 90 + 10*(n+1)."""
        return 100 + 10 * self.rebirths


class RunState:
    def __init__(self, start_floor):
        self.floor = start_floor
        self.start_floor = start_floor
        self.moncoin = 0.0
        self.upg = {}                # line key -> level ("mouse_attack","hero_vitality","cp:<c>","pas:<e>")
        self.base = {c["id"]: 0 for c in CLASSES}
        self.purchased = {c["id"]: 0 for c in CLASSES}
        self.evo_stars = {c["id"]: 0 for c in CLASSES}
        self.evo_units = {c["id"]: 0.0 for c in CLASSES}
        self.fusions = {}            # (e1,e2) -> dict(stars, units_naji, units_e1, units_e2)
        self.cards = {}              # id -> stacks
        self.hero_hp = None
        self.second_wind_used = False
        self.kills = 0
        self.nc_earned = 0.0
        self.mc_earned = 0
        self.time = 0.0
        self.max_floor_reached = start_floor
        self.bosses_killed = []
        self.asc_charges = 0
        self.death_floor = None
        self.death_reason = None
        self.record_boss = 0         # run basindaki Rekor Boss
        self.blitz_floors = 0        # Blitz ile gecilen kat sayisi
        self.blitz_times = []        # Blitz katlarinin temizlenme sureleri (sn)
        self.blitz_overruns = 0      # ezici gucle aninda dusen Blitz katlari
        self.blitz_off = False       # Blitz korumasi bu run'da en az bir kez devreye girdi mi
        self.bosses_passed = 0       # Boss Pass ile gecilen Boss sayisi
        self.reclimb_time = None     # Rekor Boss'un ustune (yeni kata) ulasma suresi (sn)
        self.pending_cards = 0       # Kart Kilometre Tasi ile biriken, henuz secilmemis kart haklari
        self.cards_unpicked = 0      # run bittiginde secilmeden kalan kart haklari


# ===========================================================================
# 3) STAT TOPLAMA (Godot: StatSystem.gd)
#    - "pct" statlar: ayni kaynakta TOPLANIR, farkli kaynaklar CARPILIR: prod(1+sum_k)
#    - "add" statlar: duz toplanir
# ===========================================================================
PCT_STATS_PREFIX = ("mouse_dmg_pct", "majimon_dmg_pct", "class_dmg_pct", "class_speed_pct", "speed_all_pct",
                    "hero_hp_pct", "regen_mult_pct", "moncoin_pct", "nodecoin_pct", "mouse_area_pct", "boss_dmg_pct",
                    "dmg_all_pct", "skill_dmg_pct", "enemy_speed_pct", "enemy_dps_taken_pct", "ranged_dmg_taken_pct",
                    "passive_power_pct")


def is_pct(stat):
    """Stat carpimsal (pct) mi? Ayni kaynak toplanir, farkli kaynaklar carpilir."""
    return stat.startswith(PCT_STATS_PREFIX)


class Stats:
    def __init__(self):
        self.src = {}     # stat -> {source: value}
        self.add = {}

    def put(self, source, stat, value):
        # "class_dmg_pct:fire+air" -> iki stata ayir
        """Bir kaynaktan stat ekler; 'stat:a+b' iki ayri sinif statina bolunur."""
        if ":" in stat and "+" in stat.split(":", 1)[1]:
            base, cls = stat.split(":", 1)
            for c in cls.split("+"):
                self.put(source, base + ":" + c, value)
            return
        if is_pct(stat):
            d = self.src.setdefault(stat, {})
            d[source] = d.get(source, 0.0) + value
        else:
            self.add[stat] = self.add.get(stat, 0.0) + value

    def mult(self, stat):
        """pct statin carpani: kaynak basina (1+toplam) degerlerinin carpimi."""
        d = self.src.get(stat)
        if not d:
            return 1.0
        m = 1.0
        for v in d.values():
            m *= max(0.0, 1.0 + v)
        return m

    def a(self, stat, default=0.0):
        """Toplamsal statin degeri (add/count/flag)."""
        return self.add.get(stat, default)


def present_classes(run):
    """Sahnede herhangi bir formu bulunan siniflar (kart havuzu filtresi icin)."""
    s = set()
    for c in CLASSES:
        cid = c["id"]
        if run.base[cid] > 0 or run.evo_stars[cid] > 0:
            s.add(cid)
    for (e1, e2), f in run.fusions.items():
        if f["stars"] > 0:
            s.update(["naji", e1, e2])
    return s


def class_unlocked(profile, cid):
    """Sinif acik mi (NajiMon: Awakening, digerleri: unlock_<sinif> Node'u)."""
    if cid == "naji":
        return profile.lv("awakening") > 0
    return profile.lv("unlock_" + cid) > 0


def evolve_unlocked(profile, cid):
    """Sinifin Evolve Node'u alinmis mi."""
    if cid == "naji":
        return profile.lv("novaji_evolve") > 0
    return profile.lv("evolve_" + cid) > 0


def passive_active(profile, e):
    """Elementin pasif Node'u alinmis mi."""
    return profile.lv(e + "_passive") > 0


def build_stats(profile, run):
    """Profil (Node, Rebirth, Eternal Power) + run (kart, pasif) kaynaklarindan Stats kurar."""
    st = Stats()
    for nid, lv in profile.nodes.items():
        if lv <= 0:
            continue
        n = NODE_BY_ID[nid]
        for stat, v in n["effects"]:
            st.put("node:" + nid, stat, v * lv)
    for cid, stacks in run.cards.items():
        c = CARD_BY_ID[cid]
        if c["sim_value"] is not None:
            stat, v = c["sim_value"]
            st.put("card:" + cid, stat, v * stacks)
        else:
            for stat, v in c["effects"]:
                st.put("card:" + cid, stat, v * stacks)
    # Rebirth / eternal
    if profile.eternal:
        st.put("eternal", "dmg_all_pct", P["eternal_power_per_rc"] * profile.eternal)
        st.put("eternal", "hero_hp_pct", P["eternal_power_per_rc"] * profile.eternal)
    # Pasifler (sahnede o elementten form varsa)
    pres = present_classes(run)
    k = P["passive_mastery_k"] if "rb_passive_mastery" in profile.rb else 1.0
    pp = st.mult("passive_power_pct")
    for e in ELEMENTS:
        if not passive_active(profile, e) or e not in pres:
            continue
        L = run.upg.get("pas:" + e, 0)
        evo_present = run.evo_stars[e] > 0 or any(f["stars"] > 0 and e in key for key, f in run.fusions.items())
        n_types = sum(1 for key, f in run.fusions.items() if f["stars"] > 0 and e in key)
        stack = max(1.0, k * n_types)
        val = PASSIVES[e]["base"] * upg_passive_mult(L) * (P["evolved_passive_mult"] if evo_present else 1.0) * stack * pp
        st.put("passive:" + e, PASSIVES[e]["stat"], val)
    return st


# ===========================================================================
# 4) SAVAS GUCU (Godot: ArmyPower.gd) — sim icin yaklasik ST/AoE ayrimi
# ===========================================================================

def crit_factor(chance, cdmg):
    """Kritik beklenti carpani: 1 + sans x (kritik hasar - 1), sans tavanli."""
    chance = max(0.0, min(P["crit_chance_cap"], chance))
    return 1.0 + chance * (cdmg - 1.0)


def compute_power(profile, run, st, F, vs_boss=False):
    """Doner: dict(mouse_st, mouse_aoe[list], maj_st, maj_aoe[list], mark, shred, execute, cc, hp, regen, dr)"""
    reg = REGIONS[region_index(F) - 1]
    adv = reg["advantage"]
    adv_b = P["region_advantage_bonus"]
    crit_add = st.a("crit_chance_add")
    cdmg = P["crit_damage_base"] + st.a("crit_damage_add")
    speed_all = st.mult("speed_all_pct")
    dmg_all = st.mult("dmg_all_pct")
    maj_dmg = st.mult("majimon_dmg_pct")
    boss_mult = st.mult("boss_dmg_pct") if vs_boss else 1.0
    haste_cap = P["skill_haste_cap_chrono"] if (run.cards.get("chrono_overdrive") or F > P["act2_last_floor"]) else P["skill_haste_cap"]
    haste = min(haste_cap, st.a("skill_haste"))
    skill_dmg = st.mult("skill_dmg_pct")
    star_res = "rb_star_resonance" in profile.rb
    decree = run.cards.get("sovereigns_decree", 0)

    # --- weighted star count (Sovereign's Decree / Star Resonance)
    w_stars = sum(run.evo_stars.values()) + P["fusion_star_weight"] * sum(f["stars"] for f in run.fusions.values())
    decree_mult = 1.0 + P["decree_per_star"] * w_stars if decree else 1.0

    # --- Mouse
    m_dmg = P["mouse_base_damage"] * upg_dmg_mult(run.upg.get("mouse_attack", 0)) * st.mult("mouse_dmg_pct") * dmg_all * boss_mult
    m_rate = P["mouse_strike_rate"] * speed_all
    if st.a("auto_strike") <= 0:
        m_rate *= P["manual_click_efficiency"]
    m_cf = crit_factor(P["mouse_crit_base"] + crit_add, cdmg)
    mouse_st = m_dmg * m_rate * m_cf
    area = st.mult("mouse_area_pct")
    extra = max(0.0, P["sim_mouse_aoe_per_area"] * (area - 1.0))
    mouse_aoe = []
    j = 0
    while extra > 1e-6 and j < P["sim_mouse_aoe_max"]:
        w = min(1.0, extra)
        mouse_aoe.append(mouse_st * w)
        extra -= w
        j += 1

    maj_st = 0.0
    maj_aoe = [0.0] * 10
    mark = 0.0
    shred = 0.0
    execute = 0.0
    cc = 0.0
    heal_skill = 0.0

    def class_mult(cid):
        m = st.mult("class_dmg_pct:" + cid) * upg_dmg_mult(run.upg.get("cp:" + cid, 0))
        if adv == cid:
            m *= 1 + adv_b
        return m

    def class_speed(cid):
        return st.mult("class_speed_pct:" + cid) * speed_all

    def add_shooter(power_dps, rate, crit_c, crit_d, targets, sec, dot, skill_mult, skill_targets, skill_cd, mult_extra=1.0):
        nonlocal maj_st
        cf = crit_factor(crit_c, crit_d)
        hit = power_dps * cf * mult_extra
        cd_eff = skill_cd * (1 - haste)
        skill_ratio = skill_mult / (rate * cd_eff) * skill_dmg
        maj_st += hit * (1 + dot + skill_ratio)
        for jj in range(1, 10):
            v = 0.0
            if jj < targets:
                v += sec * hit * (1 + dot)
            if jj < skill_targets:
                v += skill_ratio * hit
            if v <= 0:
                break
            maj_aoe[jj - 1] += v

    common = maj_dmg * dmg_all * boss_mult * decree_mult
    for c in CLASSES:
        cid = c["id"]
        cm = class_mult(cid)
        sp = class_speed(cid)
        rate = c["rate"] * sp
        unit_dps = c["dmg"] * rate
        # temel form
        n = run.base[cid]
        if n > 0:
            add_shooter(n * unit_dps * cm * common, rate, c["crit"] + crit_add, cdmg, c["targets"], c["sec"], c["dot"],
                        c["skill_mult"], c["skill_targets"], c["skill_cd"])
            mark = max(mark, c["mark"]); shred = max(shred, c["shred"]); execute = max(execute, c["execute"]); cc += c["cc"]
            if cid == "life":
                heal_skill += P["life_skill_heal"] / c["skill_cd"]
        # evolved form
        s = run.evo_stars[cid]
        if s > 0:
            u = run.evo_units[cid]
            sr = (1 + P["star_resonance_per_star"] * s) if star_res else 1.0
            add_shooter(u * unit_dps * P["evolve_power_mult"] * cm * common * sr, rate,
                        c["crit"] + c["evo_crit_bonus"] + crit_add, cdmg + c["evo_critdmg_bonus"],
                        c["evo_targets"], c["evo_sec"], c["evo_dot"], c["evo_skill_mult"], c["evo_skill_targets"], c["skill_cd"])
            mark = max(mark, c["evo_mark"]); shred = max(shred, c["evo_shred"]); execute = max(execute, c["evo_execute"]); cc += c["evo_cc"]
            if cid == "life":
                heal_skill += P["verdant_skill_heal"] / c["skill_cd"]
    # fusions
    transfer = P["fusion_transfer_base"] + st.a("fusion_transfer") + (P["fusion_overdrive_transfer"] if "rb_fusion_overdrive" in profile.rb else 0.0)
    for (e1, e2), f in run.fusions.items():
        if f["stars"] <= 0:
            continue
        c1, c2, cn = CLASS_BY_ID[e1], CLASS_BY_ID[e2], CLASS_BY_ID["naji"]
        m1, m2 = class_mult(e1), class_mult(e2)
        cm = math.sqrt(m1 * m2)
        if adv in (e1, e2):
            # avantaj bir kez: class_mult zaten iceriyorsa geometrik ortalama yarisini aldi; tam bir kez uygula
            cm = math.sqrt((m1 / (1 + adv_b) if adv == e1 else m1) * (m2 / (1 + adv_b) if adv == e2 else m2)) * (1 + adv_b)
        sp = (class_speed(e1) + class_speed(e2)) / 2
        rate = (c1["rate"] + c2["rate"]) / 2 * sp
        power = (f["units_naji"] * cn["dmg"] * cn["rate"] + f["units_e1"] * c1["dmg"] * c1["rate"] + f["units_e2"] * c2["dmg"] * c2["rate"]) * sp
        sr = (1 + P["star_resonance_per_star"] * P["fusion_star_weight"] * f["stars"]) if star_res else 1.0
        add_shooter(power * P["evolve_power_mult"] * transfer * cm * common * sr, rate,
                    max(c1["crit"], c2["crit"]) + P["fusion_crit_bonus"] + crit_add, cdmg,
                    max(c1["evo_targets"], c2["evo_targets"]) + P["fusion_extra_targets"], max(c1["evo_sec"], c2["evo_sec"]),
                    c1["evo_dot"] + c2["evo_dot"], (c1["evo_skill_mult"] + c2["evo_skill_mult"]) / 2 * P["fusion_skill_mult"],
                    max(c1["evo_skill_targets"], c2["evo_skill_targets"]) + P["fusion_extra_skill_targets"],
                    (c1["skill_cd"] + c2["skill_cd"]) / 2)
        mark = max(mark, c1["evo_mark"], c2["evo_mark"]); shred = max(shred, c1["evo_shred"], c2["evo_shred"])
        execute = max(execute, c1["evo_execute"], c2["evo_execute"]); cc += c1["evo_cc"] + c2["evo_cc"]

    if run.cards.get("cataclysmic_convergence"):
        maj_st *= 1.0  # sim_value ile skill_dmg_pct'ye yansitildi

    # --- hayatta kalma
    hp_mult = st.mult("hero_hp_pct") * upg_hp_mult(run.upg.get("hero_vitality", 0))
    max_hp = P["hero_base_hp"] * hp_mult
    regen_cap = P["regen_cap_endless"] if F > P["act2_last_floor"] else P["regen_cap"]
    regen = min(regen_cap, st.a("regen_pct") * st.mult("regen_mult_pct") + heal_skill) * max_hp
    armor_cap = P["armor_cap_endless"] if F > P["act2_last_floor"] else P["armor_cap"]
    dr = min(armor_cap, st.a("armor_pts"))
    cc_factor = (1.0 - min(P["sim_cc_cap"], cc)) * st.mult("enemy_dps_taken_pct")
    return dict(mouse_st=mouse_st, mouse_aoe=mouse_aoe, maj_st=maj_st, maj_aoe=maj_aoe, mark=mark, shred=shred,
                execute=execute, cc_factor=cc_factor, max_hp=max_hp, regen=regen, dr=dr,
                second_wind=st.a("second_wind") > 0)


# ===========================================================================
# 5) DALGA ve BOSS SAVASI (zaman adimli, dt=0.1 sn)
# ===========================================================================
DT = 0.1


def army_total_dps(pw):
    """Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari)."""
    return pw["mouse_st"] + pw["maj_st"] + sum(pw["mouse_aoe"]) + sum(pw["maj_aoe"])


def blitz_overrun(enemies, pw):
    """Ezici guc: toplam DPS, Blitz katinin toplam canini blitz_overrun_s icinde eritiyor mu (kat aninda duser)."""
    total_hp = sum(e["hp"] for e in enemies)
    return army_total_dps(pw) * P["blitz_overrun_s"] >= total_hp


def make_wave(F, w, density, enemy_speed_mult, execute):
    """Bir dalganin dusman listesini dalga deseninden uretir (rol acilis katlari uygulanir)."""
    enemies = []
    n_slots = P["wave_base_slots"] + density
    for i in range(n_slots):
        role = WAVE_PATTERN[(w + 3 * i) % 10]
        if F < ROLE_UNLOCK_FLOOR[role]:
            role = "front"
        r = ENEMY_ROLES[role]
        count = P["swarm_group_size"] if role == "swarm" else 1
        for _ in range(count):
            hp = hp_base(F) * r["hp"] * (1 - execute)
            enemies.append(dict(role=role, hp=hp, dmg=dmg_base(F) * r["dmg"], interval=r["interval"],
                                speed=r["speed"] * enemy_speed_mult, stop=r["stop"], resist=r["resist"],
                                coin=r["coin"], dist=P["spawn_distance_px"], spawn=i * P["slot_stagger_s"],
                                ranged=r["ranged"]))
    return enemies


def fight(enemies, pw, run, profile, st, F, is_boss=False, rage=False, boss_regen=0.0, time_cap=180.0, harmless=False,
          kit=()):
    """Doner: ('win'|'dead'|'stall', sure, oldurulenler listesi). harmless=True: Blitz, dusmanlar hasar vermez.
    kit: Boss yetenekleri (GDD 3.4). Hasarli yetenekler butce kurali geregi ortalama DPS'i degistirmez (modellenmez);
    Armor Stance (direnc penceresi), Milestone Faz 2 (hiz, kisa bekleme) ve Royal Summons (Tank cagrisi) modellenir."""
    t = 0.0
    killed = []
    hp = run.hero_hp
    mark_f = 1 + pw["mark"]
    alive = list(enemies)
    rage_mult = 1.0
    boss = alive[0] if is_boss else None
    AB = BOSS_ABILITIES
    cd_mult = 1.0
    phase2 = False
    stance_next = AB["armor_stance"]["cd"] if "armor_stance" in kit else None
    stance_until = -1.0
    summon_next = AB["summon_adds"]["cd"] if "summon_adds" in kit else None
    while alive:
        t += DT
        if t > time_cap:
            run.hero_hp = hp
            return "stall", t, killed
        if boss is not None and boss["hp"] > 0:
            if "milestone_phase" in kit and not phase2 and boss["hp"] <= AB["milestone_phase"]["phase_hp"] * boss["max_hp"]:
                phase2 = True
                cd_mult = 1 - AB["milestone_phase"]["cd_cut"]
                boss["interval"] = boss["interval"] / (1 + AB["milestone_phase"]["speed_add"])
            if stance_next is not None:
                if t >= stance_next:
                    stance_until = t + AB["armor_stance"]["duration"]
                    stance_next = t + AB["armor_stance"]["cd"] * cd_mult
                boss["resist"] = boss["base_resist"] + (AB["armor_stance"]["resist_add"] if t < stance_until else 0.0)
            if summon_next is not None and t >= summon_next:
                summon_next = t + AB["summon_adds"]["cd"] * cd_mult
                r = ENEMY_ROLES[AB["summon_adds"]["add_role"]]
                for _ in range(AB["summon_adds"]["adds"]):
                    alive.append(dict(role=AB["summon_adds"]["add_role"], hp=AB["summon_adds"]["add_hp_pct"] * boss["max_hp"],
                                      dmg=boss["dmg"] / P["boss_dmg_mult"] * r["dmg"], interval=r["interval"],
                                      speed=r["speed"], stop=r["stop"], resist=r["resist"], coin=0, dist=boss["dist"],
                                      spawn=t, ranged=r["ranged"], add=True))
        active = [e for e in alive if e["spawn"] <= t]
        if not active:
            # Hizli dogma kurali: sahnede canli dusman yoksa siradaki yuva BEKLEMEDEN dogar
            nxt = min(e["spawn"] for e in alive)
            for e in alive:
                if e["spawn"] == nxt:
                    e["spawn"] = t
            active = [e for e in alive if e["spawn"] <= t]
        # hareket
        for e in active:
            if e["dist"] > e["stop"]:
                e["dist"] = max(e["stop"], e["dist"] - e["speed"] * DT)
        active.sort(key=lambda e: e["dist"])
        if active:
            # Mouse her yere vurur; Majimon on sira (On/Tank/Suru) ayaktayken Arka Sira'ya vuramaz (GDD §3.1)
            front = [e for e in active if not e["ranged"]]
            back = [e for e in active if e["ranged"]]
            # oyuncu Mouse'u Majimon'larin vuramadigi Arka Sira'ya yoneltir (on sira varken)
            mouse_order = back + front if (front and back) else active
            for src_st, src_aoe, targets in ((pw["mouse_st"], pw["mouse_aoe"], mouse_order),
                                             (pw["maj_st"], pw["maj_aoe"], front or active)):
                tgt = targets[0]
                res = max(0.0, tgt["resist"] - pw["shred"])
                tgt["hp"] -= src_st * DT * (1 - res) * mark_f
                for j in range(1, len(targets)):
                    if j - 1 >= len(src_aoe) or src_aoe[j - 1] <= 0:
                        break
                    e = targets[j]
                    res = max(0.0, e["resist"] - pw["shred"])
                    e["hp"] -= src_aoe[j - 1] * DT * (1 - res) * (1 + pw["mark"] * 0.5)
            if is_boss and boss_regen > 0:
                for e in active:
                    e["hp"] += boss_regen * DT
        # olumler
        still = []
        for e in alive:
            if e["hp"] <= 0:
                killed.append(e)
            else:
                still.append(e)
        alive = still
        if boss is not None and boss["hp"] <= 0:
            alive = []   # Boss duserse cagrilanlar da sahneden cekilir (GDD 3.4)
            break
        # dusman saldirisi
        if is_boss and rage and t > P["boss_rage_start_s"]:
            rage_mult = P["boss_rage_mult"] ** (1 + int((t - P["boss_rage_start_s"]) // P["boss_rage_step_s"]))
        elif not is_boss and t > P["wave_rage_start_s"]:
            rage_mult = P["wave_rage_mult"] ** (1 + int((t - P["wave_rage_start_s"]) // P["wave_rage_step_s"]))
        incoming = 0.0
        for e in ([] if harmless else alive):
            if e["spawn"] <= t and e["dist"] <= e["stop"] + 0.01:
                per_hit = e["dmg"] * (1 - pw["dr"]) * rage_mult
                if e["ranged"]:
                    per_hit *= st.mult("ranged_dmg_taken_pct")
                per_hit = max(P["min_damage_per_hit"], per_hit)
                cc = pw["cc_factor"] if not is_boss else (1 - (1 - pw["cc_factor"]) * 0.25)
                incoming += per_hit / e["interval"] * cc
        hp = min(pw["max_hp"], hp + pw["regen"] * DT) - incoming * DT
        if hp <= 0:
            if pw["second_wind"] and not run.second_wind_used:
                run.second_wind_used = True
                hp = pw["max_hp"] * P["second_wind_hp"]
            else:
                run.hero_hp = 0
                return "dead", t, killed
    run.hero_hp = hp
    return "win", t, killed


# ===========================================================================
# 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)
# ===========================================================================


def upgrade_cap(st, profile=None):
    """Upgrade seviye tavani (taban + Node + Rebirth basina)."""
    rb = profile.rebirths if profile is not None else 0
    return int(P["upgrade_cap_base"] + st.a("upgrade_cap") + P["upgrade_cap_per_rebirth"] * rb)

def evolve_req(profile, st):
    """Evolve icin gereken birim sayisi (alt sinirli)."""
    return max(P["evolve_req_min"], int(P["evolve_req_base"] + st.a("evolve_req")))


def spend(profile, run, st, F):
    """Otomatik harcama algoritmasi (GDD §5.4): Upgrade, birim, Evolve sirasiyla MonCoin harcar."""
    cap_u = upgrade_cap(st, profile) + endless_cap_bonus(F)  # Endless: tavan esner
    ucm = st.mult("unit_cost_pct")   # Recruiter Node'lari (ordu sinirsizdir; fiyat egrisi dogal sinirdir)
    req = evolve_req(profile, st)
    twin = "rb_twin_evolution" in profile.rb
    pres = present_classes(run)
    guard = 0
    while guard < 2000:
        guard += 1
        # Evolve once (ucretsiz degil: siradaki birim fiyati kadar)
        did = False
        for c in CLASSES:
            cid = c["id"]
            if evolve_unlocked(profile, cid) and run.base[cid] >= req:
                fee = unit_cost(run.purchased[cid]) * ucm * P["evolve_fee_units"]
                if run.moncoin >= fee:
                    run.moncoin -= fee
                    run.base[cid] -= req
                    stars = 2 if (twin and random.random() < P["twin_evolution_chance"]) else 1
                    run.evo_stars[cid] += stars
                    run.evo_units[cid] += req * stars
                    did = True
        if did:
            continue
        cands = []
        if run.upg.get("mouse_attack", 0) < cap_u:
            cands.append((upgrade_cost("mouse_attack", run.upg.get("mouse_attack", 0)), "upg", "mouse_attack"))
        if run.upg.get("hero_vitality", 0) < cap_u:
            cands.append((upgrade_cost("hero_vitality", run.upg.get("hero_vitality", 0)) , "upg", "hero_vitality"))
        for c in CLASSES:
            cid = c["id"]
            if not class_unlocked(profile, cid):
                continue
            cands.append((unit_cost(run.purchased[cid]) * ucm, "unit", cid))
            if cid in pres:
                key = "cp:" + cid
                if run.upg.get(key, 0) < cap_u:
                    cands.append((upgrade_cost("class_power", run.upg.get(key, 0)), "upg", key))
                if cid != "naji" and passive_active(profile, cid):
                    key = "pas:" + cid
                    if run.upg.get(key, 0) < cap_u:
                        cands.append((upgrade_cost("passive", run.upg.get(key, 0)), "upg", key))
        if not cands:
            break
        cost, kind, key = min(cands, key=lambda x: x[0])
        if cost > run.moncoin:
            break
        run.moncoin -= cost
        if kind == "upg":
            old_max = None
            if key == "hero_vitality":
                old_max = P["hero_base_hp"] * upg_hp_mult(run.upg.get(key, 0))
            run.upg[key] = run.upg.get(key, 0) + 1
            if key == "hero_vitality" and run.hero_hp is not None:
                new_max = P["hero_base_hp"] * upg_hp_mult(run.upg[key])
                run.hero_hp += (new_max - old_max) * st.mult("hero_hp_pct")
        else:
            run.purchased[key] += 1
            run.base[key] += 1
            pres.add(key)
    # Fusion (Act 2)
    if "rb_elemental_fusion" in profile.rb:
        fuse_all(profile, run, F)


def fuse_all(profile, run, F):
    # Fusion ucreti = 20 x o katin CARPANSIZ taban On Sira MonCoin dusumu (MonCoinBase(F)); Rebirth/Coin Gain carpanlari UYGULANMAZ
    """Uygun tum Fusion tariflerini ucretiyle yapar (ucret = 20 x MonCoinBase(F))."""
    fee = fusion_fee(F)
    guard = 0
    while guard < 50:
        guard += 1
        if run.evo_stars["naji"] <= 0:
            return
        avail = [e for e in ELEMENTS if run.evo_stars[e] > 0]
        if len(avail) < 2 or run.moncoin < fee:
            return
        # once yeni tur (pasif katlama), sonra en guclu
        pairs = []
        for i in range(len(avail)):
            for j in range(i + 1, len(avail)):
                a, b = sorted([avail[i], avail[j]], key=lambda e: ELEMENTS.index(e))
                newk = (a, b) not in run.fusions
                pairs.append((newk, run.evo_units[a] / run.evo_stars[a] + run.evo_units[b] / run.evo_stars[b], a, b))
        pairs.sort(reverse=True)
        _, _, a, b = pairs[0]
        run.moncoin -= fee
        un = run.evo_units["naji"] / run.evo_stars["naji"]
        ua = run.evo_units[a] / run.evo_stars[a]
        ub = run.evo_units[b] / run.evo_stars[b]
        for e, u in (("naji", un), (a, ua), (b, ub)):
            run.evo_stars[e] -= 1
            run.evo_units[e] -= u
        f = run.fusions.setdefault((a, b), dict(stars=0, units_naji=0.0, units_e1=0.0, units_e2=0.0))
        f["stars"] += 1
        f["units_naji"] += un
        f["units_e1"] += ua
        f["units_e2"] += ub


# ===========================================================================
# 7) KART TEKLIFI (Godot: CardOffer.gd)
# ===========================================================================

def rarity_weights(profile, st):
    """Card Luck seviyeleri ve Mythic Awakening ile nadirlik agirliklari."""
    w = dict(RARITY_BASE_WEIGHTS)
    l1 = profile.lv("card_luck_1")
    l2 = profile.lv("card_luck_2")
    for r in RARITIES:
        w[r] = w[r] + CARD_LUCK_1_DELTA[r] * l1 + CARD_LUCK_2_DELTA[r] * l2
    if "rb_mythic_awakening" in profile.rb:
        w["mythic"] *= MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT
    return {r: max(0.0, v) for r, v in w.items()}


def card_eligible(card, profile, run):
    """Kart teklif havuzuna girebilir mi (yigin tavani ve gereksinim)."""
    if run.cards.get(card["id"], 0) >= card["max_stack"]:
        return False
    req = card["req"]
    if req is None:
        return True
    pres = present_classes(run)
    if req.startswith("class:"):
        return req[6:] in pres
    if req.startswith("classes:"):
        a, b = req[8:].split("+")
        return (a in pres and b in pres)
    if req == "elements>=3":
        return len([e for e in ELEMENTS if e in pres]) >= 3
    if req.startswith("mythic_awakening+fusions>="):
        need = int(req.split(">=")[1])
        nf = sum(1 for f in run.fusions.values() if f["stars"] > 0)
        return "rb_mythic_awakening" in profile.rb and nf >= need
    return False


def make_offer(profile, run, st, n_choices, rng):
    """Agirlikli, kopyasiz kart teklifi uretir."""
    w = rarity_weights(profile, st)
    offer = []
    pool = [c for c in CARDS if card_eligible(c, profile, run)]
    for _ in range(n_choices):
        avail_r = {r: wt for r, wt in w.items() if wt > 0 and any(c["rarity"] == r and c not in offer for c in pool)}
        if not avail_r:
            break
        tot = sum(avail_r.values())
        x = rng.random() * tot
        acc = 0
        rr = None
        for r, wt in avail_r.items():
            acc += wt
            if x <= acc:
                rr = r
                break
        if rr is None:
            rr = list(avail_r)[-1]
        cands = [c for c in pool if c["rarity"] == rr and c not in offer]
        offer.append(rng.choice(cands))
    return offer


RANK = {r: i for i, r in enumerate(RARITIES)}


def pick_card(offer):
    """Sim oyuncusunun kart secim politikasi (nadirlik + guc etkisi puani)."""
    def score(c):
        s = RANK[c["rarity"]] * 10
        eff = c["sim_value"][0] if c["sim_value"] else c["effects"][0][0]
        if "dmg" in eff or "speed" in eff or "crit" in eff:
            s += 3
        if "hp" in eff or "armor" in eff:
            s += 2
        return s
    return max(offer, key=score)


def pick_card_auto(offer):
    """Auto-Pick Cards kurali (oyundaki CardOffer.auto_pick ile ayni): en yuksek nadirlik, esitlikte en soldaki."""
    best = offer[0]
    for c in offer[1:]:
        if RANK[c["rarity"]] > RANK[best["rarity"]]:
            best = c
    return best


def grant_card_pick(profile, run, st, rng, choose=True, auto=False):
    """Kart teklifi uretip birini secer ve run'a ekler (auto=True: Auto-Pick Cards kurali)."""
    n = int(P["card_choices_base"] + st.a("card_choices")) if choose else 1
    offer = make_offer(profile, run, st, n, rng)
    if not offer:
        return
    picker = pick_card_auto if auto else pick_card
    c = picker(offer) if choose else offer[0]
    run.cards[c["id"]] = run.cards.get(c["id"], 0) + 1
    if choose and st.a("double_card") > 0 and rng.random() < P["double_card_chance"]:
        rest = [o for o in offer if o is not c and card_eligible(o, profile, run)]
        if rest:
            c2 = picker(rest)
            run.cards[c2["id"]] = run.cards.get(c2["id"], 0) + 1


# ===========================================================================
# 8) BIR RUN (Godot: RunManager.gd)
# ===========================================================================
OVERHEAD_PER_RUN_S = 30.0     # ozet + node ekrani (hazirlik ekrani yok: Revive dogrudan F1'den baslar)
CARD_OPEN_S = 1.0             # "Select Card" ile secim ekranini acma/kapama (oyun durur)
CARD_PICK_S = 3.0             # bekleyen her kart icin secim suresi
SIM_CARD_BATCH_BLITZ = 3      # sim oyuncusu Blitz sirasinda bu kadar kart birikince secim ekranini acar
CUTSCENE_S = 0.0


def boss_mutatecoin(profile):
    """Region Boss ilk kesiminde dusen MutateCoin: temel / Mutate Abundance I / Mutate Abundance II."""
    tier = 2 if "rb_mutate_abundance_2" in profile.rb else (1 if "rb_mutate_abundance_1" in profile.rb else 0)
    return P["boss_mutatecoin"][tier]


def rebirth_mc_mult(profile):
    return P["rebirth_moncoin_mult"] ** profile.rebirths

def rebirth_nc_mult(profile):
    return P["rebirth_nodecoin_mult"] ** profile.rebirths


def do_run(profile, rng, start_floor=None, verbose=False):
    """Tek bir run'i bastan sona oynatir (Prolog, Momentum Climb: Blitz / Cruise / yeni katlar, Boss, olum/kapi)."""
    global ENDLESS_SHIFT
    if profile.runs == 0 and profile.lv("awakening") == 0:
        run = RunState(1)
        run.time = P["prologue_seconds"]
        run.kills = P["prologue_kills"]
        run.moncoin = P["prologue_kills"] * moncoin_base(1)
        run.nc_earned = P["prologue_kills"] * nodecoin_base(1)
        run.death_floor = 1
        run.death_reason = "prologue"
        return finish_run(profile, run, verbose)
    ENDLESS_SHIFT = P["endless_asc_floors"] * profile.asc
    # Momentum Climb: Revive her zaman F1'den, 0 Majimon ve 0 MonCoin ile (GDD §2.4)
    S = start_floor or 1
    run = RunState(S)
    run.record_at_start = profile.endless_record
    B = profile.record_boss()
    run.record_boss = B
    swift = "rb_swift_return" in profile.rb
    st = build_stats(profile, run)
    pw = compute_power(profile, run, st, S)
    run.hero_hp = pw["max_hp"]
    overflow = "rb_node_overflow" in profile.rb
    F = S
    max_floor = profile.max_floor()
    if B < S:
        run.reclimb_time = 0.0
    while True:
        reg = region_index(F)
        if F <= 200:
            ridx = (F - 1) // 10 + 1
            profile.region_first_seen.setdefault((profile.rebirths, ridx), profile.runs)
        st = build_stats(profile, run)
        density = int(st.a("wave_density"))
        espeed = st.mult("enemy_speed_pct")
        nc_mult = st.mult("nodecoin_pct") * rebirth_nc_mult(profile) * (1 + st.a("lucky_drop"))
        mc_mult = st.mult("moncoin_pct") * rebirth_mc_mult(profile) * (1 + st.a("lucky_drop"))
        gap = P["continuous_wave_gap_s"] if st.a("continuous_wave") > 0 else P["wave_gap_s"]
        if F <= B:
            gap = min(gap, P["cruise_wave_gap_s"])
        in_blitz = F <= blitz_last_floor(B, st.a("blitz_level"), swift)
        auto_pick = st.a("auto_pick_cards") > 0
        if run.pending_cards >= (1 if auto_pick or not in_blitz else SIM_CARD_BATCH_BLITZ):
            # Auto-Pick Cards varsa hak gelir gelmez, sure harcamadan secilir (aninda; sim oyuncusu hep acik tutar).
            # Yoksa "Select Card" normal oyunda hemen, Blitz'te SIM_CARD_BATCH_BLITZ kart birikince acilir; hepsi tek seferde secilir.
            if not auto_pick:
                run.time += CARD_OPEN_S + CARD_PICK_S * run.pending_cards
            for _ in range(run.pending_cards):
                grant_card_pick(profile, run, st, rng, choose=True, auto=auto_pick)
                st = build_stats(profile, run)
            run.pending_cards = 0
            spend(profile, run, st, F)
            st = build_stats(profile, run)
        if in_blitz:
            # --- Blitz: katin 10 dalgasi tek seferde, hizli dusmanlarla; Boss yok, kat gecisi kisa
            pw = compute_power(profile, run, st, F)
            bspeed = espeed * P["blitz_enemy_speed_mult"] * (P["swift_return_speed_mult"] if swift else 1.0)
            enemies = []
            for w in range(P["waves_per_floor"]):
                for i, e in enumerate(make_wave(F, w, density, bspeed, pw["execute"])):
                    e["spawn"] = w * P["blitz_wave_stagger_s"]
                    e["w"] = w
                    enemies.append(e)
            if blitz_overrun(enemies, pw):
                res, t, killed = "win", P["blitz_overrun_floor_s"], list(enemies)
                run.blitz_overruns += 1
            else:
                res, t, killed = fight(enemies, pw, run, profile, st, F, harmless=True, time_cap=P["blitz_guard_s"])
            run.time += t
            for e in killed:
                run.moncoin += moncoin_base(F) * e["coin"] * mc_mult
                run.nc_earned += nodecoin_base(F, overflow) * e["coin"] * nc_mult
                run.kills += 1
            run.blitz_floors += 1
            run.blitz_times.append(t)
            if res != "win":
                # Blitz korumasi: katin kalan dusmanlari kendi dalgalari halinde normal gelir (hasar verir); sonraki kat yine Blitz denenir
                run.blitz_off = True
                gone = set(id(e) for e in killed)
                for w in range(P["waves_per_floor"]):
                    rest = [e for e in enemies if e.get("w") == w and id(e) not in gone]
                    if not rest:
                        continue
                    pw = compute_power(profile, run, st, F)
                    fresh = make_wave(F, w, density, espeed, pw["execute"])
                    for j, e in enumerate(rest):
                        e.update(dist=P["spawn_distance_px"], spawn=j * P["slot_stagger_s"], speed=fresh[min(j, len(fresh) - 1)]["speed"])
                    res2, t2, k2 = fight(rest, pw, run, profile, st, F)
                    run.time += t2 + gap
                    for e in k2:
                        run.moncoin += moncoin_base(F) * e["coin"] * mc_mult
                        run.nc_earned += nodecoin_base(F, overflow) * e["coin"] * nc_mult
                        run.kills += 1
                    if res2 != "win":
                        run.death_floor = F
                        run.death_reason = res2
                        return finish_run(profile, run, verbose)
                    spend(profile, run, st, F)
                    st = build_stats(profile, run)
            spend(profile, run, st, F)
            st = build_stats(profile, run)
        else:
            # --- Cruise (gecilmis kat, Trail Memory ile seyreltilmis) ya da yeni kat (10 dalga)
            n_waves = trail_waves(st.a("trail_thin")) if F <= B else P["waves_per_floor"]
            cscale = trail_coin_scale(density, F, n_waves)
            for w in range(n_waves):
                pw = compute_power(profile, run, st, F)
                enemies = make_wave(F, w, density, espeed, pw["execute"])
                res, t, killed = fight(enemies, pw, run, profile, st, F)
                run.time += t + gap
                for e in killed:
                    run.moncoin += moncoin_base(F) * e["coin"] * mc_mult * cscale
                    run.nc_earned += nodecoin_base(F, overflow) * e["coin"] * nc_mult * cscale
                    run.kills += 1
                if res != "win":
                    run.death_floor = F
                    run.death_reason = res
                    return finish_run(profile, run, verbose)
                spend(profile, run, st, F)
                st = build_stats(profile, run)
        # --- Boss Pass: bu dongude kesilmis Boss tekrar cikmaz; odulleri (coin, iyilesme, Ascension yuku) verilir
        if is_boss_floor(F) and F in profile.boss_killed_cycle:
            bc = boss_coin_mult(F)
            run.moncoin += moncoin_base(F) * bc * mc_mult
            run.nc_earned += nodecoin_base(F, overflow) * bc * nc_mult
            run.bosses_passed += 1
            run.hero_hp = max(run.hero_hp, compute_power(profile, run, st, F)["max_hp"] * P["boss_kill_heal_pct"])
            run.asc_charges += asc_charge(F, run.record_at_start)
            st = build_stats(profile, run)
            spend(profile, run, st, F)
        elif is_boss_floor(F):
            pw = compute_power(profile, run, st, F, vs_boss=True)
            reg_d = REGIONS[region_index(F) - 1]
            bhp = boss_hp(F)
            rb_ = ENEMY_ROLES["boss"]
            boss = dict(role="boss", hp=bhp, max_hp=bhp, dmg=dmg_base(F) * P["boss_dmg_mult"], interval=rb_["interval"],
                        speed=rb_["speed"] * espeed, stop=rb_["stop"], resist=rb_["resist"], base_resist=rb_["resist"],
                        coin=0, dist=P["spawn_distance_px"], spawn=0.0, ranged=False)
            kit = reg_d["boss_kit"]
            # Yenilenme Mark ya da Poison altinda durur: sim'de Mark/Poison surekli kabul edilir (LajiMon / EajiMon sahnede)
            poisoned = run.base["earth"] > 0 or run.evo_stars["earth"] > 0 or any(
                f["stars"] > 0 and "earth" in key for key, f in run.fusions.items())
            regen = BOSS_ABILITIES["regen"]["regen_pct"] * bhp if ("regen" in kit and pw["mark"] <= 0 and not poisoned) else 0.0
            res, t, killed = fight([boss], pw, run, profile, st, F, is_boss=True, rage=True, boss_regen=regen, time_cap=240,
                                   kit=kit)
            killed = [e for e in killed if not e.get("add")]
            run.time += t
            if res != "win":
                run.death_floor = F
                run.death_reason = "boss_" + res
                return finish_run(profile, run, verbose)
            bc = boss_coin_mult(F)
            run.moncoin += moncoin_base(F) * bc * mc_mult
            run.nc_earned += nodecoin_base(F, overflow) * bc * nc_mult
            run.kills += 1
            run.bosses_killed.append(F)
            run.hero_hp = max(run.hero_hp, compute_power(profile, run, st, F)["max_hp"] * P["boss_kill_heal_pct"])
            # MC: dongudeki ilk kesim
            if F not in profile.boss_killed_cycle:
                profile.boss_killed_cycle.add(F)
                mcg = boss_mutatecoin(profile)
                profile.mc += mcg
                run.mc_earned += mcg
                key = (profile.rebirths, F)
                profile.boss_kill_time[key] = profile.time + run.time
                profile.boss_kill_run[key] = profile.runs
            if F not in profile.boss_killed_ever:
                profile.boss_killed_ever.add(F)
            # Eternal Ascension yuku: rekorun en fazla 10 kat altindaki Endless Boss'lari
            run.asc_charges += asc_charge(F, run.record_at_start)
            # Endless RC
            new = endless_rc_gain(F, profile.endless_rewarded)
            if F > P["act2_last_floor"] and F > profile.endless_rewarded:   # F999 pays no RC but is recorded
                profile.rc += new
                profile.rc_earned += new
                profile.endless_rewarded = F
            st = build_stats(profile, run)
            spend(profile, run, st, F)
            # Rebirth kapisi
            if F == P["act2_last_floor"] and not profile.crown:
                profile.crown = True
                run.death_floor = F
                run.death_reason = "crown"
                return finish_run(profile, run, verbose)
            if F >= profile.gate_floor() and not profile.crown and F < P["act2_last_floor"]:
                run.death_floor = F
                run.death_reason = "gate"
                return finish_run(profile, run, verbose, rebirth=True)
        # Kart Kilometre Tasi: her card_every_floors kat temizlenince 1 kart hakki birikir (Boss'tan bagimsiz)
        if F % P["card_every_floors"] == 0:
            run.pending_cards += 1
        run.time += (P["blitz_floor_transition_s"] if in_blitz else
                     P["cruise_floor_transition_s"] if F <= B else P["floor_transition_s"])
        F += 1
        run.max_floor_reached = F
        if run.reclimb_time is None and F > B:
            run.reclimb_time = run.time
        if F > max_floor:
            run.death_floor = F - 1
            run.death_reason = "cap"
            return finish_run(profile, run, verbose)


def finish_run(profile, run, verbose, rebirth=False):
    """Run sonu: NC/Ascension/rekor guncellemesi ve istatistikler."""
    run.cards_unpicked = run.pending_cards
    profile.nc += run.nc_earned
    if profile.crown and run.death_reason != "crown":
        profile.asc += run.asc_charges
        profile.endless_record = max(profile.endless_record, run.death_floor or 0)
    profile.cycle_best = max(profile.cycle_best, run.death_floor or 0)
    profile.time += run.time + OVERHEAD_PER_RUN_S
    profile.runs += 1
    bought = buy_nodes(profile)
    profile.nodes_bought_per_run.append(bought)
    profile.log.append(dict(run=profile.runs, rb=profile.rebirths, start=run.start_floor, end=run.death_floor,
                            reason=run.death_reason, t=round(run.time, 1), nc=run.nc_earned, nodes=bought,
                            total_h=round(profile.time / 3600, 3), cards=sum(run.cards.values()), kills=run.kills,
                            record_boss=run.record_boss, blitz_floors=run.blitz_floors,
                            blitz_s=round(sum(run.blitz_times), 1), blitz_off=run.blitz_off,
                            bosses_passed=run.bosses_passed,
                            reclimb_s=None if run.reclimb_time is None else round(run.reclimb_time, 1)))
    if verbose:
        print(profile.log[-1])
    if rebirth:
        do_rebirth(profile)
    return run


# ===========================================================================
# 9) NODE / MC / RC SATIN ALMA POLITIKASI
# ===========================================================================
MC_PRIORITY = ["unlock_fire", "unlock_light", "evolve_fire", "unlock_death", "evolve_light", "unlock_air",
               "evolve_death", "evolve_air", "novaji_evolve", "unlock_water", "unlock_earth", "unlock_void",
               "unlock_life", "evolve_water", "evolve_earth", "evolve_void", "evolve_life"]
RC_PRIORITY = ["rb_elemental_fusion", "rb_mutate_abundance_1", "rb_remembered_path", "rb_auto_recruit",
               "rb_swift_return", "rb_auto_evolve", "rb_star_resonance", "rb_fusion_overdrive", "rb_twin_evolution",
               "rb_mythic_awakening", "rb_passive_mastery", "rb_node_overflow", "rb_mutate_abundance_2", "rb_keep_merge",
               "rb_auto_fusion", "rb_auto_node"]


def node_available(profile, n):
    """Node satin alinabilir mi (maks seviye, muhur, ust Node)."""
    if profile.lv(n["id"]) >= n["max_lv"]:
        return False
    if n["sealed_until_rebirth"] and profile.rebirths < 1:
        return False
    if n["parent"] and profile.lv(n["parent"]) <= 0:
        return False
    return True


def buy_nodes(profile):
    """Sim oyuncusunun Node alim politikasi (once MC, sonra NC)."""
    bought = 0
    # MC
    changed = True
    while changed and profile.mc > 0:
        changed = False
        for nid in MC_PRIORITY:
            n = NODE_BY_ID[nid]
            if node_available(profile, n) and profile.mc >= 1:
                profile.mc -= 1
                profile.nodes[nid] = 1
                bought += 1
                changed = True
                break
    # NC
    guard = 0
    while guard < 500:
        guard += 1
        best = None
        for n in NODES:
            if n["currency"] != "nc" or not node_available(profile, n):
                continue
            c = node_level_cost(n, profile.lv(n["id"]) + 1)
            score = c / n["sim_w"]
            if best is None or score < best[0]:
                best = (score, c, n)
        if best is None or best[1] > profile.nc:
            break
        profile.nc -= best[1]
        profile.nodes[best[2]["id"]] = profile.lv(best[2]["id"]) + 1
        bought += 1
    # RC
    for rid in RC_PRIORITY:
        if rid in profile.rb:
            continue
        rn = next(r for r in REBIRTH_NODES if r["id"] == rid)
        cost = rn["cost"]
        if rn["parent"] and rn["parent"] not in profile.rb:
            break
        if profile.rc >= cost:
            profile.rc -= cost
            profile.rb.add(rid)
        else:
            break
    if all(r in profile.rb for r in RC_PRIORITY):
        while profile.rc >= 1 and profile.crown:
            profile.rc -= 1
            profile.eternal += 1
    return bought


def do_rebirth(profile):
    """Rebirth: sayac, RC, sifirlamalar ve korunan degerler."""
    profile.rebirths += 1
    profile.cycle_best = 0
    profile.rc += P["rebirth_rc_per_rebirth"]
    profile.rc_earned += P["rebirth_rc_per_rebirth"]
    keep_merge = profile.lv("merge_mastery") if "rb_keep_merge" in profile.rb else 0
    profile.nodes = {"awakening": 1}     # Root (MajiMon Awakening) Rebirth'te sifirlanmaz
    if keep_merge:
        profile.nodes["merge_mastery"] = keep_merge
    profile.nc = 0.0
    profile.mc = P["mutate_abundance_rebirth_mc"] if "rb_mutate_abundance_2" in profile.rb else 0
    profile.boss_killed_cycle = set()
    # Remembered Path: yeni kesilen kapinin (90 + 10n) 50 kat altina kadarki Boss'lar bu dongude "kesilmis" sayilir
    # (Rekor Boss R1: F50, R5: F90, R10: F140); Boss Pass ile gecilir ve MC'leri hemen verilir
    if "rb_remembered_path" in profile.rb:
        keep_b = remembered_path_floor(profile.rebirths)
        mcg = boss_mutatecoin(profile)
        for f in range(P["boss_every"], keep_b + 1, P["boss_every"]):
            profile.boss_killed_cycle.add(f)
            profile.mc += mcg
    # RC harcamasi
    buy_nodes(profile)


# ===========================================================================
# 10) TAM OYUN SIMULASYONU
# ===========================================================================

def simulate(seed=1, max_hours=40.0, stop_after_crown=True, verbose=False):
    """Tek tohumla tam oyun simulasyonu (Crown'a ya da sure sinirina kadar)."""
    rng = random.Random(seed)
    random.seed(seed)
    prof = Profile()
    milestones = {}
    while prof.time < max_hours * 3600:
        run = do_run(prof, rng, verbose=verbose)
        for f in run.bosses_killed:
            key = (prof.rebirths if run.death_reason != "gate" else prof.rebirths - 1, f)
        if prof.crown and stop_after_crown:
            break
    return prof


def summarize(prof):
    """Simulasyon profilinden ozet metrikleri (saatler, Boss basina run, oranlar) cikarir."""
    out = {}
    out["total_hours"] = prof.time / 3600
    out["runs"] = prof.runs
    # boss ilk kesim zamani (dongu 0 ve sonrasi)
    rows = []
    for (rb, f), t in sorted(prof.boss_kill_time.items()):
        rows.append(dict(rebirth=rb, floor=f, hours=round(t / 3600, 3), run=prof.boss_kill_run[(rb, f)]))
    out["boss_kills"] = rows
    npr = prof.nodes_bought_per_run
    out["runs_with_zero_nodes"] = sum(1 for x in npr if x == 0)
    return out


if __name__ == "__main__":
    t0 = _time.time()
    prof = simulate(seed=int(sys.argv[1]) if len(sys.argv) > 1 else 1, verbose=False)
    s = summarize(prof)
    print("sim wall time %.1fs" % (_time.time() - t0))
    print("TOTAL hours %.2f runs %d zero-node runs %d" % (s["total_hours"], s["runs"], s["runs_with_zero_nodes"]))
    last = None
    for r in s["boss_kills"]:
        if r["rebirth"] == 0 or r["floor"] > 90 + 10 * r["rebirth"]:
            print(r)

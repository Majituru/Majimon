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
                     PASSIVES, UPGRADE_LINES, WARES, WARE_BY_ID, NODES, NODE_BY_ID, REBIRTH_NODES, RARITIES, RARITY_BASE_WEIGHTS,
                     CARD_LUCK_1_DELTA, CARD_LUCK_2_DELTA, MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT, CARDS, CARD_BY_ID,
                     REGIONS, TARGETS, round_price)

# ===========================================================================
# 1) TEMEL FORMULLER (Godot: Formulas.gd)
# ===========================================================================

ENDLESS_SHIFT = 0   # = endless_asc_floors * Eternal Ascension seviyesi (do_run basinda ayarlanir)

def enemy_floor(F):
    """Dusman statlarinin hesaplandigi kat. Eternal Ascension egriyi 4L kat geri ceker, ama endless_enemy_floor_min'in
    altina cekmez; o katin altindaki katlar degismez (Crown oncesi Ascension 0'dir: kat = F)."""
    m = P["endless_enemy_floor_min"]
    if F > m:
        return max(m, F - ENDLESS_SHIFT)
    return F

def hp_base(F):
    """Normal dusman taban HP'si: hp_base * hp_growth^(enemy_floor-1)."""
    return P["hp_base"] * P["hp_growth"] ** (enemy_floor(F) - 1)

def dmg_base(F):
    """Normal dusman taban hasari (dusman katina gore); F200 ustunde endless_dmg_growth ile devam eder."""
    A = P["act2_last_floor"]
    ef = enemy_floor(F)
    if ef > A:
        return P["dmg_base"] * P["dmg_growth"] ** (A - 1) * P["endless_dmg_growth"] ** (ef - A)
    return P["dmg_base"] * P["dmg_growth"] ** (ef - 1)

def moncoin_base(F):
    """Gercek kattaki carpansiz On Sira MonCoin dusumu (MonCoinBase(F))."""
    return P["moncoin_base"] * P["moncoin_growth"] ** (F - 1)

def nodecoin_base(F, overflow=False):
    """Kat basina carpansiz NodeCoin; overflow=True ise Node Overflow egimi kullanilir."""
    g = P["nodecoin_growth_overflow"] if overflow else P["nodecoin_growth"]
    return P["nodecoin_base"] * g ** (F - 1)

def round_coin(x):
    """Fiyat yuvarlama (tam sayi kurali): coin_round_below altinda en yakin tam sayi (yarim yukari, en az 1); ustunde degismez."""
    if x < P["coin_round_below"]:
        return float(max(1, int(math.floor(x + 0.5))))
    return x

def round_stat(x):
    """Can / Stamina gibi havuzlar tam sayidir: en yakin tam sayi (yarim yukari, en az 1)."""
    return float(max(1, int(math.floor(x + 0.5))))

def roll_int(x, roll):
    """Agirlikli yuvarlama (tam sayi vurus/coin): x'in tam kismi, kesir kismi olasiligiyla +1 (roll: [0,1) rastgele sayi).
    Beklenen deger x'tir; boylece yuzde bonuslari kaybolmaz. x > 0 ise sonuc en az 1'dir (ekranda 0 vurus gorunmez)."""
    if x <= 0:
        return 0
    base = math.floor(x)
    n = base + (1 if roll < x - base else 0)
    return int(max(1, n))


def region_number(F):
    """Dongusel olmayan bolge numarasi: 1..20 (F200 ustu 20'de kalir). Stamina tuketimi ve element avantaji bunu kullanir."""
    return min((F - 1) // P["boss_every"] + 1, P["act2_last_floor"] // P["boss_every"])

def region_pos(F):
    """Kat basina duzgun zorluk (karar 13 Aralik 2026 (4), "difficulty must grow per floor, not in steps at region
    borders"): bolge sayaci, bolge ortasinda tam sayi (F5.5 = 0, F15.5 = 1 ...). Eski bolge basamaginin degeri bolgenin
    ortasina oturur (ortalama zorluk ayni), bolge basinda biraz az, sonunda biraz fazladir. F200 ustu (Endless)
    bolge 20'nin ortasinda kalir (eski region_number tavaninin aynisi)."""
    every = P["boss_every"]
    f = min(float(F), P["act2_last_floor"] - (every - 1) / 2.0)
    return (f - 1 - (every - 1) / 2.0) / every


def horde_members(F):
    """Kat yuvasi basina ortalama suru uyesi (surekli): 1 + horde_per_region x region_pos, en az 1, en cok horde_max."""
    return min(P["horde_max"], max(1.0, 1.0 + P["horde_per_region"] * region_pos(F)))


def horde_size(F, i=0):
    """Suru (GDD 2.3): kat yuvasi i'nin paket boyu (tam sayi). Ortalama horde_members(F); kesir payi yuvalara dagilir
    (yuva i, ((37 i) mod 100) / 100 kaydirmasiyla yukari yuvarlanir), boylece katin canavar sayisi her katta biraz artar.
    Paketin cani bir havuzdur (tek canavar x pack_hp_mult), uyeler esit pay tasir ve tek tek duser (her biri coin'in
    payini oder; paketin coin'i tek canavarinki kadardir); paket son uyesi dusene dek tek canavar gibi vurur."""
    return int(min(P["horde_max"], math.floor(horde_members(F) + ((37 * int(i)) % 100) / 100.0)))


def horde_hp_mult(F):
    """Suru can carpani (Denge v5, GDD 2.3): max(1, ortalama uye x horde_member_hp), kat basina surekli. Boss bunun
    boss_horde_share ussuyle buyur (13 Aralik 2026 (13)). Coin degismez (paket katin coin'ini uyelerine boler)."""
    return max(1.0, horde_members(F) * P["horde_member_hp"])


def act2_steps(F):
    """Act 2 basamagi (surekli, karar 13 Aralik 2026 (4)): F100'e dek 0, sonra kat basina 0.1 (F110 = 1, F200 = 10;
    Boss katlarinda eski tam sayi basamakla ayni), en cok boss_act2_steps_max."""
    return min(float(P["boss_act2_steps_max"]), max(0.0, (F - P["act1_last_floor"]) / P["boss_every"]))


def mouse_floor_area(F):
    """Mouse'un yerlesik alani (karar 13 Aralik 2026 (6), MC Round 3): region_pos(F) mouse_area_from_pos'u gecince bolge
    basina mouse_area_per_region, en cok mouse_area_max. Mouse alan carpani = mult(mouse_area_pct) x (1 + bu); 0'in
    ustunde vurus alana doner (Blast Radius'suz da)."""
    return min(P["mouse_area_max"], max(0.0, P["mouse_area_per_region"] * (region_pos(F) - P["mouse_area_from_pos"])))


def act2_ward(F):
    """Elemental Ward (Denge v5, GDD 3.1): Act 2 canavarlari Fusion olmayan Majimon'un hasarini act2_steps(F) x
    act2_ward_per_region azaltir (en cok act2_ward_max); Fusion ve Mouse tam vurur. Act 1'de 1."""
    return 1.0 - min(P["act2_ward_max"], P["act2_ward_per_region"] * act2_steps(F))


def threat(F, top):
    """Normal canavarlarin tehdit rampasi (Round 56 C): threat_from_floor'a kadar 1, threat_span_floors kat boyunca
    dogrusal olarak `top`'a cikar, sonra sabit kalir."""
    k = min(1.0, max(0.0, (F - P["threat_from_floor"]) / float(P["threat_span_floors"])))
    return 1.0 + (top - 1.0) * k


def threat_hp(F):
    """Kat akisindaki canavarlarin can carpani (tehdit rampasi; Boss'ta yok)."""
    return threat(F, P["threat_hp_mult"])


def threat_dmg(F):
    """Kat akisindaki canavarlarin hasar carpani (tehdit rampasi; Boss'ta yok)."""
    return threat(F, P["threat_dmg_mult"])


def pack_hp_mult(F):
    """Kat paketinin can carpani: suru carpani x act2_wave_growth^act2_steps(F) x threat_hp(F) (Boss'larda
    boss_act2_mult; tehdit rampasi Boss'a islemez)."""
    return horde_hp_mult(F) * P["act2_wave_growth"] ** act2_steps(F) * threat_hp(F)


def stamina_drain(F):
    """Saniyelik taban Stamina tuketimi (kat basina, karar 13 Aralik 2026 (4)): dogrusal kisim stamina_drain_base +
    stamina_drain_per_floor x (F - 1) ile ustel kisim stamina_drain_r2 x stamina_drain_growth^(region_pos - 1)'in
    buyugu (ustel kisim bolge 2'nin ortasindan itibaren; eski bolge degerleri bolge ortasina oturur). F200 ustu sabit."""
    lin = P["stamina_drain_base"] + P["stamina_drain_per_floor"] * (min(float(F), P["act2_last_floor"]) - 1)
    x = region_pos(F)
    expo = P["stamina_drain_r2"] * P["stamina_drain_growth"] ** (x - 1) if x >= 1 else 0.0
    return max(lin, expo) * stamina_late_mult(F)


def stamina_late_mult(F):
    """Gec Act 1'in ek Stamina tuketimi (Round 56 C): F stamina_late_from'dan act1_last_floor'a kadar
    x stamina_late_growth^((F - from) / 10); sonra stamina_late_fade_floors kat icinde ustel olarak 1'e doner."""
    lf, g, last = P["stamina_late_from"], P["stamina_late_growth"], P["act1_last_floor"]
    if F <= lf:
        return 1.0
    if F <= last:
        return g ** ((F - lf) / 10.0)
    top = g ** ((last - lf) / 10.0)
    return max(1.0, top ** (1.0 - (F - last) / float(P["stamina_late_fade_floors"])))

def max_stamina(stamina_add, stamina_mult, steps):
    """Max Stamina = round((stamina_base + duz ek) x yuzde carpani x stamina_step_mult^basamak)."""
    return round_stat((P["stamina_base"] + stamina_add) * stamina_mult * P["stamina_step_mult"] ** steps)

def stamina_steps(record_boss):
    """Max Stamina basamagi: Rekor Boss stamina_step_from_boss'tan itibaren her Region Boss icin 1 (en cok stamina_step_max).
    Act 1'de 0'dir (yalnizca Node'lar); Act 2'de kesilen her Boss siradaki bolgenin tuketim artisini karsilar."""
    every = P["boss_every"]
    return int(max(0, min(P["stamina_step_max"], (record_boss - P["stamina_step_from_boss"]) // every + 1)))


def crowd_hit_mult(n):
    """Saldiran sinir (13 Aralik 2026 (15), MC Round 18): kahramana ayni anda n canavar vuruyorsa ilk attacker_cap tam,
    fazlasi attacker_extra_share vurur; her vurus ortalama carpanla olceklenir (Godot CombatSim.enemy_attacks ayni)."""
    cap = P["attacker_cap"]
    if n <= cap:
        return 1.0
    return (cap + P["attacker_extra_share"] * (n - cap)) / n


def armor_reduction(pts, max_hp, hit, cap):
    """Armor (GDD 3.5, karar 12 Aralik 2026 (3)): vuruslarin kesilen payi = A / (A + armor_k x hit / Max HP), en cok cap
    (her vurusun en az %(1 - cap)'i hep gecer). A = armor puani (0.05 = "Armor +5"); hit = katin olagan vurusu
    (floor_hit). Dusman hasari bolgeyle buyudukce ayni Armor daha az keser; can yatirimi Armor'u yeniden guclendirir."""
    if pts <= 0.0:
        return 0.0
    if hit <= 0.0:
        return cap
    # MC Round 5: en az puanin armor_floor_share kati (gec katlarda Armor etkisiz kalmasin)
    return min(cap, max(P["armor_floor_share"] * pts, pts / (pts + P["armor_k"] * hit / max(1.0, max_hp))))


def floor_hit(F, rebirths):
    """Katin olagan vurusu (Armor'un olcusu): On Sira taban hasari x Rebirth dusman carpani (Godot RunManager.floor_hit)."""
    return dmg_base(F) * rebirth_enemy_dmg_mult(rebirths)


def start_ramp(floor, start_floor, cut):
    """Bolge basindan baslayan run'in rampasi (karar 13 Aralik 2026): F1 ustundeki bir bolge basindan baslayan run'in
    ilk start_ramp_floors katinda carpan 1 - cut x (n - k) / n (k = kat - baslangic; sonra 1). Canavar cani ve hasari
    start_ramp_cut, Stamina tuketimi start_ramp_drain_cut ile."""
    k = int(floor) - int(start_floor)
    n = int(P["start_ramp_floors"])
    if start_floor <= 1 or (int(start_floor) - 1) % P["boss_every"] != 0 or k < 0 or k >= n:
        return 1.0
    return 1.0 - cut * (n - k) / n


def run_fatigue_mult(floor, start_floor):
    """Run Yorgunlugu (karar 12 Aralik 2026 (5): "even the best build should end by ~15 min"): run icinde girilen her
    yeni bolgede Stamina tuketimi ayrica x run_fatigue (run'in ilk bolgesinde x1)."""
    k = (int(floor) - 1) // P["boss_every"] - (int(start_floor) - 1) // P["boss_every"]
    return P["run_fatigue"] ** max(0, k)


def late_fatigue_mult(run_seconds):
    """Gec Yorgunluk (karar 12 Aralik 2026 (5): "Hard cap: even the best build should end by ~15 min"): run
    late_fatigue_start_s'yi gecince Stamina tuketimi her late_fatigue_double_s'de iki katina cikar (oncesinde x1).
    Bolge tabanli Run Yorgunlugu Max Stamina'si cok buyuk, katlari yavas gecen build'leri durdurmuyordu."""
    over = max(0.0, float(run_seconds) - P["late_fatigue_start_s"])
    return 2.0 ** (over / P["late_fatigue_double_s"])


def late_fatigue_area(t0, seconds):
    """Run saati t0'dan seconds boyunca Gec Yorgunluk carpaninin integrali (sn): bu aralikta harcanan Stamina =
    taban tuketim x bu. Godot tuketimi her adimda o anki carpanla harcar; sim bir kat / Boss savasini tek seferde
    sayar, bu yuzden carpanin aralik icindeki artisi integralle hesaplanir."""
    T, D = P["late_fatigue_start_s"], P["late_fatigue_double_s"]
    t1 = t0 + seconds
    flat = max(0.0, min(t1, T) - t0)
    a = max(t0, T)
    if t1 <= a:
        return flat
    return flat + (2.0 ** ((t1 - T) / D) - 2.0 ** ((a - T) / D)) * D / math.log(2.0)


def late_fatigue_seconds(t0, budget):
    """late_fatigue_area'nin tersi: run saati t0'dan baslayip Gec Yorgunlukla 'budget' sn'lik taban tuketimi
    (Stamina / taban tuketim) bitiren sure."""
    T, D = P["late_fatigue_start_s"], P["late_fatigue_double_s"]
    base, m0 = 0.0, 2.0 ** (max(0.0, t0 - T) / D)
    if t0 < T:
        if budget <= T - t0:
            return budget
        budget -= T - t0
        base, m0 = T - t0, 1.0
    return base + D * math.log2(1.0 + budget * math.log(2.0) / (D * m0))


def overrun_window(F):
    """Overrun penceresi (sn): Act 1-2'de overrun_s, Endless'ta (F200 ustu) endless_overrun_s (karar 12 Aralik 2026 (7))."""
    return P["endless_overrun_s"] if F > P["act2_last_floor"] else P["overrun_s"]


def stamina_drain_mult(pct_mult):
    """Stamina tuketim carpani (Node'lar): en az stamina_drain_min_mult."""
    return max(P["stamina_drain_min_mult"], pct_mult)

def region_advantage(F):
    """Bolge element avantaji (kat basina surekli, karar 13 Aralik 2026 (4)): region_advantage_bonus +
    region_advantage_step x (region_pos - (tier - 1) / 2) / tier, 0 ile 3 arasinda (eski basamak degeri her
    region_advantage_tier bolgelik dilimin ortasina oturur; F200 ustu sabit)."""
    tier = P["region_advantage_tier"]
    steps = min(3.0, max(0.0, (region_pos(F) - (tier - 1) / 2.0) / tier))
    return P["region_advantage_bonus"] + P["region_advantage_step"] * steps

def enemy_hp(F, role_mult):
    """Bir dusmanin tam sayi cani: round(HP(F) x rol carpani), en az 1."""
    return round_stat(hp_base(F) * role_mult)

def hero_max_hp(hp_add, vitality_level, hp_mult):
    """Hero Max HP = round((hero_base_hp + duz ek) x V(L) x yuzde carpani)."""
    return round_stat((P["hero_base_hp"] + hp_add) * upg_hp_mult(vitality_level) * hp_mult)

def rebirth_rights(rebirths, record_boss):
    """Biriken Rebirth hakki (GDD 7.1): bu dongude kesilen Rebirth basamagi Boss'lari (F100, F110 ... F190) eksi
    yapilmis Rebirth sayisi. Basamak Boss'u kesilince run durmaz; haklar Rebirth yapilinca hepsi birden kullanilir."""
    first, step = P["act1_last_floor"], P["boss_every"]
    if record_boss < first:
        return 0
    steps = (P["act2_last_floor"] - first) // step
    return max(0, min(steps, (record_boss - first) // step + 1) - rebirths)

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

def boss_act2_mult(F):
    """Act 2 Boss dayanikliligi: x boss_act2_growth^act2_steps(F) (F110 = 1 basamak ... F200 = 10; Endless'ta F200
    degerinde kalir, Act 1'de 1)."""
    return P["boss_act2_growth"] ** act2_steps(F)


def boss_calm_s(F):
    """Boss'un sakin acilis evresi (Round 56 B, karar 28 Aralik 2026): savasin ilk bu kadar saniyesinde Boss yalnizca
    duz vurur; yetenek sayaclari ve yuklu saldiri bu an baslar, Boss gorunur sekilde Ofke'ye girer. boss_calm_s,
    bolge boss_calm_from_region'dan sonra bolge basina boss_calm_step_s kisalir, en az boss_calm_min_s."""
    over = max(0, region_number(F) - int(P["boss_calm_from_region"]))
    return max(P["boss_calm_min_s"], P["boss_calm_s"] - P["boss_calm_step_s"] * over)


def boss_hp(F):
    """Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan) x Act 2 carpani x suru carpani^boss_horde_share
    (13 Aralik 2026 (13), MC Round 14/14b: Boss tek govdedir; tam suru carpani tek hedef hasarini cezalandiriyordu)."""
    m = P["boss_hp_mult"] * (P["milestone_boss_hp_mult"] if is_milestone_floor(F) else 1.0) * boss_hp_region(F)
    return round_stat(hp_base(F) * m * boss_act2_mult(F) * horde_hp_mult(F) ** P["boss_horde_share"])


def boss_hp_region(F):
    """Act 1 Region Boss'unun bolge can carpani (Round 56 C): boss_hp_act1[bolge - 1], F act1_last_floor'a kadar;
    Act 2 ve Endless'ta 1."""
    if F > P["act1_last_floor"]:
        return 1.0
    return P["boss_hp_act1"][min(len(P["boss_hp_act1"]), max(1, (F - 1) // P["boss_every"] + 1)) - 1]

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
    """Realm Upgrade satirinin (L+1). seviyesinin fiyati (L = mevcut seviye; round_coin ile tam sayi). Tavan serttir
    (Round 47 F): tavandaki satir alinmaz (spend / Godot Spending.at_cap), fiyat tavandan etkilenmez."""
    growth = UPGRADE_LINES[line].get("growth", P["upgrade_cost_growth"])     # Skill Mastery'nin kendi carpani vardir
    return round_coin(UPGRADE_LINES[line]["base_cost"] * growth ** L)

def skill_mastery_mult(L):
    """Skill Mastery (sk:<sinif>) egrisi: o sinifin skill hasari x(1 + bonus x L)."""
    return 1 + P["skill_mastery_bonus"] * L

def shop_floor(F):
    """Bu katin sonunda Tuccar gelir mi (savasilan katlarda; F5, F15, ...)."""
    return F % int(P["shop_every_floors"]) == int(P["shop_floor_offset"])

def shop_price_scale(F):
    """Tuccar fiyatinin kat olcegi (karar 13 Aralik 2026 (6)): shop_price_floors kat sayisi bolge sayaci basina
    shop_price_floors_step azalir, en az shop_price_floors_min; teklifin unit'i bu oranla carpilir (F5'te 1)."""
    floors = max(P["shop_price_floors_min"], P["shop_price_floors"] - P["shop_price_floors_step"] * max(0.0, region_pos(F)))
    return floors / P["shop_price_floors"]

def ware_price(unit, price, count):
    """Tuccar malinin fiyati: unit = teklifin geldigi katin toplam MonCoin geliri; count = bu run'da ayni maldan alinan."""
    return round_coin(unit * P["shop_price_floors"] * price * P["shop_price_growth"] ** count)

def class_power_cost(cid, L, mult=1.0):
    """MajiMon Power satiri (cp:<sinif>) fiyati (kullanici hata listesi #4, 13 Aralik 2026 (16)): taban x sinifin price'i,
    buyume upgrade_cost_growth x price_step^class_power_growth_share (Godot Spending.price)."""
    c = CLASS_BY_ID[cid]
    g = class_power_growth(c["price_step"])
    return round_coin(UPGRADE_LINES["class_power"]["base_cost"] * c["price"] * mult * g ** L)


def class_power_growth(step):
    """MajiMon Power satirinin kendi fiyat buyumesi: upgrade_cost_growth x price_step^class_power_growth_share."""
    return P["upgrade_cost_growth"] * step ** P["class_power_growth_share"]


def auto_strike_rate(level, speed_all=1.0):
    """Auto-Strike vurus/sn: adim x (1 + seviye) x Attack Speed, tavan normal oyuncu hizinin auto_strike_max_mult kati."""
    if level <= 0:
        return 0.0
    return min(P["mouse_normal_cps"] * P["auto_strike_max_mult"], P["auto_strike_step"] * (1 + level) * speed_all)

def mouse_rate(level, speed_all=1.0):
    """Beklenen Mouse vurus/sn: oyuncu elle tiklar (normal hiz x isabet); Auto-Strike bunu gecince o sayilir."""
    return max(P["mouse_normal_cps"] * P["manual_click_efficiency"], auto_strike_rate(level, speed_all))

def class_units(L):
    """Round 47 A (karar 17 Aralik 2026): sinif basina tek MajiMon, alim yok. Eski ordunun birim sayisinin yerini MajiMon
    Power seviyesinden gelen birim esdegeri alir: 1 + cp_unit_coef x L^cp_unit_exp (L0'da 1)."""
    return 1.0 + P["cp_unit_coef"] * max(0, L) ** P["cp_unit_exp"]

def evolve_row_mult(L):
    """Evolved satirin carpani (Round 56 E): TOPLAM MajiMon Power seviyesinin her 10'unda x evolve_row_growth."""
    return P["evolve_row_growth"] ** (max(0, L) / 10.0)

def evolved_units(L):
    """Evolved formun birim esdegeri (Round 56 E, karar 28 Aralik 2026): Evolve tek alimdir, yildiz yok. Guc yalnizca
    TOPLAM seviyenin fonksiyonudur (ne zaman Evolve edildigine bakmaz): class_units(L) x evolve_power_mult x evolve_row_mult(L)."""
    return class_units(L) * P["evolve_power_mult"] * evolve_row_mult(L)

def fusion_units(L):
    """Fusion Power satirinin (fp:<tarif>) carpani (Round 56 E): 1 + fp_unit_coef x L^fp_unit_exp (L0'da 1). Fusion'in gucu =
    bu carpan x uc parcasinin (NovajiMon + iki Evolved) o anki birim esdegeri; parcalar harcanmaz."""
    return 1.0 + P["fp_unit_coef"] * max(0, L) ** P["fp_unit_exp"]

def evolve_cost(F, density, price=1.0, cost_mult=1.0):
    """Evolve'un MonCoin fiyati (Round 56 E: tek alim, yildiz asamasi yok): o katin evolve_cost_floors katlik MonCoin
    geliri x sinifin price'i x carpan (Rebirth MonCoin carpani, Merge Mastery)."""
    return round_coin(head_start_moncoin(F, density, P["evolve_cost_floors"]) * price * cost_mult)

def fusion_power_cost(F, density, L, cost_mult=1.0):
    """Fusion Power satirinin (fp:<tarif>) (L+1). seviyesinin fiyati (Round 56 E): baslangic katinin fp_cost_floors katlik
    geliri x fp_cost_growth^L x carpan. Tavansizdir: Act 2'de MonCoin'in cikisi (eski ★ asamalarinin yerine)."""
    return round_coin(head_start_moncoin(F, density, P["fp_cost_floors"]) * P["fp_cost_growth"] ** L * cost_mult)

def fusion_cost(F, density, cost_mult=1.0):
    """Bir Fusion tarifinin MonCoin fiyati (Round 56 E: tarif basina tek alim): o katin fusion_cost_floors katlik geliri."""
    return round_coin(head_start_moncoin(F, density, P["fusion_cost_floors"]) * cost_mult)

def class_slot(order, cid):
    """Bir element sinifinin fiyat yuvasi (Round 56 D): kacinci acildigi (0 = ilk); acilmamissa siradaki yuva.
    order = profilin sinif alim sirasi. En cok slot_passive_nc'nin son yuvasi."""
    k = list(order).index(cid) if cid in order else len(order)
    return min(k, len(P["slot_passive_nc"]) - 1)


def node_slot_cost(kind, slot, L=1):
    """Yuva fiyatli Node'un NodeCoin fiyati (Round 56 D): kind = unlock (NodeCoin ucreti; 1 MutateCoin ayrica) / passive /
    affinity (L = seviye) / evo_start; slot = class_slot."""
    row = P["slot_%s_nc" % kind][slot]
    return float(row[L - 1] if kind == "affinity" else row)


def node_level_cost(node, L, order=()):
    """L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi).
    Node'un kendi para biriminde: MutateCoin Node'u 1 MC (Unlock'un NodeCoin ucreti icin node_nc_fee); element sinifinin
    Passive / Affinity / Evolved Start Node'lari alim sirasina (order) gore fiyatlanir."""
    if node["currency"] == "mc":
        return 1
    if node.get("slot"):
        return node_slot_cost(node["slot"][0], class_slot(order, node["slot"][1]), L)
    return node["costs"][L - 1]


def node_nc_fee(node, order=()):
    """Unlock Node'unun MutateCoin'e EK NodeCoin ucreti (Round 56 D): k. acilan sinif slot_unlock_nc[k]; baska Node'da 0."""
    if node.get("slot") and node["slot"][0] == "unlock":
        return node_slot_cost("unlock", class_slot(order, node["slot"][1]))
    return 0.0

def floor_slots(density=0):
    """Katin canavar yuvasi (karar 10 Aralik 2026 (5): dalga yok, kat tek akistir): floor_slots + density_slots x Crowd Density."""
    return int(P["floor_slots"] + P["density_slots"] * density)


def floor_coin_units(density=0, F=999, count=None):
    """Katin ilk `count` yuvasinin (varsayilan hepsi) toplam coin carpani (Front = 1.0). Yuva i'nin rolu
    WAVE_PATTERN[(3i) mod 10]; rol acilis katindan once Ön Sıra; Sürü yuvasi swarm_group_size paket."""
    tot = 0.0
    n = floor_slots(density) if count is None else min(count, floor_slots(density))
    for i in range(n):
        role = slot_role(i, F)
        r = ENEMY_ROLES[role]
        cnt = P["swarm_group_size"] if role == "swarm" else 1
        tot += r["coin"] * cnt
    return tot


def map_spawn_distance(F):
    """Haritanin dogus mesafesi (GDD 2.3): ilk haritalar kucuk, canavar yakindan gelir; bolge basina buyur, tavanli."""
    return min(P["map_spawn_max_px"], P["map_spawn_base_px"] + P["map_spawn_step_px"] * (region_number(F) - 1))


def map_cap(F):
    """Haritanin kapasitesi (GDD 2.3): sahnede ayni anda en cok bu kadar paket; fazlasi kapida bekler (Boss'ta sinir yok).
    Kat basina: round(map_cap_base + map_cap_step x region_pos), en az map_cap_base, en cok map_cap_max."""
    return int(min(P["map_cap_max"], max(P["map_cap_base"], math.floor(P["map_cap_base"] + P["map_cap_step"] * region_pos(F) + 0.5))))


def map_speed_mult(F):
    """Haritanin hiz carpani (GDD 2.3, karar 10 Aralik 2026 (7)): canavar her haritayi ayni surede gecer; buyuyen haritada
    hizi dogus mesafesi / map_spawn_base_px kadar artar (1. bolge 1)."""
    return map_spawn_distance(F) / P["map_spawn_base_px"]


def slot_role(i, F):
    """Yuva i'nin rolu: WAVE_PATTERN[(3i) mod 10]; rol acilis katindan once Ön Sıra."""
    role = WAVE_PATTERN[(3 * i) % 10]
    return "front" if F < ROLE_UNLOCK_FLOOR[role] else role


def group_size(F, n_slots):
    """Kalabalik akis (GDD 2.3, karar 10 Aralik 2026 (7)): bir grubun yuva sayisi = ceil(yuva / floor_groups(F)) (grup
    sayisi kat basina artar, 13 Aralik 2026 (4); kat suresini grup sayisi x haritayi gecis suresi belirler); ilk katlarda
    grup kucuk baslar (en cok group_first + F - 1). En az 1."""
    groups = floor_groups(F)
    G = -(-int(n_slots) // int(groups))
    return int(max(1, min(G, P["group_first"] + F - 1)))


def floor_groups(F):
    """Katin grup sayisi (karar 13 Aralik 2026 (4)): F1'de floor_groups, kat basina esit artarak bolge dense_from_region'in
    ilk katinda floor_groups_dense (yuvarlanir); Endless (F200 ustu) floor_groups (karar 12 Aralik 2026 (7))."""
    if F > P["act2_last_floor"]:
        return int(P["floor_groups"])
    span = P["boss_every"] * (P["dense_from_region"] - 1)
    x = min(1.0, max(0.0, (F - 1) / span))
    return int(math.floor(P["floor_groups"] + (P["floor_groups_dense"] - P["floor_groups"]) * x + 0.5))


def slot_spawn_s(i, F, n_slots):
    """Yuva i'nin kat basindan ortalama doğuş zamani (GDD 2.3, Round 47: rastgele dogus, grup yok): grup k = i // grup
    boyu, k x group_every_s'den baslayan pencereye esit aralikla yayilir (yuva j penceresinin ortasi). Oyun her govdeyi
    bu ortalamanin cevresinde spawn_jitter payi kadar rastgele kaydirir; Sürü govdeleri de yuvanin araligina yayilir."""
    G = group_size(F, n_slots)
    k, j = divmod(int(i), G)
    return k * P["group_every_s"] + (j + 0.5) * P["group_every_s"] / G


def top_start_floor(record_boss):
    """En yuksek baslangic kati (GDD 2.4, karar 12 Aralik 2026 (3): "bitirilen region'lar tekrar oynatilmasin"):
    bu dongude oynanarak kesilen en yuksek Boss'un ARDINDAKI bolgenin ilk kati (F10 -> F11, F50 -> F51); Boss yoksa F1."""
    every = P["boss_every"]
    return max(1, (int(record_boss) // every) * every + 1)


def head_start_moncoin(F, density, floors):
    """Head Start (GDD 6): run'in baslangic katinin `floors` katlik MonCoin geliri (carpanlardan once)."""
    return moncoin_base(F) * floor_coin_units(density, F) * floors



def rebirth_enemy_dmg_mult(rebirths):
    """Rebirth basina dusman hasari: x rebirth_enemy_dmg_mult^R (R0'da 1). Rebirth'in MonCoin carpani ana karakterin
    canini buyutur; dusman hasari da onunla buyur, yoksa Act 2'de hicbir dusman can yakamaz."""
    return P["rebirth_enemy_dmg_mult"] ** max(0, rebirths)


def with_hands(pw, profile, boss=False):
    """Savas gucune oyuncunun ELLE yaptigi seylerin ortalama etkisini ekler (sim oyuncusu: sim_interrupt kesme orani).
    compute_power'a dokunmaz: Godot'un Army.expected aynasi elsiz gucu olcer. Ana karakterin Q/W/E yetenekleri
    17 Aralik 2026'da kalkti (Round 47).
      Boss : kesilen yuklu saldiri -> sersemleme (hasar bonusu, sure / periyot); kesilmeyen -> Max HP payi hasar.
             Round 56 B: yuklu saldiri sakin evreden sonra basladigi icin bu etki guce gomulmez; boss_hands onu
             fight'a "su saniyeden sonra" diye verir."""
    return dict(pw)


def boss_hands(pw, F):
    """Boss'un yuklu saldirisinin ortalama etkisi (sim oyuncusu sim_interrupt kadarini keser): (baslangic sn, Boss'un
    aldigi hasar carpani, ana karakterin sn basina kaybi). Ilk yuklu saldiri sakin evre + boss_charge_first_s'de
    yuklenir, boss_charge_s sonra sonuclanir; ondan once etki yoktur (Round 56 B)."""
    hit = P["sim_interrupt"]
    m = 1.0 + P["boss_stagger_bonus"] * P["boss_stagger_s"] / P["boss_charge_every_s"] * hit
    drain = (1.0 - hit) * P["boss_charge_hp_pct"] * pw["max_hp"] / P["boss_charge_every_s"]
    return boss_calm_s(F) + P["boss_charge_first_s"] + P["boss_charge_s"], m, drain


def chest_bonus():
    """Savasilan bir katin sandiktan gelen ortalama ek coin payi (sim oyuncusu sim_chest_collect kadarini toplar)."""
    return P["chest_chance"] * P["chest_floor_share"] * P["sim_chest_collect"]


RESOLVE_LOST = ("exhausted", "dead", "stall", "boss_dead", "boss_stall")   # yenilgiyle biten run'lar (Retreat, kapi, Crown degil)


def resolve_bonus(stacks):
    """Resolve yukunun hasar / Max HP / Max Stamina payi (GDD 2.4): ilk resolve_late_from yuk resolve_per_stack, sonraki
    her yuk resolve_late_per_stack verir (MC Round 29: 3. yenilgiden sonra her deneme belirgin guclenir)."""
    first = min(stacks, int(P["resolve_late_from"]))
    return P["resolve_per_stack"] * first + P["resolve_late_per_stack"] * max(0, stacks - first)


def resolve_after_run(resolve, new_boss, lost):
    """Run bitince Resolve yuku (GDD 2.4): bu run'da yeni bir Region Boss kesildiyse yariya iner (asagi yuvarlanir;
    kullanici karari 13 Aralik 2026 (14), once 0); run yenilgiyle (olum, yorulma) bittiyse +1 (en cok resolve_max);
    Retreat, kapi, Crown ve kat siniri degistirmez."""
    if new_boss:
        return resolve // 2
    if lost:
        return min(int(P["resolve_max"]), resolve + 1)
    return resolve


def trail_count(slots, trail_thin):
    """Trail Memory ile gecilmis bir katin canavar yuvasi: round_half_up(yuva x (1 - azaltma)), azaltma tavanli."""
    thin = min(max(0.0, trail_thin), P["trail_thin_cap"])
    return max(1, int(math.floor(slots * (1.0 - thin) + 0.5 + 1e-9)))


def boss_floor_count(F, count):
    """Boss katinda Boss'tan onceki akis (karar 13 Aralik 2026 (11)): yuvalarin boss_floor_stream'i (en az 1); diger katlar ayni."""
    if not is_boss_floor(F):
        return count
    return max(1, int(math.floor(count * P["boss_floor_stream"] + 0.5 + 1e-9)))


def trail_coin_scale(density, F, count):
    """Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i butun yuvalardaki ile ayni kalir."""
    if count >= floor_slots(density):
        return 1.0
    return floor_coin_units(density, F) / floor_coin_units(density, F, count)


# ===========================================================================
# 2) PROFIL ve RUN DURUMU
# ===========================================================================
class Profile:
    def __init__(self):
        self.nodes = {}            # id -> level
        self.order = []            # element siniflarinin acilma sirasi (Round 56 D: Node fiyat yuvasi)
        self.nc = 0.0
        self.mc = 0
        self.rc = 0
        self.rc_earned = 0
        self.rebirths = 0
        self.resolve = 0             # Resolve yuku: yeni Region Boss kesilmeden biten run sayisi (tavanli)
        self.resolve_new_boss = False   # bu run'da yeni Region Boss kesildi (run sonunda Resolve yariya iner)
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
        self.boss_fights = []         # (rebirth, kat, sonuc, sure, kalan can orani) - denge olcumu
        self.last_reason = None       # son run'in bitis nedeni (sim oyuncusunun Node onceligi buna bakar)
        self.start_drop = 0           # sim oyuncusu: en yuksek baslangicin kac bolge altindan baslar (baslangicta tikaninca)
        self.cycle_cleared = 0        # bu dongude bir run'da oynanarak gecilen (kesilen ya da Boss Pass) en yuksek Boss kati
        self.policy = "planned"       # Node alim politikasi (NODE_POLICIES); playtest.py farkli oyuncu tiplerini dener
        self.policy_rng = random.Random(0)

    def record_boss(self):
        """Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir."""
        return max(self.boss_killed_cycle) if self.boss_killed_cycle else 0

    def lv(self, nid):
        """Node seviyesi (alinmamissa 0)."""
        return self.nodes.get(nid, 0)

    def max_floor(self):
        """Cikilabilecek en yuksek kat: ilk Rebirth'e kadar Act 1 sonu (F100), sonra Act 2 sonu (F200), Crown ile F999.
        Act 2'de Rebirth basina kat siniri yoktur (karar 9 Aralik 2026)."""
        if self.crown:
            return P["endless_last_floor"]
        return P["act1_last_floor"] if self.rebirths == 0 else P["act2_last_floor"]

    def gate_floor(self):
        """Siradaki Rebirth basamagi: Boss'u kesilince 1 Rebirth hakki veren kat (100 + 10*R). Yalniz R0'da (F100,
        Act 1 sonu) run'i bitirir; Act 2'de run surer."""
        return P["act1_last_floor"] + P["boss_every"] * self.rebirths

    def rebirth_rights(self):
        """Bu dongude biriken, henuz kullanilmamis Rebirth hakki."""
        return rebirth_rights(self.rebirths, max(self.boss_killed_cycle) if self.boss_killed_cycle else 0)


class RunState:
    def __init__(self, start_floor):
        self.floor = start_floor
        self.start_floor = start_floor
        self.moncoin = 0.0
        self.upg = {}                # line key -> level ("mouse_attack","hero_vitality","cp:<c>","pas:<e>","sk:<c>")
        self.wares = {}              # Tuccardan alinan mallar: id -> adet (run boyu bonus)
        self.shop = None             # acik Tuccar teklifi: dict(floor, wares=[id..], unit) ya da None
        self.shop_bank = 0.0         # sim: acik teklif icin biriktirilen MonCoin
        self.wallet_seen = 0.0       # sim: son harcama cagrisinin sonundaki cuzdan (gelir = fark)
        self.base = {c["id"]: 0 for c in CLASSES}       # 1 = sinifin tek MajiMon'u temel formda sahnede (Round 47 A)
        self.evolved = {c["id"]: 0 for c in CLASSES}    # 1 = Evolved formda (Round 56 E: tek alim, yildiz yok)
        self.evo_base = {}           # sinif -> Evolve anindaki Power seviyesi (yalnizca satir yazisi icin; guc toplam seviyeden)
        self.fusions = {}            # (e1,e2) -> 1: alinmis tarif (parcalar harcanmaz); gucu fp:<e1>+<e2> satirindan
        self.cards = {}              # id -> stacks
        self.hero_hp = None
        self.second_wind_used = False
        self.kills = 0
        self.shops = 0             # bu run'da gelen tuccar sayisi (ilki shop_first_mult ile satar)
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
        self.overrun_floors = 0      # ezici gucle (Overrun) aninda dusen katlar
        self.wave_s = [0.0, 0.0, 0.0, 0.0]   # kat savaslarinda gecen sure: <5 sn, 5-15 sn, 15-40 sn, >40 sn surenler
        self.wave_n = [0, 0, 0, 0]
        self.bosses_passed = 0       # Boss Pass ile gecilen Boss sayisi
        self.reclimb_time = None     # Rekor Boss'un ustune (yeni kata) ulasma suresi (sn)
        self.resolve = 0             # run basindaki Resolve yuku (profile.resolve)
        self.empty_start = False     # Round 58: run bolge basindan 0 MonCoin ile basladi (rampa start_ramp_cut_empty ile)
        self.pending_cards = 0       # Kart Kilometre Tasi ile biriken, henuz secilmemis kart haklari
        self.cards_unpicked = 0      # run bittiginde secilmeden kalan kart haklari
        self.stamina = 0.0           # kalan Stamina (run basinda Max Stamina)
        self.stamina_max = 0.0
        self.new_time = 0.0          # yeni katlarda (Rekor Boss ustu) gecen sure
        self.buys = 0                # run ici satin alma sayisi (Upgrade, birim, Evolve, Fusion)
        self.buy_log = []            # (run saniyesi, kat): en az bir alim yapilan anlar (alimsiz sure olcumu)
        self.skill_t = {}            # Majimon yetenek sayaclari: form anahtari -> son atistan beri gecen sn (Godot Army skill_t)
        self.skill_idle = 0.0        # son savastan beri sahnede dusman olmadan gecen sure (kat gecisi: sayaclar dolar)


# ===========================================================================
# 3) STAT TOPLAMA (Godot: StatSystem.gd)
#    - "pct" statlar: ayni kaynakta TOPLANIR, farkli kaynaklar CARPILIR: prod(1+sum_k)
#    - "add" statlar: duz toplanir
# ===========================================================================
PCT_STATS_PREFIX = ("stamina_pct", "stamina_drain_pct", "mouse_dmg_pct", "majimon_dmg_pct", "class_dmg_pct", "element_dmg_pct", "class_speed_pct", "speed_all_pct",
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
        if run.base[cid] > 0 or run.evolved[cid] > 0:
            s.add(cid)
    for (e1, e2) in run.fusions:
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
        k_node = 1.0
        if n["needs"] or n["per_class"]:
            here = present_classes(run)
            if any(c not in here for c in n["needs"]):
                continue                     # sinif bagi: iki sinif da sahnede degilse etkisiz
            if n["per_class"]:
                k_node = len(here)           # Kinship: sahnedeki farkli sinif sayisi
        for stat, v in n["effects"]:
            st.put("node:" + nid, stat, v * lv * k_node)
    for cid, stacks in run.cards.items():
        c = CARD_BY_ID[cid]
        if c["sim_value"] is not None:
            stat, v = c["sim_value"]
            st.put("card:" + cid, stat, v * stacks)
        else:
            for stat, v in c["effects"]:
                st.put("card:" + cid, stat, v * stacks)
    # Tuccar mallari: ayni maldan alinanlar toplanir (tek kaynak)
    for wid, cnt in run.wares.items():
        for stat, v in WARE_BY_ID[wid]["stats"]:
            st.put("shop", stat, v * cnt)
    # Resolve: yeni Region Boss kesilmeden biten her run 1 yuk; yuk basina hasar, Max HP ve Max Stamina (run basinda sabitlenir)
    if run.resolve:
        for stat in ("dmg_all_pct", "hero_hp_pct", "stamina_pct"):
            st.put("resolve", stat, resolve_bonus(run.resolve))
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
        evo_present = run.evolved[e] > 0 or any(e in key for key in run.fusions)
        n_types = sum(1 for key in run.fusions if e in key)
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
    adv_b = region_advantage(F)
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

    # --- form agirligi (Sovereign's Decree; Round 56 E): Evolved form 1, Fusion fusion_weight
    w_forms = form_weight(run)
    decree_mult = 1.0 + P["decree_per_weight"] * w_forms if decree else 1.0

    # --- Mouse
    m_dmg = ((P["mouse_base_damage"] + st.a("mouse_dmg_add")) * upg_dmg_mult(run.upg.get("mouse_attack", 0))
             * st.mult("mouse_dmg_pct") * dmg_all * boss_mult)
    m_rate = mouse_rate(int(st.a("auto_strike")), speed_all)
    m_cf = crit_factor(P["mouse_crit_base"] + crit_add, cdmg)
    mouse_st = m_dmg * m_rate * m_cf
    area = st.mult("mouse_area_pct") * (1.0 + mouse_floor_area(F))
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
    skills = []   # (form anahtari, bekleme sn, hedef basina ortalama DPS, hedef sayisi): fight() bunlari patlama olarak atar
    mark = 0.0
    shred = 0.0
    execute = 0.0
    cc = 0.0
    heal_skill = 0.0

    def elem(cid):
        """Element Affinity (karar 10 Aralik 2026 (3)): elementin carpani; Fusion iki elementininkini de carparak alir."""
        return st.mult("element_dmg_pct:" + cid) if cid != "naji" else 1.0

    def class_mult(cid):
        m = st.mult("class_dmg_pct:" + cid) * upg_dmg_mult(run.upg.get("cp:" + cid, 0))
        if adv == cid:
            m *= 1 + adv_b
        return m

    def class_speed(cid):
        return st.mult("class_speed_pct:" + cid) * speed_all

    def skill_rank(cid):
        return skill_mastery_mult(run.upg.get("sk:" + cid, 0))

    def add_shooter(key, power_dps, rate, crit_c, crit_d, targets, sec, dot, skill_mult, skill_targets, skill_cd, mult_extra=1.0):
        nonlocal maj_st
        cf = crit_factor(crit_c, crit_d)
        hit = power_dps * cf * mult_extra
        cd_eff = skill_cd * (1 - haste)
        skill_ratio = skill_mult / (rate * cd_eff) * skill_dmg
        maj_st += hit * (1 + dot + skill_ratio)
        if skill_ratio > 0 and skill_targets > 0:
            skills.append((key, cd_eff, skill_ratio * hit, int(skill_targets)))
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
        cm = class_mult(cid) * elem(cid) * act2_ward(F)
        sp = class_speed(cid)
        rate = c["rate"] * sp
        unit_dps = c["dmg"] * rate
        # temel form
        n = class_units(run.upg.get("cp:" + cid, 0))   # tek MajiMon, birim esdegeri Power seviyesinden (Round 47 A)
        if run.base[cid] > 0:
            add_shooter(cid, n * unit_dps * cm * common, rate, c["crit"] + crit_add, cdmg, c["targets"], c["sec"], c["dot"],
                        c["skill_mult"] * skill_rank(cid), c["skill_targets"], c["skill_cd"])
            mark = max(mark, c["mark"]); shred = max(shred, c["shred"]); execute = max(execute, c["execute"]); cc += c["cc"]
            if cid == "life":
                heal_skill += P["life_skill_heal"] / c["skill_cd"]
        # evolved form
        if run.evolved[cid] > 0:
            u = evolved_units(run.upg.get("cp:" + cid, 0))
            sr = (1 + P["resonance_per_weight"]) if star_res else 1.0
            add_shooter(cid + "+", u * unit_dps * cm * common * sr, rate,
                        c["crit"] + c["evo_crit_bonus"] + crit_add, cdmg + c["evo_critdmg_bonus"],
                        c["evo_targets"], c["evo_sec"], c["evo_dot"], c["evo_skill_mult"] * skill_rank(cid), c["evo_skill_targets"],
                        c["skill_cd"])
            mark = max(mark, c["evo_mark"]); shred = max(shred, c["evo_shred"]); execute = max(execute, c["evo_execute"]); cc += c["evo_cc"]
            if cid == "life":
                heal_skill += P["verdant_skill_heal"] / c["skill_cd"]
    # fusions
    transfer = P["fusion_transfer_base"] + st.a("fusion_transfer") + (P["fusion_overdrive_transfer"] if "rb_fusion_overdrive" in profile.rb else 0.0)
    for (e1, e2) in run.fusions:
        c1, c2, cn = CLASS_BY_ID[e1], CLASS_BY_ID[e2], CLASS_BY_ID["naji"]
        m1, m2 = class_mult(e1), class_mult(e2)
        cm = math.sqrt(m1 * m2)
        if adv in (e1, e2):
            # avantaj bir kez: class_mult zaten iceriyorsa geometrik ortalama yarisini aldi; tam bir kez uygula
            cm = math.sqrt((m1 / (1 + adv_b) if adv == e1 else m1) * (m2 / (1 + adv_b) if adv == e2 else m2)) * (1 + adv_b)
        cm *= elem(e1) * elem(e2)
        sp = (class_speed(e1) + class_speed(e2)) / 2
        rate = (c1["rate"] + c2["rate"]) / 2 * sp
        # Round 56 E: Fusion uc parcasinin (hepsi Evolved, harcanmaz) o anki birim esdegerini tasir x Fusion Power satiri
        cu = lambda e: evolved_units(run.upg.get("cp:" + e, 0))
        power = fusion_units(run.upg.get("fp:%s+%s" % (e1, e2), 0)) * (
            cu("naji") * cn["dmg"] * cn["rate"] + cu(e1) * c1["dmg"] * c1["rate"] + cu(e2) * c2["dmg"] * c2["rate"]) * sp
        sr = (1 + P["resonance_per_weight"] * P["fusion_weight"]) if star_res else 1.0
        add_shooter(e1 + "~" + e2, power * transfer * cm * common * sr, rate,
                    max(c1["crit"], c2["crit"]) + P["fusion_crit_bonus"] + crit_add, cdmg,
                    max(c1["evo_targets"], c2["evo_targets"]) + P["fusion_extra_targets"], max(c1["evo_sec"], c2["evo_sec"]),
                    c1["evo_dot"] + c2["evo_dot"],
                    (c1["evo_skill_mult"] + c2["evo_skill_mult"]) / 2 * P["fusion_skill_mult"] * (skill_rank(e1) + skill_rank(e2)) / 2,
                    max(c1["evo_skill_targets"], c2["evo_skill_targets"]) + P["fusion_extra_skill_targets"],
                    (c1["skill_cd"] + c2["skill_cd"]) / 2)
        mark = max(mark, c1["evo_mark"], c2["evo_mark"]); shred = max(shred, c1["evo_shred"], c2["evo_shred"])
        execute = max(execute, c1["evo_execute"], c2["evo_execute"]); cc += c1["evo_cc"] + c2["evo_cc"]

    if run.cards.get("cataclysmic_convergence"):
        maj_st *= 1.0  # sim_value ile skill_dmg_pct'ye yansitildi

    # --- hayatta kalma
    max_hp = hero_max_hp(st.a("hero_hp_add"), run.upg.get("hero_vitality", 0), st.mult("hero_hp_pct"))
    regen_cap = P["regen_cap_endless"] if F > P["act2_last_floor"] else P["regen_cap"]
    regen = min(regen_cap, st.a("regen_pct") * st.mult("regen_mult_pct") + heal_skill) * max_hp
    armor_cap = P["armor_cap_endless"] if F > P["act2_last_floor"] else P["armor_cap"]
    dr = armor_reduction(st.a("armor_pts"), max_hp, floor_hit(F, profile.rebirths), armor_cap)
    cc_factor = (1.0 - min(P["sim_cc_cap"], cc)) * st.mult("enemy_dps_taken_pct")
    return dict(mouse_st=mouse_st, mouse_aoe=mouse_aoe, maj_st=maj_st, maj_aoe=maj_aoe, skills=skills, mark=mark, shred=shred,
                execute=execute, cc_factor=cc_factor, max_hp=max_hp, regen=regen, dr=dr,
                second_wind=st.a("second_wind") > 0,
                max_stamina=max_stamina(st.a("stamina_add"), st.mult("stamina_pct"), stamina_steps(profile.record_boss())),
                drain_mult=stamina_drain_mult(st.mult("stamina_drain_pct")))


# ===========================================================================
# 5) KAT ve BOSS SAVASI (zaman adimli, dt=0.1 sn)
# ===========================================================================
DT = 0.1


def army_total_dps(pw):
    """Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari)."""
    return pw["mouse_st"] + pw["maj_st"] + sum(pw["mouse_aoe"]) + sum(pw["maj_aoe"])


def overrun(enemies, pw, F):
    """Ezici guc (Overrun): toplam DPS, katin toplam canini overrun_window(F) icinde eritiyor mu (kat aninda duser)."""
    total_hp = sum(e["hp"] for e in enemies)
    return army_total_dps(pw) * overrun_window(F) >= total_hp


def make_floor(F, density, enemy_speed_mult, execute, rebirths=0, count=None, ramp=1.0):
    """Bir katin canavar akisi (GDD 2.3, karar 10 Aralik 2026 (7)): yuvalar gruplar halinde slot_spawn_s'de haritanin
    dogus mesafesinden gelir, hiz x map_speed_mult; rol desenden (acilis katlari uygulanir), Rebirth carpani hasarda.
    count: Trail Memory ile seyreltilmis yuva sayisi. ramp: start_ramp (bolge basi rampasi; can ve hasar carpani)."""
    enemies = []
    rm = rebirth_enemy_dmg_mult(rebirths)
    n_slots = floor_slots(density) if count is None else count
    dist = map_spawn_distance(F)
    vm = enemy_speed_mult * map_speed_mult(F)
    for i in range(n_slots):
        role = slot_role(i, F)
        r = ENEMY_ROLES[role]
        cnt = P["swarm_group_size"] if role == "swarm" else 1
        h = horde_size(F, i)
        for _ in range(cnt):
            hp = enemy_hp(F, r["hp"] * pack_hp_mult(F)) * (1 - execute) * ramp
            enemies.append(dict(role=role, hp=hp, dmg=dmg_base(F) * r["dmg"] * rm * ramp * threat_dmg(F), interval=r["interval"],
                                speed=r["speed"] * vm, stop=r["stop"], resist=r["resist"],
                                coin=r["coin"], dist=dist, spawn=slot_spawn_s(i, F, n_slots),
                                ranged=r["ranged"], count=h, member_hp=hp / h))
    return enemies


SPILL_MAX = 3   # oldurmeyi asan yetenek hasari en cok bu kadar kez siradakine gecer (Godot Army.SPILL_MAX)


def fight(enemies, pw, run, profile, st, F, is_boss=False, rage=False, boss_regen=0.0, time_cap=180.0, harmless=False,
          kit=(), hands=None):
    """Doner: ('win'|'dead'|'stall', sure, oldurulenler listesi). harmless=True: dusmanlar hasar vermez.
    Kat akisi: sahnede ayni anda en cok map_cap(F) paket bulunur, fazlasi kapida bekler (Boss savasinda sinir yok).
    hands: boss_hands uclusu (yuklu saldirinin ortalama etkisi, baslangic saniyesinden sonra).
    kit: Boss yetenekleri (GDD 3.4); sayaclari sakin evre (boss_calm_s) bitince baslar (Round 56 B).
    Hasarli yetenekler butce kurali geregi ortalama DPS'i degistirmez (modellenmez);
    Armor Stance (direnc penceresi), Milestone Faz 2 (hiz, kisa bekleme) ve Royal Summons (Tank cagrisi) modellenir.
    Majimon yetenekleri (pw["skills"]) surekli DPS degil, Godot'taki gibi patlamadir: her formun sayaci savasta isler,
    bekleme dolunca ilk n hedefe birden vurur ve sifirlanir; sahne bosken bekleme dolu kalir. Sayaclar run boyunca
    run.skill_t'de durur, kat gecisinde (run.skill_idle) dolar. Temel saldiri = toplam guc - yetenek payi."""
    t = 0.0
    killed = []
    skills = pw.get("skills", ())
    maj_st_b = max(0.0, pw["maj_st"] - sum(d for _, _, d, _ in skills))
    maj_aoe_b = list(pw["maj_aoe"])
    for _, _, d, n in skills:
        for k in range(min(len(maj_aoe_b), n - 1)):
            maj_aoe_b[k] -= d
    maj_aoe_b = [max(0.0, x) for x in maj_aoe_b]
    sk_t = {k: min(run.skill_t.get(k, 0.0) + run.skill_idle, cd) for k, cd, _, _ in skills}
    run.skill_idle = 0.0
    paused = 0.0   # kalabalik duraklamasinin tuttugu sn (Kat Ofkesi bunu saymaz)
    hp = run.hero_hp
    mark_f = 1 + pw["mark"]
    alive = list(enemies)
    rage_mult = 1.0
    boss = alive[0] if is_boss else None
    AB = BOSS_ABILITIES
    cd_mult = 1.0
    phase2 = False
    calm = boss_calm_s(F) if is_boss else 0.0
    stance_next = calm + AB["armor_stance"]["cd"] if "armor_stance" in kit else None
    stance_until = -1.0
    summon_next = calm + AB["summon_adds"]["cd"] if "summon_adds" in kit else None
    late = hands is not None   # yuklu saldiri evresi: hands[0] saniyesinden sonra
    cap = None if is_boss else map_cap(F)
    while alive:
        t += DT
        if t > time_cap:
            run.hero_hp = hp
            run.skill_t.update(sk_t)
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
                                      dmg=boss["dmg"] / boss.get("bdm", P["boss_dmg_mult"]) * r["dmg"], interval=r["interval"],
                                      speed=r["speed"], stop=r["stop"], resist=r["resist"], coin=0, dist=boss["dist"],
                                      spawn=t, ranged=r["ranged"], add=True))
        active = [e for e in alive if e["spawn"] <= t]
        if not active:
            # Hizli dogma kurali: sahnede canli dusman yoksa akis ileri sarilir, siradaki grup BEKLEMEDEN gelir
            # (bekleyen her yuvanin zamani ayni kadar one cekilir; grubun ic araliklari korunur)
            nxt = min(e["spawn"] for e in alive)
            for e in alive:
                e["spawn"] = t + (e["spawn"] - nxt)
            active = [e for e in alive if e["spawn"] <= t]
        if cap is not None and len(active) > cap:
            # harita kapasitesi: en eski paketler sahnede kalir, yenileri kapida bekler
            active.sort(key=lambda e: e["spawn"])
            for e in active[cap:]:
                e["spawn"] = t + DT
            active = active[:cap]
        if cap is not None and len(active) >= P["crowd_pause_at"]:
            # kalabalik duraklamasi (MC Round 6b): sahne doluyken bekleyen gruplarin saati durur
            held = False
            for e in alive:
                if e["spawn"] > t:
                    e["spawn"] += DT
                    held = True
            if held:
                paused += DT   # MC Round 10: duraklama Kat Ofkesi saatine sayilmaz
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
            # Majimon yetenekleri: bekleme dolan form ilk n hedefe birden vurur (Godot Army._attack, skill=true)
            maj_targets = front or active
            boss_hp0 = boss["hp"] if boss is not None else 0.0
            for k, cd, d, n in skills:
                sk_t[k] += DT
                if sk_t[k] >= cd:
                    sk_t[k] = 0.0
                    for j, e in enumerate(maj_targets[:n]):
                        # oldurmeyi asan pay siradaki canli canavara gecer, en cok SPILL_MAX kez (Army._spill, GDD 3.7)
                        raw, prim = d * cd, j == 0
                        for _hop in range(1 + SPILL_MAX):
                            if e["hp"] <= 0:
                                break
                            f = (1 - max(0.0, e["resist"] - pw["shred"])) * (mark_f if prim else 1 + pw["mark"] * 0.5)
                            e["hp"] -= raw * f
                            if e["hp"] >= 0:
                                break
                            raw, prim = -e["hp"] / f, True
                            e = next((o for o in maj_targets if o["hp"] > 0), None)
                            if e is None:
                                break
            for src_st, src_aoe, targets in ((pw["mouse_st"], pw["mouse_aoe"], mouse_order),
                                             (maj_st_b, maj_aoe_b, maj_targets)):
                tgt = targets[0]
                res = max(0.0, tgt["resist"] - pw["shred"])
                tgt["hp"] -= src_st * DT * (1 - res) * mark_f
                for j in range(1, len(targets)):
                    if j - 1 >= len(src_aoe) or src_aoe[j - 1] <= 0:
                        break
                    e = targets[j]
                    res = max(0.0, e["resist"] - pw["shred"])
                    e["hp"] -= src_aoe[j - 1] * DT * (1 - res) * (1 + pw["mark"] * 0.5)
            if late and t >= hands[0] and boss["hp"] < boss_hp0:
                boss["hp"] -= (boss_hp0 - boss["hp"]) * (hands[1] - 1.0)   # kesilen yuklu saldiri: sersemleyen Boss fazla hasar alir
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
        elif not is_boss and t - paused > P["floor_rage_start_s"]:
            rage_mult = P["floor_rage_mult"] ** (1 + int((t - paused - P["floor_rage_start_s"]) // P["floor_rage_step_s"]))
        incoming = 0.0
        hitters = [] if harmless else [e for e in alive if e["spawn"] <= t and e["dist"] <= e["stop"] + 0.01]
        crowd = crowd_hit_mult(len(hitters))   # saldiran siniri (MC Round 18)
        for e in hitters:
            if True:
                per_hit = e["dmg"] * (1 - pw["dr"]) * rage_mult * crowd   # paket: son uyesi dusene dek tek canavar gibi vurur
                if run.kills == 0 and not killed:   # run'in ilk kesimine dek canavarlar yumusak vurur (rapor onerisi 7)
                    per_hit *= P["first_kill_dmg_mult"]
                if e["ranged"]:
                    per_hit *= st.mult("ranged_dmg_taken_pct")
                per_hit = max(P["min_damage_per_hit"], per_hit)
                cc = pw["cc_factor"] if not is_boss else (1 - (1 - pw["cc_factor"]) * 0.25)
                incoming += per_hit / e["interval"] * cc
        hp = min(pw["max_hp"], hp + pw["regen"] * DT) - incoming * DT
        if late and t >= hands[0]:
            hp -= hands[2] * DT   # kesilmeyen yuklu saldirilarin ortalama can kaybi
        if hp <= 0:
            if pw["second_wind"] and not run.second_wind_used:
                run.second_wind_used = True
                hp = pw["max_hp"] * P["second_wind_hp"]
            else:
                run.hero_hp = 0
                run.skill_t.update(sk_t)
                return "dead", t, killed
    run.hero_hp = hp
    run.skill_t.update(sk_t)
    return "win", t, killed


# ===========================================================================
# 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)
# ===========================================================================


def form_weight(run):
    """Sahnedeki formlarin agirligi (Round 56 E; Sovereign's Decree): Evolved form 1, Fusion fusion_weight."""
    return sum(1 for v in run.evolved.values() if v > 0) + P["fusion_weight"] * len(run.fusions)


def upgrade_cap(st, profile=None):
    """Upgrade seviye tavani (taban + Node + Rebirth basina)."""
    rb = profile.rebirths if profile is not None else 0
    return int(P["upgrade_cap_base"] + st.a("upgrade_cap") + P["upgrade_cap_per_rebirth"] * rb)

def spend(profile, run, st, F):
    """Otomatik harcama algoritmasi (GDD §5.4): en ucuz aday (Upgrade satirlari, Evolve asamalari), Fusion en son.
    Round 47 A: birim alimi yok; Evolve MonCoin'le alinan bir aday (sim oyuncusu Evolve dugmesine de basar)."""
    cap_u = upgrade_cap(st, profile) + endless_cap_bonus(F)  # sert tavan (Round 47 F; Endless'ta esner): tavandaki satir alinmaz
    evo_mult = st.mult("evolve_cost_pct") * rebirth_mc_mult(profile)   # Merge Mastery; Rebirth'in MonCoin carpaniyla buyur
    density = int(st.a("wave_density"))
    twin = "rb_twin_evolution" in profile.rb
    pres = present_classes(run)
    fuse_ok = "rb_elemental_fusion" in profile.rb
    guard = 0
    n_buy = 0
    # Tuccar birikimi: teklif acikken son harcamadan beri gelen coin'in sim_shop_save payi mal icin ayrilir; diger alimlar
    # yalnizca kalanla yapilir (oyuncu "mali almak icin biraz biriktirir")
    if run.shop:
        run.shop_bank = min(run.moncoin, run.shop_bank + P["sim_shop_save"] * max(0.0, run.moncoin - run.wallet_seen))
    else:
        run.shop_bank = 0.0
    while guard < 200000:     # Blitz'in toplu coin'i tek seferde binlerce alim yaptirabilir
        guard += 1
        # Tuccar: acik teklifte parasi yeten ilk mal (sim tercih sirasiyla) once alinir; teklif kapanir
        if run.shop:
            wid = min(run.shop["wares"], key=lambda w: WARE_BY_ID[w]["sim_rank"])
            price = ware_price(run.shop["unit"], WARE_BY_ID[wid]["price"], run.wares.get(wid, 0))
            if run.shop_bank >= price and run.moncoin >= price:
                run.moncoin -= price
                run.wares[wid] = run.wares.get(wid, 0) + 1
                run.shop = None
                run.shop_bank = 0.0
                n_buy += 1
                continue
        cands = []
        for key in ("mouse_attack", "hero_vitality"):
            if run.upg.get(key, 0) < cap_u:
                cands.append((upgrade_cost(key, run.upg.get(key, 0)), "upg", key))
        for c in CLASSES:
            cid = c["id"]
            if not class_unlocked(profile, cid):
                continue
            if cid in pres:
                if evolve_unlocked(profile, cid) and not run.evolved[cid]:   # Evolve: tek alim (Round 56 E)
                    # Round 49: Evolve fiyati run'in baslangic katindan, run boyu sabit
                    cands.append((evolve_cost(max(1, run.start_floor), density, CLASS_BY_ID[cid]["price"], evo_mult), "evo", cid))
                key = "cp:" + cid   # tek satir: Evolved formda tavan evolve_cap_bonus kadar yuksektir
                if run.upg.get(key, 0) < cap_u + (P["evolve_cap_bonus"] if run.evolved[cid] else 0):
                    cands.append((class_power_cost(cid, run.upg.get(key, 0), st.mult("power_cost_pct")), "upg", key))
                key = "sk:" + cid        # Skill Mastery: pahali (fiyat x2 / seviye); sert tavan ona da (Round 47 F)
                if run.upg.get(key, 0) < cap_u:
                    cands.append((upgrade_cost("skill_mastery", run.upg.get(key, 0)), "upg", key))
                if cid != "naji" and passive_active(profile, cid):
                    key = "pas:" + cid
                    if run.upg.get(key, 0) < cap_u:
                        cands.append((upgrade_cost("passive", run.upg.get(key, 0)), "upg", key))
        if fuse_ok:                  # yeni Fusion tarifi: tek alim, Evolve gibi oncelikli (en guclu parcalar once)
            pair = next_fusion(run)
            if pair:
                cands.append((fusion_cost(max(1, run.start_floor), density, rebirth_mc_mult(profile)), "fus", pair))
        for (a, b) in run.fusions:   # Fusion Power: alinmis her tarifin kendi satiri (tavansiz, dik fiyat)
            key = "fp:%s+%s" % (a, b)
            cands.append((fusion_power_cost(max(1, run.start_floor), density, run.upg.get(key, 0), rebirth_mc_mult(profile)), "upg", key))
        if not cands:
            break
        # Evolve onceliklidir (GDD 5.4 adim 1): fiyati evolve_spend_weight ile tartilir; en ucuz gorunurse ona biriktirilir
        cost, kind, key = min(cands, key=lambda x: x[0] * (P["evolve_spend_weight"] if x[1] in ("evo", "fus") else 1.0))
        if cost > run.moncoin - (run.shop_bank if run.shop else 0.0):
            break
        run.moncoin -= cost
        n_buy += 1
        if kind == "upg":
            old_max = None
            if key == "hero_vitality":
                old_max = hero_max_hp(st.a("hero_hp_add"), run.upg.get(key, 0), st.mult("hero_hp_pct"))
            run.upg[key] = run.upg.get(key, 0) + 1
            if key == "hero_vitality" and run.hero_hp is not None:
                run.hero_hp += hero_max_hp(st.a("hero_hp_add"), run.upg[key], st.mult("hero_hp_pct")) - old_max
        elif kind == "fus":
            run.fusions[key] = 1       # parcalar harcanmaz, Evolved kalir
        else:
            run.base[key] = 0          # tek MajiMon Evolved forma gecer (tek alim)
            run.evolved[key] = 1
            run.evo_base[key] = run.upg.get("cp:" + key, 0)
            if twin and random.random() < P["twin_evolution_chance"]:   # Twin Evolution: bedava seviyeler
                run.upg["cp:" + key] = run.upg.get("cp:" + key, 0) + P["twin_evolution_levels"]
    run.wallet_seen = run.moncoin
    if n_buy:
        run.buys += n_buy
        run.buy_log.append((run.time, F))


def next_fusion(run):
    """Siradaki alinabilir Fusion tarifi (Round 56 E): NovajiMon + iki farkli Evolved element, henuz alinmamis; en guclu
    parcalar (iki parcanin Power seviyesi) once. Yoksa None. Parcalar harcanmaz ve Evolved kalir."""
    if run.evolved["naji"] <= 0:
        return None
    avail = [e for e in ELEMENTS if run.evolved[e] > 0]
    pairs = [(run.upg.get("cp:" + a, 0) + run.upg.get("cp:" + b, 0), a, b)
             for i, a in enumerate(avail) for b in avail[i + 1:] if (a, b) not in run.fusions]
    if not pairs:
        return None
    _, a, b = max(pairs)
    return (a, b)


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
        nf = len(run.fusions)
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
# Run arasi sure (bitis esi + Ozet + Node agaci). Round 56 E (28 Aralik 2026): 10 -> 45 sn, tavan 40 -> 90 sn. Olcum: denge
# gunlugundeki gercek oyun (12-17 Aralik 2026, 191 ardisik run cifti): bir run'in bitisinden sonrakinin baslangicina medyan
# 91 sn (ceyrekler 71-113). Sim'in saati gercek oyundan hizliydi (MC: "real runs are slower than the sim"); sim olcumun
# yaklasik yarisini sayar (temkinli). Savaslar, fiyatlar ve run sayilari degismez; yalnizca saat.
OVERHEAD_BASE_S = 45.0        # bitis esi + ozet + Node ekranina gecis
OVERHEAD_PER_NODE_S = 2.0     # alinan her Node seviyesi icin dusunme/tiklama suresi
OVERHEAD_MAX_S = 90.0
CARD_OPEN_S = 1.0             # "Select Card" ile secim ekranini acma/kapama (oyun durur)
CARD_PICK_S = 3.0             # bekleyen her kart icin secim suresi
PREP_S = 3.0                  # Revive duragi: oyuncu toplu coin'i harcar ve Start Floor'a basar (Auto Floor Start: 0)
CUTSCENE_S = 0.0


def boss_mutatecoin(profile):
    """Region Boss ilk kesiminde dusen MutateCoin: temel / Mutate Abundance I / Mutate Abundance II."""
    tier = 2 if "rb_mutate_abundance_2" in profile.rb else (1 if "rb_mutate_abundance_1" in profile.rb else 0)
    return P["boss_mutatecoin"][tier]


def rebirth_mc_mult(profile):
    return P["rebirth_moncoin_mult"] ** profile.rebirths

def rebirth_nc_mult(profile):
    return P["rebirth_nodecoin_mult"] ** profile.rebirths


def boss_fight(profile, run, st, F, espeed=1.0, time_cap=240.0):
    """F katinin Region Boss savasi (kit, yenilenme, ofke dahil). Doner: (sonuc, sure, oldurulenler, guc).
    time_cap: Stamina'nin yettigi sure (karar 12 Aralik 2026 (3): Boss savasinda da Stamina azalir)."""
    pw = with_hands(compute_power(profile, run, st, F, vs_boss=True), profile, boss=True)
    hands = boss_hands(pw, F)
    reg_d = REGIONS[region_index(F) - 1]
    rm = rebirth_enemy_dmg_mult(profile.rebirths)
    bhp = boss_hp(F)
    rb_ = ENEMY_ROLES["boss"]
    bdm = P["boss_dmg_mult"] * reg_d.get("boss_dmg", 1.0)   # bolgenin Boss hasar carpani (MC Round 4: Kraken x0.7)
    boss = dict(role="boss", hp=bhp, max_hp=bhp, dmg=dmg_base(F) * bdm * rm, interval=rb_["interval"],
                speed=rb_["speed"] * espeed, stop=rb_["stop"], resist=rb_["resist"], base_resist=rb_["resist"],
                coin=0, dist=map_spawn_distance(F), spawn=0.0, ranged=False, bdm=bdm)
    kit = reg_d["boss_kit"]
    # Yenilenme Mark ya da Poison altinda durur: sim'de Mark/Poison surekli kabul edilir (LajiMon / EajiMon sahnede)
    poisoned = run.base["earth"] > 0 or run.evolved["earth"] > 0 or any("earth" in key for key in run.fusions)
    regen = BOSS_ABILITIES["regen"]["regen_pct"] * bhp if ("regen" in kit and pw["mark"] <= 0 and not poisoned) else 0.0
    res, t, killed = fight([boss], pw, run, profile, st, F, is_boss=True, rage=True, boss_regen=regen,
                           time_cap=min(240.0, time_cap), kit=kit, hands=hands)
    return res, t, [e for e in killed if not e.get("add")], pw


def start_army(profile, run):
    """Round 47 A (karar 17 Aralik 2026): her run acik her siniftan tek MajiMon ile, temel formda baslar; Evolved Start
    Node'u (evo_start_<sinif>) o sinifi Evolved ★1 baslatir; Veteran Squad (rb_auto_recruit) her MajiMon'a run basinda
    veteran_power_levels MajiMon Power seviyesi verir."""
    vet = int(P["veteran_power_levels"]) if "rb_auto_recruit" in profile.rb else 0
    for c in CLASSES:
        cid = c["id"]
        if not class_unlocked(profile, cid):
            continue
        if profile.lv("evo_start_" + cid) > 0 and evolve_unlocked(profile, cid):
            run.evolved[cid] = 1
            run.evo_base[cid] = vet
        else:
            run.base[cid] = 1
        if vet > 0:
            run.upg["cp:" + cid] = vet


def do_run(profile, rng, start_floor=None, verbose=False):
    """Tek bir run'i bastan sona oynatir (Momentum Climb: atlanan katlar / Cruise / yeni katlar, Boss, olum / Stamina
    bitimi / kapi). Ilk run da normal bir run'dir (Root yokken yalnizca Mouse); Stamina bitince biter."""
    global ENDLESS_SHIFT
    ENDLESS_SHIFT = P["endless_asc_floors"] * profile.asc
    # Momentum Climb (GDD §2.4, karar 10 Aralik 2026 (4); 12 Aralik 2026 (3)): Revive 0 Majimon ve 0 MonCoin ile secilen
    # baslangic katindan. Baslangic yalnizca Boss'u bu dongude kesilmis bir bolgenin ilk kati olabilir; Node istemez
    # (run kendiliginden en son bitirilen bolgeden baslar, atlanan katlar coin vermez; Head Start yalnizca baslangic
    # parasi verir). Sim oyuncusu hep en yuksegini secer (start_floor verilirse en cok o kat).
    B = profile.record_boss()
    max_floor = profile.max_floor()
    st = build_stats(profile, RunState(1))
    # Bolge, bu dongude oynanarak bitirilince acilir (Remembered Path'in verdigi Boss'lar baslangic acmaz)
    top = top_start_floor(profile.cycle_cleared)
    # Gercek oyuncu gibi: en yuksek baslangicta hic kat gecemeden biten run'dan sonra bir bolge asagidan baslar
    top = max(1, top - P["boss_every"] * profile.start_drop)
    S = max(1, min(start_floor or top, top, max_floor - P["boss_every"] + 1))   # F100 kesilince en cok F91 (Rebirth bekler)
    run = RunState(S)
    start_army(profile, run)
    run.resolve = profile.resolve
    run.record_at_start = profile.endless_record
    run.record_boss = B
    st = build_stats(profile, run)
    pw = compute_power(profile, run, st, S)
    run.hero_hp = pw["max_hp"]
    smax = pw["max_stamina"]
    dmult = pw["drain_mult"]
    run.stamina = smax
    run.stamina_max = smax
    overflow = "rb_node_overflow" in profile.rb

    def grow_stamina(st_now, add=False):
        """Max Stamina run icinde buyurse (kart, Node, Boss basamagi) yalnizca Max buyur, mevcut Stamina artmaz (Round 52:
        Stamina run icinde yalnizca azalir; Godot RunManager.refresh_max_stamina). add=True: Revive duragindan cikis."""
        nonlocal smax
        new = max_stamina(st_now.a("stamina_add"), st_now.mult("stamina_pct"), stamina_steps(profile.record_boss()))
        if new > smax:
            if add:
                run.stamina = min(new, run.stamina + new - smax)
            smax = new
            run.stamina_max = new

    def drain(seconds, floor, mult=1.0):
        """Stamina harcar; bittiyse True. mult: Boss savasinda boss_stamina_drain_mult."""
        # run.time bu sureyi zaten icerir: aralik [run.time - seconds, run.time]
        run.stamina -= stamina_drain(floor) * dmult * run_fatigue_mult(floor, S) * start_ramp(floor, S, P["start_ramp_drain_cut"]) \
            * late_fatigue_area(run.time - seconds, seconds) * mult
        return run.stamina <= 1e-9

    def exhausted(floor):
        run.death_floor = floor
        run.death_reason = "exhausted"
        return finish_run(profile, run, verbose)

    F = S
    if B < S:
        run.reclimb_time = 0.0
    # --- Atlanan katlar (F1 .. S-1, bitmis bolgeler): oynanmaz ve coin vermez (MonCoin de NodeCoin de); kart haklari ve
    #     Boss Pass sayaci / Ascension yuku Revive aninda gelir. Baslangic parasi Head Start'tan gelir.
    blitz_heal = False
    density = int(st.a("wave_density"))
    for f in range(1, S):
        if is_boss_floor(f):
            run.bosses_passed += 1
            run.asc_charges += asc_charge(f, run.record_at_start)
        if f % P["card_every_floors"] == 0:
            run.pending_cards += 1
    run.blitz_floors = S - 1
    # --- Head Start ve Revive duragi: harcanacak coin ya da kart varsa oyuncu alir, sonra Start Floor'a basar
    hs = st.a("head_start") + (P["swift_return_head_start"] if "rb_swift_return" in profile.rb else 0.0)
    # Round 47 E: baslangic kesesi yok; Head Start 0'da run 0 MonCoin ile baslar
    if hs > 0:
        run.moncoin += head_start_moncoin(F, density, hs) * st.mult("moncoin_pct") * rebirth_mc_mult(profile)
    # Round 58: parasiz bolge baslangici (F11, F21), ilk katlar daha hafif
    run.empty_start = 1 < S <= P["start_ramp_empty_last_floor"] and run.moncoin <= 0
    if run.moncoin > 0 or run.pending_cards > 0:
        spend(profile, run, st, F)
        if st.a("auto_wave_start") <= 0:
            run.time += PREP_S
        blitz_heal = True
    while True:
        reg = region_index(F)
        if F <= 200:
            ridx = (F - 1) // 10 + 1
            profile.region_first_seen.setdefault((profile.rebirths, ridx), profile.runs)
        st = build_stats(profile, run)
        grow_stamina(st)
        density = int(st.a("wave_density"))
        espeed = st.mult("enemy_speed_pct")
        nc_mult = st.mult("nodecoin_pct") * rebirth_nc_mult(profile) * (1 + st.a("lucky_drop"))
        mc_mult = st.mult("moncoin_pct") * rebirth_mc_mult(profile) * (1 + st.a("lucky_drop"))
        auto_pick = st.a("auto_pick_cards") > 0
        if run.pending_cards >= 1:
            # Auto-Pick Cards varsa hak gelir gelmez, sure harcamadan secilir (aninda; sim oyuncusu hep acik tutar).
            # Yoksa "Select Card" hemen acilir; bekleyen haklarin hepsi tek seferde secilir (Blitz'ten sonra toplu).
            if not auto_pick:
                run.time += CARD_OPEN_S + CARD_PICK_S * run.pending_cards
            for _ in range(run.pending_cards):
                grant_card_pick(profile, run, st, rng, choose=True, auto=auto_pick)
                st = build_stats(profile, run)
            run.pending_cards = 0
            spend(profile, run, st, F)
            st = build_stats(profile, run)
        if blitz_heal:
            # Blitz'ten cikis: ana karakter tam canla savasa girer (toplu alimlar ve kartlar Max HP'yi buyuttu)
            blitz_heal = False
            run.hero_hp = compute_power(profile, run, st, F)["max_hp"]
            grow_stamina(st)
            run.stamina = smax   # Revive durağından çıkış: tam Stamina (Godot leave_prep); run içinde yalnızca Max büyür
        # --- Kat akisi (karar 10 Aralik 2026 (5)): Cruise'da (gecilmis kat) Trail Memory ile daha az canavar, yeni katta hepsi
        count = trail_count(floor_slots(density), st.a("trail_thin")) if F <= B else floor_slots(density)
        count = boss_floor_count(F, count)   # Boss katinda akis hafif (MC Round 10)
        cscale = trail_coin_scale(density, F, count)
        pw = compute_power(profile, run, st, F)
        # bolge basindan baslayan run'in ilk katlari hafif (karar 13 Aralik 2026); parasiz baslangicta daha da hafif (Round 58)
        ramp = start_ramp(F, S, P["start_ramp_cut_empty"] if run.empty_start else P["start_ramp_cut"])
        whole = make_floor(F, density, espeed, pw["execute"], profile.rebirths, count, ramp)
        over = overrun(whole, pw, F) and F <= B   # Round 56 C: Rekor Boss'un ustundeki (New Ground) katlar hep savasilir
        if over:
            # --- Overrun: ordu katin toplam canini overrun_s icinde eritiyor; kat aninda duser, Stamina azalmaz
            run.time += P["overrun_floor_s"]
            run.skill_idle += P["overrun_floor_s"]
            run.overrun_floors += 1
            for e in whole:
                run.moncoin += moncoin_base(F) * e["coin"] * mc_mult * cscale
                run.nc_earned += nodecoin_base(F, overflow) * e["coin"] * nc_mult * cscale
                run.kills += 1
            spend(profile, run, st, F)
            st = build_stats(profile, run)
        else:
            pw = with_hands(compute_power(profile, run, st, F), profile)
            enemies = make_floor(F, density, espeed, pw["execute"], profile.rebirths, count, ramp)
            cap = late_fatigue_seconds(run.time, run.stamina / (stamina_drain(F) * dmult * run_fatigue_mult(F, S)
                                                                * start_ramp(F, S, P["start_ramp_drain_cut"])))
            res, t, killed = fight(enemies, pw, run, profile, st, F, time_cap=min(180.0, cap))
            run.time += t
            b = 0 if t < 5.0 else 1 if t < 15.0 else 2 if t < 40.0 else 3
            run.wave_s[b] += t
            run.wave_n[b] += 1
            if F > B:
                run.new_time += t
            for e in killed:
                run.moncoin += moncoin_base(F) * e["coin"] * mc_mult * cscale
                run.nc_earned += nodecoin_base(F, overflow) * e["coin"] * nc_mult * cscale
                run.kills += 1
            if (res == "stall" and cap < 180.0) or (res == "win" and drain(t, F)):
                return exhausted(F)
            if res != "win":
                run.death_floor = F
                run.death_reason = res
                return finish_run(profile, run, verbose)
            spend(profile, run, st, F)
            st = build_stats(profile, run)
            # Sandik: savasilan katin sonunda dusebilir; oyuncu tiklayinca katin coin'inin bir payini verir (ortalama)
            cu = floor_coin_units(density, F) * chest_bonus()   # kat kaydina (fl_mc) girmez: Godot'ta sandik elle, sonra acilir
            run.moncoin += moncoin_base(F) * cu * mc_mult
            run.nc_earned += nodecoin_base(F, overflow) * cu * nc_mult
            # Tuccar: savasilan F5, F15, ... katlarinin sonunda uc mal sunar; teklif alinana / siradaki tuccara kadar bekler
            if shop_floor(F):
                unit = moncoin_base(F) * floor_coin_units(density, F) * st.mult("moncoin_pct") * rebirth_mc_mult(profile) \
                    * shop_price_scale(F)   # gec katlarda ~1 katin geliri (karar 13 Aralik 2026 (6))
                unit *= P["shop_first_mult"] if run.shops == 0 else 1.0   # run'in ilk tuccari ucuz (rapor onerisi 6)
                run.shops += 1
                run.shop = dict(floor=F, wares=rng.sample([w["id"] for w in WARES], int(P["shop_choices"])), unit=unit)
                spend(profile, run, st, F)
                st = build_stats(profile, run)
        # --- Boss Pass: bu dongude kesilmis Boss tekrar cikmaz; odulleri (coin, iyilesme, Ascension yuku) verilir
        if is_boss_floor(F) and F in profile.boss_killed_cycle:
            profile.cycle_cleared = max(profile.cycle_cleared, F)
            bc = boss_coin_mult(F)
            run.moncoin += moncoin_base(F) * bc * mc_mult
            run.nc_earned += nodecoin_base(F, overflow) * bc * nc_mult
            run.bosses_passed += 1
            mh = compute_power(profile, run, st, F)["max_hp"]
            run.hero_hp = min(mh, run.hero_hp + mh * P["boss_kill_heal_pct"])   # karar 13 Aralik 2026 (4): %25, tam dolum yok
            run.asc_charges += asc_charge(F, run.record_at_start)
            st = build_stats(profile, run)
            spend(profile, run, st, F)
        elif is_boss_floor(F):
            # Boss savasinda da Stamina azalir (karar 12 Aralik 2026 (3)), yari hizla (13 Aralik 2026 (6), boss_stamina_drain_mult),
            # ama savasta 1'in altina inmez: Boss'a yenilgi yalnizca olumle olur (14 Aralik 2026 (3), MC Round 29)
            bmult = P["boss_stamina_drain_mult"]
            res, t, killed, pw = boss_fight(profile, run, st, F, espeed)
            run.time += t
            profile.boss_fights.append((profile.rebirths, F, res, round(t, 1), round(max(0.0, run.hero_hp) / pw["max_hp"], 2)))
            if res == "win":
                floor_st = min(run.stamina, 1.0)
                drain(t, F, bmult)
                run.stamina = max(run.stamina, floor_st)
            if res != "win":
                run.death_floor = F
                run.death_reason = "boss_" + res
                return finish_run(profile, run, verbose)
            bc = boss_coin_mult(F)
            run.moncoin += moncoin_base(F) * bc * mc_mult
            run.nc_earned += nodecoin_base(F, overflow) * bc * nc_mult
            run.kills += 1
            run.bosses_killed.append(F)
            profile.cycle_cleared = max(profile.cycle_cleared, F)
            mh = compute_power(profile, run, st, F)["max_hp"]
            run.hero_hp = min(mh, run.hero_hp + mh * P["boss_kill_heal_pct"])   # karar 13 Aralik 2026 (4): %25, tam dolum yok
            # MC: dongudeki ilk kesim
            if F not in profile.boss_killed_cycle:
                profile.boss_killed_cycle.add(F)
                profile.resolve_new_boss = True   # yeni Region Boss: Resolve run sonunda yariya iner
                # yeni Rekor Boss: Max Stamina basamagi artabilir; mevcut Stamina artmaz (Round 47 D: dolum yok)
                grow_stamina(st)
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
            # Act sonlari: F200 = Crown (run biter; bekleyen Rebirth haklari sifirlama olmadan islenir),
            # F100 (R0) = Act 1 sonu (run biter, Rebirth). Act 2'deki basamak Boss'lari run'i durdurmaz.
            if F == P["act2_last_floor"] and not profile.crown:
                profile.crown = True
                profile.asc += int(P["crown_ascension"])
                grant_rebirth_steps(profile, profile.rebirth_rights())
                run.death_floor = F
                run.death_reason = "crown"
                return finish_run(profile, run, verbose)
            if profile.rebirths == 0 and F >= profile.gate_floor() and not profile.crown:
                run.death_floor = F
                run.death_reason = "gate"
                return finish_run(profile, run, verbose, rebirth=True)
        # Kart Kilometre Tasi: her card_every_floors kat temizlenince 1 kart hakki birikir (Boss'tan bagimsiz)
        if F % P["card_every_floors"] == 0:
            run.pending_cards += 1
        if not over:
            trans = P["cruise_floor_transition_s"] if F <= B else P["floor_transition_s"]
            if st.a("swift_march") > 0:
                trans = min(trans, P["swift_march_transition_s"])
            run.time += trans
            run.skill_idle += trans   # kat gecisi: sahne bos, yetenek sayaclari dolar (Godot Army.tick)
            if F > B:
                run.new_time += trans
            if F < max_floor and drain(trans, F):
                return exhausted(F)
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
    # NodeCoin yalnizca canavar kesimiyle gelir (karar 12 Aralik 2026: ilk run'in Root garantisi kalkti)
    profile.nc += run.nc_earned
    if profile.crown and run.death_reason != "crown":
        profile.asc += run.asc_charges
        profile.endless_record = max(profile.endless_record, run.death_floor or 0)
    profile.cycle_best = max(profile.cycle_best, run.death_floor or 0)
    profile.resolve = resolve_after_run(profile.resolve, profile.resolve_new_boss, run.death_reason in RESOLVE_LOST)
    profile.resolve_new_boss = False
    profile.runs += 1
    profile.last_reason = run.death_reason
    # Baslangic secimi (sim oyuncusu): baslangic katinda biten run bir bolge asagi indirir; rekorun ustune cikan run
    # (yeni kat) yeniden en yuksek baslangica dondurur.
    end = run.death_floor or run.start_floor
    if run.start_floor > 1 and end <= run.start_floor and run.death_reason not in ("gate", "crown", "cap"):
        profile.start_drop += 1
    elif end > run.record_boss:
        profile.start_drop = 0
    open_levels = sum(n["max_lv"] - profile.lv(n["id"]) for n in NODES if n["currency"] == "nc")
    bought = buy_nodes(profile)
    profile.time += run.time + min(OVERHEAD_MAX_S, OVERHEAD_BASE_S + OVERHEAD_PER_NODE_S * bought)
    profile.nodes_bought_per_run.append(bought)
    marks = [(0.0, run.start_floor)] + run.buy_log + [(run.time, run.death_floor or run.start_floor)]
    gaps = [(marks[i + 1][0] - marks[i][0], marks[i][1]) for i in range(len(marks) - 1)]
    idle_max, idle_floor = max(gaps)
    profile.log.append(dict(run=profile.runs, rb=profile.rebirths, start=run.start_floor, end=run.death_floor,
                            reason=run.death_reason, t=round(run.time, 1), nc=run.nc_earned, nodes=bought,
                            total_h=round(profile.time / 3600, 3), cards=sum(run.cards.values()), kills=run.kills,
                            record_boss=run.record_boss, resolve=run.resolve, blitz_floors=run.blitz_floors,
                            overrun_floors=run.overrun_floors,
                            wave_s=[round(x, 1) for x in run.wave_s], wave_n=list(run.wave_n),
                            bosses_passed=run.bosses_passed, new_s=round(run.new_time, 1), smax=run.stamina_max,
                            bosses_killed=len(run.bosses_killed),
                            open_levels=open_levels, buys=run.buys, idle_max=round(idle_max, 1), idle_floor=idle_floor,
                            idle_gaps=[(round(g, 1), f) for g, f in gaps if g >= 90.0], moncoin_left=run.moncoin,
                            evolved=sum(1 for v in run.evolved.values() if v > 0), fusions=len(run.fusions),
                            fp_max=max([v for k, v in run.upg.items() if k.startswith("fp:")] or [0]),
                            cp_max=max([v for k, v in run.upg.items() if k.startswith("cp:")] or [0]),
                            reclimb_s=None if run.reclimb_time is None else round(run.reclimb_time, 1)))
    if verbose:
        print(profile.log[-1])
    # Rebirth politikasi (sim): Act 1 sonunda hemen; Act 2'de run bitince biriken hak varsa hemen (hepsi birden)
    if rebirth or (not profile.crown and profile.rebirth_rights() > 0):
        profile.log[-1]["rb_steps"] = do_rebirth(profile)
    return run


# ===========================================================================
# 9) NODE / MC / RC SATIN ALMA POLITIKASI
# ===========================================================================
STAMINA_W_WHEN_KILLED = 0.25
# Round 56 D: Evolve'un ust Node'u Unlock (Passive degil), NovajiMon Evolve NodeCoin ile alinir (listede yok)
MC_PRIORITY = ["unlock_fire", "unlock_light", "evolve_fire", "unlock_water", "evolve_light", "unlock_earth", "evolve_water",
               "unlock_death", "evolve_earth", "unlock_air", "evolve_death", "evolve_air", "unlock_void", "unlock_life",
               "evolve_void", "evolve_life"]
RC_PRIORITY = ["rb_elemental_fusion", "rb_mutate_abundance_1", "rb_remembered_path", "rb_auto_recruit",
               "rb_swift_return", "rb_auto_evolve", "rb_star_resonance", "rb_fusion_overdrive", "rb_twin_evolution",
               "rb_mythic_awakening", "rb_passive_mastery", "rb_node_overflow", "rb_mutate_abundance_2", "rb_keep_merge",
               "rb_auto_fusion", "rb_auto_node"]


def node_parent_ok(profile, n):
    """Ust Node sarti (GDD 6.2): ust Node en az 1 seviye. Basamak zincirinin ust basamagi icin daha siki kural yoktur
    (kullanici karari 12 Aralik 2026 (2)): fiyat onu alt basamak neredeyse dolana dek uzakta tutar."""
    return not n["parent"] or profile.lv(n["parent"]) > 0


def node_available(profile, n):
    """Node satin alinabilir mi (maks seviye, muhur, ust Node)."""
    if profile.lv(n["id"]) >= n["max_lv"]:
        return False
    if profile.rebirths < n["req_rebirth"]:
        return False                         # muhurlu / Rebirth dali (Echo)
    if any(profile.lv(x) > 0 for x in n["excludes"]):
        return False                         # birbirini dislayan yollar
    if not node_parent_ok(profile, n):
        return False
    return True


# Oyuncu tipleri (playtest.py): Node ekraninda NodeCoin / MutateCoin'i nasil harcadiklari.
#   planned     : fiyat / deger sirasi (sim'in varsayilan, "mantikli" oyuncusu)
#   cheapest    : hep en ucuz seviye (degere bakmaz)
#   random      : alabildiklerinden rastgele; MutateCoin'i de rastgele harcar
#   priciest    : alabildiginin en pahalisi ("pahali olan iyidir")
#   attack_first: once Attack + NajiMon dallari; artan NodeCoin ile diger dallarin en ucuzu (tek dala yuklenen oyuncu)
#   health_first: once Health dali; artan NodeCoin ile diger dallarin en ucuzu
#   stamina_heavy: planli, Stamina'ya x2, can / zirh'a x0.25 agirlik ("Stamina'ya yuklenen")
#   hp_heavy    : planli, can / zirh'a x2, Stamina'ya x0.25 agirlik ("cana / zirha yuklenen")
#   no_stamina  : planli, ama Stamina gövdesine hic dokunmaz
#   no_build    : planli, ama MutateCoin harcamaz (element sinifi / Evolve acmaz)
NODE_POLICIES = ("planned", "cheapest", "random", "priciest", "attack_first", "health_first", "stamina_heavy", "hp_heavy",
                 "no_stamina", "no_build")
POLICY_BRANCHES = {"attack_first": ("attack", "naji"), "health_first": ("health",)}
# Iki sinir testi (karar 12 Aralik 2026 (5)): stamina_heavy Stamina'ya HEAVY_W_OWN kat, can / zirh'a HEAVY_W_OTHER kat
# agirlik verir; hp_heavy tersi. Ikisi de hasar Node'larini planli oyuncu gibi alir.
HEAVY_W_OWN, HEAVY_W_OTHER = 2.0, 0.25
SURVIVAL_STATS = {"hero_hp_add", "hero_hp_pct", "regen_pct", "regen_mult_pct", "armor_pts", "second_wind",
                  "ranged_dmg_taken_pct", "enemy_dps_taken_pct", "heal_per_10_kills", "execute_heal"}   # can / zirh / yenilenme


def is_survival_node(n):
    """Can / zirh / yenilenme veren Node (etkisi olumlu bir SURVIVAL_STATS stati)."""
    return any(s in SURVIVAL_STATS and v > 0 for s, v in n["effects"])


def nc_candidates(profile):
    """Alinabilir NodeCoin seviyeleri: (fiyat, node) listesi."""
    out = []
    for n in NODES:
        if n["currency"] != "nc" or not node_available(profile, n):
            continue
        if profile.policy == "no_build" and n["id"] == "novaji_evolve":
            continue                         # no_build hic Evolve acmaz (NovajiMon'unki NodeCoin ile alinsa da)
        out.append((node_level_cost(n, profile.lv(n["id"]) + 1, profile.order), n))
    return out


def pick_node(profile, cands):
    """Politikaya gore siradaki NodeCoin seviyesini secer; (fiyat, node) ya da None (alim yok)."""
    pol = profile.policy
    if not cands:
        return None
    if pol in ("planned", "no_stamina", "no_build", "stamina_heavy", "hp_heavy"):
        best = None
        for c, n in cands:
            if pol == "no_stamina" and n["branch"] == "stamina":
                continue
            w = n["sim_w"]
            if pol in ("planned", "no_build") and n["branch"] == "stamina" and profile.last_reason not in (None, "exhausted"):
                w = STAMINA_W_WHEN_KILLED     # can bitip olen oyuncu once guc/can Node'larina bakar
            if (pol == "stamina_heavy" and n["branch"] == "stamina") or (pol == "hp_heavy" and is_survival_node(n)):
                w *= HEAVY_W_OWN
            if (pol == "stamina_heavy" and is_survival_node(n)) or (pol == "hp_heavy" and n["branch"] == "stamina"):
                w *= HEAVY_W_OTHER
            if best is None or c / w < best[0]:
                best = (c / w, c, n)
        if best is None or best[1] > profile.nc:
            return None
        return best[1], best[2]
    if pol in POLICY_BRANCHES:
        pref = [x for x in cands if (x[1]["branch"] in POLICY_BRANCHES[pol] or x[1]["id"] == "awakening") and x[0] <= profile.nc]
        cands = pref or cands
        pol = "cheapest"
    afford = [x for x in cands if x[0] <= profile.nc]
    if not afford:
        return None
    if pol == "cheapest":
        return min(afford, key=lambda x: x[0])
    if pol == "priciest":
        return max(afford, key=lambda x: x[0])
    return profile.policy_rng.choice(afford)     # random


def buy_mc_nodes(profile):
    """MutateCoin Node'lari: oncelik sirasiyla, ust Node'u alinmis olanlar. Alinan sayiyi dondurur."""
    bought = 0
    changed = profile.policy != "no_build"
    while changed and profile.mc > 0:
        changed = False
        order = list(MC_PRIORITY)
        if profile.policy == "random":
            profile.policy_rng.shuffle(order)
        for nid in order:
            n = NODE_BY_ID[nid]
            if not node_available(profile, n):
                continue
            fee = node_nc_fee(n, profile.order)
            if profile.nc < fee:
                return bought                # siradaki sinifin NodeCoin ucreti yetmiyor: MutateCoin onu bekler
            if profile.mc >= 1:
                profile.mc -= 1
                profile.nc -= fee
                profile.nodes[nid] = 1
                if n["slot"]:
                    profile.order.append(n["slot"][1])
                bought += 1
                changed = True
                break
    return bought


def buy_nodes(profile):
    """Sim oyuncusunun Node alim politikasi; politika profile.policy (NODE_POLICIES).
    MC ve NC alimlari ayni oturumda donusumlu yapilir: NC ile alinan bir ust Node, bekleyen MC'yi hemen harcanabilir kilar."""
    bought = buy_mc_nodes(profile)
    guard = 0
    while guard < 500:
        guard += 1
        best = pick_node(profile, nc_candidates(profile))
        if best is None:
            break
        profile.nc -= best[0]
        profile.nodes[best[1]["id"]] = profile.lv(best[1]["id"]) + 1
        bought += 1
        if profile.mc > 0:
            bought += buy_mc_nodes(profile)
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


def grant_rebirth_steps(profile, steps):
    """Rebirth basamaklarini isler: sayac ve basamak basina RC (sifirlama yapmaz)."""
    profile.rebirths += steps
    profile.rc += steps * P["rebirth_rc_per_rebirth"]
    profile.rc_earned += steps * P["rebirth_rc_per_rebirth"]


def do_rebirth(profile):
    """Rebirth: biriken haklarin hepsi birden kullanilir (sayac, RC), sonra sifirlamalar ve korunan degerler.
    Kullanilan basamak sayisini dondurur."""
    steps = max(1, profile.rebirth_rights())
    grant_rebirth_steps(profile, steps)
    profile.cycle_best = 0
    profile.cycle_cleared = 0
    profile.resolve = 0
    keep_merge = profile.lv("merge_mastery") if "rb_keep_merge" in profile.rb else 0
    profile.nodes = {"awakening": 1}     # Root (MajiMon Awakening) Rebirth'te sifirlanmaz
    profile.order = []                   # sinif alim sirasi da sifirlanir (Round 56 D)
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
    return steps


# ===========================================================================
# 10) TAM OYUN SIMULASYONU
# ===========================================================================

def simulate(seed=1, max_hours=40.0, stop_after_crown=True, verbose=False, policy="planned", max_runs=None):
    """Tek tohumla tam oyun simulasyonu (Crown'a, sure sinirina ya da run sinirina kadar); policy: NODE_POLICIES."""
    rng = random.Random(seed)
    random.seed(seed)
    prof = Profile()
    prof.policy = policy
    prof.policy_rng = random.Random(seed * 7919 + 13)
    milestones = {}
    while prof.time < max_hours * 3600:
        run = do_run(prof, rng, verbose=verbose)
        if prof.crown and stop_after_crown:
            break
        if max_runs and prof.runs >= max_runs:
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

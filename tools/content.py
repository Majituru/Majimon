# -*- coding: utf-8 -*-
"""
MAJIMON — TEK VERI KAYNAGI (Single Source of Truth)
====================================================
Bu dosya oyunun TUM sayisal parametrelerini ve icerik tablolarini tutar.
- tools/sim.py        -> bu veriyle denge simulasyonu yapar
- tools/build_excel.py-> Majimon_Balance_v2.0.xlsx dosyasini uretir
- tools/export_json.py-> godot_data/*.json dosyalarini uretir (Godot bunlari okur)
- tools/build_gdd.py  -> GDD tablolarini bu veriden doldurur

KURAL: Bir sayi degisecekse SADECE burada degisir, sonra scriptler yeniden calistirilir.
Kimlikler (id) kucuk harf snake_case ve INGILIZCE'dir; Godot kodu bu id'leri kullanir.
"""

VERSION = "2.0"

# ---------------------------------------------------------------------------
# 1) GLOBAL PARAMETRELER
# ---------------------------------------------------------------------------
PARAMS = {
    # --- Kat / dalga yapisi ---
    "waves_per_floor": 10,
    "boss_every": 10,                 # her 10. katin sonunda Region Boss
    "milestone_every": 50,            # F50/F100/F150/F200... "Milestone Boss"
    "act1_last_floor": 100,
    "act2_last_floor": 200,
    "endless_last_floor": 999,        # Endless tavani (final boss F999)

    # --- Dusman egrileri: deger(F) = base * growth^(F-1) ---
    "hp_base": 15.0,
    "hp_growth": 1.23,
    "dmg_base": 2.0,
    "dmg_growth": 1.14,
    "moncoin_base": 1.0,
    "moncoin_growth": 1.24,
    "nodecoin_base": 1.0,
    "nodecoin_growth": 1.18,
    "nodecoin_growth_overflow": 1.19,  # Rebirth: Node Overflow
    # --- Endless (F201-F999): dusman HP'si ayni egriyle (1.23) devam eder; dusman HASARI da 1.23 ile buyur (ana karakter cani
    #     Endless'ta sadece tavan esnemesiyle ~1.07/kat buyudugu icin; boylece hasar ve dayaniklilik duvari ayni yere denk gelir)
    "endless_dmg_growth": 1.23,         # DMG(F>200) = DMG(200) * 1.23^(dusman_kati - 200)
    "endless_upgrade_cap_per_floor": 1, # Endless'ta Upgrade tavani = normal tavan + 1 x (F - 200)  ("tavanlar esner")
    "endless_asc_floors": 4,            # Eternal Ascension: her seviye Endless dusmanlarini 4 kat ASAGIDAKI degerlerle hesaplatir
                                        #   dusman_kati(F) = F - 4*L  (sadece F>200; coin'ler GERCEK kattan)
    "endless_enemy_floor_min": 186,     # Ascension, Endless dusmanini en fazla bu katin statlarina kadar geri ceker
    "crown_ascension": 5,               # Crown odulu: Endless'a bu kadar Eternal Ascension seviyesiyle girilir (ilk Endless Boss duvar olmasin)
    "endless_asc_band": 10,             # Ascension seviyesi kazanimi: run baslangicindaki Endless rekorunun en fazla 10 kat
                                        #   altindaki (veya ustundeki) her Endless Boss kesimi = +1 seviye (run sonunda uygulanir)

    # --- Boss ---
    "boss_hp_mult": 25.0,
    "milestone_boss_hp_mult": 1.3,     # F50/F100/F150/F200 boss'larina EK carpan
    "boss_dmg_mult": 3.0,
    "boss_coin_mult": 10.0,            # Boss MonCoin & NodeCoin = 10x normal (Front) dusum
    "milestone_boss_coin_mult": 2.0,   # Milestone boss: ek x2
    "boss_rage_start_s": 45.0,         # 45 sn sonra Boss Ofkesi baslar
    "boss_rage_step_s": 10.0,
    "boss_rage_mult": 1.5,             # her 10 sn hasar x1.5 (stalemate engeli)
    "wave_rage_start_s": 20.0,         # normal dalga 20 sn'de temizlenmezse Dalga Ofkesi: her 5 sn dusman hasari x1.5 (kilitlenme engeli)
    "wave_rage_step_s": 5.0,
    "wave_rage_mult": 1.5,
    "boss_cc_duration_mult": 0.25,     # Boss'lara stun/root yerine 0.25 sureli "Stagger"
    "boss_cc_immunity_s": 8.0,

    # --- Durum etkileri (GDD §3.8; Godot gercek sureleri uygular, sim cc_factor ile yaklasik hesaplar) ---
    "burn_duration_s": 2.0,            # Burn: dot x vurus DPS'i / sn, yeni vurus sureyi yeniler
    "poison_duration_s": 4.0,          # Poison: vurus basina 1 yuk, yuk basina dot/5 x vurus DPS'i
    "poison_max_stacks": 5,
    "poison_stun_s": 0.5,              # QuajiMon: 5 yukte stun
    "earth_skill_stun_s": 0.5,         # EajiMon / QuajiMon skill'i (GDD'de sure yazmiyordu; QuajiMon stun'u ile ayni)
    "soak_duration_s": 2.0,
    "soak_slow": 0.20,                 # WajiMon: hareket -%20
    "deep_soak_slow": 0.35,            # TsujiMon: hareket -%35
    "deep_soak_attack_slow": 0.15,     # TsujiMon: saldiri hizi -%15
    "root_duration_s": 1.0,            # LiajiMon
    "verdant_root_duration_s": 1.5,    # VerjiMon
    "pull_radius_px": 120.0,           # AajiMon skill'i
    "hurricane_pull_radius_px": 180.0, # HurjiMon skill'i
    "mark_duration_s": 3.0,
    "shred_duration_s": 4.0,
    "knockback_px": 20.0,              # NajiMon kritigi / NovajiMon vurusu
    "life_skill_heal": 0.03,           # LiajiMon skill'i: ana karaktere Max HP'nin %3'u (her kullanimda)
    "verdant_skill_heal": 0.06,        # VerjiMon skill'i: %6
    "evolved_passive_mult": 1.5,       # pasif, sinifin Evolved/Fusion formu sahnedeyse x1.5 (GDD §4.4)
    "passive_mastery_k": 1.5,          # Rebirth Passive Mastery: farkli Fusion turu basina katlama
    "star_resonance_per_star": 0.25,   # Rebirth Star Resonance: Evolved hasari x(1 + 0.25 x yildiz)
    "decree_per_star": 0.35,           # Sovereign's Decree karti: x(1 + 0.35 x agirlikli yildiz)
    "fusion_star_weight": 3,           # agirlikli yildiz: Fusion yildizi = 3 (kullanici karari)
    "twin_evolution_chance": 0.25,     # Rebirth Twin Evolution: Evolve'da +2 yildiz sansi
    # sim yaklasimi (Godot Army.expected ayni hesabi yapar; Blitz Overrun ve test 7 kullanir)
    "sim_mouse_aoe_per_area": 1.5,     # Mouse alanindaki her +%100 -> 1.5 ek hedef esdegeri
    "sim_mouse_aoe_max": 6,            # en fazla 6 ek hedef
    "sim_cc_cap": 0.6,                 # siniflarin cc toplami en fazla %60 dusman DPS'i keser
    "visible_army_max": 12,            # sahnede en fazla 12 sprite, fazlasi "+N" rozeti (GDD §13.2)

    # --- Ana karakter ---
    "hero_base_hp": 20.0,              # + hero_hp_add (Vitality I: duz +can) ; sonra V(L) ve yuzde carpanlari
    "min_damage_per_hit": 1.0,
    "armor_cap": 0.80,                 # hasar azaltma tavani
    "armor_cap_endless": 0.85,
    "regen_cap": 0.10,                 # Max HP'nin %10'u / sn
    "regen_cap_endless": 0.12,
    "crit_chance_cap": 1.0,
    "crit_damage_base": 1.5,
    "skill_haste_cap": 0.55,
    "skill_haste_cap_chrono": 0.65,
    "skill_haste_cap_endless": 0.65,
    "second_wind_hp": 0.30,

    # --- Mouse ---
    "mouse_base_damage": 3.0,          # + mouse_dmg_add (Sharp Click I: duz +hasar); sonra M(L) ve yuzde carpanlari
    "mouse_strike_rate": 2.0,          # vurus/sn (Attack Speed ile carpilir)
    "manual_click_efficiency": 0.75,   # sim: Auto-Strike oncesi oyuncunun tutturdugu oran
    "mouse_base_radius_px": 18,        # alan vurusunun taban yaricapi; mouse_area_pct yokken vurus TEK hedeflidir (imlecin altindaki dusman)
    "mouse_bolt_s": 0.12,              # ana karakterin buyusunun hedefe ucus suresi; hasar buyu varinca islenir
    "mouse_click_buffer_s": 0.15,      # bekleme suresi bitmeden yapilan tiklama en cok bu kadar saklanir (sonra yok sayilir)
    "mouse_crit_base": 0.05,

    # --- Realm Upgrade menusu (MonCoin) ---
    "upgrade_cap_base": 20,            # Upgrade Cap I/II ile 20 -> 100 -> 250; Endless'ta +1/kat esner
    "upgrade_cap_per_rebirth": 0,
    "upgrade_overcap_growth": 1.5,     # YUMUSAK TAVAN: tavanin ustundeki n. seviye fiyati ayrica x1.5^n (alim hic durmaz, ama pahalanir)
    "upgrade_cost_growth": 1.25,       # fiyat(L) = taban * 1.25^L  (MonCoin 1.24/kat -> kat basina ~1 seviye)
    "upg_dmg_linear": 0.10,            # M(L) = (1+0.10L) * 2^(L/10)   (surekli us; Godot: pow(2.0, L/10.0))
    "upg_dmg_step": 2.0,
    "upg_hp_linear": 0.10,             # V(L) = (1+0.10L) * 2^(L/10)
    "upg_hp_step": 2.0,
    "upg_passive_linear": 0.10,        # P(L) = taban * (1+0.10L)

    # --- Majimon satin alma ---
    "unit_cost_base": 20.0,
    "unit_cost_growth": 1.20,
    "unit_cost_accel": 1.04,           # UnitCost(k) = taban x 1.20^k x 1.04^(k^2): ordu sinirsiz, egri dogal olarak ~x20-x40'ta durur
    "stack_tier_volley": 3,            # xN esikleri (GDD 4.2): x3 coklu atis gorseli
    "stack_tier_trail": 6,             # x6 buyuk atis + iz gorseli; x10 halka = Evolve hazir (evolve_req)
    "volley_bolts": 3,                 # x3'ten (ve Evolved formda) atis bu kadar parcadir; Spread modunda parcalar farkli dusmanlara gider
    "volley_focus_default": 1,         # 1 = sinif ilk kez acildiginda Focus (tum parcalar tek dusmana), 0 = Spread
    "evolve_req_base": 10,
    "evolve_req_min": 5,
    "evolve_power_mult": 1.5,          # Evolved form = harcanan birim gucu x1.5
    "evolve_fee_units": 1.0,           # Evolve ucreti = o sinifin siradaki birim fiyati x1

    # --- Fusion ---
    "fusion_transfer_base": 1.00,
    "fusion_overdrive_transfer": 0.30, # RC Fusion Overdrive: aktarim +0.30 (Synergy 5 sv ile en fazla 1.55)
    "fusion_crit_bonus": 0.05,         # Fusion kritigi = iki elementin buyuk temel kritigi + 0.05
    "fusion_skill_mult": 1.3,          # Fusion skill carpani = Evolved skill carpanlarinin ortalamasi x1.3
    "fusion_extra_targets": 1,         # Fusion hedefi = buyuk Evolved hedef sayisi + 1
    "fusion_extra_skill_targets": 2,   # Fusion skill hedefi = buyuk Evolved skill hedefi + 2
    "fusion_reserve_max": 0.50,        # Fusion Reserve kaydiricisi: MonCoin gelirinin en fazla %50'si Fusion ucretine ayrilir
    "fusion_fee_front_drops": 20.0,    # Fusion ucreti = 20 x MonCoinBase(F) (carpansiz taban On Sira dusumu; Rebirth/Coin Gain UYGULANMAZ -> Act 2/Endless'ta kucuk bir coin cukuru; asil bedel yildizlar)

    # --- Stamina (run saati; kullanici karari 2026-12-08) ---
    #   Max Stamina = (stamina_base + stamina_add) x PROD(1+stamina_pct) x stamina_step_mult^basamak
    #   basamak = Rekor Boss F100 ve ustu ise (RekorBoss - 100)/10 + 1 (en cok stamina_step_max); Act 1'de 0
    #   Tuketim/sn = StaminaDrain(F) x PROD(1+stamina_drain_pct) (carpan en az stamina_drain_min_mult)
    #   StaminaDrain: 1. bolge (F1-10) = stamina_drain_base; r. bolge (r>=2) = round(stamina_drain_r2 x growth^(r-2)); r en fazla 20
    #   Blitz katlarinda ve Boss savasinda tukenmez. Boss kesimi ve Boss Pass Stamina'yi %100 doldurur. 0 = run biter ("Exhausted").
    "stamina_base": 20.0,
    "stamina_drain_base": 1.0,
    "stamina_drain_r2": 5.0,
    "stamina_drain_growth": 3.0,
    "stamina_drain_min_mult": 0.4,
    "boss_kill_stamina_pct": 1.0,
    "stamina_step_mult": 3.0,          # Rekor Boss basamagi: F100'den itibaren kesilen her Region Boss Max Stamina'yi x3 yapar
                                       #   (= stamina_drain_growth: siradaki bolgenin tuketim artisini tam karsilar; Rebirth carpani YOK)
    "stamina_step_from_boss": 100,     #   ilk basamak F100 Boss'u (Act 1'de carpan yok: yalnizca Node'lar)
    "stamina_step_max": 10,            #   en cok 10 basamak (F190 Boss'u); Endless tuketimi F191-200 oraninda sabit oldugu icin butce de sabit kalir

    # --- Tam sayi kurali (kullanici karari 2026-12-08) ---
    #   Vurus, alinan hasar, dusman cani ve coin dusumu tam sayidir: kesirli beklenen deger agirlikli yuvarlanir
    #   (5.4 -> %60 ihtimalle 5, %40 ihtimalle 6); boylece hicbir yuzde bonus kaybolmaz. Fiyatlar round_coin ile yuvarlanir.
    "coin_round_below": 1000.0,        # bu degerin altindaki fiyatlar en yakin tam sayiya yuvarlanir (en az 1)

    # --- Momentum Climb (Revive): her run F1'den, 0 Majimon / 0 MonCoin ile baslar ---
    #   Rekor Boss (B) = bu dongude kesilen en yuksek Boss. Boss Pass: kesilmis Boss'lar tekrar cikmaz, odulleri verilir.
    #   Blitz: F1..B-cruise katlarinda katin tum dalgalari tek seferde gelir (Blitz Path Node seviyesi).
    #   Trail Memory: Blitz disindaki gecilmis katlarda (F<=B) daha az dalga; katin toplam coin'i korunur.
    "blitz_cruise_floors": [6, 5, 4, 3, 2, 2],  # Blitz Path seviyesi 0..5 -> Blitz, Rekor Boss'un bu kadar kat altinda biter
    "blitz_min_cruise": 2,              # Swift Return ile Cruise bolgesi en az 2 kat kalir
    "cruise_wave_gap_s": 0.4,           # Cruise (gecilmis kat): dalga arasi bekleme 1.0 -> 0.4 sn
    "cruise_floor_transition_s": 1.0,   # Cruise: kat gecisi 2.0 -> 1.0 sn
    "blitz_wave_stagger_s": 0.15,       # Blitz: ardisik dalgalarin dogma araligi (normalde dalga bitimi + 2.0 sn)
    "blitz_enemy_speed_mult": 2.5,      # Blitz: dusman yurume hizi carpani
    "blitz_floor_transition_s": 0.2,    # Blitz: kat gecisi 2.0 sn -> 0.2 sn
    "blitz_overrun_s": 1.0,             # Ezici guc: ordunun toplam DPS'i katin toplam canini bu surede eritiyorsa
    "blitz_overrun_floor_s": 0.15,      #   kat aninda duser (bu kadar surer; gorselde dusmanlar dogar dogmaz patlar)
    "blitz_guard_s": 8.0,               # Blitz dusmanlari hasar vermez (gecilmis katin "yanki"lari). Bir Blitz kati 8 sn'de
                                        #   temizlenemezse Blitz o run icin biter: katin kalan dusmanlari normal dalgalar olarak gelir.
    "trail_thin_cap": 0.30,             # Trail Memory dalga azaltma tavani (10 dalga -> 7)
    "swift_return_reach": 2,            # RC Swift Return: Blitz 2 kat daha ileri gider
    "swift_return_speed_mult": 1.5,     # RC Swift Return: Blitz dusmanlari ek x1.5 hizli gelir

    # --- Bolge element avantaji ---
    #   Avantaj(F) = region_advantage_bonus + region_advantage_step x ((bolge-1) // region_advantage_tier), bolge en fazla 20
    #   (bolge 1-5: +%25, 6-10: +%50, 11-15: +%75, 16-20 ve Endless: +%100) -> ileride dogru element secimi sart olur
    "region_advantage_bonus": 0.25,
    "region_advantage_step": 0.25,
    "region_advantage_tier": 5,

    # --- Kart ---
    "card_every_floors": 10,           # Kart Kilometre Tasi: run'da her 10 kat temizlenince 1 kart hakki birikir (Boss'tan bagimsiz;
                                       #   ekrana kendiliginden gelmez, HUD'daki "Select Card" butonuyla istenince acilir)
    "card_choices_base": 3,
    "double_card_chance": 0.20,
    # Mekanik kartlarin sayilari (GDD 9.5; oyun gercek mekanigi uygular, sim sim_value yaklasimini kullanir)
    "chain_strike_every": 5,           # Chain Strike: her 5. Mouse vurusu
    "chain_strike_targets": 3,         # ... en yakin 3 dusmana zincirlenir
    "chill_radius_px": 120,            # Chilling Field: ana karakterin onundeki alan
    "chill_area_per_stack": 0.10,      # ... ek yigin basina alan +%10
    "vampiric_kills": 10,              # Vampiric Harvest: her 10 oldurmede iyilesme
    "low_hp_threshold": 0.30,          # Executioner's Mark: canin %30 alti
    "skill_echo_power": 0.5,           # Skill Echo: tekrar %50 guc
    "kinetic_radius_px": 60,           # Kinetic Burst dalgasi yaricapi
    "poison_wave_radius_px": 80,       # Tremor Echo: stun bitince zehir dalgasi
    "frenzy_duration_s": 3.0,          # Soul Siphon: infazdan sonra hasar penceresi
    "permafrost_freeze_s": 2.0,        # Permafrost Mire: donma suresi
    "permafrost_poison_bonus": 1.0,    # ... +%100 zehir hasari
    "overheal_window_s": 5.0,          # Circle of Rebirth: tasan iyilesme penceresi
    "boss_pct_hp_div": 6,              # Max HP yuzdesi hasari Boss'ta /6 (GDD 3.4)
    "convergence_nova_mult": 5.0,      # Cataclysmic Convergence: nova = o skill'in 5 kati

    # --- Rebirth ---
    "rebirth_moncoin_mult": 10.0,
    "rebirth_nodecoin_mult": 3.0,
    "rebirth_rc_per_rebirth": 1,
    "endless_rc_per_threshold": 1,     # F200 ustu her yeni 10'luk Boss ilk kesimde 1 RC
    "eternal_power_per_rc": 0.10,      # agac bittikten sonra her RC: +%10 hasar ve +%10 Max HP
    "boss_mutatecoin": [1, 2, 3],      # Region Boss ilk kesiminde MutateCoin: temel / Mutate Abundance I / II
    "mutate_abundance_rebirth_mc": 2,  # RC Mutate Abundance II: her Rebirth basinda +2 MutateCoin
    "remembered_path_below_gate": 50,  # RC Remembered Path: yeni kesilen kapinin 50 kat altina kadarki Boss'lar kesilmis sayilir

    # --- Zaman / sahne (sim ve oyun) ---
    "spawn_distance_px": 440,
    "wave_gap_s": 1.0,
    "slot_stagger_s": 0.5,
    "floor_transition_s": 2.0,
    "run_end_pause_s": 1.8,            # run bitince (olum, yorulma, Retreat...) Ozet'ten once bitis yazisi + animasyon; tiklama atlar
    "run_end_skip_after_s": 0.35,      # bitis yazisi en az bu kadar gorunur (yanlis tiklama atlamasin)
    "revive_pause_s": 0.9,             # Revive: ilk dalgadan once ana karakterin dogus animasyonu (yalniz goruntu)
    "continuous_wave_gap_s": 0.4,      # Continuous Wave Node'u: dalga arasi bekleme 1.0 -> 0.4 sn
    "swarm_group_size": 3,
    "wave_base_slots": 2,              # dalga basina temel dusman yuvasi (Wave Density ile +1/seviye)
    "boss_kill_heal_pct": 1.0,         # Region Boss kesilince ana karakter Max HP'nin %100'une iyilesir

    # --- Node fiyat uretici (tf = hedef efektif kat) ---
    # Node seviye fiyati = 10^C(tf); C, asagidaki (tf, log10 fiyat) dayanak noktalari arasinda DOGRUSAL enterpolasyondur.
    # Dayanaklar "o katta biten bir run'in beklenen NodeCoin geliri"nin ~%14'udur (calibrate.py --fit hesaplar):
    # ilk seviyeler 1-2 NodeCoin, her run birkac seviye aldirir, fiyat katla birlikte ustel buyur.
    # tf 100'den sonra kat basina +0.095 (x1.245) devam eder (Act 2 Node'lari; efektif kat = kat + 6.64 x Rebirth, cunku x3 NodeCoin = 1.18^6.64).
    "node_cost_anchors": [[1, 0.0], [2, 0.583], [3, 0.872], [4, 1.071], [5, 1.231], [6, 1.369], [8, 1.61], [10, 1.813],
                          [12, 2.02], [14, 2.181], [17, 2.413], [20, 2.638], [25, 3.019], [30, 3.548], [35, 4.038], [40, 4.635],
                          [50, 5.475], [60, 6.473], [70, 7.191], [80, 8.349], [90, 9.068], [100, 9.786]],
    "node_cost_slope_after": 0.095,
    "node_cost_scale": 0.0,            # log10 kaydirma (kalibrasyon dugmesi): +0.1 = tum Node'lar %26 pahali
}

# ---------------------------------------------------------------------------
# 2) DUSMAN ROLLERI (Ön Sıra, Tank, Arka Sıra, Sürü, Boss)
# ---------------------------------------------------------------------------
ENEMY_ROLES = {
    #        hp_mult dmg_mult atk_int  speed  stop_px resist coin_mult  ranged
    "front": dict(hp=1.0, dmg=1.0, interval=1.0, speed=100, stop=30, resist=0.00, coin=1.0, ranged=False, name_tr="Ön Sıra"),
    "tank":  dict(hp=2.5, dmg=1.3, interval=1.6, speed=60, stop=30, resist=0.20, coin=2.0, ranged=False, name_tr="Tank"),
    "back":  dict(hp=0.7, dmg=0.5, interval=1.8, speed=90, stop=200, resist=0.00, coin=1.2, ranged=True, name_tr="Arka Sıra"),
    "swarm": dict(hp=0.3, dmg=0.35, interval=0.7, speed=150, stop=30, resist=0.00, coin=0.4, ranged=False, name_tr="Sürü (x3 grup)"),
    "boss":  dict(hp=None, dmg=None, interval=1.5, speed=60, stop=50, resist=0.25, coin=None, ranged=False, name_tr="Region Boss"),
}

# Dalga deseni: wave w (0..9), slot i -> role = WAVE_PATTERN[(w + 3*i) % 10]
WAVE_PATTERN = ["front", "front", "swarm", "front", "back", "front", "swarm", "tank", "back", "front"]
# Rollerin ilk gorulmeye basladigi kat (oyunun cok basinda sadece Ön Sıra gelir)
ROLE_UNLOCK_FLOOR = {"front": 1, "swarm": 2, "back": 4, "tank": 6}

# ---------------------------------------------------------------------------
# 3) MAJIMON SINIFLARI (9)
# ---------------------------------------------------------------------------
# dmg: vurus basi hasar, rate: vurus/sn, crit: TABAN kritik sansi (tavan degil!)
# targets: bir vurusun etkiledigi hedef sayisi (birincil dahil), sec: ikincil hedeflere hasar orani
# dot: zamanla hasarin vurus DPS'ine orani (sim yaklasimi), skill_*: aktif yetenek
CLASSES = [
    dict(id="naji", element="normal", base="NajiMon", evo="NovajiMon", dmg=10, rate=1.20, crit=0.30,
         targets=1, sec=0.0, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.03,
         skill_mult=4.0, skill_targets=4, skill_cd=8.0,
         evo_targets=2, evo_sec=0.6, evo_dot=0.0, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.05,
         evo_crit_bonus=0.15, evo_critdmg_bonus=0.5, evo_skill_mult=7.0, evo_skill_targets=6,
         hit_type_tr="Tekli / Ricochet", passive=None,
         basic="Kinetic Bolt", basic_fx="Precision Crit", skill="Kinetic Shockwave",
         evo_basic="Hyper Pulse", evo_fx="Overcrit", evo_skill="Astral Shockwave"),
    dict(id="fire", element="fire", base="FajiMon", evo="InfajiMon", dmg=16, rate=0.75, crit=0.15,
         targets=3, sec=0.5, dot=0.33, mark=0.0, shred=0.0, execute=0.0, cc=0.0,
         skill_mult=5.0, skill_targets=5, skill_cd=10.0,
         evo_targets=4, evo_sec=0.6, evo_dot=0.75, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.0,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=8.0, evo_skill_targets=8,
         hit_type_tr="Alan (AoE)", passive="fire",
         basic="Ember Bolt", basic_fx="Burn", skill="Magma Eruption",
         evo_basic="Blaze Orb", evo_fx="Intense Burn", evo_skill="Supernova"),
    dict(id="water", element="water", base="WajiMon", evo="TsujiMon", dmg=11, rate=1.10, crit=0.15,
         targets=2, sec=0.4, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.08,
         skill_mult=4.0, skill_targets=5, skill_cd=9.0,
         evo_targets=3, evo_sec=0.5, evo_dot=0.0, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.15,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=6.0, evo_skill_targets=8,
         hit_type_tr="Tekli / Dalga", passive="water",
         basic="Aqua Jet", basic_fx="Soak", skill="Tidal Bomb",
         evo_basic="Hydro Spear", evo_fx="Deep Soak", evo_skill="Abyssal Tsunami"),
    dict(id="earth", element="earth", base="EajiMon", evo="QuajiMon", dmg=15, rate=0.70, crit=0.10,
         targets=3, sec=0.5, dot=0.24, mark=0.0, shred=0.0, execute=0.0, cc=0.08,
         skill_mult=3.5, skill_targets=5, skill_cd=11.0,
         evo_targets=4, evo_sec=0.6, evo_dot=0.48, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.14,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=5.5, evo_skill_targets=8,
         hit_type_tr="Alan (AoE)", passive="earth",
         basic="Venom Stone", basic_fx="Poison", skill="Tectonic Rupture",
         evo_basic="Blight Boulder", evo_fx="Corrosive Poison", evo_skill="Cataclysmic Quake"),
    dict(id="air", element="air", base="AajiMon", evo="HurjiMon", dmg=9, rate=1.50, crit=0.20,
         targets=3, sec=0.6, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.05,
         skill_mult=3.0, skill_targets=6, skill_cd=10.0,
         evo_targets=5, evo_sec=1.0, evo_dot=0.0, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.10,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=4.5, evo_skill_targets=9,
         hit_type_tr="Delici (Pierce)", passive="air",
         basic="Gale Blade", basic_fx="Pierce", skill="Tempest Vortex",
         evo_basic="Cyclone Crescent", evo_fx="Multi-Pierce", evo_skill="Eye of the Hurricane"),
    dict(id="light", element="light", base="LajiMon", evo="RadjiMon", dmg=12, rate=1.05, crit=0.30,
         targets=1, sec=0.0, dot=0.0, mark=0.15, shred=0.0, execute=0.0, cc=0.0,
         skill_mult=5.0, skill_targets=3, skill_cd=9.0,
         evo_targets=1, evo_sec=0.0, evo_dot=0.0, evo_mark=0.30, evo_shred=0.0, evo_execute=0.0, evo_cc=0.0,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=8.0, evo_skill_targets=5,
         hit_type_tr="Tekli / Sütun", passive="light",
         basic="Radiant Bolt", basic_fx="Mark", skill="Solar Pillar",
         evo_basic="Solar Lance", evo_fx="Radiant Mark", evo_skill="Heavenly Convergence"),
    dict(id="void", element="void", base="VajiMon", evo="SinjiMon", dmg=14, rate=0.85, crit=0.15,
         targets=2, sec=0.5, dot=0.0, mark=0.0, shred=0.30, execute=0.0, cc=0.04,
         skill_mult=6.0, skill_targets=5, skill_cd=12.0,
         evo_targets=3, evo_sec=0.6, evo_dot=0.0, evo_mark=0.0, evo_shred=0.60, evo_execute=0.0, evo_cc=0.06,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=9.0, evo_skill_targets=8,
         hit_type_tr="Temas / Kara Delik", passive="void",
         basic="Null Orb", basic_fx="Armor Shred", skill="Singularity",
         evo_basic="Abyssal Sphere", evo_fx="Total Shred", evo_skill="Supermassive Collapse"),
    dict(id="life", element="life", base="LiajiMon", evo="VerjiMon", dmg=10, rate=1.15, crit=0.10,
         targets=2, sec=0.5, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.08,
         skill_mult=3.0, skill_targets=5, skill_cd=10.0,
         evo_targets=3, evo_sec=0.6, evo_dot=0.12, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.15,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=4.5, evo_skill_targets=8,
         hit_type_tr="Çoklu Ok / Alan", passive="life",
         basic="Thorn Dart", basic_fx="Root", skill="Overgrowth",
         evo_basic="Briar Volley", evo_fx="Entangle", evo_skill="World Tree's Embrace"),
    dict(id="death", element="death", base="DajiMon", evo="ReajiMon", dmg=13, rate=1.00, crit=0.25,
         targets=1, sec=0.0, dot=0.0, mark=0.0, shred=0.0, execute=0.08, cc=0.0,
         skill_mult=4.0, skill_targets=5, skill_cd=10.0,
         evo_targets=2, evo_sec=0.8, evo_dot=0.0, evo_mark=0.0, evo_shred=0.0, evo_execute=0.15, evo_cc=0.0,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=6.0, evo_skill_targets=8,
         hit_type_tr="Tırpan / İnfaz", passive="death",
         basic="Soul Scythe", basic_fx="Execute", skill="Reaper's Harvest",
         evo_basic="Phantom Cleaver", evo_fx="Grim Execute", evo_skill="Soul Apocalypse"),
]
# Dusuk sayili baslangic (kullanici karari 2026-12-08): sinif vurus hasarlari x0.25 olceklenir (NajiMon 2.5, FajiMon 4 ...).
# Oranlar korunur; vuruslar oyunda agirlikli yuvarlamayla tam sayi gorunur.
UNIT_DMG_SCALE = 0.25
for _c in CLASSES:
    _c["dmg"] = round(_c["dmg"] * UNIT_DMG_SCALE, 2)
CLASS_BY_ID = {c["id"]: c for c in CLASSES}
ELEMENTS = ["fire", "water", "earth", "air", "light", "void", "life", "death"]

# Pasifler: taban deger (Pasif Upgrade seviyesi L ile: deger = taban * (1 + 0.10*L))
# Evolved form sahnedeyse x1.5; Fusion katlamasi: carpan = max(1, k * farkli_fusion_turu), k=1 (Passive Mastery ile 1.5)
PASSIVES = {
    "fire":  dict(stat="dmg_all_pct",     base=0.10, text_tr="Mouse ve tüm Majimon hasarı +%{v}"),
    "water": dict(stat="regen_pct",       base=0.004, text_tr="Ana karakter Health Regen +%{v} Max HP/sn"),
    "earth": dict(stat="armor_pts",       base=0.02, text_tr="Ana karakter Armor +{v} puan (hasar azaltma)"),
    "air":   dict(stat="speed_all_pct",   base=0.06, text_tr="Mouse ve tüm Majimon Attack Speed +%{v}"),
    "light": dict(stat="crit_chance_add", base=0.02, text_tr="Mouse ve tüm Majimon Crit Chance +%{v}"),
    "void":  dict(stat="mouse_area_pct",  base=0.08, text_tr="Mouse Attack alanı +%{v}"),
    "life":  dict(stat="hero_hp_pct",     base=0.12, text_tr="Ana karakter Max HP +%{v}"),
    "death": dict(stat="crit_damage_add", base=0.10, text_tr="Mouse ve tüm Majimon Crit Damage +{v}x"),
}

# Realm Upgrade menusu satirlari (MonCoin) — taban fiyat; fiyat(L) = taban * 1.25^L (L = mevcut seviye)
UPGRADE_LINES = {
    "mouse_attack":  dict(base_cost=4.0,  kind="dmg",     name_tr="Mouse Attack", name_en="Mouse Attack"),
    "hero_vitality": dict(base_cost=5.0,  kind="hp",      name_tr="Hero Vitality", name_en="Hero Vitality"),
    "class_power":   dict(base_cost=12.0, kind="dmg",     name_tr="{class} Gücü", name_en="{class} Power"),
    "passive":       dict(base_cost=50.0, kind="passive", name_tr="{class} Pasifi", name_en="{class} Passive"),
}

# ---------------------------------------------------------------------------
# 4) NORMAL NODE AGACI (92 Node)
# ---------------------------------------------------------------------------
# Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: KD diyagonal;
# stamina: KB diyagonal (-d-l, -d+l)
# currency: "nc" (NodeCoin) | "mc" (MutateCoin)
# cost: 1. seviye fiyati; r: seviye fiyat carpani (fiyat(L)=round(cost*r^(L-1)), L=1..max)
# effects: [(stat, deger_seviye_basi)]  -> ayni Node'un seviyeleri TOPLANIR; farkli Node'lar CARPILIR.
# sim_w: simulasyondaki satin alma onceligi agirligi (oyunla ilgisi yok)
def N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency="nc",
      sim_w=1.0, sealed_until_rebirth=False, unlocks=None):
    return dict(id=id, branch=branch, tier=tier, d=d, l=l, parent=parent, max_lv=max_lv, cost=cost, r=r,
                effects=effects, name=name, desc_tr=desc_tr, desc_en=desc_en, currency=currency,
                sim_w=sim_w, sealed_until_rebirth=sealed_until_rebirth, unlocks=unlocks or [])

R_STD, R_ECO = 1.35, 1.50

NODES = [
    # ---------------- ROOT & NajiMon govdesi ----------------
    N("awakening", "root", 0, 0, 0, None, 1, 1, 1.0, [], "MajiMon Awakening",
      "NajiMon satın almayı açar; ağacın dallarını görünür kılar.", "Unlocks NajiMon; reveals the branches of the tree.",
      unlocks=["class:naji"], sim_w=99),
    N("naji_mastery_1", "naji", 1, 1, 0, "awakening", 5, 25, R_STD, [("class_dmg_pct:naji", 0.20), ("class_speed_pct:naji", 0.05)],
      "NajiMon Mastery I", "NajiMon/NovajiMon hasarı +%20, saldırı hızı +%5 (seviye başına).",
      "NajiMon/NovajiMon damage +20%, attack speed +5% per level."),
    N("naji_mastery_2", "naji", 2, 2, 0, "naji_mastery_1", 5, 15000, R_STD, [("class_dmg_pct:naji", 0.40), ("class_speed_pct:naji", 0.08)],
      "NajiMon Mastery II", "NajiMon/NovajiMon hasarı +%40, saldırı hızı +%8 (seviye başına).",
      "NajiMon/NovajiMon damage +40%, attack speed +8% per level."),
    N("novaji_evolve", "naji", 2, 3, 0, "naji_mastery_2", 1, 1, 1.0, [], "NovajiMon Evolve",
      "NajiMon → NovajiMon Evolve'unu açar.", "Unlocks NajiMon → NovajiMon evolution.", currency="mc", unlocks=["evolve:naji"]),

    # ---------------- STAMINA (Kuzey-Bati diyagonali; run saati) ----------------
    # Endurance I-II: 1. bolge (duz ek). Endurance III: 2. bolge (x5). Endurance IV-XI: 3.-10. bolgeler (her biri x3).
    # Her bolgenin tuketimi bir oncekinin kati oldugu icin o bolgenin Endurance Node'u alinmadan Boss'a yurunemez.
    N("endurance_1", "stamina", 1, 1, 0, "awakening", 5, 1, R_STD, [("stamina_add", 8)], "Endurance I",
      "Max Stamina +8 (seviye başına).", "Max Stamina +8 per level.", sim_w=2),
    N("endurance_2", "stamina", 1, 2, 0, "endurance_1", 5, 1, R_STD, [("stamina_add", 36)], "Endurance II",
      "Max Stamina +36 (seviye başına).", "Max Stamina +36 per level.", sim_w=2),
    N("endurance_3", "stamina", 1, 3, 0, "endurance_2", 5, 1, R_STD, [("stamina_pct", 0.8)], "Endurance III",
      "Max Stamina +%80 (seviye başına).", "Max Stamina +80% per level.", sim_w=2),
    N("endurance_4", "stamina", 2, 4, 0, "endurance_3", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance IV",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("endurance_5", "stamina", 2, 5, 0, "endurance_4", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance V",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("endurance_6", "stamina", 2, 6, 0, "endurance_5", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance VI",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("endurance_7", "stamina", 3, 7, 0, "endurance_6", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance VII",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("endurance_8", "stamina", 3, 7, 1, "endurance_7", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance VIII",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("endurance_9", "stamina", 3, 6, 1, "endurance_8", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance IX",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("endurance_10", "stamina", 4, 5, 1, "endurance_9", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance X",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("endurance_11", "stamina", 4, 4, 1, "endurance_10", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance XI",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
    N("steady_pace", "stamina", 2, 3, -1, "endurance_3", 5, 1, R_STD, [("stamina_drain_pct", -0.04)], "Steady Pace",
      "Stamina tüketimi -%4 (seviye başına).", "Stamina drain -4% per level.", sim_w=2),
    N("deep_breath", "stamina", 3, 5, -1, "endurance_5", 5, 1, R_STD, [("stamina_drain_pct", -0.05)], "Deep Breath",
      "Stamina tüketimi -%5 (seviye başına).", "Stamina drain -5% per level.", sim_w=2),

    # ---------------- HEALTH (Kuzey) ----------------
    N("vitality_1", "health", 1, 1, 0, "awakening", 5, 5, R_STD, [("hero_hp_add", 5)], "Vitality I",
      "Ana karakter Max HP +5 (seviye başına).", "Hero Max HP +5 per level."),
    N("regen_1", "health", 1, 2, -1, "vitality_1", 5, 15, R_STD, [("regen_pct", 0.004)], "Regeneration I",
      "Saniyede Max HP'nin %0.4'ü kadar can yenileme (seviye başına; tavan %10/sn).", "Regenerate 0.4% Max HP/s per level (cap 10%/s)."),
    N("recruit_1", "health", 1, 2, 0, "vitality_1", 5, 60, R_ECO, [("unit_cost_pct", -0.03)], "Recruiter I",
      "Majimon birim fiyatı -%3 (seviye başına).", "Majimon unit price -3% per level."),
    N("unlock_water", "health", 1, 2, 1, "vitality_1", 1, 1, 1.0, [], "Unlock: WajiMon",
      "WajiMon sınıfını açar.", "Unlocks the WajiMon class.", currency="mc", unlocks=["class:water"]),
    N("regen_2", "health", 2, 3, -1, "regen_1", 5, 2500, R_STD, [("regen_mult_pct", 0.25)], "Regeneration II",
      "Tüm Health Regen etkisi +%25 (seviye başına; can yenilemeyi çarpar).", "All Health Regen +25% per level (multiplicative)."),
    N("vitality_2", "health", 2, 3, 0, "recruit_1", 5, 900, R_STD, [("hero_hp_pct", 0.35)], "Vitality II",
      "Ana karakter Max HP +%35 (seviye başına).", "Hero Max HP +35% per level."),
    N("water_passive", "health", 1, 3, 1, "unlock_water", 1, 80, 1.0, [], "WajiMon Passive",
      "WajiMon Health Regen pasifini açar (Upgrade menüsünde geliştirilir).", "Activates the WajiMon Health Regen passive.",
      unlocks=["passive:water"]),
    N("unlock_life", "health", 2, 4, -1, "regen_2", 1, 1, 1.0, [], "Unlock: LiajiMon",
      "LiajiMon sınıfını açar.", "Unlocks the LiajiMon class.", currency="mc", unlocks=["class:life"]),
    N("recruit_2", "health", 2, 4, 0, "vitality_2", 5, 15000, R_ECO, [("unit_cost_pct", -0.04)], "Recruiter II",
      "Majimon birim fiyatı -%4 (seviye başına).", "Majimon unit price -4% per level."),
    N("evolve_water", "health", 2, 4, 1, "water_passive", 1, 1, 1.0, [], "Evolve: TsujiMon",
      "WajiMon → TsujiMon Evolve'unu açar.", "Unlocks WajiMon → TsujiMon evolution.", currency="mc", unlocks=["evolve:water"]),
    N("life_passive", "health", 2, 5, -1, "unlock_life", 1, 9000, 1.0, [], "LiajiMon Passive",
      "LiajiMon Max HP pasifini açar.", "Activates the LiajiMon Max HP passive.", unlocks=["passive:life"]),
    N("vitality_3", "health", 3, 5, 0, "recruit_2", 5, 150000, R_STD, [("hero_hp_pct", 0.50)], "Vitality III",
      "Ana karakter Max HP +%50 (seviye başına).", "Hero Max HP +50% per level."),
    N("evolve_life", "health", 3, 6, -1, "life_passive", 1, 1, 1.0, [], "Evolve: VerjiMon",
      "LiajiMon → VerjiMon Evolve'unu açar.", "Unlocks LiajiMon → VerjiMon evolution.", currency="mc", unlocks=["evolve:life"]),
    N("second_wind", "health", 3, 6, 0, "vitality_3", 1, 800000, 1.0, [("second_wind", 1)], "Second Wind",
      "Her run'da 1 kez can 0'a inince %30 HP ile hayatta kalır.", "Once per run, survive lethal damage at 30% HP."),
    N("vitality_4", "health", 4, 7, 0, "second_wind", 5, 20000000, R_STD, [("hero_hp_pct", 0.80)], "Vitality IV",
      "Ana karakter Max HP +%80 (seviye başına).", "Hero Max HP +80% per level."),
    N("recruit_3", "health", 4, 7, 1, "second_wind", 5, 40000000, R_ECO, [("unit_cost_pct", -0.05)], "Recruiter III",
      "Majimon birim fiyatı -%5 (seviye başına).", "Majimon unit price -5% per level."),

    # ---------------- ATTACK (Dogu) ----------------
    N("sharp_click_1", "attack", 1, 1, 0, "awakening", 5, 5, R_STD, [("mouse_dmg_add", 1)], "Sharp Click I",
      "Mouse Attack hasarı +1 (seviye başına).", "Mouse Attack damage +1 per level."),
    N("auto_strike", "attack", 1, 2, -1, "sharp_click_1", 1, 20, 1.0, [("auto_strike", 1)], "Auto-Strike",
      "İmlecin altındaki alana otomatik vurur; tıklama zorunluluğu kalkar.", "Automatically strikes under the cursor; no clicking needed.", sim_w=5),
    N("swift_strike_1", "attack", 1, 2, 0, "sharp_click_1", 5, 35, R_STD, [("speed_all_pct", 0.10)], "Swift Strike I",
      "Mouse ve tüm Majimon Attack Speed +%10 (seviye başına).", "Mouse and all Majimon Attack Speed +10% per level."),
    N("unlock_fire", "attack", 1, 2, 1, "sharp_click_1", 1, 1, 1.0, [], "Unlock: FajiMon",
      "FajiMon sınıfını açar.", "Unlocks the FajiMon class.", currency="mc", unlocks=["class:fire"]),
    N("sharp_click_2", "attack", 2, 3, -1, "auto_strike", 5, 900, R_STD, [("mouse_dmg_pct", 0.40)], "Sharp Click II",
      "Mouse Attack hasarı +%40 (seviye başına).", "Mouse Attack damage +40% per level."),
    N("majimon_might_1", "attack", 2, 3, 0, "swift_strike_1", 5, 1500, R_STD, [("majimon_dmg_pct", 0.25)], "Majimon Might I",
      "Tüm Majimon'ların düz vuruş ve skill hasarı +%25 (seviye başına).", "All Majimon basic and skill damage +25% per level."),
    N("fire_passive", "attack", 1, 3, 1, "unlock_fire", 1, 100, 1.0, [], "FajiMon Passive",
      "FajiMon Attack % pasifini açar.", "Activates the FajiMon Attack % passive.", unlocks=["passive:fire"]),
    N("backline_focus", "attack", 2, 4, -1, "sharp_click_2", 3, 5000, R_ECO, [("backline_focus", 1)], "Backline Focus",
      "Seçilen 1 / 2 / 3 Majimon sınıfı doğrudan arka sıradaki menzilli düşmanlara odaklanır.",
      "1 / 2 / 3 chosen Majimon classes may target ranged back-row enemies directly.", sim_w=0.4),
    N("majimon_might_2", "attack", 3, 4, 0, "majimon_might_1", 5, 250000, R_STD, [("majimon_dmg_pct", 0.45)], "Majimon Might II",
      "Tüm Majimon hasarı +%45 (seviye başına).", "All Majimon damage +45% per level."),
    N("evolve_fire", "attack", 2, 4, 1, "fire_passive", 1, 1, 1.0, [], "Evolve: InfajiMon",
      "FajiMon → InfajiMon Evolve'unu açar.", "Unlocks FajiMon → InfajiMon evolution.", currency="mc", unlocks=["evolve:fire"]),
    N("unlock_air", "attack", 2, 4, 2, "fire_passive", 1, 1, 1.0, [], "Unlock: AajiMon",
      "AajiMon sınıfını açar.", "Unlocks the AajiMon class.", currency="mc", unlocks=["class:air"]),
    N("swift_strike_2", "attack", 3, 5, -1, "backline_focus", 5, 120000, R_STD, [("speed_all_pct", 0.15)], "Swift Strike II",
      "Mouse ve tüm Majimon Attack Speed +%15 (seviye başına).", "Mouse and all Majimon Attack Speed +15% per level."),
    N("skill_haste_1", "attack", 3, 5, 0, "majimon_might_2", 5, 600000, R_ECO, [("skill_haste", 0.05)], "Skill Haste I",
      "Majimon skill bekleme süresi -%5 (seviye başına).", "Majimon skill cooldown -5% per level."),
    N("air_passive", "attack", 2, 5, 2, "unlock_air", 1, 12000, 1.0, [], "AajiMon Passive",
      "AajiMon Attack Speed % pasifini açar.", "Activates the AajiMon Attack Speed % passive.", unlocks=["passive:air"]),
    N("majimon_might_3", "attack", 4, 6, 0, "skill_haste_1", 5, 25000000, R_STD, [("majimon_dmg_pct", 0.75)], "Majimon Might III",
      "Tüm Majimon hasarı +%75 (seviye başına).", "All Majimon damage +75% per level."),
    N("evolve_air", "attack", 3, 6, 2, "air_passive", 1, 1, 1.0, [], "Evolve: HurjiMon",
      "AajiMon → HurjiMon Evolve'unu açar.", "Unlocks AajiMon → HurjiMon evolution.", currency="mc", unlocks=["evolve:air"]),
    N("skill_haste_2", "attack", 4, 7, 0, "majimon_might_3", 5, 60000000, R_ECO, [("skill_haste", 0.06)], "Skill Haste II",
      "Skill bekleme süresi -%6 (seviye başına; toplam tavan -%55).", "Skill cooldown -6% per level (total cap -55%)."),

    # ---------------- UTILITY (Bati) ----------------
    N("coin_gain_1", "utility", 1, 1, 0, "awakening", 5, 10, R_ECO, [("moncoin_pct", 0.20)], "Coin Gain I",
      "MonCoin kazanımı +%20 (seviye başına).", "MonCoin gain +20% per level."),
    N("armor_1", "utility", 1, 2, -1, "coin_gain_1", 5, 15, R_STD, [("armor_pts", 0.03)], "Armor I",
      "Ana karakter Armor +3 puan (= %3 hasar azaltma, seviye başına; tavan %80).", "Hero Armor +3 points (3% damage reduction) per level (cap 80%)."),
    N("wave_density_1", "utility", 1, 2, 0, "coin_gain_1", 5, 60, R_ECO, [("wave_density", 1)], "Wave Density I",
      "Dalga başına gelen düşman yuvası +1 (seviye başına).", "Enemy slots per wave +1 per level."),
    N("blast_radius_1", "utility", 1, 2, 1, "coin_gain_1", 5, 30, R_STD, [("mouse_area_pct", 0.15)], "Blast Radius I",
      "Mouse Attack tek hedef yerine alana vurur. Alan +%15 (seviye başına).", "Mouse Attack strikes an area instead of one target. Area +15% per level."),
    N("auto_upgrade", "utility", 1, 3, -1, "armor_1", 1, 150, 1.0, [("auto_upgrade", 1)], "Auto-Upgrade",
      "Realm Upgrade menüsünü MonCoin oldukça en ucuzdan başlayarak otomatik alır (aç/kapa).",
      "Automatically buys Realm Upgrades cheapest-first while MonCoin allows (toggle).", sim_w=3),
    N("coin_gain_2", "utility", 2, 3, 0, "wave_density_1", 5, 1200, R_ECO, [("moncoin_pct", 0.35)], "Coin Gain II",
      "MonCoin kazanımı +%35 (seviye başına).", "MonCoin gain +35% per level."),
    N("unlock_earth", "utility", 1, 3, 1, "blast_radius_1", 1, 1, 1.0, [], "Unlock: EajiMon",
      "EajiMon sınıfını açar.", "Unlocks the EajiMon class.", currency="mc", unlocks=["class:earth"]),
    N("upgrade_cap_1", "utility", 1, 4, -1, "auto_upgrade", 5, 300, 8.0, [("upgrade_cap", 16)], "Upgrade Cap I",
      "Realm Upgrade yumuşak tavanı +16 (seviye başına; 20 → 100). Tavanın üstündeki seviyeler çok daha pahalıdır.", "Realm Upgrade cap +16 per level (20 → 100). Levels above the cap cost far more.", sim_w=3),
    N("node_harvester_1", "utility", 2, 4, 0, "coin_gain_2", 5, 2500, R_ECO, [("nodecoin_pct", 0.20)], "Node Harvester I",
      "NodeCoin kazanımı +%20 (seviye başına).", "NodeCoin gain +20% per level.", sim_w=1.2),
    N("earth_passive", "utility", 1, 4, 1, "unlock_earth", 1, 200, 1.0, [], "EajiMon Passive",
      "EajiMon Armor pasifini açar.", "Activates the EajiMon Armor passive.", unlocks=["passive:earth"]),
    N("blitz_path_1", "utility", 2, 5, -1, "upgrade_cap_1", 3, 4000, R_ECO, [("blitz_level", 1)], "Blitz Path I",
      "Blitz, Rekor Boss'un 5 / 4 / 3 kat altına kadar uzanır (Blitz katları Stamina tüketmez).",
      "Blitz reaches 5 / 4 / 3 floors below your Record Boss (Blitz floors cost no Stamina).", sim_w=1.2),
    N("continuous_wave", "utility", 3, 5, 0, "node_harvester_1", 1, 80000, 1.0, [("continuous_wave", 1)], "Continuous Wave",
      "Dalgalar arası bekleme 1.0 sn → 0.4 sn olur (Realm ekranında aç/kapa).", "Wave gap 1.0 s → 0.4 s (toggle in Realm).", sim_w=0.8),
    N("evolve_earth", "utility", 2, 5, 1, "earth_passive", 1, 1, 1.0, [], "Evolve: QuajiMon",
      "EajiMon → QuajiMon Evolve'unu açar.", "Unlocks EajiMon → QuajiMon evolution.", currency="mc", unlocks=["evolve:earth"]),
    N("unlock_void", "utility", 2, 5, 2, "earth_passive", 1, 1, 1.0, [], "Unlock: VajiMon",
      "VajiMon sınıfını açar.", "Unlocks the VajiMon class.", currency="mc", unlocks=["class:void"]),
    N("wave_rush", "utility", 3, 6, -1, "blitz_path_1", 5, 150000, R_STD, [("enemy_speed_pct", 0.12)], "Wave Rush",
      "Düşman yürüyüş hızı +%12 (seviye başına; hızlı farm için).", "Enemy walk speed +12% per level (faster farming).", sim_w=0.3),
    N("node_harvester_2", "utility", 3, 6, 0, "continuous_wave", 5, 400000, R_ECO, [("nodecoin_pct", 0.35)], "Node Harvester II",
      "NodeCoin kazanımı +%35 (seviye başına).", "NodeCoin gain +35% per level.", sim_w=1.2),
    N("void_passive", "utility", 2, 6, 2, "unlock_void", 1, 15000, 1.0, [], "VajiMon Passive",
      "VajiMon Mouse Attack alanı pasifini açar.", "Activates the VajiMon Mouse Attack Area passive.", unlocks=["passive:void"]),
    N("merge_mastery", "utility", 3, 7, -1, "wave_rush", 5, 250000, R_ECO, [("evolve_req", -1)], "Merge Mastery",
      "Evolve için gereken birim sayısı -1 (10 → 5). Evolved gücü harcanan birimle orantılıdır.",
      "Units needed to Evolve -1 per level (10 → 5). Evolved power scales with units spent."),
    N("coin_gain_3", "utility", 4, 7, 0, "node_harvester_2", 5, 15000000, R_ECO, [("moncoin_pct", 0.60)], "Coin Gain III",
      "MonCoin kazanımı +%60 (seviye başına).", "MonCoin gain +60% per level."),
    N("evolve_void", "utility", 3, 7, 2, "void_passive", 1, 1, 1.0, [], "Evolve: SinjiMon",
      "VajiMon → SinjiMon Evolve'unu açar.", "Unlocks VajiMon → SinjiMon evolution.", currency="mc", unlocks=["evolve:void"]),
    N("blitz_path_2", "utility", 3, 8, -1, "merge_mastery", 2, 1000000, R_ECO, [("blitz_level", 1)], "Blitz Path II",
      "Blitz, Rekor Boss'un 2 kat altına kadar uzanır.", "Blitz reaches 2 floors below your Record Boss.", sim_w=1.0),
    N("fusion_synergy", "utility", 4, 8, 0, "coin_gain_3", 5, 30000000, R_ECO, [("fusion_transfer", 0.05)], "Fusion Synergy",
      "Fusion'a aktarılan güç +%5 (seviye başına; %100 → %125). Act 1'de mühürlüdür.",
      "Power transferred into Fusions +5% per level (100% → 125%). Sealed during Act 1.", sealed_until_rebirth=True),
    N("upgrade_cap_2", "utility", 4, 9, -1, "blitz_path_2", 5, 3000000, 8.0, [("upgrade_cap", 30)], "Upgrade Cap II",
      "Realm Upgrade yumuşak tavanı +30 (seviye başına; 100 → 250). Endless'ta tavan her katta +1 esner.", "Realm Upgrade cap +30 per level (100 → 250). In Endless the cap stretches +1 per floor.", sim_w=3),

    # ---------------- CHANCE (Guney) ----------------
    N("crit_chance_1", "chance", 1, 1, 0, "awakening", 5, 10, R_ECO, [("crit_chance_add", 0.02)], "Crit Chance I",
      "Mouse ve tüm Majimon Crit Chance +%2 (seviye başına).", "Mouse and all Majimon Crit Chance +2% per level."),
    N("crit_power_1", "chance", 1, 2, 0, "crit_chance_1", 5, 25, R_STD, [("crit_damage_add", 0.15)], "Crit Power I",
      "Crit Damage çarpanı +0.15x (seviye başına; x1.50 → x2.25).", "Crit Damage multiplier +0.15x per level (x1.50 → x2.25 at max level)."),
    N("card_luck_1", "chance", 1, 2, -1, "crit_chance_1", 5, 50, R_ECO, [("card_luck_1", 1)], "Card Luck I",
      "Kart nadirlik ağırlığı: Common -3, Uncommon +1, Rare +2 (seviye başına).", "Card rarity weights: Common -3, Uncommon +1, Rare +2 per level.", sim_w=0.6),
    N("unlock_light", "chance", 1, 2, 1, "crit_chance_1", 1, 1, 1.0, [], "Unlock: LajiMon",
      "LajiMon sınıfını açar.", "Unlocks the LajiMon class.", currency="mc", unlocks=["class:light"]),
    N("lucky_drop_1", "chance", 2, 3, 0, "crit_power_1", 5, 4000, R_ECO, [("lucky_drop", 0.05)], "Lucky Drop I",
      "Düşman ölünce %5 şansla (seviye başına) 2x MonCoin & NodeCoin düşer.", "5% chance per level for a kill to drop 2x MonCoin & NodeCoin.", sim_w=1.0),
    N("card_reroll", "chance", 2, 3, -1, "card_luck_1", 3, 1500, R_ECO, [("card_rerolls", 1)], "Card Reroll",
      "Her kart seçiminde 1 / 2 / 3 ücretsiz yenileme hakkı.", "1 / 2 / 3 free rerolls per card offer.", sim_w=0.5),
    N("auto_pick_cards", "chance", 2, 3, -2, "card_luck_1", 1, 1, 1.0, [("auto_pick_cards", 1)], "Auto-Pick Cards",
      "Kart hakkı gelince seçim ekranı açılmadan teklifin en yüksek nadirlikteki kartı alınır (eşitlikte en soldaki; Reroll kullanılmaz). Realm Auto şeridinde aç/kapa.",
      "When a card right arrives, the highest-rarity card in the offer is taken without opening the picker (ties: leftmost; no rerolls). Toggle it in the Realm Auto bar.",
      sim_w=1.0),
    N("light_passive", "chance", 1, 3, 1, "unlock_light", 1, 150, 1.0, [], "LajiMon Passive",
      "LajiMon Crit Chance pasifini açar.", "Activates the LajiMon Crit Chance passive.", unlocks=["passive:light"]),
    N("crit_chance_2", "chance", 3, 4, 0, "lucky_drop_1", 5, 120000, R_ECO, [("crit_chance_add", 0.03)], "Crit Chance II",
      "Crit Chance +%3 (seviye başına; toplam tavan %100).", "Crit Chance +3% per level (total cap 100%)."),
    N("trail_memory", "chance", 2, 4, -1, "card_reroll", 5, 3000, R_ECO, [("trail_thin", 0.06)], "Trail Memory",
      "Geçilmiş katlarda (Rekor Boss'a kadar, Blitz dışı) dalga sayısı -%6 (seviye başına; 10 → 7). Katın toplam MonCoin ve NodeCoin'i değişmez.",
      "Cleared floors (up to your Record Boss, outside Blitz) have 6% fewer waves per level (10 → 7). Floor MonCoin and NodeCoin totals stay the same.", sim_w=0.9),
    N("evolve_light", "chance", 2, 4, 1, "light_passive", 1, 1, 1.0, [], "Evolve: RadjiMon",
      "LajiMon → RadjiMon Evolve'unu açar.", "Unlocks LajiMon → RadjiMon evolution.", currency="mc", unlocks=["evolve:light"]),
    N("unlock_death", "chance", 2, 4, 2, "light_passive", 1, 1, 1.0, [], "Unlock: DajiMon",
      "DajiMon sınıfını açar.", "Unlocks the DajiMon class.", currency="mc", unlocks=["class:death"]),
    N("crit_power_2", "chance", 3, 5, 0, "crit_chance_2", 5, 300000, R_STD, [("crit_damage_add", 0.35)], "Crit Power II",
      "Crit Damage +0.35x (seviye başına).", "Crit Damage +0.35x per level."),
    N("card_choice", "chance", 3, 5, -1, "trail_memory", 1, 700000, 1.0, [("card_choices", 1)], "Card Choice +1",
      "Kart seçiminde 3 yerine 4 kart sunulur.", "Card offers show 4 cards instead of 3.", sim_w=0.8),
    N("death_passive", "chance", 2, 5, 2, "unlock_death", 1, 18000, 1.0, [], "DajiMon Passive",
      "DajiMon Crit Damage pasifini açar.", "Activates the DajiMon Crit Damage passive.", unlocks=["passive:death"]),
    N("crit_power_3", "chance", 4, 6, 0, "crit_power_2", 5, 28000000, R_STD, [("crit_damage_add", 0.75)], "Crit Power III",
      "Crit Damage +0.75x (seviye başına).", "Crit Damage +0.75x per level."),
    N("card_luck_2", "chance", 3, 6, -1, "card_choice", 5, 1200000, R_ECO, [("card_luck_2", 1)], "Card Luck II",
      "Kart nadirlik ağırlığı: Common -3, Uncommon -1.6, Rare +0.4, Epic +2.2, Legendary +1.6, Mythic +0.4 (seviye başına).",
      "Card rarity weights: Common -3, Uncommon -1.6, Rare +0.4, Epic +2.2, Legendary +1.6, Mythic +0.4 per level.", sim_w=0.6),
    N("evolve_death", "chance", 3, 6, 2, "death_passive", 1, 1, 1.0, [], "Evolve: ReajiMon",
      "DajiMon → ReajiMon Evolve'unu açar.", "Unlocks DajiMon → ReajiMon evolution.", currency="mc", unlocks=["evolve:death"]),
    N("double_card", "chance", 4, 7, -1, "card_luck_2", 1, 80000000, 1.0, [("double_card", 1)], "Double Card",
      "Boss kesince %20 şansla aynı tekliften 2. bir kart seçme hakkı.", "20% chance to pick a 2nd card from the same offer after a boss.", sim_w=0.8),
]
NODE_BY_ID = {n["id"]: n for n in NODES}


def round_price(x):
    """Fiyat yuvarlama (her seviye AYRI yuvarlanir): <100 tam sayi; >=100 ilk 2 anlamli basamak (1234 -> 1200).
    Yarim degerler YUKARI yuvarlanir (16.5 -> 17), Excel ROUND ve GDScript round() ile ayni.
    (Python'un round() fonksiyonu "banker's rounding" yapar: 16.5 -> 16; bu yuzden kullanilmaz.)"""
    import math
    if x < 100:
        return max(1, int(math.floor(x + 0.5)))
    mag = 10 ** (int(math.floor(math.log10(x))) - 1)
    return int(math.floor(x / mag + 0.5) * mag)


# Hedef efektif kat (tf): Node'un 1. seviyesinin "tipik oyuncu" tarafindan alinmasi beklenen kat.
# Act 1 (Rebirth yok) icin tf = gercek kat. tf > 100 olanlar Act 2 icerigidir:
# efektif kat = gercek kat + 6.64 x Rebirth sayisi (x3 NodeCoin carpani 1.18 tabaninda ~6.64 kata esittir).
NODE_TF = {
    "naji_mastery_1": 3, "naji_mastery_2": 60,
    "vitality_1": 2, "regen_1": 8, "recruit_1": 8, "water_passive": 22, "regen_2": 40, "vitality_2": 30,
    "life_passive": 55, "recruit_2": 50, "vitality_3": 75, "second_wind": 92, "vitality_4": 125, "recruit_3": 140,
    "endurance_1": 1, "endurance_2": 3, "endurance_3": 11, "endurance_4": 21, "endurance_5": 31, "endurance_6": 41,
    "endurance_7": 51, "endurance_8": 61, "endurance_9": 71, "endurance_10": 81, "endurance_11": 91,
    "steady_pace": 26, "deep_breath": 56,
    "sharp_click_1": 1, "auto_strike": 6, "swift_strike_1": 7, "sharp_click_2": 30, "majimon_might_1": 20,
    "fire_passive": 12, "backline_focus": 45, "majimon_might_2": 58, "air_passive": 48, "swift_strike_2": 70,
    "skill_haste_1": 80, "majimon_might_3": 115, "skill_haste_2": 150,
    "coin_gain_1": 3, "armor_1": 5, "wave_density_1": 9, "blast_radius_1": 6, "auto_upgrade": 14, "coin_gain_2": 28,
    "upgrade_cap_1": 15, "node_harvester_1": 35, "earth_passive": 26, "blitz_path_1": 30, "continuous_wave": 50,
    "wave_rush": 62, "node_harvester_2": 70, "void_passive": 58, "merge_mastery": 78, "coin_gain_3": 110,
    "blitz_path_2": 85, "fusion_synergy": 130, "upgrade_cap_2": 105,
    "crit_chance_1": 4, "crit_power_1": 10, "card_luck_1": 16, "auto_pick_cards": 24, "lucky_drop_1": 32, "card_reroll": 38,
    "light_passive": 18, "crit_chance_2": 64, "trail_memory": 40, "crit_power_2": 72, "card_choice": 85,
    "death_passive": 62, "crit_power_3": 120, "card_luck_2": 95, "double_card": 160,
}


def node_cost_log10(tf):
    a = PARAMS["node_cost_anchors"]
    if tf <= a[0][0]:
        c = a[0][1]
    elif tf >= a[-1][0]:
        c = a[-1][1] + PARAMS["node_cost_slope_after"] * (tf - a[-1][0])
    else:
        for (x0, y0), (x1, y1) in zip(a, a[1:]):
            if x0 <= tf <= x1:
                c = y0 + (y1 - y0) * (tf - x0) / (x1 - x0)
                break
    return c + PARAMS["node_cost_scale"]


def node_cost_from_tf(tf):
    return round_price(10 ** node_cost_log10(tf))


def apply_node_tf():
    for n in NODES:
        if n["currency"] == "nc" and n["id"] in NODE_TF:
            n["tf"] = NODE_TF[n["id"]]
            n["cost"] = node_cost_from_tf(n["tf"])
        else:
            n["tf"] = 1 if n["id"] == "awakening" else None


def apply_level_costs():
    """content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin fiyati.
    Fiyatlar seviye icinde en az x1.10 ve en az +1 artacak sekilde duzeltilir ve her biri AYRI yuvarlanir."""
    import json, os
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "content_levels.json")
    lv = json.load(open(path)) if os.path.exists(path) else {}
    for n in NODES:
        if n["currency"] != "nc":
            n["costs"] = [1] * n["max_lv"]
            n["level_tf"] = [None] * n["max_lv"]
            continue
        tfs = list(lv.get(n["id"], []))
        if n["id"] == "awakening":
            tfs = [1]
        base_tf = tfs[0] if tfs else n["tf"]
        while len(tfs) < n["max_lv"]:   # json'da olmayan seviyeler (Act 2 Node'lari): r carpaniyla
            k = len(tfs)
            tfs.append(None)
        costs = []
        for k, t in enumerate(tfs):
            if n["id"] == "awakening":
                c = 1
            elif t is None:
                c = round_price(node_cost_from_tf(base_tf) * n["r"] ** k)
            else:
                c = node_cost_from_tf(t)
            if costs and c < max(costs[-1] * 1.10, costs[-1] + 1):
                c = max(round_price(costs[-1] * 1.10), costs[-1] + 1)   # en az x1.10 ve en az +1 (kucuk fiyatlarda 1 -> 2)
            costs.append(c)
        n["costs"] = costs
        n["level_tf"] = tfs
        n["cost"] = costs[0]


apply_node_tf()
apply_level_costs()


def node_grid_pos(n):
    """Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir."""
    d, l, b = n["d"], n["l"], n["branch"]
    if b == "root":
        return (0, 0)
    if b == "naji":
        return (d, -d)              # kuzey-dogu diyagonali
    if b == "stamina":
        return (-d - l, -d + l)     # kuzey-bati diyagonali; l=1 yan Node (dik ofset)
    if b == "health":
        return (l, -d)
    if b == "attack":
        return (d, l)
    if b == "utility":
        return (-d, l)
    if b == "chance":
        return (l, d)
    raise ValueError(b)


# ---------------------------------------------------------------------------
# 5) REBIRTH NODE AGACI (16 RC Node + Crown of Eternity + Eternal Power)
# ---------------------------------------------------------------------------
REBIRTH_NODES = [
    dict(id="rb_elemental_fusion", path="root", cost=1, parent=None, name="Elemental Fusion (Root)",
         desc_tr="Fusion menüsünü, 3'lü Birleşim Masası'nı ve Fusion Koleksiyonu'nu açar. 1. Rebirth'te zorunlu ilk adım.",
         desc_en="Unlocks the Fusion tab, the 3-slot Fusion Table and the Fusion Collection. Mandatory first pick."),
    dict(id="rb_auto_recruit", path="automation", cost=1, parent="rb_elemental_fusion", name="Auto-Recruit Majimon",
         desc_tr="MonCoin oldukça açık Majimon'ları otomatik satın alır (harcama önceliği ayarından).",
         desc_en="Automatically buys unlocked Majimon while MonCoin allows (follows spend priority)."),
    dict(id="rb_auto_evolve", path="automation", cost=1, parent="rb_auto_recruit", name="Auto-Evolve",
         desc_tr="Gerekli sayıya ulaşan Majimon'ları otomatik Evolve eder.", desc_en="Automatically evolves Majimon that reach the required count."),
    dict(id="rb_swift_return", path="automation", cost=1, parent="rb_auto_recruit", name="Swift Return",
         desc_tr="Blitz 2 kat daha ileri uzanır (Cruise en az 3 kat kalır) ve Blitz düşmanları %50 daha hızlı gelir.",
         desc_en="Blitz reaches 2 floors further (at least 3 Cruise floors remain) and Blitz enemies arrive 50% faster."),
    dict(id="rb_auto_fusion", path="automation", cost=2, parent="rb_auto_evolve", name="Auto-Fusion Favorite",
         desc_tr="Favori Fusion tarifleri için stok ve MonCoin hazır olunca otomatik birleştirir.",
         desc_en="Auto-fuses favourite recipes when stars and MonCoin are ready."),
    dict(id="rb_auto_node", path="automation", cost=2, parent="rb_swift_return", name="Auto-Node Architect",
         desc_tr="Seçili Node Template'ini run sonunda en ucuzdan başlayarak otomatik satın alır.",
         desc_en="At run end, auto-buys the selected Node Template cheapest-first."),
    dict(id="rb_mutate_abundance_1", path="economy", cost=1, parent="rb_elemental_fusion", name="Mutate Abundance I",
         desc_tr="Her Region Boss ilk kesimde 1 yerine 2 MutateCoin düşürür.", desc_en="Each Region Boss first kill drops 2 MutateCoin instead of 1."),
    dict(id="rb_remembered_path", path="economy", cost=1, parent="rb_mutate_abundance_1", name="Remembered Path",
         desc_tr="Rebirth sonrası, kesilen en yüksek Rebirth basamağının 50 kat altına kadar olan Boss'lar kesilmiş sayılır (Rekor Boss R1: F50, R5: F90, R10: F140); Boss Pass ile geçilir ve MutateCoin'leri hemen verilir.",
         desc_en="After Rebirth, Bosses up to 50 floors below the highest Gate Boss you cleared count as defeated (Record Boss R1: F50, R5: F90, R10: F140); Boss Pass skips them and their MutateCoin is granted at once."),
    dict(id="rb_mutate_abundance_2", path="economy", cost=2, parent="rb_mutate_abundance_1", name="Mutate Abundance II",
         desc_tr="Her Region Boss ilk kesimde 3 MutateCoin düşürür ve her Rebirth başında +2 MutateCoin verir.",
         desc_en="Each Region Boss first kill drops 3 MutateCoin; +2 MutateCoin at the start of each Rebirth."),
    dict(id="rb_node_overflow", path="economy", cost=2, parent="rb_remembered_path", name="Node Overflow",
         desc_tr="NodeCoin kat büyüme tabanı 1.18 → 1.19 olur (F100'de ~x2.3, F200'de ~x5.3 NodeCoin).",
         desc_en="NodeCoin floor growth base 1.18 → 1.19 (~x2.3 at F100, ~x5.3 at F200)."),
    dict(id="rb_keep_merge", path="economy", cost=2, parent="rb_mutate_abundance_2", name="Keep Merge Mastery",
         desc_tr="Normal ağaçtaki Merge Mastery seviyeleri Rebirth'te sıfırlanmaz.", desc_en="Merge Mastery levels are kept through Rebirth."),
    dict(id="rb_star_resonance", path="power", cost=1, parent="rb_elemental_fusion", name="Star Resonance",
         desc_tr="Her Evolved/Fusion birimi, ağırlıklı yıldız başına +%25 hasar alır (Fusion ★ = 3 yıldız; toplamsal).",
         desc_en="Each Evolved/Fusion unit gains +25% damage per weighted star (a Fusion star counts as 3; additive)."),
    dict(id="rb_twin_evolution", path="power", cost=2, parent="rb_star_resonance", name="Twin Evolution",
         desc_tr="Evolve yapıldığında %25 şansla +1 yerine +2 yıldız kazanılır (ikinci yıldız aynı birim gücünü taşır).",
         desc_en="25% chance to gain +2 stars instead of +1 when evolving (bonus star carries the same unit power)."),
    dict(id="rb_fusion_overdrive", path="power", cost=2, parent="rb_star_resonance", name="Fusion Overdrive",
         desc_tr="Fusion'lara aktarılan güç +%30 (Synergy ile birlikte en fazla %155).", desc_en="Fusion power transfer +30% (up to 155% with Synergy)."),
    dict(id="rb_passive_mastery", path="power", cost=2, parent="rb_fusion_overdrive", name="Passive Mastery",
         desc_tr="Farklı Fusion türlerinin pasif katlama katsayısı 1 yerine 1.5 olur.", desc_en="Passive stacking coefficient per distinct Fusion type becomes 1.5 instead of 1."),
    dict(id="rb_mythic_awakening", path="power", cost=2, parent="rb_twin_evolution", name="Mythic Awakening",
         desc_tr="Mythic kart ağırlığı x2 olur; Sovereign's Decree ve Cataclysmic Convergence kartları havuza girer.",
         desc_en="Mythic card weight x2; adds Sovereign's Decree and Cataclysmic Convergence to the pool."),
    dict(id="rb_crown_of_eternity", path="hidden", cost=0, parent=None, name="Crown of Eternity",
         desc_tr="F200 Boss'undan düşen Aurelia Sovereign Relic ile açılır; Endless Mode (F201–F999) başlar.",
         desc_en="Unlocked with the Aurelia Sovereign Relic from the F200 boss; starts Endless Mode (F201–F999).",
         special_cost="relic"),
    dict(id="rb_eternal_power", path="hidden", cost=1, parent="rb_crown_of_eternity", name="Eternal Power",
         desc_tr="Tüm RC Node'ları alındıktan sonra açılır. Her alımda tüm hasar +%10 ve Max HP +%10 (sınırsız, toplamsal).",
         desc_en="Opens after all RC nodes are owned. Each purchase: all damage +10% and Max HP +10% (unlimited, additive).",
         repeatable=True),
]

# ---------------------------------------------------------------------------
# 6) ROGUELITE KARTLARI (42)
# ---------------------------------------------------------------------------
# Nadirlik agirliklari (toplam 100). Card Luck I/II ve Mythic Awakening asagidaki delta'lari ekler.
RARITIES = ["common", "uncommon", "rare", "epic", "legendary", "mythic"]
RARITY_BASE_WEIGHTS = {"common": 45, "uncommon": 28, "rare": 15, "epic": 7, "legendary": 4, "mythic": 1}
CARD_LUCK_1_DELTA = {"common": -3, "uncommon": +1, "rare": +2, "epic": 0, "legendary": 0, "mythic": 0}
CARD_LUCK_2_DELTA = {"common": -3, "uncommon": -1.6, "rare": +0.4, "epic": +2.2, "legendary": +1.6, "mythic": +0.4}
MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT = 2.0
RARITY_COLORS = {"common": "#B8C0C8", "uncommon": "#5BC46A", "rare": "#4A90E2", "epic": "#A55EEA", "legendary": "#F5A623", "mythic": "#FF4D6D"}


def C(id, rarity, name, req, max_stack, effects, desc_tr, desc_en, sim_value=None):
    return dict(id=id, rarity=rarity, name=name, req=req, max_stack=max_stack, effects=effects,
                desc_tr=desc_tr, desc_en=desc_en, sim_value=sim_value)

# req: None | "class:<id>" (temel/evolved/fusion herhangi bir formu sahnede) | "classes:a+b" | "elements>=3" | "mythic_awakening+fusions>=N"
CARDS = [
    # COMMON — saf stat (8)
    C("sharpened_focus", "common", "Sharpened Focus", None, 5, [("mouse_dmg_pct", 0.20)], "Mouse Attack hasarı +%20", "Mouse Attack damage +20%"),
    C("iron_will", "common", "Iron Will", None, 5, [("hero_hp_pct", 0.20)], "Ana karakter Max HP +%20", "Hero Max HP +20%"),
    C("stone_skin", "common", "Stone Skin", None, 5, [("armor_pts", 0.04)], "Ana karakter Armor +4 puan (tavana tabi)", "Hero Armor +4 points (capped)"),
    C("quick_hands", "common", "Quick Hands", None, 5, [("speed_all_pct", 0.12)], "Mouse ve Majimon Attack Speed +%12", "Mouse & Majimon Attack Speed +12%"),
    C("keen_eye", "common", "Keen Eye", None, 5, [("crit_chance_add", 0.06)], "Mouse ve Majimon Crit Chance +%6", "Mouse & Majimon Crit Chance +6%"),
    C("brutal_impact", "common", "Brutal Impact", None, 5, [("crit_damage_add", 0.30)], "Crit Damage çarpanı +0.30x", "Crit Damage +0.30x"),
    C("wide_sweep", "common", "Wide Sweep", None, 5, [("mouse_area_pct", 0.18)], "Mouse Attack alanı +%18", "Mouse Attack area +18%"),
    C("copper_rush", "common", "Copper Rush", None, 5, [("moncoin_pct", 0.25)], "Bu run boyunca MonCoin kazanımı +%25", "MonCoin gain +25% this run"),
    # UNCOMMON (8)
    C("commanders_banner", "uncommon", "Commander's Banner", None, 4, [("majimon_dmg_pct", 0.25)], "Tüm Majimon hasarı +%25", "All Majimon damage +25%"),
    C("vital_surge", "uncommon", "Vital Surge", None, 4, [("hero_hp_pct", 0.25), ("regen_mult_pct", 0.15)], "Max HP +%25 ve Health Regen +%15", "Max HP +25% and Health Regen +15%"),
    C("arcane_tempo", "uncommon", "Arcane Tempo", None, 4, [("skill_haste", 0.10)], "Majimon skill bekleme süresi -%10 (tavana tabi)", "Majimon skill cooldown -10% (capped)"),
    C("lethal_precision", "uncommon", "Lethal Precision", None, 4, [("crit_chance_add", 0.08), ("crit_damage_add", 0.40)], "Crit Chance +%8 ve Crit Damage +0.40x", "Crit Chance +8% and Crit Damage +0.40x"),
    C("giant_slayer", "uncommon", "Giant Slayer", None, 4, [("boss_dmg_pct", 0.35)], "Region Boss'lara karşı tüm hasar +%35", "All damage vs Region Bosses +35%"),
    C("shockwave_click", "uncommon", "Shockwave Click", None, 4, [("mouse_dmg_pct", 0.25), ("mouse_area_pct", 0.20)], "Mouse Attack +%25 ve Mouse alanı +%20", "Mouse Attack +25% and Mouse area +20%"),
    C("node_magnet", "uncommon", "Node Magnet", None, 3, [("nodecoin_pct", 0.20)], "Bu run boyunca NodeCoin kazanımı +%20", "NodeCoin gain +20% this run"),
    C("fortified_line", "uncommon", "Fortified Line", None, 4, [("armor_pts", 0.05), ("ranged_dmg_taken_pct", -0.10)], "Armor +5 puan ve menzilli düşman hasarına -%10", "Armor +5 points and -10% damage from ranged enemies"),
    # RARE — mekanik (8)
    C("chain_strike", "rare", "Chain Strike", None, 3, [("chain_strike", 1)], "Her 5. Mouse vuruşu 3 yakın düşmana sıçrayan, Mouse hasarının %100'ü kadar zincir yıldırım vurur", "Every 5th Mouse strike chains to 3 nearby enemies for 100% Mouse damage", sim_value=("mouse_dmg_pct", 0.30)),
    C("chilling_field", "rare", "Chilling Field", None, 3, [("chill_field", 0.25)], "Ana karakterin önündeki 120 px alanda düşmanlar %25 yavaşlar (stack başına +%10 alan)", "Enemies within 120 px in front of the hero are slowed 25% (+10% area per stack)", sim_value=("enemy_dps_taken_pct", -0.10)),
    C("vampiric_harvest", "rare", "Vampiric Harvest", None, 3, [("heal_per_10_kills", 0.02)], "Öldürülen her 10 düşman ana karaktere %2 Max HP yeniler", "Every 10 kills heals 2% Max HP", sim_value=("regen_pct", 0.004)),
    C("backline_hunter", "rare", "Backline Hunter", None, 3, [("mouse_vs_ranged_pct", 0.60)], "Mouse vuruşları menzilli (arka sıra) düşmanlara +%60 hasar verir", "Mouse deals +60% damage to ranged back-row enemies", sim_value=("mouse_dmg_pct", 0.15)),
    C("executioners_mark", "rare", "Executioner's Mark", None, 3, [("dmg_vs_low_hp_pct", 0.50)], "Canı %30 altındaki düşmanlara tüm kaynaklardan +%50 hasar", "+50% damage from all sources to enemies below 30% HP", sim_value=("dmg_all_pct", 0.15)),
    C("skill_echo", "rare", "Skill Echo", None, 2, [("skill_echo", 0.20)], "Majimon skilleri %20 şansla hemen ardından %50 güçte tekrar tetiklenir", "Majimon skills have 20% chance to recast at 50% power", sim_value=("skill_dmg_pct", 0.10)),
    C("golden_crit", "rare", "Golden Crit", None, 3, [("crit_coin_bonus", 0.15)], "Kritik vuruşla öldürülen düşman +%15 MonCoin düşürür", "Kills by critical hits drop +15% MonCoin", sim_value=("moncoin_pct", 0.08)),
    C("kinetic_burst", "rare", "Kinetic Burst", "class:naji", 3, [("naji_crit_shockwave", 0.5)], "NajiMon/NovajiMon kritik vurunca çevreye %50 hasarlı küçük geri itme dalgası yayar", "NajiMon/NovajiMon crits release a 50%-damage knockback ripple", sim_value=("class_dmg_pct:naji", 0.30)),
    # EPIC — tek element (8)
    C("wildfire_spread", "epic", "Wildfire Spread", "class:fire", 2, [("class_dmg_pct:fire", 0.45), ("burn_spread", 2)], "Burn hasarı +%45; yanan düşman ölünce alev 2 yakın düşmana sıçrar", "Burn damage +45%; burning enemies spread fire to 2 nearby on death", sim_value=("class_dmg_pct:fire", 0.45)),
    C("riptide_surge", "epic", "Riptide Surge", "class:water", 2, [("soak_bonus", 0.20), ("dmg_vs_slowed_pct", 0.25)], "Soak yavaşlatması +%20; yavaşlayan düşmanlar +%25 fazla hasar alır", "Soak slow +20%; slowed enemies take +25% damage", sim_value=("class_dmg_pct:water", 0.45)),
    C("tremor_echo", "epic", "Tremor Echo", "class:earth", 2, [("poison_rate_mult", 2.0), ("stun_poison_wave", 1)], "Poison yükleri 2x hızlı birikir; Stun bitince etrafa zehir dalgası yayılır", "Poison stacks build 2x faster; stuns end with a poison wave", sim_value=("class_dmg_pct:earth", 0.45)),
    C("tailwind_barrage", "epic", "Tailwind Barrage", "class:air", 2, [("pierce_ramp", 0.10), ("pull_radius_pct", 0.25)], "Delici atışlar her delinen düşmanda +%10 hasar kazanır; Pull çapı +%25", "Pierce shots gain +10% per enemy pierced; Pull radius +25%", sim_value=("class_dmg_pct:air", 0.45)),
    C("blinding_radiance", "epic", "Blinding Radiance", "class:light", 2, [("mark_bonus", 0.25), ("crit_vs_marked", 0.15)], "Mark hasar çarpanı +%25; işaretli düşmanlara Crit Chance +%15", "Mark multiplier +25%; +15% Crit Chance vs marked enemies", sim_value=("class_dmg_pct:light", 0.45)),
    C("abyssal_fracture", "epic", "Abyssal Fracture", "class:void", 2, [("shred_rate_mult", 2.0), ("true_dmg_at_zero_resist", 0.35)], "Armor Shred 2x hızlı işler; zırhı 0'lanan düşmanlar +%35 gerçek hasar alır", "Armor Shred works 2x faster; zero-resist enemies take +35% true damage", sim_value=("class_dmg_pct:void", 0.45)),
    C("natures_ward", "epic", "Nature's Ward", "class:life", 2, [("root_duration_pct", 0.40), ("dmg_vs_rooted_pct", 0.30)], "Root süresi +%40; sabitlenen düşmanlara tüm Majimon'lar +%30 vurur", "Root duration +40%; all Majimon deal +30% to rooted enemies", sim_value=("class_dmg_pct:life", 0.45)),
    C("soul_siphon", "epic", "Soul Siphon", "class:death", 2, [("execute_threshold_add", 0.05), ("execute_frenzy", 0.20)], "İnfaz eşiği +%5; her infaz 3 sn boyunca tüm hasarı +%20 artırır", "Execute threshold +5%; each execute grants +20% damage for 3 s", sim_value=("class_dmg_pct:death", 0.45)),
    # LEGENDARY — cift element (6)
    C("eternal_fire", "legendary", "Eternal Fire", "classes:fire+air", 1, [("eternal_fire", 1)], "Fire ve Air vuruşları delip geçen, sönmeyen mavi aleve dönüşür (Burn sınırsız Pierce kazanır)", "Fire & Air hits become piercing undying blue flame", sim_value=("class_dmg_pct:fire+air", 0.80)),
    C("permafrost_mire", "legendary", "Permafrost Mire", "classes:water+earth", 1, [("permafrost", 1)], "Soak + Poison altındaki düşmanlar 2 sn donar ve %100 fazla zehir hasarı alır", "Soaked + poisoned enemies freeze 2 s and take +100% poison damage", sim_value=("class_dmg_pct:water+earth", 0.80)),
    C("solar_eclipse", "legendary", "Solar Eclipse", "classes:light+void", 1, [("solar_eclipse", 1)], "Mark + Armor Shred birleşince kara delik patlamaları garantili kritik vurur", "Mark + Shred makes black-hole blasts guaranteed crits", sim_value=("class_dmg_pct:light+void", 0.80)),
    C("circle_of_rebirth", "legendary", "Circle of Rebirth", "classes:life+death", 1, [("execute_heal", 0.03), ("overheal_to_dmg", 0.40)], "Her infaz ana karaktere %3 HP yeniler; fazla iyileşme +%40 hasara dönüşür", "Each execute heals 3% HP; overheal converts to up to +40% damage", sim_value=("class_dmg_pct:life+death", 0.80)),
    C("magma_tempest", "legendary", "Magma Tempest", "classes:fire+earth", 1, [("magma_tempest", 0.03)], "Burn + Stun altındaki her düşman saniyede Max HP'sinin %3'ü kadar lav patlaması tetikler (Boss'ta %0.5)", "Burning + stunned enemies erupt for 3% Max HP/s (0.5% on bosses)", sim_value=("class_dmg_pct:fire+earth", 0.80)),
    C("astral_storm", "legendary", "Astral Storm", "classes:water+air", 1, [("astral_storm", 0.80)], "Pull hortumları içindeki tüm düşmanlara buz sarkıtları yağar (+%80 alan hasarı)", "Icicles rain on enemies inside Pull vortexes (+80% area damage)", sim_value=("class_dmg_pct:water+air", 0.80)),
    # MYTHIC (4)
    C("prismatic_resonance", "mythic", "Prismatic Resonance", "elements>=3", 1, [("majimon_dmg_pct", 1.00), ("passive_power_pct", 0.50)], "Tüm Majimon ve Fusion hasarı x2.0; aktif pasiflerin tümü +%50 güçlenir", "All Majimon & Fusion damage x2.0; all active passives +50%"),
    C("chrono_overdrive", "mythic", "Chrono Overdrive", None, 1, [("speed_all_pct", 0.50), ("skill_haste_cap_chrono", 1)], "Mouse ve Majimon Attack Speed x1.5; Skill Haste tavanı %55 → %65", "Mouse & Majimon Attack Speed x1.5; Skill Haste cap 55% → 65%"),
    C("sovereigns_decree", "mythic", "Sovereign's Decree", "mythic_awakening+fusions>=1", 1, [("decree_per_star", 0.35)], "Sahnedeki her ağırlıklı yıldız (Evolved ★ = 1, Fusion ★ = 3) tüm orduya +%35 hasar verir (toplamsal)", "Each weighted star on the field (Evolved ★ = 1, Fusion ★ = 3) gives the army +35% damage (additive)"),
    C("cataclysmic_convergence", "mythic", "Cataclysmic Convergence", "mythic_awakening+fusions>=2", 1, [("convergence_nova", 10)], "Her 10. Majimon skilli ekran çapında elementel nova patlatarak tüm efektleri uygular (o skillin 5 katı hasar)", "Every 10th Majimon skill triggers a screen-wide elemental nova (5x that skill's damage)", sim_value=("skill_dmg_pct", 1.50)),
]
CARD_BY_ID = {c["id"]: c for c in CARDS}

# ---------------------------------------------------------------------------
# 7) FUSION KATALOGU (28) — her tarif teknik olarak NovajiMon + 2 farkli Evolved
# ---------------------------------------------------------------------------
FUSIONS = [
    ("fire", "water", "StajiMon", "Steam", "Scalding Geyser"),
    ("fire", "earth", "MagjiMon", "Magma", "Volcanic Fissure"),
    ("fire", "air", "PlajiMon", "Plasma", "Inferno Cyclone"),
    ("fire", "light", "SolajiMon", "Solar", "Solar Flare"),
    ("fire", "void", "NethajiMon", "Nether", "Abyssal Nova"),
    ("fire", "life", "PhojiMon", "Phoenix", "Ashen Bloom"),
    ("fire", "death", "HelajiMon", "Hellfire", "Cremation"),
    ("water", "earth", "SwajiMon", "Swamp", "Toxic Mire"),
    ("water", "air", "BliajiMon", "Blizzard", "Raging Blizzard"),
    ("water", "light", "PrijiMon", "Prism", "Prismatic Deluge"),
    ("water", "void", "AbajiMon", "Abyss", "Crushing Trench"),
    ("water", "life", "OajiMon", "Oasis", "Tidal Sanctuary"),
    ("water", "death", "StyjiMon", "Styx", "Undertow Harvest"),
    ("earth", "air", "SanjiMon", "Sandstorm", "Venom Sandstorm"),
    ("earth", "light", "CryjiMon", "Crystal", "Radiant Spires"),
    ("earth", "void", "ObjiMon", "Obsidian", "Gravity Quake"),
    ("earth", "life", "BriajiMon", "Briar", "Bramble Prison"),
    ("earth", "death", "GrajiMon", "Grave", "Plague Tomb"),
    ("air", "light", "AurojiMon", "Aurora", "Luminous Cyclone"),
    ("air", "void", "RifjiMon", "Rift", "Vacuum Rift"),
    ("air", "life", "SpojiMon", "Spore", "Pollen Whirlwind"),
    ("air", "death", "WrajiMon", "Wraith", "Soul Maelstrom"),
    ("light", "void", "EclijiMon", "Eclipse", "Total Eclipse"),
    ("light", "life", "BlojiMon", "Bloom", "Sanctuary Beam"),
    ("light", "death", "JudjiMon", "Judgment", "Final Verdict"),
    ("void", "life", "ParajiMon", "Parasite", "Siphon Singularity"),
    ("void", "death", "OblijiMon", "Oblivion", "Event Horizon"),
    ("life", "death", "CycjiMon", "Cycle", "Circle of Fate"),
]

# ---------------------------------------------------------------------------
# 8) BOLGELER (20) ve CANAVARLAR (100)
# ---------------------------------------------------------------------------
# advantage: o bolgede +%20 hasar alan Majimon ailesi (temel+evolved+o elementi iceren fusion)
REGIONS = [
    dict(idx=1, act=1, name="Hearthwood Village", theme="Köy (Nötr)", element="neutral", advantage="naji",
         monsters=[("front", "Tusker Cub"), ("tank", "Mossback Brute"), ("back", "Pebble Gremlin"), ("swarm", "Timber Wolf"), ("boss", "Bramblefang Alpha")],
         boss_kit=["heavy_strike", "projectile_volley"]),
    dict(idx=2, act=1, name="Brambledeep Wilds", theme="Earth / Grass", element="earth", advantage="fire",
         monsters=[("front", "Thorn Lasher"), ("tank", "Granite Tortoise"), ("back", "Spore Pod"), ("swarm", "Briar Viper"), ("boss", "Ironbark Colossus")],
         boss_kit=["heavy_strike", "armor_stance"]),
    dict(idx=3, act=1, name="Tidebreak Coast", theme="Water", element="water", advantage="air",
         monsters=[("front", "Reef Ripper"), ("tank", "Coral Hulk"), ("back", "Brine Spitter"), ("swarm", "Skim Fin"), ("boss", "Tidebreaker Kraken")],
         boss_kit=["multi_strike", "projectile_volley"]),
    dict(idx=4, act=1, name="Windspire Ridge", theme="Air", element="air", advantage="earth",
         monsters=[("front", "Talon Harpy"), ("tank", "Cumulus Ram"), ("back", "Gale Hawk"), ("swarm", "Zephyr Wisp"), ("boss", "Tempest Roc")],
         boss_kit=["heavy_strike", "projectile_volley"]),
    dict(idx=5, act=1, name="Cinderfall Caldera", theme="Fire", element="fire", advantage="water",
         monsters=[("front", "Magma Jackal"), ("tank", "Basalt Shell"), ("back", "Cinder Salamander"), ("swarm", "Ember Beetle"), ("boss", "Vulcan Wyrm")],
         boss_kit=["breath_cone", "projectile_volley", "milestone_phase"]),
    dict(idx=6, act=1, name="Elderbloom Canopy", theme="Life", element="life", advantage="death",
         monsters=[("front", "Sap Mantis"), ("tank", "Heartwood Bull"), ("back", "Nectar Moth"), ("swarm", "Canopy Hopper"), ("boss", "Verdant Stag")],
         boss_kit=["heavy_strike", "regen"]),
    dict(idx=7, act=1, name="Ashen Hollow", theme="Death", element="death", advantage="life",
         monsters=[("front", "Marrow Ripper"), ("tank", "Ossuary Hulk"), ("back", "Wail Specter"), ("swarm", "Dusk Bat"), ("boss", "Dread Revenant")],
         boss_kit=["heavy_strike", "projectile_volley"]),
    dict(idx=8, act=1, name="Sunspire Sanctum", theme="Light", element="light", advantage="void",
         monsters=[("front", "Sunmane Lion"), ("tank", "Alabaster Rhino"), ("back", "Prism Owl"), ("swarm", "Halo Firefly"), ("boss", "Solar Griffin")],
         boss_kit=["armor_stance", "wave_blast"]),
    dict(idx=9, act=1, name="Nullveil Expanse", theme="Void", element="void", advantage="light",
         monsters=[("front", "Rift Panther"), ("tank", "Nebula Crab"), ("back", "Star Beholder"), ("swarm", "Void Leech"), ("boss", "Astral Leviathan")],
         boss_kit=["heavy_strike", "laser_rain"]),
    dict(idx=10, act=1, name="Shattered Hearthwood", theme="Yıkılmış Köy (Nötr)", element="neutral", advantage="naji",
         monsters=[("front", "Blight Ravager"), ("tank", "Ash Juggernaut"), ("back", "Hex Crow"), ("swarm", "Cinder Wolf"), ("boss", "Ruinbringer Beast")],
         boss_kit=["heavy_strike", "projectile_volley", "milestone_phase"]),
    dict(idx=11, act=2, name="Ironwall Bastion", theme="Sınır Kalesi (Nötr)", element="neutral", advantage="naji",
         monsters=[("front", "Ironjaw Hound"), ("tank", "Siege Tusker"), ("back", "Sling Kobold"), ("swarm", "Barricade Rat"), ("boss", "Wallbreaker Direbear")],
         boss_kit=["multi_strike", "projectile_volley"]),
    dict(idx=12, act=2, name="Stonebloom Keep", theme="Earth / Grass", element="earth", advantage="fire",
         monsters=[("front", "Crag Creeper"), ("tank", "Keep Tortoise"), ("back", "Bramble Spitter"), ("swarm", "Cobble Scarab"), ("boss", "Bastion Treant")],
         boss_kit=["heavy_strike", "armor_stance"]),
    dict(idx=13, act=2, name="Port Maris", theme="Water", element="water", advantage="air",
         monsters=[("front", "Hull Ripper"), ("tank", "Anchor Troll"), ("back", "Barnacle Eel"), ("swarm", "Pier Piranha"), ("boss", "Dread Megalodon")],
         boss_kit=["heavy_strike", "projectile_volley"]),
    dict(idx=14, act=2, name="Cloudcrest Spire", theme="Air", element="air", advantage="earth",
         monsters=[("front", "Storm Wyvern"), ("tank", "Nimbus Ox"), ("back", "Thunder Shrike"), ("swarm", "Squall Mote"), ("boss", "Skyrend Chimera")],
         boss_kit=["multi_strike", "projectile_volley"]),
    dict(idx=15, act=2, name="Pyreforge Foundry", theme="Fire", element="fire", advantage="water",
         monsters=[("front", "Slag Hound"), ("tank", "Crucible Brute"), ("back", "Furnace Drake"), ("swarm", "Spark Mite"), ("boss", "Molten Behemoth")],
         boss_kit=["heavy_strike", "laser_rain", "milestone_phase"]),
    dict(idx=16, act=2, name="Sylvanhold Haven", theme="Life", element="life", advantage="death",
         monsters=[("front", "Blight Mantis"), ("tank", "Overgrown Mammoth"), ("back", "Rot Blossom"), ("swarm", "Thorn Hornet"), ("boss", "Bramble Sovereign")],
         boss_kit=["heavy_strike", "regen"]),
    dict(idx=17, act=2, name="Gloomspire Ward", theme="Death", element="death", advantage="life",
         monsters=[("front", "Crypt Stalker"), ("tank", "Gargoyle Fiend"), ("back", "Lantern Wraith"), ("swarm", "Shade Jackal"), ("boss", "Gloomfang Lord")],
         boss_kit=["wave_blast", "projectile_volley"]),
    dict(idx=18, act=2, name="Dawncrest Basilica", theme="Light", element="light", advantage="void",
         monsters=[("front", "Glare Panther"), ("tank", "Basilica Golem"), ("back", "Sunbeam Moth"), ("swarm", "Prism Wasp"), ("boss", "Radiant Seraphim")],
         boss_kit=["armor_stance", "projectile_volley"]),
    dict(idx=19, act=2, name="Riftwatch Outpost", theme="Void", element="void", advantage="light",
         monsters=[("front", "Warp Prowler"), ("tank", "Void Monolith"), ("back", "Singularity Eye"), ("swarm", "Rift Swarm"), ("boss", "Riftborn Devourer")],
         boss_kit=["heavy_strike", "laser_rain"]),
    dict(idx=20, act=2, name="Aurelia Capital", theme="Başkent (Nötr)", element="neutral", advantage="naji",
         monsters=[("front", "Royal Mane"), ("tank", "Crowned Mammoth"), ("back", "Imperial Phoenix"), ("swarm", "Aurelian Hound"), ("boss", "Grand Chancellor & Royal Beasts")],
         boss_kit=["summon_adds", "projectile_volley", "milestone_phase"]),
]

# Boss yetenek sablonlari (Godot: BossAbility kaynaklari). Sayilar boss'un normal vurus hasarina gore.
BOSS_ABILITIES = {
    "heavy_strike":      dict(cd=6.0, dmg_mult=2.5, warn_s=1.0, desc_tr="Ağır yakın darbe: 1.0 sn uyarı halkası, ardından normal hasarın 2.5 katı."),
    "multi_strike":      dict(cd=7.0, dmg_mult=0.8, hits=3, gap_s=0.25, desc_tr="Çoklu darbe: 0.25 sn arayla 3 vuruş, her biri normal hasarın 0.8 katı."),
    "projectile_volley": dict(cd=8.0, dmg_mult=0.6, hits=3, gap_s=0.3, proj_hp_pct=0.005, proj_speed_px=140.0, desc_tr="Mermi salvosu: 3 mermi, her biri normal hasarın 0.6 katı; mermiler Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i)."),
    "armor_stance":      dict(cd=12.0, duration=4.0, resist_add=0.30, desc_tr="Zırh duruşu: 4 sn boyunca direnç +%30 (Armor Shred bunu da kırar)."),
    "regen":             dict(cd=0.0, regen_pct=0.01, desc_tr="Yenilenme: saniyede Max HP'nin %1'i (Mark veya Poison altında durur). Örn. Verdant Stag, Bramble Sovereign."),
    "breath_cone":       dict(cd=9.0, dmg_mult=0.5, duration=2.0, tick_s=0.25, desc_tr="Alev nefesi: 2 sn boyunca saniyede normal hasarın 0.5 katı."),
    "wave_blast":        dict(cd=10.0, dmg_mult=1.8, skill_delay_s=1.0, desc_tr="Geniş dalga: tüm ekrana normal hasarın 1.8 katı; ön sıradaki Majimon skill'lerini 1 sn geciktirir."),
    "laser_rain":        dict(cd=9.0, dmg_mult=0.5, hits=5, gap_s=0.2, desc_tr="Lazer yağmuru: 5 vuruş x normal hasarın 0.5 katı."),
    "summon_adds":       dict(cd=15.0, adds=2, add_hp_pct=0.05, add_role="tank", desc_tr="Kraliyet çağrısı: 2 Tank rolünde 'Royal Beast' çağırır (Boss HP'sinin %5'i kadar HP)."),
    "milestone_phase":   dict(cd=0.0, phase_hp=0.5, speed_add=0.25, cd_cut=0.20, desc_tr="Milestone Evresi: Boss %50 HP'de Faz 2'ye geçer; saldırı hızı +%25 ve tüm yetenek bekleme süreleri -%20."),
}

# ---------------------------------------------------------------------------
# 9) PACING HEDEFLERI (simulasyon kabul kriterleri)
# ---------------------------------------------------------------------------
TARGETS = {
    # Karar (2026-12-08, Denge v3): oyun basi zorlar, run'lar kisadir (Stamina), ilk Node'lar 1-2 NodeCoin'dir.
    # "Boss basina en fazla 3 run" kurali kalkti: bolge basina birkac run beklenir; her run'da Node alinir.
    # Sim oyuncusu (aninda karar, optimal satin alma) ile olculen araliklar; gercek oyuncu tahmini ~x1.3-1.5.
    "act1_hours": (4.5, 7.5),
    "f200_hours": (10.0, 16.0),       # Denge v3.1: Act 2 surunmeleri (alimsiz, 20-70 dk'lik run'lar) kalkti
    "nodes_per_run_min": 1,           # alinabilir Node varken biten run'larin >=%90'inda en az 1 Node seviyesi
    "first_run_seconds": (15.0, 30.0),  # ilk run: Stamina 20 -> ~20 sn
    "first_boss_minutes": (12.0, 35.0), # F10 Boss'un ilk kesimi
    "runs_per_normal_boss": (1, 12),  # bolgeye ilk giristen boss kesilene kadar (Act 1 ortalamasi ~4-6)
    "runs_per_milestone_boss": (1, 14),
    "endless_hours": (7.0, 14.0),       # Crown'dan F999'a
    "idle_seconds_max": 120.0,          # kullanici kurali: run icinde 2 dk'dan uzun alimsiz sure olmamali (playtest.py olcer)
    "run_minutes_max": 30.0,            # hicbir run bundan uzun surmemeli (Act 1 / Endless)
    "run_minutes_max_act2": 36.0,       # Act 2'de kat siniri yok: tek run'da 60-80 kat cikilan buyuk tirmanislar biraz daha uzun olabilir
    "reclimb_minutes": (0.0, 5.0),      # Momentum Climb: run basindan Rekor Boss'un ustune cikis, medyan (dk)
}

# ---------------------------------------------------------------------------
# 10) STAT SOZLUGU (Godot StatSystem bunu okur)
# ---------------------------------------------------------------------------
# kind:
#   "pct"  : ayni kaynakta (bir Node'un tum seviyeleri / bir kartin tum yiginlari) TOPLANIR,
#            farkli kaynaklar CARPILIR  -> carpan = PROD_kaynak (1 + toplam_kaynak)
#   "add"  : tum kaynaklar duz toplanir (tavan varsa en sonda uygulanir)
#   "flag" : toplam >= 1 ise acik
#   "count": tam sayi toplam (seviye/adet)
# Mekanik kart statlarinda "yigin" = kartin ayni stat degerini tekrar eklemesi (toplamsal).
STAT_DEFS = {
    # --- genel hasar / hiz ---
    "mouse_dmg_pct":        ("pct", None, "Mouse Attack hasarı çarpanı"),
    "mouse_dmg_add":        ("add", None, "Mouse Attack taban hasarına düz eklenir (taban 3; Sharp Click I)"),
    "majimon_dmg_pct":      ("pct", None, "Tüm Majimon (temel/evolved/fusion) hasar çarpanı"),
    "class_dmg_pct":        ("pct", None, "class_dmg_pct:<sınıf> — o sınıfın tüm formlarının (ve onu içeren Fusion'ların) hasarı"),
    "class_speed_pct":      ("pct", None, "class_speed_pct:<sınıf> — o sınıfın saldırı hızı"),
    "speed_all_pct":        ("pct", None, "Mouse + tüm Majimon saldırı hızı"),
    "dmg_all_pct":          ("pct", None, "Mouse + tüm Majimon hasarı (Fire pasifi, Eternal Power, Executioner's Mark sim değeri)"),
    "boss_dmg_pct":         ("pct", None, "Region Boss'lara karşı tüm hasar"),
    "skill_dmg_pct":        ("pct", None, "Majimon skill hasarı"),
    "crit_chance_add":      ("add", 1.0, "Kritik şansı (mutlak, +0.02 = +%2). Sınıfın TABAN şansına eklenir; ortak tavan %100"),
    "crit_damage_add":      ("add", None, "Kritik hasar çarpanına eklenir (taban x1.5)"),
    "skill_haste":          ("add", 0.55, "Skill bekleme süresi azaltma (tavan 0.55; Chrono Overdrive veya Endless'ta 0.65)"),
    "mouse_area_pct":       ("pct", None, "Mouse Attack yarıçap çarpanı (taban 18 px)"),
    # --- hayatta kalma ---
    "hero_hp_pct":          ("pct", None, "Ana karakter Max HP çarpanı"),
    "hero_hp_add":          ("add", None, "Ana karakter taban Max HP'sine düz eklenir (taban 20; Vitality I)"),
    "stamina_add":          ("add", None, "Taban Max Stamina'ya düz eklenir (taban 20)"),
    "stamina_pct":          ("pct", None, "Max Stamina çarpanı"),
    "stamina_drain_pct":    ("pct", None, "Stamina tüketimi çarpanı (negatif = azalma; toplam çarpan en az 0.4)"),
    "regen_pct":            ("add", 0.10, "Saniyede Max HP oranı kadar yenilenme (tavan 0.10; Endless 0.12)"),
    "regen_mult_pct":       ("pct", None, "Tüm yenilenme çarpanı (regen_pct'ye uygulanır, tavan sonrası değil önce)"),
    "armor_pts":            ("add", 0.80, "Armor puanı: 0.01 = %1 hasar azaltma (toplamsal, tavan %80; Endless %85)"),
    "second_wind":          ("flag", None, "Run başına 1 kez ölümcül hasarda %30 HP ile kalır"),
    "ranged_dmg_taken_pct": ("pct", None, "Menzilli (Arka Sıra) düşmanlardan alınan hasar çarpanı (negatif = azalma)"),
    "enemy_dps_taken_pct":  ("pct", None, "SADECE SİMÜLASYON: kontrol kartlarının alınan hasara yaklaşık etkisi"),
    # --- ekonomi ---
    "moncoin_pct":          ("pct", None, "MonCoin kazanımı"),
    "nodecoin_pct":         ("pct", None, "NodeCoin kazanımı"),
    "lucky_drop":           ("add", 1.0, "Öldürmede 2x MonCoin+NodeCoin düşme şansı"),
    "crit_coin_bonus":      ("add", None, "Kritik vuruşla öldürülen düşmandan +MonCoin oranı"),
    # --- ordu / menü ---
    "unit_cost_pct":        ("pct", None, "Majimon birim fiyatı çarpanı (Evolve ücreti dahil; Recruiter Node'ları, negatif)"),
    "upgrade_cap":          ("count", None, "Realm Upgrade yumuşak tavan eklentisi (taban 20; tavanın üstü pahalıdır)"),
    "evolve_req":           ("count", None, "Evolve için gereken birim eklentisi (negatif; taban 10, en az 5)"),
    "fusion_transfer":      ("add", None, "Fusion güç aktarım oranına eklenir (taban 1.00)"),
    "wave_density":         ("count", None, "Dalga başına ek düşman yuvası (taban 2)"),
    "enemy_speed_pct":      ("pct", None, "Düşman yürüme hızı (Wave Rush)"),
    "blitz_level":          ("count", 5, "Blitz Path seviyesi (0 = Blitz yok; 1..5 -> blitz_cruise_floors)"),
    "trail_thin":           ("add", 0.30, "Geçilmiş katlarda dalga azaltma oranı (Trail Memory; tavan 0.30)"),
    # --- otomasyon / bayraklar ---
    "auto_strike":          ("flag", None, "İmlecin altına otomatik Mouse vuruşu"),
    "auto_upgrade":         ("flag", None, "Realm Upgrade otomatik alım (aç/kapa)"),
    "continuous_wave":      ("flag", None, "Dalga arası 1.0 sn → 0.4 sn (aç/kapa)"),
    "auto_pick_cards":      ("flag", None, "Kart hakkı otomatik seçimi: en yüksek nadirlik, eşitlikte en soldaki (aç/kapa)"),
    "backline_focus":       ("count", None, "Arka sıraya doğrudan hedef alabilen sınıf sayısı (oyuncu seçer)"),
    # --- kart sistemi ---
    "card_luck_1":          ("count", None, "Card Luck I seviyesi (nadirlik delta x seviye)"),
    "card_luck_2":          ("count", None, "Card Luck II seviyesi"),
    "card_rerolls":         ("count", None, "Her teklifte ücretsiz yenileme hakkı"),
    "card_choices":         ("count", None, "Teklif edilen kart sayısı eklentisi (taban 3)"),
    "double_card":          ("flag", None, "Boss sonrası %20 şansla aynı tekliften 2. kart"),
    "passive_power_pct":    ("pct", None, "Tüm aktif pasiflerin değeri"),
    "skill_haste_cap_chrono": ("flag", None, "Skill Haste tavanı 0.55 → 0.65"),
    # --- mekanik kart statlari (deger x yigin) ---
    "chain_strike":         ("add", None, "Her 5. Mouse vuruşu en yakın 3 düşmana (değer x %100) Mouse hasarı zincirler"),
    "chill_field":          ("add", 0.60, "Ana karakterin önündeki 120 px alanda düşman yavaşlatma (değer; tavan %60)"),
    "heal_per_10_kills":    ("add", None, "Her 10 öldürmede değer x Max HP iyileşme"),
    "mouse_vs_ranged_pct":  ("pct", None, "Mouse'un menzilli düşmanlara hasarı"),
    "dmg_vs_low_hp_pct":    ("pct", None, "Canı %30 altındaki düşmanlara tüm hasar"),
    "skill_echo":           ("add", 1.0, "Skill'in %50 güçle tekrar tetiklenme şansı"),
    "naji_crit_shockwave":  ("add", None, "NajiMon/NovajiMon kritiğinde 60 px alana (değer x vuruş) hasar + 20 px geri itme"),
    "burn_spread":          ("count", None, "Yanan düşman ölünce Burn'ün sıçradığı yakın düşman sayısı"),
    "soak_bonus":           ("add", None, "Soak yavaşlatmasına eklenir"),
    "dmg_vs_slowed_pct":    ("pct", None, "Yavaşlamış düşmanlara tüm hasar"),
    "poison_rate_mult":     ("add", None, "Poison yük hızı: 1 + yigin x (değer - 1)"),
    "stun_poison_wave":     ("flag", None, "Stun bitince 80 px zehir dalgası (o sınıfın Poison'unu uygular)"),
    "pierce_ramp":          ("add", None, "Delici atış her delinen düşmanda +değer hasar"),
    "pull_radius_pct":      ("pct", None, "Pull (hortum) yarıçapı"),
    "mark_bonus":           ("add", None, "Mark değerini (1 + değer) ile çarpar"),
    "crit_vs_marked":       ("add", None, "İşaretli düşmana ek kritik şansı"),
    "shred_rate_mult":      ("add", None, "Armor Shred miktarı: 1 + yigin x (değer - 1)"),
    "true_dmg_at_zero_resist": ("pct", None, "Direnci 0'a inmiş düşmana tüm hasar"),
    "root_duration_pct":    ("pct", None, "Root süresi"),
    "dmg_vs_rooted_pct":    ("pct", None, "Sabitlenmiş düşmana tüm Majimon hasarı"),
    "execute_threshold_add": ("add", None, "İnfaz eşiğine eklenir"),
    "execute_frenzy":       ("add", None, "Her infazdan sonra 3 sn tüm hasar +değer (yenilenir, birikmez)"),
    "eternal_fire":         ("flag", None, "Fire+Air vuruşları sınırsız delip geçer ve Burn uygular"),
    "permafrost":           ("flag", None, "Soak+Poison altındaki düşman 2 sn donar (Boss: Stagger kuralı) ve +%100 Poison hasarı alır"),
    "solar_eclipse":        ("flag", None, "Mark+Shred altındaki düşmana Void skill patlamaları garantili kritik"),
    "execute_heal":         ("add", None, "Her infaz değer x Max HP iyileştirir"),
    "overheal_to_dmg":      ("add", None, "Taşan iyileşme, 5 sn boyunca en fazla +değer tüm hasara dönüşür"),
    "magma_tempest":        ("add", None, "Burn+Stun altındaki düşman saniyede değer x Max HP hasar alır (Boss'ta %0.5)"),
    "astral_storm":         ("add", None, "Pull hortumu içindeki düşmanlara +değer alan hasarı (buz sarkıtı)"),
    "decree_per_star":      ("add", None, "Ordu hasarı x (1 + değer x ağırlıklı yıldız); Evolved ★=1, Fusion ★=3"),
    "convergence_nova":     ("count", None, "Her N. Majimon skill'i ekran çapı nova (o skill'in 5 katı)"),
}


# ---------------------------------------------------------------------------
# 11) OYUN DILI ve OYUN ICI METINLER — OYUN TAMAMEN INGILIZCEDIR
# ---------------------------------------------------------------------------
# Kullanici karari (2026-12-07): oyuncunun gordugu HER metin Ingilizcedir (UI, hikaye, aciklamalar, basarimlar,
# Steam sayfasi). Turkce alanlar (desc_tr, text_tr, name_tr, theme) yalnizca GDD/tasarim icindir ve oyuna GIRMEZ.
# export_json.py i18n/strings.csv'yi yalnizca "en" sutunuyla yazar; crosscheck.py Ingilizce disi metni reddeder.
GAME_LANGUAGE = "en"
# Ingilizce metinlerde ASCII disinda izin verilen semboller (pixel font bunlari da icermeli; GDD §13.1)
EN_ALLOWED_NON_ASCII = "★×→–—…·"

PASSIVE_TEXT_EN = {
    "fire": "Mouse and all Majimon damage +{v}%",
    "water": "Hero Health Regen +{v}% of Max HP/s",
    "earth": "Hero Armor +{v} points (damage reduction)",
    "air": "Mouse and all Majimon Attack Speed +{v}%",
    "light": "Mouse and all Majimon Crit Chance +{v}%",
    "void": "Mouse Attack area +{v}%",
    "life": "Hero Max HP +{v}%",
    "death": "Mouse and all Majimon Crit Damage +{v}x",
}
for _el, _t in PASSIVE_TEXT_EN.items():
    PASSIVES[_el]["text_en"] = _t

BOSS_ABILITY_EN = {
    "heavy_strike": ("Heavy Strike", "A 1.0 s warning ring, then a melee blow for 2.5x normal damage."),
    "multi_strike": ("Multi-Strike", "3 hits 0.25 s apart, each for 0.8x normal damage."),
    "projectile_volley": ("Projectile Volley", "3 projectiles, each for 0.6x normal damage. Shoot them down with the Mouse (projectile HP = 0.5% of Boss HP)."),
    "armor_stance": ("Armor Stance", "+30% resistance for 4 s. Armor Shred breaks it too."),
    "regen": ("Regeneration", "Heals 1% of Max HP per second. Stops while the Boss is Marked or Poisoned."),
    "breath_cone": ("Flame Breath", "Deals 0.5x normal damage per second for 2 s."),
    "wave_blast": ("Wave Blast", "A screen-wide hit for 1.8x normal damage. Delays front-row Majimon skills by 1 s."),
    "laser_rain": ("Laser Rain", "5 hits, each for 0.5x normal damage."),
    "summon_adds": ("Royal Summons", "Calls 2 Tank-role Royal Beasts, each with 5% of the Boss's HP."),
    "milestone_phase": ("Milestone Phase", "At 50% HP the Boss enters Phase 2: +25% attack speed and -20% ability cooldowns."),
}
for _k, (_n, _d) in BOSS_ABILITY_EN.items():
    BOSS_ABILITIES[_k]["name_en"] = _n
    BOSS_ABILITIES[_k]["desc_en"] = _d

REGION_THEME_EN = {"Köy (Nötr)": "Village (Neutral)", "Yıkılmış Köy (Nötr)": "Ruined Village (Neutral)",
                   "Sınır Kalesi (Nötr)": "Border Fortress (Neutral)", "Başkent (Nötr)": "Capital (Neutral)"}
for _g in REGIONS:
    _g["theme_en"] = REGION_THEME_EN.get(_g["theme"], _g["theme"])

ROLE_NAME_EN = {"front": "Front Line", "tank": "Tank", "back": "Backline", "swarm": "Swarm (group of 3)", "boss": "Region Boss"}
for _k, _n in ROLE_NAME_EN.items():
    ENEMY_ROLES[_k]["name_en"] = _n

CLASS_HIT_TYPE_EN = {"naji": "Single / Ricochet", "fire": "Area (AoE)", "water": "Single / Wave", "earth": "Area (AoE)",
                     "air": "Pierce", "light": "Single / Pillar", "void": "Contact / Black Hole", "life": "Multi-Shot / Area",
                     "death": "Scythe / Execute"}
for _c in CLASSES:
    _c["hit_type_en"] = CLASS_HIT_TYPE_EN[_c["id"]]

ELEMENT_NAME_EN = {"normal": "Normal", "neutral": "Neutral", "fire": "Fire", "water": "Water", "earth": "Earth", "air": "Air",
                   "light": "Light", "void": "Void", "life": "Life", "death": "Death"}
RARITY_NAME_EN = {"common": "Common", "uncommon": "Uncommon", "rare": "Rare", "epic": "Epic", "legendary": "Legendary",
                  "mythic": "Mythic"}

# Oyuncuya gorunen arayuz metinleri. {ad} = calisma zamaninda doldurulan deger (Godot: tr(key).format({...})).
UI_STRINGS = {
    # Ana menu
    "ui.menu.title": "Majimon",
    "ui.menu.subtitle": "Elemental Fusion Roguelite",
    "ui.menu.revive": "Revive",
    "ui.menu.settings": "Settings",
    "ui.menu.profile": "Profile",
    "ui.menu.hero_name": "Hero Name",
    "ui.menu.quit": "Quit",
    "ui.menu.nodes": "Node Tree",
    "ui.menu.main_menu": "Main Menu",
    "ui.menu.menu": "Menu",
    "ui.menu.back": "Back",
    "ui.menu.saved_note": "Your progress is saved automatically.",
    "ui.menu.tip": "Menu ({key})",
    "ui.menu.best_floor": "Best Floor",
    "ui.menu.record_boss": "Record Boss",
    "ui.menu.rebirth": "Rebirth",
    "ui.menu.achievements": "Achievements",
    "ui.menu.hint": "Enter = Revive",
    "ui.menu.continue": "Continue",
    "ui.menu.continue_floor": "Floor {floor} resumes from its first wave",
    "ui.menu.hint_continue": "Enter = Continue",
    "ui.menu.choose_profile": "Choose a Profile",
    "ui.menu.slot": "Profile {n}",
    "ui.menu.slot_empty": "Empty — a new journey",
    "ui.menu.slot_info": "Best Floor {floor} · Runs {runs}",
    "ui.menu.slot_in_run": "Run in progress",
    "ui.menu.slot_active": "Active",
    # Para birimleri
    "ui.currency.moncoin": "MonCoin",
    "ui.currency.nodecoin": "NodeCoin",
    "ui.currency.mutatecoin": "MutateCoin",
    "ui.currency.rebirthcoin": "Rebirth Coin",
    # HUD
    "ui.hud.floor": "Floor {floor}",
    "ui.hud.wave": "Wave {wave}/{waves}",
    "ui.hud.hp": "HP {hp}/{max_hp}",
    "ui.hud.regen": "+{value}/s",
    "ui.hud.stamina": "Stamina {stamina}/{max_stamina}",
    "ui.hud.stamina_drain": "-{value}/s",
    "ui.hud.stamina_free": "No Stamina cost",
    "ui.hud.stamina_low": "Stamina is running out!",
    "ui.hud.stamina_refill": "Stamina restored!",
    "ui.hud.armor": "Armor {value}%",
    "ui.hud.wave_rage": "WAVE RAGE",
    "ui.hud.boss_rage": "BOSS RAGE",
    "ui.hud.boss_phase": "Phase 2! The Boss attacks faster.",
    "ui.hud.continuous_wave": "Continuous Wave",
    "ui.hud.retreat": "Retreat",
    "ui.hud.retreat_confirm": "Click again to Retreat",
    "ui.hud.retreat_tip": "Retreat: ends the run safely (click twice)",
    "ui.hud.paused": "Paused",
    "ui.pause.resume": "Resume",
    "ui.pause.retreat_note": "ends the run",
    "ui.pause.quit_note": "A run you leave resumes from the start of this floor.",
    # Sag panel
    "ui.tab.upgrade": "Upgrade",
    "ui.tab.majimon": "MajiMon",
    "ui.tab.fusion": "Fusion",
    "ui.tab.locked": "???",
    "ui.tab.tip": "{name} ({key})",
    "ui.tab.locked_tip": "Unlocks later",
    "ui.buy.x1": "x1",
    "ui.buy.x10": "x10",
    "ui.buy.max": "Max",
    "ui.buy.cost": "Cost: {cost}",
    "ui.buy.level": "Lv {level}",
    "ui.buy.detail_dmg": "Lv {level} · dmg ×{mult}",
    "ui.buy.detail_hp": "Lv {level} · HP ×{mult}",
    "ui.buy.overcap": "Above the cap (Lv {cap}): every level costs ×{mult} more. Upgrade Cap Nodes raise the cap.",
    "ui.buy.detail_cap": "{detail} · cap {cap}",
    "ui.majimon.owned": "Owned: {count}",
    "ui.majimon.evolve": "Evolve",
    "ui.majimon.evolve_ready": "Evolve ready!",
    "ui.majimon.army": "Army {count}",
    "ui.majimon.only_unlocked": "Only unlocked classes",
    "ui.majimon.buy": "Buy · {cost}",
    "ui.majimon.evolve_progress": "Evolve {have}/{req}",
    "ui.majimon.evolve_cost": "Evolve · {cost}",
    "ui.majimon.on_field": "{form} ★{stars} on the field",
    "ui.majimon.evolved": "{form} evolved! ★{stars}",
    "ui.majimon.focus": "Focus",
    "ui.majimon.spread": "Spread",
    "ui.majimon.target_tip": "Focus: the whole volley hits one enemy. Spread: the bolts split across nearby enemies. Click to switch.",
    "ui.upgrade.power": "Majimon Power",
    "ui.upgrade.passives": "Passives",
    "ui.buy.detail_passive": "Lv {level} · power ×{mult}",
    "ui.fusion.inventory": "Inventory",
    "ui.fusion.table": "Fusion Table",
    "ui.fusion.collection": "Collection",
    "ui.fusion.favorites": "Favorites",
    "ui.fusion.fuse": "Fuse",
    "ui.fusion.missing": "Missing: {items}",
    "ui.fusion.fee": "Fee: {cost} MonCoin",
    "ui.fusion.reserve": "Fusion Reserve",
    "ui.fusion.reserve_tip": "Auto-buy keeps {pct}% of MonCoin for Fusion fees.",
    "ui.fusion.exclude": "Excluded Classes",
    "ui.fusion.exclude_tip": "Auto-buy never buys or evolves these classes.",
    "ui.fusion.ready": "Ready",
    "ui.fusion.unknown": "???",
    "ui.fusion.undiscovered": "Undiscovered recipe",
    "ui.fusion.pick": "Pick NovajiMon and two Evolved Majimon.",
    "ui.fusion.discovered": "Discovered {count}/{total}",
    "ui.fusion.favorite_tip": "Click a discovered recipe to add it to Favorites.",
    "ui.fusion.no_favorites": "No favourites yet. Add them in the Collection.",
    "ui.fusion.auto": "Auto-Fusion Favorite",
    "ui.fusion.auto_tip": "Fuses favourites when stars and MonCoin are ready.",
    "ui.fusion.more": "+{count}",
    "ui.fusion.made": "{name} ★{stars}",
    # Kart secimi
    "ui.card.title": "Choose a Card",
    "ui.card.reroll": "Reroll ({count})",
    "ui.card.double": "Double Card! Choose one more.",
    "ui.card.select": "Select Card",
    "ui.card.waiting": "{count} waiting",
    "ui.card.milestone": "Floor {floor} reward",
    "ui.card.later": "Later",
    "ui.card.max_stack": "Stack {stack}/{max}",
    "ui.card.auto_picked": "Auto-picked: {card}",
    "ui.card.paused": "game paused",
    "ui.card.waiting_list": "{count} waiting: {floors}",
    "ui.card.floor": "Floor {floor}",
    "ui.card.key": "Key {n}",
    "ui.card.later_hint": "Later keeps your cards waiting in Select Card.",
    "ui.card.empty": "No card can be offered right now.",
    # Realm Auto seridi (sag panelin alti; her sekmede gorunur)
    "ui.auto.buy": "Auto-buy",
    "ui.auto.pick": "Auto-pick",
    "ui.auto.upgrades": "Upgrades",
    "ui.auto.units": "Majimon",
    "ui.auto.cards": "Cards",
    "ui.auto.upgrades_tip": "Buys Realm Upgrades, cheapest first.",
    "ui.auto.units_tip": "Buys and evolves Majimon. Skips Excluded Classes.",
    "ui.auto.cards_tip": "Takes the highest-rarity card for you.",
    "ui.auto.locked": "Unlock: {node}",
    # Ara sahne
    "ui.cutscene.skip": "Skip",
    "ui.cutscene.prologue": "Prologue",
    "ui.cutscene.act1": "Act 1 Complete",
    "ui.cutscene.finale": "Finale",
    "ui.cutscene.eternity": "Eternity",
    "ui.cutscene.next": "Click or Space = next",
    # Olum / run ozeti
    "ui.summary.title": "Run Summary",
    "ui.summary.floor_reached": "Floor Reached",
    "ui.summary.kills": "Monsters Defeated",
    "ui.summary.nodecoin": "NodeCoin Earned",
    "ui.summary.mutatecoin": "MutateCoin Earned",
    "ui.summary.rebirthcoin": "Rebirth Coin Earned",
    "ui.summary.ascension": "Ascension Earned",
    "ui.summary.time": "Run Time",
    "ui.summary.cause": "Cause: {cause}",
    "ui.summary.cause_death": "The Hero fell",
    "ui.summary.cause_retreat": "Retreated",
    "ui.summary.cause_exhausted": "Out of Stamina",
    "ui.summary.cause_cap": "Last floor reached",
    "ui.summary.rebirth_rights": "Rebirth rights ready: {count}",
    "ui.runend.death": "DEFEATED",
    "ui.runend.exhausted": "EXHAUSTED",
    "ui.runend.retreat": "RETREAT",
    "ui.runend.cap": "COMPLETE",
    "ui.runend.victory": "VICTORY",
    "ui.runend.floor": "Floor {floor}",
    "ui.summary.tip_exhausted": "Endurance Nodes give you more Stamina, so every run lasts longer.",
    "ui.summary.tip_death": "Vitality and Attack Nodes keep the Hero standing deeper into the Realm.",
    "ui.summary.cards_unpicked": "Cards left unpicked: {count}",
    "ui.summary.affordable": "You can afford {count} new Nodes.",
    "ui.summary.upgrade": "Upgrade",
    "ui.summary.revive": "Revive",
    # Node agaci
    "ui.nodes.title": "Node Tree",
    "ui.nodes.respec": "Respec (Free)",
    "ui.nodes.respec_confirm": "Refund all Nodes except the Root?",
    "ui.nodes.template": "Template {n}",
    "ui.nodes.template_save": "Save Template",
    "ui.nodes.template_load": "Load Template",
    "ui.nodes.rebirth_tree": "Rebirth Tree",
    "ui.nodes.endless": "Endless",
    "ui.nodes.template_auto": "Auto-Node Architect buys Template {n} after each run.",
    "ui.nodes.sealed": "Sealed",
    "ui.nodes.level": "Lv {level}/{max}",
    "ui.nodes.cost": "Cost: {cost}",
    "ui.nodes.locked": "Requires {node}",
    "ui.nodes.buy": "Buy · {cost}",
    "ui.nodes.next": "Next: Lv {level}",
    "ui.nodes.then": "Then: Lv {level}",
    "ui.nodes.maxed": "Max level",
    "ui.nodes.hint": "Drag to pan · wheel to zoom · double-click to buy",
    "ui.nodes.legend_buy": "Can buy",
    "ui.nodes.legend_short": "Not enough coin",
    "ui.nodes.legend_maxed": "Maxed",
    "ui.nodes.legend_selected": "Selected",
    "ui.nodes.max": "MAX",
    "ui.nodes.legend_locked": "Locked",
    "ui.nodes.branch.root": "Root",
    "ui.nodes.branch.naji": "NajiMon trunk",
    "ui.nodes.branch.health": "Health branch",
    "ui.nodes.branch.attack": "Attack branch",
    "ui.nodes.branch.utility": "Utility branch",
    "ui.nodes.branch.chance": "Chance branch",
    "ui.nodes.branch.stamina": "Stamina branch",
    # Momentum Climb (Revive her zaman F1'den)
    "ui.climb.blitz": "BLITZ",
    "ui.climb.cruise": "CRUISE",
    "ui.climb.frontier": "New Ground",
    "ui.climb.record_boss": "Record Boss: Floor {floor}",
    "ui.climb.boss_pass": "Boss Pass: Floor {floor} cleared",
    "ui.climb.blitz_ended": "Blitz ended: the army needs to catch up",
    "ui.climb.blitz_progress": "Floor {floor} → {to}",
    # Rebirth
    "ui.rebirth.title": "Rebirth",
    "ui.rebirth.gain": "Gain {rc} Rebirth Coin",
    "ui.rebirth.multipliers": "MonCoin x{mc} · NodeCoin x{nc}",
    "ui.rebirth.resets": "Resets",
    "ui.rebirth.resets_list": "Node Tree, NodeCoin, MutateCoin, Record Boss",
    "ui.rebirth.keeps": "Keeps",
    "ui.rebirth.keeps_list": "Rebirth Tree, Rebirth Coin, Fusion Collection",
    "ui.rebirth.confirm": "Rebirth",
    "ui.rebirth.later": "Later",
    "ui.rebirth.gate_defeated": "Floor {floor} Gate Boss defeated",
    "ui.rebirth.rights": "Rebirth rights ready: {count}",
    "ui.rebirth.right_earned": "Rebirth right earned ({count} ready)",
    "ui.rebirth.done": "Rebirth {count} complete",
    "ui.rebirth.current": "Rebirth {count}",
    "ui.rebirth.next_gate": "Next Rebirth right: Floor {floor} Gate Boss",
    "ui.rebirth.balance": "{rc} Rebirth Coin",
    "ui.rebirth.spend_hint": "Spend Rebirth Coin in the Rebirth Tree.",
    "ui.rebirth.continue": "Continue",
    "ui.rebirth.first_required": "The first buy is required",
    "ui.rebirth.tree_note": "16 RC Nodes + Crown of Eternity + Eternal Power",
    "ui.rebirth.path.automation": "Automation",
    "ui.rebirth.path.economy": "Economy",
    "ui.rebirth.path.power": "Fusion & Power",
    "ui.rebirth.buy": "Buy · {cost} RC",
    "ui.rebirth.owned": "Owned",
    "ui.rebirth.needs_relic": "Opens with the Aurelia Sovereign Relic.",
    "ui.rebirth.needs_tree": "Opens when every RC Node is owned.",
    "ui.rebirth.select": "Select a Node to see what it does.",
    # Endless
    "ui.endless.ascension": "Eternal Ascension {level}",
    "ui.endless.shift": "Enemies are {floors} floors weaker",
    "ui.endless.record": "Record: Floor {floor}",
    "ui.endless.eternal_power": "Eternal Power {level}",
    "ui.endless.shift_title": "Enemy shift",
    "ui.endless.thresholds": "{count} thresholds earned",
    "ui.endless.eternal_bonus": "+{dmg}% damage · +{hp}% Max HP",
    "ui.endless.eternal_none": "Opens when every RC Node is owned",
    "ui.endless.progress": "Progress F{from} → F{to}",
    "ui.endless.record_short": "Record F{floor}",
    "ui.endless.boss": "F{floor} Boss",
    "ui.endless.milestone": "F{floor} Milestone",
    "ui.endless.final": "F{floor} Final Boss",
    "ui.endless.rc_earned": "RC earned",
    "ui.endless.next": "Next",
    "ui.endless.band": "Bosses from Floor {floor} up add Ascension; it grows when the run ends.",
    "ui.endless.complete": "Eternity Complete",
    # Basarim bildirimi (Steam basarimlari; adlar ach.<id>.name)
    "ui.achievement.unlocked": "Achievement Unlocked",
    # Ayarlar
    "ui.settings.title": "Settings",
    "ui.settings.display": "Display",
    "ui.settings.audio": "Audio",
    "ui.settings.controls": "Controls",
    "ui.settings.window_mode": "Window Mode",
    "ui.settings.saved": "Changes save automatically",
    "ui.settings.rebind": "Press a key…",
    "ui.settings.reset_keys": "Reset to Default",
    "ui.settings.key_fixed": "Esc opens the menu and closes it again.",
    "ui.settings.dmg_numbers": "Damage Numbers",
    "ui.settings.vfx": "VFX Intensity",
    "ui.settings.numbers": "Number Format",
    "ui.settings.skip_seen": "Auto-skip Seen Cutscenes",
    "ui.settings.audio_master": "Master Volume",
    "ui.settings.audio_music": "Music",
    "ui.settings.audio_sfx": "Sound Effects",
    "ui.opt.all": "All",
    "ui.opt.crits_only": "Crits Only",
    "ui.opt.off": "Off",
    "ui.opt.on": "On",
    "ui.opt.full": "Full",
    "ui.opt.balanced": "Balanced",
    "ui.opt.minimal": "Minimal",
    "ui.opt.short": "Short (1.25M)",
    "ui.opt.scientific": "Scientific (1.25e6)",
    "ui.opt.fullscreen": "Fullscreen",
    "ui.opt.windowed": "Windowed",
    # Tus atamalari (Ayarlar → Controls)
    "ui.key.tab_upgrade": "Upgrade Tab",
    "ui.key.tab_majimon": "MajiMon Tab",
    "ui.key.tab_fusion": "Fusion Tab",
    "ui.key.pause": "Pause",
    "ui.key.continuous_wave": "Continuous Wave",
    "ui.key.revive": "Revive",
    "ui.key.select_card": "Select Card",
    "ui.key.settings": "Menu",
    # FTUE ipuclari
    "ui.hint.click": "Click monsters to attack!",
    "ui.hint.stamina": "Stamina drains while you fight. At 0 the run ends and you keep your NodeCoin.",
    "ui.hint.stamina_region": "A new region drains Stamina faster. Endurance Nodes take you deeper.",
    "ui.hint.awakening": "Spend NodeCoin to awaken your first MajiMon.",
    "ui.hint.buy_majimon": "Buy NajiMon. They fight at your side.",
    "ui.hint.upgrades": "Upgrades make you stronger for this run.",
    "ui.hint.card_ready": "A card is ready! Open Select Card whenever you like.",
    "ui.hint.mutatecoin": "Region Bosses drop MutateCoin. Use it on special Nodes.",
    "ui.hint.boss_pass": "Bosses you have beaten step aside. Their rewards are still yours.",
    "ui.hint.blitz": "Blitz! Cleared floors rush in all at once.",
    "ui.hint.evolve": "Your Majimon is ready to Evolve!",
    "ui.hint.fusion": "Combine NovajiMon with two Evolved Majimon.",
    # Genel
    "ui.common.confirm": "Confirm",
    "ui.common.cancel": "Cancel",
    "ui.common.back": "Back",
    "ui.common.close": "Close",
    "ui.common.saving": "Saving...",
}

# Hikaye metinleri (GDD §11). Ara sahne panelleri bu satirlari altyazi olarak kullanir.
STORY_STRINGS = {
    "story.prologue.title": "Realm Collapse",
    "story.prologue.proclamation": "The monsters can no longer be controlled. The Capital cannot protect the outer settlements. Everyone must now take responsibility for their own fate.",
    "story.prologue.wake": "You wake in Hearthwood Square. A small light hovers at your side: LunaMon.",
    "story.prologue.stand": "Monsters flood the square. Strike them down while your Stamina lasts. Every fall makes you stronger.",
    "story.region.enter": "{region}",
    "story.act1_end.title": "Hearthwood Stands",
    "story.act1_end.line1": "The village is saved, but smoke rises on every horizon.",
    "story.act1_end.line2": "Every city of the Realm is under siege. The journey is not over.",
    "story.city_gate.line": "The gates of {city} open. Its people are still fighting.",
    "story.capital.title": "Aurelia Capital",
    "story.capital.line": "No ruins. No siege. People and monsters walk the marble avenues in perfect peace.",
    "story.finale.title": "The Grand Chancellor",
    "story.finale.line": "The power behind the invasion was the Capital's own ruler all along.",
    "story.finale.relic": "The Aurelia Sovereign Relic falls. A Crown awaits.",
    "story.endless.title": "Endless Realm",
    "story.endless.line": "The regions return, touched by an eternal light.",
    "story.eternity.title": "Eternity Complete",
    "story.eternity.line": "Floor 999 falls silent. The Realm is at peace, for now.",
}

# Steam basarimlari (31). condition: GameData/AchievementSystem'in okudugu kosul (kayit alanlari §14.3).
#   "<sayac> >= N" | "node:<id>" | "boss:<kat>" | "flag:<ad>"
ACHIEVEMENTS = [
    ("first_steps", "First Steps", "Finish your first run.", "flag:prologue_done"),
    ("awakening", "Awakening", "Buy MajiMon Awakening.", "node:awakening"),
    ("first_boss", "Region Cleared", "Defeat your first Region Boss.", "boss:10"),
    ("first_evolve", "Evolution", "Evolve a Majimon for the first time.", "evolves >= 1"),
    ("hands_free", "Hands Free", "Unlock Auto-Strike.", "node:auto_strike"),
    ("blitz", "Blitz", "Blitz through 50 floors in a single run.", "best_run_blitz_floors >= 50"),
    ("halfway_wild", "Halfway Wild", "Defeat the Floor 50 Milestone Boss.", "boss:50"),
    ("full_roster", "Full Roster", "Unlock all 9 Majimon classes.", "classes_unlocked >= 9"),
    ("hearthwood_saved", "Hearthwood Saved", "Defeat the Floor 100 Boss.", "boss:100"),
    ("reborn", "Reborn", "Rebirth for the first time.", "rebirths >= 1"),
    ("first_fusion", "Elemental Fusion", "Perform your first Fusion.", "fusions_made >= 1"),
    ("fully_evolved", "Fully Evolved", "Evolve all 9 classes.", "classes_evolved >= 9"),
    ("deep_roots", "Deep Roots", "Own 100 Node levels.", "node_levels >= 100"),
    ("mythic_draw", "Mythic Draw", "Pick a Mythic card.", "mythic_cards >= 1"),
    ("legion", "Legion", "Own 100 units of a single class in one run.", "run_class_units >= 100"),
    ("card_collector", "Card Collector", "Pick 100 cards.", "cards_picked >= 100"),
    ("swift_justice", "Swift Justice", "Defeat a Region Boss within 10 seconds.", "boss_kill_seconds <= 10"),
    ("master_of_elements", "Master of Elements", "Discover all 28 Fusions.", "fusion_collection >= 28"),
    ("tenfold", "Tenfold", "Reach Rebirth 10.", "rebirths >= 10"),
    ("rebirth_architect", "Rebirth Architect", "Buy every Rebirth Coin Node.", "flag:rb_tree_complete"),
    ("the_capital", "The Capital", "Reach Aurelia Capital (Floor 191).", "floor_reached >= 191"),
    ("chancellor_falls", "The Chancellor Falls", "Defeat the Floor 200 Boss.", "boss:200"),
    ("crown_of_eternity", "Crown of Eternity", "Unlock Endless Mode.", "flag:crown"),
    ("tree_of_life", "Tree of Life", "Max out every Node in the Node Tree.", "flag:node_tree_complete"),
    ("beyond_the_crown", "Beyond the Crown", "Reach Floor 300.", "floor_reached >= 300"),
    ("half_a_thousand", "Half a Thousand", "Reach Floor 500.", "floor_reached >= 500"),
    ("ascendant", "Ascendant", "Reach Eternal Ascension 50.", "ascension >= 50"),
    ("eternal_power", "Eternal Power", "Buy Eternal Power 10 times.", "eternal_power >= 10"),
    ("monster_hunter", "Monster Hunter", "Defeat 100,000 monsters.", "kills >= 100000"),
    ("three_quarters", "Three Quarters", "Reach Floor 750.", "floor_reached >= 750"),
    ("eternity_complete", "Eternity Complete", "Defeat the Floor 999 Final Boss.", "boss:999"),
]

# Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir.
GLOSSARY = [
    ("Kat", "Floor"), ("Dalga", "Wave"), ("Bölge", "Region"), ("Ana karakter", "Hero"), ("Ordu", "Army"),
    ("Ön Sıra", "Front Line"), ("Arka Sıra", "Backline"), ("Sürü", "Swarm"), ("Tank", "Tank"), ("Region Boss / Bölge Boss'u", "Region Boss"),
    ("Milestone Boss", "Milestone Boss"), ("Dalga Öfkesi", "Wave Rage"), ("Boss Öfkesi", "Boss Rage"), ("Sendeleme", "Stagger"),
    ("Can / Max HP", "HP / Max HP"), ("Can yenileme", "Health Regen"), ("Zırh", "Armor"), ("Kritik şansı / hasarı", "Crit Chance / Crit Damage"),
    ("Saldırı hızı", "Attack Speed"), ("Yetenek (skill)", "Skill"), ("Bekleme süresi", "Cooldown"),
    ("Yenilenme / Canlanma", "Revive"), ("Geri çekil", "Retreat"), ("Rekor Boss", "Record Boss"), ("Boss geçişi", "Boss Pass"),
    ("Hızlı tırmanış bölgesi", "Blitz"), ("Seyir bölgesi", "Cruise"), ("Yeni kat (rekor üstü)", "New Ground"), ("Run özeti", "Run Summary"), ("Prolog", "Prologue"),
    ("Node ağacı", "Node Tree"), ("Dal", "Branch"), ("Şablon", "Template"), ("Mühürlü", "Sealed"), ("Ücretsiz sıfırlama", "Respec"),
    ("Evrim", "Evolve"), ("Birleşim Masası", "Fusion Table"), ("Koleksiyon", "Collection"), ("Yıldız (★)", "Star (★)"),
    ("Kart teklifi", "Card Offer"), ("Nadirlik", "Rarity"), ("Yenileme hakkı", "Reroll"), ("Yığın", "Stack"),
    ("Yeniden doğuş", "Rebirth"), ("Kapı Boss'u", "Gate Boss"),
    ("Sonsuz mod", "Endless Mode"), ("Sonsuz Yükseliş", "Eternal Ascension"), ("Ebedi Güç", "Eternal Power"),
    ("Pasif", "Passive"), ("Element avantajı", "Element Advantage"), ("Başarım", "Achievement"),
]


def game_strings():
    """Oyuncuya gorunen TUM metinler, Godot anahtar sirasiyla: [(anahtar, Ingilizce metin, kategori)].

    Tek liste: export_json.py (i18n/strings.csv), build_excel.py (Oyun_Metinleri) ve crosscheck.py bunu kullanir.
    Kategori yalnizca tasarim/Excel icindir, oyuna gitmez.
    """
    out = []

    def s(key, en, cat):
        out.append((key, en, cat))

    for k, v in UI_STRINGS.items():
        s(k, v, "UI")
    for k, v in STORY_STRINGS.items():
        s(k, v, "Story")
    for el, nm in ELEMENT_NAME_EN.items():
        s("element.%s.name" % el, nm, "Element")
    for r in RARITIES:
        s("rarity.%s.name" % r, RARITY_NAME_EN[r], "Rarity")
    for k, r in ENEMY_ROLES.items():
        s("role.%s.name" % k, r["name_en"], "Enemy role")
    for n in NODES:
        s("node.%s.name" % n["id"], n["name"], "Node")
        s("node.%s.desc" % n["id"], n["desc_en"], "Node")
    for n in REBIRTH_NODES:
        s("rb.%s.name" % n["id"], n["name"], "Rebirth")
        s("rb.%s.desc" % n["id"], n["desc_en"], "Rebirth")
    for c in CARDS:
        s("card.%s.name" % c["id"], c["name"], "Card")
        s("card.%s.desc" % c["id"], c["desc_en"], "Card")
    for c in CLASSES:
        s("class.%s.base" % c["id"], c["base"], "Class")
        s("class.%s.evo" % c["id"], c["evo"], "Class")
        s("class.%s.hit_type" % c["id"], c["hit_type_en"], "Class")
        for f in ("basic", "basic_fx", "skill", "evo_basic", "evo_fx", "evo_skill"):
            s("class.%s.%s" % (c["id"], f), c[f], "Class")
    for g in REGIONS:
        s("region.%d.name" % g["idx"], g["name"], "Region")
        s("region.%d.theme" % g["idx"], g["theme_en"], "Region")
        for role, m in g["monsters"]:
            s("region.%d.%s" % (g["idx"], role), m, "Region")
    for a, b, nm, th, sk in FUSIONS:
        s("fusion.%s+%s.name" % (a, b), nm, "Fusion")
        s("fusion.%s+%s.theme" % (a, b), th, "Fusion")
        s("fusion.%s+%s.skill" % (a, b), sk, "Fusion")
    for k, a in BOSS_ABILITIES.items():
        s("boss_ability.%s.name" % k, a["name_en"], "Boss ability")
        s("boss_ability.%s.desc" % k, a["desc_en"], "Boss ability")
    for el, p in PASSIVES.items():
        s("passive.%s.text" % el, p["text_en"], "Passive")
    for k, u in UPGRADE_LINES.items():
        s("upgrade.%s.name" % k, u["name_en"], "Upgrade")
    for aid, an, ad, _cond in ACHIEVEMENTS:
        s("ach.%s.name" % aid, an, "Achievement")
        s("ach.%s.desc" % aid, ad, "Achievement")
    return out

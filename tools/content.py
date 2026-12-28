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
    # --- Kat yapisi (karar 10 Aralik 2026 (5): dalga yok; kat = tek canavar akisi, hepsi kesilince kat gecilir) ---
    "floor_slots": 20,                # katin canavar yuvasi (her yuva bir paket; Sürü yuvasi swarm_group_size paket)
    "density_slots": 10,              # Crowd Density Node'unun seviye basina ek yuvasi (katin coin'i de o oranda artar)
    # Kalabalik akis (karar 10 Aralik 2026 (7)): canavarlar tek tek degil, saate bagli gruplar halinde gelir; ordu
    # yetisemezse grup kahramanin onunde birikir. Sahne bossa siradaki grup beklemeden gelir (bos ekran olmaz).
    "floor_groups": 3,                # katin yuvalari bu kadar gruba bolunur (grup = ceil(yuva / floor_groups))
    "group_every_s": 7.0,             # grup k, kat basindan k x bu sure sonra gelir (ordunun hizina bakmaz)
    "spawn_jitter": 0.6,              # Round 47 (rastgele dogus): yuva araliginin bu payi kadar her govde erken / gec gelir (yalniz oyun; sim ortalamayi kullanir)
    "group_first": 2,                 # ilk katlarda grup kucuk baslar: grup <= group_first + (F - 1)
    # Harita (bolge) buyuklugu: ilk haritalar kucuk (canavar yakindan gelir), haritalar buyudukce daha uzaktan daha
    # kalabalik gelir; canavar her haritayi ayni surede gecer (hiz x dogus mesafesi / map_spawn_base_px).
    # Kamera her haritada sabittir (seritlere gore). r = bolge numarasi (1..20, F200 ustu 20).
    "map_spawn_base_px": 300,         # dogus mesafesi = base + step x (r - 1), en cok max (sim ve oyun ayni)
    "map_spawn_step_px": 30,
    "map_spawn_max_px": 600,
    "map_cap_base": 8,                # haritanin kapasitesi: sahnede ayni anda en cok bu kadar paket (fazlasi kapida bekler)
    "map_cap_step": 2,                # kapasite: base + step x (r - 1), en cok max; Boss savasinda sinir yok
    "map_cap_max": 24,
    "map_lanes_min": 3,               # haritanin serit sayisi = max(bu, bolge), en cok 11 (yalnizca goruntu; kamera buna bakar)
    "boss_every": 10,                 # her 10. katin sonunda Region Boss
    "milestone_every": 50,            # F50/F100/F150/F200... "Milestone Boss"
    "act1_last_floor": 100,
    "act2_last_floor": 200,
    "endless_last_floor": 999,        # Endless tavani (final boss F999)

    # --- Dusman egrileri: deger(F) = base * growth^(F-1) ---
    "hp_base": 15.0,
    "hp_growth": 1.23,
    "dmg_base": 1.2,                  # karar 10 Aralik 2026 (7): kalabalik akista daha cok canavar ulasir (2.0 -> 1.2)
    "dmg_growth": 1.14,
    "moncoin_base": 1.0,
    "moncoin_growth": 1.24,
    "nodecoin_base": 1.2,              # 14 Aralik 2026 (3), MC Round 29: 1.45 -> 1.2 (Boss savasinda Stamina bitmez, F10 ilk denemede kesiliyor; Act 1 >= 2.5 sa kalsin); 14 Aralik 2026 (2), MC Round 28: 1.6 -> 1.45 (Node kaldirmasi yayildi, Act 1 >= 2.5 sa kalsin); 14 Aralik 2026 (1) kullanici karari, MC Round 26: 1.25 -> 1.6 (Boss'a yenilen run'dan sonra alinacak bir Node olsun; bolge 3'te run basina
                                       #   ~1 Node seviyesi F30 Boss'unu 5 denemeye uzatiyordu). 10 Aralik 2026 (7): 1.0 -> 1.25 (Majimon yetenekleri sim'de patlama; run basina Node ilerlemesi yavaslamisti)
    "nodecoin_growth": 1.18,
    "nodecoin_growth_overflow": 1.19,  # Rebirth: Node Overflow
    # --- Endless (F201-F999): dusman HP'si ayni egriyle (1.23) devam eder; dusman HASARI da 1.23 ile buyur (ana karakter cani
    #     Endless'ta sadece tavan esnemesiyle ~1.07/kat buyudugu icin; boylece hasar ve dayaniklilik duvari ayni yere denk gelir)
    "endless_dmg_growth": 1.20,         # DMG(F>200) = DMG(200) * 1.20^(dusman_kati - 200); 10 Aralik 2026 (7): 1.23 -> 1.20 (ulasan tek canavar Max HP'yi asiyordu)
    "endless_upgrade_cap_per_floor": 1, # Endless'ta Upgrade tavani = normal tavan + 1 x (F - 200)  ("tavanlar esner")
    "endless_asc_floors": 2,            # Eternal Ascension: her seviye Endless dusmanlarini 2 kat ASAGIDAKI degerlerle hesaplatir (12 Aralik 2026 (3): 3 -> 2, bitirilen bolge atlaninca Endless 1.2 sa)
                                        #   (Denge v4 son ayar: 4 -> 3; yeni guc kaynaklari Endless'i 1.3 saate indirmisti)
                                        #   dusman_kati(F) = F - 4*L  (sadece F>200; coin'ler GERCEK kattan)
    "endless_enemy_floor_min": 186,     # Ascension, Endless dusmanini en fazla bu katin statlarina kadar geri ceker
    "crown_ascension": 5,               # Crown odulu: Endless'a bu kadar Eternal Ascension seviyesiyle girilir (ilk Endless Boss duvar olmasin)
    "endless_asc_band": 10,             # Ascension seviyesi kazanimi: run baslangicindaki Endless rekorunun en fazla 10 kat
                                        #   altindaki (veya ustundeki) her Endless Boss kesimi = +1 seviye (run sonunda uygulanir)

    # --- Boss ---
    "boss_hp_mult": 200.0,             # Round 47 rebalance (17 Aralik 2026): 72 -> 200 (tek MajiMon + sert tavan sonrasi F10 ilk denemede,
                                       #   4. run'da ~9 dk'da dusuyordu; kullanici Round 48'de de ilk denemede kesti; simdi 5. run, ~12.6 dk);
                                       #   14 Aralik 2026 (2), MC Round 28: 65 -> 72 (Node kaldirmasi yayilinca F20 ilk denemede dusuyordu); 14 Aralik 2026 (1) kullanici karari, MC Round 26: 20 -> 65 (Boss ilk denemede dusmez: alabildigi her Node'u alan
                                       #   sim oyuncusu Boss'a 1-2 kez yenilir, 2.-3. denemede keser; sim.py cheapest politikasi)
                                       # 13 Aralik 2026 (4): 25 -> 20 (Boss duvari dengeli build'de en cok 3 run; F20/F30 Boss'lari
                                       #   ayni katin normal akisindan 2.4-2.8 kat guc istiyordu)
    "boss_horde_share": 0.9,           # 14 Aralik 2026 (1) kullanici karari, MC Round 26: 0.5 -> 0.9 (gec bolge Boss'lari da 2-3 deneme ister). Boss cani suru carpaninin bu ussuyle buyur (13 Aralik 2026 (13) MC Round 14/14b: 1 -> 0 -> 0.5;
                                       #   Boss tek govdedir; 0 F60'i kartla cok kolaylastirdi, F60 195M -> 109M)
    # Round 56 C (karar 28 Aralik 2026; 13 Aralik 2026 (9) "tek egri, bolge istisnasi yok" kuralinin yerine): Act 1'in
    #   Region Boss'larinin can carpani, bolge 1..10 (F10..F100). Erken Boss'lar hafifler (F20-F50 4-5 deneme
    #   istiyordu), gec Boss'lar agirlasir (4 Evolve o bolgelerde gelir, F60-F89 1-2 denemede geciliyordu).
    #   Act 2 ve Endless'ta 1. Round 57 (MC'nin v0.97 F1-F100 testi): F20 0.85 -> 0.72, F30 0.7 -> 0.62,
    #   F50 1.0 -> 0.92 (ucu de 4 deneme istedi; kural: normal Boss en cok 3 deneme).
    "boss_hp_act1": [1.0, 0.72, 0.62, 0.85, 0.92, 1.3, 1.65, 1.7, 1.4, 1.7],
    # Round 56 C: normal canavarlarin tehdit rampasi ("oyun hala boss rush gibi": Boss disinda zorlayan yapi yoktu).
    #   threat_from_floor'a kadar carpan 1, sonra threat_span_floors kat boyunca dogrusal artar, sonra sabit:
    #   can x threat_hp_mult, hasar x threat_dmg_mult. Yalnizca kat akisinin canavarlari (Boss ve cagirdiklari degil).
    "threat_from_floor": 5,
    "threat_span_floors": 20,
    "threat_hp_mult": 2.1,
    "threat_dmg_mult": 1.3,
    # Round 56 C: gec Act 1'de Stamina yeniden run saati. F stamina_late_from'dan Act 1'in son katina kadar tuketim
    #   ayrica x stamina_late_growth^((F - from) / 10) (F100'de x7.6); sonra stamina_late_fade_floors katta 1'e doner.
    #   (Max Stamina bolge basina ~x3.4, tuketim ~x2 buyuyordu: F41'den sonra cubuk bir bolgede %1-9 azaliyordu.)
    "stamina_late_from": 50,
    "stamina_late_growth": 1.5,
    "stamina_late_fade_floors": 35,
    "milestone_boss_hp_mult": 1.3,     # F50/F100/F150/F200 boss'larina EK carpan (MC Round 11b: v0.23'un 1.0'i geri alindi)
    "boss_dmg_mult": 2.0,              # karar 13 Aralik 2026 (9) (AG Review 22/23, MC Round 7): 3.0 -> 2.0 (Boss vurusu bolge basina x3.7
                                       #   buyur, kahraman cani ~x2.5: F30 / F40 Boss'lari Max HP'nin ~%10-12'sini vuruyordu; bolge bazli
                                       #   boss_dmg istisnalari kaldirildi, tek duzgun egri)
    "boss_coin_mult": 10.0,            # Boss MonCoin & NodeCoin = 10x normal (Front) dusum
    "milestone_boss_coin_mult": 2.0,   # Milestone boss: ek x2
    "late_fatigue_start_s": 540.0,     # Gec Yorgunluk (12 Aralik 2026 (5), "even the best build should end by ~15 min"): run bu
    "late_fatigue_double_s": 30.0,     #   sureyi gecince Stamina tuketimi her bu kadar saniyede x2 (sim.late_fatigue_mult; 60 sn Max Stamina'si
                                       #   cok buyuk build'lerde 17 dk run birakiyordu: Max Stamina x2 = run +bu kadar sn)
    "boss_rage_start_s": 60.0,         # 60 sn sonra Boss Ofkesi baslar (13 Aralik 2026 (13) MC Round 14: 45 -> 60; Boss dovusu 60-90 sn)
    "boss_rage_step_s": 10.0,
    "boss_rage_mult": 1.5,             # her 10 sn hasar x1.5 (stalemate engeli)
    "floor_rage_start_s": 45.0,        # kat 45 sn'de temizlenmezse Kat Ofkesi: her 5 sn dusman hasari x1.5 (kilitlenme engeli)
    "floor_rage_step_s": 5.0,
    "floor_rage_mult": 1.5,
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
    "resonance_per_weight": 1.0,       # Rebirth Star Resonance (Round 56 E: yildiz yok): Evolved hasari x(1 + deger), Fusion x(1 + deger x fusion_weight)
    "decree_per_weight": 0.35,         # Sovereign's Decree karti: x(1 + 0.35 x form agirligi); Evolved form 1, Fusion fusion_weight
    "fusion_weight": 3,                # form agirligi: Fusion = 3, Evolved = 1 (kullanici karari; Round 56 E: yildiz yerine form sayisi)
    "twin_evolution_chance": 0.25,     # Rebirth Twin Evolution: Evolve'da bu sansla twin_evolution_levels bedava Power seviyesi
    "twin_evolution_levels": 5,
    # sim yaklasimi (Godot Army.expected ayni hesabi yapar; Blitz Overrun ve test 7 kullanir)
    "sim_mouse_aoe_per_area": 1.5,     # Mouse alanindaki her +%100 -> 1.5 ek hedef esdegeri
    "sim_mouse_aoe_max": 6,            # en fazla 6 ek hedef
    "sim_cc_cap": 0.6,                 # siniflarin cc toplami en fazla %60 dusman DPS'i keser
    "visible_army_max": 12,            # sahnede en fazla 12 sprite, fazlasi "+N" rozeti (GDD §13.2)

    # --- Ana karakter ---
    "hero_base_hp": 20.0,              # + hero_hp_add (Vitality I: duz +can) ; sonra V(L) ve yuzde carpanlari
    "min_damage_per_hit": 1.0,
    "boss_floor_stream": 0.6,          # karar 13 Aralik 2026 (11) (MC Round 10): Boss katlarinda Boss'tan onceki akis yuvalarin bu kadari
                                       #   (katin coin'i ayni, Trail Memory gibi); oyuncu bolgenin son katinda Boss'u gormeden olmesin
    "attacker_cap": 4,                 # 13 Aralik 2026 (15) MC Round 18: kahramana ayni anda tam vuran canavar sayisi; fazlasi
    "attacker_extra_share": 0.3,       #   vurusunun bu payini verir (5-8 govdelik yigilma Max HP'nin %50-60'ini 5 sn'de eritiyordu)
    "crowd_pause_at": 8,               # karar 13 Aralik 2026 (8) (MC Round 6b, AG Review 19): sahnede bu kadar govde varken bekleyen
                                       #   gruplarin saati durur (ordu yetisemeyince gruplar ust uste binip ani olum getiriyordu)
    "armor_floor_share": 0.5,          # karar 13 Aralik 2026 (7) (MC Round 5): Armor'un kestigi pay en az puaninin bu kati (Armor +19
                                       #   en az %9.5 keser; gec katlarda %3-4'e dusup etkisiz kaliyordu)
    "armor_cap": 0.75,                 # Armor'un bir vurustan kestigi en buyuk pay (karar 12 Aralik 2026 (3): en az %25 hep gecer)
    "armor_cap_endless": 0.80,         #   Endless'ta en az %20
    "armor_k": 60.0,                   # Armor egrisi: kesilen pay = A / (A + armor_k x katin olagan vurusu / Max HP); A = armor
                                       #   puani (0.05 = +5). Act 1'de olagan vurus Max HP'nin ~%1'i: tam Armor I (+15) ~%20 keser
    "regen_cap": 0.03,                 # Max HP'nin %3'u / sn (13 Aralik 2026 (16) kullanici ilkesi, MC Round 21: 0.10 -> 0.03;
    "regen_cap_endless": 0.04,         #   "olmeyen + Stamina'si dusmeyen + yavas kat" run'i olmamali; Endless 0.12 -> 0.04)
    "crit_chance_cap": 1.0,
    "crit_damage_base": 1.5,
    "skill_haste_cap": 0.55,
    "skill_haste_cap_chrono": 0.65,
    "skill_haste_cap_endless": 0.65,
    "second_wind_hp": 0.30,

    # --- Mouse ---
    "mouse_base_damage": 2.0,          # + mouse_dmg_add (Sharp Click I: duz +hasar); sonra M(L) ve yuzde carpanlari. 3 -> 2: tiklama hizi serbest (10 Aralik 2026 (2))
    "mouse_normal_cps": 3.0,           # "normal oyuncu" tiklama hizi (tik/sn): sim'in elle vurus varsayimi ve Auto-Strike tavaninin olcusu
    "manual_click_efficiency": 0.75,   # sim: elle tiklayan oyuncunun tutturdugu oran
    "mouse_click_cap_cps": 10.0,       # elle vurus tavani (tik/sn): daha hizli gelen tiklamalar yok sayilir (otomatik tiklayiciya karsi)
    "auto_strike_step": 0.5,           # Auto-Strike hizi = adim x (1 + Node seviyesi) x Attack Speed (sv1 1.0/sn ... sv5 3.0/sn)
    "auto_strike_max_mult": 2.0,       # Auto-Strike tavani = mouse_normal_cps x bu (6/sn)
    "mouse_area_per_region": 0.2,      # karar 13 Aralik 2026 (6) (kullanici, MC Round 3: "the mouse must get area damage during
                                       #   Act 1"): Mouse'un yerlesik alani region_pos mouse_area_from_pos'u gecince bolge basina
                                       #   bu kadar buyur (Formulas.mouse_floor_area; alan carpanina x(1 + bu) olarak girer)
    "mouse_area_from_pos": 1.0,        # yerlesik alan bolge 2'nin ortasindan (F15-16) baslar
    "mouse_area_max": 1.5,             # yerlesik alan en cok +%150 (yaricap x2.5; ~F91'de dolar)
    "mouse_base_radius_px": 28,        # alan vurusunun taban yaricapi (x harita olcegi CombatSim.area_scale); mouse_area_pct yokken vurus
                                       #   TEK hedeflidir; 13 Aralik 2026 (6) MC Round 3b: 18 -> 28 (alan gorunmuyordu)
    "skill_cast_s": 0.35,              # 14 Aralik 2026 (2), MC Round 27: Majimon yetenegi Majimon'dan hedefe ucar, hasar varinca islenir
                                       #   (Godot; sim yetenegi aninda sayar, gecikme kat suresinde ihmal edilir)
    "mouse_bolt_s": 0.12,              # ana karakterin buyusunun hedefe ucus suresi; hasar buyu varinca islenir
    "mouse_crit_base": 0.05,

    # --- Realm Upgrade menusu (MonCoin) ---
    "upgrade_cap_base": 20,            # SERT TAVAN (Round 47 F, 17 Aralik 2026): Lv 20/20'de satir alinmaz; Upgrade Cap I (+20/sv:
                                       #   40/60/80/100) ve II (+50/sv: 250) yukseltir; Endless'ta +1/kat esner
    "upgrade_cap_per_rebirth": 0,
    "buy_max_share": 0.5,              # sag panelin Max alimi tek tiklamada bir satira MonCoin'in en cok bu payini harcar, en az 1 seviye
                                       #   (karar 13 Aralik 2026 (4): "Max must not dump the whole purse into one row")
    "class_power_growth_share": 0.3,   # 13 Aralik 2026 (16) kullanici hata listesi #4: MajiMon Power satiri sinifin kendi fiyatiyla:
                                       #   taban x classes.price, buyume upgrade_cost_growth x price_step^bu (siniflar birlikte seviye atlamaz)
    "upgrade_cost_growth": 1.25,       # fiyat(L) = taban * 1.25^L  (MonCoin 1.24/kat -> kat basina ~1 seviye)
    "upg_dmg_linear": 0.10,            # M(L) = (1+0.10L) * 2^(L/10)   (surekli us; Godot: pow(2.0, L/10.0))
    "upg_dmg_step": 2.0,
    "upg_hp_linear": 0.10,             # V(L) = (1+0.10L) * 2^(L/10)
    "upg_hp_step": 2.0,
    "upg_passive_linear": 0.10,        # P(L) = taban * (1+0.10L)
    # ---- Denge v4 adim 5: MonCoin'e anlamli harcama (9 Aralik 2026 (7))
    "node_spike_max": 4.0,             # karar 13 Aralik 2026 (6) (MC Round 3b: "fix only the giant spikes"): bir Node seviyesi bir
                                       #   oncekinin en cok bu kati (merdiven orani daha buyukse o); Kinship 57K -> 320K, Crit Power
                                       #   21K -> 180K, Upgrade Cap 57K -> 5.7M gibi sicramalar kirpilir, egrinin geri kalani ayni
    "node_spike_from_tf": 30.0,        # tavan yalnizca duvar bolgesinde (seviyenin hedef kati >= bu; erken oyun ayni)
    "node_spike_to_tf": 100.0,         # ve yalnizca Act 1'de (Act 2 / Endless fiyatlari degismez)
    "node_spike_gap": 8.0,             # ve yalnizca ayni cephedeki seviyeler arasinda (hedef katlari en cok bu kadar uzak;
                                       #   uzak katlar arasindaki fark gelirin buyumesidir, sicrama degil)
    "node_cost_stretch": 0.8,          # Node fiyat egrisine tf 10'dan sonra eklenen log10 (tf 100'de bu kadar; sonra ayni egimle surer)
    "chain_above_mult": 2.0,           # CHAIN_ABOVE Node'larinin L1'i = alt basamagin son seviyesi x bu (Endurance III ~8K; 12 Aralik 2026 (4))
    "node_cost_lift_span": 25.0,       # 14 Aralik 2026 (2), MC Round 28: 10 -> 25 (kaldirma tf 10-20'de degil 10-35'te yukselir; F30 duvari
                                       #   tf 20-30 Node'larinin bir anda ~4 kat pahalanmasiydi: run basina 28K NC ile 20-50K'lik tek seviye)
    "node_cost_lift": 0.6,             # 12 Aralik 2026 (5): 0.4 -> 1.0 (Boss Streak); (6): 1.0 -> 0.6 (katlar uzadi, Act 1 de uzadi). tf 10-20 arasinda yukselip sonra sabit kalan log10 kaldirma: ilk Node'lar (tf <= 10) ayni kalir
                                       #   (12 Aralik 2026 (3)-(4): bitirilen bolge atlaninca Act 1 2.1 sa'e inmisti; yalniz stretch'le
                                       #   yapilinca F90 duvari 14 run'a cikti: stretch 0.9 -> 0.8 + lift 0.4)
    # ---- Node seviye merdiveni (kullanici karari 12 Aralik 2026 (2)): bir Node'un seviyeleri run'lara yayilir, ilk run
    #      ikinci basamagi (Endurance II) almaya yetmez; basamak kilidi yok, fiyat belirler
    "node_ladder_ratio": 4.0,          # L1'i 1 NC olan Node'da her seviye oncekinin en az bu kati (1 -> 4 -> 16 -> 64 -> 256)
    "node_ladder_drop": 0.4,           # L1 fiyatinin her 10 katinda oran bu kadar duser (pahali Node'larda seviyeler daha yakin)
    "node_ladder_min": 1.6,            # en dusuk seviye orani
    "skill_mastery_bonus": 0.10,       # Skill Mastery (sk:<sinif>): seviye basina o sinifin skill hasari +%10 (pahali: fiyat x4 / seviye)
    "shop_every_floors": 10,           # Tuccar: savasilan katlarda, kat no'su shop_floor_offset ile biten her katta (F5, F15, ...)
    "shop_floor_offset": 5,            #   (kart haklari 10'larda gelir; boylece her 5 katta bir karar var)
    "shop_choices": 3,                 # uc maldan biri alinir; teklif alinana ya da siradaki tuccara kadar bekler
    "shop_price_floors": 3.0,          # fiyat = mal.price x bu kadar katin toplam MonCoin'i (teklifin geldigi katin geliriyle)
    "shop_price_floors_step": 0.7,     # karar 13 Aralik 2026 (6) (MC Round 3: F38-40'ta mallar 68-128K, kese 15-30K): kat sayisi
                                       #   bolge sayaci basina bu kadar azalir (Formulas.shop_price_scale; F5'te 3, F35'ten sonra 1)
    "shop_price_floors_min": 1.0,      # en az ~1 katin geliri
    "shop_price_growth": 1.5,          # ayni mal bu run'da her alindiginda fiyati x1.5
    "sim_shop_save": 0.3,              # sim oyuncusu teklif acikken gelirinin %30'unu mal icin biriktirir

    # --- MajiMon: sinif basina tek MajiMon, alim yok (Round 47 A, karar 17 Aralik 2026) ---
    "cp_unit_coef": 2.6,               # birim esdegeri = 1 + 2.6 x (MajiMon Power seviyesi)^0.67: eski ordunun sinif basina
    "cp_unit_exp": 0.67,               #   birim sayisi (sim: F12 ~14, F50 ~37, F100 ~58) Power seviyesine baglandi
    "stack_tier_volley": 3,            # birim esdegeri esikleri (GDD 4.2): x3'ten coklu atis gorseli
    "stack_tier_trail": 6,             # x6'dan buyuk atis + iz gorseli
    "volley_bolts": 3,                 # x3'ten (ve Evolved formda) atis bu kadar parcadir; Spread modunda parcalar farkli dusmanlara gider
    "volley_focus_default": 1,         # 1 = sinif ilk kez acildiginda Focus (tum parcalar tek dusmana), 0 = Spread
    "evolve_power_mult": 2.0,          # Evolved form = temel formun gucu x2 (Round 56 E, karar 28 Aralik 2026: tek alim, yildiz yok; 1.5 -> 2)
    "evolve_row_growth": 1.05,         # Evolved satir: TOPLAM Power seviyesinin her 10'unda guc x1.05 (Formulas.evolve_row_mult)
    "evolve_cap_bonus": 20,            # Evolved formda MajiMon Power satirinin tavani Upgrade Cap + 20
    "legacy_evolve_power_mult": 1.5,   # eski kayit gecisi (SaveManager._to_v3): yildizli Evolved guc = x1.5 x (1 + 0.5 x (yildiz - 1));
    "legacy_evolve_star_bonus": 0.5,   #   Evolved satirin seviyesi, yeni guc bundan dusuk olmayacak kadar yukseltilir
    "evolve_cost_floors": 2.0,         # Evolve fiyati = run'in baslangic katinin 2 katlik MonCoin geliri x sinifin price'i (tek alim, buyume yok)
    "evolve_spend_weight": 0.2,        # harcama algoritmasi (sim + otomasyon): Evolve fiyati x0.2 ile tartilir; en ucuz gorunurse ona biriktirilir
    "veteran_power_levels": 3,         # RC Veteran Squad (eski Auto-Recruit): her MajiMon run'a bu kadar Power seviyesiyle baslar

    # --- Fusion ---
    "fusion_transfer_base": 1.00,
    "fusion_overdrive_transfer": 0.30, # RC Fusion Overdrive: aktarim +0.30 (Synergy 5 sv ile en fazla 1.55)
    "fusion_crit_bonus": 0.05,         # Fusion kritigi = iki elementin buyuk temel kritigi + 0.05
    "fusion_skill_mult": 1.3,          # Fusion skill carpani = Evolved skill carpanlarinin ortalamasi x1.3
    "fusion_extra_targets": 1,         # Fusion hedefi = buyuk Evolved hedef sayisi + 1
    "fusion_extra_skill_targets": 2,   # Fusion skill hedefi = buyuk Evolved skill hedefi + 2
    "start_ramp_floors": 3,            # karar 13 Aralik 2026: bolge basindan baslayan run'in ilk bu kadar kati hafif gelir (rampa;
                                       #   "her run en az 3-5 floor ilerlesin"; Formulas.start_ramp)
    "start_ramp_cut": 0.3,             # rampanin ilk katinda canavar cani ve hasari bu kadar az; sonraki katlarda esit adimla 0'a iner
    "start_ramp_cut_empty": 0.85,      # Round 58 (MC'nin v0.98 testi): parasiz (Head Start'siz, 0 MonCoin) bolge baslangicinda rampanin
                                       #   ilk kati bu kadar az. Olcum (gercek motor, 100-200 baslangic): F11'den parasiz baslangiclarin
                                       #   %89'u, F21'den %98'i 60 sn'den once oluyordu ("ilk F11 baslangici yazi tura": 14 sn'de olum, Node yok)
    "start_ramp_empty_last_floor": 21, #   yalnizca bu kata kadarki baslangiclarda (F11, F21): F31+'da parasiz baslangic 0.85 ile de hemen oluyor
                                       #   (%89), sim'in analitik savasi ise onu iyi gecmis sayiyordu; MC: "F31+ and the rest of the curve should not move"
    "start_ramp_drain_cut": 0.0,       # rampanin ilk katinda Stamina tuketimi bu kadar az (kat suresini grup saati belirler; can
                                       #   indirimi tek basina Stamina'yi kurtarmiyordu)
    "run_fatigue": 1.0,                # Run Yorgunlugu: run icinde girilen her yeni bolgede Stamina tuketimi x bu (12 Aralik 2026 (5); (6): 1.5 -> 1.0,
                                       #   uzun katlarda dengeli build 2. bolgede Stamina'siz kaliyordu; sinir azalan iade + Gec Yorgunluk)
    "first_kill_dmg_mult": 0.5,        # run'in ilk kesimine dek canavarlarin vurusu bu carpanla (rapor onerisi 7: yavas tiklayan
                                       #   yeni oyuncu da ilk NodeCoin'ini alir; karar 12 Aralik 2026 (3))
    "first_run_dmg_mult": 0.5,         # karar 13 Aralik 2026 (5): profilin ilk run'i boyunca canavar vuruslari ayrica bu carpanla
                                       #   (ilk run 0 kesimle 11 sn'de olup bir sey kazandirmiyordu); yalnizca Godot (sim'in ilk run'i
                                       #   Stamina ile biter)
    "shop_first_mult": 0.4,            # run'in ilk tuccari bu carpanla satar (rapor onerisi 6: F5'te 153-192 -> ~60-80 MonCoin)
    "skill_shape_evo_mult": 1.25,      # Evolved / Fusion yetenek alani bu kadar buyuk (SKILL_SHAPES)
    "skill_cone_reach_px": 80.0,       # koni alaninin menzili birincil hedefin bu kadar ardina uzanir
    "skill_area_flash_s": 0.4,         # yetenek alaninin yerde gorunme suresi (yalnizca goruntu)
    "fusion_reserve_max": 0.50,        # Fusion Reserve kaydiricisi: MonCoin gelirinin en fazla %50'si Fusion ucretine ayrilir
    # Round 56 E (karar 28 Aralik 2026): Fusion tarif basina TEK alimdir, parcalari harcamaz. Fiyat run'in baslangic katinin
    # geliriyle olcenir (Evolve gibi). Gucu parcalarinin toplam seviyesinden gelir; MonCoin'in Act 2'deki cikisi Fusion Power
    # satiridir (fp:<tarif>): tavansiz, kendi dik fiyat artisiyla (eski ★ asamalarinin yerine).
    "fusion_cost_floors": 6.0,         # tarifin fiyati = baslangic katinin 6 katlik MonCoin geliri (uc parca x Evolve fiyati)
    "fp_cost_floors": 3.0,             # Fusion Power 1. seviye = baslangic katinin 3 katlik geliri
    "fp_cost_growth": 1.6,             #   her seviye x1.6
    "fp_unit_coef": 1.0,               # Fusion Power carpani = 1 + coef x L^exp (Formulas.fusion_units)
    "fp_unit_exp": 1.0,

    # --- Stamina (run saati; kullanici karari 2026-12-08) ---
    #   Max Stamina = (stamina_base + stamina_add) x PROD(1+stamina_pct) x stamina_step_mult^basamak
    #   basamak = Rekor Boss F100 ve ustu ise (RekorBoss - 100)/10 + 1 (en cok stamina_step_max); Act 1'de 0
    #   Tuketim/sn = StaminaDrain(F) x PROD(1+stamina_drain_pct) (carpan en az stamina_drain_min_mult)
    #   StaminaDrain: 1. bolge (F1-10) = stamina_drain_base; r. bolge (r>=2) = round(stamina_drain_r2 x growth^(r-2)); r en fazla 20
    #   Revive duraginda ve Overrun katlarinda tukenmez; Boss savasinda tukenir ve Boss kesimi / Boss Pass doldurmaz
    #   (karar 12 Aralik 2026 (3)); kat kesimi de doldurmaz (Round 47 D). Max Stamina run icinde buyurse (Trail Ration, kart) mevcut da o kadar artar.
    #   0 = run biter ("Exhausted").
    "stamina_base": 20.0,
    "stamina_drain_base": 0.27,        # Round 47 D (17 Aralik 2026): kat iadesi (%75) kalkti; tuketim ~x0.3 (1.0 -> 0.27, per_floor
                                       #   0.05 -> 0.015, r2 1.5 -> 0.45) ki run uzunlugu ayni kalsin
    "stamina_drain_per_floor": 0.015,   # karar 13 Aralik 2026 (4): tuketim kat basina buyur (dogrusal kisim base + bu x (F-1); ustel
                                       #   kisim r2 x growth^(bolge sayaci - 1), eski bolge degeri bolge ortasina oturur). Kullanicinin
                                       #   ornegi 0.25 idi; R2 run'lari 1.6 dk kaliyordu (hedef 3-5 dk), 0.05 + r2 1.5 ile 3.0 dk
    "stamina_drain_r2": 0.45,          # bolge 2'nin ortasindaki tuketim (13 Aralik 2026 (4): 3 -> 1.5, R2 run'lari 3-5 dk; once 12 Aralik 2026 (3))
    "stamina_drain_growth": 2.2,        # bolge basina (13 Aralik 2026 (4): 2 -> 2.2, dusuk R2 tuketimiyle gec bolgelerde olum payi %70'i asmasin)
    "boss_stamina_drain_mult": 0.5,    # karar 13 Aralik 2026 (6) (MC Round 3: F40'ta Boss %50 canda Stamina bitti): Region Boss
                                       #   savasinda Stamina tuketimi bu carpanla (yari hiz; karar 12 Aralik 2026 (3)'teki "Boss'ta
                                       #   Stamina azalir" korunur, Boss basarisizligi daha cok DPS / candan gelir)
    "stamina_drain_min_mult": 0.4,
    "stamina_step_mult": 1.4,          # Rekor Boss basamagi: F100'den itibaren kesilen her Region Boss Max Stamina'yi x1.4 yapar
                                       #   (Denge v5: tuketimden yavas buyur, Rebirth sonrasi run'lar 36 dk'yi asmaz)
                                       #   (= stamina_drain_growth: siradaki bolgenin tuketim artisini tam karsilar; Rebirth carpani YOK)
    "stamina_step_from_boss": 100,     #   ilk basamak F100 Boss'u (Act 1'de carpan yok: yalnizca Node'lar)
    "stamina_step_max": 10,            #   en cok 10 basamak (F190 Boss'u); Endless tuketimi F191-200 oraninda sabit oldugu icin butce de sabit kalir

    # --- Tam sayi kurali (kullanici karari 2026-12-08) ---
    #   Vurus, alinan hasar, dusman cani ve coin dusumu tam sayidir: kesirli beklenen deger agirlikli yuvarlanir
    #   (5.4 -> %60 ihtimalle 5, %40 ihtimalle 6); boylece hicbir yuzde bonus kaybolmaz. Fiyatlar round_coin ile yuvarlanir.
    "coin_round_below": 1000.0,        # bu degerin altindaki fiyatlar en yakin tam sayiya yuvarlanir (en az 1)

    # --- Momentum Climb (Revive): her run 0 Majimon / 0 MonCoin ile secilen baslangic katindan baslar ---
    #   Rekor Boss (B) = bu dongude kesilen en yuksek Boss. Boss Pass: kesilmis Boss'lar tekrar cikmaz, odulleri verilir.
    #   Baslangic kati (kullanici karari 2026-12-10 (4)): F1 ya da Boss'u bu dongude kesilmis bir bolgenin ilk kati (Head
    #     Start Node'u ister; B = F100 -> F91). Atlanan katlar oynanmaz ve coin vermez; kart haklari Revive aninda gelir.
    #     Baslangic parasi Head Start'tan gelir (baslangic katinin N katlik MonCoin geliri).
    #   Overrun (2026-12-09 (7)): HER katta (Cruise ya da yeni kat) ordunun toplam DPS'i katin toplam canini
    #     overrun_s icinde eritiyorsa kat aninda duser (odul tam, Stamina azalmaz): oyuncu "her sey aninda oluyor" izlemez.
    #   Trail Memory: gecilmis katlarda (Cruise, F<=B) daha az canavar; katin toplam coin'i korunur.
    "cruise_floor_transition_s": 1.0,   # Cruise: kat gecisi 2.0 sn -> 1.0 sn
    "no_buy_hint_s": 90.0,              # HUD: savasta bu kadar sn alim yoksa ve hicbir sey alinamiyorsa run'da bir kez
                                        #   Retreat + Node Tree ipucu (karar 12 Aralik 2026 (7); zayif build 120-160 sn alimsiz kaliyordu)
    "endless_overrun_s": 5.0,           # Endless'ta (F200 ustu) Overrun penceresi eski degerinde (karar 12 Aralik 2026 (7): 1.5 sn
                                        #   ve yogun katlar Endless'i 2.1 -> 8.2 sa yapti; ikisi de Act 1-2 icindi)
    "overrun_s": 1.5,                   # Ezici guc: ordunun toplam DPS'i katin toplam canini bu surede eritiyorsa
                                        #   (12 Aralik 2026 (6): 5 -> 1.5. "Reduce Overrun after a Boss Streak stack": 5 sn'de
                                        #   sonraki Boss'u ~15 sn'de kesen her guc bolgenin ilk katlarini da eritiyordu; ilk Boss
                                        #   run'inda F1-F40'in ~30 kati Overrun'du, yuk carpani tek basina bunu cozemiyor)
    "overrun_floor_s": 0.3,             #   kat aninda duser (bu kadar surer; gorselde dusmanlar dogar dogmaz patlar)
    "trail_thin_cap": 0.30,             # Trail Memory canavar azaltma tavani (20 yuva -> 14)
    "swift_return_head_start": 10.0,    # RC Swift Return: run baslangic katinin 10 katlik MonCoin geliriyle de baslar


    # --- Boss'un yuklu saldirisi (ayni karar): Boss'lar can yakar, oyuncu keser ---
    #   Her Region Boss savasin boss_charge_first_s saniyesinde, sonra her boss_charge_every_s'de bir saldiri YUKLER
    #   (boss_charge_s surer; ekranda uyari ve Boss'un yaninda parlayan bir "zayif nokta"). Oyuncu zayif noktaya ELLE
    #   tiklarsa saldiri kesilir: Boss boss_stagger_s boyunca sersemler (saldirmaz) ve +boss_stagger_bonus hasar alir.
    #   Kesilmezse ana karakter Max HP'sinin boss_charge_hp_pct'i kadar hasar alir (zirh islemez) ve
    #   bir sonraki yuklu saldiri x boss_charge_growth guclenir. Otomatik vurus kesmez.
    #   Round 56 B (karar 28 Aralik 2026, "Boss'larin yetenek kullanmasi icin belirli bir surenin gecmesi gerekiyor"):
    #   savasin ilk boss_calm_s saniyesinde Boss yalnizca duz vurur (yetenek sayaclari ve yuklu saldiri o an baslar).
    #   Bolge boss_calm_from_region'dan sonra her bolge boss_calm_step_s kisalir, en az boss_calm_min_s (gec Boss'lar
    #   hizli kesilir; sure ayni kalsa yetenek hic gorulmezdi). Sure dolunca Boss gorunur sekilde Ofke'ye girer.
    "boss_calm_s": 25.0,
    "boss_calm_from_region": 5,
    "boss_calm_step_s": 2.0,
    "boss_calm_min_s": 15.0,
    "boss_charge_first_s": 6.0,         # Round 56 B: sakin evre bittikten sonraki ilk yuklu saldiriya kadar (once savasin 8. sn'si)
    "boss_charge_every_s": 14.0,
    "boss_charge_s": 4.0,
    "boss_charge_hp_pct": 0.35,
    "boss_charge_growth": 1.5,
    "boss_hit_cap_pct": 0.45,           # karar 13 Aralik 2026 (5): Boss'un tek darbesi (kesilmeyen yuklu saldiri ya da tek yetenek
                                        #   vurusu, ornegin Heavy Strike) en cok Max HP'nin bu payi; kesilmeyen yuklu saldiri tek
                                        #   basina oldurmez (en az 1 can birakir). Yalnizca Godot (sim'in beklenen hasari bunun altinda)
    "boss_ability_gap_s": 3.0,         # AG Review 15/16 (13 Aralik 2026 (7)): bir hasar yetenegi bitip hasari indikten sonra bu kadar
                                       #   sn baska hasar yetenegi baslamaz (Multi-Strike + Volley ust uste binmez; ortalama DPS ayni)
    "boss_hit_cap_milestone_pct": 0.7,  # ayni tavan Milestone Boss'larinda (F50 / F100 / F150 / F200 ...)
    "boss_stagger_s": 4.0,
    "boss_stagger_bonus": 0.5,
    "boss_weak_radius_px": 30.0,        # zayif noktanin tiklama yaricapi (genis: refleks degil, dikkat ister)
    "sim_interrupt": 0.75,              # sim oyuncusu yuklu saldirilarin %75'ini keser

    # --- Sandik (ayni karar): savasilan katlarda sahneye dusen, tiklaninca acilan odul ---
    #   Savasilan (Overrun / atlanan olmayan) her katin son canavari dusunce chest_chance olasilikla bir sandik duser;
    #   chest_life_s boyunca yerde kalir. ELLE tiklaninca katin toplam MonCoin + NodeCoin'inin chest_floor_share kadarini verir.
    "chest_chance": 0.3,
    "chest_floor_share": 0.5,
    "chest_life_s": 12.0,
    "chest_radius_px": 26.0,
    "sim_chest_collect": 0.8,           # sim oyuncusu sandiklarin %80'ini toplar

    # --- Resolve (kullanici karari 2026-12-09 (7): oyun hicbir yerde kilitlenmemeli) ---
    #   Yeni bir Region Boss kesilmeden biten her run (olum, yorulma, Boss yenilgisi) 1 Resolve yuku verir; yuk basina
    #   tum hasar, Max HP ve Max Stamina +resolve_per_stack (tek kaynak, toplanir). Yeni Region Boss kesilince ve
    #   Rebirth'te sifirlanir. Retreat yuk vermez.
    "resolve_per_stack": 0.15,         # 14 Aralik 2026 (2), MC Round 28: 0.07 -> 0.15 (F30 Boss'u her Node'u alan oyuncuya 7-10 deneme
                                       #   suruyordu; basarisiz her run bir sonraki denemeyi belirgin guclendirir, ilk deneme ayni kalir);
                                       #   10 Aralik 2026 (7): 0.03 -> 0.05 (uzun duvarlar: en kotu normal Boss <= 12 run);
                                       #   12 Aralik 2026 (3): 0.05 -> 0.07 (bos orduyla girilen yeni bolgede F90 duvari 14 run'du;
                                       #   0.08 ilk Boss'u 12.8 dk'ya cekiyordu)
    "resolve_max": 30,
    "resolve_late_from": 2,            # 14 Aralik 2026 (3), MC Round 29: F30'un 4. denemesi 3.'den ileri gitmedi; bu kadar yukten
    "resolve_late_per_stack": 0.50,    #   sonraki her yuk resolve_late_per_stack verir (kullanici kurali: Boss basina en cok 3 run).
                                       #   MC Round 31: 3 / 0.30 -> 2 / 0.50 (F40 Tempest Roc her Node'u alan oyuncuya 6 deneme suruyordu;
                                       #   sim'de Act 1 2.51-2.56 sa, Boss denemeleri <= 4)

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
    "rebirth_moncoin_mult": 8.0,       # Denge v4 (2026-12-09 (7)): 10 -> 8. Daha dusugu (2-3 denendi) Act 2'nin sonunu kilitliyor
    "rebirth_enemy_dmg_mult": 1.5,     # Rebirth basina dusman HASARI x1.5 (can ayni): MonCoin carpani ana karakteri devlestirir,
                                       #   dusman hasari da buyumezse Act 2'de hicbir sey can yakmaz (1.75 ve ustu F200'u kilitler)
    "boss_act2_growth": 1.2,           # Act 2 Boss cani: F100 ustundeki her bolge icin x1.2 (F110 x1.2 ... F200 x6.2; karar 10 Aralik 2026 (5))
    "boss_act2_steps_max": 10,         #   Endless'ta F200 degerinde kalir
    "rebirth_nodecoin_mult": 3.0,
    "rebirth_rc_per_rebirth": 1,
    "endless_rc_per_threshold": 1,     # F200 ustu her yeni 10'luk Boss ilk kesimde 1 RC
    "eternal_power_per_rc": 0.10,      # agac bittikten sonra her RC: +%10 hasar ve +%10 Max HP
    "boss_mutatecoin": [1, 2, 3],      # Region Boss ilk kesiminde MutateCoin: temel / Mutate Abundance I / II
    "mutate_abundance_rebirth_mc": 2,  # RC Mutate Abundance II: her Rebirth basinda +2 MutateCoin
    "remembered_path_below_gate": 50,  # RC Remembered Path: yeni kesilen kapinin 50 kat altina kadarki Boss'lar kesilmis sayilir

    # --- Zaman / sahne (sim ve oyun) ---
    "floor_transition_s": 2.0,
    "swift_march_transition_s": 0.5,   # Swift March Node'u: kat gecisi 2.0 -> 0.5 sn
    "run_end_pause_s": 3.0,            # run bitince (olum, yorulma, Retreat...) Ozet'ten once bitis yazisi + animasyon; en cok bu
                                       #   kadar kalir, sonra kendiliginden kapanir (tasarimci istegi 13 Aralik 2026: 1.8 -> 3.0)
    "summary_click_guard_s": 0.6,      # Ozet acilinca bu sure dugmeler tiklanmaz (MC Round 34: zayif noktaya tiklamalar Ozet'i atladi)
    "run_end_skip_after_s": 1.6,       # bitis yazisi en az bu kadar gorunur; bu surede tiklama ve tus yok sayilir, sonra tiklama
                                       #   kapatir (tasarimci istegi 13 Aralik 2026: "do not dismiss them instantly"; 0.35 -> 1.6)
    "revive_pause_s": 0.9,             # Revive: ilk kattan once ana karakterin dogus animasyonu (yalniz goruntu)
    "swarm_group_size": 3,
    "horde_per_region": 1,             # Suru (karar 10 Aralik 2026 (3)): her kat yuvasi bir paket; paket boyu bolge basina +1
    "horde_max": 20,                   # paket boyu tavani (F191+ 20 canavar); paketin hasari ve coin'i tek canavarinki kadar
    "horde_member_hp": 0.3,            # 14 Aralik 2026 (1) kullanici karari, MC Round 26: 0.5 -> 0.3 (duvar normal katlar degil Boss olsun; bolge 6-8 katlari 50+ sn idi). Denge v5: paketin cani = tek canavar x max(1, paket boyu x bu deger) (coin ayni)
    "dense_from_region": 3,            # 12 Aralik 2026 (6) "From region 3 on, make floors denser so a fought floor takes ~25-30 s"
                                       #   (F200'e kadar; Endless eski 3 grupta, karar (7)):
    "floor_groups_dense": 8,           #   bu bolgeden itibaren kat bu kadar grupta gelir. Kat suresini grup sayisi x haritayi gecis
                                       #   suresi belirler (sahne bosalinca siradaki grup hemen gelir); can artirmak denendi, kat
                                       #   ~%10 uzadi, Act 1 uzadi. Savasilan kat medyani (dengeli, bolge 3+): 3 grup ~19 sn, 7 grup ~24 sn, 8 grup ~26 sn
                                       #   (Overrun penceresi 1.5 sn ile; kolay katlar da savasildigi icin medyan duser)
    "act2_wave_growth": 1.15,          # Denge v5: Act 2'de F100 ustundeki her bolge icin kat dusmanlarinin cani x bu deger
    "act2_ward_per_region": 0.1,       # Denge v5 Elemental Ward: Act 2'de F100 ustundeki her bolge, Fusion olmayan Majimon hasari -bu kadar
    "act2_ward_max": 0.9,              #   en cok bu kadar (Fusion ve Mouse tam vurur)
    "boss_kill_heal_pct": 0.25,        # Region Boss kesilince (ve Boss Pass'te) ana karakter Max HP'nin bu payi kadar iyilesir
                                       #   (karar 13 Aralik 2026 (4): "A boss kill should not fully refill HP (e.g. restore 25%)"; once %100)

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
    "back":  dict(hp=0.7, dmg=0.6, interval=1.8, speed=90, stop=200, resist=0.00, coin=1.2, ranged=True, name_tr="Arka Sıra"),
    "swarm": dict(hp=0.6, dmg=0.21, interval=0.7, speed=150, stop=30, resist=0.00, coin=0.4, ranged=False, name_tr="Sürü (x3 grup)"),
    "boss":  dict(hp=None, dmg=None, interval=1.5, speed=60, stop=50, resist=0.25, coin=None, ranged=False, name_tr="Region Boss"),
}

# Kat deseni: yuva i -> role = WAVE_PATTERN[(3*i) % 10] (her 10 yuvada desenin hepsi bir kez gelir)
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
    dict(id="naji", element="normal", base="NajiMon", evo="NovajiMon", price=1.00, price_step=1.00, dmg=10, rate=1.20, crit=0.30,
         targets=1, sec=0.0, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.03,
         skill_mult=4.0, skill_targets=4, skill_cd=8.0,
         evo_targets=2, evo_sec=0.6, evo_dot=0.0, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.05,
         evo_crit_bonus=0.15, evo_critdmg_bonus=0.5, evo_skill_mult=7.0, evo_skill_targets=6,
         hit_type_tr="Tekli / Ricochet", passive=None,
         basic="Kinetic Bolt", basic_fx="Precision Crit", skill="Kinetic Shockwave",
         evo_basic="Hyper Pulse", evo_fx="Overcrit", evo_skill="Astral Shockwave"),
    dict(id="fire", element="fire", base="FajiMon", evo="InfajiMon", price=1.50, price_step=0.99, dmg=16, rate=0.75, crit=0.15,
         targets=3, sec=0.5, dot=0.33, mark=0.0, shred=0.0, execute=0.0, cc=0.0,
         skill_mult=5.0, skill_targets=5, skill_cd=10.0,
         evo_targets=4, evo_sec=0.6, evo_dot=0.75, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.0,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=8.0, evo_skill_targets=8,
         hit_type_tr="Alan (AoE)", passive="fire",
         basic="Ember Bolt", basic_fx="Burn", skill="Magma Eruption",
         evo_basic="Blaze Orb", evo_fx="Intense Burn", evo_skill="Supernova"),
    dict(id="water", element="water", base="WajiMon", evo="TsujiMon", price=1.10, price_step=1.01, dmg=11, rate=1.10, crit=0.15,
         targets=2, sec=0.4, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.08,
         skill_mult=4.0, skill_targets=5, skill_cd=9.0,
         evo_targets=3, evo_sec=0.5, evo_dot=0.0, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.15,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=6.0, evo_skill_targets=8,
         hit_type_tr="Tekli / Dalga", passive="water",
         basic="Aqua Jet", basic_fx="Soak", skill="Tidal Bomb",
         evo_basic="Hydro Spear", evo_fx="Deep Soak", evo_skill="Abyssal Tsunami"),
    dict(id="earth", element="earth", base="EajiMon", evo="QuajiMon", price=1.40, price_step=0.99, dmg=15, rate=0.70, crit=0.10,
         targets=3, sec=0.5, dot=0.24, mark=0.0, shred=0.0, execute=0.0, cc=0.08,
         skill_mult=3.5, skill_targets=5, skill_cd=11.0,
         evo_targets=4, evo_sec=0.6, evo_dot=0.48, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.14,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=5.5, evo_skill_targets=8,
         hit_type_tr="Alan (AoE)", passive="earth",
         basic="Venom Stone", basic_fx="Poison", skill="Tectonic Rupture",
         evo_basic="Blight Boulder", evo_fx="Corrosive Poison", evo_skill="Cataclysmic Quake"),
    dict(id="air", element="air", base="AajiMon", evo="HurjiMon", price=0.80, price_step=1.03, dmg=9, rate=1.50, crit=0.20,
         targets=3, sec=0.6, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.05,
         skill_mult=3.0, skill_targets=6, skill_cd=10.0,
         evo_targets=5, evo_sec=1.0, evo_dot=0.0, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.10,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=4.5, evo_skill_targets=9,
         hit_type_tr="Delici (Pierce)", passive="air",
         basic="Gale Blade", basic_fx="Pierce", skill="Tempest Vortex",
         evo_basic="Cyclone Crescent", evo_fx="Multi-Pierce", evo_skill="Eye of the Hurricane"),
    dict(id="light", element="light", base="LajiMon", evo="RadjiMon", price=1.25, price_step=1.00, dmg=12, rate=1.05, crit=0.30,
         targets=1, sec=0.0, dot=0.0, mark=0.15, shred=0.0, execute=0.0, cc=0.0,
         skill_mult=5.0, skill_targets=3, skill_cd=9.0,
         evo_targets=1, evo_sec=0.0, evo_dot=0.0, evo_mark=0.30, evo_shred=0.0, evo_execute=0.0, evo_cc=0.0,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=8.0, evo_skill_targets=5,
         hit_type_tr="Tekli / Sütun", passive="light",
         basic="Radiant Bolt", basic_fx="Mark", skill="Solar Pillar",
         evo_basic="Solar Lance", evo_fx="Radiant Mark", evo_skill="Heavenly Convergence"),
    dict(id="void", element="void", base="VajiMon", evo="SinjiMon", price=1.60, price_step=0.98, dmg=14, rate=0.85, crit=0.15,
         targets=2, sec=0.5, dot=0.0, mark=0.0, shred=0.30, execute=0.0, cc=0.04,
         skill_mult=6.0, skill_targets=5, skill_cd=12.0,
         evo_targets=3, evo_sec=0.6, evo_dot=0.0, evo_mark=0.0, evo_shred=0.60, evo_execute=0.0, evo_cc=0.06,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=9.0, evo_skill_targets=8,
         hit_type_tr="Temas / Kara Delik", passive="void",
         basic="Null Orb", basic_fx="Armor Shred", skill="Singularity",
         evo_basic="Abyssal Sphere", evo_fx="Total Shred", evo_skill="Supermassive Collapse"),
    dict(id="life", element="life", base="LiajiMon", evo="VerjiMon", price=0.90, price_step=1.02, dmg=10, rate=1.15, crit=0.10,
         targets=2, sec=0.5, dot=0.0, mark=0.0, shred=0.0, execute=0.0, cc=0.08,
         skill_mult=3.0, skill_targets=5, skill_cd=10.0,
         evo_targets=3, evo_sec=0.6, evo_dot=0.12, evo_mark=0.0, evo_shred=0.0, evo_execute=0.0, evo_cc=0.15,
         evo_crit_bonus=0.0, evo_critdmg_bonus=0.0, evo_skill_mult=4.5, evo_skill_targets=8,
         hit_type_tr="Çoklu Ok / Alan", passive="life",
         basic="Thorn Dart", basic_fx="Root", skill="Overgrowth",
         evo_basic="Briar Volley", evo_fx="Entangle", evo_skill="World Tree's Embrace"),
    dict(id="death", element="death", base="DajiMon", evo="ReajiMon", price=1.75, price_step=0.97, dmg=13, rate=1.00, crit=0.25,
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
# Ordu esnetmesi (kullanici karari 14 Aralik 2026 (1), MC Round 26: "10 units hitting 3 instead of 3 units hitting 10";
# Fusion icin 30+ NajiMon olagan olmali): birim ARMY_STRETCH kat zayif, fiyat egrisi k ekseninde ARMY_STRETCH kat esner
# (sinifin price_step'i ^(1/f)). Round 47 A (17 Aralik 2026) birim alimini kaldirdi; birim hasari ayni kalir, birim
# sayisinin yerini MajiMon Power seviyesinden gelen birim esdegeri (sim.class_units) alir.
ARMY_STRETCH = 2.5
for _c in CLASSES:
    _c["dmg"] = round(_c["dmg"] * UNIT_DMG_SCALE / ARMY_STRETCH, 3)
    _c["price_step"] = round(_c["price_step"] ** (1.0 / ARMY_STRETCH), 6)
# Yetenek alanlari (GDD 4.1, karar 12 Aralik 2026 (3)): her sinifin yetenegi kendi alanina vurur; birincil hedef hep vurulur,
# ek hedefler (skill_targets - 1) yalnizca alanin icinden secilir. Alanda yeterli canavar yoksa artan ek hedeflerin
# gucu birincil hedefe biner: toplam yetenek hasari degismez (sim degismez), alan yalnizca hasarin nereye dustugunu
# belirler. skill_size bolge 1 haritasinda dunya pikselidir (Evolved x skill_shape_evo_mult; Fusion iki alanin
# birlesimi); alan haritayla buyur (dogus mesafesi / map_spawn_base_px; koninin acisi degil menzili), boylece her bolgede
# alanin kapladigi pay ve ekrandaki boyu aynidir.
#   chain  : vurulan canavardan size px icindeki en yakin vurulmamis canavara seker (NajiMon)
#   cone   : ana karakterden birincil hedefe acilan size derecelik yarim aciyla koni, menzil birincil + skill_cone_reach_px
#   lane   : birincil hedefin seridi boyunca dalga (|y - y0| <= size; 36 px = kendi seridi ve iki komsusu)
#   fissure: birincil hedefin hizasinda seritleri dikine kesen yarik (|x - x0| <= size)
#   circle : birincil hedefin cevresinde size px cember
#   hero   : ana karakterin cevresinde size px halka (birincil hedef nerede olursa olsun vurulur)
#   lowest : birincil hedefin size px cevresindeki en az canli canavarlar
SKILL_SHAPES = {
    "naji": ("chain", 80), "fire": ("cone", 32), "water": ("lane", 36), "earth": ("fissure", 48), "air": ("circle", 110),
    "light": ("circle", 48), "void": ("circle", 72), "life": ("hero", 180), "death": ("lowest", 110),
}
for _c in CLASSES:
    _c["skill_shape"], _c["skill_size"] = SKILL_SHAPES[_c["id"]]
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
    # Denge v4 adim 5: sinifa ozel, pahali skill yukseltmesi. Kendi fiyat carpani vardir (growth), seviye tavani yoktur.
    "skill_mastery": dict(base_cost=2000.0, kind="skill", growth=4.0, name_tr="{class} Skill Ustalığı", name_en="{class} Skill Mastery"),
}

# Tuccarin mallari (Denge v4 adim 5): run boyu suren bonuslar; ayni mal ust uste alinirsa bonus TOPLANIR (tek kaynak "shop").
# price: shop_price_floors x katin geliri uzerine carpan. sim_rank: sim oyuncusunun tercih sirasi (kucuk = once).
WARES = [
    dict(id="whetstone",    stats=[("majimon_dmg_pct", 0.10)], price=1.0, sim_rank=1, name="Whetstone",
         desc_tr="Bu run'da Majimon hasarı +%10.", desc_en="Majimon damage +10% for this run."),
    dict(id="focus_lens",   stats=[("mouse_dmg_pct", 0.15)],   price=0.8, sim_rank=6, name="Focus Lens",
         desc_tr="Bu run'da Mouse hasarı +%15.", desc_en="Mouse damage +15% for this run."),
    dict(id="heart_tonic",  stats=[("hero_hp_pct", 0.15)],     price=0.8, sim_rank=3, name="Heart Tonic",
         desc_tr="Bu run'da Max HP +%15.", desc_en="Max HP +15% for this run."),
    dict(id="trail_ration", stats=[("stamina_drain_pct", -0.15)], price=0.8, sim_rank=4, name="Trail Ration",
         # Round 52 (17 Aralik 2026): Stamina run icinde hic artmaz; +%10 Max Stamina bos kalirdi -> tuketim -%15
         desc_tr="Bu run'da Stamina tüketimi -%15.", desc_en="Stamina drain -15% for this run."),
    dict(id="coin_purse",   stats=[("moncoin_pct", 0.10)],     price=1.2, sim_rank=2, name="Coin Purse",
         desc_tr="Bu run'da MonCoin kazancı +%10.", desc_en="MonCoin gain +10% for this run."),
    dict(id="node_ledger",  stats=[("nodecoin_pct", 0.06)],    price=1.5, sim_rank=5, name="Node Ledger",
         desc_tr="Bu run'da NodeCoin kazancı +%6.", desc_en="NodeCoin gain +6% for this run."),
]
WARE_BY_ID = {w["id"]: w for w in WARES}

# ---------------------------------------------------------------------------
# 4) NORMAL NODE AGACI (92 Node)
# ---------------------------------------------------------------------------
# Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: KD diyagonal;
# stamina: KB diyagonal (-d-l, -d+l)
# currency: "nc" (NodeCoin) | "mc" (MutateCoin)
# cost: 1. seviye fiyati; r: seviye fiyat carpani (fiyat(L)=round(cost*r^(L-1)), L=1..max)
# effects: [(stat, deger_seviye_basi)]  -> ayni Node'un seviyeleri TOPLANIR; farkli Node'lar CARPILIR.
# sim_w: simulasyondaki satin alma onceligi agirligi (oyunla ilgisi yok)
# Denge v4 adim 6 alanlari:
#   excludes   : bu Node alinmissa listedekiler ALINAMAZ (birbirini dislayan yollar; respec ucretsiz oldugu icin geri donulur)
#   needs      : etkiler yalnizca listedeki siniflarin HEPSI sahnedeyken calisir (sinif bagi)
#   per_class  : etkiler sahnedeki FARKLI sinif sayisiyla carpilir (Kinship)
#   req_rebirth: bu kadar Rebirth'ten once gorunmez / muhurludur (Rebirth dali; Act 1'de spoiler yok)
#   grid       : agac ekraninda sabit izgara konumu (pact ve echo dallari)
def N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency="nc",
      sim_w=1.0, sealed_until_rebirth=False, unlocks=None, excludes=None, needs=None, per_class=False, req_rebirth=0,
      grid=None):
    return dict(id=id, branch=branch, tier=tier, d=d, l=l, parent=parent, max_lv=max_lv, cost=cost, r=r,
                effects=effects, name=name, desc_tr=desc_tr, desc_en=desc_en, currency=currency,
                sim_w=sim_w, sealed_until_rebirth=sealed_until_rebirth, unlocks=unlocks or [],
                excludes=excludes or [], needs=needs or [], per_class=per_class,
                req_rebirth=max(req_rebirth, 1 if sealed_until_rebirth else 0), grid=grid)

R_STD, R_ECO = 1.35, 1.50

# Head Start I / II / III (karar 10 Aralik 2026 (4)): seviye basina, run'in baslangic katinin kac katlik MonCoin geliri.
# Atlanan katlar coin vermez; baslangic parasi yalnizca buradan gelir (sim ile ayarlandi: GDD 2.4).
HEAD_START_FLOORS = (3.0, 8.0, 20.0)   # Round 47 E (17 Aralik 2026): baslangic kesesi kalkti, parasi Head Start'a tasindi;
#   rebalance: 10/25/60 (toplam 245 kat) her satiri run basinda sert tavana (100) cikariyordu, sonra 2-4 dk alim yoktu
                                          #   (eski kese ilk bolgelerde ~3-12, dongu ilerledikce yuzlerce katlik gelirdi; 5/10/15 -> 10/25/60)


def fmt_tr(x):
    """Node aciklamasindaki sayi (Turkce: ondalik virgul)."""
    return ("%d" % x if float(x).is_integer() else "%g" % x).replace(".", ",")


def fmt_en(x):
    """Node aciklamasindaki sayi (Ingilizce)."""
    return "%d" % x if float(x).is_integer() else "%g" % x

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
      "NajiMon → NovajiMon Evolve'unu açar.", "Unlocks NajiMon → NovajiMon evolution.", unlocks=["evolve:naji"], sim_w=10),
    # Round 56 D (28 Aralik 2026): NodeCoin ile alinir (NODE_COST_FIX), MutateCoin istemez; MutateCoin yalnizca element siniflarina gider

    # ---------------- STAMINA (Kuzey-Bati diyagonali; run saati) ----------------
    # Endurance I-II: 1. bolge (duz ek). Endurance III: 2. bolge (x5). Endurance IV-XI: 3.-10. bolgeler (her biri x3).
    # Her bolgenin tuketimi bir oncekinin kati oldugu icin o bolgenin Endurance Node'u alinmadan Boss'a yurunemez.
    N("endurance_1", "stamina", 1, 1, 0, "awakening", 5, 1, R_STD, [("stamina_add", 10)], "Endurance I",
      "Max Stamina +10 (seviye başına).", "Max Stamina +10 per level.", sim_w=2),
    N("endurance_2", "stamina", 1, 2, 0, "endurance_1", 5, 1, R_STD, [("stamina_add", 36)], "Endurance II",
      "Max Stamina +36 (seviye başına).", "Max Stamina +36 per level.", sim_w=2),
    N("endurance_3", "stamina", 1, 3, 0, "endurance_2", 5, 1, R_STD, [("stamina_pct", 0.4)], "Endurance III",
      "Max Stamina +%40 (seviye başına).", "Max Stamina +40% per level.", sim_w=2),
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
    N("steady_pace", "stamina", 2, 3, -1, "endurance_3", 5, 1, R_STD, [("stamina_drain_pct", -0.08)], "Steady Pace",
      "Stamina tüketimi -%8 (seviye başına).", "Stamina drain -8% per level.", sim_w=2),
    N("deep_breath", "stamina", 3, 5, -1, "endurance_5", 5, 1, R_STD, [("stamina_drain_pct", -0.05)], "Deep Breath",
      "Stamina tüketimi -%5 (seviye başına).", "Stamina drain -5% per level.", sim_w=2),

    # ---------------- HEALTH (Kuzey) ----------------
    N("vitality_1", "health", 1, 1, 0, "awakening", 5, 5, R_STD, [("hero_hp_add", 5)], "Vitality I",
      "Ana karakter Max HP +5 (seviye başına).", "Hero Max HP +5 per level."),
    N("regen_1", "health", 1, 2, -1, "vitality_1", 5, 15, R_STD, [("regen_pct", 0.004)], "Regeneration I",
      "Saniyede Max HP'nin %%0.4'ü kadar can yenileme (seviye başına; tavan %%%s/sn)." % fmt_tr(100 * PARAMS["regen_cap"]),
      "Regenerate 0.4%% Max HP/s per level (cap %s%%/s)." % fmt_en(100 * PARAMS["regen_cap"])),
    N("recruit_1", "health", 1, 2, 0, "vitality_1", 5, 60, R_ECO, [("power_cost_pct", -0.03)], "Trainer I",
      "MajiMon Power satırlarının fiyatı -%3 (seviye başına).", "MajiMon Power upgrade price -3% per level."),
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
    N("recruit_2", "health", 2, 4, 0, "vitality_2", 5, 15000, R_ECO, [("power_cost_pct", -0.04)], "Trainer II",
      "MajiMon Power satırlarının fiyatı -%4 (seviye başına).", "MajiMon Power upgrade price -4% per level."),
    N("evolve_water", "health", 2, 4, 1, "unlock_water", 1, 1, 1.0, [], "Evolve: TsujiMon",
      "WajiMon → TsujiMon Evolve'unu açar.", "Unlocks WajiMon → TsujiMon evolution.", currency="mc", unlocks=["evolve:water"]),
    N("life_passive", "health", 2, 5, -1, "unlock_life", 1, 9000, 1.0, [], "LiajiMon Passive",
      "LiajiMon Max HP pasifini açar.", "Activates the LiajiMon Max HP passive.", unlocks=["passive:life"]),
    N("vitality_3", "health", 3, 5, 0, "recruit_2", 5, 150000, R_STD, [("hero_hp_pct", 0.50)], "Vitality III",
      "Ana karakter Max HP +%50 (seviye başına).", "Hero Max HP +50% per level."),
    N("evolve_life", "health", 3, 6, -1, "unlock_life", 1, 1, 1.0, [], "Evolve: VerjiMon",
      "LiajiMon → VerjiMon Evolve'unu açar.", "Unlocks LiajiMon → VerjiMon evolution.", currency="mc", unlocks=["evolve:life"]),
    N("second_wind", "health", 3, 6, 0, "vitality_3", 1, 800000, 1.0, [("second_wind", 1)], "Second Wind",
      "Her run'da 1 kez can 0'a inince %30 HP ile hayatta kalır.", "Once per run, survive lethal damage at 30% HP."),
    N("vitality_4", "health", 4, 7, 0, "second_wind", 5, 20000000, R_STD, [("hero_hp_pct", 0.80)], "Vitality IV",
      "Ana karakter Max HP +%80 (seviye başına).", "Hero Max HP +80% per level."),
    N("recruit_3", "health", 4, 7, 1, "second_wind", 5, 40000000, R_ECO, [("power_cost_pct", -0.05)], "Trainer III",
      "MajiMon Power satırlarının fiyatı -%5 (seviye başına).", "MajiMon Power upgrade price -5% per level."),

    # ---------------- ATTACK (Dogu) ----------------
    N("sharp_click_1", "attack", 1, 1, 0, "awakening", 5, 5, R_STD, [("mouse_dmg_add", 1)], "Sharp Click I",
      "Mouse Attack hasarı +1 (seviye başına).", "Mouse Attack damage +1 per level."),
    N("auto_strike", "attack", 1, 2, -1, "sharp_click_1", 5, 20, 3.0, [("auto_strike", 1)], "Auto-Strike",
      "İmlecin altına kendiliğinden vurur: 1. seviyede saniyede 1 vuruş, her seviye +0,5 (Attack Speed ile hızlanır). Elle tıklamak her zaman ek vuruştur.",
      "The hero aims and strikes by itself (the nearest enemy, or the back row behind a front row): 1 strike per second at level 1, +0.5 per level (Attack Speed makes it faster). Your own clicks always add more.", sim_w=5),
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
    N("evolve_fire", "attack", 2, 4, 1, "unlock_fire", 1, 1, 1.0, [], "Evolve: InfajiMon",
      "FajiMon → InfajiMon Evolve'unu açar.", "Unlocks FajiMon → InfajiMon evolution.", currency="mc", unlocks=["evolve:fire"]),
    N("unlock_air", "attack", 2, 4, 2, "unlock_fire", 1, 1, 1.0, [], "Unlock: AajiMon",
      "AajiMon sınıfını açar.", "Unlocks the AajiMon class.", currency="mc", unlocks=["class:air"]),
    N("swift_strike_2", "attack", 3, 5, -1, "backline_focus", 5, 120000, R_STD, [("speed_all_pct", 0.15)], "Swift Strike II",
      "Mouse ve tüm Majimon Attack Speed +%15 (seviye başına).", "Mouse and all Majimon Attack Speed +15% per level."),
    N("skill_haste_1", "attack", 3, 5, 0, "majimon_might_2", 5, 600000, R_ECO, [("skill_haste", 0.05)], "Skill Haste I",
      "Majimon skill bekleme süresi -%5 (seviye başına).", "Majimon skill cooldown -5% per level."),
    N("air_passive", "attack", 2, 5, 2, "unlock_air", 1, 12000, 1.0, [], "AajiMon Passive",
      "AajiMon Attack Speed % pasifini açar.", "Activates the AajiMon Attack Speed % passive.", unlocks=["passive:air"]),
    N("majimon_might_3", "attack", 4, 6, 0, "skill_haste_1", 5, 25000000, R_STD, [("majimon_dmg_pct", 0.75)], "Majimon Might III",
      "Tüm Majimon hasarı +%75 (seviye başına).", "All Majimon damage +75% per level."),
    N("evolve_air", "attack", 3, 6, 2, "unlock_air", 1, 1, 1.0, [], "Evolve: HurjiMon",
      "AajiMon → HurjiMon Evolve'unu açar.", "Unlocks AajiMon → HurjiMon evolution.", currency="mc", unlocks=["evolve:air"]),
    N("skill_haste_2", "attack", 4, 7, 0, "majimon_might_3", 5, 60000000, R_ECO, [("skill_haste", 0.06)], "Skill Haste II",
      "Skill bekleme süresi -%6 (seviye başına; toplam tavan -%55).", "Skill cooldown -6% per level (total cap -55%)."),

    # ---------------- UTILITY (Bati) ----------------
    N("coin_gain_1", "utility", 1, 1, 0, "awakening", 5, 10, R_ECO, [("moncoin_pct", 0.20)], "Coin Gain I",
      "MonCoin kazanımı +%20 (seviye başına).", "MonCoin gain +20% per level."),
    N("armor_1", "utility", 1, 2, -1, "coin_gain_1", 5, 15, R_STD, [("armor_pts", 0.03)], "Armor I",
      "Ana karakter Armor +3 puan (seviye başına). Armor her vuruşu keser; katın vuruşu canına göre büyüdükçe daha az keser (en çok %75).",
      "Hero Armor +3 points per level. Armor cuts every hit; the harder a floor hits next to your Max HP, the less it cuts (at most 75%)."),
    N("wave_density_1", "utility", 1, 2, 0, "coin_gain_1", 5, 60, R_ECO, [("wave_density", 1)], "Crowd Density I",
      "Her katta %d canavar yuvası daha gelir (seviye başına); katın MonCoin ve NodeCoin'i de o oranda artar. Katlar uzar: Kat Öfkesi'ne daha çabuk varırsın." % PARAMS["density_slots"],
      "Each floor brings %d more enemy slots per level; the floor pays that much more MonCoin and NodeCoin. Floors last longer, so Floor Rage comes sooner." % PARAMS["density_slots"]),
    N("blast_radius_1", "utility", 1, 2, 1, "coin_gain_1", 5, 30, R_STD, [("mouse_area_pct", 0.15)], "Blast Radius I",
      "Mouse vuruşun (yalnızca Mouse, Majimon'ların değil) tek hedef yerine bir çemberdeki her düşmana vurur; çember vurduğu yerde parlar. Yarıçap +%15 (seviye başına).", "Your Mouse strike (only the Mouse, not your Majimon) hits every enemy in a circle instead of one target; the circle flashes where it lands. Radius +15% per level."),
    N("head_start", "utility", 1, 3, -1, "armor_1", 5, 1, R_STD, [("head_start", HEAD_START_FLOORS[0])], "Head Start I",
      "Run, başlangıç katının %s katlık MonCoin geliriyle başlar (seviye başına). Revive kendiliğinden son bitirdiğin bölgenin "
      "ilk katından başlar ve atlanan katlar coin vermez; bu Node olmadan run 0 MonCoin ile başlar. Revive'dan sonra parayı harcayıp Start Floor'a basarsın." % fmt_tr(HEAD_START_FLOORS[0]),
      "Each run starts with %s floors' MonCoin income of its start floor per level. A Revive starts on the first floor of the "
      "last region you finished and skipped floors pay nothing; without this Node a run starts with 0 MonCoin. After Revive, spend it, then press Start Floor." % fmt_en(HEAD_START_FLOORS[0]),
      grid=(-3, -1), sim_w=3),
    N("auto_upgrade", "utility", 1, 3, -2, "head_start", 1, 150, 1.0, [("auto_upgrade", 1)], "Auto-Upgrade",
      "Realm Upgrade menüsünü MonCoin oldukça en ucuzdan başlayarak otomatik alır (Auto şeridinden aç/kapa).",
      "Buys Realm Upgrades cheapest-first while MonCoin allows (switch on the Auto strip).", grid=(-4, -2), sim_w=3),
    N("auto_wave_start", "utility", 2, 4, -2, "auto_upgrade", 1, 1, 1.0, [("auto_wave_start", 1)], "Auto Floor Start",
      "Revive'dan sonra, otomatik alım harcayınca kat kendiliğinden başlar (Auto şeridinden aç/kapa).",
      "After Revive the floor starts by itself once auto-buy has spent (switch on the Auto strip).",
      grid=(-5, -2)),
    N("coin_gain_2", "utility", 2, 3, 0, "wave_density_1", 5, 1200, R_ECO, [("moncoin_pct", 0.35)], "Coin Gain II",
      "MonCoin kazanımı +%35 (seviye başına).", "MonCoin gain +35% per level."),
    N("unlock_earth", "utility", 1, 3, 1, "blast_radius_1", 1, 1, 1.0, [], "Unlock: EajiMon",
      "EajiMon sınıfını açar.", "Unlocks the EajiMon class.", currency="mc", unlocks=["class:earth"]),
    # Round 52 (17 Aralik 2026): Upgrade Cap I Head Start'a bagli degil, Head Start I ile ayni ebeveyn (Armor I)
    N("upgrade_cap_1", "utility", 1, 4, -1, "armor_1", 5, 300, 8.0, [("upgrade_cap", 20)], "Upgrade Cap I",
      "Realm Upgrade tavanı +20 (seviye başına; 20 → 40 → 60 → 80 → 100 → 120). Tavandaki satır bu Node olmadan yükselmez.", "Realm Upgrade cap +20 per level (20 → 40 → 60 → 80 → 100 → 120). A row at its cap goes no higher without it.", grid=(-3, -2), sim_w=3),
    N("node_harvester_1", "utility", 2, 4, 0, "coin_gain_2", 5, 2500, R_ECO, [("nodecoin_pct", 0.20)], "Node Harvester I",
      "NodeCoin kazanımı +%20 (seviye başına).", "NodeCoin gain +20% per level.", sim_w=1.2),
    N("earth_passive", "utility", 1, 4, 1, "unlock_earth", 1, 200, 1.0, [], "EajiMon Passive",
      "EajiMon Armor pasifini açar.", "Activates the EajiMon Armor passive.", unlocks=["passive:earth"]),
    N("head_start_2", "utility", 2, 5, -1, "head_start", 3, 4000, R_ECO, [("head_start", HEAD_START_FLOORS[1])], "Head Start II",
      "Run, başlangıç katının %s katlık MonCoin geliriyle daha başlar (seviye başına)." % fmt_tr(HEAD_START_FLOORS[1]),
      "Each run starts with %s more floors' MonCoin income of its start floor per level." % fmt_en(HEAD_START_FLOORS[1]),
      grid=(-4, -1), sim_w=1.2),
    N("swift_march", "utility", 3, 5, 0, "node_harvester_1", 1, 80000, 1.0, [("swift_march", 1)], "Swift March",
      "Kat geçişi %s sn → %s sn olur." % (fmt_tr(PARAMS["floor_transition_s"]), fmt_tr(PARAMS["swift_march_transition_s"])),
      "Floor transition %s s → %s s." % (fmt_en(PARAMS["floor_transition_s"]), fmt_en(PARAMS["swift_march_transition_s"])), sim_w=0.8),
    N("evolve_earth", "utility", 2, 5, 1, "unlock_earth", 1, 1, 1.0, [], "Evolve: QuajiMon",
      "EajiMon → QuajiMon Evolve'unu açar.", "Unlocks EajiMon → QuajiMon evolution.", currency="mc", unlocks=["evolve:earth"]),
    N("unlock_void", "utility", 2, 5, 2, "unlock_earth", 1, 1, 1.0, [], "Unlock: VajiMon",
      "VajiMon sınıfını açar.", "Unlocks the VajiMon class.", currency="mc", unlocks=["class:void"]),
    N("wave_rush", "utility", 3, 6, -1, "head_start_2", 5, 150000, R_STD, [("enemy_speed_pct", 0.12)], "Enemy Rush",
      "Düşman yürüyüş hızı +%12 (seviye başına; hızlı farm için).", "Enemy walk speed +12% per level (faster farming).", sim_w=0.3),
    N("node_harvester_2", "utility", 3, 6, 0, "swift_march", 5, 400000, R_ECO, [("nodecoin_pct", 0.35)], "Node Harvester II",
      "NodeCoin kazanımı +%35 (seviye başına).", "NodeCoin gain +35% per level.", sim_w=1.2),
    N("void_passive", "utility", 2, 6, 2, "unlock_void", 1, 15000, 1.0, [], "VajiMon Passive",
      "VajiMon Mouse Attack alanı pasifini açar.", "Activates the VajiMon Mouse Attack Area passive.", unlocks=["passive:void"]),
    N("merge_mastery", "utility", 3, 7, -1, "wave_rush", 5, 250000, R_ECO, [("evolve_cost_pct", -0.08)], "Merge Mastery",
      "Evolve'un MonCoin fiyatı -%8 (seviye başına).",
      "Evolve costs -8% MonCoin per level."),
    N("coin_gain_3", "utility", 4, 7, 0, "node_harvester_2", 5, 15000000, R_ECO, [("moncoin_pct", 0.60)], "Coin Gain III",
      "MonCoin kazanımı +%60 (seviye başına).", "MonCoin gain +60% per level."),
    N("evolve_void", "utility", 3, 7, 2, "unlock_void", 1, 1, 1.0, [], "Evolve: SinjiMon",
      "VajiMon → SinjiMon Evolve'unu açar.", "Unlocks VajiMon → SinjiMon evolution.", currency="mc", unlocks=["evolve:void"]),
    N("head_start_3", "utility", 3, 8, -1, "merge_mastery", 2, 1000000, R_ECO, [("head_start", HEAD_START_FLOORS[2])], "Head Start III",
      "Run, başlangıç katının %s katlık MonCoin geliriyle daha başlar (seviye başına)." % fmt_tr(HEAD_START_FLOORS[2]),
      "Each run starts with %s more floors' MonCoin income of its start floor per level." % fmt_en(HEAD_START_FLOORS[2]), sim_w=1.0),
    N("fusion_synergy", "utility", 4, 8, 0, "coin_gain_3", 5, 30000000, R_ECO, [("fusion_transfer", 0.05)], "Fusion Synergy",
      "Fusion'a aktarılan güç +%5 (seviye başına; %100 → %125). Act 1'de mühürlüdür.",
      "Power transferred into Fusions +5% per level (100% → 125%). Sealed during Act 1.", sealed_until_rebirth=True),
    N("upgrade_cap_2", "utility", 4, 9, -1, "upgrade_cap_1", 5, 3000000, 8.0, [("upgrade_cap", 30)], "Upgrade Cap II",
      "Realm Upgrade tavanı +30 (seviye başına; 120 → 270). Endless'ta tavan her katta +1 esner.", "Realm Upgrade cap +30 per level (120 → 270). In Endless the cap stretches +1 per floor.", grid=(-4, -3), sim_w=3),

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
      "Geçilmiş katlarda (Rekor Boss'a kadar) canavar sayısı -%6 (seviye başına; 20 → 14). Katın toplam MonCoin ve NodeCoin'i değişmez.",
      "Cleared floors (up to your Record Boss) bring 6% fewer enemies per level (20 → 14). Floor MonCoin and NodeCoin totals stay the same.", sim_w=0.9),
    N("evolve_light", "chance", 2, 4, 1, "unlock_light", 1, 1, 1.0, [], "Evolve: RadjiMon",
      "LajiMon → RadjiMon Evolve'unu açar.", "Unlocks LajiMon → RadjiMon evolution.", currency="mc", unlocks=["evolve:light"]),
    N("unlock_death", "chance", 2, 4, 2, "unlock_light", 1, 1, 1.0, [], "Unlock: DajiMon",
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
    N("evolve_death", "chance", 3, 6, 2, "unlock_death", 1, 1, 1.0, [], "Evolve: ReajiMon",
      "DajiMon → ReajiMon Evolve'unu açar.", "Unlocks DajiMon → ReajiMon evolution.", currency="mc", unlocks=["evolve:death"]),
    # Element Affinity (karar 10 Aralik 2026 (3)): Evolve Node'unun yaninda; Fusion iki elementin bonusunu carparak alir
    N("fire_affinity", "attack", 3, 0, 0, "evolve_fire", 5, 1, R_STD, [("element_dmg_pct:fire", 0.40)], "Fire Affinity",
      "Ateş elementinin hasarı +%40 (seviye başına): FajiMon, Evolved formu ve Ateş içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Fire damage +40% per level: FajiMon, its Evolved form and every Fusion with Fire. A Fusion multiplies the bonuses of both its elements.",
      grid=(5, 1)),
    N("air_affinity", "attack", 3, 0, 0, "evolve_air", 5, 1, R_STD, [("element_dmg_pct:air", 0.40)], "Air Affinity",
      "Hava elementinin hasarı +%40 (seviye başına): AajiMon, Evolved formu ve Hava içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Air damage +40% per level: AajiMon, its Evolved form and every Fusion with Air. A Fusion multiplies the bonuses of both its elements.",
      grid=(7, 2)),
    N("water_affinity", "health", 3, 0, 0, "evolve_water", 5, 1, R_STD, [("element_dmg_pct:water", 0.40)], "Water Affinity",
      "Su elementinin hasarı +%40 (seviye başına): WajiMon, Evolved formu ve Su içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Water damage +40% per level: WajiMon, its Evolved form and every Fusion with Water. A Fusion multiplies the bonuses of both its elements.",
      grid=(1, -5)),
    N("life_affinity", "health", 3, 0, 0, "evolve_life", 5, 1, R_STD, [("element_dmg_pct:life", 0.40)], "Life Affinity",
      "Yaşam elementinin hasarı +%40 (seviye başına): LiajiMon, Evolved formu ve Yaşam içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Life damage +40% per level: LiajiMon, its Evolved form and every Fusion with Life. A Fusion multiplies the bonuses of both its elements.",
      grid=(-1, -7)),
    N("earth_affinity", "utility", 3, 0, 0, "evolve_earth", 5, 1, R_STD, [("element_dmg_pct:earth", 0.40)], "Earth Affinity",
      "Toprak elementinin hasarı +%40 (seviye başına): EajiMon, Evolved formu ve Toprak içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Earth damage +40% per level: EajiMon, its Evolved form and every Fusion with Earth. A Fusion multiplies the bonuses of both its elements.",
      grid=(-6, 1)),
    N("void_affinity", "utility", 3, 0, 0, "evolve_void", 5, 1, R_STD, [("element_dmg_pct:void", 0.40)], "Void Affinity",
      "Boşluk elementinin hasarı +%40 (seviye başına): VajiMon, Evolved formu ve Boşluk içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Void damage +40% per level: VajiMon, its Evolved form and every Fusion with Void. A Fusion multiplies the bonuses of both its elements.",
      grid=(-8, 2)),
    N("light_affinity", "chance", 3, 0, 0, "evolve_light", 5, 1, R_STD, [("element_dmg_pct:light", 0.40)], "Light Affinity",
      "Işık elementinin hasarı +%40 (seviye başına): LajiMon, Evolved formu ve Işık içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Light damage +40% per level: LajiMon, its Evolved form and every Fusion with Light. A Fusion multiplies the bonuses of both its elements.",
      grid=(1, 5)),
    N("death_affinity", "chance", 3, 0, 0, "evolve_death", 5, 1, R_STD, [("element_dmg_pct:death", 0.40)], "Death Affinity",
      "Ölüm elementinin hasarı +%40 (seviye başına): DajiMon, Evolved formu ve Ölüm içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır.",
      "Death damage +40% per level: DajiMon, its Evolved form and every Fusion with Death. A Fusion multiplies the bonuses of both its elements.",
      grid=(2, 7)),
    N("double_card", "chance", 4, 7, -1, "card_luck_2", 1, 80000000, 1.0, [("double_card", 1)], "Double Card",
      "Boss kesince %20 şansla aynı tekliften 2. bir kart seçme hakkı.", "20% chance to pick a 2nd card from the same offer after a boss.", sim_w=0.8),

    # Evolved Start (Round 47 B, karar 17 Aralik 2026): sinifin Evolve Node'undan (elementlerde Affinity'den) sonra, gec ve
    # pahali; her run o sinifin MajiMon'u Evolved baslar (sim.start_army, Godot RunManager.start_army)
    N("evo_start_naji", "naji", 4, 0, 0, "novaji_evolve", 1, 1, 1.0, [], "Evolved Start: NovajiMon",
      "Her run NajiMon, Evolved formu NovajiMon olarak başlar.",
      "Every run starts with NajiMon already evolved into NovajiMon.", grid=(4, -3), sim_w=1.5),
    N("evo_start_water", "health", 4, 0, 0, "water_affinity", 1, 1, 1.0, [], "Evolved Start: TsujiMon",
      "Her run WajiMon, Evolved formu TsujiMon olarak başlar.",
      "Every run starts with WajiMon already evolved into TsujiMon.", grid=(1, -6), sim_w=1.5),
    N("evo_start_life", "health", 4, 0, 0, "life_affinity", 1, 1, 1.0, [], "Evolved Start: VerjiMon",
      "Her run LiajiMon, Evolved formu VerjiMon olarak başlar.",
      "Every run starts with LiajiMon already evolved into VerjiMon.", grid=(-1, -8), sim_w=1.5),
    N("evo_start_fire", "attack", 4, 0, 0, "fire_affinity", 1, 1, 1.0, [], "Evolved Start: InfajiMon",
      "Her run FajiMon, Evolved formu InfajiMon olarak başlar.",
      "Every run starts with FajiMon already evolved into InfajiMon.", grid=(6, 1), sim_w=1.5),
    N("evo_start_air", "attack", 4, 0, 0, "air_affinity", 1, 1, 1.0, [], "Evolved Start: HurjiMon",
      "Her run AajiMon, Evolved formu HurjiMon olarak başlar.",
      "Every run starts with AajiMon already evolved into HurjiMon.", grid=(8, 2), sim_w=1.5),
    N("evo_start_earth", "utility", 4, 0, 0, "earth_affinity", 1, 1, 1.0, [], "Evolved Start: QuajiMon",
      "Her run EajiMon, Evolved formu QuajiMon olarak başlar.",
      "Every run starts with EajiMon already evolved into QuajiMon.", grid=(-7, 1), sim_w=1.5),
    N("evo_start_void", "utility", 4, 0, 0, "void_affinity", 1, 1, 1.0, [], "Evolved Start: SinjiMon",
      "Her run VajiMon, Evolved formu SinjiMon olarak başlar.",
      "Every run starts with VajiMon already evolved into SinjiMon.", grid=(-9, 2), sim_w=1.5),
    N("evo_start_light", "chance", 4, 0, 0, "light_affinity", 1, 1, 1.0, [], "Evolved Start: RadjiMon",
      "Her run LajiMon, Evolved formu RadjiMon olarak başlar.",
      "Every run starts with LajiMon already evolved into RadjiMon.", grid=(1, 6), sim_w=1.5),
    N("evo_start_death", "chance", 4, 0, 0, "death_affinity", 1, 1, 1.0, [], "Evolved Start: ReajiMon",
      "Her run DajiMon, Evolved formu ReajiMon olarak başlar.",
      "Every run starts with DajiMon already evolved into ReajiMon.", grid=(2, 8), sim_w=1.5),

    # ---------------- PACT (Guney-Dogu diyagonali; Denge v4 adim 6): sinif baglari + odunlesimli, birbirini dislayan yollar ----
    N("kinship", "pact", 1, 1, 0, "awakening", 5, 100, R_STD, [("majimon_dmg_pct", 0.02)], "Kinship",
      "Sahnedeki her FARKLI Majimon sınıfı için Majimon hasarı +%2 (seviye başına).",
      "Majimon damage +2% per level for every different Majimon class on the field.", per_class=True, grid=(1, 1), sim_w=1.2),
    N("bond_radiant", "pact", 2, 2, 0, "kinship", 3, 1000, R_STD, [("class_dmg_pct:fire", 0.20), ("class_dmg_pct:light", 0.20)],
      "Radiant Bond", "FajiMon ve LajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına).",
      "While the FajiMon and LajiMon classes are both on the field, both deal +20% damage per level.",
      needs=["fire", "light"], grid=(2, 2)),
    N("glass_cannon", "pact", 2, 2, 1, "bond_radiant", 1, 5000, 1.0, [("dmg_all_pct", 0.35), ("hero_hp_pct", -0.30)],
      "Glass Cannon", "Tüm hasar +%35, Max HP −%30. Iron Hide ile birlikte alınamaz.",
      "All damage +35%, Max HP -30%. Cannot be taken with Iron Hide.", excludes=["iron_hide"], grid=(3, 2), sim_w=0.5),
    N("iron_hide", "pact", 2, 2, -1, "bond_radiant", 1, 5000, 1.0, [("hero_hp_pct", 0.50), ("dmg_all_pct", -0.15)],
      "Iron Hide", "Max HP +%50, tüm hasar −%15. Glass Cannon ile birlikte alınamaz.",
      "Max HP +50%, all damage -15%. Cannot be taken with Glass Cannon.", excludes=["glass_cannon"], grid=(2, 3), sim_w=0.4),
    N("bond_wraith", "pact", 3, 3, 0, "bond_radiant", 3, 100000, R_STD, [("class_dmg_pct:death", 0.20), ("class_dmg_pct:air", 0.20)],
      "Wraith Bond", "DajiMon ve AajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına).",
      "While the DajiMon and AajiMon classes are both on the field, both deal +20% damage per level.",
      needs=["death", "air"], grid=(3, 3)),
    N("spellblade", "pact", 3, 3, 1, "bond_wraith", 1, 500000, 1.0, [("mouse_dmg_pct", 1.00), ("majimon_dmg_pct", -0.25)],
      "Spellblade", "Mouse hasarı +%100, Majimon hasarı −%25. Beastmaster ile birlikte alınamaz.",
      "Mouse damage +100%, Majimon damage -25%. Cannot be taken with Beastmaster.", excludes=["beastmaster"], grid=(4, 3), sim_w=0.3),
    N("beastmaster", "pact", 3, 3, -1, "bond_wraith", 1, 500000, 1.0, [("majimon_dmg_pct", 0.30), ("mouse_dmg_pct", -0.50)],
      "Beastmaster", "Majimon hasarı +%30, Mouse hasarı −%50. Spellblade ile birlikte alınamaz.",
      "Majimon damage +30%, Mouse damage -50%. Cannot be taken with Spellblade.", excludes=["spellblade"], grid=(3, 4), sim_w=0.6),
    N("bond_mire", "pact", 4, 4, 0, "bond_wraith", 3, 10000000, R_STD, [("class_dmg_pct:water", 0.20), ("class_dmg_pct:earth", 0.20)],
      "Mire Bond", "WajiMon ve EajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına).",
      "While the WajiMon and EajiMon classes are both on the field, both deal +20% damage per level.",
      needs=["water", "earth"], grid=(4, 4)),
    N("marathoner", "pact", 4, 4, 1, "bond_mire", 1, 50000000, 1.0, [("stamina_pct", 0.30), ("moncoin_pct", -0.15)],
      "Marathoner", "Max Stamina +%30, MonCoin kazancı −%15. Plunderer ile birlikte alınamaz.",
      "Max Stamina +30%, MonCoin gain -15%. Cannot be taken with Plunderer.", excludes=["plunderer"], grid=(5, 4), sim_w=0.5),
    N("plunderer", "pact", 4, 4, -1, "bond_mire", 1, 50000000, 1.0, [("moncoin_pct", 0.30), ("stamina_pct", -0.15)],
      "Plunderer", "MonCoin kazancı +%30, Max Stamina −%15. Marathoner ile birlikte alınamaz.",
      "MonCoin gain +30%, Max Stamina -15%. Cannot be taken with Marathoner.", excludes=["marathoner"], grid=(4, 5), sim_w=0.4),
    N("bond_cycle", "pact", 5, 5, 0, "bond_mire", 3, 1000000000, R_STD, [("class_dmg_pct:void", 0.20), ("class_dmg_pct:life", 0.20)],
      "Cycle Bond", "VajiMon ve LiajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına).",
      "While the VajiMon and LiajiMon classes are both on the field, both deal +20% damage per level.",
      needs=["void", "life"], grid=(5, 5)),

    # ---------------- ECHO (Guney-Bati diyagonali; Denge v4 adim 6): her Rebirth yeni bir Node acar ----------------
    N("echo_might", "echo", 1, 1, 0, "awakening", 5, 1000000, R_STD, [("dmg_all_pct", 0.08)], "Echo of Might",
      "Tüm hasar +%8 (seviye başına). 1. Rebirth'te açılır.", "All damage +8% per level. Opens with Rebirth 1.",
      req_rebirth=1, grid=(-1, 1)),
    N("echo_vigor", "echo", 2, 2, 0, "echo_might", 5, 1000000, R_STD, [("hero_hp_pct", 0.10)], "Echo of Vigor",
      "Max HP +%10 (seviye başına). 2. Rebirth'te açılır.", "Max HP +10% per level. Opens with Rebirth 2.",
      req_rebirth=2, grid=(-2, 2)),
    N("echo_fortune", "echo", 3, 3, 0, "echo_vigor", 5, 1000000, R_STD, [("moncoin_pct", 0.08)], "Echo of Fortune",
      "MonCoin kazancı +%8 (seviye başına). 3. Rebirth'te açılır.", "MonCoin gain +8% per level. Opens with Rebirth 3.",
      req_rebirth=3, grid=(-3, 3)),
    N("echo_tempo", "echo", 4, 4, 0, "echo_fortune", 5, 1000000, R_STD, [("speed_all_pct", 0.03)], "Echo of Tempo",
      "Tüm saldırı hızı +%3 (seviye başına). 4. Rebirth'te açılır.", "All attack speed +3% per level. Opens with Rebirth 4.",
      req_rebirth=4, grid=(-4, 4)),
    N("echo_endurance", "echo", 5, 5, 0, "echo_tempo", 5, 1000000, R_STD, [("stamina_pct", 0.06)], "Echo of Endurance",
      "Max Stamina +%6 (seviye başına). 6. Rebirth'te açılır.", "Max Stamina +6% per level. Opens with Rebirth 6.",
      req_rebirth=6, grid=(-5, 5)),
    N("echo_legacy", "echo", 6, 6, 0, "echo_endurance", 5, 1000000, R_STD, [("nodecoin_pct", 0.08)], "Echo of Legacy",
      "NodeCoin kazancı +%8 (seviye başına). 8. Rebirth'te açılır.", "NodeCoin gain +8% per level. Opens with Rebirth 8.",
      req_rebirth=8, grid=(-6, 6)),
]
# Seviye sayisi cesitliligi (kullanici karari 12 Aralik 2026 (2)): "Bazi node'lar 5 seviye bazisi 1 bazisi 2-3 yada 4
# olmali ki oyuncu surekli 5 seviye aliyor ve basit bir node agaci gibi hissetmesin." Node'un TOPLAM etkisi korunur
# (seviye basina deger x eski / yeni seviye); aciklamadaki seviye basina sayi birlikte degisir.
#   id: (yeni seviye sayisi, seviye basina yeni degerler (efekt sirasiyla), [(TR eski, TR yeni)], [(EN eski, EN yeni)])
RELEVEL = {
    "naji_mastery_2": (4, (0.5, 0.1), [("+%40", "+%50"), ("+%8", "+%10")], [("+40%", "+50%"), ("+8%", "+10%")]),
    "endurance_2": (4, (45,), [("+36", "+45")], [("+36", "+45")]),
    "endurance_3": (4, (0.5,), [("+%40", "+%50")], [("+40%", "+50%")]),   # 12 Aralik 2026 (4): +%100 -> +%50 (tek Node oyunu kirmasin)
    "endurance_4": (4, (0.5,), [("+%40", "+%50")], [("+40%", "+50%")]),
    "endurance_5": (2, (1.0,), [("+%40", "+%100")], [("+40%", "+100%")]),
    "endurance_7": (4, (0.5,), [("+%40", "+%50")], [("+40%", "+50%")]),
    "endurance_8": (2, (1.0,), [("+%40", "+%100")], [("+40%", "+100%")]),
    "endurance_10": (4, (0.5,), [("+%40", "+%50")], [("+40%", "+50%")]),
    "steady_pace": (4, (-0.10,), [("-%8", "-%10")], [("-8%", "-10%")]),   # rapor onerisi 4: seviye basina -%5 -> -%10
    "regen_1": (4, (0.005,), [("%0.4'ü", "%0.5'i")], [("0.4%", "0.5%")]),
    "recruit_1": (3, (-0.05,), [("-%3", "-%5")], [("-3%", "-5%")]),
    "recruit_2": (2, (-0.10,), [("-%4", "-%10")], [("-4%", "-10%")]),
    "vitality_3": (2, (1.25,), [("+%50", "+%125")], [("+50%", "+125%")]),
    "vitality_4": (4, (1.0,), [("+%80", "+%100")], [("+80%", "+100%")]),
    "swift_strike_1": (2, (0.25,), [("+%10", "+%25")], [("+10%", "+25%")]),
    "sharp_click_2": (4, (0.5,), [("+%40", "+%50")], [("+40%", "+50%")]),
    "majimon_might_2": (3, (0.75,), [("+%45", "+%75")], [("+45%", "+75%")]),
    "swift_strike_2": (3, (0.25,), [("+%15", "+%25")], [("+15%", "+25%")]),
    "majimon_might_3": (3, (1.25,), [("+%75", "+%125")], [("+75%", "+125%")]),
    "skill_haste_2": (3, (0.10,), [("-%6", "-%10")], [("-6%", "-10%")]),
    "coin_gain_1": (4, (0.25,), [("+%20", "+%25")], [("+20%", "+25%")]),
    "armor_1": (3, (0.05,), [("+3 puan", "+5 puan")], [("+3 points", "+5 points")]),
    "blast_radius_1": (3, (0.25,), [("+%15", "+%25")], [("+15%", "+25%")]),
    "node_harvester_1": (4, (0.25,), [("+%20", "+%25")], [("+20%", "+25%")]),
    "wave_rush": (3, (0.20,), [("+%12", "+%20")], [("+12%", "+20%")]),
    "coin_gain_3": (3, (1.0,), [("+%60", "+%100")], [("+60%", "+100%")]),
    "crit_chance_1": (2, (0.05,), [("+%2", "+%5")], [("+2%", "+5%")]),
    "crit_power_1": (3, (0.25,), [("+0.15x", "+0.25x")], [("+0.15x", "+0.25x")]),
    "crit_chance_2": (3, (0.05,), [("+%3", "+%5")], [("+3%", "+5%")]),
    "trail_memory": (3, (0.10,), [("-%6", "-%10")], [("6%", "10%")]),
    "crit_power_3": (3, (1.25,), [("+0.75x", "+1.25x")], [("+0.75x", "+1.25x")]),
}


def apply_relevel():
    """RELEVEL tablosunu uygular: seviye sayisi, seviye basina deger ve aciklama; toplam etki (seviye x deger) korunur."""
    for nid, (m, vals, tr_sub, en_sub) in RELEVEL.items():
        n = next(x for x in NODES if x["id"] == nid)
        old_m = n["max_lv"]
        assert len(vals) == len(n["effects"]), nid
        for (stat, v0), v1 in zip(n["effects"], vals):
            assert abs(v0 * old_m - v1 * m) <= 1e-9 * max(1.0, abs(v0 * old_m)), (nid, stat, v0, v1)
        n["effects"] = [(stat, v1) for (stat, _), v1 in zip(n["effects"], vals)]
        n["max_lv"] = m
        for key, subs in (("desc_tr", tr_sub), ("desc_en", en_sub)):
            for a, b in subs:
                assert n[key].count(a) == 1, (nid, key, a)
                n[key] = n[key].replace(a, b)


apply_relevel()
NODE_BY_ID = {n["id"]: n for n in NODES}

# Node simgeleri (GDD 13, karar 10 Aralik 2026): simge Node'un DALINA gore degil VERDIGI OZELLIGE gore secilir.
# Anahtar = tools/art_raw/icons/<anahtar>.png (PixelLab, tools/art_icons.json) -> game/art/icons/<anahtar>.png.
# "majimon:<sinif>" / "majimon_evo:<sinif>" o formun kendi sprite'idir (Unlock ve Evolve Node'lari).
NODE_ICON_BY_STAT = {
    "stamina_add": "stamina", "stamina_pct": "stamina", "stamina_drain_pct": "pace",
    "hero_hp_add": "heart", "hero_hp_pct": "heart_b", "regen_pct": "regen", "regen_mult_pct": "regen_b",
    "power_cost_pct": "recruit", "second_wind": "second_wind",
    "mouse_dmg_add": "mouse_dmg", "mouse_dmg_pct": "mouse_dmg_b", "auto_strike": "auto_strike", "speed_all_pct": "speed",
    "majimon_dmg_pct": "majimon_dmg", "backline_focus": "backline", "skill_haste": "skill_haste", "dmg_all_pct": "might",
    "moncoin_pct": "coin", "armor_pts": "armor", "wave_density": "wave_density", "mouse_area_pct": "blast_radius",
    "auto_upgrade": "auto_upgrade", "head_start": "ware_coin_purse", "auto_wave_start": "blitz", "upgrade_cap": "upgrade_cap", "nodecoin_pct": "nodecoin",
    "swift_march": "continuous", "enemy_speed_pct": "wave_rush_b", "evolve_cost_pct": "merge_b", "fusion_transfer": "fusion",
    "crit_chance_add": "crit_chance", "crit_damage_add": "crit_damage", "card_luck_1": "card_luck", "card_luck_2": "card_luck_b",
    "lucky_drop": "lucky_drop", "card_rerolls": "reroll_b", "auto_pick_cards": "auto_pick", "trail_thin": "trail",
    "card_choices": "card_choice", "double_card": "double_card", "class_dmg_pct:naji": "naji_mastery",
}
NODE_ICON_BY_ID = {   # ozel simgeler: takaslar, baglar ve ayni ozelligin ust basamaklari
    "awakening": "awakening", "naji_mastery_2": "naji_mastery_b", "deep_breath": "pace_b",
    "swift_strike_2": "speed_b", "majimon_might_2": "majimon_dmg_b", "skill_haste_2": "skill_haste_b",
    "coin_gain_2": "coin_b", "upgrade_cap_2": "upgrade_cap_b", "node_harvester_2": "nodecoin_b",
    "crit_chance_2": "crit_chance_b",
    "kinship": "kinship_b", "bond_radiant": "bond_radiant_b", "bond_wraith": "bond_wraith_b", "bond_mire": "bond_mire",
    "bond_cycle": "bond_cycle_b", "glass_cannon": "glass_cannon", "iron_hide": "iron_hide", "spellblade": "spellblade_b",
    "beastmaster": "beastmaster", "marathoner": "marathoner", "plunderer": "plunderer_b",
    "echo_endurance": "stamina_b", "echo_fortune": "lucky_drop_b",
}


def node_icon(n):
    """Node'un simge anahtari: ozel kayit -> sinif Node'lari (Unlock = temel sprite, Evolve = Evolved sprite,
    Passive = element amblemi) -> ilk etkinin stat'i."""
    i = n["id"]
    if i in NODE_ICON_BY_ID:
        return NODE_ICON_BY_ID[i]
    if i == "novaji_evolve":
        return "majimon_evo:naji"
    if i.startswith("unlock_"):
        return "majimon:" + i[7:]
    if i.startswith("evolve_"):
        return "majimon_evo:" + i[7:]
    if i.startswith("evo_start_"):
        return "majimon_evo:" + i[10:]
    if i.endswith("_passive"):
        return "elem_" + i[:-8]
    if i.endswith("_affinity"):
        return "elem_" + i[:-9] + "_b"   # the second PixelLab emblem of the element (the Passive has the first)
    return NODE_ICON_BY_STAT[n["effects"][0][0]]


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
    # Denge v4 adim 6: Pact (sinif baglari, odunlesimli yollar) ve Echo (Rebirth dali; tf = gercek kat + 6.64 x Rebirth)
    "kinship": 28, "bond_radiant": 42, "glass_cannon": 50, "iron_hide": 50, "bond_wraith": 58, "spellblade": 64, "beastmaster": 64,
    "bond_mire": 74, "marathoner": 80, "plunderer": 80, "bond_cycle": 90,
    "echo_might": 70, "echo_vigor": 80, "echo_fortune": 90, "echo_tempo": 100, "echo_endurance": 115, "echo_legacy": 130,
    "naji_mastery_1": 3, "naji_mastery_2": 60,
    "evo_start_naji": 50, "evo_start_fire": 70, "evo_start_light": 74, "evo_start_water": 78, "evo_start_earth": 82,
    "evo_start_air": 95, "evo_start_life": 100, "evo_start_void": 104, "evo_start_death": 108,
    "vitality_1": 2, "regen_1": 8, "recruit_1": 8, "water_passive": 22, "regen_2": 40, "vitality_2": 30,
    "life_passive": 55, "recruit_2": 50, "vitality_3": 75, "second_wind": 92, "vitality_4": 125, "recruit_3": 140,
    "endurance_1": 1, "endurance_2": 3, "endurance_3": 11, "endurance_4": 21, "endurance_5": 31, "endurance_6": 41,
    "endurance_7": 51, "endurance_8": 61, "endurance_9": 71, "endurance_10": 81, "endurance_11": 91,
    "steady_pace": 26, "deep_breath": 56,
    "sharp_click_1": 1, "auto_strike": 6, "swift_strike_1": 7, "sharp_click_2": 30, "majimon_might_1": 20,
    "fire_passive": 12, "backline_focus": 45, "majimon_might_2": 58, "air_passive": 48, "swift_strike_2": 70,
    "skill_haste_1": 80, "majimon_might_3": 115, "skill_haste_2": 150,
    "coin_gain_1": 3, "armor_1": 5, "wave_density_1": 9, "blast_radius_1": 6, "auto_upgrade": 14, "coin_gain_2": 28,
    "head_start": 10, "auto_wave_start": 32,
    "upgrade_cap_1": 15, "node_harvester_1": 35, "earth_passive": 26, "head_start_2": 48, "swift_march": 50,
    "wave_rush": 62, "node_harvester_2": 70, "void_passive": 58, "merge_mastery": 78, "coin_gain_3": 110,
    "head_start_3": 85, "fusion_synergy": 130, "upgrade_cap_2": 105,
    "crit_chance_1": 4, "crit_power_1": 10, "card_luck_1": 16, "auto_pick_cards": 24, "lucky_drop_1": 32, "card_reroll": 38,
    "light_passive": 18, "crit_chance_2": 64, "trail_memory": 40, "crit_power_2": 72, "card_choice": 85,
    "death_passive": 62, "crit_power_3": 120, "card_luck_2": 95, "double_card": 160,
    "fire_affinity": 30, "air_affinity": 55, "water_affinity": 38, "life_affinity": 60, "earth_affinity": 42, "void_affinity": 64, "light_affinity": 34, "death_affinity": 68,
}


# Yeni Node'larin (Denge v4 adim 6) seviye hedef katlari: content_levels.json'da (calibrate.py) kaydi olmayan Node'lar icin.
NODE_LEVEL_TF = {
    "kinship": [28, 34, 40, 46, 52], "bond_radiant": [42, 47, 52], "bond_wraith": [58, 63, 68], "bond_mire": [74, 79, 84],
    "bond_cycle": [90, 94, 98],
    "head_start": [10, 17, 26, 38, 52], "head_start_2": [48, 56, 64], "head_start_3": [85, 100],
    "fire_affinity": [30, 45, 62, 82, 105],
    "air_affinity": [55, 70, 87, 107, 130],
    "water_affinity": [38, 53, 70, 90, 113],
    "life_affinity": [60, 75, 92, 112, 135],
    "earth_affinity": [42, 57, 74, 94, 117],
    "void_affinity": [64, 79, 96, 116, 139],
    "light_affinity": [34, 49, 66, 86, 109],
    "death_affinity": [68, 83, 100, 120, 143],

    "echo_might": [70, 76, 82, 88, 94], "echo_vigor": [80, 86, 92, 98, 104], "echo_fortune": [90, 96, 102, 108, 114],
    "echo_tempo": [100, 106, 112, 118, 124], "echo_endurance": [115, 121, 127, 133, 139], "echo_legacy": [130, 136, 142, 148, 154],
}


# Rapor onerisi 3 (karar 12 Aralik 2026 (3)): 2. kademe duvarlari x10-20 (onceden x100+) — bu Node'larin seviye hedef katlari
# content_levels.json'in onune gecer (Sharp Click II ~50K, Vitality II ~40K, Regeneration II ~80K, NajiMon Mastery II ~150K).
NODE_LEVEL_TF_FIX = {
    "sharp_click_2": [38, 40, 42, 45], "vitality_2": [37, 39, 41, 43, 46], "regen_2": [40, 42, 44, 46, 48],
    "naji_mastery_2": [42.5, 46, 50, 54],
    # karar 13 Aralik 2026 (6) (MC Round 3): Upgrade Cap I'in 3. seviyesi F40'ta gerekir (Mouse / Vitality / Power tavanda kaliyordu)
    # MC Round 23: L1 -> L2 x27 (2.1K -> 57K) tam tavana takilinan yerde (F21); 2. / 3. / 4. seviye F26 / F31 / F37 (~x3.5 adim)
    # Round 56 D (28 Aralik 2026): 5 seviye x +20 (tavan 120); son seviye F64 (F30'dan F100'e hicbir satir tavanda beklemesin)
    "upgrade_cap_1": [16, 25, 31, 37, 64],
    # Round 56 D: ust Node'u Upgrade Cap I, 5 seviye x +30 (tavan 270)
    "upgrade_cap_2": [88, 100, 112, 125, 140],
    # karar 13 Aralik 2026 (7) (MC Round 4): Head Start I 7.4K -> 180K (x24) sicramasi; 4. / 5. seviye ayni cepheye (F34 / F42)
    "head_start": [10, 17, 26, 34, 42],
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
    # Denge v4 son ayar: tf 10'un ustundeki fiyatlar gerilir (ilk Node'lar 1-2 NC kalir; ileri Node'lar pahalanir)
    return c + PARAMS["node_cost_scale"] + PARAMS["node_cost_stretch"] * max(0.0, tf - 10.0) / 90.0 \
        + PARAMS["node_cost_lift"] * min(1.0, max(0.0, tf - 10.0) / PARAMS["node_cost_lift_span"])


def node_cost_from_tf(tf):
    return round_price(10 ** node_cost_log10(tf))


# Round 56 D (28 Aralik 2026): hedef kat yerine dogrudan fiyat verilen Node'lar (merdiven kurali islemez: tek seviye)
NODE_COST_FIX = {"novaji_evolve": [20000]}

# Round 56 D: ALIM SIRASINA GORE FIYAT. Bir element sinifinin Node'lari, o sinifin kacinci acildigina (yuva, 0..7) gore
# fiyatlanir: oyuncu hangi sinifi once secerse onun Node'lari ucuz, sonraki her sinif daha pahalidir.
#   unlock    : 1 MutateCoin + SLOT_UNLOCK_NC[yuva] NodeCoin
#   passive   : SLOT_PASSIVE_TF[yuva] hedef katinin fiyati
#   affinity  : seviye n = yuvanin Passive hedef kati + SLOT_AFFINITY_ADD[n-1]
#   evo_start : SLOT_EVO_START_TF[yuva] (NovajiMon'un Evolved Start'i yuva disi, kendi fiyatinda)
SLOT_UNLOCK_NC = [0, 2000, 13000, 80000, 500000, 3000000, 20000000, 120000000]
SLOT_PASSIVE_TF = [22, 36, 48, 58, 68, 78, 90, 105]
SLOT_AFFINITY_ADD = [6, 16, 28, 42, 60]
SLOT_EVO_START_TF = [70, 78, 86, 94, 104, 112, 120, 130]
# Eski kayitlarin yuva sirasi (alim sirasi kaydedilmemis profil): siniflar agactaki sirayla sayilir
SLOT_TREE_ORDER = ["water", "life", "fire", "air", "earth", "void", "light", "death"]


# Kayit gocu (save_version 1 -> 2): Round 56 D'de fiyati / seviye sayisi degisen Node'larin ESKI fiyatlari. Eski kayitta
# alinmis seviyeler yeniden ucretlendirilmez; respec tam olarak odenmis olan bu tutari geri verir.
LEGACY_NODE_COSTS = {
    "novaji_evolve": ("mc", [1]),
    "upgrade_cap_1": ("nc", [930, 4500, 18000, 72000]),
    "upgrade_cap_2": ("nc", [5400000000, 73000000000, 3400000000000]),
    "water_passive": ("nc", [310000000000]), "life_passive": ("nc", [640000000000]), "fire_passive": ("nc", [190000000000]),
    "air_passive": ("nc", [510000000000]), "earth_passive": ("nc", [400000000000]), "void_passive": ("nc", [820000000000]),
    "light_passive": ("nc", [250000000000]), "death_passive": ("nc", [1000000000000]),
    "fire_affinity": ("nc", [16000, 920000, 48000000, 5400000000, 510000000000]),
    "air_affinity": ("nc", [9400000, 210000000, 14000000000, 820000000000, 200000000000000]),
    "water_affinity": ("nc", [180000, 5700000, 210000000, 24000000000, 3400000000000]),
    "life_affinity": ("nc", [33000000, 890000000, 35000000000, 2700000000000, 660000000000000]),
    "earth_affinity": ("nc", [490000, 16000000, 670000000, 50000000000, 9000000000000]),
    "void_affinity": ("nc", [69000000, 2800000000, 73000000000, 7100000000000, 1700000000000000]),
    "light_affinity": ("nc", [54000, 2200000, 100000000, 11000000000, 1300000000000]),
    "death_affinity": ("nc", [150000000, 6500000000, 150000000000, 18000000000000, 4500000000000000]),
    "evo_start_water": ("nc", [2100000000]), "evo_start_life": ("nc", [150000000000]), "evo_start_fire": ("nc", [210000000]),
    "evo_start_air": ("nc", [61000000000]), "evo_start_earth": ("nc", [5400000000]), "evo_start_void": ("nc", [400000000000]),
    "evo_start_light": ("nc", [670000000]), "evo_start_death": ("nc", [1000000000000]),
}
# Eski seviye -> yeni seviye (etki dusmesin): Upgrade Cap II 3 x +50 idi, simdi 5 x +30
LEGACY_NODE_LEVELS = {"upgrade_cap_2": [2, 4, 5]}


def node_slot(n):
    """Node bir element sinifinin yuva fiyatli Node'u ise (tur, sinif), degilse None."""
    i = n["id"]
    for kind, pre, suf in (("unlock", "unlock_", ""), ("passive", "", "_passive"), ("affinity", "", "_affinity"),
                           ("evo_start", "evo_start_", "")):
        if i.startswith(pre) and i.endswith(suf) and i[len(pre):len(i) - len(suf)] in ELEMENTS:
            return (kind, i[len(pre):len(i) - len(suf)])
    return None


def apply_slots():
    """Yuva fiyat tablolarini PARAMS'a yazar; yuva Node'larinin statik `costs` alani ILK yuvanin fiyatidir (belgeler icin),
    gercek fiyat sim.node_level_cost / Profile.node_next_cost ile alim sirasindan gelir."""
    aff = [[node_cost_from_tf(b + d) for d in SLOT_AFFINITY_ADD] for b in SLOT_PASSIVE_TF]
    for row in aff:   # seviye merdiveni kurali tabloda da gecerli olmali
        for a, b in zip(row, row[1:]):
            assert b >= round_price(a * ladder_ratio(row[0])), row
    PARAMS["slot_unlock_nc"] = list(SLOT_UNLOCK_NC)
    PARAMS["slot_tree_order"] = list(SLOT_TREE_ORDER)
    PARAMS["legacy_node_costs"] = {k: {"cur": c, "costs": list(v)} for k, (c, v) in LEGACY_NODE_COSTS.items()}
    PARAMS["legacy_node_levels"] = {k: list(v) for k, v in LEGACY_NODE_LEVELS.items()}
    PARAMS["slot_passive_nc"] = [node_cost_from_tf(t) for t in SLOT_PASSIVE_TF]
    PARAMS["slot_affinity_nc"] = aff
    PARAMS["slot_evo_start_nc"] = [node_cost_from_tf(t) for t in SLOT_EVO_START_TF]
    for n in NODES:
        n["slot"] = node_slot(n)
        if n["slot"] is None or n["slot"][0] == "unlock":
            continue
        kind = n["slot"][0]
        n["costs"] = list(aff[0]) if kind == "affinity" else [PARAMS["slot_%s_nc" % kind][0]]
        n["level_tf"] = ([SLOT_PASSIVE_TF[0] + d for d in SLOT_AFFINITY_ADD] if kind == "affinity"
                         else [(SLOT_PASSIVE_TF if kind == "passive" else SLOT_EVO_START_TF)[0]])
        n["cost"] = n["costs"][0]
        n["tf"] = n["level_tf"][0]


def apply_node_tf():
    for n in NODES:
        if n["id"] in NODE_COST_FIX:
            n["tf"] = None
        elif n["currency"] == "nc" and n["id"] in NODE_TF:
            n["tf"] = NODE_TF[n["id"]]
            n["cost"] = node_cost_from_tf(n["tf"])
        else:
            n["tf"] = 1 if n["id"] == "awakening" else None


def apply_level_costs():
    """content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin ham fiyati (her biri AYRI
    yuvarlanir). Seviye merdiveni ve basamak kurali apply_ladders'ta uygulanir."""
    import json, os
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "content_levels.json")
    lv = json.load(open(path)) if os.path.exists(path) else {}
    for n in NODES:
        if n["currency"] != "nc" or n["id"] in NODE_COST_FIX:
            n["costs"] = list(NODE_COST_FIX.get(n["id"], [1] * n["max_lv"]))
            n["level_tf"] = [None] * n["max_lv"]
            n["cost"] = n["costs"][0]
            continue
        tfs = list(NODE_LEVEL_TF_FIX.get(n["id"]) or lv.get(n["id"], NODE_LEVEL_TF.get(n["id"], [])))
        if len(tfs) > n["max_lv"]:   # seviye sayisi azaldi (RELEVEL): eski hedef katlardan esit aralikla ornek (ilk ve son kalir)
            k = len(tfs) - 1
            tfs = [tfs[round(i * k / (n["max_lv"] - 1))] for i in range(n["max_lv"])] if n["max_lv"] > 1 else tfs[:1]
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
            costs.append(c)   # seviye merdiveni ve basamak kurali sonra (apply_ladders)
        n["costs"] = costs
        n["level_tf"] = tfs
        n["cost"] = costs[0]


def node_chain_child(n):
    """Ayni ailenin bir ust basamagi (endurance_1 -> endurance_2), yalnizca dogrudan cocugu ise; yoksa None."""
    import re
    m = re.match(r"(.+)_(\d+)$", n["id"])
    if not m:
        return None
    c = NODE_BY_ID_EARLY.get("%s_%d" % (m.group(1), int(m.group(2)) + 1))
    return c if c and c["parent"] == n["id"] and c["currency"] == "nc" and n["currency"] == "nc" else None


def chain_parent(n):
    """Basamak zincirinde bu Node'un alt basamagi (endurance_2 -> endurance_1), yoksa None."""
    p = NODE_BY_ID_EARLY.get(n["parent"]) if n["parent"] else None
    return p if p is not None and node_chain_child(p) is n else None


def ladder_ratio(c1):
    """Seviye merdiveni orani (kullanici karari 12 Aralik 2026 (2)): L1 fiyati 1 NC iken node_ladder_ratio, L1'in her 10
    katinda node_ladder_drop eksik, en az node_ladder_min."""
    import math
    P = PARAMS
    return max(P["node_ladder_min"], P["node_ladder_ratio"] - P["node_ladder_drop"] * math.log10(c1))


def apply_ladders():
    """Seviye merdiveni ve basamak kurali (kullanici kararlari 10 Aralik 2026 (2) ve 12 Aralik 2026 (2)).
    1) Basamak kurali: zincirin ust basamaginin ilk seviyesi (Endurance II L1) alt basamagin son iki seviyesinin arasindadir;
       ham fiyat alt basamagin sondan bir onceki seviyesini gecmiyorsa ya da son seviyesini bir merdiven adimindan az
       asiyorsa ikisinin geometrik ortasina cekilir.
       Boylece alt basamak neredeyse dolmadan ust basamaga para yetmez; kilit yoktur.
    2) Merdiven: her seviye oncekinin en az ladder_ratio(L1) kati ve en az +1; ham fiyat daha yuksekse o kalir.
    NODES sirasiyla islenir: alt basamak her zaman ust basamaktan once gelir."""
    import math
    seen = set()
    for n in NODES:
        seen.add(n["id"])
        if n["currency"] != "nc" or n["id"] == "awakening":
            continue
        raw = list(n["costs"])
        c1 = raw[0]
        p = chain_parent(n)
        if n["id"] in CHAIN_ABOVE and p is not None:   # kullanici karari 12 Aralik 2026 (4): alt basamak dolunca acilir
            c1 = max(c1, round_price(p["costs"][-1] * PARAMS["chain_above_mult"]))
        elif p is not None and p["max_lv"] >= 2:
            assert p["id"] in seen, (p["id"], n["id"])
            lo, hi = p["costs"][-2], p["costs"][-1]
            # 12 Aralik 2026 (3): ham fiyat alt basamagin son fiyatini bir merdiven adimindan az asiyorsa da araya cekilir
            # (fiyat egrisi gerilince Endurance VI-IX gibi basamaklar kuralin disina tasiyordu); cok ustundekiler (NajiMon
            # Mastery II gibi 2. kademe duvarlari) yerinde kalir
            if c1 <= lo or hi <= c1 < hi * ladder_ratio(hi):
                c1 = max(lo + 1, round_price(math.sqrt(lo * hi)))
                assert lo < c1 < hi, (n["id"], lo, c1, hi)
        g = ladder_ratio(c1)
        spike = max(g, PARAMS["node_spike_max"])   # karar 13 Aralik 2026 (6): seviye basina en cok bu kat (dev sicramalar kirpilir)
        costs = [c1]
        for k in range(1, n["max_lv"]):
            need = max(round_price(costs[-1] * g), costs[-1] + 1)
            c = raw[k] if raw[k] >= need else need
            t0, t1 = n["level_tf"][k - 1], n["level_tf"][k]
            if t0 is not None and t1 is not None and PARAMS["node_spike_from_tf"] <= t1 <= PARAMS["node_spike_to_tf"] and t1 - t0 <= PARAMS["node_spike_gap"]:
                c = min(c, max(need, round_price(costs[-1] * spike)))
            costs.append(c)
        n["costs"] = costs
        n["cost"] = c1


NODE_BY_ID_EARLY = {n["id"]: n for n in NODES}
# Basamak kuralinin istisnasi (kullanici karari 12 Aralik 2026 (4): "Fix the Endurance order by price instead"): bu Node'larin
# ilk seviyesi alt basamagin SON seviyesinin bir merdiven adimi ustundedir (Endurance III L1 ~8K > Endurance II L4 4.1K)
CHAIN_ABOVE = {"endurance_3"}
apply_node_tf()
apply_level_costs()
apply_ladders()
apply_slots()


def node_grid_pos(n):
    """Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir."""
    d, l, b = n["d"], n["l"], n["branch"]
    if n.get("grid"):
        return tuple(n["grid"])     # pact (GD diyagonali) ve echo (GB diyagonali): sabit konum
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
    dict(id="rb_auto_recruit", path="automation", cost=1, parent="rb_elemental_fusion", name="Veteran Squad",
         desc_tr="Her run, her MajiMon'un MajiMon Power satırı %d seviyeyle başlar." % PARAMS["veteran_power_levels"],
         desc_en="Every run, each MajiMon's Power row starts at level %d." % PARAMS["veteran_power_levels"]),
    dict(id="rb_auto_evolve", path="automation", cost=1, parent="rb_auto_recruit", name="Auto-Evolve",
         desc_tr="Auto-Upgrade açıkken Evolve da otomatik alınır (sınıf başına bir kez; fiyatına yaklaşınca ona biriktirir).",
         desc_en="While Auto-Upgrade is on, Evolve is bought too (once per MajiMon; it saves up when the price is near)."),
    dict(id="rb_swift_return", path="automation", cost=1, parent="rb_auto_recruit", name="Swift Return",
         desc_tr="Her run, başlangıç katının %s katlık MonCoin geliriyle daha başlar (Head Start'a eklenir)." % fmt_tr(PARAMS["swift_return_head_start"]),
         desc_en="Every run starts with %s more floors' MonCoin income of its start floor (adds to Head Start)." % fmt_en(PARAMS["swift_return_head_start"])),
    dict(id="rb_auto_fusion", path="automation", cost=2, parent="rb_auto_evolve", name="Auto-Fusion Favorite",
         desc_tr="Favori Fusion tariflerini, parçaları Evolved olup MonCoin yetince otomatik alır.",
         desc_en="Buys favourite Fusion recipes on its own once their parts are Evolved and the MonCoin is there."),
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
         desc_tr="Evolved MajiMon'lar +%%%d, Fusion'lar +%%%d hasar verir." % (round(PARAMS["resonance_per_weight"] * 100), round(PARAMS["resonance_per_weight"] * PARAMS["fusion_weight"] * 100)),
         desc_en="Evolved MajiMon deal +%d%% damage and Fusions +%d%%." % (round(PARAMS["resonance_per_weight"] * 100), round(PARAMS["resonance_per_weight"] * PARAMS["fusion_weight"] * 100))),
    dict(id="rb_twin_evolution", path="power", cost=2, parent="rb_star_resonance", name="Twin Evolution",
         desc_tr="Evolve yapıldığında %%%d şansla o MajiMon'un Power satırı +%d bedava seviye kazanır." % (round(PARAMS["twin_evolution_chance"] * 100), PARAMS["twin_evolution_levels"]),
         desc_en="%d%% chance that an Evolve also gives that MajiMon's Power row +%d free levels." % (round(PARAMS["twin_evolution_chance"] * 100), PARAMS["twin_evolution_levels"])),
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
    C("stone_skin", "common", "Stone Skin", None, 5, [("armor_pts", 0.04)], "Ana karakter Armor +4 puan", "Hero Armor +4 points"),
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
    C("sovereigns_decree", "mythic", "Sovereign's Decree", "mythic_awakening+fusions>=1", 1, [("decree_per_weight", 0.35)], "Sahnedeki her Evolved form tüm orduya +%35 hasar verir; bir Fusion 3 sayılır (toplamsal)", "Each Evolved form on the field gives the army +35% damage; a Fusion counts as 3 (additive)"),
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
    "multi_strike":      dict(cd=7.0, dmg_mult=0.8, hits=3, gap_s=0.4, warn_s=0.8, desc_tr="Çoklu darbe: 0.8 sn uyarı halkasından sonra 0.4 sn arayla 3 vuruş, her biri normal hasarın 0.8 katı."),
    "projectile_volley": dict(cd=8.0, dmg_mult=0.6, hits=3, gap_s=0.3, warn_s=0.8, proj_hp_pct=0.005, proj_speed_px=140.0, desc_tr="Mermi salvosu: 0.8 sn uyarı halkasından sonra 3 mermi, her biri normal hasarın 0.6 katı; mermiler Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i)."),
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
    # Denge v4 ARA DURUM (2026-12-09 (7)): gecilmis katlari izleme suresi kalkti (Blitz sahnesi + Overrun), oyun kisaldi.
    #   Alt sinirlar gecici olarak indirildi (eski: Act 1 4.5, F200 10, Endless 7); son sure ayari adim 5-6'dan sonra yapilir.
    "act1_hours": (2.5, 7.5),         #   adim 3 (yetenekler, sandik) oyuncuyu guclendirdi: 3.0 -> 2.5
    "f200_hours": (3.5, 16.0),        #   adim 5-6 sonrasi: 4.5 -> 3.5; kullanici karari 10 Aralik 2026: "simdilik kisa kalsin"
    "nodes_per_run_min": 1,           # alinabilir Node varken biten run'larin >=%90'inda en az 1 Node seviyesi
    "first_run_seconds": (40.0, 90.0),  # ilk run (Round 48, 17 Aralik 2026: "the first run should not end in 20 s"; once 15-30)
    "first_boss_minutes": (12.0, 35.0), # F10 Boss'un ilk kesimi
    "runs_per_normal_boss": (1, 12),  # bolgeye ilk giristen boss kesilene kadar (Act 1 ortalamasi ~4-6)
    "runs_per_milestone_boss": (1, 14),
    "endless_hours": (1.5, 14.0),       # Crown'dan F999'a (alt sinir 7 -> 1.5; kullanici karari 10 Aralik 2026: simdilik kisa)
    "idle_seconds_max": 120.0,          # kullanici kurali: run icinde 2 dk'dan uzun alimsiz sure olmamali (playtest.py olcer)
    "run_minutes_max": 15.0,            # karar 12 Aralik 2026 (5): "even the best build should end by ~15 min" (Act 1 / Endless; once 30)
    "run_minutes_max_act2": 15.0,       # Act 2 de ayni tavan (once 36; Gec Yorgunluk bunu saglar)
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
    "element_dmg_pct":      ("pct", None, "element_dmg_pct:<element> — o elementin sınıfı (temel ve Evolved) ve onu içeren her Fusion; Fusion iki elementin çarpanını da alır"),
    "class_dmg_pct":        ("pct", None, "class_dmg_pct:<sınıf> — o sınıfın tüm formlarının (ve onu içeren Fusion'ların) hasarı"),
    "class_speed_pct":      ("pct", None, "class_speed_pct:<sınıf> — o sınıfın saldırı hızı"),
    "speed_all_pct":        ("pct", None, "Mouse + tüm Majimon saldırı hızı"),
    "dmg_all_pct":          ("pct", None, "Mouse + tüm Majimon hasarı (Fire pasifi, Eternal Power, Executioner's Mark sim değeri)"),
    "boss_dmg_pct":         ("pct", None, "Region Boss'lara karşı tüm hasar"),
    "skill_dmg_pct":        ("pct", None, "Majimon skill hasarı"),
    "crit_chance_add":      ("add", 1.0, "Kritik şansı (mutlak, +0.02 = +%2). Sınıfın TABAN şansına eklenir; ortak tavan %100"),
    "crit_damage_add":      ("add", None, "Kritik hasar çarpanına eklenir (taban x1.5)"),
    "skill_haste":          ("add", 0.55, "Skill bekleme süresi azaltma (tavan 0.55; Chrono Overdrive veya Endless'ta 0.65)"),
    "mouse_area_pct":       ("pct", None, "Mouse Attack yarıçap çarpanı (taban 28 px × harita ölçeği)"),
    # --- hayatta kalma ---
    "hero_hp_pct":          ("pct", None, "Ana karakter Max HP çarpanı"),
    "hero_hp_add":          ("add", None, "Ana karakter taban Max HP'sine düz eklenir (taban 20; Vitality I)"),
    "stamina_add":          ("add", None, "Taban Max Stamina'ya düz eklenir (taban 20)"),
    "stamina_pct":          ("pct", None, "Max Stamina çarpanı"),
    "stamina_drain_pct":    ("pct", None, "Stamina tüketimi çarpanı (negatif = azalma; toplam çarpan en az 0.4)"),
    "regen_pct":            ("add", 0.10, "Saniyede Max HP oranı kadar yenilenme (tavan 0.10; Endless 0.12)"),
    "regen_mult_pct":       ("pct", None, "Tüm yenilenme çarpanı (regen_pct'ye uygulanır, tavan sonrası değil önce)"),
    "armor_pts":            ("add", None, "Armor puanı (0.01 = +1): vuruşların kesilen payı A / (A + armor_k × katın vuruşu / Max HP), en çok armor_cap"),
    "second_wind":          ("flag", None, "Run başına 1 kez ölümcül hasarda %30 HP ile kalır"),
    "ranged_dmg_taken_pct": ("pct", None, "Menzilli (Arka Sıra) düşmanlardan alınan hasar çarpanı (negatif = azalma)"),
    "enemy_dps_taken_pct":  ("pct", None, "SADECE SİMÜLASYON: kontrol kartlarının alınan hasara yaklaşık etkisi"),
    # --- ekonomi ---
    "moncoin_pct":          ("pct", None, "MonCoin kazanımı"),
    "nodecoin_pct":         ("pct", None, "NodeCoin kazanımı"),
    "lucky_drop":           ("add", 1.0, "Öldürmede 2x MonCoin+NodeCoin düşme şansı"),
    "crit_coin_bonus":      ("add", None, "Kritik vuruşla öldürülen düşmandan +MonCoin oranı"),
    # --- ordu / menü ---
    "power_cost_pct":       ("pct", None, "MajiMon Power satırlarının fiyat çarpanı (Trainer Node'ları, negatif; Round 47 A'da birim fiyatının yerine)"),
    "upgrade_cap":          ("count", None, "Realm Upgrade sert tavan eklentisi (taban 20; tavandaki satır alınmaz, Round 47 F)"),
    "evolve_cost_pct":      ("pct", None, "Evolve'un MonCoin fiyat çarpanı (Merge Mastery, negatif)"),
    "fusion_transfer":      ("add", None, "Fusion güç aktarım oranına eklenir (taban 1.00)"),
    "wave_density":         ("count", None, "Crowd Density: katın ek yuva grubu (seviye başına +density_slots yuva; taban floor_slots)"),
    "enemy_speed_pct":      ("pct", None, "Düşman yürüme hızı (Enemy Rush)"),
    "trail_thin":           ("add", 0.30, "Geçilmiş katlarda canavar azaltma oranı (Trail Memory; tavan 0.30)"),
    # --- otomasyon / bayraklar ---
    "auto_strike":          ("count", None, "Auto-Strike seviyesi: imlecin altına otomatik Mouse vuruşu (hız `Formulas.auto_strike_rate`)"),
    "auto_upgrade":         ("flag", None, "Realm Upgrade otomatik alım (aç/kapa)"),
    "head_start":           ("add", None, "Run başı MonCoin: başlangıç katının bu kadar katlık geliri (Formulas.head_start_moncoin); >0 iken bitmiş bölgelerden başlanır"),
    "auto_wave_start":      ("flag", None, "Revive durağında kat kendiliğinden başlar (aç/kapa)"),
    "swift_march":          ("flag", None, "Kat geçişi floor_transition_s → swift_march_transition_s (Swift March)"),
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
    "decree_per_weight":    ("add", None, "Ordu hasarı x (1 + değer x form ağırlığı); Evolved form = 1, Fusion = 3"),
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
    "multi_strike": ("Multi-Strike", "After a 0.8 s warning ring, 3 hits 0.4 s apart, each for 0.8x normal damage."),
    "projectile_volley": ("Projectile Volley", "After a 0.8 s warning ring, 3 projectiles, each for 0.6x normal damage. Shoot them down with the Mouse (projectile HP = 0.5% of Boss HP)."),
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
    "ui.menu.main_menu": "Main Menu",
    "ui.menu.menu": "Menu",
    "ui.menu.back_to": "Back to {screen}",
    "ui.screen.realm": "Realm",
    "ui.screen.node_tree_screen": "Node Tree",
    "ui.screen.summary": "Summary",
    "ui.screen.rebirth_screen": "Rebirth",
    "ui.screen.ascension_screen": "Ascension",
    "ui.screen.main_menu": "Main Menu",
    "ui.menu.continue_nodes": "Your Node Tree is waiting",
    "ui.ach.title": "Achievements",
    "ui.ach.count": "{done} / {total} unlocked",
    "ui.ach.steam": "Steam",
    "ui.ach.hidden_name": "???",
    "ui.ach.hidden_desc": "Keep playing to reveal this one.",
    "ui.ach.progress": "{have} / {need}",
    "ui.ach.done": "Unlocked",
    "ui.ach.filter_all": "All",
    "ui.ach.filter_done": "Unlocked",
    "ui.ach.filter_todo": "Locked",
    "ui.menu.saved_note": "Your progress is saved automatically.",
    "ui.menu.tip": "Menu · hotkey {key}",
    "ui.menu.best_floor": "Best Floor",
    "ui.menu.record_boss": "Record Boss",
    "ui.menu.rebirth": "Rebirth",
    "ui.menu.achievements": "Achievements",
    "ui.menu.hint": "Enter = Revive",
    "ui.menu.continue": "Continue",
    "ui.menu.continue_floor": "Floor {floor} starts over",
    "ui.menu.hint_continue": "Enter = Continue",
    "ui.menu.choose_profile": "Choose a Profile",
    "ui.menu.slot": "Profile {n}",
    "ui.menu.slot_empty": "Empty — a new journey",
    "ui.menu.slot_info": "Best Floor {floor} · Runs {runs}",
    "ui.menu.slot_in_run": "Run in progress",
    "ui.menu.slot_active": "Active",
    "ui.menu.delete_save": "Delete this profile",
    "ui.menu.delete_confirm": "Click again to delete — this cannot be undone",
    "ui.menu.deleted": "Profile deleted",
    "ui.telemetry.path": "Balance log: {path}",
    "ui.telemetry.mirror": "Copy: {path}",
    "ui.telemetry.off": "Balance log is off in this session",
    "ui.test_clicker.label": "TEST CLICKER: {cps} CPS",
    # Para birimleri
    "ui.currency.moncoin": "MonCoin",
    "ui.currency.nodecoin": "NodeCoin",
    "ui.currency.mutatecoin": "MutateCoin",
    "ui.currency.rebirthcoin": "Rebirth Coin",
    # HUD
    "ui.hud.floor": "Floor {floor}",
    "ui.hud.wave": "Enemies {left}/{total}",
    "ui.hud.wave_boss": "Region Boss",
    "ui.hud.hp": "HP {hp}/{max_hp}",
    "ui.hud.regen": "+{value}/s",
    "ui.hud.stamina": "Stamina {stamina}/{max_stamina}",
    "ui.hud.stamina_drain": "-{value}/s",
    "ui.hud.stamina_low": "Stamina is running out!",
    "ui.hud.fatigue_soon": "Tired in {s}s",
    "ui.hud.fatigue": "Tired ×{mult}",
    "ui.hud.fatigue_tip": "Late Fatigue: after {min} minutes in a run, Stamina drains twice as fast every {double} seconds. Every run ends by about 15 minutes.",
    "ui.hud.armor": "Armor {value}%",
    "ui.hud.wave_rage": "FLOOR RAGE",
    "ui.hud.boss_rage": "BOSS RAGE",
    "ui.hud.rage_mult": "{name} ×{mult}",
    "ui.hud.boss_charge": "CHARGING: click the weak point!",
    "ui.hud.boss_broken": "Charge broken! The Boss is staggered",
    "ui.hud.boss_charge_hit": "The charged attack hit!",
    "ui.hud.chest": "Chest: +{moncoin} MonCoin · +{nodecoin} NodeCoin",
    "ui.hud.boss_phase": "Phase 2! The Boss attacks faster.",
    "ui.hud.retreat": "Retreat",
    "ui.hud.retreat_confirm": "Click again to Retreat",
    "ui.hud.retreat_tip": "Retreat: ends the run safely (click twice)",
    "ui.hud.paused": "Paused",
    "ui.dps.tip": "Damage meter: who deals the damage in this run",
    "ui.dps.title": "Damage",
    "ui.dps.col_rate": "DPS",
    "ui.dps.col_share": "Run",
    "ui.dps.mouse": "Mouse",
    "ui.dps.cards": "Card effects",
    "ui.dps.execute": "Execute",
    "ui.dps.empty": "No damage yet",
    "ui.pause.retreat_note": "ends the run",
    "ui.pause.quit_note": "A run you leave resumes from the start of this floor.",
    # Sag panel
    "ui.tab.upgrade": "Upgrade",
    "ui.tab.majimon": "MajiMon",
    "ui.tab.fusion": "Fusion",
    "ui.tab.locked": "???",
    "ui.tab.tip": "{name} · hotkey {key}",   # the number is the key that opens the tab, not a count
    "ui.tab.locked_tip": "Unlocks later",
    "ui.buy.x1": "x1",
    "ui.buy.x10": "x10",
    "ui.buy.max": "Max",
    "ui.buy.cost": "Cost: {cost}",
    "ui.buy.level": "Lv {level}/{cap}",
    "ui.buy.detail_dmg": "Lv {level}/{cap} · dmg ×{mult}",
    "ui.buy.detail_hp": "Lv {level}/{cap} · HP ×{mult}",
    "ui.buy.at_cap": "Lv {cap}/{cap}: this row is at its cap. Raise with Upgrade Cap node (Node Tree, Utility branch, left).",
    "ui.buy.detail_at_cap": "Lv {cap}/{cap} · At cap",
    "ui.majimon.evolve": "Evolve",
    "ui.majimon.only_unlocked": "Only unlocked classes",
    "ui.majimon.evolve_cost": "Evolve · {cost}",
    "ui.majimon.evolved_done": "Evolved",
    "ui.majimon.evolve_unknown": "?",
    "ui.majimon.evolve_tip": "Pay MonCoin to evolve this MajiMon for the rest of the run. The bar fills as your MonCoin nears the price.",
    "ui.majimon.on_field": "{form} on the field",
    "ui.majimon.evolved": "{form} evolved!",
    "ui.majimon.evolved_twin": "{form} evolved! Twin Evolution: +{levels} Power levels",
    "ui.majimon.focus": "Focus",
    "ui.majimon.spread": "Spread",
    "ui.majimon.target_tip": "Focus: the whole volley hits one enemy. Spread: the bolts split across nearby enemies. Click to switch.",
    "ui.upgrade.power": "Majimon Power",
    "ui.upgrade.passives": "Passives",
    "ui.buy.detail_passive": "Lv {level}/{cap} · power ×{mult}",
    "ui.buy.detail_skill": "Lv {level}/{cap} · skill ×{mult}",
    "ui.buy.detail_evolved": "Lv {level}/{cap} · +{base} base",
    "ui.buy.detail_short": "Lv {level}/{cap} · ×{mult}",
    "ui.buy.detail_fusion": "Lv {level} · power ×{mult}",
    "ui.upgrade.fusion": "Fusion Power",
    "ui.upgrade.fusion_row": "{name} Power",
    "ui.upgrade.skills": "Skill Mastery",
    "ui.fusion.inventory": "Inventory",
    "ui.fusion.table": "Fusion Table",
    "ui.fusion.collection": "Collection",
    "ui.fusion.favorites": "Favorites",
    "ui.fusion.fuse": "Fuse",
    "ui.fusion.missing": "Missing: {items}",
    "ui.fusion.fee": "Price: {cost} MonCoin",
    "ui.fusion.owned": "On the field",
    "ui.fusion.reserve": "Fusion Reserve",
    "ui.fusion.reserve_tip": "Auto-buy keeps {pct}% of MonCoin for Fusion recipes.",
    "ui.fusion.exclude": "Excluded Classes",
    "ui.fusion.exclude_tip": "Auto-buy never evolves these classes.",
    "ui.fusion.ready": "Ready",
    "ui.fusion.unknown": "???",
    "ui.fusion.undiscovered": "Undiscovered recipe",
    "ui.fusion.pick": "Pick two Evolved MajiMon; NovajiMon joins them. You buy a recipe once per run and its parts stay on the field.",
    "ui.fusion.discovered": "Discovered {count}/{total}",
    "ui.fusion.favorite_tip": "Click a discovered recipe to add it to Favorites.",
    "ui.fusion.no_favorites": "No favourites yet. Add them in the Collection.",
    "ui.fusion.auto": "Auto-Fusion Favorite",
    "ui.fusion.auto_tip": "Buys favourites once their parts are Evolved and the MonCoin is there.",
    "ui.fusion.more": "+{count}",
    "ui.fusion.made": "{name} joined the field",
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
    "ui.auto.auto": "Auto",
    "ui.auto.strike": "Strike",
    "ui.auto.strike_tip": "The hero aims and strikes by itself, {rate} times a second. Your own clicks add more. Right-click the battlefield to turn it on or off.",
    "ui.hud.auto_strike_on": "Auto-Strike on",
    "ui.hud.auto_strike_off": "Auto-Strike off",
    "ui.auto.upgrades": "Upgrades",
    "ui.auto.cards": "Cards",
    "ui.auto.upgrades_tip": "Buys Realm Upgrades, cheapest first, while you have MonCoin.",
    "ui.auto.cards_tip": "Takes the highest-rarity card for you.",
    "ui.auto.wave": "Start",
    "ui.auto.wave_tip": "After Revive, starts the floor by itself (Auto-Upgrade spends your MonCoin first when it is on). Waits while a card is waiting.",
    "ui.auto.locked": "Unlock: {node}",
    "ui.auto.locked_later": "Not in the Node Tree: this switch unlocks later in your journey.",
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
    "ui.summary.cause_boss_spent": "Boss defeated, Stamina spent",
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
    "ui.summary.affordable_one": "You can afford 1 new Node.",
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
    "ui.nodes.slot_note": "The order you unlock MajiMon sets this price: each next MajiMon costs more.",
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
    "ui.nodes.branch.health": "Health & Army branch",   # Vitality, Regeneration, Trainer (MajiMon Power price), Water / Life
    "ui.nodes.branch.attack": "Attack branch",
    "ui.nodes.branch.utility": "Utility branch",
    "ui.nodes.branch.chance": "Chance branch",
    "ui.nodes.branch.stamina": "Stamina branch",
    "ui.nodes.branch.pact": "Pact branch",
    "ui.nodes.branch.echo": "Echo branch",
    "ui.nodes.barred": "Barred by {node}",
    "ui.nodes.needs_rebirth": "Rebirth {count}",
    # Momentum Climb (Revive: oyuncunun sectigi baslangic kati; alttaki gecilmis katlar aninda odenir)
    "ui.climb.cruise": "CRUISE",
    "ui.climb.frontier": "New Ground",
    "ui.climb.record_boss": "Record Boss: Floor {floor}",
    "ui.climb.boss_pass": "Boss Pass: Floor {floor} cleared",
    "ui.climb.overrun": "OVERRUN",
    "ui.climb.blitz_reward": "Floors 1–{to} skipped · Head Start: +{moncoin} MonCoin",
    "ui.climb.prep": "Spend your MonCoin, then start the floor.",
    "ui.hud.start_wave": "Start Floor",
    "ui.nodes.start_floor": "Start: Floor {floor}",
    "ui.nodes.start_floor_tip": "The floor your next run starts on. A Revive starts right after the last boss you beat; pick a lower one to play a finished region again. Skipped floors pay no coins (their cards still come); Head Start Nodes give the run its starting MonCoin.",
    "ui.climb.resolve": "Resolve x{count}",
    "ui.climb.resolve_tip": "Resolve x{count}: +{pct}% damage, Max HP and Max Stamina. Each run that ends without a new Region Boss adds one. A new Region Boss halves it.",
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
    "ui.key.revive": "Revive",
    "ui.key.select_card": "Select Card",
    "ui.key.settings": "Menu",
    # FTUE ipuclari
    "ui.hint.click": "Click monsters to attack!",
    "ui.hint.stamina": "Stamina drains while you fight and never refills in a run. At 0 the run ends and you keep your NodeCoin.",
    "ui.hint.stamina_region": "A new region drains Stamina faster. Endurance Nodes take you deeper.",
    "ui.hint.no_buy": "Nothing to buy for a while: your build has hit a wall here. Retreat ends the run safely and keeps your NodeCoin. Spend it in the Node Tree, then come back stronger.",
    "ui.hint.late_fatigue": "A long run tires you out: from now on Stamina drains faster and faster. Make these floors count!",
    "ui.hint.awakening": "Spend NodeCoin to awaken your first MajiMon.",
    "ui.guide.ok": "Got it",
    "ui.guide.skip": "Skip",
    "ui.guide.upgrades.title": "Spend your MonCoin",
    "ui.guide.upgrades": "You have enough MonCoin for an Upgrade. Click the price button of Mouse Attack: every level makes your strikes hit harder for this run.",
    "ui.guide.card_ready.title": "A card is waiting",
    "ui.guide.card_ready": "Every few floors you earn a card. Click Select Card and pick one: it lasts until the run ends. The game waits while you choose.",
    "ui.guide.evolve.title": "Ready to Evolve",
    "ui.guide.evolve": "You can afford to Evolve this MajiMon. Click Evolve: it becomes its stronger Evolved form for the rest of this run.",
    "ui.guide.fusion.title": "Fusion is possible",
    "ui.guide.fusion": "NovajiMon and two Evolved MajiMon can make a Fusion. Open the Fusion tab and choose a recipe: you buy it once, its parts stay, and it gets its own Power row.",
    "ui.guide.chest.title": "A chest dropped!",
    "ui.guide.chest": "Click the chest before it fades. It holds extra MonCoin and NodeCoin of this floor. Nothing opens it for you.",
    "ui.guide.charge.title": "The Boss is charging!",
    "ui.guide.charge": "Click the glowing weak point before the ring closes. The attack breaks and the Boss is stunned. If you miss, it hits very hard.",
    "ui.guide.shop.title": "The Merchant is here",
    "ui.guide.shop": "Click Merchant to see three wares and buy one for this run. The offer waits for you until the next Merchant.",
    "ui.guide.over_cap.title": "At the cap",
    "ui.guide.over_cap": "This upgrade reached its cap (Lv 20): it can't go higher in this run. Raise the cap in the Node Tree: Upgrade Cap, in the Utility branch (left).",
    "ui.guide.auto_strike.title": "Auto-Strike",
    "ui.guide.auto_strike": "The hero now aims and strikes by itself: no need to keep the cursor anywhere. It starts slow: your own clicks always add more. Right-click the battlefield, or use this switch, to turn it on or off.",
    "ui.guide.start_wave.title": "Ready when you are",
    "ui.guide.start_wave": "Nothing attacks while you prepare. Spend your MonCoin on Upgrades (and Evolve), then click Start Floor to begin.",
    "ui.settings.guides": "Guides",
    "ui.settings.guides_tip": "Pause the game and show how a new feature works the first time you can use it. Each guide shows once on this computer, for every profile.",
    "ui.settings.guides_reset": "Show guides again",
    "ui.settings.guides_reset_tip": "Every guide shows once more, on every profile.",
    "ui.settings.guides_reset_done": "Guides will show again",
    "ui.hint.mutatecoin": "Region Bosses drop MutateCoin. Use it on special Nodes.",
    "ui.hint.boss_pass": "Bosses you have beaten step aside. Their rewards are still yours.",
    "ui.hint.blitz": "The regions below your start floor are finished: you skip them. Their cards are yours and Head Start gave you MonCoin. Spend it, then press Start Floor.",
    "ui.hint.overrun": "Overrun! Floors your army melts at once are crossed in a flash.",
    "ui.shop.button": "Merchant",
    "ui.shop.title": "Merchant",
    "ui.shop.subtitle": "Buy one ware. It lasts for this run.",
    "ui.shop.buy": "Buy · {cost}",
    "ui.shop.owned": "Owned x{count}",
    "ui.shop.leave": "Later",
    "ui.shop.bought": "Bought: {ware}",
    "ui.hint.resolve": "Resolve grows when a run ends without a new Region Boss. It makes you stronger; beating one halves it.",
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
    ("blitz", "Blitz", "Skip 50 finished floors with a single Revive.", "best_run_blitz_floors >= 50"),
    ("halfway_wild", "Halfway Wild", "Defeat the Floor 50 Milestone Boss.", "boss:50"),
    ("full_roster", "Full Roster", "Unlock all 9 Majimon classes.", "classes_unlocked >= 9"),
    ("hearthwood_saved", "Hearthwood Saved", "Defeat the Floor 100 Boss.", "boss:100"),
    ("reborn", "Reborn", "Rebirth for the first time.", "rebirths >= 1"),
    ("first_fusion", "Elemental Fusion", "Perform your first Fusion.", "fusions_made >= 1"),
    ("fully_evolved", "Fully Evolved", "Evolve all 9 classes.", "classes_evolved >= 9"),
    ("deep_roots", "Deep Roots", "Own 100 Node levels.", "node_levels >= 100"),
    ("mythic_draw", "Mythic Draw", "Pick a Mythic card.", "mythic_cards >= 1"),
    ("legion", "Legion", "Raise one MajiMon Power row to level 100 in one run.", "run_class_power >= 100"),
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

# Yalnizca oyun ici basarimlar (kullanici karari 10 Aralik 2026 (2)): Steam'e gitmez, Ana Menu > Achievements ekraninda
# Steam basarimlariyla birlikte listelenir. Ayni kosul dili.
GAME_ACHIEVEMENTS = [
    ("first_blood", "First Blood", "Defeat 100 monsters.", "kills >= 100"),
    ("slayer", "Slayer", "Defeat 10,000 monsters.", "kills >= 10000"),
    ("ten_runs", "Getting Started", "Finish 10 runs.", "runs >= 10"),
    ("hundred_runs", "Never Give Up", "Finish 100 runs.", "runs >= 100"),
    ("play_1h", "One More Run", "Play for 1 hour.", "play_seconds >= 3600"),
    ("play_10h", "Devoted", "Play for 10 hours.", "play_seconds >= 36000"),
    ("second_region", "Second Region", "Defeat the Floor 20 Boss.", "boss:20"),
    ("deep_delver", "Deep Delver", "Defeat the Floor 30 Boss.", "boss:30"),
    ("seven_down", "Seven Down", "Defeat the Floor 70 Boss.", "boss:70"),
    ("act2_veteran", "Act 2 Veteran", "Defeat the Floor 150 Boss.", "boss:150"),
    ("boss_hunter", "Boss Hunter", "Defeat 25 different Bosses.", "bosses_killed >= 25"),
    ("fast_hands", "Fast Hands", "Defeat a Region Boss within 30 seconds.", "boss_kill_seconds <= 30"),
    ("first_pick", "First Pick", "Pick your first card.", "cards_picked >= 1"),
    ("card_shark", "Card Shark", "Pick 500 cards.", "cards_picked >= 500"),
    ("treasure", "Treasure!", "Open a chest.", "chests_opened >= 1"),
    ("treasure_hunter", "Treasure Hunter", "Open 25 chests.", "chests_opened >= 25"),
    ("hoarder", "Hoarder", "Open 200 chests.", "chests_opened >= 200"),
    ("breaker", "Breaker", "Break a Boss's charged attack.", "charges_broken >= 1"),
    ("unbreakable", "Unbreakable", "Break 50 charged attacks.", "charges_broken >= 50"),
    ("good_customer", "Good Customer", "Buy a ware from the Merchant.", "wares_bought >= 1"),
    ("best_customer", "Best Customer", "Buy 50 wares from the Merchant.", "wares_bought >= 50"),
    ("small_squad", "Small Squad", "Unlock 3 Majimon classes.", "classes_unlocked >= 3"),
    ("big_family", "Big Family", "Unlock 6 Majimon classes.", "classes_unlocked >= 6"),
    ("platoon", "Platoon", "Raise one MajiMon Power row to level 20 in one run.", "run_class_power >= 20"),
    ("evolution_expert", "Evolution Expert", "Evolve Majimon 25 times.", "evolves >= 25"),
    ("sprouting", "Sprouting", "Own 25 Node levels.", "node_levels >= 25"),
    ("great_canopy", "Great Canopy", "Own 250 Node levels.", "node_levels >= 250"),
    ("quick_feet", "Quick Feet", "Skip 10 finished floors with a single Revive.", "best_run_blitz_floors >= 10"),
    ("third_life", "Third Life", "Reach Rebirth 3.", "rebirths >= 3"),
    ("fifth_life", "Fifth Life", "Reach Rebirth 5.", "rebirths >= 5"),
    ("alchemist", "Alchemist", "Discover 5 Fusions.", "fusion_collection >= 5"),
    ("half_the_table", "Half the Table", "Discover 14 Fusions.", "fusion_collection >= 14"),
    ("rising", "Rising", "Reach Eternal Ascension 10.", "ascension >= 10"),
]
# Basarim simgesi (tools/art_icons.json anahtari) ve ne zaman gorunur oldugu. reveal: "" her zaman; "rebirth" ilk
# Rebirth'ten sonra; "crown" Crown'dan sonra (Act 1'de Rebirth / Fusion / Endless spoiler'i yok, GDD 1).
ACH_ICON = {
    "first_steps": "trail", "awakening": "awakening_b", "first_boss": "might_b", "first_evolve": "evolve",
    "hands_free": "auto_strike_b", "blitz": "blitz", "halfway_wild": "wave_rush", "full_roster": "kinship",
    "hearthwood_saved": "bond_cycle", "reborn": "continuous_b", "first_fusion": "fusion_b", "fully_evolved": "novaji",
    "deep_roots": "elem_life_b", "mythic_draw": "double_card_b", "legion": "wave_density_b", "card_collector": "card_choice_b",
    "swift_justice": "speed", "master_of_elements": "fusion", "tenfold": "novaji_b", "rebirth_architect": "upgrade_cap",
    "the_capital": "elem_light_b", "chancellor_falls": "glass_cannon_b", "crown_of_eternity": "naji_mastery_b",
    "tree_of_life": "elem_life", "beyond_the_crown": "blitz_b", "half_a_thousand": "marathoner_b", "ascendant": "upgrade_cap_b",
    "eternal_power": "stamina_b", "monster_hunter": "elem_death", "three_quarters": "marathoner", "eternity_complete": "elem_light",
    "first_blood": "mouse_dmg", "slayer": "elem_death_b", "ten_runs": "pace", "hundred_runs": "pace_b",
    "play_1h": "skill_haste_b", "play_10h": "skill_haste", "second_region": "might", "deep_delver": "iron_hide_b",
    "seven_down": "bond_wraith", "act2_veteran": "glass_cannon", "boss_hunter": "beastmaster_b", "fast_hands": "speed_b",
    "first_pick": "card_luck", "card_shark": "card_luck_b", "treasure": "chest", "treasure_hunter": "chest_open",
    "hoarder": "chest_iron", "breaker": "weak_point", "unbreakable": "weak_point_crack", 
    "good_customer": "merchant_bag", "best_customer": "merchant_face", "small_squad": "kinship_b",
    "big_family": "recruit_b", "platoon": "wave_density", "evolution_expert": "merge", "sprouting": "regen",
    "great_canopy": "bond_cycle_b", "quick_feet": "second_wind_b", "third_life": "continuous", "fifth_life": "bond_radiant",
    "alchemist": "bond_mire_b", "half_the_table": "bond_radiant_b", "rising": "armor_b",
}
ACH_REVEAL = {
    "reborn": "rebirth", "first_fusion": "rebirth", "fully_evolved": "", "master_of_elements": "rebirth", "tenfold": "rebirth",
    "rebirth_architect": "rebirth", "the_capital": "rebirth", "chancellor_falls": "rebirth", "act2_veteran": "rebirth",
    "third_life": "rebirth", "fifth_life": "rebirth", "alchemist": "rebirth", "half_the_table": "rebirth",
    "crown_of_eternity": "crown", "beyond_the_crown": "crown", "half_a_thousand": "crown", "ascendant": "crown",
    "eternal_power": "crown", "three_quarters": "crown", "eternity_complete": "crown", "rising": "crown",
}

# Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir.
GLOSSARY = [
    ("Kat", "Floor"), ("Harita kapasitesi", "Map capacity"), ("Bölge", "Region"), ("Ana karakter", "Hero"), ("Ordu", "Army"),
    ("Ön Sıra", "Front Line"), ("Arka Sıra", "Backline"), ("Sürü", "Swarm"), ("Tank", "Tank"), ("Region Boss / Bölge Boss'u", "Region Boss"),
    ("Milestone Boss", "Milestone Boss"), ("Kat Öfkesi", "Floor Rage"), ("Boss Öfkesi", "Boss Rage"), ("Sendeleme", "Stagger"),
    ("Can / Max HP", "HP / Max HP"), ("Can yenileme", "Health Regen"), ("Zırh", "Armor"), ("Kritik şansı / hasarı", "Crit Chance / Crit Damage"),
    ("Saldırı hızı", "Attack Speed"), ("Yetenek (skill)", "Skill"), ("Bekleme süresi", "Cooldown"),
    ("Yenilenme / Canlanma", "Revive"), ("Geri çekil", "Retreat"), ("Rekor Boss", "Record Boss"), ("Boss geçişi", "Boss Pass"),
    ("Atlanan katlar (bitmiş bölgeler)", "Skipped floors"), ("Seyir bölgesi", "Cruise"), ("Yeni kat (rekor üstü)", "New Ground"), ("Run özeti", "Run Summary"), ("Prolog", "Prologue"),
    ("Node ağacı", "Node Tree"), ("Dal", "Branch"), ("Şablon", "Template"), ("Mühürlü", "Sealed"), ("Ücretsiz sıfırlama", "Respec"),
    ("Evrim", "Evolve"), ("Birleşim Masası", "Fusion Table"), ("Koleksiyon", "Collection"), ("Fusion Gücü", "Fusion Power"),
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
    for w in WARES:
        s("ware.%s.name" % w["id"], w["name"], "Merchant")
        s("ware.%s.desc" % w["id"], w["desc_en"], "Merchant")
    for aid, an, ad, _cond in ACHIEVEMENTS + GAME_ACHIEVEMENTS:
        s("ach.%s.name" % aid, an, "Achievement")
        s("ach.%s.desc" % aid, ad, "Achievement")
    return out

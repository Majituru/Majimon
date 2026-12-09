# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Majimon — Çalışma Kuralları (Claude bunu her oturumda okur)

Majimon: Godot 4 (GDScript) ile yapılan 2D elemental-fusion roguelite incremental. Tasarım GDD v2.0'da, denge `tools/content.py`'de.
Kullanıcı Türkçe konuşur; yanıtlar ve belgeler Türkçedir. **Oyunun kendisi yalnızca İngilizcedir.**

## GDD özeti (oyun kuralları buradan izlenir)

Sayı yazılmaz; değer `params.json` anahtarıyla (`P.x`) ya da veri dosyasıyla anılır. Ayrıntı için GDD §X'e bak, satır aralığı `docs/CODE_MAP.md` §5'te. Özet ile GDD çelişirse GDD geçerlidir ve özet düzeltilir.

**Kimlik (§1).** 2D pixel top-down elemental-fusion roguelite incremental. Steam/PC, offline kazanç yok, refleks/dodge yok (savaş DPS check), sahnede her formdan tek sprite (güç xN sayaç ve ★ ile gösterilir). Sütunlar: hemen her run sonunda ≥1 Node, kısa run'lar (ilk run ~20 sn), oyun başı zorlar ve build ödüllendirir, sürtünmesiz otomasyon, Act 1'de Rebirth/Fusion spoiler'ı yok.

**Döngü (§2).** Mikro: sağdan gelen dalgalar, Mouse + Majimon ordusu, sağ panelden alım. Mezo: `P.waves_per_floor` dalga = 1 kat, her `P.boss_every` katta Region Boss, her `P.milestone_every` katta Milestone Boss (Faz 2). Can ya da Stamina 0 → run biter → kısa bitiş esi (`P.run_end_pause_s`: bitişe özel animasyon + tek kelime; tıklama atlar) → Özet → Node ağacı → **Revive** (Start/Play butonu yok; ilk dalgadan önce `P.revive_pause_s` doğuş esi, yalnızca görüntü). Makro: F100 kapı Boss'u → Rebirth → Act 2 (F101–200, kat sınırı yok) → Endless (F201–F999).
- Dalga yuvası = `P.wave_base_slots` + Wave Density; rol `WAVE_PATTERN[(w + 3·i) mod 10]`, rol açılış katından önce Ön Sıra; Sürü yuvası `P.swarm_group_size` kişi; üyeler ayrı şeritlerden ve aralıklı gelir. Her gövde kendi şeridini alır (7 şerit normal görüş, en çok 11; fazlası arkada sıraya girer). Yuvalar `P.slot_stagger_s` arayla `P.spawn_distance_px` uzaktan doğar; sahne boşsa beklemeden doğar. Dalga arası `P.wave_gap_s` (Continuous Wave: `P.continuous_wave_gap_s`).
- Boss sonrası sıra: coin (×`P.boss_coin_mult`, Milestone ek) → döngüde ilk kesimse MutateCoin → can %100 ve Stamina %100 → Rekor Boss güncelle → bölge değişir.
- **Stamina (§2.6, karar):** run saati. Max = `Formulas.max_stamina` (`P.stamina_base` + düz ekler, × yüzde, × `P.stamina_step_mult`^basamak; basamak = `Formulas.stamina_steps(Rekor Boss)`: `P.stamina_step_from_boss`'tan itibaren kesilen her Region Boss, en çok `P.stamina_step_max`; **Rebirth çarpanı yok**, yeni Boss kesilince Max Stamina büyür ve dolar). Tüketim `Formulas.stamina_drain(F)` (bölge 1 `P.stamina_drain_base`, bölge 2 `P.stamina_drain_r2`, sonra bölge başına ×`P.stamina_drain_growth`) × Node çarpanı (taban `P.stamina_drain_min_mult`). Dalga, dalga arası ve kat geçişinde azalır; **Blitz katlarında ve Boss savaşında azalmaz**; Boss kesimi ve Boss Pass doldurur. 0 → run `exhausted` biter. Stamina gövdesi: Endurance I–XI, Steady Pace, Deep Breath.
- **Momentum Climb (§2.4, karar):** Revive her zaman F1, 0 Majimon, 0 MonCoin. Rekor Boss B'ye göre üç bölge: **Blitz** (F1…B−Cruise: 10 dalga birlikte, düşmanlar hasar vermez, Boss Pass; Overrun ile kat anında düşer; `P.blitz_guard_s` içinde bitmezse kalanlar normal ve hasarlı gelir), **Cruise** (B−Cruise+1…B: normal savaş, kısa aralar, Trail Memory ile az dalga ama katın coin'i aynı, Boss Pass), **New Ground** (B+1…: normal). Cruise uzunluğu `Formulas.blitz_last_floor`. Boss Pass ödülleri verir (MC hariç).
- Ölüm yalnızca Hero canı 0 olunca; Majimon'lar hasar almaz. Retreat run'ı güvenle bitirir. NodeCoin anında profile yazılır; MonCoin ve kartlar run'a özeldir.

**Savaş (§3).** Hedef: Hero'ya en yakın aktif düşman; Majimon'lar ön sıra (Ön/Tank/Sürü) varken Arka Sıra'ya vuramaz (Backline Focus hariç); Mouse her yere vurur (ön sıra varken Arka Sıra'ya da). Roller ve çarpanları `enemy_roles.json`. Eğriler: `Formulas.hp/dmg/moncoin/nodecoin` (Endless'ta düşman katı `Fe`, coin gerçek kattan). Boss: HP ×`P.boss_hp_mult`, Boss Öfkesi (`P.boss_rage_*`), Dalga Öfkesi (`P.wave_rage_*`), kontrol Stagger kuralı, infaza bağışık, yetenekler hasar bütçesiyle (`boss_abilities.json`).
- Hero: Max HP = round((`P.hero_base_hp` + hero_hp_add) × V(Vitality) × Π(1+hero_hp_pct)); Regen ve Armor tavanlı; alınan hasar `max(P.min_damage_per_hit, …)`; Second Wind; Boss kesiminde tam iyileşme.
- **StatSystem:** `pct` statlar aynı kaynakta toplanır, farklı kaynaklar arasında çarpılır; `add` toplanır, tavan en sonda; `flag` ≥1; `count` tam sayı. Stat sözlüğü `stats.json`.
- Durum etkileri (§3.8) süreleri `params`'ta; vuruştaki kontrol (Knockback, Soak, Root) formun `cc` değeri olasılığıyla tetiklenir. Sapma testi 7: Godot ayrık savaşı `sim.fight`'ın ±%15'i.
- Hasar hattı: ham × krit → direnç (−Shred) → Mark → koşullu kart çarpanları → can. Mouse: (`P.mouse_base_damage` + mouse_dmg_add) × M(L) × çarpanlar, `P.mouse_strike_rate`. **Mouse hedefi (karar 9 Aralık 2026):** alan bonusu yokken tek hedef (imlecin altındaki düşman), ilk `mouse_area_pct` bonusuyla alan (`P.mouse_base_radius_px` × çarpan). Vuruş, ana karakterden çıkan kavisli bir büyüdür: `P.mouse_bolt_s` uçar, hasar varınca işlenir. Bekleme bitmeden yapılan tıklama `P.mouse_click_buffer_s` saklanır, sonra düşer (geç vuruş yok). İsabet yarıçapı = sprite yüksekliğinin yarısı (`Visuals.SPRITE_H`). `M(L)` üssü süreklidir: `pow(2.0, L / 10.0)`. Bölge avantajı `Formulas.region_advantage(F)` (ilerledikçe büyür).
- **Tam Sayı Kuralı (§3.9, karar):** düşman canı, Max HP, Max Stamina yuvarlanır; verilen/alınan her vuruş ve her coin düşümü `CombatSim.whole` (`Formulas.roll_int`: ağırlıklı yuvarlama, en az 1) ile tam sayıdır; DoT, yenilenme ve iyileşme birikimli uygulanır; `P.coin_round_below` altındaki fiyatlar `Formulas.round_coin` ile tam sayıdır.

**Majimon (§4).** 9 temel sınıf (Naji/Normal + 8 element), her birinin Evolved formu; statlar `classes.json`. Birim fiyatı `Formulas.unit_cost(k)` (`k²` terimli; **ordu sınırı yok**, Recruiter Node'ları fiyatı düşürür); sahnede form başına tek sprite + xN sayacı, x3/x6 (`P.stack_tier_*`) ve Evolve hazır (x10) görsel eşikleri; x3'ten itibaren sınıf başına Focus / Spread yaylım anahtarı (`Profile.focus`, toplam hasar aynı). Evolve: Evolve Node'u + `evolve_req` birim + sıradaki birim fiyatı; güç harcanan birimle orantılı (×`P.evolve_power_mult`). Pasifler `passives.json` (sınıf sahnedeyken aktif, Naji'nin yok). Fusion (Act 2): NovajiMon ★ + iki farklı Evolved ★ → 28 tarif (`fusions.json`); Fusion ★ = 3 ağırlıklı yıldız.

**Ekonomi (§5).** MonCoin (float, run içi) · NodeCoin (float, ölümde korunur, Rebirth'te sıfırlanır) · MutateCoin (int, döngüde Boss'un ilk kesimi) · Rebirth Coin (int, kalıcı). Realm Upgrade satırları `upgrade_lines.json`, fiyat `Formulas.upgrade_cost`, toplu alım `upgrade_cost_bulk`, tavan `upgrade_cap`. **Tavan yumuşaktır (Denge v3.1):** alımı durdurmaz, tavanın üstündeki her seviye ek ×`P.upgrade_overcap_growth` pahalıdır (MonCoin'in her zaman bir kullanımı olur). **Harcama algoritması** (otomasyon ve sim aynı): (1) Evolve hazırsa yap, (2) en ucuz aday (Mouse, Vitality, birimler, Güç, Pasif), (3) Fusion en son. Oyunu etkileyen otomasyon anahtarları Realm Auto şeridindedir, Ayarlar'da değil.

**Node ağacı (§6).** Root (MajiMon Awakening) + Health(K)/Attack(D)/Utility(B)/Chance(G) dalları + NajiMon gövdesi (KD) + Stamina gövdesi (KB); 92 Node (`nodes.json`, ızgara `grid`). Üst Node ≥1 seviye şartı; fiyat `costs[L-1]` (hesaplanmaz); MC Node'ları 1 MC. Yalnızca run dışında alınır; respec ücretsiz; 5 şablon. İlk Node'lar 1–2 NC ve düz bonus verir. **Prolog:** yeni profilde ilk Revive önce ara sahneyi oynatır, sonra sıradan bir ilk run başlar (LunaMon baştan yanımızda); run bitmeden Node ekranı açılmaz; ilk run Root fiyatını garanti eder.

**Rebirth / Endless / Kartlar (§7–9).** **Kat sınırı yalnızca F100 (Act 1 sonu) ve F200'dedir (Act 2 sonu; karar 9 Aralık 2026):** `Formulas.max_floor` R0'da F100, sonra F200, Crown ile F999. Act 2'de `Gate(R)` = 100 + 10R ve üstündeki basamak Boss'ları (F110…F190) run'ı durdurmaz, birer **Rebirth hakkı** biriktirir (`Formulas.rebirth_rights`); Rebirth hakların hepsini birden kullanır (R ve RC o kadar artar, tek sıfırlama); F200'de bekleyen haklar sıfırlamasız işlenir. Rebirth ×`P.rebirth_moncoin_mult`^R MonCoin, ×`P.rebirth_nodecoin_mult`^R NodeCoin, basamak başına +RC. F200 = Crown → Endless; bölgeler döngüsel, Eternal Ascension düşman katını düşürür (taban `P.endless_enemy_floor_min`; Crown `P.crown_ascension` seviye verir), tavanlar esner, F999 final. Kart hakkı her `P.card_every_floors` katta birikir (Boss'tan bağımsız); ekran yalnızca **Select Card** ile açılır, oyunu durdurur; Auto-Pick Cards en yüksek nadirliği seçer. 42 kart, nadirlik ağırlıkları `cards.json`.

**UI ve görsel (§12–13).** Ekranlar: Ana Menü, Realm (HUD + sağ panel Upgrade/MajiMon/Fusion + Auto şeridi), Card Pick, Özet, Node Tree, Rebirth, Settings. Dünya Realm alanını (900×720) doldurur, ölçek tek ayar `Visuals.WORLD_SCALE` (§18); arayüz 1280×720 `canvas_items`, stil `Majimon UI UX Referans Tasarımları.html` (TECHNICAL §4.11; Fredoka + Nunito, `UiTheme`). **Görseller (§13, karar 9 Aralık 2026):** kullanıcının `Majimon Character & Maps/` klasörü yalnızca **konsepttir**; oyuna giren her görsel önce **PixelLab** ile pixel art'a çevrilir (`tools/art_import.py`, TECHNICAL §4.12) ve PixelLab hesabına da kaydedilir (Objects / Maps / galeri). Görsel `res://art/<tür>/<id>.png` yolundan gelir, dosya yoksa şekil çizilir (renk = element, şekil = rol); çarpışma boyutu görselden bağımsız. **Dış çizgi düzeltmesi (karar 9 Aralık 2026):** her karakter görseli (sprite, 8 yön, animasyon kareleri) `tools/art_outline.py` kuralından geçer: yarı saydam pikseller ve koyu çizginin dışına yapışmış açık pikseller silinir, kenar tek dış çizgi rengine boyanır (kontrol: kenarda tam 1 renk, 0 yarı saydam); hat bunu her üretimde uygular, PixelLab hesabına `outline-push` kaydeder; kartlar, haritalar, partiküller ve efektler kapsam dışıdır. **Yön:** ordu (ana karakter, LunaMon, Majimon, Fusion) sağa, düşmanlar sola bakar; her parti denetim sayfasında gözle doğrulanır (`art_flip.json`). Şimdilik tek yön. **Animasyonlu olanlar:** ana karakter, 18 Majimon formu, LunaMon ve Act 1'in 50 canavarı (PixelLab Character; kareler `tools/art_raw/<anahtar>_character/`, tarif `tools/art_anims.json`, sayfalar `game/art/<tür>/anim/<kimlik>_<klip>.png`, klip seçimi `UnitAnim`, TECHNICAL §4.15): ordu ana karakterin temposuyla durur / yürür / koşar ve atışta saldırı klibini oynar; canavar yola bağlı adımlarla yürür, vuruş anına oturan saldırı klibini oynar, ölünce yıkılıp dağılır (**düz ölüm**, karar 9 Aralık 2026: ölüm klibinde vuruş efekti olmaz, `art_anims.json` `death_from`); Boss ayrıca durma ve yetenek klibi oynar. Fusion ve Act 2 canavarları tek karedir. **Vuruş ve skill efektleri** (karar 9 Aralık 2026; PixelLab VFX aracı → My effects, tarif `tools/art_vfx.json`, sayfalar `game/art/vfx/`, TECHNICAL §4.16): temel saldırının efekti canavarın üstünde oynar ve onu izler, skill'in efekti vurulan alanda oynar; Evolved / Fusion ve Boss'ta bir boy büyüktür. **Ana karakter** (gözleri yeşil, `tools/art_hero.py`; PixelLab Character "Hero"; sayfalar `game/art/hero/anim/`, klip tablosu `Visuals.HERO_ANIMS`, seçim `HeroAnim`, TECHNICAL §4.14): savaşta durur, dalga arasında yürür, kat geçişinde koşar; harita bu tempoyla akar. Harita = üç katman (zemin karosu, üst şerit, alt ön plan şeridi), hepsi sola akar; üstüne bölgeye özel **atmosfer partikülleri** (`Atmosphere`, `art/fx/`, VFX ayarıyla ölçeklenir) ve her gövdenin altına hafif bir **yer gölgesi** (`Visuals.draw_shadow`) gelir. Kart görselinde yazı olmaz; ad, açıklama ve nadirlik `tr()` ile yazılır. Sprite boyutları `Visuals.SPRITE_H`, dünya `Visuals.RENDER_SCALE` katı çözünürlükte çizilir. **Kamera (karar 9 Aralık 2026):** düşmanlar 7'den fazla şerit kullanınca görüş uzaklaşır (en çok ×0,67) ve yavaşça geri gelir; kamera yalnızca görüntüdür, simülasyon mesafeleri değişmez (`CombatSim.far_stretch`, TECHNICAL §4.13). Oyunun kendi imleci vardır (`art/ui/cursor.png`, PixelLab). Node ağacında çift tıklama satın alır; karolar durumuna göre açıkça ayrılır (alınabilir: parlak çerçeve + ok balonu + nabız; coin yetmiyor: gri + kırmızı fiyat; fullenmiş: altın karo + MAX; kilitli: kilit; seçili: beyaz halka; `node_tree_screen.gd::look`). **Menü akışı (karar 9 Aralık 2026):** Esc oyun menüsünü açar (run'da Pause: Resume / Settings / Retreat / Main Menu; run dışında Back / Settings / Main Menu; `main.gd::esc_action`), Node Tree'de dişli düğmesi aynı menüyü açar, Ana Menü'de Node Tree düğmesi vardır. Sağ panel sekmeleri geniş adlı bölmelerdir (tuş numarası yazmaz, bekleyen alımda altın nokta); HUD Retreat iki tıklama ister.

**Teknik (§14–15).** Autoload sırası ve dosya yerleşimi TECHNICAL §4.1–4.2. Sabit 60 Hz `_physics_process`, savaş adım sırası GDD §15.4. Kayıt atomik, kat başından devam. Kodlama sırası (§15.7): 1 GameData+Formulas+testler → 2 Realm → 3 ölüm/Node/Momentum Climb → 4 ordu → 5 Boss+kartlar → 6 kayıt+Prolog → 7 Rebirth+Fusion → 8 Endless → 9 Steam/cila.

## Belge sistemi

| Belge | Görev |
|---|---|
| `docs/CODE_MAP.md` | **OTOMATİK.** Dosya → sembol → satır aralığı; eylem dizini; GDD bölüm satırları. Elle düzenlenmez. |
| `docs/TECHNICAL.md` | Tam teknik dokümantasyon: mimari, hat, sözleşmeler, kurallar, §7 eylem dizini (elle) |
| `docs/CHANGELOG.md` | Değişiklik günlüğü, en yeni üstte (elle) |
| `GDD & Balance/Majimon_GDD_v2.0.md` | Tasarım. Kaynağı `tools/gdd_src/*.md`; GDD dosyası üretilir. |

## Bir şey yapmadan ÖNCE

1. `grep -n "<anahtar>" docs/CODE_MAP.md` ile sembolün dosyasını ve satır aralığını bul. Yalnızca o aralığı oku (`Read` offset/limit).
2. İş türüne göre `docs/TECHNICAL.md` §7'deki eylem dizinine ve ilgili bölüme bak.
3. GDD'den yalnızca gereken bölümü oku; satır aralığı CODE_MAP §5'tedir.
4. `content.py`, `sim.py`, GDD md ve `build_excel.py` büyük dosyalardır; **baştan sona okunmaz.**

## Bir şey yaptıktan SONRA

1. CODE_MAP'i hook yeniden üretir (`.claude/settings.json`). Hook hata bildirirse (kırık referans, ayrıştırma hatası) hemen düzelt. Elle üretmek için: `python3 tools/build_map.py`.
2. Mimari, veri şekli, akış, kural ya da dosya görevi değiştiyse `docs/TECHNICAL.md` ilgili bölümünü güncelle. Yeni ya da yeniden adlandırılan sembolün §7 referansını ekle veya düzelt.
3. `docs/CHANGELOG.md` en üstüne bir girdi ekle: tarih, ne değişti, neden, hangi dosyalar.
4. `content.py`, `sim.py` ya da `gdd_src` değiştiyse üretim hattını çalıştır (TECHNICAL §2.2). `python tools/crosscheck.py` tüm kontrollerden geçmeli.
5. Yeni kullanıcı kararı GDD §18'e (`tools/gdd_src/18_kararlar.md`) yazılır.

## Komutlar (ayrıntı: TECHNICAL §2.2, §9)

```bash
cd tools
# Tam hat (content.py / sim.py değişince; sırası önemli, her adım öncekinin çıktısını okur)
python3 sim_report.py && python3 build_gdd.py && node md2docx.js \
  && zip -d "../GDD & Balance/Majimon_GDD_v2.0.docx" '*/' ; python3 build_excel.py \
  && python3 export_json.py && python3 build_map.py && python3 crosscheck.py
# Yalnızca gdd_src değiştiyse: build_gdd → md2docx → zip -d → build_map → crosscheck
# Yalnızca metin değiştiyse: sim_report hariç tam hat
python3 crosscheck.py          # "SONUÇ: N kontrolün hepsi geçti" olmalı
python3 build_map.py --check  # CODE_MAP güncel mi, TECHNICAL referansları çözülüyor mu
python3 analyze.py 1           # hızlı pacing kontrolü (Boss başına run)
python3 playtest.py 4          # oyuncu tipi testi: 8 Node alım alışkanlığı × 4 tohum (tıkanma, alımsız süre)
# Görsel hattı (TECHNICAL §4.12): upload → unzoom → fetch → process → sheet (yön denetimi) → maps → library
python3 art_import.py process && python3 art_import.py maps   # ham çıktılardan game/art'ı yeniden üretir (hak harcamaz)
python3 art_import.py vfx-fetch && python3 art_import.py vfx   # vuruş / skill efektleri: My effects dışa aktarımı -> game/art/vfx
python3 art_import.py outline-push && python3 art_import.py outline-check   # dış çizgi düzeltmesini PixelLab hesabına kaydet + kontrol tablosu
```

Godot testleri (eklentisiz; tüm formül vektörleri + NumberFormat; çıkış kodu 0 = geçti):

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game res://tests/run_tests.tscn
# tek süit: ... -- --only=stamina,soft_cap
# gerçek motorda bot oyunu (rapor): ... -- --only=playtest --seeds=1 --hours=40 --until=crown [--policy=random] [--runs]
```

`export_json.py` önce doğrular; sorun varsa hiçbir şey yazmaz; sonunda `game/` altına kopyalar.

## Kesin kurallar

- **Tek veri kaynağı:** her sayı, id ve oyun metni `tools/content.py`'dedir. GDD md/docx, Excel ve `godot_data/` ÜRETİLİR; elle düzenlenmez.
- **Oyun yalnızca İngilizce:** oyuncuya görünen metin yalnızca `content.py` §11'de bulunur ve Godot'ta `tr()` ile gelir. `.gd`/`.tscn` içinde sabit oyuncu metni olmaz. İzinli ASCII dışı semboller: `★×→–—…·`.
- **Formül sırası:** önce `sim.py` → hat → test vektörleri → en son Godot. Godot formülleri `test_vectors.json` ile birebir aynıdır (1e-9).
- **Kullanıcı kararları kesindir** (GDD §18): GDScript; kat başından devam; Revive her zaman F1'den (Momentum Climb: Boss Pass + Blitz, checkpoint/Stipend yok); yıldızlar toplamsal (Fusion ★ = 3); float + F999 tavanı; Merge Mastery orantılı; Hero Vitality; **Denge v3 (8 Aralık 2026):** Stamina run saati, Tam Sayı Kuralı, ilk Node'lar 1–2 NC, önce hikâye sonra savaş, LunaMon baştan yanımızda, ipuçları savaş alanını kapatmaz. **8 Aralık 2026 (2):** oyuncu 2–3 dk boyunca alımsız kalmamalı; denge oyuncu tipleriyle (mantıklı / mantıksız Node alan) sınanır; kayıtlar `Majimon` klasöründe; F12 test profili kaydedilmez. Değiştirmeden önce kullanıcıya sor.
- **Pacing kabulü (`content.TARGETS`, GDD §16.2):** ilk run ~20 sn; ilk Boss 12–35 dk; run'ların hemen hepsinde ≥ 1 Node; Rekor Boss'a yeniden tırmanış medyanı ≤ 5 dk; Act 1 4.5–7.5 sa, F200 10–16 sa, Endless 7–14 sa (sim saati); **run içinde alımsız süre ≤ `idle_seconds_max` (2 dk), en uzun run ≤ `run_minutes_max` (30 dk; Act 2'de `run_minutes_max_act2`, 36 dk)**. "Normal Boss ≤ 3 run" ölçütü yok (kullanıcı: run sayısı şimdilik böyle kalsın). Denge değişince `playtest.py` de çalıştırılır.
- **Görseller:** konsept PNG'ler oyuna doğrudan girmez; `game/art/` ÜRETİLİR (`tools/art_import.py`), elle düzenlenmez. PixelLab anahtarı depoya yazılmaz. **9 Aralık 2026 (5):** dış çizgi düzeltmesi her karakter görseline uygulanır; yeni karakter referans değiştirilmeden, v3 + 8 yön + low top-down ile üretilir; PixelLab'in görsel araçları (reduce_colors, image_to_pixelart vb.) kullanılmaz, görsel işlemleri yerelde yapılır; hiçbir karakter sorulmadan silinmez. Yeni kullanıcı kararları (9 Aralık 2026): PixelLab ile üretim, üretim sırası, tek yön ve animasyonsuz, "Detaylı" sprite, üç katmanlı harita, yazısız kart, PixelLab kütüphanesi, bakış yönü; **9 Aralık 2026 (4):** Act 2'de kat sınırı yok, biriken Rebirth hakları, F999 finali kalır; **9 Aralık 2026 (3):** ana karakter animasyonları (yalnızca bakış yönü), run bitişinde kısa es + yazı + bitişe özel animasyon, Revive esi; **9 Aralık 2026 (2):** Mouse önce tek hedef sonra alan, ana karakterden kavisli büyü, geç vuruşsuz tıklama, Sürü ayrı noktalardan, uzaklaşan kamera, Node'da çift tıklama, oyuna özel imleç (GDD §18.1).
- **Godot:** `Formulas` ve `NumberFormat` statik `class_name`'dir, autoload değildir. Dosya adları `snake_case.gd`. Her üst seviye tanımın üstünde `##` İngilizce tek satır özet bulunur (CODE_MAP bunu okur). Ayrıntılar TECHNICAL §4 ve §8'de.

## Ortam

- Python araçları: `openpyxl`, `python-docx`, `formulas` (`tools/requirements.txt`). Node: npm `docx`. `build_map.py` yalnızca standart kütüphaneyle çalışır.
- Godot projesi `game/` (Godot 4.7; CLI `/Applications/Godot.app/Contents/MacOS/Godot`). `export_json.py` `godot_data/` içeriğini oraya kopyalar (TECHNICAL §6).
- Bu makinede `python` yok; komutlar `python3` ile çalıştırılır.

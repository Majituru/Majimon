# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Majimon — Çalışma Kuralları (Claude bunu her oturumda okur)

Majimon: Godot 4 (GDScript) ile yapılan 2D elemental-fusion roguelite incremental. Tasarım GDD v2.0'da, denge `tools/content.py`'de.
Kullanıcı Türkçe konuşur; yanıtlar ve belgeler Türkçedir. **Oyunun kendisi yalnızca İngilizcedir.**

## GDD özeti (oyun kuralları buradan izlenir)

Sayı yazılmaz; değer `params.json` anahtarıyla (`P.x`) ya da veri dosyasıyla anılır. Ayrıntı için GDD §X'e bak, satır aralığı `docs/CODE_MAP.md` §5'te. Özet ile GDD çelişirse GDD geçerlidir ve özet düzeltilir.

**Kimlik (§1).** 2D pixel top-down elemental-fusion roguelite incremental. Steam/PC, offline kazanç yok, refleks/dodge yok (savaş DPS check), sahnede her formdan tek sprite (güç xN sayaç ve ★ ile gösterilir). Sütunlar: hemen her ölümde ≥1 Node, normal Boss ≤ 3 run, sürtünmesiz otomasyon, Act 1'de Rebirth/Fusion spoiler'ı yok.

**Döngü (§2).** Mikro: sağdan gelen dalgalar, Mouse + Majimon ordusu, sağ panelden alım. Mezo: `P.waves_per_floor` dalga = 1 kat, her `P.boss_every` katta Region Boss, her `P.milestone_every` katta Milestone Boss (Faz 2). Can 0 → run biter → Özet → Node ağacı → **Revive** (Start/Play butonu yok). Makro: kapı Boss'u → Rebirth → Act 2 (F101–200) → Endless (F201–F999).
- Dalga yuvası = `P.wave_base_slots` + Wave Density; rol `WAVE_PATTERN[(w + 3·i) mod 10]`, rol açılış katından önce Ön Sıra; Sürü yuvası `P.swarm_group_size` kişi. Yuvalar `P.slot_stagger_s` arayla `P.spawn_distance_px` uzaktan doğar; sahne boşsa beklemeden doğar. Dalga arası `P.wave_gap_s` (Continuous Wave: `P.continuous_wave_gap_s`).
- Boss sonrası sıra: coin (×`P.boss_coin_mult`, Milestone ek) → döngüde ilk kesimse MutateCoin → can %100 → Rekor Boss güncelle → bölge değişir.
- **Momentum Climb (§2.4, karar):** Revive her zaman F1, 0 Majimon, 0 MonCoin. Rekor Boss B'ye göre üç bölge: **Blitz** (F1…B−Cruise: 10 dalga birlikte, düşmanlar hasar vermez, Boss Pass; Overrun ile kat anında düşer; `P.blitz_guard_s` içinde bitmezse kalanlar normal ve hasarlı gelir), **Cruise** (B−Cruise+1…B: normal savaş, kısa aralar, Trail Memory ile az dalga ama katın coin'i aynı, Boss Pass), **New Ground** (B+1…: normal). Cruise uzunluğu `Formulas.blitz_last_floor`. Boss Pass ödülleri verir (MC hariç).
- Ölüm yalnızca Hero canı 0 olunca; Majimon'lar hasar almaz. Retreat run'ı güvenle bitirir. NodeCoin anında profile yazılır; MonCoin ve kartlar run'a özeldir.

**Savaş (§3).** Hedef: Hero'ya en yakın aktif düşman; Majimon'lar ön sıra (Ön/Tank/Sürü) varken Arka Sıra'ya vuramaz (Backline Focus hariç); Mouse her yere vurur (alan). Roller ve çarpanları `enemy_roles.json`. Eğriler: `Formulas.hp/dmg/moncoin/nodecoin` (Endless'ta düşman katı `Fe`, coin gerçek kattan). Boss: HP ×`P.boss_hp_mult`, Boss Öfkesi (`P.boss_rage_*`), Dalga Öfkesi (`P.wave_rage_*`), kontrol Stagger kuralı, infaza bağışık, yetenekler hasar bütçesiyle (`boss_abilities.json`).
- Hero: Max HP = `P.hero_base_hp` × V(Vitality) × Π(1+hero_hp_pct); Regen ve Armor tavanlı; alınan hasar `max(P.min_damage_per_hit, …)`; Second Wind; Boss kesiminde tam iyileşme.
- **StatSystem:** `pct` statlar aynı kaynakta toplanır, farklı kaynaklar arasında çarpılır; `add` toplanır, tavan en sonda; `flag` ≥1; `count` tam sayı. Stat sözlüğü `stats.json`.
- Durum etkileri (§3.8) süreleri `params`'ta; vuruştaki kontrol (Knockback, Soak, Root) formun `cc` değeri olasılığıyla tetiklenir. Sapma testi 7: Godot ayrık savaşı `sim.fight`'ın ±%15'i.
- Hasar hattı: ham × krit → direnç (−Shred) → Mark → koşullu kart çarpanları → can. Mouse: `P.mouse_base_damage` × M(L) × çarpanlar, `P.mouse_strike_rate`, yarıçap `P.mouse_base_radius_px`. `M(L)` üssü süreklidir: `pow(2.0, L / 10.0)`.

**Majimon (§4).** 9 temel sınıf (Naji/Normal + 8 element), her birinin Evolved formu; statlar `classes.json`. Birim fiyatı `Formulas.unit_cost(k)` (`k²` terimli; **ordu sınırı yok**, Recruiter Node'ları fiyatı düşürür); sahnede form başına tek sprite + xN sayacı, x3/x6 (`P.stack_tier_*`) ve Evolve hazır (x10) görsel eşikleri; x3'ten itibaren sınıf başına Focus / Spread yaylım anahtarı (`Profile.focus`, toplam hasar aynı). Evolve: Evolve Node'u + `evolve_req` birim + sıradaki birim fiyatı; güç harcanan birimle orantılı (×`P.evolve_power_mult`). Pasifler `passives.json` (sınıf sahnedeyken aktif, Naji'nin yok). Fusion (Act 2): NovajiMon ★ + iki farklı Evolved ★ → 28 tarif (`fusions.json`); Fusion ★ = 3 ağırlıklı yıldız.

**Ekonomi (§5).** MonCoin (float, run içi) · NodeCoin (float, ölümde korunur, Rebirth'te sıfırlanır) · MutateCoin (int, döngüde Boss'un ilk kesimi) · Rebirth Coin (int, kalıcı). Realm Upgrade satırları `upgrade_lines.json`, fiyat `Formulas.upgrade_cost`, toplu alım `upgrade_cost_bulk`, tavan `upgrade_cap`. **Harcama algoritması** (otomasyon ve sim aynı): (1) Evolve hazırsa yap, (2) en ucuz aday (Mouse, Vitality, birimler, Güç, Pasif), (3) Fusion en son. Oyunu etkileyen otomasyon anahtarları Realm Auto şeridindedir, Ayarlar'da değil.

**Node ağacı (§6).** Root (MajiMon Awakening) + Health(K)/Attack(D)/Utility(B)/Chance(G) dalları + NajiMon gövdesi; 79 Node (`nodes.json`, ızgara `grid`). Üst Node ≥1 seviye şartı; fiyat `costs[L-1]` (hesaplanmaz); MC Node'ları 1 MC. Yalnızca run dışında alınır; respec ücretsiz; 5 şablon. İlk run **Prolog**: `P.prologue_kills` kesim ya da `P.prologue_seconds` → Root alınır.

**Rebirth / Endless / Kartlar (§7–9).** Kapı `Gate(R)`, kat tavanı `max_floor(R)`; Rebirth ×`P.rebirth_moncoin_mult`^R MonCoin, ×`P.rebirth_nodecoin_mult`^R NodeCoin, +RC. F200 = Crown → Endless; bölgeler döngüsel, Eternal Ascension düşman katını düşürür, tavanlar esner, F999 final. Kart hakkı her `P.card_every_floors` katta birikir (Boss'tan bağımsız); ekran yalnızca **Select Card** ile açılır, oyunu durdurur; Auto-Pick Cards en yüksek nadirliği seçer. 42 kart, nadirlik ağırlıkları `cards.json`.

**UI ve görsel (§12–13).** Ekranlar: Ana Menü, Realm (HUD + sağ panel Upgrade/MajiMon/Fusion + Auto şeridi), Card Pick, Özet, Node Tree, Rebirth, Settings. Dünya Realm alanını (900×720) doldurur, ölçek tek ayar `Visuals.WORLD_SCALE` (§18); arayüz 1280×720 `canvas_items`, stil `Majimon UI UX Referans Tasarımları.html` (TECHNICAL §4.11; Fredoka + Nunito, `UiTheme`). **Şimdilik görseller basit şekil:** renk = element, şekil = rol (Ön kare, Tank büyük kare, Arka üçgen, Sürü küçük daire, Boss büyük şekil); görsel yolu veriden gelir, dosya yoksa şekil çizilir; çarpışma boyutu görselden bağımsız.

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
```

Godot testleri (eklentisiz; tüm formül vektörleri + NumberFormat; çıkış kodu 0 = geçti):

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game res://tests/run_tests.tscn
```

`export_json.py` önce doğrular; sorun varsa hiçbir şey yazmaz; sonunda `game/` altına kopyalar.

## Kesin kurallar

- **Tek veri kaynağı:** her sayı, id ve oyun metni `tools/content.py`'dedir. GDD md/docx, Excel ve `godot_data/` ÜRETİLİR; elle düzenlenmez.
- **Oyun yalnızca İngilizce:** oyuncuya görünen metin yalnızca `content.py` §11'de bulunur ve Godot'ta `tr()` ile gelir. `.gd`/`.tscn` içinde sabit oyuncu metni olmaz. İzinli ASCII dışı semboller: `★×→–—…·`.
- **Formül sırası:** önce `sim.py` → hat → test vektörleri → en son Godot. Godot formülleri `test_vectors.json` ile birebir aynıdır (1e-9).
- **Kullanıcı kararları kesindir** (GDD §18): GDScript; kat başından devam; Revive her zaman F1'den (Momentum Climb: Boss Pass + Blitz, checkpoint/Stipend yok); yıldızlar toplamsal (Fusion ★ = 3); float + F999 tavanı; Merge Mastery orantılı; Hero Vitality. Değiştirmeden önce kullanıcıya sor.
- **Pacing kabulü:** normal Boss için ≤ 3 run (ortalama ~1.4), ölümlerin hemen hepsinde ≥ 1 Node, Rekor Boss'a yeniden tırmanış medyanı ≤ 5 dk.
- **Godot:** `Formulas` ve `NumberFormat` statik `class_name`'dir, autoload değildir. Dosya adları `snake_case.gd`. Her üst seviye tanımın üstünde `##` İngilizce tek satır özet bulunur (CODE_MAP bunu okur). Ayrıntılar TECHNICAL §4 ve §8'de.

## Ortam

- Python araçları: `openpyxl`, `python-docx`, `formulas` (`tools/requirements.txt`). Node: npm `docx`. `build_map.py` yalnızca standart kütüphaneyle çalışır.
- Godot projesi `game/` (Godot 4.7; CLI `/Applications/Godot.app/Contents/MacOS/Godot`). `export_json.py` `godot_data/` içeriğini oraya kopyalar (TECHNICAL §6).
- Bu makinede `python` yok; komutlar `python3` ile çalıştırılır.

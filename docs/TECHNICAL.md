# Majimon — Teknik Dokümantasyon

> Projenin teknik başvuru belgesidir. Elle yazılır ve her değişiklikte güncellenir (§10).
> **Ne yazar:** mimari, veri akışı, sözleşmeler, kurallar ve "hangi iş hangi kodda" dizini (§7).
> **Ne yazmaz:** oyun tasarımı (→ GDD v2.0) ve satır numaraları (→ `docs/CODE_MAP.md`, otomatik üretilir).
> Bu belgedeki `` `dosya::sembol` `` referansları `tools/build_map.py` tarafından doğrulanır; kırık referans hata verir.

İçindekiler: 0. Hızlı bakış · 1. Depo düzeni · 2. Tek kaynak ve üretim hattı · 3. tools/ modülleri · 4. Godot mimarisi ·
5. Formül referansı · 6. Veri sözleşmeleri · 7. Eylem dizini · 8. Kodlama kuralları · 9. Test ve doğrulama ·
10. Belge bakımı · 11. Açık işler

---

## 0. Hızlı bakış

**Oyun:** Majimon. 2D pixel-art, top-down, elemental-fusion roguelite incremental. 200 kat hikâye, F201–F999 arası Endless.
**Motor:** Godot 4.3+ ve GDScript (statik tipli). Hedef platform Steam (Windows, Linux, Steam Deck).
**Dil:** oyuncunun gördüğü her metin **yalnızca İngilizce**dir. Tasarım belgeleri ve bu belge Türkçedir.

| Katman | Durum | Nerede |
|---|---|---|
| Tasarım: GDD v2.0 ve Balance v2.0 | Tamamlandı. Denge donduruldu (simülasyonla doğrulandı). | `GDD & Balance/` |
| Oyun verisi (şema 2.0) | Tamamlandı. 14 JSON, `strings.csv` (840 anahtar), 804 test vektörü | `godot_data/` |
| Üretim ve denetim araçları | Tamamlandı. `crosscheck.py` tüm kontrollerden geçiyor. | `tools/` |
| Kod haritası, teknik belge, değişiklik günlüğü | Kuruldu | `docs/`, `CLAUDE.md` |
| **Godot projesi** | **Başlamadı.** Plan §4'te, kodlama sırası §4.9'da. | `game/` (oluşturulacak) |

**Nereden başlanır:**

| Soru | Bak |
|---|---|
| X işi hangi dosyada, hangi satırlarda? | `docs/CODE_MAP.md` §1 (eylem dizini) ve §3–§4 (sembol tabloları) |
| Bir GDD bölümü GDD md'de hangi satırlarda? | `docs/CODE_MAP.md` §5 |
| Bir sayı nereden geliyor? | §2 ve §6: her sayı `tools/content.py`'den gelir |
| Godot'ta bir sistem nasıl kurulacak? | §4 ve GDD §14–§15 |
| Ne değişti, neden? | `docs/CHANGELOG.md` |
| Kullanıcı kararları | GDD §18 (`tools/gdd_src/18_kararlar.md`) |

---

## 1. Depo düzeni

```
MajiMon-Planing/
├── CLAUDE.md                  Çalışma kuralları (Claude her oturumda otomatik okur)
├── .claude/settings.json      Hook: her Edit/Write sonrası build_map.py (CODE_MAP güncel kalır)
├── docs/
│   ├── TECHNICAL.md           Bu belge (elle)
│   ├── CODE_MAP.md            Dosya → sembol → satır aralığı haritası (OTOMATİK)
│   └── CHANGELOG.md           Değişiklik günlüğü, en yeni üstte (elle)
├── GDD & Balance/
│   ├── Majimon_GDD_v2.0.md / .docx        ÜRETİLİR (build_gdd.py, md2docx.js)
│   ├── Majimon_Balance_v2.0.xlsx          ÜRETİLİR (build_excel.py)
│   └── (v1 GDD docx, inceleme PDF'i, Sayisal_Denge_Modeli.xlsx)   ARŞİV, değişmez; build_gdd v1 metnini okur
├── godot_data/                ÜRETİLİR (export_json.py); Godot'a kopyalanır (§6)
│   ├── *.json, test_vectors.json, achievements.json
│   └── i18n/strings.csv
├── tools/                     Python/Node araçları (§3)
│   ├── content.py             TEK VERİ KAYNAĞI
│   ├── sim.py                 Referans uygulama (denge simülatörü; Godot formülleri bunu birebir izler)
│   ├── gdd_src/00–21_*.md     GDD metin kaynakları ({{P:..}} {{X:..}} {{T:..}} {{V1:..}} yer tutucularıyla)
│   ├── content_levels.json    ÜRETİLİR (calibrate.py): Node seviyelerinin hedef katları
│   ├── sim_results.json       ÜRETİLİR (sim_report.py)
│   ├── gdd_blocks.json        ÜRETİLİR (build_gdd.py → md2docx.js ara dosyası)
│   └── PROGRESS.md            v2.0 teslim özeti ve dondurulmuş denge sonuçları
└── game/                      Godot projesi (= res://), HENÜZ YOK (§4.1)
```

---

## 2. Tek veri kaynağı ve üretim hattı

**Kural:** oyundaki her sayı, id ve İngilizce metin yalnızca `tools/content.py`'de tanımlanır. GDD, Excel ve `godot_data`
bundan üretilir. Bir değeri başka bir yerde elle değiştirmek yasaktır; bir sonraki üretimde kaybolur ve `crosscheck.py` yakalar.

### 2.1. Kim neyi üretir

| Dosya | Tür | Üretici / sahibi |
|---|---|---|
| `tools/content.py` | **ELLE** | Tek kaynak: parametreler, içerik, metinler |
| `tools/sim.py` | **ELLE** | Formüllerin referans uygulaması ve simülasyon |
| `tools/gdd_src/*.md` | **ELLE** | GDD düzyazısı ve yer tutucular |
| `tools/content_levels.json` | ÜRETİLİR | `calibrate.py` (yalnızca Node seviye dağılımı yeniden ayarlanırken çalıştırılır) |
| `tools/sim_results.json` | ÜRETİLİR | `sim_report.py` |
| `GDD & Balance/Majimon_GDD_v2.0.md` ve `tools/gdd_blocks.json` | ÜRETİLİR | `build_gdd.py` |
| `GDD & Balance/Majimon_GDD_v2.0.docx` | ÜRETİLİR | `md2docx.js` |
| `GDD & Balance/Majimon_Balance_v2.0.xlsx` | ÜRETİLİR | `build_excel.py` |
| `godot_data/**` | ÜRETİLİR | `export_json.py` |
| `docs/CODE_MAP.md` | ÜRETİLİR | `build_map.py` (hook ile otomatik) |
| `docs/TECHNICAL.md`, `docs/CHANGELOG.md`, `CLAUDE.md` | **ELLE** | Her değişiklikte güncellenir (§10) |
| `game/**` (gelecekte) | **ELLE** | `game/data`, `game/i18n` ve `game/tests/test_vectors.json` hariç; bunlar `godot_data`'dan kopyalanır |

### 2.2. Komutlar

Tam hat. `content.py`, `sim.py` ya da `gdd_src` değişince sırayla çalıştırılır; her adım bir öncekinin çıktısını okur:

```bash
cd tools
python sim_report.py        # sim_results.json (6 tohum, birkaç dakika)
python build_gdd.py         # GDD md + gdd_blocks.json
node md2docx.js             # GDD docx (npm 'docx' paketi; NODE_PATH ile)
zip -d "../GDD & Balance/Majimon_GDD_v2.0.docx" '*/'   # klasör girdilerini at (Word uyumu; yoksa hata vermez)
python build_excel.py       # Balance xlsx (+ formül önbelleği)
python export_json.py       # godot_data/ (önce doğrular, sorun varsa hiçbir şey yazmaz)
python3 build_map.py        # docs/CODE_MAP.md (GDD başlıkları ve godot_data şekilleri değişmiş olabilir)
python crosscheck.py        # GDD ↔ Excel ↔ JSON ↔ sim ↔ dil ↔ CODE_MAP denetimi; hepsi geçmeli
```

- Yalnızca `gdd_src/*.md` değiştiyse: `build_gdd.py` → `md2docx.js` → `zip -d` → `build_map.py` → `crosscheck.py` yeterlidir.
- Yalnızca metin (`UI_STRINGS` ve benzerleri) değiştiyse: `build_gdd.py`, `md2docx.js`, `build_excel.py`, `export_json.py`, `build_map.py`, `crosscheck.py`. Simülasyon gerekmez.
- Kod haritası: `python3 tools/build_map.py`. Hook her Edit/Write sonrası zaten çalıştırır. `--check` yalnızca güncelliği denetler.

**Bağımlılıklar** (`tools/requirements.txt`): `openpyxl` (Excel), `python-docx` (crosscheck docx kontrolü), `formulas` (Excel önbelleği; yoksa atlanır).
Node tarafında npm `docx` paketi gerekir. `build_map.py` yalnızca Python standart kütüphanesini kullanır; hook için sistem `python3` yeterlidir.

### 2.3. Değişiklik türüne göre etki

| Değişen | Etkilenir | Zorunlu adım |
|---|---|---|
| `PARAMS` sayısı | sim sonuçları, GDD, Excel, JSON, test vektörleri | Tam hat. Pacing hedefleri (`TARGETS`) tutmalı. |
| Node / kart / sınıf içeriği | Aynı | Tam hat |
| Formül (`sim.py`) | Test vektörleri ve dolayısıyla Godot `Formulas` | Tam hat, sonra Godot `test_formulas.gd` |
| İngilizce metin | GDD §21, Excel `Oyun_Metinleri`, `strings.csv` | Metin hattı (yukarıda) |
| JSON şekli (alan ekleme/silme) | Godot `GameData` | `content.VERSION` ve `GameData` beklentisi, GDD §15.1 tablosu, §6 |

---

## 3. tools/ modülleri

Satır aralıkları için `docs/CODE_MAP.md` §3'e bakın. Burada görev, girdi/çıktı ve önemli kurallar yer alır.

| Modül | Görev | Girdi → Çıktı | Not |
|---|---|---|---|
| `content.py` | Tek veri kaynağı. 11 bölüm: parametreler, roller, sınıflar, Node ağacı, Rebirth, kartlar, Fusion, bölgeler, hedefler, stat sözlüğü, İngilizce metinler. | `content_levels.json` → sözlükler | İçe aktarılınca Node fiyatlarını `` `tools/content.py::apply_level_costs` `` ile üretir. Fiyatlar `round_price` ile yarım-yukarı yuvarlanır. |
| `sim.py` | Referans uygulama: formüller, StatSystem, ordu gücü, dalga/Boss savaşı (dt = 0.1 sn), harcama, kart teklifi, run, Node alımı, Rebirth, tam oyun. | content → profil ve istatistik | Bölüm başlıkları Godot dosya karşılığını yazar (ör. "§ 7) KART TEKLIFI (Godot: CardOffer.gd)"). |
| `sim_report.py` | 6 tohumla dondurulmuş denge raporu, Endless denemesi, Momentum Climb tırmanış tablosu (`climb`) | → `sim_results.json` | GDD ve Excel'deki tüm simülasyon sayıları buradan gelir. |
| `calibrate.py` | Node seviyelerinin hedef katlarını (tf) güç katkısına göre dağıtır | → `content_levels.json` | Yalnızca Node ağacı yeniden dengelenirken çalıştırılır; sonra tam hat. |
| `analyze.py` | Hızlı pacing kontrolü (bölge başına run) | stdout | Geliştirici aracı |
| `build_gdd.py` | GDD md'yi üretir: `gdd_src` yer tutucularını doldurur, v1 docx metnini aktarır, blok JSON çıkarır | gdd_src, content, sim_results, v1 docx → GDD md, `gdd_blocks.json` | Yer tutucular: `{{P:param}}`, `{{X:skaler}}`, `{{T:tablo}}`, `{{V1:başlangıç\|bitiş}}`. Doldurulmamış yer tutucu ya da uygulanamayan `V1_REPLACE` hata verir. |
| `md2docx.js` | Blok JSON'dan Word belgesi | `gdd_blocks.json` → GDD docx | docx-js; tablo genişlikleri içerikten hesaplanır |
| `build_excel.py` | 16 sayfalık Balance Excel (canlı formüllerle) | content, sim_results → xlsx | Formüller `content`'teki formüllerle aynıdır. `inject_cached_values` Excel dışı okuyucular için sonuçları önbelleğe yazar. |
| `export_json.py` | Godot verisi, test vektörleri, başarımlar, `strings.csv`, README | content, sim → `godot_data/` | Önce **doğrular** (bütünlük + İngilizce kuralı), sonra yazar. Test vektörleri sim fonksiyonlarının kendisinden üretilir. |
| `crosscheck.py` | Çapraz denetim: JSON ↔ content, Excel ↔ JSON, GDD ↔ JSON, docx ↔ md, dil kuralı, CODE_MAP güncelliği | → stdout, hata varsa çıkış kodu 1 | `game/project.godot` oluşunca `.gd`/`.tscn` dosyalarında sabit oyuncu metni de arar. |
| `build_map.py` | `docs/CODE_MAP.md` üretir ve bu belgedeki referansları doğrular | tools, game, docs → CODE_MAP | `--quiet` (hook), `--check` (crosscheck). Python için `ast`, GDScript için satır tarayıcı kullanır. |

---

## 4. Godot mimarisi

Tasarım kaynağı GDD §14 (teknik mimari, kayıt, Steam) ve §15'tir (uygulama rehberi, kod örnekleri, testler).
Bu bölüm o bölümlerin uygulanabilir özetidir ve **dosya adı kurallarını** sabitler.

### 4.1. Proje yerleşimi (`game/` = `res://`)

Dosya adları Godot 4 stil rehberine göre `snake_case.gd`, `class_name` ise `PascalCase` yazılır.
GDD'deki `CardOffer.gd` adı = `card_offer.gd` dosyası, içinde `class_name CardOffer`.

```
game/
├── project.godot
├── autoload/        event_bus.gd · game_data.gd · rng.gd · profile.gd · stat_system.gd · save_manager.gd · run_manager.gd · steam_bridge.gd
├── data/            ← godot_data/*.json (test_vectors hariç). ELLE DÜZENLENMEZ.
├── i18n/            ← godot_data/i18n/strings.csv (+ Godot'un ürettiği strings.en.translation)
├── scenes/realm/    realm.tscn · hero.tscn · army_slot.tscn · enemy.tscn · projectile.tscn · damage_number.tscn
├── scenes/ui/       hud · right_panel · card_pick · node_tree_screen · rebirth_screen · summary  (checkpoint seçici yok: Revive doğrudan F1)
├── scripts/combat/  combat_sim.gd · status_effects.gd · boss_ai.gd
├── scripts/systems/ formulas.gd · number_format.gd · card_offer.gd · spending.gd · fusion_table.gd · node_tree.gd · run_state.gd
├── tests/           test_formulas.gd · test_vectors.json (← godot_data) · senaryo testleri (§9.2)
├── test_saves/      R1, R5/F150, Crown/F201 geliştirici kayıtları
└── addons/          test çerçevesi (§11) · godotsteam (GDExtension)
```

### 4.2. Autoload'lar ve statik sınıflar

Proje Ayarları → Autoload sırası (yukarıdan aşağı; her biri yalnızca kendinden önce yüklenenlere dayanır):

| # | Autoload | Dosya | Sorumluluk (GDD §14.2) | Sim karşılığı |
|---|---|---|---|---|
| 1 | `EventBus` | `autoload/event_bus.gd` | Yalnızca sinyaller (§4.5). Durum tutmaz. | — |
| 2 | `GameData` | `autoload/game_data.gd` | `data/*.json` dosyalarını bir kez okur. `P` (params), `roles`, `wave_pattern`, `role_unlock_floor`, `node_by_id`, `card_by_id`, `class_by_id`, `stats`, `passives` indekslerini kurar. Salt okunur. `params.version != "2.0"` ise `push_error` verir ve durur. Int alanlarını `int()` ile çevirir (§6). | content.py sözlükleri |
| 3 | `RNG` | `autoload/rng.gd` | `combat_rng`, `card_rng`, `twin_rng` (`RandomNumberGenerator`). Run başında profil tohumundan türetilir; `state` değerleri kayda yazılır. | `random.Random(seed)` |
| 4 | `Profile` | `autoload/profile.gd` | Kalıcı durum (GDD §14.3 şeması). Tek doğruluk kaynağıdır. | `sim.Profile` |
| 5 | `StatSystem` | `autoload/stat_system.gd` | Kaynaklardan stat toplar. `pct` statlar farklı kaynaklar arasında çarpılır, aynı kaynak içinde toplanır. `mult()`, `add()`. Kaynak değişince "kirli" işaretlenir. | `sim.Stats`, `build_stats` |
| 6 | `SaveManager` | `autoload/save_manager.gd` | Atomik kayıt, `.bak`, sürüm göçü (§4.7) | — |
| 7 | `RunManager` | `autoload/run_manager.gd` | Run durum makinesi (§4.4), `RunState`, savaş adımı çağrısı | `do_run`, `fight` |
| 8 | `SteamBridge` | `autoload/steam_bridge.gd` | GodotSteam sarmalayıcı. Steam yoksa sessizce devre dışı kalır. | — |

**Statik sınıflar (autoload DEĞİL):** `Formulas` (`scripts/systems/formulas.gd`) ve `NumberFormat` (`scripts/systems/number_format.gd`).
Dosyada `class_name` vardır ve yalnızca `static func` bulunur; çağrı `Formulas.hp(F)` biçimindedir.
**Bir script'e hem autoload hem aynı adlı `class_name` verme.** Godot 4 bunu "hides an autoload singleton" hatasıyla reddeder.

### 4.3. Savaş döngüsü (sabit 60 Hz)

- Mantık `_physics_process` içinde çalışır (Physics Ticks = 60). Görsel ara değerleme `_process` içindedir.
- Hızlandırma (×2/×4) yalnızca kare başına adım sayısını artırır; `dt` sabit kalır.
- Adım sırası sabittir (GDD §15.4, 11 adım): doğuş → hareket → hedef sıralaması → Mouse → Majimon → durum etkileri → ölümler/coin → öfke → düşman saldırıları → can → dalga sonu (harcama algoritması).
- Simülatör aynı modeli DPS akışı olarak 0.1 sn adımla hesaplar (`sim.fight`). Godot vuruşları ayrık olay olarak uygular. Ortalama sonuçlar arasındaki fark ±%15'i aşmamalıdır (senaryo testi 7).

### 4.4. Run durum makinesi (`RunManager`)

```
IDLE → [PROLOGUE] → START (F1, 0 MonCoin, B = Rekor Boss)
     → BLITZ (F ≤ blitz_last_floor) | CRUISE_WAVE (F ≤ B) | WAVE(w=0..9)
     → (Boss katı) BOSS_PASS (F ≤ B) | BOSS → BOSS_REWARD
     → (F % card_every_floors == 0) pending_cards += 1   (ekran açılmaz; Select Card)
     → FLOOR_TRANSITION (Blitz 0.3 / Cruise 1 / normal 4 sn, otomatik kayıt, floor_snapshot) → …
     → END (ölüm | Retreat | kapı | Crown | F999) → SUMMARY → NODE_SCREEN / REBIRTH_SCREEN → IDLE
```

- `PROLOGUE`: `Profile.stats.runs == 0` ve Root alınmamışsa çalışır (GDD §6.2).
- Momentum Climb (GDD §2.4): hazırlık durumu yoktur; run F1'den 0 MonCoin ile başlar, ordu harcama algoritmasıyla canlı kurulur.
  - `BLITZ`: katın 10 dalgası `blitz_wave_stagger_s` arayla, ×`blitz_enemy_speed_mult` hızla gelir; düşmanlar **hasar vermez**. Ordunun toplam DPS'i katın toplam canını `blitz_overrun_s` içinde eritiyorsa kat `blitz_overrun_floor_s` sürede düşer. Kat `blitz_guard_s` içinde bitmezse kalan düşmanlar kendi dalgaları hâlinde `WAVE` olarak (hasarlı) gelir; sonraki kat yine Blitz denenir.
  - `CRUISE_WAVE`: `trail_waves(trail_thin)` dalga, dalga arası `cruise_wave_gap_s`; öldürme coin'i × `trail_coin_scale` (katın toplamı korunur).
  - `BOSS_PASS`: bu döngüde kesilmiş Boss savaşılmaz; coin, can %100 ve Endless Ascension yükü verilir (MC/RC verilmez).
- `BOSS_REWARD` sırası sabittir: coin → MC (döngüde ilk kesimse) → Endless RC ve Ascension → can %100 → `boss_killed_cycle` (Rekor Boss) (GDD §15.5).
- **Kart hakları (GDD §9.1):** her `card_every_floors` (10) kat temizlenince `pending_cards` 1 artar; Boss'un kesilmesi ya da geçilmesi fark etmez. Kart seçimi durum makinesinde bir durum **değildir**: `CardPicker` arayüz katmanı Select Card (ya da `K`) ile açılır, oyunu durdurur (`get_tree().paused`), teklifi hak ilk gösterildiğinde üretir ve kaydeder. "Later" kapatır. END'de kalan haklar özete `cards_unpicked` olarak yazılır.
  - **Auto-Pick Cards** (Node `auto_pick_cards`, GDD §9.1): Node alınmış ve Realm Auto şeridindeki anahtar açıksa (`profile.automation.cards`) hak geldiği an `CardOffer.generate()` + `CardOffer.auto_pick()` çalışır: en yüksek nadirlik, eşitlikte en soldaki; Reroll kullanılmaz, Double Card aynı kuralla ikinci kartı alır. `CardPicker` açılmaz, oyun durmaz, Select Card karosu gizlenir, "Auto-picked: {card}" bildirimi 2 sn görünür. Anahtar açılınca bekleyen haklar hemen seçilir. Referans: `tools/sim.py::pick_card_auto`.
  - Sim oyuncusu (`sim.do_run`): Auto-Pick Cards varsa her hak anında ve süresiz seçilir; yoksa normal oyunda hemen, Blitz'te `SIM_CARD_BATCH_BLITZ` (3) hak birikince seçer; süre `CARD_OPEN_S` + hak başına `CARD_PICK_S`. Kartlar hiç seçilmezse Endless F440 civarında takılır (Blitz gücü kartlara dayanıyor).
- Durumlar `enum State` olarak tanımlanır. Geçişler yalnızca `RunManager._enter(state)` içinden yapılır ve her geçiş bir `EventBus` sinyali yayar.

### 4.5. EventBus sinyalleri

Oyun mantığı UI'ya hiç dokunmaz; UI yalnızca bu sinyalleri dinler. Listedeki imzalar ilk yazımda kesinleşir; değişirse bu tablo güncellenir.

| Sinyal | Önerilen imza | Yayan |
|---|---|---|
| `enemy_killed` | `(role: StringName, coins: float, is_boss: bool)` | combat_sim |
| `wave_cleared` | `(floor_num: int, wave: int)` | RunManager |
| `floor_cleared` | `(floor_num: int)` | RunManager |
| `boss_killed` | `(floor_num: int, first_in_cycle: bool)` | RunManager |
| `card_offered` | `(card_ids: Array[StringName], rerolls_left: int)` | RunManager / CardOffer |
| `currency_changed` | `(currency: StringName, value: float)` | Profile / RunState |
| `run_ended` | `(reason: StringName, floor_num: int)` (`reason`: `death`, `retreat`, `gate`, `crown`, `f999`) | RunManager |
| `rebirth_done` | `(rebirths: int)` | Profile |

### 4.6. Sayılar

- `float` (64 bit): MonCoin, NodeCoin, HP, hasar, fiyatlar. `int`: MC, RC, seviyeler, katlar, Ascension, sayaçlar.
- En büyük değerler F999'da ~10^105'tir. 64 bit float yeterlidir; BigNumber sınıfı **kullanılmaz**. Kat tavanı F999'dur.
- Satın alma kontrolü yalnızca `Formulas.can_afford(balance, price)` ile yapılır (`balance >= price * (1 - 1e-9)`). Satın alma sonrası `balance = max(0.0, balance - price)`.
- Node fiyatı hesaplanmaz; `nodes.json` → `costs[L-1]` okunur.
- Gösterim yalnızca `NumberFormat` ile yapılır (GDD §12.3; Python karşılığı `build_gdd.num`).
- GDScript tuzakları:
  - `JSON.parse_string()` tüm sayıları float döndürür; int alanlar `int()` ile çevrilir.
  - `int / int` tam sayı bölmesidir (`region_index` bunu kasıtlı kullanır). Diğer yerlerde `float()` kullanılır.
  - Değişkene `floor` adı verilmez; yerleşik fonksiyonu gölgeler. `floor_num` ya da `F` kullanılır.

### 4.7. Kayıt (GDD §14.3)

- `user://save_{0..2}.json`. Yazma sırası: `.tmp` yaz ve kapat → eski `.json`'ı `.bak` yap (hedef varsa önce sil) → `.tmp`'yi `.json` yap. Okuma başarısız olursa `.bak` yüklenir.
- Float'lar tam hassasiyetle yazılır: `JSON.stringify(data, "", true, true)`.
- Kayıt şunları içerir: `save_version` (göç için), run sürerken `floor_snapshot`, `nc_floor_earned_at_snapshot`, `pending_offer` ve RNG durumları.
- Yarıda bırakılan run kat başından devam eder. O katta kazanılan NC/MC anında profile yazılır; aynı kat tekrar oynanınca NC iki kez verilmez.
- Kayıt tetikleyicileri: kat geçişi, Boss ödülü, kart hakkının doğması, kart teklifi oluşması ve seçilmesi, Node/Rebirth alımı, şablon değişimi, run sonu, çıkış.

### 4.8. Yerelleştirme (yalnızca İngilizce)

- `res://i18n/strings.csv` (`keys,en`), Project Settings → Localization: yalnızca `strings.en.translation`, `locale/fallback = "en"`. Açılışta `TranslationServer.set_locale("en")`.
- Her `Label`/`Button` metni `tr("anahtar")` ile verilir; değişkenli metinler `tr(key).format({...})` ile doldurulur. `.gd`/`.tscn` içinde oyuncuya görünen sabit metin bulunmaz (geliştirici menüsü hariç).
- Anahtar aileleri: `ui.*`, `story.*`, `node.<id>.*`, `rb.<id>.*`, `card.<id>.*`, `class.<id>.*`, `region.<idx>.*`, `fusion.<a+b>.*`, `boss_ability.<id>.*`, `passive.<el>.text`, `upgrade.<id>.name`, `role.<id>.name`, `element.<id>.name`, `rarity.<id>.name`, `ach.<id>.*`.
- Yeni metin önce `content.py` §11'e eklenir, sonra `export_json.py` çalıştırılır. Anahtar CSV'ye elle eklenmez.

### 4.9. Kodlama sırası (GDD §15.7)

1. `GameData` + `Formulas` + `test_formulas.gd`. **458 vektör geçmeden ilerlenmez.**
2. Realm (yer tutucu şekillerle, bkz. §4.10): Hero, Mouse, tek düşman rolü, dalga/kat döngüsü, MonCoin, Mouse Attack ve Hero Vitality Upgrade'leri.
3. Ölüm → Özet → Node ekranı (Root + 4 dal) → Revive (F1) ve Momentum Climb: Rekor Boss, Boss Pass, Blitz, Cruise.
4. Ordu: NajiMon, sınıf Unlock'ları (MC), Evolve, pasifler, harcama algoritması.
5. Boss: kit yetenekleri, öfke, kontrol kuralları; kart teklifi ve 42 kart.
6. Kayıt sistemi ve Prolog/FTUE.
7. Rebirth, Fusion, Rebirth ağacı (Act 2).
8. Endless, Ascension, F999.
9. Steam, cila.

### 4.10. Görseller: önce yer tutucu, sanat sonra (GDD §13, §18)

- Her görsel varlık (yaratık, ana karakter, mermi, bölge arka planı) veriden gelen bir yolla yüklenir. Öneri: `res://art/<tür>/<id>.png`; yol id'den türetilir, kodda sabit yazılmaz.
- Dosya yoksa aynı boyutta renkli bir yer tutucu çizilir: renk elemente, şekil düşman rolüne göre seçilir (Ön Sıra kare, Tank büyük kare, Arka Sıra üçgen, Sürü küçük daire, Boss büyük şekil). Bu iş tek bir yardımcıda yapılır (öneri: `scripts/systems/visuals.gd`).
- Çarpışma ve hedefleme boyutu görselden bağımsızdır, veriden ya da sabit rol boyutundan gelir. Sprite değişince oynanış değişmez.
- Animasyonlar (`AnimatedSprite2D`) yalnızca sprite varsa kullanılır. Yer tutucuda basit ölçek/yanıp sönme efekti yeterlidir.

### 4.11. UI/UX referans tasarımları

- Görsel referans: **Majimon UI/UX Referans Tasarımları** tasarım tuvali, https://claude.ai/artifact/G55bKPAPb1iivtu6NBwpzp. 1280×720 boyutunda 15 ekran, bir UI Kit sayfası ve paylaşılan bir Realm savaş alanı bileşeni (`RealmField`, `mode` = realm / blitz / newground, `cards` = bekleyen kart sayısı) içerir. Ekranlar: UI Kit, Main Menu, Momentum Climb (Blitz), New Ground, Realm (Upgrade / MajiMon / Fusion), Card Pick, Cutscene, Run Summary, Node Tree, Rebirth, Ascension, Settings, Pause. Revive → Momentum Climb → Select Card → Card Pick ve Realm sekmeleri Play ile tıklanabilir.
- **Stil (GDD §12.2.1, §13.1):** dünya ve karakterler pixel art (640×360 SubViewport, Nearest); arayüz modern: yuvarlak koyu lacivert karolar (radius 14–22), yumuşak dikey degrade, altın `#F2C94C` seçim çerçevesi ve onay rozeti, koyu daire sayı rozetleri, elmas sekmeler (etkin olan büyük ve yukarıda), altın birincil düğme. Godot'ta tek Theme: `res://ui/theme/majimon_theme.tres` (StyleBoxFlat + 9-slice). Ayrıntılı örnekler tuvaldeki "00 UI Kit" sayfasındadır.
- **Select Card:** HUD'un sağ üstünde, bekleyen kart hakkı varken görünen altın çerçeveli karo; rozet bekleyen sayıyı gösterir, kısayol `K`. Card Pick ekranı yalnızca buradan açılır, oyunu durdurur; "Later" kapatır ve haklar bekler (§4.4, GDD §9.1).
- **Realm Auto şeridi (GDD §5.4, §12):** sağ panelin altında, her sekmede aynı yerde üç anahtar: Auto-buy Upgrades (Auto-Upgrade Node'u), Auto-buy Majimon (Auto-Recruit Majimon; Auto-Evolve varsa Evolve de), Auto-pick Cards (Auto-Pick Cards Node'u). Kilitli anahtar kesikli çerçeve + kilit simgesiyle gösterilir, ipucu `ui.auto.locked` ("Unlock: {node}"). Durum `profile.automation` içinde saklanır ve Rebirth'te korunur; anahtar Node ilk alındığında açık gelir.
- **Fusion sekmesinin altı:** Fusion Reserve kaydırıcısı (%0–50, `ui.fusion.reserve`) ve Excluded Classes çipleri (`ui.fusion.exclude`). Bu harcama kuralları artık Ayarlar'da değildir.
- **Settings:** yalnızca oyunu etkilemeyen seçenekler: Display (Window Mode, Damage Numbers, VFX, Number Format, Auto-skip Seen Cutscenes), Audio (Master, Music, SFX), Controls (tuş atama: 1/2/3 sekmeler, Space Pause, C Continuous Wave, R Revive, K Select Card; Esc sabit; "Reset to Default"). Değişiklikler kendiliğinden kaydedilir.
- Godot sahneleri (`scenes/ui/*`) bu tuvaldeki yerleşime göre kurulur. Kullanıcı tuvalde değişiklik yaparsa geçerli referans tuvalin son halidir.
- Tuvalde kullanılıp `UI_STRINGS` içinde olmayan metinler henüz oyun metni değildir. Tasarım onaylanınca `content.py` §11'e anahtar olarak eklenir. Örnekler: "Resume", "Choose a Card", "game paused", "Prologue", "ends the run", "Elemental Fusion Roguelite", "Momentum Climb", "Record Boss passed", "Climb time", "Evolve ready!", "The first buy is required".
- Sayılar örnektir. Renkler: zemin `#141C33` (radyal `#2A3A6E` → `#0B1020`), panel `#18223B` → `#10172B`, karo `#26365A` → `#1C2846`, etkin karo `#3E5DA8` → `#2B4380`, altın düğme `#FFD966` → `#F0B429` (gölge `#B7851B`), metin `#EEF2FF`, soluk metin `#A3B0CF`, ilerleme `#8FD3FF`, Blitz `#FF9F43`, hazır `#5EE08A`, can `#FF5C6C`; MonCoin `#F5C542`, NodeCoin `#4FC3F7`, MutateCoin `#C792FF`, Rebirth Coin `#FF7AA2`. Nadirlik renkleri `cards.json → rarity_colors` ile aynıdır. Font: Fredoka (başlık, düğme, sayı) + Nunito (gövde), ikisi de OFL.

---

## 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri)

Godot formülleri simülatörün **aynısıdır**. Test vektörleri `export_json.py` §3'te doğrudan bu sim fonksiyonları çağrılarak üretilir.
Tolerans: `abs(a − b) ≤ 1e-9 × max(1, |b|)`. GDScript kaynak kodu GDD §15.2'dedir.

| `Formulas.` | Sim referansı | Vektör | `params` anahtarları |
|---|---|---|---|
| `enemy_floor(F, asc)` | `tools/sim.py::enemy_floor` | 50 | `act2_last_floor`, `endless_asc_floors` |
| `hp(F, asc)` | `tools/sim.py::hp_base` | 50 | `hp_base`, `hp_growth` |
| `dmg(F, asc)` | `tools/sim.py::dmg_base` | 50 | `dmg_base`, `dmg_growth`, `endless_dmg_growth` |
| `moncoin(F)` | `tools/sim.py::moncoin_base` | 26 | `moncoin_base`, `moncoin_growth` |
| `nodecoin(F, overflow)` | `tools/sim.py::nodecoin_base` | 52 | `nodecoin_base`, `nodecoin_growth`, `nodecoin_growth_overflow` |
| `is_boss_floor(F)` | `tools/sim.py::is_boss_floor` | 26 | `boss_every`, `endless_last_floor` |
| `is_milestone_floor(F)` | `tools/sim.py::is_milestone_floor` | 26 | `milestone_every`, `endless_last_floor` |
| `region_index(F)` | `tools/sim.py::region_index` | 26 | — (20 bölge, Endless'ta döngüsel) |
| `M(L)` | `tools/sim.py::upg_dmg_mult` | 15 | `upg_dmg_linear`, `upg_dmg_step` |
| `V(L)` | `tools/sim.py::upg_hp_mult` | 15 | `upg_hp_linear`, `upg_hp_step` |
| `upgrade_cost(base, L)` | `tools/sim.py::upgrade_cost` | 24 | `upgrade_cost_growth` (`base` = `upgrade_lines.json`) |
| `upgrade_cost_bulk(base, L, n)` | kapalı form = `upgrade_cost` toplamı (`tools/export_json.py::§3)`) | 16 | `upgrade_cost_growth` |
| `unit_cost(k)` | `tools/sim.py::unit_cost` | 8 | `unit_cost_base`, `unit_cost_growth` |
| `floor_coin_units(density, F, waves=-1)` | `tools/sim.py::floor_coin_units` | 42 | `wave_base_slots`, `waves_per_floor`, `swarm_group_size` + `enemy_roles.json` |
| `blitz_last_floor(B, blitz_level, swift)` | `tools/sim.py::blitz_last_floor` (`tools/sim.py::blitz_cruise_len`) | 126 | `blitz_cruise_floors`, `blitz_min_cruise`, `swift_return_reach` |
| `trail_waves(thin)` | `tools/sim.py::trail_waves` | 7 | `waves_per_floor`, `trail_thin_cap` |
| `trail_coin_scale(density, F, waves)` | `tools/sim.py::trail_coin_scale` | 240 | `floor_coin_units` ile aynı |
| `can_afford(bal, price)` | `tools/export_json.py::§3)` | 5 | — |

Vektörü olmayan ama Godot'ta aynen uygulanacak sim fonksiyonları:
`tools/sim.py::boss_hp` ve `tools/sim.py::boss_coin_mult` (`boss_hp_mult`, `milestone_boss_hp_mult`, `boss_coin_mult`, `milestone_boss_coin_mult`),
`tools/sim.py::upg_passive_mult` (`upg_passive_linear`), `tools/sim.py::crit_factor` (`crit_chance_cap`),
`tools/sim.py::army_cap`, `tools/sim.py::upgrade_cap`, `tools/sim.py::evolve_req`, `tools/sim.py::Profile.gate_floor`, `tools/sim.py::Profile.max_floor`.
Godot'ta yazılırken bunlara da `test_formulas.gd` vektörü eklenmelidir (§11).

---

## 6. Veri sözleşmeleri (`godot_data` → `res://`)

Üretici `export_json.py`'dir: doğrulama `tools/export_json.py::§1)`, dosyalar `tools/export_json.py::§2)`. Tüketici `GameData`'dır.
Alan listesi ve anlamları GDD §15.1'dedir; anlık şekil `docs/CODE_MAP.md` §6'dadır.

| Dosya | Godot yeri | `int()` ile çevrilecek alanlar | Not |
|---|---|---|---|
| `params.json` | `res://data/` | JSON'da tam sayı yazılan 22 anahtar: `waves_per_floor`, `boss_every`, `milestone_every`, `act1_last_floor`, `act2_last_floor`, `endless_last_floor`, `endless_upgrade_cap_per_floor`, `endless_asc_floors`, `endless_asc_band`, `mouse_base_radius_px`, `upgrade_cap_base`, `upgrade_cap_per_rebirth`, `army_cap_base`, `evolve_req_base`, `evolve_req_min`, `prologue_kills`, `card_choices_base`, `rebirth_rc_per_rebirth`, `endless_rc_per_threshold`, `spawn_distance_px`, `swarm_group_size`, `wave_base_slots` | `version` = "2.0", `language` = "en". `hp_base` gibi tam görünen float'lar float kalır. |
| `enemy_roles.json` | `res://data/` | `role_unlock_floor.*` | `wave_pattern[10]` |
| `regions.json` | `res://data/` | `idx`, `act` | `boss_kit[]` → `boss_abilities.json` |
| `boss_abilities.json` | `res://data/` | `hits`, `adds` | |
| `classes.json` | `res://data/` | `targets`, `evo_targets`, `skill_targets`, `evo_skill_targets` | |
| `passives.json`, `upgrade_lines.json`, `stats.json` | `res://data/` | — | `stats`: `{kind, cap}`; `cap == null` tavansız demektir |
| `nodes.json` | `res://data/` | `tier`, `d`, `l`, `grid[]`, `max_lv`; MC Node'larında `costs[]` | `costs[L-1]` = L. seviyenin fiyatı |
| `rebirth_nodes.json` | `res://data/` | `cost` | |
| `cards.json` | `res://data/` | `max_stack` | `rarity_weights`, `luck1_delta`, `luck2_delta`, `mythic_awakening_mult` |
| `fusions.json` | `res://data/` | — | `id` = `"a+b"` (kayıttaki `fusion_collection` anahtarı) |
| `achievements.json` | `res://data/` | — | `steam_api_name` = `ACH_<ID>` |
| `test_vectors.json` | `res://tests/` | — | `vectors[{fn, args, expect}]`. `args` içindeki kat ve seviye değerleri `int()` ile çevrilir. |
| `i18n/strings.csv` | `res://i18n/` | — | `keys,en` |

Kural: `res://data/`, `res://i18n/strings.csv` ve `res://tests/test_vectors.json` elle düzenlenmez. Kopyalama adımı Godot projesi kurulunca eklenecek (§11).

---

## 7. Eylem dizini

"Şunu yapmak/değiştirmek istiyorum → hangi kod?" sorusunun cevabıdır. Satır aralıkları `docs/CODE_MAP.md` §1'de bu tablodan otomatik çözülür.
Godot sütunundaki dosyalar **planlanandır**. Dosya yazılınca referans `` `game/…/dosya.gd::fonksiyon` `` biçimine çevrilir.

### 7.1. Veri ve denge (değişiklik her zaman `content.py`'de)

| Eylem | Kaynak kod | Godot (planlanan) | GDD |
|---|---|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` | `GameData.P` | §0, §5 |
| Düşman rolleri ve dalga deseni | `tools/content.py::ENEMY_ROLES` `tools/content.py::WAVE_PATTERN` `tools/content.py::ROLE_UNLOCK_FLOOR` | `GameData.roles` | §3.2 |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` | `GameData.class_by_id` | §4.1, §4.3 |
| Pasifler | `tools/content.py::PASSIVES` | `GameData.passives` | §4.4 |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` | `GameData.upgrade_lines` | §5.2 |
| Node ekle/değiştir (79 Node) | `tools/content.py::NODES` `tools/content.py::N` | `GameData.node_by_id` | §6.5 |
| Node fiyat üretimi | `tools/content.py::NODE_TF` `tools/content.py::node_cost_from_tf` `tools/content.py::apply_level_costs` `tools/content.py::round_price` | JSON `costs[]` (hesap yok) | §6.3 |
| Node seviye hedef katlarını yeniden dağıt | `tools/calibrate.py::calibrate` | — | §6.3 |
| Node ağacı ekran konumu | `tools/content.py::node_grid_pos` | `node_tree_screen` | §6.1 |
| Rebirth ağacı | `tools/content.py::REBIRTH_NODES` | `rebirth_screen` | §7.3 |
| Kart ekle/değiştir | `tools/content.py::CARDS` `tools/content.py::C` | `GameData.card_by_id` | §9.5 |
| Kart nadirlik ağırlıkları | `tools/content.py::RARITY_BASE_WEIGHTS` `tools/content.py::CARD_LUCK_1_DELTA` `tools/content.py::CARD_LUCK_2_DELTA` `tools/content.py::MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` | `card_offer.gd` | §9.2 |
| Fusion tarifleri | `tools/content.py::FUSIONS` | `fusion_table.gd` | §4.6 |
| Bölge, canavar, Boss kiti | `tools/content.py::REGIONS` `tools/content.py::BOSS_ABILITIES` | `boss_ai.gd` | §10.2 |
| Yeni stat tanımı | `tools/content.py::STAT_DEFS` | `StatSystem` | §3.6 |
| Pacing kabul hedefleri | `tools/content.py::TARGETS` | — | §16 |

### 7.2. Oyun metni (yalnızca İngilizce)

| Eylem | Kaynak kod | Godot (planlanan) | GDD |
|---|---|---|---|
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` | `tr("ui.…")` | §21 |
| Hikâye metni | `tools/content.py::STORY_STRINGS` | `tr("story.…")` | §11, §21 |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` | `strings.csv` | §21 |
| Başarım ekle | `tools/content.py::ACHIEVEMENTS` | `steam_bridge.gd` | §21.6 |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` | pixel font | §13.1 |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` | — | §0.2 |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` | — | §0.2 |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` `tools/crosscheck.py::bad_chars` | `.gd`/`.tscn` taraması | §15.6 test 11 |

### 7.3. Oyun mantığı (referans uygulama → Godot karşılığı)

| Eylem | Referans (sim) | Godot (planlanan) | GDD |
|---|---|---|---|
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` `tools/sim.py::dmg_base` `tools/sim.py::enemy_floor` | `formulas.gd` | §3.3 |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` `tools/sim.py::boss_coin_mult` | `formulas.gd` | §3.4 |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` `tools/sim.py::nodecoin_base` `tools/sim.py::floor_coin_units` | `formulas.gd` | §5.1 |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` `tools/sim.py::pick_card_auto` `tools/sim.py::grant_card_pick` `tools/sim.py::do_run` | `card_offer.gd`, `run_manager.gd`, `auto_bar.gd` | §9.1, §5.4 |
| Kart hakkı (her 10 kat) ve Select Card | `tools/content.py::PARAMS` `tools/sim.py::do_run` `tools/sim.py::grant_card_pick` | `run_manager.gd`, `card_picker.gd` | §9.1 |
| Momentum Climb (Rekor Boss, Blitz, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` `tools/sim.py::blitz_last_floor` `tools/sim.py::blitz_overrun` `tools/sim.py::army_total_dps` `tools/sim.py::trail_waves` `tools/sim.py::trail_coin_scale` `tools/sim.py::do_run` | `formulas.gd`, `run_manager.gd` | §2.4 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` `tools/sim.py::upg_hp_mult` `tools/sim.py::upg_passive_mult` `tools/sim.py::upgrade_cost` `tools/sim.py::upgrade_cap` | `formulas.gd`, `spending.gd` | §5.2 |
| Birim fiyatı, ordu tavanı, Evolve şartı | `tools/sim.py::unit_cost` `tools/sim.py::army_cap` `tools/sim.py::evolve_req` | `formulas.gd`, `spending.gd` | §4.2, §5.3 |
| Stat birleştirme | `tools/sim.py::Stats` `tools/sim.py::is_pct` `tools/sim.py::build_stats` | `stat_system.gd` | §3.6 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` `tools/sim.py::crit_factor` | `combat_sim.gd` | §3.7 |
| Dalga üretimi | `tools/sim.py::make_wave` | `combat_sim.gd` | §2.3 |
| Savaş adımı (dalga/Boss, öfke, ölüm) | `tools/sim.py::fight` | `combat_sim.gd`, `boss_ai.gd` | §3.4, §15.4 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` | `spending.gd` | §5.4 |
| Fusion yapma | `tools/sim.py::fuse_all` | `fusion_table.gd` | §4.5 |
| Kart teklifi | `tools/sim.py::rarity_weights` `tools/sim.py::card_eligible` `tools/sim.py::make_offer` | `card_offer.gd` | §9.3 |
| Run akışı ve run sonu | `tools/sim.py::do_run` `tools/sim.py::finish_run` | `run_manager.gd` | §2, §15.5 |
| Rebirth kapısı ve kat tavanı | `tools/sim.py::Profile.gate_floor` `tools/sim.py::Profile.max_floor` `tools/sim.py::do_rebirth` | `profile.gd` | §7.1, §7.2 |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` | `node_tree.gd` | §6.1 |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` `tools/sim.py::evolve_unlocked` `tools/sim.py::passive_active` | `profile.gd` | §4 |
| Tam oyun simülasyonu | `tools/sim.py::simulate` `tools/sim.py::summarize` | — | §16 |

### 7.4. Üretim hattı ve belgeler

| Eylem | Kaynak kod | GDD |
|---|---|---|
| Simülasyon raporu | `tools/sim_report.py::one` `tools/sim_report.py::endless_probe` `tools/sim_report.py::climb_stats` | §2.4, §16 |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` `tools/build_gdd.py::fill` | — |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` | — |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` | §12.3 |
| v1 metninde düzeltme | `tools/build_gdd.py::V1_REPLACE` `tools/build_gdd.py::v1_extract` | — |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` `tools/md2docx.js::makeTable` | — |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` `tools/build_excel.py::sheet` | — |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` | — |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` | §21 |
| JSON dosyası ekle | `tools/export_json.py::§2)` `tools/export_json.py::dump` | §15.1 |
| Test vektörü ekle | `tools/export_json.py::§3)` `tools/export_json.py::tv` | §15.6-A |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` | — |
| Kod haritası (tarayıcılar, referans çözümü) | `tools/build_map.py::scan_python` `tools/build_map.py::scan_gd` `tools/build_map.py::resolve_refs` | — |

---

## 8. Kodlama kuralları

**Genel**

1. Sayı uydurma yok. Her denge sayısı `GameData` üzerinden `content.py`'den gelir. Kodda kalabilecek tek sayılar `0`, `1`, `-1`, `0.5` ve 60 Hz gibi motor sabitleridir.
2. Formül değişikliğinin sırası: önce `sim.py` (+ `content.py`) → tam hat → test vektörleri → en son Godot. Godot hiçbir zaman simülatörden önce değişmez.
3. Kullanıcı kararlarına (GDD §18) dokunulmaz. Değiştirilmesi gerekirse önce kullanıcıya sorulur.

**GDScript**

4. Statik tip zorunludur: `var x: float`, `func f(a: int) -> float:`. Proje ayarında `untyped_declaration` uyarısı açık tutulur.
5. Dosya `snake_case.gd`, `class_name PascalCase`, fonksiyon ve değişken `snake_case`, sabitler `UPPER_CASE`, sinyaller geçmiş zaman (`enemy_killed`). Her dosyada bir sınıf olur.
6. Her üst seviye `func`, `signal`, `const`, `enum` ve `class` tanımının hemen üstünde `##` belge yorumu bulunur. Yorum İngilizce, ASCII ve tek satır özettir. `build_map.py` bu satırı CODE_MAP'e açıklama olarak yazar; yorumsuz sembol haritada açıklamasız görünür. Dosyanın ilk `##` satırı dosyanın görevini anlatır.
7. Kod içi yorumlar ve tanımlayıcılar İngilizce ve ASCII olur. Oyuncuya görünen metin yalnızca `tr()` ile verilir (§4.8).
8. Oyun mantığı UI düğümlerine referans tutmaz; iletişim `EventBus` üzerinden olur. UI oyun durumunu yalnızca okur.
9. Rastgelelik yalnızca `RNG.combat_rng`, `RNG.card_rng` ve `RNG.twin_rng` ile sağlanır. Global `randf()`/`randi()` yasaktır (kayıt ve tekrar üretilebilirlik bozulur).
10. Savaş mantığı yalnızca `_physics_process` içinde çalışır. `_process` görseldir.
11. Kayda yalnızca `SaveManager` yazar. Diğer sistemler `Profile` durumunu değiştirir ve kayıt isteği gönderir.
12. Para karşılaştırmasında yalnızca `Formulas.can_afford` kullanılır. `float == float` karşılaştırması yapılmaz.

**Python (tools/)**

13. Modül docstring'i dosyanın görevini anlatır. Her `def`'in ilk docstring satırı tek cümlelik özettir. Bölümler `# ----` / `# N) Başlık` / `# ----` bannerlarıyla ayrılır; CODE_MAP bunları "§" bölümleri olarak gösterir.
14. Python dosyalarında Türkçe ASCII yorum serbesttir. **Oyun metinleri** ise yalnızca `content.py` §11'deki İngilizce alanlardır.

---

## 9. Test ve doğrulama

### 9.1. Python tarafı (şimdi çalışıyor)

| Komut | Ne doğrular | Geçme ölçütü |
|---|---|---|
| `python export_json.py` | ID bütünlüğü, stat adları, referanslar, İngilizce metin kuralı (yazmadan önce) | "yazildi: …" çıktısı |
| `python crosscheck.py` | JSON ↔ content, Excel ↔ JSON, GDD ↔ JSON, docx ↔ md, dil kuralı, CODE_MAP güncelliği ve referansları | "SONUÇ: N kontrolün hepsi geçti" |
| `python3 build_map.py --check` | CODE_MAP güncel mi, TECHNICAL.md referansları çözülüyor mu | "CODE_MAP guncel, referanslar cozuldu." |
| `python analyze.py 1` | Hızlı pacing (Boss başına run) | `TARGETS` içinde |

### 9.2. Godot tarafı (proje kurulunca)

- **Birim:** `tests/test_formulas.gd`. `test_vectors.json` içindeki 458 vektörün tamamı geçmelidir (GDD §15.6-A).
- **Senaryo:** GDD §15.6-B'deki 11 test: Prolog/Root, F10 zafer/yenilgi, Momentum Climb, Node fiyatı, R1 Fusion, R10→Endless RC, savaş modeli sapması ±%15, kart frekansı ±%1, kayıt/teklif, akış kuralları, dil.
- **Dil:** `crosscheck.py` `game/` altındaki `.gd`/`.tscn` dosyalarını otomatik tarar.
- Test komutu, test çerçevesi seçilince buraya yazılacak (§11).

---

## 10. Belge bakımı (zorunlu iş akışı)

Bu sistem şu soruyu cevaplar: "Projeyi baştan okumadan doğru yeri nasıl bulurum, değişiklikten sonra harita nasıl güncel kalır?"

| Belge | Ne zaman okunur | Ne zaman güncellenir | Kim günceller |
|---|---|---|---|
| `CLAUDE.md` | Her oturumda otomatik | Çalışma kuralı değişince | Elle |
| `docs/CODE_MAP.md` | Kodu açmadan önce (`grep`) | Her Edit/Write sonrası | **Otomatik** (hook + `build_map.py`) |
| `docs/TECHNICAL.md` | İlgili bölüm, işe başlamadan önce | Mimari, sözleşme, akış, kural ya da dosya görevi değişince; yeni dosya/sistem eklenince | Elle |
| `docs/CHANGELOG.md` | Yakın geçmişi anlamak için | Her anlamlı değişiklikten sonra | Elle |
| GDD v2.0 | Yalnızca ilgili bölüm (satır aralığı CODE_MAP §5'te) | Tasarım değişince (`gdd_src` → hat) | Elle + üretim |

**Önce:**

1. `grep -n "<anahtar kelime>" docs/CODE_MAP.md` ile sembolü ve satır aralığını bul.
2. Yalnızca o aralığı oku (`Read offset/limit`). Büyük dosyalar (content.py, sim.py, GDD md) baştan sona okunmaz.
3. Gerekirse bu belgenin ilgili bölümünü oku (§7 eylem dizini ile başla).

**Sonra:**

1. Hook CODE_MAP'i yeniden üretir. Hook bir hata bildirirse (kırık referans, ayrıştırılamayan dosya) aynı turda düzeltilir.
2. Davranış, mimari, veri şekli ya da dosya görevi değiştiyse bu belgenin ilgili bölümü güncellenir. Yeni bir eylem ya da sembol varsa §7'ye satır eklenir. Silinen ya da yeniden adlandırılan sembolün referansı düzeltilir (aksi halde `build_map.py` hata verir).
3. `docs/CHANGELOG.md` dosyasının en üstüne tarih, ne değişti, neden ve etkilenen dosyalar yazılır.
4. `content.py`, `sim.py` ya da `gdd_src` değiştiyse §2.2'deki hat çalıştırılır ve `crosscheck.py` geçmelidir.
5. Yeni kullanıcı kararı varsa GDD §18'e (`tools/gdd_src/18_kararlar.md`) eklenir.

---

## 11. Açık işler

| Konu | Not |
|---|---|
| Godot projesini oluşturma | `game/project.godot`, §4.1 yerleşimi, autoload sırası (§4.2), Physics Ticks 60, Localization ayarı |
| `godot_data` → `game/` kopyalama | `export_json.py`'ye (ya da ayrı bir `sync` adımına) `game/data`, `game/i18n` ve `game/tests/test_vectors.json` kopyası eklenecek |
| Test çerçevesi | GUT ya da GdUnit4 seçilecek (GDD §14.1 ikisini de anar); headless test komutu §9.2'ye yazılacak |
| Ek test vektörleri | `boss_hp`, `boss_coin_mult`, `upg_passive_mult`, `crit_factor`, `army_cap`, `upgrade_cap`, `evolve_req` için (§5) |
| İngilizce metin redaksiyonu | Anlam ve anahtarlar değişmeden anadil düzeyinde son okuma |
| Playtest telemetrisi | GDD §15.6-C; senaryo testi 10 (Boss başına ≤ 3 run, ölümlerin %90'ında ≥ 1 Node) |

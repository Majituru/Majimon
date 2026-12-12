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
**Motor:** Godot 4.7 ve GDScript (statik tipli). Hedef platform Steam (Windows, Linux, Steam Deck).
**Dil:** oyuncunun gördüğü her metin **yalnızca İngilizce**dir. Tasarım belgeleri ve bu belge Türkçedir.

| Katman | Durum | Nerede |
|---|---|---|
| Tasarım: GDD v2.0 ve Balance v2.0 | Tamamlandı. Denge donduruldu (simülasyonla doğrulandı). | `GDD & Balance/` |
| Oyun verisi (şema 2.0) | Tamamlandı. 14 JSON, `strings.csv` (840 anahtar), 804 test vektörü | `godot_data/` |
| Üretim ve denetim araçları | Tamamlandı. `crosscheck.py` tüm kontrollerden geçiyor. | `tools/` |
| Kod haritası, teknik belge, değişiklik günlüğü | Kuruldu | `docs/`, `CLAUDE.md` |
| **Godot projesi** | Kuruldu (Godot 4.7). Kodlama sırası §4.9'da. | `game/` |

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
│   ├── gdd_src/00–21_*.md     GDD metin kaynakları ({{P:..}} {{X:..}} {{T:..}} yer tutucularıyla; v1 GDD metni 2026-12-08'de buraya kalıcı olarak aktarıldı)
│   ├── content_levels.json    ÜRETİLİR (calibrate.py): Node seviyelerinin hedef katları
│   ├── sim_results.json       ÜRETİLİR (sim_report.py)
│   ├── gdd_blocks.json        ÜRETİLİR (build_gdd.py → md2docx.js ara dosyası)
│   ├── PROGRESS.md            v2.0 teslim özeti ve dondurulmuş denge sonuçları
│   ├── art_import.py, art_maps.py, art_cards.py   Görsel hattı: konsept → PixelLab → game/art (§4.12)
│   ├── art_hero.py            Ana karakterin gözleri: her karede tablodan (art_hero_eyes.json) baştan çizilir (§4.12)
│   ├── art_outline.py, art_outline.json   Dış çizgi düzeltmesi (kural) ve kaydı: anahtar → renk, PixelLab'e kaydedilen hedefler (§4.12)
│   ├── art_manifest.json      Görsel hattının durumu: konsept, PixelLab işi, ham ve işlenmiş dosya (art_import.py yazar)
│   ├── art_library.json       PixelLab hesabındaki karşılıklar: nesne, galeri görseli, harita kimlikleri
│   ├── art_flip.json, art_opts.json, art_maps.json   Elle: çevrilecek sprite'lar, kesme ve harita ayarları
│   └── art_raw/               PixelLab'in ham pixel art çıktıları (işlenmeden önce)
├── Majimon Character & Maps/  Kullanıcının konsept görselleri (yalnızca girdi; oyuna doğrudan girmez)
└── game/                      Godot projesi (= res://), Godot 4.7 (§4.1)
    └── art/                   ÜRETİLİR (art_import.py): hero, companion, majimon, fusion, enemy, cards, regions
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
python export_json.py       # godot_data/ (önce doğrular, sorun varsa hiçbir şey yazmaz) + game/data, game/i18n, game/tests kopyası
python3 build_map.py        # docs/CODE_MAP.md (GDD başlıkları ve godot_data şekilleri değişmiş olabilir)
python crosscheck.py        # GDD ↔ Excel ↔ JSON ↔ sim ↔ dil ↔ CODE_MAP denetimi; hepsi geçmeli
```

- Yalnızca `gdd_src/*.md` değiştiyse: `build_gdd.py` → `md2docx.js` → `zip -d` → `build_map.py` → `crosscheck.py` yeterlidir.
- Yalnızca metin (`UI_STRINGS` ve benzerleri) değiştiyse: `build_gdd.py`, `md2docx.js`, `build_excel.py`, `export_json.py`, `build_map.py`, `crosscheck.py`. Simülasyon gerekmez.
- Kod haritası: `python3 tools/build_map.py`. Hook her Edit/Write sonrası zaten çalıştırır. `--check` yalnızca güncelliği denetler.
- Ses hattı (§4.22): `python3 audio_import.py make` (hak harcar) → `fetch` → `pick` (müzik döngüsü, 4 hak / parça) → `process` (hak harcamaz; ham dosyalardan `game/audio`'yu yeniden üretir). Sonra Godot `--import`.

**Bağımlılıklar** (`tools/requirements.txt`): `openpyxl` (Excel), `python-docx` (crosscheck docx kontrolü), `formulas` (Excel önbelleği; yoksa atlanır).
Node tarafında npm `docx` paketi gerekir. `build_map.py` yalnızca Python standart kütüphanesini kullanır; hook için sistem `python3` yeterlidir.

### 2.3. Değişiklik türüne göre etki

| Değişen | Etkilenir | Zorunlu adım |
|---|---|---|
| `PARAMS` sayısı | sim sonuçları, GDD, Excel, JSON, test vektörleri | Tam hat. Pacing hedefleri (`TARGETS`) tutmalı. |
| Node / kart / sınıf içeriği | Aynı | Tam hat |
| Formül (`sim.py`) | Test vektörleri ve dolayısıyla Godot `Formulas` | Tam hat, sonra Godot `tests/run_tests.tscn` |
| İngilizce metin | GDD §21, Excel `Oyun_Metinleri`, `strings.csv` | Metin hattı (yukarıda) |
| JSON şekli (alan ekleme/silme) | Godot `GameData` | `content.VERSION` ve `GameData` beklentisi, GDD §15.1 tablosu, §6 |

---

## 3. tools/ modülleri

Satır aralıkları için `docs/CODE_MAP.md` §3'e bakın. Burada görev, girdi/çıktı ve önemli kurallar yer alır.

| Modül | Görev | Girdi → Çıktı | Not |
|---|---|---|---|
| `content.py` | Tek veri kaynağı. 11 bölüm: parametreler, roller, sınıflar, Node ağacı, Rebirth, kartlar, Fusion, bölgeler, hedefler, stat sözlüğü, İngilizce metinler. | `content_levels.json` → sözlükler | İçe aktarılınca Node fiyatlarını `` `tools/content.py::apply_level_costs` `` ile üretir. Fiyatlar `round_price` ile yarım-yukarı yuvarlanır. |
| `sim.py` | Referans uygulama: formüller, StatSystem, ordu gücü, dalga/Boss savaşı (dt = 0.1 sn), harcama, kart teklifi, run, Node alımı, Rebirth, tam oyun. | content → profil ve istatistik | Bölüm başlıkları Godot dosya karşılığını yazar (ör. "§ 7) KART TEKLIFI (Godot: CardOffer.gd)"). |
| `sim_report.py` | 6 tohumla dondurulmuş denge raporu, Endless denemesi, Momentum Climb tırmanış tablosu (`climb`), oyuncu tipi testi (`playtest`) | → `sim_results.json` | GDD ve Excel'deki tüm simülasyon sayıları buradan gelir. |
| `playtest.py` | Oyuncu tipi testi: aynı oyunu farklı Node alım alışkanlıklarıyla (`sim.NODE_POLICIES`) oynatır; ilk Boss / Act 1 / Crown, en uzun tıkanma, Node'suz run, run içi alımsız süre | stdout; `sim_report.py` içinden `sim_results.json` → `playtest` | `python3 playtest.py [tohum] [politika …] [--runs]`. Denge değişince çalıştırılır (GDD §16.8). |
| `calibrate.py` | Node seviyelerinin hedef katlarını (tf) güç katkısına göre dağıtır | → `content_levels.json` | Yalnızca Node ağacı yeniden dengelenirken çalıştırılır; sonra tam hat. |
| `analyze.py` | Hızlı pacing kontrolü (bölge başına run) | stdout | Geliştirici aracı |
| `build_gdd.py` | GDD md'yi üretir: `gdd_src` yer tutucularını doldurur, blok JSON çıkarır | gdd_src, content, sim_results → GDD md, `gdd_blocks.json` | Yer tutucular: `{{P:param}}`, `{{X:skaler}}`, `{{T:tablo}}`. Doldurulmamış yer tutucu hata verir. v1 docx bağımlılığı yoktur (eski arşiv dosyaları silindi). |
| `md2docx.js` | Blok JSON'dan Word belgesi | `gdd_blocks.json` → GDD docx | docx-js; tablo genişlikleri içerikten hesaplanır |
| `build_excel.py` | 16 sayfalık Balance Excel (canlı formüllerle) | content, sim_results → xlsx | Formüller `content`'teki formüllerle aynıdır. `inject_cached_values` Excel dışı okuyucular için sonuçları önbelleğe yazar. |
| `export_json.py` | Godot verisi, test vektörleri, başarımlar, `strings.csv`, README | content, sim → `godot_data/` | Önce **doğrular** (bütünlük + İngilizce kuralı), sonra yazar. Test vektörleri sim fonksiyonlarının kendisinden üretilir. |
| `crosscheck.py` | Çapraz denetim: JSON ↔ content, Excel ↔ JSON, GDD ↔ JSON, docx ↔ md, dil kuralı, CODE_MAP güncelliği | → stdout, hata varsa çıkış kodu 1 | `game/project.godot` oluşunca `.gd`/`.tscn` dosyalarında sabit oyuncu metni de arar. |
| `art_import.py` | Görsel hattı: konsepti PixelLab'e yükler, pixel art'a çevirtir, indirir, keser / kırpar / çevirir, `game/art`'a yazar; PixelLab kütüphanesine kaydeder | `Majimon Character & Maps/` → `art_raw/` → `game/art/` | Alt komutlar ve akış §4.12'de. PixelLab anahtarı `~/.claude.json`'daki MCP ayarından okunur; depoya yazılmaz. |
| `art_maps.py` | Bölge konseptini üç harita katmanına böler (kesintisiz dikiş, üretim hakkı harcamaz) | `art_raw/region_NN.png` → `game/art/regions/rNN_{top,ground,front}.png` | Yerleşim sabitleri `Visuals` ile aynı olmalı (§4.12). |
| `art_cards.py` | Kart görselinin yazı kutularını bulur, gömülü nadirlik yazısını siler, tam sayı katla büyütür | kesilmiş kart → kart + `game/art/cards/layout.json` | Bulunamayan kutu aynı nadirlikteki kartların ortancasından alınır. |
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
├── project.godot    main_scene = scenes/main.tscn; autoload sırası §4.2
├── autoload/        event_bus.gd · game_data.gd · rng.gd · profile.gd · stat_system.gd · save_manager.gd · run_manager.gd · steam_bridge.gd · audio.gd (§4.22) · telemetry.gd (§4.23) · test_clicker.gd (§4.24)
├── audio/           ← tools/audio_import.py: sfx/*.wav · music/*.mp3 · index.json. ELLE DÜZENLENMEZ.
├── data/            ← godot_data/*.json (test_vectors hariç). ELLE DÜZENLENMEZ.
├── i18n/            ← godot_data/i18n/strings.csv (+ Godot'un ürettiği strings.en.translation)
├── scenes/          main.tscn + main.gd (ekran geçişleri; --autoplay, --nostrike, --dev-profile, --dev-army, --dev-act2, --dev-gate, --dev-endless, --test-save=f50|f100|r1|act2|crown, --dev-menu, --toast=<başarım id>, --boss=F, --cards=N, --tab=N, --dev-stat=stat:değer, --dev-param=param:değer, --dev-cursor=x,y, --dev-click=x,y[,sn], --dev-end=neden:sn, --dev-rights=N (bekleyen Rebirth hakkı), --open-cards, --tab=2|3, --fusion-pick=a+b, --fusion-sub=N, --screen=nodes|rebirth|ascension, --menu-profiles, --settings, --pause, --save-dir=klasör, --shot=yol:sn geliştirici argümanları; herhangi bir argüman varken pencere modu uygulanmaz; geliştirici argümanı varken `--save-dir` verilmemişse kayıt okunmaz/yazılmaz)
├── scenes/realm/    realm.gd (alan 900 px + sağ panel 380 px) · world_view.gd (dünyanın tamamı tek _draw: Hero, ordu dizilimi (sınıf / Fusion başına 1 gövde ve sabit yuva, altında xN/★ rozeti, en fazla visible_army_max + "+N"; xN eşikleri `Visuals.stack_tier`: x3 üçlü atış, x6 büyük atış + iz + hale, Evolve hazır = altın halka), Majimon atışları, düşmanlar, can çubukları, vuruş halkası, hasar sayıları)
├── scenes/ui/       main_menu.gd (Revive/Continue, 3 yuvalı profil seçici, kahraman adı) · hud.gd (Select Card karosu, Auto-pick bildirimi, Boss uyarıları, FTUE ipuçları) · hint_bubble.gd (tek seferlik ipucu balonu) · guide_layer.gd (oyunu durduran kılavuz katmanı) · achievements_screen.gd (başarım listesi) · settings_screen.gd (Display / Audio / Controls, CanvasLayer 7) · pause_menu.gd (Resume / Settings / Retreat / Quit, CanvasLayer 6) · right_panel.gd · fusion_page.gd (Fusion sekmesi: Fusion Table / Collection / Favorites + Reserve ve Excluded Classes) · card_picker.gd (Card Pick katmanı, CanvasLayer 5) · summary.gd · node_tree_screen.gd (Rebirth düğmesi, şablon yuvası) · rebirth_screen.gd (Rebirth teklifi + RC ağacı) · ascension_screen.gd (Eternal Ascension: Endless ilerlemesi) · achievement_toast.gd (başarım bildirimi, CanvasLayer 8) · dev_menu.gd (F12 geliştirici menüsü, yalnızca debug, CanvasLayer 9) · cutscene.gd (Prolog, Act 1 sonu, final, Eternity)
├── scripts/combat/  combat_sim.gd (yalnızca mantık: düşman kayıtları, doğuş, hareket, isabet, durum etkileri, düşman saldırısı) · army.gd (ordu: form başına atıcı, ayrık saldırı/skill, element etkileri, kart kancaları, sim aynası) · boss_ai.gd (Region Boss kiti: yetenekler, hasar bütçesi, Phase 2, mermiler)
├── scripts/systems/ formulas.gd · number_format.gd · run_state.gd · spending.gd · visuals.gd · guide.gd (kılavuzların zamanı ve bitişi) · pause_menu_text.gd ("Back to <ekran>") · atmosphere.gd (bölge atmosfer partikülleri, yalnızca görüntü) · card_offer.gd · game_settings.gd (ayarları uygular: pencere, ses kanalları, InputMap eylemleri, sayı biçimi) · fusion_table.gd (`FusionTable`: tarif, ücret, birleştirme, otomatik seçim) · dev_saves.gd (`DevSaves`: geç oyun test profilleri, GDD §12.5) · achievement_system.gd (`AchievementSystem`: 31 başarım koşulu)
├── ui/theme/        ui_theme.gd (tema kodda kurulur; .tres sonra)
├── tests/           run_tests.tscn/.gd (eklentisiz koşucu) · test_vectors.json (← godot_data) · senaryo testleri (§9.2)
└── addons/          godotsteam (GDExtension, adım 9)
```

### 4.2. Autoload'lar ve statik sınıflar

Proje Ayarları → Autoload sırası (yukarıdan aşağı; her biri yalnızca kendinden önce yüklenenlere dayanır):

| # | Autoload | Dosya | Sorumluluk (GDD §14.2) | Sim karşılığı |
|---|---|---|---|---|
| 1 | `EventBus` | `autoload/event_bus.gd` | Yalnızca sinyaller (§4.5). Durum tutmaz. | — |
| 2 | `GameData` | `autoload/game_data.gd` | `data/*.json` dosyalarını bir kez okur. `P` (params), `roles`, `wave_pattern`, `role_unlock_floor`, `node_by_id`, `card_by_id`, `class_by_id`, `fusion_by_id`, `rb_by_id`, `stats`, `passives` indekslerini kurar. Salt okunur. `params.version != "2.0"` ise `push_error` verir ve durur. Int alanlarını `int()` ile çevirir (§6). | content.py sözlükleri |
| 3 | `RNG` | `autoload/rng.gd` | `combat_rng`, `card_rng`, `twin_rng` (`RandomNumberGenerator`). Run başında profil tohumundan türetilir; `state` değerleri kayda yazılır. | `random.Random(seed)` |
| 4 | `Profile` | `autoload/profile.gd` | Kalıcı durum (GDD §14.3 şeması). Tek doğruluk kaynağıdır. `to_dict`/`from_dict` kayıt biçimi; Node şablonları, ömür boyu sayaçlar (`stats`), ayarlar, `hint_once`. | `sim.Profile` |
| 5 | `StatSystem` | `autoload/stat_system.gd` | Kaynaklardan stat toplar. `pct` statlar farklı kaynaklar arasında çarpılır, aynı kaynak içinde toplanır. `mult()`, `add()`. Kaynak değişince "kirli" işaretlenir. | `sim.Stats`, `build_stats` |
| 6 | `SaveManager` | `autoload/save_manager.gd` | Atomik kayıt, `.bak`, sürüm göçü, 3 profil yuvası, kare sonunda tek yazım (§4.7) | — |
| 7 | `RunManager` | `autoload/run_manager.gd` | Run durum makinesi (§4.4), `RunState`, savaş adımı çağrısı | `do_run`, `fight` |
| 8 | `SteamBridge` | `autoload/steam_bridge.gd` | GodotSteam sarmalayıcı: `Steam` singleton'ı varsa `steamInitEx`, her karede `run_callbacks`, açılan başarımı `setAchievement` + `storeStats` ile bildirir; profil yüklenince tüm başarımları yeniden gönderir (`sync_all`). Steam yoksa sessizce kapalıdır (`enabled = false`). Ayrıca `CHECK_SIGNALS` olaylarından sonra karede bir kez `AchievementSystem.unlock_new()` çalıştırır. | — |
| 9 | `Audio` | `autoload/audio.gd` | Efektler ve müzik (§4.22) | — |
| 10 | `Telemetry` | `autoload/telemetry.gd` | Denge günlüğü (§4.23): oturum başına bir CSV, run başına bir özet; yalnızca dinler, oyunu değiştirmez | — |
| 11 | `TestClicker` | `autoload/test_clicker.gd` | YALNIZCA TEST: insan hızında tıklama benzetimi (§4.24), F10, [ / ], F11, yalnızca debug sürümünde; oyun kuralı değiştirmez | — |

**Statik sınıflar (autoload DEĞİL):** `Formulas` (`scripts/systems/formulas.gd`) ve `NumberFormat` (`scripts/systems/number_format.gd`).
Dosyada `class_name` vardır ve yalnızca `static func` bulunur; çağrı `Formulas.hp(F)` biçimindedir.
**Bir script'e hem autoload hem aynı adlı `class_name` verme.** Godot 4 bunu "hides an autoload singleton" hatasıyla reddeder.

### 4.3. Savaş döngüsü (sabit 60 Hz)

- Mantık `_physics_process` içinde çalışır (Physics Ticks = 60). Görsel ara değerleme `_process` içindedir.
- Hızlandırma (×2/×4) yalnızca kare başına adım sayısını artırır; `dt` sabit kalır.
- Adım sırası sabittir (GDD §15.4, 11 adım): doğuş → hareket → hedef sıralaması → Mouse → Majimon → durum etkileri → ölümler/coin → öfke → düşman saldırıları → can → dalga sonu (harcama algoritması).
- Simülatör aynı modeli DPS akışı olarak 0.1 sn adımla hesaplar (`sim.fight`). Godot vuruşları ayrık olay olarak uygular. Ortalama dalga süresi farkı ±%15'i, alınan hasar farkı ±%30'u aşmamalıdır (senaryo testi 7; 8 tohum, Majimon yeniden doldurma süresi 2 sn sabit, test oyuncusunun Mouse'u sim gibi önce Arka Sıra'yı hedefler: `game/autoload/run_manager.gd::_sim_mouse_target`).
- **Tam Sayı Kuralı (GDD §3.9):** `game/scripts/combat/combat_sim.gd::whole` her vuruşu ve düşümü `Formulas.roll_int` + `RNG.combat_rng` ile tam sayıya çevirir (10⁶ ve üstü dokunulmaz). DoT `game/scripts/combat/combat_sim.gd::_dot_damage` ile, iyileşme `game/autoload/run_manager.gd::_heal` ile birikimli uygulanır. Düşman canı `Formulas.enemy_hp`, Max HP `Formulas.hero_max_hp`, fiyatlar `Formulas.round_coin`.
- **Ordu (adım 4, `scripts/combat/army.gd`):** sahnedeki her form (temel / Evolved) tek bir atıcıdır. Vuruş başı hasar = birim × `dmg` × CM × ORT (Evolved: `evo_units × dmg × evolve_power_mult × … × Star Resonance`), hız `rate × sınıf hızı × speed_all`. `form_list` bu kayıtları kurar; `expected` aynı kayıtlardan `sim.compute_power`'ın aynısını hesaplar (Blitz Overrun ve test 7 bunu kullanır, 1e-9).
  - Sim'de yetenek patlaması (10 Aralık 2026 (7)): `tools/sim.py::compute_power` her formun yeteneğini `skills` listesine yazar (form anahtarı, `skill_cd × (1 − haste)`, hedef başına ortalama DPS, `skill_targets`). Toplam `maj_st` / `maj_aoe` değişmez, `Army.expected` eşliği korunur. `tools/sim.py::fight` temel saldırıyı (toplam − yetenek payı) sürekli uygular. Yetenekleri Godot'taki `skill_t` sayacıyla atar: savaşta işler, dolunca ilk n hedefe birden vurur, öldürmeyi aşan pay `SPILL_MAX` kez sıradakine geçer, sonra sıfırlanır. Sayaçlar `RunState.skill_t`'de run boyunca kalır; kat geçişi ve Overrun süresi `RunState.skill_idle` ile onları doldurur (en çok bekleme kadar). `tools/sim.py::with_hero_skills` Rally ve sersemleme çarpanını yeteneklere de uygular.
  - Saldırı: birincil hedef = en yakın (`game/scripts/combat/combat_sim.gd::active`: mesafe, eşitlikte akış sırası `seq`; sim'in kararlı sıralamasıyla aynı, 10 Aralık 2026 (7)); ek hedefler birincile en yakın olanlar (`sec` payı; `game/scripts/combat/army.gd::_nearest` her konumu bir kez hesaplayıp en yakın k düşmanı doğrusal tarar: 181 düşmanda savaş adımı 4.1 → 1.8 ms), skill `skill_cd × (1 − haste)` arayla `skill_targets` hedefe tam hasar. Kritik `combat_rng` ile. Ön sıra (Ön/Tank/Sürü) ayaktayken Arka Sıra'ya vurulmaz; Backline Focus sınıfları (`Profile.backline_classes`, şimdilik oyuncu seçmediyse sınıf sırasıyla dolar) önce arka sırayı hedefler. Aynı adımda ölen düşmana atış yapılmaz.
  - Element etkileri (GDD §3.8, süreler `params`): Burn ve Poison `dots` sözlüğünde (form başına `[sn başı hasar, yük, süre]`), Mark/Shred süreli, Execute `CombatSim.execute`. **Vuruştaki kontrol** (Knockback, Soak, Root) formun `cc` değeri olasılığıyla tetiklenir: `cc` etkinin büyüklüğüdür (GDD §4.1) ve sim'in `cc_factor` yaklaşımıyla örtüşür. Skill etkileri: Earth stun (`earth_skill_stun_s`), Air çekme (`pull_radius_px`), Life Hero'yu iyileştirir (`life_skill_heal`). Boss'ta Stagger kuralı (`CombatSim.control`).
  - **Artan hasar (overkill, GDD §3.7; 10 Aralık 2026 (5)):** `game/scripts/combat/army.gd::_spill` öldüren vuruşun (normal, ek hedef ya da skill) artan payını aynı havuzun sıradaki canlı düşmanına aktarır (`SPILL_MAX` kez, durum etkisi yok); havuzda canlı yoksa pay `Army.carry`'ye yazılır ve ordunun bir sonraki birincil vuruşuna eklenir, sahne boşalınca silinir. Neden: dalgasız akışta sahnede çoğu an tek Ön Sıra canavarı vardır; ayrık vuruşlar sim'in sürekli akışına göre hasarın ~%25'ini boşa harcıyordu (test 7'de kat süresi +%19–21; kural ile −%4…0).
  - Düşman saldırısı: sayaç rastgele fazda başlar (`combat_rng`; ortalamada sim'in sürekli hasarına eşit). Düşman durma mesafesine ilk vardığında "engaged" olur; geri itilse de hazırlığı sürer ve menzile dönünce vurur.
  - **Focus / Spread** (GDD §3.1, §4.2): `volley` formu (x`stack_tier_volley`+ ya da Evolved) normal saldırısını `volley_bolts` parçaya böler. `Army.volley_shares` payları üretir: Focus = tümü birincile; Spread = parçalar sırayla havuzun en yakın düşmanlarına (tek düşmanda hepsi ona). Toplam hasar aynı, kontrol şansı `cc × pay`. Seçim `Profile.focus` (sınıf → bool, varsayılan `volley_focus_default`), sınıf kartındaki anahtar `game/scenes/ui/right_panel.gd::_refresh_mode`. Test 7 varsayılan Focus ile çalışır (Spread'de F30 hasar sapması +%15'e çıkıyor).
  - **Ordu sınırı yoktur** (GDD §4.2, §18): `Spending.can_recruit` yalnızca sınıf kilidine bakar; fiyat `Formulas.unit_cost(k) × StatSystem.mult("unit_cost_pct")` (Recruiter Node'ları). `k²` terimi birim sayısını kendiliğinden ~x20–x40'ta tutar. xN eşikleri görseldir; güç her birimle doğrusal artar.
  - Ordu dalga arasında ve kat geçişinde de ilerler (yeniden dolma); sayaçlar `Army.rebuild` sırasında form anahtarıyla korunur. Ordu, statlar ya da kat değişince `RunManager.mark_dirty` → `_refresh_stats` → `StatSystem.rebuild` (pasifler dahil) + `Army.rebuild` + `CombatSim.mods` (kartlar).
- **Region Boss kiti (adım 5, `scripts/combat/boss_ai.gd`, GDD §3.4):** `CombatSim.add_boss` bölgenin `boss_kit` listesinden bir `BossAI` kurar; `RunManager._boss_kit_tick` her adımda `BossAI.tick` çağırır.
  - Hasarlı yetenekler (Heavy Strike, Multi Strike, Projectile Volley, Flame Breath, Wave Blast, Laser Rain) **hasar bütçesiyle** çalışır: kullanım, sonraki normal vuruşları `budget × interval` kadar geciktirir; ortalama DPS değişmez (test: F10/30/90 ±%5). Yetenek yalnızca Boss menzildeyken (engaged), sersemlemiş değilken ve başka yetenek oynamıyorken başlar; vuruşlar Hero'ya normal vuruş gibi zırh ve öfkeden geçer.
  - Heavy Strike `warn_s` uyarı halkası; Projectile Volley mermileri Mouse ile vurulup düşürülebilir (`BossAI.mouse_hit`; sim hepsinin isabet ettiğini varsayar); Wave Blast ön kolonun (ilk `Army.FRONT_SLOTS` form) skill'lerini `skill_delay_s` geciktirir.
  - Armor Stance süreli direnç ekler; Royal Summons `add_hp_pct` canlı Tank çağırır (`CombatSim.add_summons`, coin 0, Boss ölünce gider); Regen Mark ya da Earth Poison altındayken durur; Milestone Boss `phase_hp` altında Phase 2'ye girer (saldırı hızı +`speed_add`, bekleme −`cd_cut`). Sim (`sim.fight(kit=…)`) Armor Stance, Phase 2, çağrılar ve Regen kuralını aynı şekilde modeller.
- **Kart mekanikleri (adım 5, GDD §9.5):** stat kartları `StatSystem` üzerinden gelir; mekanik kartlar gerçek mekaniği uygular (sim `sim_value` yaklaşımını kullanır, sapma prototipte ölçülür).
  - `CombatSim.mods` (`RunManager._card_mods`): koşullu çarpanlar `cond_mult` içinde (Executioner's Mark canı `low_hp_threshold` altı, Riptide yavaşlamış, Abyssal sıfır direnç, Nature's Ward sabitlenmiş — yalnızca Majimon), Mark bonusu, Chilling Field (Hero'nun önünde `chill_radius_px`, yığın başına +`chill_area_per_stack` alan), Permafrost (Soak + Poison bir kez `permafrost_freeze_s` donma, Poison +%100), Magma Tempest (Burn + Stun: sn başı Max HP payı, Boss'ta /`boss_pct_hp_div`), Tremor Echo (stun bitince `poison_wave_radius_px` zehir dalgası), `all` (Soul Siphon frenzy × Circle of Rebirth taşan iyileşme; `RunManager._card_tick`).
  - `Army.fx` (`Army.card_fx`): Blinding Radiance işaretliye kritik, Solar Eclipse (Mark + Shred altında Void skill'i kesin kritik), Eternal Fire (Fire/Air normal saldırısı havuzun tamamını deler, Air Burn uygular), Tailwind delme artışı, Kinetic Burst (Naji kritiği `kinetic_radius_px` dalga + geri itme), Skill Echo (`skill_echo_power` güçle tekrar), Cataclysmic Convergence (her N. skill ekran novası × `convergence_nova_mult`), Tremor/Abyssal yük hızları `1 + yığın × (değer − 1)` (`CardOffer.stack_rate`), Soak/Root/Pull büyüklükleri.
  - `RunManager`: Chain Strike (`_chain_strike`, her `chain_strike_every`. vuruş en yakın `chain_strike_targets` düşmana), Backline Hunter, Golden Crit (son isabet kritikse coin +; DoT öldürmesi kritik sayılmaz), Wildfire Spread (`CombatSim.spread_burn`), Vampiric Harvest (her `vampiric_kills` öldürmede), Circle of Rebirth infaz iyileşmesi ve taşan iyileşme (`_heal`), Soul Siphon `frenzy_duration_s`. Görsel: `EventBus.card_effect` → world_view halkası (`Visuals.CARD_FX`).

### 4.4. Run durum makinesi (`RunManager`)

```
IDLE → START (başlangıç katı S, 0 MonCoin, tam Stamina, B = Rekor Boss)
     → F1 … S−1 atlanır (coin yok; Boss Pass sayacı, Ascension yükü, kart hakları; savaş yok) + Head Start MonCoin'i
     → PREP (Revive durağı; MonCoin ya da kart varsa; Start Floor / Auto Floor Start)
     → her katta: OVERRUN (ordu katı eritiyorsa) | FIGHT (katın tek canavar akışı; F ≤ B ise Cruise: trail_count yuva)
     → (Boss katı) BOSS_PASS (F ≤ B) | BOSS → BOSS_REWARD
     → (F % card_every_floors == 0) card_floors.append(F)   (ekran açılmaz; Select Card)
     → FLOOR_TRANSITION (`cruise_floor_transition_s` / `floor_transition_s`, Swift March `swift_march_transition_s`; Overrun katında yok; otomatik kayıt, floor_snapshot) → …
     → END (ölüm | Retreat → SUMMARY; kapı → [ilk kez Act 1 ara sahnesi] → REBIRTH_SCREEN; Crown → final ara sahnesi)
     → NODE_SCREEN → IDLE
```

- **Act 2 akışı (adım 7, GDD §7; 9 Aralık 2026: Act 2'de kat sınırı yok):** yalnızca **F100** kapı Boss'u (R0) run'ı bitirir: `RunManager._end(&"gate")`; `game/scenes/main.gd::_after_run_end` Act 1 ara sahnesini, sonra `game/scenes/main.gd::show_rebirth`'ü açar. Act 2'de `Formulas.gate_floor(R)` ve üstündeki basamak Boss'ları (F110 … F190) ilk kesimde hak biriktirir, run sürer (`EventBus.rebirth_right_earned` → HUD bildirimi; Özet'te `ui.summary.rebirth_rights`). Bekleyen hak `game/autoload/profile.gd::rebirth_rights` (`game/scripts/systems/formulas.gd::rebirth_rights`); `Profile.do_rebirth` hepsini birden kullanır (`game/autoload/profile.gd::grant_rebirth_steps`: R ve RC), sonra tek sıfırlama yapar. F200 kesilince bekleyen haklar sıfırlama olmadan işlenir (`RunManager._on_boss_killed`), sonra Crown. `Formulas.max_floor`: R0 → F100, R ≥ 1 → F200, Crown → F999. "Later" Node ekranına döner; `Profile.rebirth_ready()` doğruyken Node ekranında altın **Rebirth** düğmesi bekler (R ≥ 1'de "Rebirth Tree"). `Profile.do_rebirth` Node ağacını (Root hariç; Keep Merge ile Merge Mastery de kalır), NC, MC (Mutate Abundance II: `mutate_abundance_rebirth_mc`) ve `boss_killed_cycle`'ı sıfırlar; Remembered Path `Formulas.remembered_path_floor(R)`'ye kadarki Boss'ları kesilmiş sayar ve her birinin `Formulas.boss_mutatecoin(tier)` MC'sini verir; +`rebirth_rc_per_rebirth` RC. F200 Boss'u (Crown yoksa) `Profile.take_relic` → `_end(&"crown")` → final ara sahnesi → Node ekranı. Auto-Node Architect run sonunda `Profile.fill_template(node_template)` çalıştırır (Prolog sonrası hariç).
- **Endless (adım 8, GDD §8):** Crown'dan sonra kat tavanı F999. `Profile.asc` (Eternal Ascension), `endless_record`, `endless_rewarded` (ilk değerleri `act2_last_floor`) ve `eternity_complete` kayıtta `endless` altında durur. Run başında `RunState.record_at_start = Profile.endless_record`; düşmanlar `Profile.asc` ile doğar (`CombatSim.add_floor/add_boss(..., asc)` → `Formulas.enemy_floor`), coin gerçek kattan gelir. Boss kesimi ve Boss Pass `Formulas.asc_charge` kadar yük verir (`RunState.asc_charges`); `RunManager._end` Crown dışındaki her run sonunda yükü `Profile.asc`'a ekler ve rekoru günceller. Boss kesiminde `Formulas.endless_rc_gain` kadar RC anında profile yazılır (`run.rc_earned`, Özet'te görünür); `endless_rewarded` aynı eşiğin tekrar ödenmesini engeller (kayıttan dönüş, tekrar kesim). F999 Final Boss → `eternity_complete`, `_end(&"f999")` → Eternity ara sahnesi → Ascension ekranı. Esneyen tavanlar: `Spending.level_cap(run)` + `Formulas.endless_cap_bonus(F)`; `RunManager.regen_per_s` / `damage_reduction` F > 200'de Endless tavanlarını kullanır (tavansız `StatSystem.raw` toplamı üzerinden, sim gibi). Görsel: `Visuals.region_color(F)` Endless'ta bölge rengine Eternal morunu karıştırır (zemin ve HUD rengi).
- **Fusion (adım 7, GDD §4.5):** `RunState.fusions = {fid: {stars, units_naji, units_a, units_b}}`; `FusionTable.fuse` NovajiMon ve iki Evolved sınıftan birer ★ (ve o yıldızın birim gücünü) harcar, ücret `Formulas.fusion_fee(F)`. Fusion formları `Army.form_list` içinde sınıf formlarından sonra gelir (`fusion: true`, `elems: [a, b]`); vuruş her element için ayrı `_element_hit` çağırır. Ağırlıklı yıldız (`RunState.weighted_stars`): Evolved ★ = 1, Fusion ★ = `fusion_star_weight`. **Fusion Reserve:** `RunManager._pay` her MonCoin gelirinin `automation.fusion_reserve` payını `RunState.fusion_bank`'a ekler; `Spending.spendable` = MonCoin − kumbara; ücret önce kumbaradan düşer. **Auto-Fusion Favorite** yalnızca favori tarifleri, sim (`auto_spend(run, true)`) tüm tarifleri üretir.

- **Prolog (GDD §6.2):** ayrı durum yoktur. `Profile.prologue_done` yanlışken `game/scenes/main.gd::revive` önce ara sahneyi oynatır, sonra sıradan bir run başlatır. `RunManager._end` ilk run'da NodeCoin'i Root fiyatına tamamlar.
- **Stamina (GDD §2.6):** `RunState.stamina` / `max_stamina` (kayıtta). `game/autoload/run_manager.gd::_stamina_tick` her savaş adımının başında çalışır; `game/autoload/run_manager.gd::stamina_draining` FIGHT, BOSS ve FLOOR_TRANSITION'da doğrudur (PREP ve OVERRUN'da yanlış; Boss 12 Aralık 2026 (3)'ten beri tüketir). Tüketim `game/autoload/run_manager.gd::stamina_drain_per_s`. 0'da run `&"exhausted"` ile biter. Boss kesimi ve Boss Pass Stamina'yı doldurmaz (12 Aralık 2026 (3)); `game/autoload/run_manager.gd::refresh_max_stamina` stat değişince. `EventBus.stamina_changed` HUD'u besler. Testlerde `RunManager.stamina_free` tüketimi kapatır. **Basamak:** Max Stamina çarpanı Rebirth sayısına değil Rekor Boss'a bağlıdır (`Formulas.stamina_steps(Profile.record_boss())`); `game/autoload/run_manager.gd::_on_boss_killed` yeni Rekor Boss'ta `refresh_max_stamina` çağırır; Stamina yalnızca kazanç kadar artar. **Yumuşak Upgrade tavanı (GDD §5.2):** `Spending.level_cap` artık alımı durdurmaz; `Formulas.upgrade_cost(base, L, cap)` tavanın üstündeki her seviyeye `upgrade_overcap_growth` uygular, sağ panelde tavanın üstündeki satırın ayrıntısı altın olur, fiyat ipucu ek ücreti açıklar (`game/scenes/ui/right_panel.gd::_refresh_rows`). Özet ekranı bitiş nedenine göre Node önerir (`game/scenes/ui/summary.gd::_ready`).
- Momentum Climb (GDD §2.4; başlangıç katı ve Revive durağı 10 Aralık 2026 (3); bitirilmiş bölge kuralı ve başlangıç parası 10 Aralık 2026 (4)): `game/autoload/run_manager.gd::start_run` (`start` = `Profile.start_floor`; 0 = en yüksek) katı `game/autoload/run_manager.gd::max_start_floor` ile sınırlar: Head Start yoksa 1, varsa `Formulas.top_start_floor(Profile.cycle_cleared)` (F1 ile `max_floor − 1` arası). `Profile.cycle_cleared` bu döngüde bir run'ın **oynayarak** geçtiği en yüksek Boss katıdır (`_on_boss_killed` ve `_boss_pass` yazar, `Profile.do_rebirth` sıfırlar; Remembered Path'in Boss'ları saymaz; eski kayıtta yoksa `record_boss()`). Sim karşılığı `tools/sim.py::Profile` `cycle_cleared` ve `start_drop` (sim oyuncusu başlangıç katında takılırsa bir bölge aşağıdan başlar). Seçici seçenekleri `game/autoload/run_manager.gd::start_floors` (F1 ve en yüksek başlangıca kadar her bölgenin ilk katı; `game/scenes/ui/node_tree_screen.gd::_fill_start_pick`, Head Start yokken kilitli ipucu `ui.nodes.start_floor_locked`).
  - **Atlanan katlar (oynanmaz):** F1 … S−1 için `game/autoload/run_manager.gd::_skip_floor` coin vermez; Boss katında Ascension yükü ve `bosses_passed`, kart hakkı (`game/autoload/run_manager.gd::_card_right`), `blitz_floors` sayacı. Atlanan aralık `RunManager.blitz_to` (= S−1); `EventBus.blitz_finished(1, S−1, mc, 0)` HUD bildirimini (`ui.climb.blitz_reward`) açar. Başlangıç parası: `Formulas.head_start_moncoin(S, density, head_start + Swift Return)` × `moncoin_pct` × Rebirth çarpanı (`CombatSim.whole`).
  - `PREP` (Revive durağı): `run.moncoin > 0` ya da bekleyen kart varsa `game/autoload/run_manager.gd::_enter_prep` kat anlık görüntüsünü `"prep": true` ile alır (yeniden açılınca `resume` ödemeyi tekrarlamadan durağa döner), `auto_pick_cards` ve `Spending.auto_spend` çalıştırır. Durakta düşman doğmaz, Stamina azalmaz, ordu ve Mouse görsel olarak işler. `game/autoload/run_manager.gd::leave_prep` (HUD Start Floor düğmesi) `_begin_floor`'u çağırır; `game/autoload/run_manager.gd::auto_start_on` (`auto_wave_start` Node'u = Auto Floor Start + `Profile.automation["wave"]`, şeritte "Start") açıksa durak ilk adımda otomatik alımdan sonra biter. `RunManager.force_floor_start` (testler, `--autoplay`) durağı hep atlar; `--prep` bunu ve Auto Floor Start anahtarını kapatır (durak görünür).
  - `OVERRUN`: `game/autoload/run_manager.gd::_try_overrun` her savaşılan katın başında `army_dps() × overrun_s ≥ CombatSim.floor_hp(kat)` ise katın bütün akışını hasarsız doğurur (`add_floor(..., harmless)`); `overrun_floor_s` sonra hepsi ölür (coin öldürmeyle, Cruise'da `coin_scale` ile), Stamina azalmaz, `_floor_done` kat geçişini atlar (`RunManager.overrun`). Kesilmemiş Boss yine savaşılır. `RunManager.no_overrun` (testler) her katı savaştırır.
  - **Kat akışı (`FIGHT`; dalga yok, karar 10 Aralık 2026 (5)):** `game/autoload/run_manager.gd::_start_fight` `CombatSim.add_floor(F, density, …, count = RunManager.floor_count)` ile katın bütün yuvalarını kalabalık akışın saatine göre (`Formulas.slot_spawn_s`: `floor_groups` grup, grup k `k × group_every_s`'de, üyeler `group_spread_s` içinde, Sürü grubun arkasından; karar 10 Aralık 2026 (7)) sıraya koyar; `game/autoload/run_manager.gd::_floor_count` = `Formulas.floor_slots(density)`, Cruise'da `Formulas.trail_count(yuva, trail_thin)` (öldürme coin'i × `trail_coin_scale`, katın toplamı korunur). `RunManager.floor_creatures` (= `CombatSim.floor_members`) ve `game/autoload/run_manager.gd::creatures_left` HUD sayacını (`ui.hud.wave` "Enemies {left}/{total}") besler. Akış bitince (`FIGHT` ya da `OVERRUN` ve sahne boş) `game/autoload/run_manager.gd::_on_floor_fight_cleared` `EventBus.fight_cleared(kat)` yayar, savaşılan katta sandık ve tüccarı çalıştırır, sonra Boss / Boss Pass / kat sonu gelir. Dalga arası bekleme, Continuous Wave ve `WAVE_GAP` durumu kalktı; Kat Öfkesi (`floor_rage_*`) `RunManager.rage_mult` içinde katın süresine bakar.
  - `BOSS_PASS`: bu döngüde kesilmiş Boss savaşılmaz; coin, can %100 ve Endless Ascension yükü verilir (MC/RC verilmez).
- **Resolve (GDD §2.4):** `Profile.resolve` (kayıtta `resolve`). Run başında `RunState.resolve = Profile.resolve` sabitlenir; `game/autoload/stat_system.gd::rebuild` `"resolve"` kaynağını ekler (`dmg_all_pct`, `hero_hp_pct`, `stamina_pct` = `resolve_per_stack` × yük). İlk kez kesilen Region Boss `RunState.new_boss`'u işaretler; `RunManager._end` `Formulas.resolve_after_run(yük, new_boss, ölüm ya da yorulma)` yazar; `Profile.do_rebirth` sıfırlar. HUD: kat numarasının yanındaki rozet (`ui.climb.resolve`, ipucu `ui.climb.resolve_tip`).
- **Rebirth ölçeği (GDD §7.1):** `RunManager._reset_run_side` `CombatSim.dmg_mult = Formulas.rebirth_enemy_dmg_mult(Profile.rebirths)` yazar; `add_floor` / `add_boss` / `add_summons` düşman hasarını bununla çarpar. Boss canı `Formulas.boss_hp` içinde `boss_act2_mult` ile büyür.
- `BOSS_REWARD` sırası sabittir: coin → MC (döngüde ilk kesimse) → Endless RC ve Ascension → can %100 → `boss_killed_cycle` (Rekor Boss) (GDD §15.5).
- **Kart hakları (GDD §9.1):** her `card_every_floors` (10) kat temizlenince `RunState.card_floors` listesine kat eklenir (`pending_cards()` = uzunluk); Boss'un kesilmesi ya da geçilmesi fark etmez. Kart seçimi durum makinesinde bir durum **değildir**: `card_picker.gd` katmanı Select Card (ya da `K`) ile açılır ve `RunManager.card_open = true` yapar (savaş adımları durur, arayüz çalışır). Teklif hak ilk gösterildiğinde `RunManager.card_offer` ile üretilir ve `RunState.offer`'da seçime kadar kalır (Later aynı teklifi geri getirir; kayıt adım 6). `pick_card` kartı ekler; Double Card tetiklenirse teklifin kalanı `double_left` ile ikinci seçime açık kalır, yoksa hak düşer. `reroll_cards` Card Reroll hakkını kullanır (Double Card seçiminde kapalı). Tuşlar: 1–4 kart, K/Esc Later. END'de kalan haklar özete `cards_unpicked` olarak yazılır.
  - **Auto-Pick Cards** (Node `auto_pick_cards`, GDD §9.1): Node alınmış ve Realm Auto şeridindeki anahtar açıksa (`Profile.automation["cards"]`) hak geldiği an `RunManager.auto_pick_cards` → `CardOffer.generate()` + `CardOffer.auto_pick()` çalışır: en yüksek nadirlik, eşitlikte en soldaki; Reroll kullanılmaz, Double Card aynı kuralla ikinci kartı alır. `CardPicker` açılmaz, oyun durmaz, Select Card karosu gizlenir, "Auto-picked: {card}" bildirimi 2 sn görünür. Anahtar açılınca bekleyen haklar hemen seçilir. Referans: `tools/sim.py::pick_card_auto`.
  - Sim oyuncusu (`sim.do_run`): Auto-Pick Cards varsa her hak anında ve süresiz seçilir; yoksa bekleyen hakların hepsini hemen (atlanan katların haklarını Revive durağında) seçer; süre `CARD_OPEN_S` + hak başına `CARD_PICK_S`.
- Durumlar `enum State` olarak tanımlanır. Geçişler yalnızca `RunManager._enter(state)` içinden yapılır ve her geçiş bir `EventBus` sinyali yayar.
- **Uygulama (adım 3; 10 Aralık 2026 (5)):** `enum State { IDLE, PREP, FIGHT, BOSS, FLOOR_TRANSITION, END, OVERRUN }` ve ayrı `enum Zone { NEW_GROUND, CRUISE }`. Cruise katı `FIGHT` durumunda `zone == CRUISE` ile oynanır (yuva sayısı `trail_count`, öldürme coin'i × `trail_coin_scale`). Boss Pass anlıktır (`RunManager._boss_pass`; `EventBus.boss_passed`). Overrun kararı `RunManager.army_dps` ile verilir (Mouse + ordu, `Army.expected`; `sim.army_total_dps` ile aynı). Ekran akışı `scenes/main.gd`: ölüm/Retreat → Özet → (Upgrade) Node Tree → Revive; Prolog → ara sahne → Node Tree. Kayıt yok (adım 6); profil bellektedir.

### 4.5. EventBus sinyalleri

Oyun mantığı UI'ya hiç dokunmaz; UI yalnızca bu sinyalleri dinler. Listedeki imzalar ilk yazımda kesinleşir; değişirse bu tablo güncellenir.

| Sinyal | Önerilen imza | Yayan |
|---|---|---|
| `enemy_killed` | `(role: StringName, coins: float, is_boss: bool)` | combat_sim |
| `rebirth_right_earned` | `(rights: int)` | run_manager (`_on_boss_killed`): Act 2 basamak Boss'u ilk kez kesildi; bekleyen hak sayısı |
| `mouse_cast` | `(target: Vector2, manual: bool)` | run_manager (`_cast`): büyü elden çıktı; ana karakterin Cast klibi; `manual` = oyuncunun tıklaması (Auto-Strike değil), ses buna bakar |
| `mouse_landed` | `(pos: Vector2, manual: bool, crit: bool)` | run_manager (`_land`): büyünün hasarı işlendi; `crit` = en az bir kritik. Ses: kritikte `crit`, değilse `hit` (Auto-Strike −6 dB) |
| `run_intro` | `(kind: StringName, seconds: float)` | run_manager (`begin_intro`): Revive esi; kind `revive` ya da `get_up` |
| `fight_cleared` | `(floor_num: int)` | RunManager (katın canavar akışı bitti; dalga yok) |
| `floor_cleared` | `(floor_num: int)` | RunManager |
| `boss_killed` | `(floor_num: int, first_in_cycle: bool)` | RunManager |
| `card_offered` | `(card_ids: Array, rerolls_left: int)` | RunManager (`card_offer`, `reroll_cards`) |
| `currency_changed` | `(currency: StringName, value: float)` | Profile / RunState |
| `run_ended` | `(reason: StringName, floor_num: int)` (`reason`: `death`, `retreat`, `gate`, `crown`, `f999`) | RunManager |
| `rebirth_done` | `(rebirths: int)` | Profile |
| `fusion_made` | `(fid: String, stars: int, discovered: bool)` | FusionTable (HUD bildirimi, Fusion sekmesi) |
| `rb_bought` | `(id: String)` | Profile (Rebirth ekranı yenilenir) |
| `achievement_unlocked` | `(id: String)` | AchievementSystem (SteamBridge, bildirim, ana menü sayacı) |
| `profile_loaded` | `()` | SaveManager (`load_slot`; SteamBridge `sync_all`) |
| `moncoin_paid` | `(amount: float)` | RunManager (`_pay`: kesim, Boss ödülü, Boss Pass, sandık; yalnızca denge günlüğü dinler) |
| `node_bought` | `(id: String, level: int, cost: float)` | Profile (`buy_node`; yalnızca denge günlüğü dinler) |
| `test_clicker_toggled` | `(on: bool, cps: int)` | TestClicker (`set_on`, açıkken hız değişince `step_rate` / `next_rate`; yalnızca denge günlüğü dinler) |
| `majimon_attacked` | `(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | Army (hedef başına; world_view gövdenin saldırı klibini başlatır, ışın çizmez) |
| `army_changed` | `()` | Spending (birim, Evolve, Power/Passive seviyesi) → `RunManager.mark_dirty` |
| `class_evolved` | `(cid: String, stars: int)` | Spending (HUD bildirimi) |
| `card_earned` | `(pending: int)` | RunManager (HUD rozet zıplaması, ilk hak ipucu) |
| `card_picked` | `(card_id: String, auto: bool)` | RunManager (`auto`: HUD "Auto-picked" bildirimi) |
| `card_effect` | `(kind: StringName, pos: Vector2, radius: float)` | Army / CombatSim / RunManager (kart mekaniği halkası) |
| `boss_ability` | `(id: String)` | BossAI (HUD uyarısı, dünya efektleri) |
| `boss_phase` | `()` | BossAI (Milestone Phase 2 uyarısı) |
| `projectile_destroyed` | `(pos: Vector2)` | RunManager (Mouse Boss mermisini düşürdü) |
| `hero_skill_used` | `(id: StringName, seconds: float)` | RunManager (`use_skill`; world_view halkası, ana karakter Cast klibi) |
| `boss_charge` | `(what: StringName, pos: Vector2, value: float)` | RunManager (`what`: `start` / `broken` / `hit`; HUD uyarısı, world_view) |
| `chest_dropped` | `(pos: Vector2, seconds: float)` | RunManager (`_drop_chest`; ilk sandık ipucu) |
| `chest_opened` | `(pos: Vector2, moncoin: float, nodecoin: float)` | RunManager (`_open_chest`; HUD bildirimi, uçan sayı) |
| `shop_offered` | `(ware_ids: Array)` | RunManager (`_open_offer`; HUD ipucu) |
| `ware_bought` | `(ware_id: String)` | Spending (`buy_ware`; HUD bildirimi) |

### 4.6. Sayılar

- `float` (64 bit): MonCoin, NodeCoin, HP, Stamina, hasar, fiyatlar; küçük değerler Tam Sayı Kuralı ile hep tam sayıdır (GDD §3.9, §4.3). `int`: MC, RC, seviyeler, katlar, Ascension, sayaçlar.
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
- **Uygulama (adım 6):**
  - `SaveManager.request_save()` aynı karedeki tetikleri tek yazıma toplar (`call_deferred`). `save_now()` hemen yazar; pencere kapanırken (`NOTIFICATION_WM_CLOSE_REQUEST`) ve menüdeki Quit'te çağrılır.
  - Belge `build()` = `Profile.to_dict()` + `save_version` + `game_version` + `run` (`RunManager.save_dict()`; run yokken, Prolog'da ve run bitince `null`).
  - Run kaydı iki parçadır:
    - `snapshot`: `_begin_floor` başında alınır; `RunState.SNAPSHOT_KEYS`, `combat_rng` durumu ve Continuous Wave anahtarı.
    - `live`: anında güncellenir; `RunState.LIVE_KEYS` (kartlar, `card_floors`, `offer`, `rerolls_left`, `double_left`, `last_card_floor`, `mc_earned`), `nc_floor_paid`, `card_rng` ve `twin_rng` durumu.
    - RNG durumları 64 bit olduğu için metin olarak yazılır.
  - `RunManager.resume(saved)` snapshot'ı, sonra live'ı açar, katı `_begin_floor` ile yeniden başlatır ve `nc_floor_paid`'i geri koyar. `_pay` o katın NC'sini yalnızca `nc_floor_seen − nc_floor_paid` aşımı kadar profile yazar (GDD'deki `nc_floor_earned_at_snapshot`).
  - Kart hakkı yalnızca `floor_num > last_card_floor` iken doğar; tekrar oynanan kat ikinci hak vermez. Teklif, Later ya da çıkıştan sonra aynı gelir.
  - JSON sayıları float döner. `RunState.unpack` ve `Profile.from_dict`, alanın tipine göre `int()` çevirir.
  - Okuma `JSON.new().parse` ile yapılır; bozuk `.json` motor hatası basmaz, `.bak` denenir. `migrate` her sürümü sırayla yükseltir (şimdilik sürüm 1).
  - Profil yuvaları: `user://save_{0..2}.json`, son yuva `user://meta.json`. Ana Menü → Profile ile yuva seçilir; seçimde önce mevcut yuva yazılır.
  - Kayıt silme (karar 12 Aralık 2026, GDD §14.3): `game/scenes/ui/main_menu.gd::_delete_button` dolu yuvanın yanına çöp kutusu koyar. İlk tıklama `DELETE_ARM_S` (3 sn) kurar, ikinci tıklama `profile_deleted` sinyalini verir. `game/scenes/main.gd::_delete_profile` `game/autoload/save_manager.gd::delete_slot` ile `.json` / `.bak` / `.tmp` dosyalarını siler; etkin yuvada önce `RunManager.suspend`, sonra `load_slot` (yeni profil). Menü `show_menu(notice)` ile seçici açık ve "Profile deleted" yazısıyla döner.
  - Run tohumu `Profile.run_seed()` = `hash([profile_seed, runs])`.

### 4.8. Yerelleştirme (yalnızca İngilizce)

- `res://i18n/strings.csv` (`keys,en`), Project Settings → Localization: yalnızca `strings.en.translation`, `locale/fallback = "en"`. Açılışta `TranslationServer.set_locale("en")`.
- Her `Label`/`Button` metni `tr("anahtar")` ile verilir; değişkenli metinler `tr(key).format({...})` ile doldurulur. `.gd`/`.tscn` içinde oyuncuya görünen sabit metin bulunmaz (geliştirici menüsü hariç).
- Anahtar aileleri: `ui.*`, `story.*`, `node.<id>.*`, `rb.<id>.*`, `card.<id>.*`, `class.<id>.*`, `region.<idx>.*`, `fusion.<a+b>.*`, `boss_ability.<id>.*`, `passive.<el>.text`, `upgrade.<id>.name`, `role.<id>.name`, `element.<id>.name`, `rarity.<id>.name`, `ach.<id>.*`.
- Yeni metin önce `content.py` §11'e eklenir, sonra `export_json.py` çalıştırılır. Anahtar CSV'ye elle eklenmez.

### 4.9. Kodlama sırası (GDD §15.7)

1. `GameData` + `Formulas` + `tests/run_tests.tscn`. **Tüm vektörler geçmeden ilerlenmez.** (Tamamlandı, 2026-12-08.)
2. Realm (yer tutucu şekillerle, bkz. §4.10): Hero, Mouse, tek düşman rolü, kat döngüsü, MonCoin, Mouse Attack ve Hero Vitality Upgrade'leri.
3. Ölüm → Özet → Node ekranı (Root + 4 dal) → Revive (seçilen başlangıç katı) ve Momentum Climb: Rekor Boss, Boss Pass, başlangıç katı, Cruise.
4. Ordu: NajiMon, sınıf Unlock'ları (MC), Evolve, pasifler, harcama algoritması.
5. Boss: kit yetenekleri, öfke, kontrol kuralları; kart teklifi ve 42 kart.
6. Kayıt sistemi ve Prolog/FTUE.
7. Rebirth, Fusion, Rebirth ağacı (Act 2). (Tamamlandı, 2026-12-08.)
8. Endless, Ascension, F999. (Tamamlandı, 2026-12-08.)
9. Steam, cila. (Kod tarafı tamamlandı, 2026-12-08: başarımlar, SteamBridge, geliştirici menüsü, performans testi. GodotSteam eklentisi, App ID, Steam Cloud ayarı, dışa aktarma ve sanat/ses açık işlerdedir.)

### 4.10. Görseller: sprite varsa sprite, yoksa yer tutucu (GDD §13, §18)

- Her görsel varlık veriden gelen bir yolla yüklenir: `res://art/<tür>/<id>.png` (`game/scripts/systems/visuals.gd::texture`); yol id'den türetilir, kodda sabit yazılmaz. Dosyalar §4.12'deki hatla üretilir.
- Dosya yoksa aynı yerde renkli bir yer tutucu çizilir: renk elemente, şekil düşman rolüne göre seçilir (Ön Sıra kare, Tank büyük kare, Arka Sıra üçgen, Sürü küçük daire, Boss büyük şekil; `game/scripts/systems/visuals.gd::draw_shape`).
- Çarpışma ve hedefleme boyutu görselden bağımsızdır (`game/scripts/systems/visuals.gd::body_radius`). Sprite değişince oynanış değişmez.

| Tür | Dosya | Kim çizer |
|---|---|---|
| Ana karakter, LunaMon | `art/hero/hero.png`, `art/companion/lunamon.png` | `game/scenes/realm/world_view.gd::_draw`, `game/scripts/systems/visuals.gd::draw_lunamon` |
| Temel / Evolved Majimon | `art/majimon/<sınıf>.png`, `<sınıf>_evo.png` | `game/scripts/systems/visuals.gd::form_texture` → `game/scenes/realm/world_view.gd::_draw_army`; ikonlar `game/scripts/systems/visuals.gd::draw_majimon` |
| Fusion | `art/fusion/<a>_<b>.png` (tarif `a+b`) | aynı; ikon `game/scripts/systems/visuals.gd::draw_fusion` |
| Düşman, Boss | `art/enemy/<ad>.png` (`game/scripts/systems/visuals.gd::slug`) | `game/scripts/systems/visuals.gd::enemy_texture`: katın bölgesindeki `regions.json` yaratıklarından rolü uyan |
| Bölge katmanları | `art/regions/rNN_ground.png`, `rNN_top.png`, `rNN_front.png` | `game/scripts/systems/visuals.gd::region_layer` → `game/scenes/realm/world_view.gd::_draw_back`, `game/scenes/realm/world_view.gd::_draw_front` |
| Kart | `art/cards/<kart>.png` + `art/cards/layout.json` | `game/scenes/ui/card_picker.gd::_picture_card`, `game/scripts/systems/visuals.gd::card_layout` |

- **Boyut:** sprite, kendi çözünürlüğünden bağımsız olarak türünün yüksekliğine küçültülür (`game/scripts/systems/visuals.gd::SPRITE_H`, dünya pikseli; genişlik `SPRITE_MAX_ASPECT` ile sınırlı; `game/scripts/systems/visuals.gd::draw_sprite`). Yardımcı `draw_sprite` çizdiği düğümün filtresini `Linear + mipmap` yapar; mipmap içe aktarım varsayılanıdır (`project.godot` `[importer_defaults]`).
- **Dünya ölçeği (kullanıcı kararı, GDD §18):** dünya Realm alanının (900×720) tamamını doldurur, HUD kartları üstünde yüzer. Tek ayar `game/scripts/systems/visuals.gd::WORLD_SCALE` (varsayılan 900/640); dünya boyutu `Visuals.world_view_size`, savaş şeridi (`COMBAT_BAND_H` = 360) `Visuals.world_origin` ile dikeyde ortalanır. `CombatSim` koordinatları değişmez; ölçek yalnızca görüntüyü etkiler.
- **Yüksek çözünürlüklü çizim:** `SubViewport` dünyayı `game/scripts/systems/visuals.gd::RENDER_SCALE` (2) katı pikselle çizer (`canvas_transform` ölçeği), kapsayıcı `WORLD_SCALE / RENDER_SCALE` ile gösterir (`game/scenes/realm/realm.gd::_ready`). Fare koordinatı `canvas_transform` ile dünya pikseline döner; `world_view.gd` değişmedi.
- **Çizim sırası (`world_view.gd`):** `_back` alt düğümü (üst şerit + zemin karosu + uzak atmosfer partikülleri, `Nearest`, üst düğümün arkasında) → yer gölgeleri (`game/scenes/realm/world_view.gd::_draw_shadows`: bütün gövdelerden önce) → ordu (alt satırlar önde, etiketler en son) → ana karakter, LunaMon → düşmanlar (alt şeritler önde; Blitz'te soluk mavi, vuruşta parlak) → imleç geri bildirimi, Mouse büyüleri (§4.13) → mermi, halka, sayı → `_front` alt düğümü (yakın atmosfer partikülleri, sonra alt ön plan şeridi; `z_index` 1). Üç harita katmanı `_scroll` ile aynı hızda sola akar (tempo: §4.14). Bölge görseli yoksa dama zemin çizilir (`game/scenes/realm/world_view.gd::_draw_ground`).
- **Formasyon:** 3 sütun × 4 satır (`FORMATION_X`, `FORMATION_Y`), ana karakterin solunda. `game/scenes/realm/world_view.gd::_sync_army` her karede `Army.forms` listesini **sınıf başına tek kayda** çevirir (`_army`: Evolved varsa o çizilir, temel birimler aynı etikette; her Fusion ayrı kayıt) ve yuvaları `_slots` sözlüğünde tutar: kayıt sahnede kaldıkça yuvası değişmez, yeni gelen en küçük boş yuvayı alır; yuva kalmadıysa daha güçlü gelen (toplam `Army.form_dps`) en zayıfın yerini alır, kalanlar "+N" rozetindedir. Majimon'lardan hedefe uçan ışın çizilmez (`_on_shot` yalnızca saldırı klibini başlatır; efekt görseli olmayan skill için halka).
- Animasyonlar henüz yok: sprite'lar tek karedir; LunaMon hafifçe nefes alır, yer tutucular ölçek / yanıp sönme efekti kullanır.

### 4.11. UI/UX referans tasarımları

- Görsel referans: **Majimon UI/UX Referans Tasarımları**. Yerel kopya: `Majimon UI UX Referans Tasarımları.html` (proje kökü; kendi içinde paketlenmiş 16 sayfa, fontlar gömülü). Çevrim içi tuval: https://claude.ai/artifact/G55bKPAPb1iivtu6NBwpzp. 1280×720 boyutunda 15 ekran, bir UI Kit sayfası ve paylaşılan bir Realm savaş alanı bileşeni (`RealmField`, `mode` = realm / blitz / newground, `cards` = bekleyen kart sayısı) içerir. Ekranlar: UI Kit, Main Menu, Momentum Climb (Blitz), New Ground, Realm (Upgrade / MajiMon / Fusion), Card Pick, Cutscene, Run Summary, Node Tree, Rebirth, Ascension, Settings, Pause. Revive → Momentum Climb → Select Card → Card Pick ve Realm sekmeleri Play ile tıklanabilir.
- **Stil (GDD §12.2.1, §13.1):** dünya ve karakterler pixel art (640×360 SubViewport, Nearest); arayüz modern: yuvarlak koyu lacivert karolar (radius 14–22), yumuşak dikey degrade, altın `#F2C94C` seçim çerçevesi ve onay rozeti, koyu daire sayı rozetleri, elmas sekmeler (etkin olan büyük ve yukarıda), altın birincil düğme. Godot'ta tek Theme kodla kurulur: `game/ui/theme/ui_theme.gd::get_theme` (StyleBoxFlat). Yardımcılar: `UiTheme.font` (rol: title = Fredoka 700, button = Fredoka 600, body = Nunito 700, body_heavy = Nunito 800; değişken font + `FontVariation`), `UiTheme.card`, `UiTheme.pill`, `UiTheme.label`, `UiTheme.title_label`, `UiTheme.backdrop`, `UiTheme.make_gold`, `UiTheme.make_icon_button`. Simgeler sanat gelene kadar kodla çizilir: `game/ui/ui_icon.gd` (`UiIcon`). Fontlar `game/ui/fonts/` (Latin alt kümesi, lisans `OFL.txt`).
- **Uygulanan ekranlar (adım 0–3):** Main Menu (`main_menu.gd`), Realm HUD (`hud.gd`: bölge/kat kartı + bölge rozeti, kalan canavar kartı (`Enemies {left}/{total}` / `Region Boss`) + tek ilerleme çubuğu + öfke rozeti, Retreat / Pause simge düğmeleri, coin hapları, bildirim kartı, alt HP kartı), sağ panel (`right_panel.gd`: elmas sekmeler, x1/x10/Max, satırlar, Auto şeridi anahtarları), Run Summary (`summary.gd`), Node Tree (`node_tree_screen.gd`: tuval + ayrıntı paneli + Buy + gösterge), Cutscene (`cutscene.gd`: kartlar tek tek açılır). Sonradan eklenenler: Card Pick (adım 5), şablonlar ve Settings/Pause (adım 6), **Fusion sekmesi** (`fusion_page.gd`: envanter ızgarası, 3 yuvalı masa, sonuç satırı "???" / tarif adı, ücret ve Fuse; Collection 28 karo, tıklama favori; Favorites listesi + Auto-Fusion Favorite anahtarı) ve **Rebirth ekranı** (`rebirth_screen.gd`: sol kart teklif / "Rebirth N complete" / ağaç görünümü; sağda RC ağacı, üç yol + gizli Crown ve Eternal Power, ayrıntı kutusu ve Buy) (adım 7). HUD'da R ≥ 1 iken Rebirth Coin hapı, ilk Fusion fırsatında `ui.hint.fusion`. **Ascension ekranı** (`ascension_screen.gd`, adım 8): başlık + rekor hapı (+ Eternity Complete), Back / Revive; üç kart (düşman kaydırması, RC eşikleri, Eternal Power); F201 → F999 çubuğu (rekor, sıradaki Milestone, F999; çakışan etiket ikinci satıra iner); rekorun çevresinde 6 Boss eşiği; band ipucu. Node ekranında Crown'dan sonra **Endless** düğmesi. Özet'te Endless RC ve Ascension satırları. Henüz yok: "Cards this run", Momentum Climb sağ panel görünümü.
- **Select Card:** HUD'un sağ üstünde, bekleyen kart hakkı varken görünen altın çerçeveli karo; rozet bekleyen sayıyı gösterir, kısayol `K`. Card Pick ekranı yalnızca buradan açılır, oyunu durdurur; "Later" kapatır ve haklar bekler (§4.4, GDD §9.1).
- **Realm Auto şeridi (GDD §5.4, §12):** sağ panelin altında, her sekmede aynı yerde üç anahtar: Auto-buy Upgrades (Auto-Upgrade Node'u), Auto-buy Majimon (Auto-Recruit Majimon; Auto-Evolve varsa Evolve de), Auto-pick Cards (Auto-Pick Cards Node'u). Kilitli anahtar kesikli çerçeve + kilit simgesiyle gösterilir, ipucu `ui.auto.locked` ("Unlock: {node}"). Durum `profile.automation` içinde saklanır ve Rebirth'te korunur; anahtar Node ilk alındığında açık gelir.
- **Fusion sekmesinin altı:** Fusion Reserve kaydırıcısı (%0–50, `ui.fusion.reserve`) ve Excluded Classes çipleri (`ui.fusion.exclude`). Bu harcama kuralları artık Ayarlar'da değildir.
- **Settings (adım 6 sonrası uygulandı):** `settings_screen.gd`, `GameSettings`. Ayarlar ekranı Ana Menü'den ve oyun menüsünden (Esc ya da dişli; aşağıda) açılır.
  - Tuşlar `GameSettings.ACTIONS` InputMap eylemleridir; kod `GameSettings.pressed(event, eylem)` ile okur, sabit `KEY_*` kullanılmaz. İstisnalar: Esc, Card Pick'te 1–4 ve geliştirici F5.
  - Hasar sayıları ve VFX düzeyi `world_view.gd`'de okunur. Minimal: kart halkası yok, yalnızca skill efektleri. Balanced: ikincil vuruş efektleri yok. x6 halesi yalnızca Full'da.
  - Sayı biçimi `NumberFormat.scientific` ile uygulanır. Görülen ara sahneler `hints_seen["cutscene.<id>"]` içinde tutulur.
  - Ses kanalları (Master / Music / SFX) yoksa oluşturulur; ses dosyaları henüz yok.
  - **Oyun menüsü (Esc; GDD §12.1):** tek kart, iki kip (`game/scenes/ui/pause_menu.gd`, `in_run`). Run'da Realm onu Pause katmanı olarak açar (`RunManager.paused`); run dışında `game/scenes/main.gd::open_menu` katman 6'da açar (Back to <ekran> / Settings / Main Menu). Esc'in ne yapacağı saf bir işlevdir: `game/scenes/main.gd::esc_action` (Ayarlar açıksa kapat → menü açıksa kapat → run'da Pause aç/kapat → Ana Menü'de Ayarlar → öteki ekranlarda menü; hikâye ve run bitişinde hiçbiri). İlk satır dönülecek ekranın adını yazar: `game/scripts/systems/pause_menu_text.gd::back` (`ui.menu.back_to` + `ui.screen.<betik adı>`; run'da "Back to Realm", run dışında `open_menu` alttaki ekranın betik adını `screen` alanına yazar). Menü düğmesi (üç çizgi, `UiIcon` "menu") `UiTheme.menu_button`: Node Tree üst çubuğunda (`menu_requested`), Özet / Rebirth / Ascension'da `game/scenes/main.gd::_set_screen` sağ üst köşeye ekler. Ana Menü'de ayrı Node Tree düğmesi yoktur: oynanmış ve bekleyen run'ı olmayan profilde ana düğme Continue'dur ve `nodes_pressed` ile `show_nodes` açar (Enter da). Achievements düğmesi `achievements_pressed` → `game/scenes/main.gd::show_achievements`.
  - **Sekme çubuğu** (`game/scenes/ui/right_panel.gd::_build_tabs`, `_style_tabs`): `TAB_RECT` içinde üç `Button` (basınca tetiklenir), sayfalar `PAGE_TOP`'tan başlar; bekleyen alım noktası `game/scenes/ui/right_panel.gd::tab_waiting` ile `PIP_EVERY` saniyede bir hesaplanır. Alım parlaması `game/scenes/ui/right_panel.gd::_flash`. HUD Retreat düğmesi iki tıklamalıdır (`game/scenes/ui/hud.gd::_on_retreat_pressed`, `RETREAT_ARM_S`). Node Tree görünümü statik `_kept_zoom` / `_kept_pos` ile saklanır.
  - **Node karosu durumları (GDD §12.2):** `game/scenes/ui/node_tree_screen.gd::look` beş durumdan birini verir (`maxed`, `buy`, `short`, `locked`, `hidden`); `_refresh` her durumu kendi çerçevesi, dolgusu, simge rengi, köşe balonu (`mark`), rozeti ve fiyat satırıyla çizer; seçili karo beyaz halka (`ring`) alır ve büyür. Seviye çubuğu `_draw_level_bar`; alınabilir karoların parıltısı `_process` içinde atar (`_pulse`, `PULSE_HZ`). Geliştirici: `--dev-nc=70` (NodeCoin bakiyesi).
  - Pause katmanı `RunManager.paused`'ı izler. Quit: `game/scenes/main.gd::quit_to_menu` önce kaydeder, sonra `RunManager.suspend` ile run'ı durdurur ve menüyü açar; menüde Continue çıkar.
- **Settings kuralı:** yalnızca oyunu etkilemeyen seçenekler: Display (Window Mode, Damage Numbers, VFX, Number Format, Auto-skip Seen Cutscenes), Audio (Master, Music, SFX), Controls (tuş atama: 1/2/3 sekmeler, Space Pause, C Continuous Wave, R Revive, K Select Card; Esc sabit; "Reset to Default"). Değişiklikler kendiliğinden kaydedilir.
- Godot sahneleri (`scenes/ui/*`) bu tuvaldeki yerleşime göre kurulur. Kullanıcı tuvalde değişiklik yaparsa geçerli referans tuvalin son halidir.
- Tuvalde kullanılıp `UI_STRINGS` içinde olmayan metinler henüz oyun metni değildir. Tasarım onaylanınca `content.py` §11'e anahtar olarak eklenir. Örnekler: "Resume", "Choose a Card", "game paused", "Prologue", "ends the run", "Elemental Fusion Roguelite", "Momentum Climb", "Record Boss passed", "Climb time", "Evolve ready!", "The first buy is required".
- Sayılar örnektir. Renkler: zemin `#141C33` (radyal `#2A3A6E` → `#0B1020`), panel `#18223B` → `#10172B`, karo `#26365A` → `#1C2846`, etkin karo `#3E5DA8` → `#2B4380`, altın düğme `#FFD966` → `#F0B429` (gölge `#B7851B`), metin `#EEF2FF`, soluk metin `#A3B0CF`, ilerleme `#8FD3FF`, Blitz `#FF9F43`, hazır `#5EE08A`, can `#FF5C6C`; MonCoin `#F5C542`, NodeCoin `#4FC3F7`, MutateCoin `#C792FF`, Rebirth Coin `#FF7AA2`. Nadirlik renkleri `cards.json → rarity_colors` ile aynıdır. Font: Fredoka (başlık, düğme, sayı) + Nunito (gövde), ikisi de OFL.

### 4.12. Görsel üretim hattı: konsept → PixelLab → oyun (GDD §13, §18)

Kural (kullanıcı kararı, 9 Aralık 2026): `Majimon Character & Maps/` altındaki PNG'ler **konsepttir**; oyuna giren her görsel önce PixelLab ile pixel art'a çevrilir ve PixelLab hesabında da saklanır. Tek araç `tools/art_import.py`'dir; durum `tools/art_manifest.json`'da tutulur (anahtarlar: `hero`, `lunamon`, `base_<sınıf>`, `evo_<sınıf>`, `fusion_<a>_<b>`, `enemy_<ad>`, `card_<id>`, `region_NN`).

```bash
cd tools
python3 art_import.py plan                 # konsept klasörünü tarar, manifesti kurar (7 grup, 210 girdi)
python3 art_import.py upload GRUP          # konseptleri PixelLab'e yükler
python3 art_import.py unzoom GRUP          # PixelLab unzoom_image işlerini başlatır (görsel başına 0.1 hak)
python3 art_import.py fetch                # biten işleri tools/art_raw/ altına indirir
python3 art_import.py process [GRUP]       # keser, dış çizgiyi düzeltir, kırpar, çevirir, game/art'a yazar (kart: art_cards.py)
python3 art_import.py death-trim [ANAHTAR ...]      # PixelLab'teki ölüm kliplerinden vuruş izi taşıyan kareleri atar (hak harcamaz)
python3 art_import.py outline-push [ANAHTAR ...]    # dış çizgi düzeltmesini PixelLab'teki Character / Object'lere kaydeder (hak harcamaz)
python3 art_import.py outline-check [ANAHTAR ...] [--table=DOSYA]   # hesaptaki Character'ları yeniden indirir, kontrol tablosu
python3 art_import.py maps [GRUP|ANAHTAR]  # bölgeleri üç katmana böler (art_maps.py)
python3 art_import.py sheet GRUP           # gözle denetim sayfası (yön, kesim)
python3 art_import.py library [GRUP]       # işlenmiş görselleri PixelLab hesabına kaydeder
python3 art_import.py characters [ANAHTAR] # PixelLab Character'ın yön ve animasyon karelerini tools/art_raw/ altına indirir
python3 art_import.py chars-create [ANAHTAR ...]            # sprite'tan Character kurar (0,25 hak; yön üretmez)
python3 art_import.py chars-animate [ANAHTAR ...] [--only=Ad] [--redo]   # animasyonları sıraya koyar (1 hak / animasyon)
python3 art_import.py icons                 # simgeler: tools/art_raw/icons -> game/art/icons, wares, ui (hak harcamaz)
python3 art_import.py icons-file            # simge nesnelerini PixelLab'te adlandırır ve klasörüne koyar (hak harcamaz)
python3 art_import.py anims [ANAHTAR ...]   # Character kareleri -> game/art/<tür>/anim/<kimlik>_<klip>.png (hak harcamaz; §4.15)
python3 art_import.py fx                   # atmosfer partikülleri: art_raw/fx → game/art/fx
python3 art_import.py balance              # kalan üretim hakkı
```

- **Gruplar ve sıra:** `1_core` (ana karakter, LunaMon, 9 temel, 9 Evolved), `2_act1_maps`, `3_act1_monsters`, `4_cards`, `5_fusion`, `6_act2_monsters`, `7_act2_maps`.
- **PixelLab çağrıları:** araç, MCP sunucusunu doğrudan çağırır (`tools/art_import.py::mcp_call`); anahtar `~/.claude.json` içindeki bu projenin MCP ayarından okunur ve depoya hiç yazılmaz. Çevirme `unzoom_image`'dır: konseptin piksel ızgarasını bulur ve görseli o ızgaraya indirir.
- **İşleme (`tools/art_import.py::process`):** kenardan başlayan beyaza yakın zemin silinir (`tools/art_import.py::cutout`), sprite'a dış çizgi düzeltmesi uygulanır (aşağıda), görsel içeriğine kırpılır, `tools/art_flip.json`'daki anahtarlar yatay çevrilir. Görsele özel kesme ayarı `tools/art_opts.json`'dadır.
- **Yön kuralı:** ordu (ana karakter, LunaMon, Majimon, Fusion) sağa, düşmanlar sola bakar. Yeni parti işlendikten sonra `sheet` çıktısına bakılır; ters bakanların anahtarı `art_flip.json`'a eklenir ve `process` yeniden çalıştırılır.
- **Haritalar (`tools/art_maps.py::build`):** (1) konsept, sol ve sağ kenarı bindirilip en az farklı dikişle yatay kesintisiz yapılır (`tools/art_maps.py::seamless_x`); (2) zemin bandı kendisinin yarım periyot kaydırılmış kopyasıyla dikilir ve dikey periyodik yapılır (`tools/art_maps.py::stack_y`, `tools/art_maps.py::periodic_y`); (3) alt şerit, oyunda altına gelecek zemine karşı dikilir ve dikişin üstü saydam olur. Zemin bandının satırları `tools/art_maps.py::detect_bands` ile bulunur; bölgeye özel değerler `tools/art_maps.json`'a yazılır. `VIEW_H` ve `FRONT_TOP` sabitleri `Visuals.world_view_size` ve `Visuals.MAP_FRONT_TOP / MAP_SCALE` ile aynı olmalıdır.
- **Kartlar (`tools/art_cards.py::finish`):** nadirlik plakası, isim plakası ve açıklama kutusu renk ve ölçü sınamasıyla bulunur; plakadaki gömülü yazı silinir; kart, oyunda küçültülürken pikselleri eşit kalsın diye tam sayı katla büyütülür. Kutu oranları `game/art/cards/layout.json`'a yazılır. Bu dosya dışa aktarımda `*.json` süzgecine dahil edilmelidir (§11).
- **Majimon ve LunaMon = PixelLab Character (9 Aralık 2026; `tools/art_import.py::chars_create`, `tools/art_import.py::chars_animate`):** 9 temel + 9 Evolved form ve LunaMon ayrı birer Character'dır (klasör `Majimon 1`; kimlikler `art_library.json` → `characters.base_<sınıf>` / `evo_<sınıf>` / `lunamon`). Oyundaki sprite 256×256 tuvale oturtulur (`tools/art_import.py::char_ref`: alt boşluk `CHAR_FOOT`, en uzun kenar `CHAR_FIT`'i aşarsa küçültülür: LiajiMon, LajiMon, QuajiMon, RadjiMon) ve `create_character` ile **içe aktarılır** (0,25 hak). Kullanıcı yalnızca bakış yönünü istediği için öteki yönler **üretilmez**: sağa bakan yönlere aynı sprite, sola bakanlara aynası konur. Animasyonlar yalnızca `CHAR_FACING` (south-east) yönünde, `pixminimax` kipinde, 8 kare + başlangıç karesi (9 kare) olarak üretilir (animasyon başına 1 hak): her form için **Idle, Walk, Run, Attack, Skill**; LunaMon için Idle, Walk, Run. Tarif `tools/art_anims.json`'dadır (`tools/art_import.py::char_plan`): gövde tipine göre hareketler (`quad`, `biped`, `float`: Air ve Void formları yürümez, süzülür), sınıfa göre Attack / Skill ve gerekirse sınıfa özel hareket (EajiMon koşusu). Idle, Walk, Attack ve Skill'de bitiş karesi duran pozdur (klip kendi başına döner); Run açık döngüdür (`CHAR_OPEN_CLIPS`: duran poza dönerse koşu yarıda kesilmiş görünüyordu). PixelLab aynı anda 10 iş alır; `chars_animate` dolu ise bekleyip yeniden dener, `--redo` eski animasyonu siler. `python3 art_import.py characters` kareleri `tools/art_raw/<anahtar>_character/anim/<ad>/NN.png` altına indirir. **Oyuna henüz bağlı değil:** sahnede hâlâ tek kare sprite çizilir.
- **Act 1 canavarları = PixelLab Character (9 Aralık 2026; `tools/art_import.py::enemy_plan`):** Act 1'in 50 canavarı (bölge başına Ön Sıra, Tank, Arka Sıra, Sürü ve Region Boss) aynı tarifle Character oldu: anahtar `enemy_<kimlik>`, ad nesnedekiyle aynı ("A1 R01 - Tusker Cub"), klasör "Majimon 3" (`3_act1_monsters`), bakış yönü `CHAR_ENEMY_FACING` (south-west: sprite sola bakan yönlere, aynası sağa bakanlara konur). Klipler: normal canavar `CHAR_ENEMY_CLIPS` (**Walk, Attack, Death**), Region Boss `CHAR_BOSS_CLIPS` (**Idle, Walk, Attack, Skill, Death**; Attack = kitin yakın darbesi, Skill = kitin ikinci yeteneği). Tarif `tools/art_anims.json` → `enemy_moves` (gövde tipi: `quad`, `biped`, `float`, `crawl`, `bug`, `plant`) ve `enemies` (kimlik → görünüş, gövde, Attack, Boss için Skill, gerekirse özel Idle / Walk / Death). Death açık kliptir (`CHAR_OPEN_CLIPS`): canavar yere yıkılır ve parçacıklara dağılıp kaybolur, son kare boştur; vuruş efekti çizdirilmez (öldüren darbe oyunda zaten görünür). Hangi Act'in üretildiği `CHAR_ENEMY_ACTS`. **Oyuna henüz bağlı değil.**
- **Atmosfer partikülleri (`9_fx`, GDD §13.1):** 56 küçük sprite tek `create_1_direction_object` çağrısıyla üretildi (32 px, `item_descriptions` ile 50 tanım, 64 aday, 10 hak); seçilenler `select_object_frames` ile ayrı nesne oldu, "FX - <ad>" diye adlandırıldı ve "Majimon 9 - FX" klasörüne kondu (kimlikler `art_library.json` → `fx_<ad>`). Ham kareler `tools/art_raw/fx/`, oyun dosyaları `game/art/fx/` (`tools/art_import.py::fx`: yalnızca boş kenar kırpılır; `python3 art_import.py fx`). Oyunda `game/scripts/systems/atmosphere.gd` (`Atmosphere`): `REGION_KINDS` bölge → takım, `KINDS` takım → sprite'lar, sayı, hız, salınım, dönüş, boy; `GLOW` (nabız atar), `RISING` (yukarı çıkar), `UPRIGHT` (dönmez). Konum görüşün 0–1 oranıdır, kenardan `MARGIN` kadar taşıp öbür yandan girer; zemin kayınca (`_scroll`) partiküller de kayar. Sayı `GameSettings.vfx_level` ile ölçeklenir (Minimal 0). Yalnızca görüntü; simülasyona dokunmaz. **Kural (kullanıcı, 9 Aralık 2026):** bir takıma yalnızca o ortamda gerçekten havada uçuşabilecek sprite'lar girer (yaprak, su, kül, köz, toz, polen, ışık zerresi); kemik, ruh alevi, konfeti, kurdele, ateş böceği, kar ve benzeri 19 sprite üretildi ama hiçbir takımda kullanılmaz (`game/art/fx/` içinde durur, yüklenmez).
- **Yer gölgesi:** `game/scripts/systems/visuals.gd::draw_shadow` (iki katmanlı yassı elips, `SHADOW_*` sabitleri); genişlik çizilen sprite genişliğinden gelir (`game/scripts/systems/visuals.gd::sprite_size`), ana karakterde figür boyunun `HERO_SHADOW_W` katıdır.
- **Simgeler (`10_icons`, karar 10 Aralık 2026; `tools/art_import.py::icons`, `tools/art_import.py::icons_file`):** Node simgeleri, yetenek simgeleri, sandık, zayıf nokta, tüccar ve malları üç `create_1_direction_object` çağrısıyla üretildi (iki parti 32 px × 64 aday, bir parti 64 px × 16 aday; toplam 30 hak). Her özellik iki ayrı tarifle istendi (ikinci tarif `_b` anahtarı); adayların 143'ü `select_object_frames` ile ayrı nesne oldu (boş çıkan tek aday atıldı), "Icon - <ad>" / "UI - <ad>" diye adlandırıldı ve `Majimon 10 - Icons` (32 px) ile `Majimon 8 - UI` (64 px) klasörlerine kondu. Tarif ve kimlikler `tools/art_icons.json` (`objects`: anahtar → nesne kimliği, tarif, boy; `game`: ek oyun dosyası → anahtar), `art_library.json` → `icon_<anahtar>`; ham kareler `tools/art_raw/icons/`. `python3 art_import.py icons` oyunda kullanılanları `game/art/icons/`, `game/art/wares/`, `game/art/ui/` altına yazar (yalnızca boş kenar kırpılır; `icons/` ve `wares/` içindeki kullanılmayan dosyalar silinir). **Hangi Node hangi simgeyi alır:** `tools/content.py::node_icon` (özel kayıt `NODE_ICON_BY_ID` → sınıf Node'ları: Unlock `majimon:<sınıf>`, Evolve `majimon_evo:<sınıf>`, Passive `elem_<sınıf>` → ilk etkinin stat'i `NODE_ICON_BY_STAT`); `nodes.json` `icon` alanına yazılır, `export_json.py` ham dosyanın varlığını doğrular. Oyunda `game/scripts/systems/visuals.gd::icon` anahtarı dokuya çevirir; `game/ui/ui_icon.gd` (`UiIcon.texture`) pixel simgeyi tam katla, büyük sprite'ı sığdırarak çizer; doku yoksa dal glifi çizilir. Node karosu: `node_tree_screen.gd` `ICON` / `GLYPH`; kilitli karo kilit glifiyle kalır, coin'i yetmeyen karonun simgesi soluktur.
- **Arayüz görselleri (`8_ui`):** konsepti olmayan görseller doğrudan PixelLab'te üretilir. İmleç: `create_1_direction_object` (32 px, 64 aday, 10 hak) → aday seçimi (`select_object_frames`) → `tools/art_raw/ui_cursor.png` → `game/art/ui/cursor.png`. Kimlikler `art_library.json`'da `ui_cursor` ve `ui_cursor_alt` (yedek aday) olarak durur; PixelLab klasörü `Majimon 8 - UI`.
- **Ana karakter = PixelLab Character (`tools/art_import.py::characters`):** animasyon yalnızca **Characters** bölümündeki karakterlere yapılabildiği için ana karakter ayrıca Character olarak kurulur. Yol: oyundaki sprite 192×240 tuvale oturtulur → `rotate_image` öteki 7 yönü çizer (6 hak) → `create_character` (v3, tüm yönler bizden: içe aktarma, 0,25 hak) → `animate_character`. Oyundaki sprite PixelLab'in **south-east** yönüdür (sağa bakan 3/4 görünüm); animasyonlar **yalnızca bu yönde** üretilir, çünkü ana karakter sahnede hiç dönmez. Animasyonlar (256×256 tuval, karakter ölçeği oyundaki sprite ile aynı): Idle 8, Walk 8, Run 8, Cast 9, Hurt 5, Death 9, Revive 9 (çömelip alevi parlatır; run başı), Get Up 9 (Death'in son karesinden başlar). Şablon ve serbest hareketlerde `pixminimax` kipi kullanılır (yön başına 1 hak); Cast `v3` ile yapıldı (8 hak). `python3 art_import.py characters` kareleri `tools/art_raw/hero_character/` altına indirir (`rotations/<yön>.png`, `anim/<ad>/NN.png`; hak harcamaz). Sonradan eklenen bitişler: Exhausted 9 (tek dize), Retreat 9 (büyü girdabı), Victory 9. Kimlikler `art_library.json` → `characters.hero`. `characters` ve `process` komutları kareleri oyun sayfalarına da çevirir (`tools/art_import.py::hero_anims` → `game/art/hero/anim/`); oyundaki kullanım §4.14'tedir.
- **PixelLab kütüphanesi (`tools/art_import.py::library`):** sprite'lar tek yönlü **Object** olarak içe aktarılır (en çok 256×256; daha büyükleri Creator galerisine gider), kartlar ve harita katmanları **Creator galerisine**, her bölgenin birleşik sahnesi 64 px karolara bölünüp **Map** olarak kaydedilir (`tools/art_maps.py::scene`). Hepsi `Majimon 1–7` klasörlerine dosyalanır; kimlikler `tools/art_library.json`'dadır. Bu adım üretim hakkı harcamaz.
- **Godot'a alma:** yeni dosyalardan sonra `Godot --headless --path game --import` çalıştırılır.

**Dış çizgi düzeltmesi (GDD §13, karar 9 Aralık 2026).** Kural `tools/art_outline.py`'dedir (kullanıcının `outline_v2` betiğiyle piksel piksel aynı sonucu verir; numpy ile hızlandırılmıştır): `clear_soft` (yarı saydamları sil) → `strip_stuck` (koyu çizginin dışına yapışmış açık kenar piksellerini tek turda sil) → kenarı yerinde tek renge boya (`fix`); renk `pick` ile koyu kenar piksellerinin en sık rengi; `check` kenar rengi sayısını ve yarı saydam sayısını verir. Tek dosya için: `python3 art_outline.py giris.png cikis.png "#0a1121"`.

- **Oyun dosyaları:** `tools/art_import.py::outlined` düzeltmeyi her üretimde uygular: `process` içinde sprite'lara (kesmeden sonra, kırpmadan önce), `unit_anims` ve `hero_anims` içinde her kareye (ana karakterde hücreye kaydırıldıktan sonra). Renk `outline_color`: Character'ı olan anahtarda `art_raw/<anahtar>_character/rotations/` altındaki 8 yönden, olmayanda (Fusion, Act 2 canavarı) sprite'ın kendisinden. Kartlar, haritalar, `fx` ve `vfx` dokunulmaz. Düzeltme yinelenebilir: düzeltilmiş görsele yeniden uygulanınca hiçbir şey değişmez.
- **PixelLab hesabı (`outline_push`):** Character ZIP'i indirilir, 8 yön PNG olarak, her animasyon kayıpsız GIF olarak (`_gif`: kare başına renk tablosu, aynı kareler birleştirilmez, çözülüp doğrulanır) `save_to_asset` ile yerine kaydedilir (`character:<id>:<yön>[:<grup>]`); sprite Object / galeri görselleri depodaki düzeltme öncesi sürümden (`SPRITE_REV`, aynı tuval) düzeltilip `object:<id>` / `gallery:<id>` hedefine kaydedilir. Zaten düzgün görsel yeniden kaydedilmez; kayıt `tools/art_outline.json` (anahtar → renk + kaydedilen hedefler). PixelLab'in görsel araçları kullanılmaz, hiçbir şey silinmez; PixelLab değiştirilen kareleri saklar.
- **Ana karakterin gözleri (`tools/art_hero.py::redraw`, GDD §13):** göz her karede baştan çizilir (beyaz göz akı, yeşil iris, siyah göz bebeği); renk tahmini yoktur.
  - **Tablo** `tools/art_hero_eyes.json`: `zones` (elle: anahtar → gözün dar kutusu `[x0, y0, x1, y1]`, isteğe bağlı iris çapı ve `"box"`; ya da elle verilmiş `{rows, iris}`) ve `eyes` (üretilir: satır aralıklarıyla göz açıklığı + iris `[cx, cy, rx, ry]` + kare boyu). Anahtarlar: `<klip>/<NN>`, `rot/<yön>`, `sprite`. Tabloda olmayan karede göz yoktur (kapalı göz, arkadan görünüş).
  - **Ölçüm** `tools/art_hero.py::detect`: kutudaki göz renkli piksellerin (`seeds`: gri, mor, beyaz, saydam delik) dışbükey zarfı açıklıktır (`opening`); iris boyu açıklığın genişliğinden gelir (`iris_d`: yakın göz 8, uzak göz 4 piksel), yeri `geometry` ile bulunur. Ölçüm düzeltme öncesi özgün karelerden yapılır (`EYE_REV` depo sürümü), bu yüzden yinelenebilir.
  - **Çizim** `tools/art_hero.py::paint` yalnızca geometridir: aynı kareye iki kez uygulamak aynı sonucu verir. Hat: `tools/art_import.py::hero_anims` her ham kareyi kaydırmadan önce, `process` duran sprite'ı kesimden sonra kırpmadan önce çizer (`tools/art_import.py::outlined` `eyes` parametresi); dış çizgi düzeltmesi sonra gelir.
  - **Hesap:** `outline-push hero` Hero Character'ının 8 yönünü ve 11 animasyonunu hesaptaki kareden değil **yereldeki özgün kare + baştan çizilmiş gözden** üretir (`tools/art_import.py::_hero_sources`) ve her seferinde yeniden kaydeder; Object de aynı yolla. `python3 art_import.py hero-check` hesabı yeniden indirir ve her görseli yerelde üretilenle piksel piksel karşılaştırır (`tools/art_import.py::hero_check`); `python3 art_hero.py check` ham kareleri, `python3 art_hero.py sheet KLASÖR` gözle denetim tablolarını verir.
  - **Bir klip PixelLab'de yeniden üretilirse** o klibin kutuları yeniden yazılır ve `detect` çalıştırılır (kare boyu tutmazsa `redraw` uyarır ve göz çizmez).
  - **Not:** `tools/art_import.py::_same` renkleri doğrudan karşılaştırır. Eski hâli `ImageChops.difference(...).getbbox()` kullanıyordu; bu RGBA'da yalnızca alfa kanalına baktığı için yalnızca rengi değişen görseli "aynı" sayıyordu.
- **Ölüm kırpması (`death_trim`, GDD §13):** PixelLab'teki canavar ölüm kliplerinden vuruş izi taşıyan kareleri atar (klip = duran poz + `death_start` sonrası kareler); `art_library.json` kare sayısını günceller. Kırpılmış klip yeniden kırpılmaz.
- **Kontrol (`outline_check`):** hesaptan yeniden indirir; her yön ve animasyon için kenar rengi sayısı 1 (boş karede 0), yarı saydam 0, karakterin bütün görsellerinde tek renk.

### 4.13. Mouse vuruşu, şeritler ve kamera (GDD §2.3, §3.7, §13.1, §18)

**Tıklamadan hasara:**

1. `game/scenes/realm/world_view.gd::_unhandled_input` tıklamanın **kendi** konumunu dünya pikseline çevirir (`make_input_local`; `SubViewport` ölçeği ve kamera dönüşümü dahildir) ve `game/autoload/run_manager.gd::click` çağırır. Run yokken, duraklamada ve kart ekranında tıklama yok sayılır.
2. `click` her tıklamayı `_clicks` kuyruğuna ekler (kullanıcı kararı 10 Aralık 2026 (2): oyuncu tıkladığı kadar vurur, bekleme yok). Tek sınır otomatik tıklayıcıya karşıdır: `click_cd` = 1 / `P.mouse_click_cap_cps`; bu sürede gelen tıklama yok sayılır. Kılavuz açıkken (`guide_open`) tıklama büyü atmaz, yalnızca sandık ve zayıf nokta yanıt verir. `game/autoload/run_manager.gd::_mouse_tick` her adımda kuyruğu boşaltır (her tıklama bir büyü), sonra Auto-Strike'ı işler: Node alınmış ve anahtarı açıksa (`game/autoload/run_manager.gd::auto_strike_on`; `Profile.automation["strike"]`, sağ tık ya da Auto şeridi `game/autoload/run_manager.gd::toggle_auto_strike`) imleç alandayken `game/autoload/run_manager.gd::auto_strike_rate` hızında (`Formulas.auto_strike_rate`) imlecin altına atar (`auto_cd`). `force_auto_strike` (testler ve bot) sim'in beklenen hızıyla (`Formulas.mouse_rate`) sim oyuncusunun hedefine atar. Kat geçişinde yalnızca elle tıklama atar. İmleçte bekleme halkası, alan çemberi ve hedef köşeleri **çizilmez** (eski imleç çizimi kaldırıldı); vuruşun yeri `game/scenes/realm/world_view.gd::_on_strike` kıvılcımından anlaşılır (efektler kapalıysa küçük bir halka).
3. `game/autoload/run_manager.gd::_cast` büyüyü `bolts` dizisine ekler: `{at, e, single, radius, left, total}`. Alan bonusu yoksa (`game/autoload/run_manager.gd::mouse_single`) büyü tek hedeflidir ve `game/scripts/combat/combat_sim.gd::pick` ile bulunan düşmanı izler; noktada Boss mermisi varsa önce o hedeflenir.
4. `game/autoload/run_manager.gd::_bolt_tick` her adımda süreyi düşürür, izlenen düşmanın konumunu günceller; süre bitince `game/autoload/run_manager.gd::_land` hasarı işler: tek hedefte o düşman (yolda öldüyse noktadaki düşman), alanda `game/scripts/combat/combat_sim.gd::in_radius`. Krit, Backline Hunter, Chain Strike ve mermi düşürme buradadır. `EventBus.mouse_struck` halka ve kıvılcımı tetikler.
5. Çizim `bolts` dizisini doğrudan okur (`game/scenes/realm/world_view.gd::_draw_spells`): ayrı bir görsel zamanlayıcı yoktur, duraklama ve oyun hızı kendiliğinden uyar. Kavis miktarı ilk çizimde rastgele atanır (`b["bend"]`, savaş RNG'sini kullanmaz).

**İsabet:** `game/scripts/combat/combat_sim.gd::hit_radius` = `Visuals.SPRITE_H[rol] / 2` (role göre sabit; görsel dosyasına bağlı değil). Tek hedef: nokta, yarıçapın `PICK_SLACK` katı içindeyse aday; en yakın merkez kazanır, küçük gövde büyüğün önüne geçer (`PICK_SIZE_BIAS`). Alan: merkez uzaklığı ≤ çember + yarıçap × `AREA_BODY`.

**Harita ve şeritler (karar 10 Aralık 2026 (5); `game/scripts/combat/combat_sim.gd::add_floor`, `game/scripts/combat/combat_sim.gd::advance`):** `add_floor` kayıtları `lane = -1`, `seq`, `dist = CombatSim.spawn_dist` (= `Formulas.map_spawn_distance(F)`), `spawn = t + Formulas.slot_spawn_s(i, F, yuva)` ve hız × `Formulas.map_speed_mult(F)` (canavar her haritayı aynı sürede geçer) ile kuyruğa koyar; `CombatSim.cap` = `Formulas.map_cap(F)` (Boss savaşında 0 = sınırsız). `advance` her adımda önce hızlı doğma kuralını (sahne boşsa bekleyen akışın hepsi aynı kadar öne çekilir, sıradaki grup hemen gelir, grup içi aralıklar korunur), sonra kapasiteyi uygular: sahnedeki gövde sayısı `cap`'i aşarsa en yeni gövdeler (`spawn`, eşitlikte `seq`) kapıda bekler (`spawn = t + dt`). Sahneye giren gövde `game/scripts/combat/combat_sim.gd::_place` ile en boş şeridi alır (`game/scripts/combat/combat_sim.gd::map_lanes` = `CombatSim.lanes` = `add_floor`'da `game/scripts/combat/combat_sim.gd::lanes_for`(F) = `lane_count(max(map_lanes_min, bölge))`, kapasiteden ayrı (10 Aralık 2026 (7)); testler `cap`'i 0 yapsa da şeritler kalır, en çok `2 × LANE_MAX_SIDE + 1`; eşitlikte ana karakter hizasına en yakını, `lane_y`: 0, −1, +1, −2, …); şerit doluysa görüntüde `RANK_GAP` kadar geride çizilir (`back` alanı, en çok `RANK_MAX` sıra; `game/scripts/combat/combat_sim.gd::pos_of` ekler). Bu yalnızca görüntüdür: durma mesafesi (`stop`) ve hedef sırası sim'deki gibi rolün değeridir. 10 Aralık 2026 (7)'ye kadar `stop`'u değiştiriyordu; sonra gelen gövdeler en son hedeflendiği için Godot sim'den 2 kat hasar alıyordu. Şerit kat boyunca sabittir. Sim karşılığı `tools/sim.py::fight` (`cap = map_cap(F)`, aynı hızlı doğma kuralı) ve `tools/sim.py::make_floor` (`tools/sim.py::slot_spawn_s`, `tools/sim.py::group_size`, `tools/sim.py::map_speed_mult`). Sürü üyeleri ayrı şeritlerde ve `SWARM_GAP` aralıkla doğar; grup içindeki `SWARM_OFFSET` aralığı yalnızca görüntüdür (`back`). Dış şeritler görüntüde `LANE_ARC` kadar geridedir.

**Kamera (`game/scenes/realm/world_view.gd::_update_camera`):**

- **Haritaya göre sabit (kullanıcı kararı 10 Aralık 2026 (5)):** hedef yakınlık `game/scenes/realm/world_view.gd::map_zoom`(F): haritanın şeritleri (`zoom_for(CombatSim.lanes_for(F) / 2)`: `LANE_BASE_SIDE` şeride kadar 1, sonra dış şerit + `ZOOM_MARGIN` sığacak kadar) ve doğuş noktası (`(view.x − SPAWN_INSET) / (HERO_POS.x + map_spawn_distance(F))`, `game/scenes/realm/world_view.gd::lowest_zoom` ile 1 arası) için gerekenin küçüğü. Kalabalığı izlemez; bölgenin bütün katlarında ve Boss'unda aynıdır. Bölge değişince `ZOOM_RATE` ile bir kez yumuşakça geçer (çoğunlukla kat geçişi koşusunda).
- `SubViewport.canvas_transform` = ölçek `RENDER_SCALE × zoom`, sabit nokta ana karakter hizasının sol ucu. Görünen dünya dikdörtgeni `game/scenes/realm/world_view.gd::view_rect`; harita katmanları, yer tutucu zemin ve `cursor_inside` bunu kullanır.
- `CombatSim.far_stretch` (statik): `pos_of`, mesafeyi `d × (1 + far_stretch × d)` olarak çizer; kamera bunu haritanın doğuş noktası (`Formulas.map_spawn_distance`) görüşün sağ kenarında kalacak şekilde ayarlar. **Yalnızca görüntü ve fare isabeti** `pos_of` kullanır; hareket, menzil, hedef sırası ve Chilling Field `dist` ile çalışır. Başsız testlerde kamera yoktur, `far_stretch` 0'dır.

**İmleç:** `game/scenes/main.gd::_apply_cursor` `art/ui/cursor.png`'yi pencere yüksekliğine göre tam sayı katla büyütür ve `Input.set_custom_mouse_cursor` ile atar (uç noktası `Visuals.CURSOR_TIP`); pencere boyutu değişince yeniden uygular, çıkışta bırakır (`_exit_tree`). Savaş alanında imleç için ayrıca bir şey çizilmez (karar 10 Aralık 2026 (2): bekleme halkası, alan çemberi ve hedef köşeleri kaldırıldı).

**Bağlantı çizgileri (13 Aralık 2026 (2)):** çizgiler `game/scenes/ui/node_tree_screen.gd::_build_links_layer`'ın kurduğu `_links` katmanında çizilir (`game/scenes/ui/node_tree_screen.gd::_draw_links`, karoların altında). Katman ağacın bütün ızgara hücrelerini kaplar: Godot bir Control'ü yalnızca kendi dikdörtgeni ekrandayken çizer; çizgiler eskiden boyutsuz `_world` noktasında çiziliyordu ve görünüm kenara çekilince o nokta ekran dışında kalıp hepsi kayboluyordu.

**Görünüm (tasarımcı isteği 13 Aralık 2026; 12 Aralık 2026 (3)'ün açılışta sığdırması ve kenar okları geri alındı):** oturumun ilk ziyareti varsayılan yakınlıkta açılır, sonra görünüm oturum boyunca hatırlanır. Tekerlek `game/scenes/ui/node_tree_screen.gd::_whole_tree_zoom`'a kadar uzaklaşır (ağacın bütün karoları ad / fiyat satırlarıyla görünüme sığar; en çok `ZOOM_MIN_CAP`), en çok `ZOOM_MAX` yakınlaşır (`game/scenes/ui/node_tree_screen.gd::_view_input`). Sürükleme yeniden olayın `relative` hareketiyle kaydırır (özgün yön; `game/scenes/ui/node_tree_screen.gd::_input`).

**Node'da çift tıklama:** `game/scenes/ui/node_tree_screen.gd::_on_tile_input` (karonun `gui_input`'u): `double_click` + sol tuş → `Profile.buy_node`; sürüklemeden sonra yok sayılır.

**Geliştirici bayrakları:** `--dev-stat=wave_density:9` (kalabalık dalga), `--dev-param=mouse_bolt_s:1.2` (büyüyü yavaşlat), `--dev-cursor=x,y` (dünya pikselinde sabit imleç), `--dev-click=x,y[,sn]` (pencere konumuna tıklar, düştüğü dünya noktasını yazar: giriş eşlemesi denetimi).

**Testler:** `mouse` süiti (`game/tests/run_tests.gd::_run_mouse`).

### 4.14. Ana karakter animasyonu, run bitiş yazısı ve Revive esi (GDD §2.5, §13, §18)

**Sayfalar.** `tools/art_import.py::hero_anims` her klibi `game/art/hero/anim/<klip>.png` olarak yazar: yan yana 256×256 hücreler. Duran figürün merkezi hücre merkezine kaydırılır ve figür boyu durağan sprite ile aynıdır (218 px); bu yüzden kare, durağan sprite ile **aynı noktaya ve aynı boyda** çizilir (`game/scripts/systems/visuals.gd::draw_hero`, `Visuals.HERO_CELL`, `Visuals.HERO_FIGURE_H`). Klip tablosu `Visuals.HERO_ANIMS`: kare hızı ve döngü karesi (−1 = bir kez oynar, son karede kalır; `exhausted` 5. kareden, `victory` 3. kareden döner). Kare seçimi `game/scripts/systems/visuals.gd::hero_frame`. Sayfa yoksa durağan sprite çizilir.

**Klip seçimi** (`game/scripts/systems/hero_anim.gd`, `HeroAnim`; yalnızca görüntü):

| Katman | Klip | Tetikleyen |
|---|---|---|
| Taban (döngü) | `idle` / `walk` / `run` | yürüme temposu (`HeroAnim.WALK_PACE`, `RUN_PACE`) |
| Tek seferlik | `cast` (3. kareden: büyü çoktan elden çıkmıştır) | `EventBus.mouse_cast` |
| Tek seferlik | `hurt` (en çok `HURT_GAP` sn'de bir; `cast`'i kesmez) | `EventBus.hero_hp_changed` ile can düşüşü |
| Giriş | `revive` / `get_up` (hiçbir şey kesmez) | `EventBus.run_intro` |
| Bitiş (kalır) | `death` / `exhausted` / `retreat` / `victory` | `EventBus.run_ended` (`game/scripts/systems/hero_anim.gd::end_clip`) |

**Tempo ve harita akışı** (`game/scenes/realm/world_view.gd::pace_target`): kat geçişi ve Overrun katı `PACE_RUN` (hızlanırken ve yavaşlarken yürüme klibi), Revive durağı 0, savaş / Boss / giriş / bitiş 0. `_pace` hedefe `PACE_RATE` ile yaklaşır; harita katmanları `_pace` kadar sola akar (eski sabit `SCROLL_IDLE` akışı kalktı). Can düşünce sprite `HURT_FLASH` sn `HURT_TINT` ile parlar (`game/scenes/realm/world_view.gd::_on_hero_hp`). Oyun duraklatılınca ya da kart ekranı açıkken klipler ve akış durur.

**Run bitişi.** `RunManager._end` → `EventBus.run_ended` → `game/scenes/main.gd::_on_run_ended` Realm'den yazıyı ister (`game/scenes/realm/realm.gd::show_run_end`, katman 7) ve onun `finished` sinyalini bekler; sonra `game/scenes/main.gd::_after_run_end` eski akışı sürdürür (Özet, Rebirth, ara sahne). Yazı `game/scenes/ui/run_end_banner.gd`: `BAND_DELAY` sn sahnedeki animasyon görünür, sonra şerit açılır ve klibi baştan, büyük oynatır; kelime `ui.runend.<tür>` (`game/scenes/ui/run_end_banner.gd::kind_of`: gate, crown, f999 → `victory`; `cap` = son kata yeniden varıldı → COMPLETE), altında `ui.runend.floor`. Yazı en az `P.run_end_skip_after_s` ekranda kalır, bu sürede tıklama ve tuş yok sayılır (tasarımcı isteği 13 Aralık 2026); sonra tıklama / tuşla (`game/scenes/ui/run_end_banner.gd::skip`) ya da `P.run_end_pause_s` dolunca biter. Realm ekranı yokken (testler, bot) ya da es 0 iken yazı atlanır.

**Revive esi.** `game/scenes/main.gd::revive` yeni run'dan sonra `game/autoload/run_manager.gd::begin_intro` çağırır (önceki run `death` ise `get_up`, değilse `revive`). `RunManager.intro_left` gerçek saniyedir: `_physics_process` o bitene kadar savaş adımı atmaz (run saati ve Stamina işlemez), dünya düşmanları çizmez. Kayıttan devam eden run'da ve `start_run`'ı doğrudan çağıran testlerde / botta es yoktur.

**Geliştirici bayrakları:** `--dev-end=exhausted:3` (3 sn sonra run'ı o nedenle bitirir), `--dev-param=run_end_pause_s:30` (yazıyı ekranda tutar).

**Testler:** `hero` süiti (`game/tests/run_tests.gd::_run_hero`).

### 4.15. Majimon, LunaMon ve canavar animasyonları (GDD §13, §18.2)

**Sayfalar.** `tools/art_import.py::unit_anims` (`python3 art_import.py anims`; `characters` ve grupsuz `process` de çağırır) her Character klibini `game/art/<tür>/anim/<kimlik>_<klip>.png` olarak yazar: `majimon/anim/fire_evo_attack.png`, `companion/anim/lunamon_walk.png`, `enemy/anim/timber_wolf_death.png`. Yan yana 256×256 hücreler; kareler tuvaldeki yerinde kalır (figür yatayda ortada, ayak altında 12 px, uzun kenar en çok 232 px). Kural:

| Klip | Sayfaya giren kareler |
|---|---|
| Kapalı klip (Idle, Walk, Attack, Skill; son kare = ilk kare) | son kare atılır (8 kare) |
| Açık koşu (Run) | ilk kareler duran pozdan koşuya geçiştir: son karenin en çok benzediği kareden sonrası alınır, sayfa temiz bir döngüdür (4–8 kare) |
| Ölüm (Death) | Düz ölüm (GDD §13): vuruş izi taşıyan ilk kareler oyuna girmez (`tools/art_import.py::death_start`: üretilmiş 9 karelik klipte `art_anims.json` `death_from`, yoksa `UNIT_DEATH_FROM` (3); `death-trim` ile PixelLab'te kırpılmış klipte yalnızca duran poz atılır); son kare boştur |

Toplam 263 sayfa (90 Majimon, 3 LunaMon, 170 canavar). Godot tarafında tablo yoktur: kare sayısı sayfa genişliğinden, figürün hücredeki yeri durağan sprite'ın boyundan hesaplanır (`Visuals.UNIT_CELL`, `UNIT_FOOT`, `UNIT_FIT` = araçtaki `CHAR_CANVAS`, `CHAR_FOOT`, `CHAR_FIT`). Klip süreleri `Visuals.UNIT_CLIP_S` (saniye; kare sayısından bağımsız).

**Yükleme** (`game/scripts/systems/visuals.gd::unit_sheet`): sayfa ilk istendiğinde arka planda yüklenir (`ResourceLoader.load_threaded_request`); hazır olana dek `null` döner ve durağan sprite çizilir, yani bölge girişinde kare takılmaz. `Visuals.sheets_now = true` (testler) anında yükler. Bölge değişince ve sahnede ölüm klibi kalmayınca `game/scripts/systems/visuals.gd::drop_unit_sheets` öteki bölgelerin canavar sayfalarını unutur.

**Çizim** (`game/scripts/systems/visuals.gd::draw_unit`): duran figür, durağan sprite ile aynı noktaya ve aynı boya gelir; sayfa yoksa `Vector2.ZERO` döner ve çağıran durağan sprite'ı çizer (Fusion, Act 2 canavarları).

**Ordu** (`game/scripts/systems/unit_anim.gd`, `UnitAnim`; form başına bir durum, `game/scenes/realm/world_view.gd::_tick_units`):

| Katman | Klip | Tetik |
|---|---|---|
| Taban (döngü) | `idle` / `walk` / `run` | ana karakterin yürüme temposu (`HeroAnim.WALK_PACE`, `RUN_PACE`); idle her formda başka andan başlar (`phase`) |
| Tek seferlik | `attack` / `skill` | `EventBus.majimon_attacked` (`game/scenes/realm/world_view.gd::_on_shot`); klip `SHOT_FROM` karesinden başlar, `RESTART_AFTER` payı oynamadan yeniden başlamaz, yetenek klibi saldırıyla kesilmez |

LunaMon yalnızca taban klipleri oynar.

**Canavar** (`game/scripts/systems/unit_anim.gd::enemy_pose`; durum tutulmaz, poz savaş kaydından okunur):

| Durum | Poz |
|---|---|
| Yaklaşıyor (`dist > stop`) | `walk`; kare = katedilen yol / adım boyu (rol hızı × klip süresi). Yavaşlayan yavaş yürür, kök ve sersemletmede durur, itilince geri adım atar |
| Menzilde, saldırıyor | `attack`; klip süresi en çok aralığın `ATTACK_SHARE` payı, vuruş anı klibin `HIT_AT` payına gelir (`atk` sayacı dolarken hazırlık, dolunca devam; devam için kaydın `struck` alanı gerekir) |
| Menzilde, vuruş arası | Boss `idle`; öteki canavarlar duran poz (`walk` 0. kare) |
| Boss yeteneği | `skill` (`EventBus.boss_ability` → `_boss_skill`) |
| Hasarsız (Overrun katı) | saldırmaz |

**Ölüm.** `game/autoload/run_manager.gd::_collect_dead` her ölü için `EventBus.enemy_fell(pos, role, is_boss)` yayar; `game/scenes/realm/world_view.gd::_on_enemy_fell` oraya bir ölüm klibi koyar (en çok `CORPSE_MAX`). Klip oyun hızıyla ilerler, zeminle birlikte sola kayar ve yaşayan gövdelerin altında çizilir.

**Geliştirici bayrağı:** `--shot=yol:saniye:adet:aralık` art arda kare kaydeder (`game/scenes/main.gd::_shot_later`); animasyon zamanlaması bununla gözle denetlenir.

**Testler:** `anims` süiti (`game/tests/run_tests.gd::_run_anims`).

---



### 4.16. Vuruş ve skill efektleri (GDD §13.2, §18)

**Üretim.** 18 efekt (9 sınıf × vuruş + skill) PixelLab'in VFX aracıyla (`vfx_workbench`: hazır parçalar + renk rampaları) kurulur ve hesaptaki **My effects** listesine kaydedilir; üretim hakkı harcamaz. Tarif `tools/art_vfx.json`: anahtar (`<sınıf>_hit`, `<sınıf>_skill`), My effects kimliği, dışa aktarım kimliği, oyundaki hız (`fps`), kullanılan son kare (`last`), zemine oturma (`ground`). Renk rampaları koyudan açığa verilir.

```bash
python3 art_import.py vfx-fetch   # dışa aktarımları indirir: tools/art_raw/vfx/<anahtar>.png + .json
python3 art_import.py vfx         # game/art/vfx/<anahtar>.png (kareler tek sırada) + index.json (grupsuz process de çağırır)
```

`index.json` her efekt için `{frames, w, h, px, py, fps, ground}` tutar (pivot = efektin kendi çıpası). Sondaki boş kareler atılır.

**Oyun.** `Army._attack` vurduğu her düşman için `EventBus.majimon_hit(cid, evolved, enemy, skill, primary)` yayar (düşman kaydının kendisi gider; simülasyon etkilenmez). `game/scenes/realm/world_view.gd::_on_hit_fx` bunu efekt listesine (`_fx`, en çok `FX_MAX`) çevirir:

- **Vuruş** (`<sınıf>_hit`): hemen oynar, canavar yaşadıkça onu izler (`_tick_fx`). Yarı saydam çizilir (`FX_HIT_ALPHA`).
- **Okunabilirlik** (`game/scenes/realm/world_view.gd::_fx_busy`): bir canavar aynı anda tek vuruş efekti taşır; efekt bittikten sonra `FX_REST` sn kaydı tutulur (çizilmez), bu sürede yenisi başlamaz. Aynı anda en çok `FX_SKILL_MAX` skill efekti oynar, aynı anahtar üst üste binmez.
- **Skill, ana hedef** (`<sınıf>_skill`): hemen, alanda sabit oynar; Fusion iki elementin efektini `FX_STAGGER` arayla oynatır. Skill'in öteki hedeflerinde vuruş efekti oynar.
- `ground` efektler gövdenin ayağına oturur (`FX_FEET`).
- Ölçek `Visuals.fx_scale`: vuruş `FX_HIT_SCALE`, skill `FX_SKILL_SCALE`, Evolved / Fusion ve Boss'taki vuruş için `FX_STEP` eklenir (hepsi `RENDER_SCALE` ile tam piksel verir).
- VFX ayarı: Minimal yalnızca skill, Balanced ikincil vuruşlar hariç.

Efektler kendi katmanında çizilir (`_fx_layer`: gövdelerin üstünde, ön plan şeridinin altında, `TEXTURE_FILTER_NEAREST`); oyun zamanıyla ilerler, duraklatınca durur. Kayıt `Visuals.fx_spec`, çizim `Visuals.draw_fx`. Görsel yoksa skill'in eski halkası çizilir. Geliştirici: `--dev-forms=earth:2,air:2` (o sınıflardan birim), `--dev-skill=2` (skill bekleme süresi).

### 4.17. DPS metre (GDD §12.2, §18)

- **Veri:** `game/scripts/systems/damage_meter.gd` (`DamageMeter`): kaynak → run toplamı (`total`) ve son `WINDOW_S` saniyelik savaşın saniye kovaları (`rate`). `RunManager.meter` her run'da yenilenir (`game/autoload/run_manager.gd::_reset_run_side`) ve `CombatSim.meter` olarak verilir; saat yalnızca düşman varken ilerler (`combat_step`), dalga araları hızı düşürmez.
- **Kaynak anahtarları:** `mouse` (Mouse ve Chain Strike), ordu form anahtarı (`fire`, `fire+` = Evolved, `fire+water` = Fusion; skill, nova, Kinetic Burst ve Astral Storm dahil), `cards` (Magma Tempest), `execute` (infazla silinen can).
- **Yazım:** `game/scripts/combat/combat_sim.gd::hit` son parametresi `src`; öldürme fazlası sayılmaz (`min(hasar, kalan can)`). Zamanla işleyen hasar `game/scripts/combat/combat_sim.gd::_dot_damage` içinde kaynaklara ağırlıkla bölünür; DoT anahtarından kaynak `DamageMeter.dot_source` ile bulunur (Thorns → `life+`). Simülasyon sonucu değişmez (yalnızca sayaç).
- **Arayüz:** `game/scenes/ui/dps_meter.gd` (Realm'e `game/scenes/realm/realm.gd::_ready` ekler): `BUTTON_POS`'taki düğme listeyi açar / kapatır (`Profile.settings["dps_meter"]`); liste `_draw` ile çizilir, `REFRESH_S`'de bir yenilenir, en çok `ROWS_MAX` satır; fareyi engellemez. Adlar `class.<id>.base|evo`, `fusion.<id>.name`, `ui.dps.*`. Geliştirici: `--dev-dps` (liste açık başlar).

### 4.18. Oyuncunun elleri: yetenekler, Boss'un yüklü saldırısı, sandık, otomasyon molası (GDD §3.10, §5.4, §18)

Denge v4 adım 3+4. Hepsi **elle** yapılır; Auto-Strike ve otomasyon bunlara dokunmaz. Sayılar `params.json` (`skill_*`, `boss_charge_*`, `boss_stagger_*`, `boss_weak_radius_px`, `chest_*`).

- **Yetenekler:** `game/scripts/systems/hero_skills.gd` (`HeroSkills`: `IDS`, bekleme `cd`, süreli etki `left`, `unlocked` = `Profile.boss_killed_ever` içinde `P.skill_unlock_boss[i]`). `RunManager.skills` her run'da yenilenir; `game/autoload/run_manager.gd::use_skill` yalnızca `game/autoload/run_manager.gd::skill_usable` doğruysa çalışır (savaş, dalga arası, kat geçişi, Overrun; Blitz / Revive esi / duraklatma / kart ekranında değil).
  - **Nova:** sahnedeki her düşmana `Army.expected(...)["mouse_st"] × P.skill_nova_seconds` (Boss'a Boss değerleriyle), `CombatSim.hit(..., src = "nova")`; DPS metrede ayrı satır (`DamageMeter.NOVA`).
  - **Rally:** `combat.mods["rally"]` her adımda `HeroSkills.rally_mult()` olur; `game/scripts/combat/combat_sim.gd::cond_mult` yalnızca Majimon vuruşlarında çarpar. `Army.expected` değişmez (sim eşliği 1e-9 korunur).
  - **Guard:** `_heal(P.skill_guard_heal × Max HP)` + `game/autoload/run_manager.gd::taken_reduction` = `1 − (1 − zırh) × (1 − guard)`; düşman vuruşları ve Boss kiti bunu kullanır (HUD'daki Armor değeri değişmez).
- **Boss'un yüklü saldırısı:** `game/autoload/run_manager.gd::_charge_tick` (yalnızca `State.BOSS`): `_enter(BOSS)` `charge_next = P.boss_charge_first_s` kurar; süre gelince `charge_left = P.boss_charge_s`, zayıf nokta `weak_at` (Boss'un ön-üst ya da ön-alt yanı). Elle tıklama (`RunManager.click`, yarıçap `P.boss_weak_radius_px`) → `game/autoload/run_manager.gd::_break_charge`: Boss'a `stagger_t` yazılır (`enemy_attacks` onu atlar, `cond_mult` +`P.boss_stagger_bonus`). Kesilmezse `P.boss_charge_hp_pct × P.boss_charge_growth^charge_n × Max HP × (1 − guard)` hasar `_hero_tick`'e eklenir (zırh uygulanmaz). `BossAI`'nin hasar bütçesi bundan bağımsızdır.
- **Sandık:** `game/autoload/run_manager.gd::_drop_chest` savaşılan katın akışı bitince (`_on_floor_fight_cleared`, Overrun değil) `P.chest_chance` ile `RunManager.chests`'e ekler; `_chest_tick` süresini azaltır; elle tıklama `game/autoload/run_manager.gd::_open_chest` → `_pay(units, kat)` (düştüğü katın coin'i).
- **Otomatik alım (karar 10 Aralık 2026 (6), GDD §5.4):** `game/scripts/systems/spending.gd::auto_spend` anahtar açıkken (Auto-Upgrade / Auto-Recruit / Auto-Evolve) her `SPEND_EVERY_S`'de, Revive durağında ve sandık / Boss sonrası çalışır: `_buy_loop` Evolve hazırsa onu, yoksa alınabilir **en ucuz** Upgrade satırını ya da birimi alır, alınabilecek bir şey kalmayana dek (Fusion Reserve bankası hariç). Önceki alımlara ya da rekora bakmaz; eski rekor payı (`auto_reach`, `Profile.auto_best`, Muscle Memory, "By hand" durumu, `auto_rest` kılavuzu) kaldırıldı. Eski kayıtlardaki `auto_best` anahtarı okunmaz.
- **Görüntü:** `game/scenes/ui/hud.gd::_build_skills` / `_update_skills` (üç düğme, bekleme gölgesi, tuş etiketi, ipucu `ui.skill.tip`); `game/scenes/realm/world_view.gd::_draw_hands` (zayıf nokta + daralan halka, sersemleme yıldızları, sandık, Rally / Guard halesi). **Görseller (10 Aralık 2026):** yetenek simgeleri `art/icons/skill_<id>.png`, zayıf nokta `art/ui/weak_point.png`, sandık `art/ui/chest.png` ve açılınca kısa süre `art/ui/chest_open.png` (`world_view.gd` `_opened`, `CHEST_OPEN_S`); dosya yoksa eski şekiller çizilir. Daralan halka, haleler ve sersemleme yıldızları çizimdir.
- **Tuşlar:** `skill_nova` / `skill_rally` / `skill_guard` (`Profile.DEFAULT_SETTINGS.keys`, `GameSettings.ACTIONS`, `game/scenes/realm/realm.gd::_unhandled_key_input`); eski kayıtlar varsayılanı birleştirerek alır.
- **Sim:** `tools/sim.py::with_hero_skills` (ortalama etki; `P.sim_skill_use`, `P.sim_interrupt`) ve `tools/sim.py::chest_bonus` (`P.sim_chest_collect`). `compute_power` değişmez. Motor bot'u aynı oranlarla oynar (`game/tests/run_tests.gd::_playtest_hands`).
- **Test:** süit `hands` (`game/tests/run_tests.gd::_run_hands`).

### 4.19. Tüccar, Skill Mastery ve yeni Node kuralları (GDD §5.4.1, §6.6, §18)

Denge v4 adım 5+6. Sayılar `params.json` (`shop_*`, `skill_mastery_bonus`, `node_cost_stretch`), mallar `wares.json`, Node alanları `nodes.json`.

- **Tüccar:** `game/autoload/run_manager.gd::_merchant_visit` savaşılan katın akışı bitince çalışır (`_on_floor_fight_cleared`, sandıktan sonra); atlanan ve Overrun katlarında gelmez, kat `Formulas.shop_floor(F)` olmalıdır. `game/autoload/run_manager.gd::_open_offer` `GameData.wares` içinden `P.shop_choices` malı `RNG.card_rng` ile seçer ve `RunState.shop = {floor, wares, unit}` yazar; `unit` o katın toplam MonCoin geliridir (`Formulas.moncoin × floor_coin_units × moncoin_pct × Rebirth çarpanı`, şans yok) ve teklif anında sabitlenir. Teklif kullanılana ya da sıradaki tüccar gelene kadar bekler.
- **Alım:** `game/scripts/systems/spending.gd::ware_price` = `Formulas.ware_price(unit, mal.price, RunState.wares[id])`; `game/scripts/systems/spending.gd::buy_ware` coin'i düşer, `RunState.wares[id]`'yi artırır, teklifi kapatır, `ware_bought` yayar. **Otomasyon mal almaz.** `StatSystem.rebuild` malları tek kaynakta (`"shop"`) toplar: aynı mal tekrar alınınca toplanır, diğer kaynaklarla çarpılır.
- **Kayıt:** `wares` ve `shop` `RunState.SNAPSHOT_KEYS` içindedir (kat başından devam); `RunState.unpack` `shop` sözlüğünü ayrı ele alır (karışık türler).
- **Ekran:** `game/scenes/ui/hud.gd::_build_shop_button` (teklif varken görünür, `shop_requested` yayar) → `game/scenes/realm/realm.gd::open_shop` → `game/scenes/ui/shop_picker.gd` (kart ekranı gibi `RunManager.card_open` ile oyunu bekletir; 1–3 alır, Esc / Later kapatır). İpucu `ui.hint.shop`. Görseller: tüccar `art/ui/merchant.png`, mallar `art/wares/<id>.png` (64 px, iki katı boyda; `game/scenes/ui/shop_picker.gd::_art`), düğme simgesi `art/icons/merchant.png`.
- **Skill Mastery:** satır anahtarı `sk:<sınıf>` (`upgrade_lines.json` `skill_mastery`; kendi `growth` değeri, tavan yok: `game/scripts/systems/spending.gd::line_cap` −1 döner, `game/scripts/systems/spending.gd::growth`). `Spending.class_lines` sahnedeki her sınıf için ekler; otomatik alım da aday sayar (en ucuz aday kuralı). `game/scripts/combat/army.gd::form_list` sınıfın `skill_mult` değerini `Formulas.skill_mastery_mult(L)` ile çarpar; Fusion iki sınıfın ortalamasını alır (`sim.compute_power` ile 1e-9 eşlik).
- **Kilit yok (karar 12 Aralık 2026 (2), GDD §6.1):** üst basamak da üst Node'un 1 seviyesiyle açılır (`tools/sim.py::node_parent_ok`, `game/autoload/profile.gd::node_parent_ok`); 12 Aralık 2026'daki `parent_full` kilidi ve `ui.nodes.locked_full` kaldırıldı. Ağaçta `game/scenes/ui/node_tree_screen.gd::_parent_text` "Requires <üst>" yazar. İlk run'ın Root garantisi de yok: NodeCoin yalnızca kesimle gelir (`RunManager._end`, `sim.finish_run`).
- **Node alanları:** `excludes` (karşılıklı dışlama: `game/autoload/profile.gd::node_barred_by`), `req_rebirth` (Echo dalı: `Profile.rebirths` bu sayıya ulaşmadan alınmaz), `needs` (etki yalnızca listelenen sınıfların hepsi sahnedeyken), `per_class` (etki × sahnedeki farklı sınıf sayısı). Son ikisi `StatSystem.rebuild` içinde `RunState.present_classes()` ile hesaplanır; ordu değişince stat yeniden kurulur. `game/autoload/profile.gd::can_buy_node` ilk ikisini denetler (şablon yükleme ve respec aynı yoldan geçer).
- **Node ekranı:** `game/scenes/ui/node_tree_screen.gd::look` Echo Node'larını R0'da gizler; `game/scenes/ui/node_tree_screen.gd::_block_text` kilit nedenini yazar (`ui.nodes.needs_rebirth`, `ui.nodes.barred`). Dal renkleri `BRANCH` (`pact`, `echo`).
- **Node fiyatı:** `tools/content.py::node_cost_log10` hedef katı 10'un üstündeki Node'lara `node_cost_stretch × (tf − 10) / 90` ekler (ilk Node'lar 1–2 NC kalır). Yeni Node'ların seviye hedef katları `tools/content.py::NODE_LEVEL_TF`'tedir (`content_levels.json` kaydı olmayanlar için).
- **Sim:** `tools/sim.py::spend` teklif açıkken gelirin `P.sim_shop_save` kadarını biriktirir ve `sim_rank` sırasındaki malı alır. Motor bot'u (`game/tests/run_tests.gd::_playtest_shop`) aynı sırayı kullanır, coin yettiği anda alır.
- **Geliştirici bayrakları:** `--dev-shop=t[:s]` (tüccar t sn sonra gelir, ekranı s sn sonra açılır), `--dev-nodes=id:lv,...`, `--dev-rebirths=N`.
- **Test:** süit `depth` (`game/tests/run_tests.gd::_run_depth`).

### 4.20. Kılavuzlar, Achievements ekranı, fiyat kuralları (GDD §3.7, §4.2, §6.5, §12, §18; 10 Aralık 2026 (2))

- **Kılavuz akışı:** `game/scenes/realm/realm.gd::_guide_tick` her karede `game/scripts/systems/guide.gd::due` sorar (sıra `Guide.STEPS`; run savaşta ya da dalga arasındayken, kart / tüccar / duraklama yokken, iki kılavuz arasında `Guide.GAP_S`). Açılınca sağ panel gerekli sekmeye geçer (`game/scenes/ui/right_panel.gd::guide_prepare`) ve katman 4'te `game/scenes/ui/guide_layer.gd` açılır: `RunManager.guide_open = true` (`_physics_process` adım atmaz; `click` yalnızca sandık / zayıf nokta), dört karartma paneli yerin çevresinde tıklamayı keser, altın çerçeve nabız atar, balon yerin yanına (asla üstüne değil) konur. Yer her karede `target` çağrısıyla yeniden bulunur: `game/scenes/realm/realm.gd::guide_rect` → HUD (`game/scenes/ui/hud.gd::guide_rect`), sağ panel (`game/scenes/ui/right_panel.gd::guide_rect`, kaydırma alanında görünür yapar) ya da dünya noktası (`game/scenes/realm/world_view.gd::screen_point`). `game/scripts/systems/guide.gd::begin` açılıştaki değerleri saklar, `game/scripts/systems/guide.gd::done` oyuncunun işi yaptığını görünce kapatır; `Guide.INFO` kılavuzları "Got it" ile kapanır; yer 1,5 sn görünmezse kılavuz kendini kapatır. Görülenler `Profile.hints_seen["guide_<id>"]`; ayar `Profile.settings["guides"]`; testler, bot ve geliştirici ekran görüntüleri `Guide.enabled = false` ile kapatır (`--guides` açar). Eski `HintBubble` ipuçlarından oyunu durdurmayanlar kaldı.
- **Achievements ekranı:** `game/scenes/ui/achievements_screen.gd` iki sütunlu kaydırmalı liste; süzgeç `shown()`; satırda simge (`achievements.json` `icon` → `Visuals.icon`), ad, açıklama, sayaç koşullarında ilerleme çubuğu (`game/scripts/systems/achievement_system.gd::progress`), Steam etiketi (`steam_api_name` boş değilse). `game/scripts/systems/achievement_system.gd::revealed` `reveal` alanına göre Rebirth / Crown öncesi spoiler'ları `???` yapar. Yeni sayaçlar: `runs`, `bosses_killed`, `play_seconds`, `skills_used`, `charges_broken`, `chests_opened`, `wares_bought` (`Profile.STAT_KEYS`'e eklendi; `game/scripts/systems/spending.gd::buy_ware` sayar). Veri: `tools/content.py::GAME_ACHIEVEMENTS` (Steam'e gitmez), `ACH_ICON`, `ACH_REVEAL`; `export_json.py` simge dosyasını doğrular; `art_import.py icons` başarım simgelerini de `art/icons`'a yazar.
- **Sınıf fiyatı:** `classes.json` `price`, `price_step`; ödenen fiyat `Formulas.unit_price(k, Recruiter × game/scripts/systems/spending.gd::class_mult)`; Evolve ücreti aynı çarpanı kullanır. Sim: `tools/sim.py::class_price_mult`.
- **Node seviye merdiveni ve basamak fiyatı (karar 12 Aralık 2026 (2), GDD §6.3):** `tools/content.py::apply_ladders` (`apply_level_costs`'tan sonra; NODES sırasıyla, alt basamak önce): (1) zincir çocuğunun (`tools/content.py::chain_parent`) ham L1 fiyatı alt basamağın sondan bir önceki seviyesini geçmiyorsa son iki seviyenin geometrik ortasına itilir; (2) her seviye en az önceki × `tools/content.py::ladder_ratio` (L1 fiyatından: `node_ladder_ratio` − `node_ladder_drop` × log10(L1), en az `node_ladder_min`) ve en az +1; ham fiyat yüksekse o kalır. Excel aynı formülü kurar (`build_excel.py` Node_Seviyeleri H sütunu). **Seviye sayısı:** `tools/content.py::RELEVEL` / `tools/content.py::apply_relevel` 33 Node'un seviye sayısını 2–4'e çeker, seviye başına değeri toplam etki korunacak şekilde büyütür ve açıklamadaki sayıyı değiştirir; `apply_level_costs` eski hedef katlardan eşit aralıkla örnekler.
- **Mouse:** `P.mouse_normal_cps`, `P.manual_click_efficiency`, `P.mouse_click_cap_cps`, `P.auto_strike_step`, `P.auto_strike_max_mult`; `Formulas.auto_strike_rate` / `Formulas.mouse_rate` = `tools/sim.py::auto_strike_rate` / `tools/sim.py::mouse_rate` (test vektörleri). `auto_strike` statı artık `count` (Node seviyesi).
- **Sandık animasyonu:** `game/scenes/realm/world_view.gd::_draw_chest` (düşüş `CHEST_DROP_S`, ezilme, toz halkası, dönen ışık halesi, pırıltılar, ara sıra sıçrama, son 3 sn titreme) ve `game/scenes/realm/world_view.gd::_draw_chest_open` (`CHEST_OPEN_S`: parlama, ışık sütunu, sıçrayıp oturan açık sandık, `CHEST_COINS` coin / mücevher kavisle saçılır). Doğuş saati `_chest_born` (`EventBus.chest_dropped`). Geliştirici: `--dev-chest=t[:s]` (`game/autoload/run_manager.gd::dev_chest`).
- **Geliştirici test profilleri:** `game/scripts/systems/dev_saves.gd::apply` `f50` / `f100` (Rebirth 0, Rekor Boss F50 / F90, `ACT1_CLIMBS` tırmanışlık NodeCoin) eklendi; F12 düğmeleri "Rebirth N" diye açık yazar.
- **Test:** süitler `guide` (`game/tests/run_tests.gd::_run_guide`), `prices` (`game/tests/run_tests.gd::_run_prices`), `mouse`, `menus`, `achievements`.

### 4.21. Sürü paketleri, sayı birleştirme, Element Kalkanı ve Denge v5 (GDD §2.3, §3.1, §6.6, §18; 10 Aralık 2026 (3))

- **Paket (horde):** `game/scripts/combat/combat_sim.gd::add_floor` her yuvayı tek kayıt olarak doğurur; kayıt `count` = `Formulas.horde_size(F, i)` (yuva i'nin paket boyu; ortalama `Formulas.horde_members(F)` = 1 + `horde_per_region` × `Formulas.region_pos(F)`, en çok `horde_max`, kesir yuvalara dağılır; karar 13 Aralık 2026 (4)), `member_hp` = paket canı / `count`, `shown` (henüz ödenmemiş ayakta üye) taşır. Paket canı = `Formulas.enemy_hp(F, asc, rol_hp × Formulas.pack_hp_mult(F))`; hasarı ve vuruş aralığı tek canavarınkidir. Boss canı `Formulas.boss_hp` içinde `horde_hp_mult` ile çarpılır (Act 2 büyümesi Boss'ta `boss_act2_mult`'tan gelir, dalgada `pack_hp_mult`'tan).
- **Üyeler:** `game/scripts/combat/combat_sim.gd::alive_members` = ceil(can / üye canı); `game/scripts/combat/combat_sim.gd::member_offset` üyeleri paketin arkasına `MEMBER_ROWS` sıra, `MEMBER_DX` / `MEMBER_DY` aralıkla dizer; `game/scripts/combat/combat_sim.gd::member_points` ayakta kalanların yerlerini verir (öndeki önce düşer, kalanlar yerinde durur). `game/scripts/combat/combat_sim.gd::pack_reach` hedef seçimi ve alan vuruşunda uzak paketleri üye taramadan eler.
- **Coin:** `game/autoload/run_manager.gd::_collect_dead` her adımda düşen üyeleri sayar; `game/autoload/run_manager.gd::_pay_members` paketin coin'inin `n / count` payını öder (Lucky Drop ve Golden Crit ödeme başına), paylar paketin kesesinde (`coin_acc`) birikir ve yalnızca tam coin ödenir; son üyede kalan Tam Sayı Kuralıyla ödenir. Katın coin'i tek canavarlı katla aynıdır (`sim.py` paketi tek canavar sayar). Vampiric Harvest, Wildfire ve Boss bütün paketi sayar (`run.packs_killed`).
- **Çizim:** `game/scenes/realm/world_view.gd` her üyeyi ayrı gövde olarak çizer (yürüme fazı üyeye göre kaydırılır, gölge üye başına), can çubuğu ve vuruş efekti paket başına birdir; düşen üyeler (adım başına en çok 8) ceset bırakır. **Hasar sayıları:** `game/scenes/realm/world_view.gd::_on_damage` aynı noktaya `NUMBER_MERGE_S` içinde ve `NUMBER_MERGE_PX` yakınında düşen vuruşları tek sayıda toplar; ekranda en çok `NUMBER_MAX` sayı.
- **Element Kalkanı:** `game/scripts/combat/army.gd` sınıf formlarının hasarını `Formulas.act2_ward(F)` ile çarpar (F100 üstündeki bölge başına −`act2_ward_per_region`, en çok `act2_ward_max`); Fusion formları ve Mouse çarpılmaz. Element Affinity: `game/scripts/combat/army.gd::elem_mult` = `StatSystem.mult("element_dmg_pct:<e>")` (Naji 1); Fusion iki elementinin çarpımını alır. Sim karşılığı `tools/sim.py::compute_power` (`elem`, `act2_ward`).
- **Otomatik alımın sıklığı:** savaşta `Spending.auto_spend` her adımda değil `RunManager.SPEND_EVERY_S` (0,1 sn) arayla çalışır (sürülerle her adımlık mağaza taraması kare bütçesini aşıyordu); Revive durağı ve kat başı yine anında harcar.
- **Ölçüm araçları (test süitleri, varsayılan takımda değil):** `--only=horde` (F160 / R5 kat erime süresi ve gövde sayısı), `--only=dev_dump` (F12 test profillerinin özeti).

### 4.22. Ses ve müzik (`Audio`; GDD §13.3, §18; 10 Aralık 2026 (3))

- **Hat:** tarif `tools/audio.json` (ses başına PixelLab tarifi + karışım değerleri: `db`, `voices`, `cooldown`, `pitch`, `prio`, `duck`; müzik tarifleri; `region_music` 20 bölge → parça; `screen_music`; `boss_music`; `mixer`). `tools/audio_import.py`: `make` (PixelLab `create_sound_effect` / `create_music`; kimlikler `tools/audio_manifest.json`'a; eşzamanlı iş sınırı dolunca `wait_for_jobs` ile bekler) → `fetch` (CDN'den `tools/audio_raw/`) → `pick` (müzikte iki denemeden ölçüyle seçim + `make_music_loop`) → `process` (yerel: `tools/audio_import.py::process_sfx` mono, baş kırpma, yumuşak son, en yüksek 100 ms RMS −14 dBFS, tepe −1 dBFS; `tools/audio_import.py::trim_mp3_loop` MP3'u döngü sonunda çerçeve sınırında keser ve LAME son dolgusunu yazar, ses örneğine kadar doğru; `tools/audio_import.py::seam_score` iki döngü denemesinden dikişi pürüzsüz olanı seçer) → `game/audio/sfx/*.wav`, `game/audio/music/*.mp3`, `game/audio/index.json`. MP3 çözme macOS `afconvert` ile (ölçüm için). `report` ölçüm tablosu, `redo` bir sesi yeniden ürettirir. `game/audio/` ÜRETİLİR. İlk müzik denemeleri (`*__take__*.mp3`, yalnızca seçim için) git dışındadır (`.gitignore`), `fetch` yeniden indirir; döngü dosyaları ve efektler depodadır. PixelLab kesintisinde başarısız olan efekt (ücretsiz) `fetch` tarafından işaretlenir, `make sfx` yeniden ister.
- **`Audio` autoload** (`game/autoload/audio.gd`, autoload sırasında `SteamBridge`'den sonra; `PROCESS_MODE_ALWAYS`): `index.json`'u okur, var olan dosyaları yükler (yoksa sessizce atlar). Müzik `AudioStreamMP3.loop = true`, `loop_offset = loop_start` (dosya `loop_end`'de bittiği için giriş bir kez çalar).
- **Efekt kuralları** (`game/autoload/audio.gd::play`): ses başına bekleme (`_last`), kopya sınırı (prio 1 düşer, prio 2+ kendi en eski kopyasını keser), prio 1 sesleri ortak `max_combat`, toplam `max_voices` (dolunca `game/autoload/audio.gd::_steal` daha düşük öncelikli en eski sesi keser), aynı sesin her ek kopyası −`DENSITY_DB`, prio 3 çalarken savaş dokusu −`combat_duck_db`, perde `_rng` ile (oyun RNG'lerine dokunmaz). `duck > 0` olan ses müziği `game/autoload/audio.gd::duck` ile kısar.
- **Olaylar → ses** (`game/autoload/audio.gd::_connect_events`): yalnızca `EventBus` sinyalleri; Majimon temel saldırısı (kritikleri dahil) ve otomasyon sessiz; Mouse: elle atılan büyü `cast` çalar, Auto-Strike'ınki sessiz çıkar; iniş `mouse_landed` ile tek ses (kritikte `crit`, değilse `hit`; Auto-Strike `AUTO_DB` kısık; `game/autoload/audio.gd::_on_mouse_landed`); Boss yeteneği kare sonuna ertelenir, aynı anda yüklü saldırı başladıysa susar (`game/autoload/audio.gd::_boss_skill`); element yeteneği `majimon_hit` (skill + primary) ile, Boss girişi ve Start Wave `run_state_changed` geçişinden (`_on_state`), run sonu `run_ended` nedeninden. Oyuncunun alımı `game/scenes/ui/right_panel.gd::_flash` ve `game/scenes/ui/node_tree_screen.gd::_buy` içinden; her `BaseButton` `get_tree().node_added` ile yumuşak tık alır, aynı basışta daha anlamlı bir ses çaldıysa tık çalmaz (`UI_CLICK_WINDOW`).
- **Müzik** (`game/autoload/audio.gd::wanted_music`, her karede): Realm'de Boss savaşı → `boss_music`, değilse `region_music[(bölge − 1) mod 20]`; öteki ekranlar `screen_music` (`game/autoload/audio.gd::set_screen`, `game/scenes/main.gd::_set_screen` çağırır). `game/autoload/audio.gd::play_music` iki oynatıcı arasında `crossfade_s` çapraz geçiş yapar; `resume_window_s` içinde dönülen parça kaldığı yerden sürer. Duraklatınca `pause_duck_db`. Run'ın bitiş esinde (`State.END`) çalan parça Özet'e kadar sürer. MP3 kod çözücüsü içeriği ~11 ms geç başlattığı için döngü başı da aynı kaymayla kaydırılır (dosya uzunluğu − `loop_end`).
- **Kapanış ve testler:** `game/autoload/audio.gd::stop_all` (`mute` ile yeni ses başlamaz) çıkışta çağrılır; test koşucusu çıkmadan önce sesi kapatıp kısa bekler (başsız sürücü durdurulan sesleri bir sonraki karışımda bırakır). Geliştirici argümanı `--audio-log` başlayan her sesi ve parçayı zamanıyla yazar.
- **Bus'lar:** `GameSettings.ensure_buses` Music ve SFX bus'larını, SFX'e yumuşak kompresörü, Master'a −1 dB sınırlayıcıyı bir kez kurar; kaydırıcılar `GameSettings.apply_audio`.
- **Test:** `_run_audio` (dosyalar yüklenir, 20 bölgenin parçası var, döngü noktası, bekleme, kopya sınırı, savaş tavanı, önemli anın kısması, ekran / bölge / Boss müziği).

### 4.23. Denge günlüğü (`Telemetry`; test telemetrisi, 12 Aralık 2026)

- **Amaç:** gerçek oyunda denge notu almak. `game/autoload/telemetry.gd` yalnızca `EventBus` sinyallerini dinler, `RunManager` / `Profile` değerlerini okur; oyun mantığına, dengeye ve davranışa dokunmaz. Oyun koduna eklenen tek şey iki yayın satırıdır: `RunManager._pay` → `moncoin_paid`, `Profile.buy_node` → `node_bought`.
- **Dosyalar:** `user://telemetry/` (macOS: `~/Library/Application Support/Majimon/telemetry/`, `project.godot` `custom_user_dir_name`). Her oyun açılışında `balance_log_<YYYYMMDD_HHMMSS>.csv` açılır (`game/autoload/telemetry.gd::_start`; aynı saniye alınmışsa `_2`, `_3` …, eski dosya hiç ezilmez: `game/autoload/telemetry.gd::_unique`); her run bitişinde `run_summary_<YYYYMMDD_HHMMSS>.csv` yazılır (`game/autoload/telemetry.gd::_write_summary`). Her satır yazılınca `flush` edilir (`game/autoload/telemetry.gd::_write`). **Kopya** (kullanıcı isteği 12 Aralık 2026): her dosyanın aynı adlı, aynı içerikli kopyası `~/Documents/Majimon_Telemetry/` klasörüne de yazılır (`OS.get_system_dir(SYSTEM_DIR_DOCUMENTS)`; klasör yoksa açılır; `game/autoload/telemetry.gd::_open_mirror`); her satır iki dosyaya birden yazılıp ikisi de boşaltılır. Ad seçimi iki klasöre birden bakar, ikisinde de var olan ad kullanılmaz (`game/autoload/telemetry.gd::_unique`). Kopya açılamazsa yalnızca uyarı verilir, asıl günlük sürer.
- **Sütunlar** (`COLUMNS`): `session_time_s` (oturumun gerçek saati), `run_id` (`Profile.runs + 1`, run başında alınır; Node satırlarında son run), `run_time_s` (run saati, duraklamada durur), `event`, `act` (1: F1–100, 2: F101–200, 3: Endless), `region`, `floor`, `coins` (run satırlarında MonCoin; Node satırlarında NodeCoin, MC Node'unda MutateCoin), `coins_per_sec` (`coins_tick`: son 5 sn'nin MonCoin geliri / sn; `run_ended`: run ortalaması), `hp`, `max_hp`, `stamina`, `max_stamina`, `node_name`, `node_cost`, `details`.
- **Olaylar:** `game_started` (sürüm, motor) · `run_started` (başlangıç katı, `resumed`, yuva, profil run sayısı, Rebirth, Resolve, NC) · `coins_tick` (run saatinin her 5 sn'si; `nc`, `kills`) · `floor_reached` · `region_reached` (bölge adı) · `boss_fight_started` (Boss adı; `State.BOSS`'a giriş) · `boss_killed` (`ad;süre_sn`) · `milestone_boss_killed` (`Formulas.is_milestone_floor`: F50, F100, F150, F200 …) · `boss_failed` (Boss savaşında ölüm / Stamina / Retreat) · `endless_unlocked` (`crown`) · `game_finished` (`f999`) · `run_ended` (`stamina_out`, `killed_by:<canavar>` ya da `retreat`, `gate`, `cap`, `crown`, `f999`) · `node_purchased` (ad, fiyat, kalan coin; `id;level;currency`) · `node_unlocked` (kuralları alıma izin veren yeni Node; fiyata bakılmaz) · `test_clicker_on` / `test_clicker_off` (test tıklayıcısı, `details` = saniyedeki tıklama; açıkken hız değişirse yeni hızla yeniden `test_clicker_on`; §4.24).
- **Kural notları:** kat ve bölge `_process`'te ve durum değişiminde okunur (`game/autoload/telemetry.gd::_check_floor`). Ölen canavar tahmindir (`game/autoload/telemetry.gd::_killer`): sahnede Boss varsa Boss, yoksa duruş mesafesindeki en yüksek hasar / sn'li rol, adı `regions.json`'dan. `node_unlocked` taraması kare sonuna ertelenir ve yalnızca bir alımdan ya da Rebirth'ten sonra yazar; kayıt yükleme ve respec sessiz taban alır (`game/autoload/telemetry.gd::_scan_later`). Özet: `coins_earned` = run başındaki MonCoin + run içinde ödenen, `coins_spent` = kazanılan − kalan, `nodes_bought` = bu run'dan önce (önceki run'dan beri) alınan Node seviyesi (Node'lar yalnızca run dışında alınır). Kayıttan devam eden run, `resumed=true` ile yeni bir `run_started` yazar; kazanç devam anından sayılır.
- **Revive durağı ve Boss Pass (12 Aralık 2026 (3), test raporu hata 10–11):** `run_time_s` durakta beklenen süreyi saymaz (`game/autoload/telemetry.gd::play_time`); durak kapanınca `prep_ended` satırı bekleme süresini yazar (`game/autoload/telemetry.gd::_end_prep`). Cruise'da Boss Pass ile geçilen Boss kendi satırıyla yazılır (`boss_passed`, `game/autoload/telemetry.gd::_on_boss_passed`).
- **F9:** günlüğün ve kopyasının tam yolunu `NOTICE_S` saniye gösterir (`game/autoload/telemetry.gd::_show_path`, metinler `ui.telemetry.path`, `ui.telemetry.mirror`; oyun duraklamışken de çalışır).
- **Test sahnesi yazmaz:** komut satırında `res://tests/` varsa günlük kapalıdır; `_run_telemetry` kendi klasörüne (`user://test_telemetry/`, kopyası `user://test_telemetry/mirror/`) zorla açar, kopyaların birebir aynı olduğunu, kopya klasöründe alınmış adın yeniden kullanılmadığını, gerçek bir ilk run, Boss kesimi, Boss savaşında ölüm, Node alımı, yeni oturum dosyası ve F9 yazısını sınar.

### 4.24. Test tıklayıcısı (`TestClicker`; YALNIZCA TEST, 12 Aralık 2026)

- **Amaç:** denge testinde gerçekçi bir insan tıklamasını benzetmek. `game/autoload/test_clicker.gd` oyun kuralına, dengeye ve davranışa dokunmaz; Node almaz, kart seçmez, Revive'a basmaz, hiçbir menüye dokunmaz. Yalnızca debug sürümünde çalışır (`OS.is_debug_build()`; editörden çalıştırma ve debug dışa aktarımı); release sürümü F10 / F11'e bakmaz. Açılışta kapalıdır, durumu kaydedilmez.
- **Tuşlar:** F10 açar / kapatır (`game/autoload/test_clicker.gd::set_on`). `[` hızı düşürür, `]` yükseltir (4 / 6 / 8 tık / sn, uçlarda durur; `game/autoload/test_clicker.gd::step_rate`; kullanıcı isteği: macOS F11'i alıyor). F11 de hızı 4 → 6 → 8 → 4 döndürür (`game/autoload/test_clicker.gd::next_rate`). Varsayılan 4 tık / sn. `[` / `]` tuşu üç yoldan tanınır (`game/autoload/test_clicker.gd::_is_key`): tuş kodu, yazdığı karakter (Türkçe Mac klavyesinde Option + 8 / 9) ve ABD klavyesindeki yeri (Türkçe Q'da Ğ / Ü tuşları). Açıkken "TEST CLICKER: N CPS" etiketi (`ui.test_clicker.label`, `game/autoload/test_clicker.gd::_show`) `LABEL_POS`'ta durur: sağ sütunda, Merchant düğmesinin altında; hiçbir HUD yazısını ve iki ipucu balonunu örtmez (tasarımcı isteği 13 Aralık 2026: sol altta bir ipucu balonunu örtüyordu; test HUD alanlarıyla kesişmeyi denetler). macOS'ta F tuşları medya tuşudur: fn + F10 gerekir.
- **Tıklama yolu:** her tık, gerçek tıklamanın dünya görünümünde dönüştüğü olayın aynısıdır: sol tuş basılı + bırakılmış `InputEventMouseButton`, dünya görünümünün viewport koordinatında (`game/autoload/test_clicker.gd::_send`), doğrudan `game/scenes/realm/world_view.gd::_unhandled_input`'a verilir; oradan `RunManager.click` → `_cast` → `CombatSim.pick` (aynı isabet, aynı hasar, aynı tıklama tavanı `mouse_click_cap_cps`). HUD ve sağ panel atlanır (menüye dokunmama kuralı); viewport'un fare konumu değişmez (Auto-Strike imlecin altına vurmayı sürdürür). Dünya görünümü kendini `world_view` grubuna ekler (`game/autoload/test_clicker.gd::world_view`).
- **Hedef:** sahnedeki canlı canavarlardan kahramana en yakın olanın, kahramana en yakın ayakta duran üyesi (`game/autoload/test_clicker.gd::target`; `CombatSim.member_points`). Run yoksa, `IDLE` / `PREP` / `END` durumunda, oyun duraklamışken, Card Pick açıkken, kılavuz oyunu tutarken ve Realm görünmüyorken tıklamaz.
- **Hız:** gerçek saatle (`_process`; x2 / x4 oyun hızı elin hızını değiştirmez). Her ara ortalama aranın 1 ± `JITTER` (%10) katıdır, artan / eksik süre sonraki araya taşınır (geciken tık sonraki aralarda telafi edilir, en çok yarım ara). Oyunun tıklama tavanının beklemesi (`RunManager.click_cd`, yalnızca okunur) bitmeden tıklamaz, böylece gönderilen her tık oyuna ulaşır (`game/autoload/test_clicker.gd::tick`). Kendi rastgele akışı vardır; oyunun RNG akışlarına dokunmaz.
- **Günlük:** `EventBus.test_clicker_toggled(on, cps)` → `game/autoload/telemetry.gd::_on_test_clicker`: `test_clicker_on` / `test_clicker_off`, `details` = hız; açıkken hız değişince (`[`, `]`, F11) yeni hızla `test_clicker_on` (uçta basılan tuş hızı değiştirmez, satır yazmaz).
- **Test:** `_run_test_clicker` (varsayılan kapalı / 4, release'de F10 yok, etiket, `[` / `]` uçlarda durur, F11 döner, Option + 8 / 9 ve tuş yeri, 2 sn'de 4 / 6 / 8 tık ±1 ve hepsi elle vuruş, en yakın canavar, duraklama / Card Pick / kılavuz / alan yok / run sonu, Node ve kart yok, günlük satırları, Realm'in yakınlaştırılmış SubViewport'unda aynı dünya noktası).

## 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri)

Godot formülleri simülatörün **aynısıdır**. Test vektörleri `export_json.py` §3'te doğrudan bu sim fonksiyonları çağrılarak üretilir.
Tolerans: `abs(a − b) ≤ 1e-9 × max(1, |b|)`. GDScript kaynak kodu GDD §15.2'dedir.

| `Formulas.` | Sim referansı | Vektör | `params` anahtarları |
|---|---|---|---|
| `enemy_floor(F, asc)` | `tools/sim.py::enemy_floor` | var | `endless_enemy_floor_min`, `endless_asc_floors` |
| `hp(F, asc)` | `tools/sim.py::hp_base` | 50 | `hp_base`, `hp_growth` |
| `dmg(F, asc)` | `tools/sim.py::dmg_base` | 50 | `dmg_base`, `dmg_growth`, `endless_dmg_growth` |
| `moncoin(F)` | `tools/sim.py::moncoin_base` | 26 | `moncoin_base`, `moncoin_growth` |
| `nodecoin(F, overflow)` | `tools/sim.py::nodecoin_base` | 52 | `nodecoin_base`, `nodecoin_growth`, `nodecoin_growth_overflow` |
| `is_boss_floor(F)` | `tools/sim.py::is_boss_floor` | 26 | `boss_every`, `endless_last_floor` |
| `is_milestone_floor(F)` | `tools/sim.py::is_milestone_floor` | 26 | `milestone_every`, `endless_last_floor` |
| `region_index(F)` | `tools/sim.py::region_index` | 26 | — (20 bölge, Endless'ta döngüsel) |
| `M(L)` | `tools/sim.py::upg_dmg_mult` | 15 | `upg_dmg_linear`, `upg_dmg_step` |
| `V(L)` | `tools/sim.py::upg_hp_mult` | 15 | `upg_hp_linear`, `upg_hp_step` |
| `upgrade_cost(base, L, cap=-1, growth=0)` | `tools/sim.py::upgrade_cost` (yumuşak tavan: `cap` verilirse tavanın üstündeki her seviye ek çarpan alır; `growth > 0` satırın kendi fiyat artışıdır: Skill Mastery) | var | `upgrade_cost_growth`, `upgrade_overcap_growth` (`base`, `growth` = `upgrade_lines.json`) |
| `skill_mastery_mult(L)` | `tools/sim.py::skill_mastery_mult` | var | `skill_mastery_bonus` |
| `shop_floor(F)` | `tools/sim.py::shop_floor` | var | `shop_every_floors`, `shop_floor_offset` |
| `ware_price(unit, price, count)` | `tools/sim.py::ware_price` | var | `shop_price_floors`, `shop_price_growth`, `coin_round_below` |
| `upgrade_cost_bulk(base, L, n, cap=-1, growth=0)` | yuvarlanmış `upgrade_cost` değerlerinin toplamı (döngü) | var | `upgrade_cost_growth`, `upgrade_overcap_growth`, `coin_round_below` |
| `round_coin(x)` / `round_stat(x)` / `roll_int(x, roll)` | `tools/sim.py::round_coin` `tools/sim.py::round_stat` `tools/sim.py::roll_int` | var | `coin_round_below` |
| `enemy_hp(F, asc, role_mult)` / `hero_max_hp(add, L, mult)` / `unit_price(k, mult)` | `tools/sim.py::enemy_hp` `tools/sim.py::hero_max_hp` `tools/sim.py::unit_price` | var | `hp_*`, `hero_base_hp`, `unit_cost_*` |
| `region_number(F)` / `stamina_drain(F)` (kat başına, `stamina_drain_per_floor`) / `stamina_steps(record_boss)` / `max_stamina(add, mult, steps)` / `stamina_drain_mult(m)` | `tools/sim.py::region_number` `tools/sim.py::stamina_drain` `tools/sim.py::stamina_steps` `tools/sim.py::max_stamina` `tools/sim.py::stamina_drain_mult` | var | `stamina_*` (`stamina_step_mult`, `stamina_step_from_boss`, `stamina_step_max`) |
| `region_advantage(F)` | `tools/sim.py::region_advantage` | var | `region_advantage_bonus`, `region_advantage_step`, `region_advantage_tier` (`region_pos` ile sürekli) |
| `unit_cost(k)` | `tools/sim.py::unit_cost` | 8 | `unit_cost_base`, `unit_cost_growth` |
| `floor_slots(density)` / `floor_coin_units(density, F, count=-1)` | `tools/sim.py::floor_slots` `tools/sim.py::floor_coin_units` | 6 + 78 | `floor_slots`, `density_slots`, `swarm_group_size` + `enemy_roles.json` (yuva i → `WAVE_PATTERN[3i mod 10]`) |
| `map_spawn_distance(F)` / `map_cap(F)` / `map_speed_mult(F)` | `tools/sim.py::map_spawn_distance` `tools/sim.py::map_cap` `tools/sim.py::map_speed_mult` | 18 + 18 + 18 | `map_spawn_*` (bölge numarasıyla), `map_cap_*` (`region_pos` ile, kat başına) |
| `region_pos(F)` / `horde_members(F)` / `horde_size(F, i)` / `act2_steps(F)` / `floor_groups(F)` | `tools/sim.py::region_pos` `tools/sim.py::horde_members` `tools/sim.py::horde_size` `tools/sim.py::act2_steps` `tools/sim.py::floor_groups` | 23 + 23 + 207 + 23 + 23 | `boss_every`, `act2_last_floor`, `act1_last_floor`, `horde_per_region`, `horde_max`, `boss_act2_steps_max`, `floor_groups`, `floor_groups_dense`, `dense_from_region` (kat başına düzgün zorluk, karar 13 Aralık 2026 (4)) |
| `group_size(F, yuva)` / `slot_spawn_s(i, F, yuva)` | `tools/sim.py::group_size` `tools/sim.py::slot_spawn_s` | 108 + 360 | `floor_groups(F)` (F1 → F21 kat başına artar; karar 12 Aralık 2026 (6), (7), 13 Aralık 2026 (4); F200 / F201 sınır vektörleri), `group_first`, `group_every_s`, `group_spread_s`, `swarm_delay_s` (kalabalık akış, karar 10 Aralık 2026 (7)) |
| `overrun_window(F)` | `tools/sim.py::overrun_window` | 5 | `overrun_s`, `endless_overrun_s`, `act2_last_floor` (Endless'ın Overrun penceresi; karar 12 Aralık 2026 (7)) |
| `start_ramp(F, S, kesinti)` / `start_purse(S, kayıtlar)` | `tools/sim.py::start_ramp` `tools/sim.py::start_purse` | 13 + 12 | `start_ramp_floors`, `boss_every` (bölge başı rampası); `start_purse_share` (kayıtlar = [kat, MonCoin] çiftleri; kayıtsız bölge -1; karar 13 Aralık 2026 (4)). `floor_refund` vektörleri artık `floor_refund_share` / `floor_refund_decay` okur |
| `top_start_floor(B)` | `tools/sim.py::top_start_floor` | 13 | `boss_every` |
| `head_start_moncoin(F, density, floors)` | `tools/sim.py::head_start_moncoin` | 6 | `moncoin_*` + `floor_coin_units` |
| `horde_hp_mult(F)` / `pack_hp_mult(F)` | `tools/sim.py::horde_hp_mult` `tools/sim.py::pack_hp_mult` | 20 + 20 | `horde_member_hp`, `act2_wave_growth`, `boss_act2_steps_max` (`boss_hp` × `horde_hp_mult`) |
| `act2_ward(F)` | `tools/sim.py::act2_ward` | 17 | `act2_ward_per_region`, `act2_ward_max`, `boss_act2_steps_max` (Fusion olmayan Majimon hasarı) |
| `boss_act2_mult(F)` | `tools/sim.py::boss_act2_mult` | 9 | `boss_act2_growth`, `boss_act2_steps_max` (`boss_hp` bununla çarpılır) |
| `rebirth_enemy_dmg_mult(R)` | `tools/sim.py::rebirth_enemy_dmg_mult` | 4 | `rebirth_enemy_dmg_mult` (Godot: `CombatSim.dmg_mult`) |
| `resolve_after_run(resolve, new_boss, lost)` | `tools/sim.py::resolve_after_run` | 9 | `resolve_max` |
| `trail_count(slots, thin)` | `tools/sim.py::trail_count` | 21 | `trail_thin_cap` |
| `trail_coin_scale(density, F, count)` | `tools/sim.py::trail_coin_scale` | 168 | `floor_coin_units` ile aynı |
| `can_afford(bal, price)` | `tools/export_json.py::§3)` | 5 | — |

Ek vektörlü fonksiyonlar (2026-12-08): `boss_hp(F, asc)` ← `tools/sim.py::boss_hp`, `boss_coin_mult(F)` ← `tools/sim.py::boss_coin_mult`,
`passive_mult(L)` ← `tools/sim.py::upg_passive_mult`, `crit_factor(ch, cd)` ← `tools/sim.py::crit_factor`,
`upgrade_cap(add, R)` ← `tools/sim.py::upgrade_cap`, `evolve_req(add)` ← `tools/sim.py::evolve_req`,
`gate_floor(R)` ← `tools/sim.py::Profile.gate_floor`, `max_floor(R, crown)` ← `tools/sim.py::Profile.max_floor`,
`rebirth_rights(R, record_boss)` ← `tools/sim.py::rebirth_rights`,
`fusion_fee(F)` ← `tools/sim.py::fusion_fee`, `remembered_path_floor(R)` ← `tools/sim.py::remembered_path_floor`,
`endless_rc_gain(F, rewarded)` ← `tools/sim.py::endless_rc_gain`, `asc_charge(F, record)` ← `tools/sim.py::asc_charge`,
`endless_cap_bonus(F)` ← `tools/sim.py::endless_cap_bonus`.
Vektörsüz: `boss_mutatecoin(tier)` (`boss_mutatecoin` listesi). **Act 2 güç vektörleri:** `test_vectors.json` → `power` (`tools/export_json.py` `POWER_SCENARIOS`: F150 ve F125, Fusion'lı ordular) `Army.expected` ile 1e-9 karşılaştırılır.
Godot sürümleri stat toplamını (`StatSystem.add(...)`) argüman olarak alır. Yardımcılar (vektörsüz): `slot_role(i, F)`, `upgrade_max_affordable(...)`.

---

## 6. Veri sözleşmeleri (`godot_data` → `res://`)

Üretici `export_json.py`'dir: doğrulama `tools/export_json.py::§1)`, dosyalar `tools/export_json.py::§2)`. Tüketici `GameData`'dır.
Alan listesi ve anlamları GDD §15.1'dedir; anlık şekil `docs/CODE_MAP.md` §6'dadır.

| Dosya | Godot yeri | `int()` ile çevrilecek alanlar | Not |
|---|---|---|---|
| `params.json` | `res://data/` | JSON'da tam sayı yazılan anahtarlar (tam liste `GameData.INT_PARAMS`): `stack_tier_volley`, `stack_tier_trail`, `volley_bolts`, `volley_focus_default`, `poison_max_stacks`, `visible_army_max`, `fusion_star_weight`, `sim_mouse_aoe_max`, `floor_slots`, `density_slots`, `floor_groups`, `group_first`, `map_cap_base`, `map_cap_step`, `map_cap_max`, `map_lanes_min`, `boss_every`, `milestone_every`, `act1_last_floor`, `act2_last_floor`, `endless_last_floor`, `endless_upgrade_cap_per_floor`, `endless_asc_floors`, `endless_asc_band`, `mouse_base_radius_px`, `upgrade_cap_base`, `upgrade_cap_per_rebirth`, `evolve_req_base`, `evolve_req_min`, `crown_ascension`, `region_advantage_tier`, `card_choices_base`, `rebirth_rc_per_rebirth`, `endless_rc_per_threshold`, `swarm_group_size` | `version` = "2.0", `language` = "en". `hp_base` gibi tam görünen float'lar float kalır. |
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

Kural: `res://data/`, `res://i18n/strings.csv` ve `res://tests/test_vectors.json` elle düzenlenmez. Kopyayı `tools/export_json.py::sync_to_game` yapar (her `export_json.py` çalışmasının sonunda; `game/project.godot` yoksa atlar).

---

### 4.25. Test raporu kuralları (GDD §2.4, §2.6, §3.5, §4, §5.4.1, §6; karar 12 Aralık 2026 (3))

- **Stamina:** `RunManager.stamina_draining` `FIGHT` ve `BOSS` durumlarında doğrudur; Boss kesimi ve Boss Pass doldurmaz. Max Stamina büyüyünce (yeni Rekor Boss basamağı, Trail Ration) yalnızca kazanç eklenir (`game/autoload/run_manager.gd::refresh_max_stamina`). Sim'de Boss savaşının süre sınırı kalan Stamina'dır (`tools/sim.py::do_run`).
- **Başlangıç katı:** `game/scripts/systems/formulas.gd::top_start_floor` = aşılan en yüksek Boss'un ardındaki bölgenin ilk katı; `game/autoload/run_manager.gd::max_start_floor` Node istemez ve son bölgeyi (F91 / F191 …) aşmaz; `game/autoload/run_manager.gd::start_run` istenen katı bölgenin ilk katına yuvarlar. F1 üstü başlangıçta **kendini ayarlayan kese** (karar 13 Aralık 2026 (4)): `game/autoload/run_manager.gd::_record_floor_coin` her kat bitince (`_floor_done`, Boss kesimi) o katın MonCoin'ini (`RunManager.floor_mc`: `_pay`'in kat payı; sandık hariç) `Profile.floor_coin`'e yazar (kayıtta string anahtarlı `floor_coin`, `game/autoload/profile.gd::floor_coin_pairs`; `do_rebirth` siler). `game/scripts/systems/formulas.gd::start_purse` = atlanan katların kayıtlarının `start_purse_share`'i; alttaki bölgede kayıt yoksa -1 ve `start_run` Head Start'a `start_purse_floors` kat ekler (sim `tools/sim.py::start_purse`, `Profile.floor_coin`, `tools/sim.py::do_run`'ın `fl_mc`'si).
- **Kat başına düzgün zorluk (karar 13 Aralık 2026 (4)):** `game/scripts/systems/formulas.gd::region_pos` (bölge ortasında tam sayı) `horde_members` / `horde_size(F, i)`, `horde_hp_mult`, `map_cap`, `region_advantage` ve `stamina_drain`'i (max(doğrusal `stamina_drain_per_floor`, üstel `stamina_drain_r2` × `stamina_drain_growth`^(region_pos − 1))) sürer; `game/scripts/systems/formulas.gd::act2_steps` = (F − 100) / 10 `act2_ward`, `pack_hp_mult`, `boss_act2_mult`'u sürer. `region_number` yalnızca görsel / harita / şerit / Endless döngüsü içindir (`map_spawn_distance`, `CombatSim.lanes_for`).
- **Boss iyileşmesi, Max ve Auto-distribute (karar 13 Aralık 2026 (4)):** `game/autoload/run_manager.gd::_boss_heal` Boss kesimi ve Boss Pass'te Max HP'nin `boss_kill_heal_pct`'ini ekler (en çok Max HP; sim `do_run` aynı). `game/scripts/systems/spending.gd::amount` Max modunda bütçeyi `moncoin × buy_max_share` alır (en az 1 seviye). `game/scripts/systems/spending.gd::distribute` = `_buy_loop(upgrades, recruit, evolve hepsi açık)`; Revive durağında `game/scenes/ui/hud.gd::_on_distribute` düğmesi çağırır (alınabilir bir şey yoksa düğme kapalı).
- **Armor:** `game/scripts/systems/formulas.gd::armor_reduction` (sim `tools/sim.py::armor_reduction`) katın tipik vuruşuyla (`game/autoload/run_manager.gd::floor_hit` = `Formulas.dmg` × Rebirth çarpanı) bir pay hesaplar; katın her vuruşu (Boss dahil) aynı paydan geçer, Guard ondan sonra çarpar (`game/autoload/run_manager.gd::taken_reduction`). Vuruş başına pay denendi ve bırakıldı: Boss vuruşları Max HP'nin %5–25'i olduğundan Boss'ta zırh ~0'a iniyor, F200 Milestone'u 15 run sürüyordu.
- **İlk kesime dek yumuşak vuruş:** `game/autoload/run_manager.gd::first_kill_soft` `run.packs_killed` 0 iken `first_kill_dmg_mult` verir ve Öfke çarpanıyla birlikte `CombatSim.enemy_attacks`'a gider; sim `tools/sim.py::fight` aynı kuralı `run.kills` ve o savaşın kesimleriyle uygular.
- **İlk tüccar:** `RunState.shops` run'da gelen tüccarı sayar; ilkinin `unit`'i `shop_first_mult` ile çarpılır (`game/autoload/run_manager.gd::_merchant_visit`, sim `tools/sim.py::do_run`).
- **Yetenek alanları:** her formun `areas` listesi `[şekil, boyut]` taşır (`game/scripts/combat/army.gd::_area`; Fusion iki ebeveyninkini birleştirir). Yetenek atılırken boyutlar harita ölçeğiyle büyür (`game/scripts/combat/combat_sim.gd::area_scale`, `game/scripts/combat/army.gd::scaled_areas`; koninin açısı değil yalnızca menzili). Nişan `game/scripts/combat/army.gd::_aim` (kahramana en yakın 3 canavardan alanına en çok hedef sığan), ek hedefler `game/scripts/combat/army.gd::area_targets` → `game/scripts/combat/army.gd::_area_pick` / `game/scripts/combat/army.gd::in_area` / `game/scripts/combat/army.gd::_chain`; konumlar `game/scripts/combat/combat_sim.gd::field_pos` (uzak doğuş gerilmesi olmadan). Alanda bulunamayan ek hedeflerin payı ana hedefe ayrı vuruşlar olarak iner, her biri kendi taşmasıyla (`game/scripts/combat/army.gd::_spill`): toplam yetenek hasarı değişmez, sim değişmez. Dünya alanı yere kısa bir parlamayla çizer (`EventBus.majimon_skill_area` → `game/scenes/realm/world_view.gd::_on_skill_area`, `game/scenes/realm/world_view.gd::_draw_skill_areas`).
- **Endless sınırları, alımsız süre ipucu (12 Aralık 2026 (7)):** Overrun penceresi `game/scripts/systems/formulas.gd::overrun_window` (F200 üstü `endless_overrun_s`; `game/autoload/run_manager.gd::_try_overrun`, sim `tools/sim.py::overrun_window`); yoğun katlar F200'e kadar (`group_size`). İpucu: `game/scenes/ui/hud.gd::_watch_purchases` (run başına bir kez; MonCoin düşüşü = alım; savaş durumlarında `no_buy_hint_s` sn alım yok ve `game/scripts/systems/spending.gd::spendable` < `game/scripts/systems/spending.gd::cheapest_price` → `game/scenes/ui/hint_bubble.gd::show_again` `ui.hint.no_buy`).
- **Yoğun katlar (12 Aralık 2026 (6); 13 Aralık 2026 (4) ile kat başına):** `game/scripts/systems/formulas.gd::floor_groups` grup sayısını F1'de `floor_groups`'tan bölge `dense_from_region`'ın ilk katında `floor_groups_dense`'e eşit adımla çıkarır, `game/scripts/systems/formulas.gd::group_size` onu kullanır (sim `tools/sim.py::floor_groups`, `tools/sim.py::group_size`); yuva, coin ve can değişmez, yalnızca kat daha çok grupta gelir. Kat süresini grup sayısı × harita geçişi belirler (sahne boşalınca sıradaki grup öne çekilir), can çarpanı denendi ve kaldırıldı.
- **Kat iadesi (12 Aralık 2026 (4), (5), (6)):** savaşılan kat bitince `game/autoload/run_manager.gd::_on_floor_fight_cleared` → `game/autoload/run_manager.gd::_refund_stamina` (katın savaşında harcanan Stamina `RunManager.floor_spent` × `game/scripts/systems/formulas.gd::floor_refund`: run'ın ilk bölgesinde `floor_refund_share`, her yeni bölgede `floor_refund_decay` eksik; Max'ı aşmaz; karar 13 Aralık 2026 (2), önce Max Stamina'nın payıydı; `floor_spent` `game/autoload/run_manager.gd::_stamina_tick`'te FIGHT durumunda birikir, `game/autoload/run_manager.gd::_start_fight` sıfırlar); Boss kesimi, Boss Pass ve Overrun katı çağırmaz. Sim aynı yerde (`tools/sim.py::do_run`, `tools/sim.py::floor_refund`).
- **Bölge başı rampası (13 Aralık 2026 (2)):** `game/scripts/systems/formulas.gd::start_ramp`(F, S, kesinti): bölge başından (F1 üstü) başlayan run'ın ilk `start_ramp_floors` katında 1 − kesinti × (n − k) / n. Canavar canı ve hasarı `game/autoload/run_manager.gd::floor_ramp` (`start_ramp_cut`) → `game/scripts/combat/combat_sim.gd::add_floor` / `game/scripts/combat/combat_sim.gd::floor_hp` `ramp` argümanı (Overrun ölçüsü de); Stamina tüketimi `game/autoload/run_manager.gd::stamina_drain_per_s` (`start_ramp_drain_cut`). Sim: `tools/sim.py::start_ramp`, `tools/sim.py::make_floor` `ramp`, `do_run` içindeki `drain`.
- **Run Yorgunluğu (12 Aralık 2026 (5)):** `game/autoload/run_manager.gd::stamina_drain_per_s` tüketimi `game/scripts/systems/formulas.gd::run_fatigue_mult` ile çarpar (run'ın her yeni bölgesinde ×`run_fatigue`; HUD aynı değeri gösterir). Bölge sayımı `game/scripts/systems/formulas.gd::run_region` (`run.start_floor`'a göre). **Geç Yorgunluk:** aynı yerde × `game/scripts/systems/formulas.gd::late_fatigue_mult` (`run.time` `late_fatigue_start_s`'yi geçince her `late_fatigue_double_s`'de ×2; ipucu `ui.hint.late_fatigue`, `game/scenes/ui/hud.gd`). HUD rozeti `game/scenes/ui/hud.gd::_update_fatigue` (Stamina satırında `_fatigue`: başlamadan önceki son 60 sn'de turuncu `ui.hud.fatigue_soon` geri sayımı, sonra kırmızı `ui.hud.fatigue` çarpanı, ipucu metni `ui.hud.fatigue_tip`; karar 12 Aralık 2026 (6); test `tests/run_tests.gd` "fatigue badge"). Sim: `tools/sim.py::run_fatigue_mult`; Geç Yorgunluk savaş içinde arttığı için sim integralle sayar: `tools/sim.py::late_fatigue_area` (`do_run` içindeki `drain`) ve tersi `tools/sim.py::late_fatigue_seconds` (`cap`, `bcap`); `tools/sim.py::late_fatigue_mult` test vektörüdür.
- **Boss Streak kaldırıldı (13 Aralık 2026 (3)):** 12 Aralık 2026 (5)–(7)'de run'da kesilen her yeni Region Boss run sonuna dek hasarı çarpıyordu (`run.streak`, stat kaynağı `streak`, HUD rozeti, ipucu, NodeCoin dengesi). Kullanıcı isteğiyle hepsi kaldırıldı: parametreler (`streak_*`), formüller, `RunState.streak` (eski kayıtlardaki alanı `game/scripts/systems/run_state.gd::unpack` yok sayar), `nodes.json` `streak_side`, metinler ve vektörler. Sim'in build tipleri can / zırh statlarını `tools/sim.py` `SURVIVAL_STATS`'tan okur.
- **Build tipleri (sim):** `tools/sim.py::pick_node` `stamina_heavy` (Stamina ×`HEAVY_W_OWN`, can / zırh ×`HEAVY_W_OTHER`) ve `hp_heavy` (tersi); can / zırh Node'u `tools/sim.py::is_survival_node` (`SURVIVAL_STATS`). Run kaydında `bosses_killed` (run'da kesilen Boss).
- **Endurance III istisnası (12 Aralık 2026 (4)):** `CHAIN_ABOVE` Node'larının L1'i alt basamağın son seviyesi × `chain_above_mult`'tır (`tools/content.py::apply_ladders`; Excel aynı formülle).
- **Node fiyatları:** 2. kademe duvarlarının seviye hedef katları `NODE_LEVEL_TF_FIX` ile `content_levels.json`'ın önüne geçer (`tools/content.py::apply_level_costs`); basamak kuralı son seviyeyi bir merdiven adımından az aşan üst basamağı da araya çeker (`tools/content.py::apply_ladders`).
- **Senaryo testi 7:** F100 senaryosunun hasar toleransı 1.00'dır (yetenek alanları kalabalık akışta ~%10–15 daha fazla canavarın kahramana ulaşmasına yol açtı), F100 ordusunun Vitality'si 161, sınıf gücü 201, Mouse 174; F60 ordusunun sınıf gücü 99, Mouse 90 (`tools/export_json.py`; 13 Aralık 2026 (4): kat başına sürü ve kapasite F60 katını Kat Öfkesi'ne sokuyor, F100'de Godot hasarını sim'in +%119'una çıkarıyordu).

## 7. Eylem dizini

"Şunu yapmak/değiştirmek istiyorum → hangi kod?" sorusunun cevabıdır. Satır aralıkları `docs/CODE_MAP.md` §1'de bu tablodan otomatik çözülür.
Godot sütunundaki dosyalar **planlanandır**. Dosya yazılınca referans `` `game/…/dosya.gd::fonksiyon` `` biçimine çevrilir.

### 7.1. Veri ve denge (değişiklik her zaman `content.py`'de)

| Eylem | Kaynak kod | Godot | GDD |
|---|---|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` | `GameData.P` | §0, §5 |
| Düşman rolleri ve kat deseni | `tools/content.py::ENEMY_ROLES` `tools/content.py::WAVE_PATTERN` `tools/content.py::ROLE_UNLOCK_FLOOR` | `GameData.roles` | §3.2 |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` | `GameData.class_by_id` | §4.1, §4.3 |
| Pasifler | `tools/content.py::PASSIVES` | `GameData.passives` | §4.4 |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` | `GameData.upgrade_lines` | §5.2 |
| Node ekle/değiştir (109 Node) | `tools/content.py::NODES` `tools/content.py::N` | `GameData.node_by_id` | §6.5 |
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

| Eylem | Kaynak kod | Godot | GDD |
|---|---|---|---|
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` | `tr("ui.…")` | §21 |
| Hikâye metni | `tools/content.py::STORY_STRINGS` | `tr("story.…")` | §11, §21 |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` | `strings.csv` | §21 |
| Başarım ekle (Steam: `ACHIEVEMENTS`; yalnızca oyun içi: `GAME_ACHIEVEMENTS`; simge `ACH_ICON`, gizleme `ACH_REVEAL`) | `tools/content.py::ACHIEVEMENTS` | `achievement_system.gd` (yeni sayaç/bayrak ise `COUNTERS`/`FLAGS` ve `counter`/`flag`) | §21.6 |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` | pixel font | §13.1 |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` | — | §0.2 |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` | — | §0.2 |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` `tools/crosscheck.py::bad_chars` | `.gd`/`.tscn` taraması | §15.6 test 11 |

### 7.3. Oyun mantığı (referans uygulama → Godot karşılığı)

| Eylem | Referans (sim) | Godot | GDD |
|---|---|---|---|
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` `tools/sim.py::dmg_base` `tools/sim.py::enemy_floor` | `formulas.gd` | §3.3 |
| Mouse tıklaması, büyü, tek hedef / alan | `tools/sim.py::compute_power` (tek hedef + alan başına ek hedef) | `game/scenes/realm/world_view.gd::_unhandled_input` `game/autoload/run_manager.gd::click` `game/autoload/run_manager.gd::_mouse_tick` `game/autoload/run_manager.gd::_cast` `game/autoload/run_manager.gd::_bolt_tick` `game/autoload/run_manager.gd::_land` `game/autoload/run_manager.gd::mouse_single` `game/scripts/combat/combat_sim.gd::pick` `game/scripts/combat/combat_sim.gd::hit_radius` `game/scripts/combat/combat_sim.gd::in_radius` | §3.7 |
| Şeritler, Sürü dağılımı, kalabalık sırası | — (görüntü ve yerleşim; sim süreleri aynı) | `game/scripts/combat/combat_sim.gd::add_floor` `game/scripts/combat/combat_sim.gd::advance` `game/scripts/combat/combat_sim.gd::_place` `game/scripts/combat/combat_sim.gd::map_lanes` `game/scripts/combat/combat_sim.gd::lanes_for` `game/scripts/combat/combat_sim.gd::lane_count` `game/scripts/combat/combat_sim.gd::lane_y` `game/scripts/combat/combat_sim.gd::pos_of` | §2.3 |
| Kamera (uzaklaşan görüş) | — | `game/scenes/realm/world_view.gd::_update_camera` `game/scenes/realm/world_view.gd::zoom_for` `game/scenes/realm/world_view.gd::view_rect` `game/scripts/combat/combat_sim.gd::pos_of` (statik `far_stretch`) | §13.1 |
| Büyü ve vuruş patlaması (çizim; imleçte işaret yok) | — | `game/scenes/realm/world_view.gd::_draw_spells` `game/scenes/realm/world_view.gd::_on_strike` | §13.1 |
| Elle vuruş (serbest tıklama), Auto-Strike hızı, sağ tık anahtarı | `tools/sim.py::mouse_rate` `tools/sim.py::auto_strike_rate` | `game/autoload/run_manager.gd::click` `game/autoload/run_manager.gd::_mouse_tick` `game/autoload/run_manager.gd::toggle_auto_strike` `game/scripts/systems/formulas.gd::auto_strike_rate` `game/scenes/realm/world_view.gd::_unhandled_input` | §3.7 |
| Majimon / LunaMon / canavar animasyon üretimi (PixelLab Character) | — | `tools/art_import.py::char_plan` `tools/art_import.py::enemy_plan` `tools/art_import.py::char_ref` `tools/art_import.py::chars_create` `tools/art_import.py::chars_animate` `tools/art_import.py::characters` | §13.1 |
| Tıklayınca kapanan bildirimler | — | `game/ui/theme/ui_theme.gd::click_to_close` `game/scenes/ui/achievement_toast.gd::_dismiss` `game/scenes/ui/hud.gd::_build_notice` | §12 |
| Vuruş ve skill efektleri (üretim, sinyal, çizim) | — | `tools/art_import.py::vfx_fetch` `tools/art_import.py::vfx` `game/scripts/combat/army.gd::_attack` `game/scenes/realm/world_view.gd::_on_hit_fx` `game/scenes/realm/world_view.gd::_fx_busy` `game/scenes/realm/world_view.gd::_tick_fx` `game/scenes/realm/world_view.gd::_draw_fx` `game/scripts/systems/visuals.gd::fx_spec` `game/scripts/systems/visuals.gd::fx_scale` `game/scripts/systems/visuals.gd::draw_fx` | §13.2 |
| Ordunun sahnedeki dizilişi (sınıf başına tek gövde, sabit yuva) | — | `game/scenes/realm/world_view.gd::_sync_army` `game/scenes/realm/world_view.gd::_draw_army` `game/scenes/realm/world_view.gd::_slot_pos` `game/scenes/realm/world_view.gd::_on_shot` | §13.2 |
| DPS metre (kim ne kadar hasar veriyor) | — | `game/scripts/systems/damage_meter.gd::add` `game/scripts/systems/damage_meter.gd::rows` `game/scripts/combat/combat_sim.gd::hit` `game/scripts/combat/combat_sim.gd::_dot_damage` `game/scenes/ui/dps_meter.gd::toggle` `game/scenes/ui/dps_meter.gd::_draw` | §12.2 |
| Node karosu durumları (alınabilir / coin yetmiyor / fullenmiş / kilitli / seçili) | — | `game/scenes/ui/node_tree_screen.gd::look` `game/scenes/ui/node_tree_screen.gd::_refresh` `game/scenes/ui/node_tree_screen.gd::_make_tile` `game/scenes/ui/node_tree_screen.gd::_draw_level_bar` `game/scenes/ui/node_tree_screen.gd::_legend` `game/scenes/ui/node_tree_screen.gd::_build_links_layer` `game/scenes/ui/node_tree_screen.gd::_draw_links` `game/scenes/ui/node_tree_screen.gd::_whole_tree_zoom` | §12.2 |
| Atmosfer partikülü, yer gölgesi | — | `game/scripts/systems/atmosphere.gd::set_region` `game/scripts/systems/atmosphere.gd::tick` `game/scripts/systems/atmosphere.gd::draw` `game/scripts/systems/visuals.gd::draw_shadow` `game/scenes/realm/world_view.gd::_draw_shadows` `tools/art_import.py::fx` | §13.1 |
| Majimon / LunaMon / canavar animasyonu (sayfa, klip seçimi, çizim, ölüm) | — | `tools/art_import.py::unit_anims` `game/scripts/systems/unit_anim.gd::tick` `game/scripts/systems/unit_anim.gd::play` `game/scripts/systems/unit_anim.gd::enemy_pose` `game/scripts/systems/visuals.gd::unit_sheet` `game/scripts/systems/visuals.gd::draw_unit` `game/scripts/systems/visuals.gd::drop_unit_sheets` `game/scenes/realm/world_view.gd::_tick_units` `game/scenes/realm/world_view.gd::_on_enemy_fell` `game/scenes/realm/world_view.gd::_on_shot` | §13 |
| Ana karakter animasyonu (klip seçimi, çizim) | — | `game/scripts/systems/hero_anim.gd::tick` `game/scripts/systems/hero_anim.gd::end_clip` `game/scripts/systems/visuals.gd::draw_hero` `game/scripts/systems/visuals.gd::hero_frame` `game/scenes/realm/world_view.gd::pace_target` `game/scenes/realm/world_view.gd::_on_hero_hp` `tools/art_import.py::hero_anims` | §13 |
| Run bitiş yazısı ve esi | `tools/content.py::PARAMS` | `game/scenes/ui/run_end_banner.gd::_draw` `game/scenes/ui/run_end_banner.gd::skip` `game/scenes/realm/realm.gd::show_run_end` `game/scenes/main.gd::_on_run_ended` `game/scenes/main.gd::_after_run_end` | §2.5 |
| Revive esi | `tools/content.py::PARAMS` | `game/autoload/run_manager.gd::begin_intro` `game/scenes/main.gd::revive` | §2.5 |
| Oyun imleci | — | `game/scenes/main.gd::_apply_cursor` `game/scripts/systems/visuals.gd::CURSOR_TIP` | §12.3 |
| Node'da çift tıklama | — | `game/scenes/ui/node_tree_screen.gd::_on_tile_input` `game/autoload/profile.gd::buy_node` | §12.3 |
| Hero canı, öfke (Godot) | `tools/sim.py::fight` `tools/sim.py::compute_power` | `game/autoload/run_manager.gd::_hero_tick` `game/autoload/run_manager.gd::_hero_tick` `game/autoload/run_manager.gd::rage_mult` `game/autoload/run_manager.gd::regen_per_s` `game/autoload/run_manager.gd::damage_reduction` | §3.4, §3.5, §3.7 |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` `tools/sim.py::boss_coin_mult` | `formulas.gd` | §3.4 |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` `tools/sim.py::nodecoin_base` `tools/sim.py::floor_coin_units` | `formulas.gd` | §5.1 |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` `tools/sim.py::pick_card_auto` `tools/sim.py::grant_card_pick` `tools/sim.py::do_run` | `game/autoload/run_manager.gd::auto_pick_cards` `game/scripts/systems/card_offer.gd::auto_pick` `game/scenes/ui/right_panel.gd::_build_auto_strip` | §9.1, §5.4 |
| Kart hakkı (her 10 kat), Select Card, seçim, Double Card, Reroll | `tools/content.py::PARAMS` `tools/sim.py::do_run` `tools/sim.py::grant_card_pick` | `game/autoload/run_manager.gd::card_offer` `game/autoload/run_manager.gd::pick_card` `game/autoload/run_manager.gd::reroll_cards` `game/scenes/ui/card_picker.gd::_show` `game/scenes/ui/hud.gd::_build_select_card` `game/scenes/realm/realm.gd::open_cards` | §9.1, §12.1 |
| Kart mekanikleri (gerçek etki; sim `sim_value`) | `tools/content.py::CARDS` `tools/sim.py::build_stats` | `game/scripts/combat/combat_sim.gd::cond_mult` `game/scripts/combat/combat_sim.gd::spread_burn` `game/scripts/combat/army.gd::card_fx` `game/autoload/run_manager.gd::_card_mods` `game/autoload/run_manager.gd::_chain_strike` `game/autoload/run_manager.gd::_card_tick` | §9.4, §9.5 |
| Region Boss kiti (yetenekler, hasar bütçesi, Phase 2, mermiler) | `tools/content.py::BOSS_ABILITIES` `tools/sim.py::fight` | `game/scripts/combat/boss_ai.gd::tick` `game/scripts/combat/boss_ai.gd::_use` `game/scripts/combat/boss_ai.gd::budget` `game/scripts/combat/boss_ai.gd::mouse_hit` `game/autoload/run_manager.gd::_boss_kit_tick` | §3.4 |
| Momentum Climb (Rekor Boss, başlangıç katı, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` `tools/sim.py::top_start_floor` `tools/sim.py::overrun` `tools/sim.py::head_start_moncoin` `tools/sim.py::resolve_after_run` `tools/sim.py::army_total_dps` `tools/sim.py::trail_count` `tools/sim.py::trail_coin_scale` `tools/sim.py::do_run` | `formulas.gd`, `run_manager.gd` | §2.4 |
| Ana karakter yetenekleri (Nova, Rally, Guard) | `tools/sim.py::hero_skills` `tools/sim.py::with_hero_skills` | `game/scripts/systems/hero_skills.gd::unlocked` `game/autoload/run_manager.gd::use_skill` `game/autoload/run_manager.gd::skill_usable` `game/autoload/run_manager.gd::taken_reduction` `game/scenes/ui/hud.gd::_update_skills` | §3.10 |
| Boss'un yüklü saldırısı ve zayıf nokta | `tools/sim.py::with_hero_skills` | `game/autoload/run_manager.gd::_charge_tick` `game/autoload/run_manager.gd::_break_charge` `game/scenes/realm/world_view.gd::_draw_hands` | §3.10 |
| Tüccar (Merchant) ve malları | `tools/content.py::WARES` `tools/sim.py::shop_floor` `tools/sim.py::ware_price` | `game/autoload/run_manager.gd::_merchant_visit` `game/autoload/run_manager.gd::_open_offer` `game/scripts/systems/spending.gd::buy_ware` `game/scenes/ui/shop_picker.gd` `game/scenes/ui/hud.gd::_build_shop_button` | §5.4.1 |
| Skill Mastery satırı | `tools/sim.py::skill_mastery_mult` `tools/sim.py::upgrade_cost` | `game/scripts/systems/spending.gd::line_cap` `game/scripts/systems/spending.gd::growth` `game/scripts/combat/army.gd::form_list` | §5.4.1 |
| Node kuralları: dışlama, sınıf bağı, sınıf sayısı, Rebirth mührü | `tools/content.py::N` `tools/sim.py::node_available` `tools/sim.py::node_parent_ok` `tools/sim.py::build_stats` | `game/autoload/profile.gd::node_parent_ok` `game/scenes/ui/node_tree_screen.gd::_parent_text` `game/autoload/profile.gd::node_barred_by` `game/autoload/profile.gd::can_buy_node` `game/autoload/stat_system.gd::rebuild` `game/scenes/ui/node_tree_screen.gd::_block_text` | §6.6 |
| Node fiyat eğrisini ileri katlarda germek | `tools/content.py::node_cost_log10` (`node_cost_stretch`) | (fiyat `nodes.json` `costs` içinde gelir) | §6.5 |
| Node simgesi seç / değiştir, yeni simge ekle | `tools/content.py::node_icon` `tools/art_import.py::icons` (`tools/art_icons.json`) | `game/scripts/systems/visuals.gd::icon` `game/ui/ui_icon.gd::_draw_art` | §13.1 |
| Sandık animasyonu (düşüş, bekleme, açılış, coin saçılması) | — | `game/scenes/realm/world_view.gd::_draw_chest` `game/scenes/realm/world_view.gd::_draw_chest_open` `game/scenes/realm/world_view.gd::_on_chest_opened` | §3.10 |
| Sınıfa göre birim fiyatı | `tools/sim.py::class_cost_mult` `tools/content.py::CLASSES` | `game/scripts/systems/formulas.gd::class_cost_mult` `game/scripts/systems/spending.gd::class_mult` | §4.2 |
| Node seviye merdiveni, basamak fiyatı (üst basamak alt basamağın son iki seviyesi arasında), seviye sayısı | `tools/content.py::apply_ladders` `tools/content.py::ladder_ratio` `tools/content.py::chain_parent` `tools/content.py::apply_relevel` | — | §6.3 |
| Sandık | `tools/sim.py::chest_bonus` | `game/autoload/run_manager.gd::_drop_chest` `game/autoload/run_manager.gd::_open_chest` `game/scenes/realm/world_view.gd::_draw_chest` | §3.10 |
| Otomatik alım en ucuzdan, sınırsız | `tools/sim.py::spend` (aynı sıra) | `game/scripts/systems/spending.gd::auto_spend` `game/scripts/systems/spending.gd::_buy_loop` `game/scenes/ui/right_panel.gd::_refresh_auto` | §5.4 |
| Stamina (run saati, bölge tüketimi, dolum, Endurance Node'ları) | `tools/sim.py::stamina_drain` `tools/sim.py::max_stamina` `tools/sim.py::do_run` `tools/calibrate.py::stamina_need` | `game/autoload/run_manager.gd::_stamina_tick` `game/autoload/run_manager.gd::refresh_max_stamina` `game/scenes/ui/hud.gd::_update_stamina` | §2.6 |
| Tam Sayı Kuralı (vuruş, düşüm, havuz, fiyat) | `tools/sim.py::roll_int` `tools/sim.py::round_coin` `tools/sim.py::round_stat` | `game/scripts/combat/combat_sim.gd::whole` `game/scripts/combat/combat_sim.gd::_dot_damage` `game/autoload/run_manager.gd::_heal` | §3.9 |
| Node fiyat dayanakları ve hedef katlar (kalibrasyon) | `tools/calibrate.py::fit_anchors` `tools/calibrate.py::run_income` | — (`nodes.json` `costs[]`) | §6.3 |
| LunaMon (savaş dışı yoldaş, yer tutucu) | — | `game/scripts/systems/visuals.gd::draw_lunamon` | §3.1 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` `tools/sim.py::upg_hp_mult` `tools/sim.py::upg_passive_mult` `tools/sim.py::upgrade_cost` `tools/sim.py::upgrade_cap` | `formulas.gd`, `game/scripts/systems/spending.gd::level_cap` `game/scripts/systems/spending.gd::over_cap` `game/scripts/systems/spending.gd::amount` (yumuşak tavan) | §5.2 |
| Birim fiyatı (sınırsız ordu, `k²` freni, Recruiter indirimi), Evolve şartı | `tools/sim.py::unit_cost` `tools/sim.py::evolve_req` `tools/sim.py::spend` | `game/scripts/systems/spending.gd::unit_price` `game/scripts/systems/spending.gd::can_recruit` | §4.2, §5.3 |
| Stat birleştirme ve pasifler | `tools/sim.py::Stats` `tools/sim.py::is_pct` `tools/sim.py::build_stats` | `game/autoload/stat_system.gd::rebuild` `game/autoload/stat_system.gd::_add_passives` | §3.6, §4.4 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` `tools/sim.py::crit_factor` | `game/scripts/combat/army.gd::form_list` `game/scripts/combat/army.gd::expected` | §3.7 |
| Ordu saldırısı, hedefleme, element etkileri, yetenek patlamaları | `tools/sim.py::fight` `tools/sim.py::compute_power` `tools/sim.py::with_hero_skills` | `game/scripts/combat/combat_sim.gd::active` `game/scripts/combat/combat_sim.gd::pos_of` `game/scripts/combat/army.gd::tick` `game/scripts/combat/army.gd::_attack` `game/scripts/combat/army.gd::volley_shares` `game/scripts/combat/army.gd::_on_hit` `game/scripts/combat/combat_sim.gd::control` `game/scripts/combat/combat_sim.gd::status_tick` | §3.1, §3.8 |
| Kat akışı (yuvalar, kalabalık gruplar, harita kapasitesi, doğuş mesafesi, harita hızı; dalga yok) | `tools/sim.py::make_floor` `tools/sim.py::floor_slots` `tools/sim.py::group_size` `tools/sim.py::slot_spawn_s` `tools/sim.py::map_speed_mult` `tools/sim.py::map_cap` `tools/sim.py::map_spawn_distance` `tools/sim.py::fight` | `game/scripts/combat/combat_sim.gd::add_floor` `game/scripts/combat/combat_sim.gd::advance` `game/scripts/systems/formulas.gd::group_size` `game/scripts/systems/formulas.gd::slot_spawn_s` `game/scripts/systems/formulas.gd::map_speed_mult` `game/autoload/run_manager.gd::_start_fight` `game/autoload/run_manager.gd::_on_floor_fight_cleared` `game/autoload/run_manager.gd::creatures_left` | §2.3 |
| Haritaya göre sabit kamera | — (görüntü) | `game/scenes/realm/world_view.gd::map_zoom` `game/scenes/realm/world_view.gd::lowest_zoom` `game/scenes/realm/world_view.gd::_update_camera` | §13.1 |
| Savaş adımı (kat/Boss, öfke, ölüm) | `tools/sim.py::fight` | `combat_sim.gd`, `boss_ai.gd` | §3.4, §15.4 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` | `game/scripts/systems/spending.gd::auto_spend` `game/scripts/systems/spending.gd::buy_unit` `game/scripts/systems/spending.gd::evolve` | §5.4 |
| Fusion yapma, ücret, otomatik sıra | `tools/sim.py::fuse_all` `tools/sim.py::fusion_fee` | `game/scripts/systems/fusion_table.gd::fuse` `game/scripts/systems/fusion_table.gd::auto_choice` `game/scripts/systems/fusion_table.gd::auto_fuse` `game/scripts/systems/formulas.gd::fusion_fee` | §4.5, §5.4 |
| Fusion gücü ve element vuruşları | `tools/sim.py::compute_power` | `game/scripts/combat/army.gd::_fusion_form` `game/scripts/combat/army.gd::_element_hit` `game/scripts/combat/army.gd::_element_skill` | §4.5 |
| Fusion Reserve kumbarası, Excluded Classes | — | `game/autoload/run_manager.gd::_pay` `game/scripts/systems/spending.gd::spendable` `game/scripts/systems/spending.gd::_buy_loop` `game/autoload/profile.gd::toggle_exclude` | §5.4 |
| Fusion sekmesi (masa, koleksiyon, favoriler) | — | `game/scenes/ui/fusion_page.gd::refresh` `game/autoload/profile.gd::discover_fusion` `game/autoload/profile.gd::toggle_favorite` | §4.5, §12 |
| Rebirth (sıfırlama, Remembered Path, RC) ve RC ağacı | `tools/sim.py::do_rebirth` `tools/sim.py::remembered_path_floor` `tools/sim.py::boss_mutatecoin` | `game/autoload/profile.gd::do_rebirth` `game/autoload/profile.gd::rebirth_ready` `game/autoload/profile.gd::can_buy_rb` `game/autoload/profile.gd::buy_rb` `game/autoload/profile.gd::take_relic` `game/scenes/ui/rebirth_screen.gd::_layout` | §7 |
| Endless: Ascension yükü, Endless RC eşikleri, F999, esneyen tavanlar | `tools/sim.py::endless_rc_gain` `tools/sim.py::asc_charge` `tools/sim.py::endless_cap_bonus` `tools/sim.py::do_run` `tools/sim.py::finish_run` | `game/autoload/run_manager.gd::_on_boss_killed` `game/autoload/run_manager.gd::_boss_pass` `game/autoload/run_manager.gd::_end` `game/autoload/run_manager.gd::damage_reduction` `game/autoload/run_manager.gd::regen_per_s` `game/scripts/systems/spending.gd::level_cap` `game/scripts/systems/formulas.gd::enemy_floor` | §8 |
| Ascension ekranı, Endless düğmesi, Eternal paleti | — | `game/scenes/ui/ascension_screen.gd::_build_progress` `game/scenes/ui/ascension_screen.gd::_build_thresholds` `game/scenes/main.gd::show_ascension` `game/scripts/systems/visuals.gd::region_color` | §8.1, §12.1 |
| Test profilleri (sim oyuncusundan: Act 1 F50, Act 1 F90 / F100 kapısı, Rebirth 1 başı, Act 2 sınırı (Rekor ≥ F150, Rebirth'ten önce; o an yoksa Act 2'deki en yüksek Rebirth anı, 12 Aralık 2026 (5)), Crown / F201; R0 profilleri Rebirth aynı run'da olursa Rebirth'ten hemen önceki anda alınır ve Rekor hedef Boss'ta kesilir (`tools/sim_report.py::_dev_snapshot` `cap`, 12 Aralık 2026 (6)); `tools/sim_report.py::dev_profiles`) | — | `game/scripts/systems/dev_saves.gd::apply` `game/scripts/systems/dev_saves.gd::climb_nodecoin` | §12.5 |
| Başarımlar: koşullar, açılma, bildirim, Steam, Achievements ekranı | `tools/content.py::ACHIEVEMENTS` `tools/content.py::GAME_ACHIEVEMENTS` | `game/scripts/systems/achievement_system.gd::met` `game/scripts/systems/achievement_system.gd::counter` `game/scripts/systems/achievement_system.gd::unlock_new` `game/autoload/steam_bridge.gd::queue_check` `game/autoload/steam_bridge.gd::sync_all` `game/scenes/ui/achievement_toast.gd::_next` `game/scenes/ui/achievements_screen.gd::_fill` `game/scripts/systems/achievement_system.gd::revealed` `game/scripts/systems/achievement_system.gd::progress` | §12.1, §14.6, §21.6 |
| Geliştirici menüsü (F12) | — | `game/scenes/ui/dev_menu.gd::_ready` `game/scenes/ui/dev_menu.gd::_load` (test profili yüklenince `SaveManager.autosave` kapanır: test profili hiç kaydedilmez) `game/scenes/main.gd::toggle_dev_menu` | §12.5 |
| Kapı / Crown ekran akışı, ara sahneler | — | `game/scenes/main.gd::_on_run_ended` `game/scenes/main.gd::_play_cutscene` `game/scenes/main.gd::show_rebirth` `game/autoload/run_manager.gd::_on_boss_killed` | §7.1, §7.4, §11 |
| Auto-Node Architect (şablonu doldurma) | — | `game/autoload/profile.gd::fill_template` `game/autoload/run_manager.gd::_end` | §6.1, §7.3 |
| Kart teklifi | `tools/sim.py::rarity_weights` `tools/sim.py::card_eligible` `tools/sim.py::make_offer` | `game/scripts/systems/card_offer.gd::rarity_weights` `game/scripts/systems/card_offer.gd::eligible` `game/scripts/systems/card_offer.gd::generate` | §9.3 |
| Run akışı ve run sonu | `tools/sim.py::do_run` `tools/sim.py::finish_run` | `run_manager.gd` | §2, §15.5 |
| Rebirth basamağı, biriken haklar, son kat | `tools/sim.py::Profile.gate_floor` `tools/sim.py::Profile.max_floor` `tools/sim.py::rebirth_rights` `tools/sim.py::grant_rebirth_steps` `tools/sim.py::do_rebirth` | `game/scripts/systems/formulas.gd::gate_floor` `game/scripts/systems/formulas.gd::max_floor` `game/scripts/systems/formulas.gd::rebirth_rights` `game/autoload/profile.gd::rebirth_rights` `game/autoload/profile.gd::grant_rebirth_steps` `game/autoload/profile.gd::do_rebirth` | §7.1, §7.2 |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` | `node_tree.gd` | §6.1 |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` `tools/sim.py::evolve_unlocked` `tools/sim.py::passive_active` | `game/autoload/profile.gd::class_unlocked` `game/autoload/profile.gd::evolve_unlocked` `game/autoload/profile.gd::passive_active` | §4 |
| Sağ panel (Upgrade satırları, MajiMon sekmesi) | — | `game/scenes/ui/right_panel.gd::_sync_upgrade_rows` `game/scenes/ui/right_panel.gd::_make_card` | §12 |
| Kayıt (atomik yazma, `.bak`, göç, profil yuvaları, kayıt silme) | — | `game/autoload/save_manager.gd::write_slot` `game/autoload/save_manager.gd::delete_slot` `game/scenes/main.gd::_delete_profile` `game/scenes/ui/main_menu.gd::_delete_button` `game/autoload/save_manager.gd::read_slot` `game/autoload/save_manager.gd::migrate` `game/autoload/save_manager.gd::load_slot` `game/autoload/save_manager.gd::request_save` `game/autoload/profile.gd::to_dict` `game/autoload/profile.gd::from_dict` | §14.3 |
| Test tıklayıcısı (F10, [ / ], F11, insan hızında tıklama, yalnızca debug) | — | `game/autoload/test_clicker.gd::tick` `game/autoload/test_clicker.gd::target` `game/autoload/test_clicker.gd::_send` `game/autoload/test_clicker.gd::set_on` `game/autoload/test_clicker.gd::step_rate` `game/autoload/test_clicker.gd::next_rate` `game/autoload/telemetry.gd::_on_test_clicker` `game/scenes/realm/world_view.gd::_unhandled_input` | §14 |
| Denge günlüğü (oturum CSV'si, run özeti, F9 yolu) | — | `game/autoload/telemetry.gd::_start` `game/autoload/telemetry.gd::_log` `game/autoload/telemetry.gd::_write_summary` `game/autoload/telemetry.gd::_killer` `game/autoload/telemetry.gd::_show_path` `game/autoload/run_manager.gd::_pay` `game/autoload/profile.gd::buy_node` | §14 |
| Kat başından devam, NC koruması, kart hakkı tekrarı | — | `game/autoload/run_manager.gd::resume` `game/autoload/run_manager.gd::save_dict` `game/autoload/run_manager.gd::_begin_floor` `game/autoload/run_manager.gd::_pay` `game/scripts/systems/run_state.gd::pack` `game/scripts/systems/run_state.gd::unpack` | §14.3 |
| Node şablonları (5 yuva, respec + en ucuzdan yeniden alım) | — | `game/autoload/profile.gd::save_template` `game/autoload/profile.gd::apply_template` `game/scenes/ui/node_tree_screen.gd::_build_templates` | §6.1 |
| Kılavuzlar (oyunu durdurur, yeri gösterir; `ui.guide.*`) | — | `game/scripts/systems/guide.gd::due` `game/scripts/systems/guide.gd::done` `game/scenes/ui/guide_layer.gd::_layout` `game/scenes/realm/realm.gd::_guide_tick` `game/scenes/realm/realm.gd::guide_rect` `game/scenes/ui/right_panel.gd::guide_rect` `game/scenes/ui/hud.gd::guide_rect` | §12.4 |
| FTUE ipuçları (`ui.hint.*`, profil başına bir kez, oyunu durdurmaz) | — | `game/autoload/profile.gd::hint_once` `game/scenes/ui/hint_bubble.gd::show_once` `game/scenes/ui/hud.gd::_ftue` | §12.4 |
| Ayarlar ekranı, tuş atama, ayarların uygulanması | — | `game/scenes/ui/settings_screen.gd::_build` `game/scenes/ui/settings_screen.gd::_input` `game/scripts/systems/game_settings.gd::apply_all` `game/scripts/systems/game_settings.gd::rebind` `game/scripts/systems/game_settings.gd::pressed` `game/scenes/main.gd::open_settings` | §12.3 |
| Oyun menüsü (Esc), menü düğmesi, "Back to <ekran>", Ana Menü Continue | — | `game/scenes/main.gd::esc_action` `game/scenes/main.gd::open_menu` `game/scenes/main.gd::close_menu` `game/scenes/main.gd::_set_screen` `game/ui/theme/ui_theme.gd::menu_button` `game/scripts/systems/pause_menu_text.gd::back` `game/scenes/ui/pause_menu.gd::_ready` `game/scenes/ui/node_tree_screen.gd::_build_top_bar` `game/scenes/ui/main_menu.gd::_ready` | §12 |
| Sağ panel sekme çubuğu, bekleyen alım noktası, alım parlaması | — | `game/scenes/ui/right_panel.gd::_build_tabs` `game/scenes/ui/right_panel.gd::_style_tabs` `game/scenes/ui/right_panel.gd::tab_waiting` `game/scenes/ui/right_panel.gd::_flash` | §12.2 |
| HUD Retreat (iki tıklama) | — | `game/scenes/ui/hud.gd::_on_retreat_pressed` | §12 |
| Pause katmanı ve menüye dönüş | — | `game/scenes/ui/pause_menu.gd::_ready` `game/scenes/realm/realm.gd::_process` `game/scenes/main.gd::quit_to_menu` `game/autoload/run_manager.gd::suspend` | §12.3, §14.3 |
| Ana Menü: Continue, profil seçici, kahraman adı | — | `game/scenes/ui/main_menu.gd::_build_slots` `game/scenes/main.gd::revive` `game/scenes/main.gd::_select_profile` | §12.1, §14.3 |
| Armor payı (katın vuruşuna göre) | `tools/sim.py::armor_reduction` `tools/sim.py::floor_hit` `tools/sim.py::compute_power` | `game/scripts/systems/formulas.gd::armor_reduction` `game/autoload/run_manager.gd::floor_hit` `game/autoload/run_manager.gd::damage_reduction` `game/autoload/run_manager.gd::taken_reduction` | §3.5 |
| Majimon yetenek alanı (şekil, nişan, ayrı vuruşlar, çizim) | `tools/sim.py::compute_power` (toplam korunur) | `game/scripts/combat/army.gd::_attack` `game/scripts/combat/army.gd::_aim` `game/scripts/combat/army.gd::area_targets` `game/scripts/combat/army.gd::in_area` `game/scripts/combat/combat_sim.gd::area_scale` `game/scenes/realm/world_view.gd::_draw_skill_areas` | §4 |
| İlk kesime dek yumuşak vuruş; run'ın ilk tüccarı | `tools/sim.py::fight` `tools/sim.py::do_run` | `game/autoload/run_manager.gd::first_kill_soft` `game/autoload/run_manager.gd::_merchant_visit` | §3.5, §5.4.1 |
| Run Yorgunluğu, azalan kat iadesi (harcanan Stamina'dan), bölge başı rampası, kendini ayarlayan kese, Geç Yorgunluk rozeti, yoğun katlar | `tools/sim.py::run_fatigue_mult` `tools/sim.py::floor_refund` `tools/sim.py::group_size` `tools/sim.py::do_run` `tools/sim.py::start_ramp` `tools/sim.py::start_purse` | `game/scripts/systems/formulas.gd::run_fatigue_mult` `game/scripts/systems/formulas.gd::floor_refund` `game/scripts/systems/formulas.gd::late_fatigue_mult` `game/scripts/systems/formulas.gd::group_size` `game/autoload/run_manager.gd::_on_boss_killed` `game/autoload/run_manager.gd::stamina_drain_per_s` `game/autoload/stat_system.gd::rebuild` `game/scenes/ui/hud.gd::_update_zone` `game/scenes/ui/hud.gd::_update_fatigue` `game/scripts/systems/formulas.gd::overrun_window` `game/scenes/ui/hud.gd::_watch_purchases` `game/scripts/systems/formulas.gd::start_ramp` `game/scripts/systems/formulas.gd::start_purse` `game/autoload/run_manager.gd::floor_ramp` `game/autoload/run_manager.gd::_refund_stamina` `game/autoload/run_manager.gd::_record_floor_coin` `game/autoload/profile.gd::floor_coin_pairs` | §2.3, §2.4, §2.6, §12.4 |
| Kat başına düzgün zorluk (bölge sayacı, sürü, Act 2 basamağı, grup sayısı, tüketim) | `tools/sim.py::region_pos` `tools/sim.py::horde_members` `tools/sim.py::horde_size` `tools/sim.py::act2_steps` `tools/sim.py::floor_groups` `tools/sim.py::stamina_drain` | `game/scripts/systems/formulas.gd::region_pos` `game/scripts/systems/formulas.gd::horde_members` `game/scripts/systems/formulas.gd::horde_size` `game/scripts/systems/formulas.gd::act2_steps` `game/scripts/systems/formulas.gd::floor_groups` `game/scripts/systems/formulas.gd::stamina_drain` `game/scripts/combat/combat_sim.gd::add_floor` `game/scripts/combat/combat_sim.gd::floor_members` | §2.3, §2.6 |
| Boss iyileşmesi (%25), Max payı, Auto-distribute | `tools/sim.py::do_run` | `game/autoload/run_manager.gd::_boss_heal` `game/scripts/systems/spending.gd::amount` `game/scripts/systems/spending.gd::distribute` `game/scenes/ui/hud.gd::_on_distribute` | §2.4, §2.6, §5 |
| Başlangıç katı (aşılan Boss'un ardındaki bölge, başlangıç kesesi), atlanan katlar, Revive durağı, Start Floor, Head Start I–III, Auto Floor Start | `tools/sim.py::do_run` (`PREP_S`) `tools/sim.py::head_start_moncoin` `tools/sim.py::top_start_floor` | `game/autoload/run_manager.gd::start_run` `game/autoload/run_manager.gd::max_start_floor` `game/autoload/run_manager.gd::start_floors` `game/autoload/run_manager.gd::_skip_floor` `game/scenes/ui/node_tree_screen.gd::_fill_start_pick` `game/autoload/run_manager.gd::_enter_prep` `game/autoload/run_manager.gd::leave_prep` `game/autoload/run_manager.gd::auto_start_on` `game/scenes/ui/hud.gd::_build_start_floor` `game/scenes/ui/node_tree_screen.gd::_build_top_bar` | §2.4 |
| Sürü paketleri (üye canı, üye üye coin, çizim) | `tools/sim.py::horde_size` `tools/sim.py::horde_hp_mult` `tools/sim.py::pack_hp_mult` | `game/scripts/combat/combat_sim.gd::add_floor` `game/scripts/combat/combat_sim.gd::alive_members` `game/scripts/combat/combat_sim.gd::member_points` `game/scripts/combat/combat_sim.gd::pack_reach` `game/autoload/run_manager.gd::_collect_dead` `game/autoload/run_manager.gd::_pay_members` | §2.3 |
| Element Affinity, Element Kalkanı (Fusion duvarı) | `tools/sim.py::compute_power` `tools/sim.py::act2_ward` | `game/scripts/combat/army.gd::elem_mult` `game/scripts/systems/formulas.gd::act2_ward` | §3.1, §6.6 |
| Ses efekti çalma, kopya sınırı, öncelik, müzik geçişi ve kısma | — | `game/autoload/audio.gd::play` `game/autoload/audio.gd::_steal` `game/autoload/audio.gd::duck` `game/autoload/audio.gd::wanted_music` `game/autoload/audio.gd::play_music` `game/autoload/audio.gd::_connect_events` `game/scripts/systems/game_settings.gd::ensure_buses` | §13.3 |
| Ses üretimi ve işleme (PixelLab → game/audio) | — | `tools/audio_import.py::make` `tools/audio_import.py::fetch` `tools/audio_import.py::pick` `tools/audio_import.py::process` `tools/audio_import.py::trim_mp3_loop` | §13.3 |
| Tam oyun simülasyonu | `tools/sim.py::simulate` `tools/sim.py::summarize` | — | §16 |

### 7.4. Üretim hattı ve belgeler

| Eylem | Kaynak kod | GDD |
|---|---|---|
| Simülasyon raporu | `tools/sim_report.py::one` `tools/sim_report.py::endless_probe` `tools/sim_report.py::climb_stats` `tools/sim_report.py::playtest_rows` | §2.4, §16 |
| Oyuncu tipi testi (Node alım alışkanlıkları, alımsız süre) | `tools/playtest.py::play` `tools/sim.py::pick_node` `tools/sim.py::buy_nodes` `tools/sim.py::buy_mc_nodes` · Godot botu: `game/tests/run_tests.gd::_run_playtest` | §16.8 |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` `tools/build_gdd.py::fill` | — |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` | — |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` | §12.3 |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` `tools/md2docx.js::makeTable` | — |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` `tools/build_excel.py::sheet` | — |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` | — |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` | §21 |
| JSON dosyası ekle | `tools/export_json.py::§2)` `tools/export_json.py::dump` | §15.1 |
| Test vektörü ekle | `tools/export_json.py::§3)` `tools/export_json.py::tv` | §15.6-A |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` | — |
| Yeni görsel ekle (sprite, kart) | `tools/art_import.py::plan` `tools/art_import.py::upload` `tools/art_import.py::unzoom` `tools/art_import.py::fetch` `tools/art_import.py::process` `tools/art_import.py::sheet` | §13 |
| Dış çizgi düzeltmesi (açık noktaları temizle; oyun + PixelLab hesabı) | — | `tools/art_outline.py::fix` `tools/art_outline.py::pick` `tools/art_outline.py::check` `tools/art_import.py::outlined` `tools/art_import.py::outline_color` `tools/art_import.py::outline_push` `tools/art_import.py::outline_check` | §13 |
| Ana karakterin gözleri (beyaz göz akı, yeşil iris, siyah göz bebeği; tablodan çizim) | — | `tools/art_hero.py::detect` `tools/art_hero.py::opening` `tools/art_hero.py::geometry` `tools/art_hero.py::redraw` `tools/art_hero.py::check` `tools/art_import.py::outlined` `tools/art_import.py::hero_anims` `tools/art_import.py::_hero_sources` `tools/art_import.py::hero_check` | §13 |
| Düz ölüm: ölüm klibinden vuruş karelerini at | — | `tools/art_import.py::death_start` `tools/art_import.py::death_trim` `tools/art_import.py::unit_anims` | §13 |
| Sprite yönünü ya da kesimini düzelt | `tools/art_flip.json`, `tools/art_opts.json` → `tools/art_import.py::process` `tools/art_import.py::cutout` | §13 |
| Bölge harita katmanları | `tools/art_maps.py::build` `tools/art_maps.py::seamless_x` `tools/art_maps.py::detect_bands` · Godot: `game/scenes/realm/world_view.gd::_draw_back` `game/scenes/realm/world_view.gd::_draw_front` `game/scenes/realm/world_view.gd::_draw_strip` | §13.1 |
| Kart görseli ve yazı kutuları | `tools/art_cards.py::finish` · Godot: `game/scenes/ui/card_picker.gd::_picture_card` `game/scenes/ui/card_picker.gd::_pic_box` | §13.1 |
| Ana karakter animasyon karelerini indir | `tools/art_import.py::characters` | §13 |
| PixelLab kütüphanesine kaydet | `tools/art_import.py::library` `tools/art_import.py::display_name` `tools/art_import.py::mcp_call` | §13 |
| Sprite boyutu, dünya çözünürlüğü | `game/scripts/systems/visuals.gd::SPRITE_H` `game/scripts/systems/visuals.gd::RENDER_SCALE` `game/scripts/systems/visuals.gd::draw_sprite` `game/scripts/systems/visuals.gd::draw_art` | §13.1 |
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
| `python3 playtest.py 4` | Oyuncu tipi testi (8 alışkanlık × 4 tohum, ~1 dk) | Planlı / en ucuz / rastgele oyuncu Crown'a ulaşır; alımsız ≥ 120 sn dönem 0 |

### 9.2. Godot tarafı (proje kurulunca)

- **Birim:** `tests/run_tests.gd` (sahne `tests/run_tests.tscn`). `test_vectors.json` içindeki tüm vektörler ve `NumberFormat` örnekleri geçmelidir (GDD §15.6-A). Komut: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game res://tests/run_tests.tscn` → "TESTS: N passed, 0 failed", çıkış kodu 0. `-s` ile çalıştırılmaz: Godot o modda autoload adlarını derleme anında tanımaz.
- **Tek süit:** `-- --only=stamina,scenarios` yalnızca adı verilen süitleri çalıştırır (`_run_<ad>`).
- **Bot oyunu (gerçek motor):** `-- --only=playtest [--policy=cheapest|random|no_stamina|no_build] [--seeds=3] [--hours=1] [--until=act1|crown|f999] [--runs]` yeni profilden başlayıp oyunu gerçek `RunManager` döngüsüyle oynatır (`game/tests/run_tests.gd::_run_playtest`); ilk Boss, Act 1, Crown, en uzun run ve en uzun alımsız süreyi yazar. Varsayılan test çalıştırmasına dahil değildir. Simülasyonla (`playtest.py`) karşılaştırmak için kullanılır.
- **Uygulanan senaryolar:** run döngüsü, ilk run (`_run_first_run`), Stamina (`_run_stamina`), tam sayılar (`_run_integers`), Momentum Climb (`_run_climb`: başlangıç katı seçenekleri, toplu ödül, Boss Pass, kart hakları, Revive durağı: doğuş yok, Stamina yok, kaydet / devam et, Start Floor, Head Start, Auto Floor Start), Element Affinity (`_run_affinity`: element çarpanı, Fusion'da iki elementin çarpımı, Element Kalkanı), Overrun ve Rebirth ölçeği (`_run_overrun`), Resolve (`_run_resolve`), oyuncunun elleri (`_run_hands`: yetenek açılışı / etki / bekleme, yüklü saldırının kesilmesi ve büyümesi, sandık, otomasyon molası), ordu (birim fiyatı, sınırsız ordu, Evolve, pasifler, otomasyon kapısı), arka sıra kuralı, Focus/Spread payları, Boss kiti (hasar bütçesi F10/30/90 ±%5, Phase 2, Regen + Mark, Armor Stance, çağrılar, mermi düşürme), **test 8** (`_run_cards`: aynı tohumla 10 000 teklif, ilk yuvanın nadirlik frekansı ağırlığın ±%1'i, kopya ve uygunsuz kart yok; sınıf kilidi, Card Luck, Auto-Pick kuralı, teklifin korunması, Double Card, Reroll, Auto-Pick anahtarı), kart mekanikleri (`_run_card_fx`), kayıt (`_run_save`: tam hassasiyetle profil gidiş-dönüşü, `.bak`'a düşüş, göç, şablon, ipucu), **test 9** (`_run_resume`: açık teklifle çıkış → aynı teklif, reroll, hak ve `card_rng`; kat ortasında çıkış → kat baştan, MonCoin snapshot'a döner, NC yalnızca aşım kadar; tekrar oynanan kart katı ikinci hak vermez) ayarlar (`_run_settings`: varsayılan tuşlar, yeniden atama ve çakışan tuşun kaldırılması, Esc/değiştirici reddi, varsayılana dönüş, bilimsel biçim, ayar birleştirme, ara sahne atlama), Act 2 (`_run_power`, `_run_fusion`, `_run_rebirth`), başarımlar (`_run_achievements`: 31 koşulun geçerliliği ve `ACH_` adları, tek seferlik açılma ve bildirim, canlı run sayaçları, kayıt, Steam'siz `SteamBridge`), performans (`_run_perf`: F420'de 100+ düşman, tam Endless ordusu; savaş adımı < 4 ms, ölçülen ~0.7 ms), **test 6** (`_run_endless`: F190 kapısı → R10 → F200 Relic/Crown → F210–F250 ilk ilerleme +5 RC, kayıttan sonra F250 +0, F210 tekrarı +0, F260 +1; Ascension yükü ve bandı, Boss Pass yükü, düşman kaydırması, esneyen Upgrade/Armor/Regen tavanları, F999 Eternity, Endless kayıt alanları, test profilleri) ve **test 7**: `test_vectors.json` → `combat` (F30/F60/F100 sabit ordu). `Army.expected` = `sim.compute_power` (1e-9); `floors` (`tools/export_json.py` `SCEN_FLOORS` = 4) tam kat × `SCENARIO_SEEDS` (8) tohum; katlardan önce 2 sn yeniden dolma (`SCENARIO_RELOAD_S`; sim'de `SCEN_RELOAD_S`, yetenek sayaçlarını iki tarafta da doldurur). Ortalama süre sim'in ±%15'i, hasar `dmg_tolerance` (`SCEN_DMG_TOL`: %30, F100 %70) içinde olmalı. Her senaryo `RunManager._reset_run_side()` ile temiz başlar (önceki test takımlarından bağımsız). Senaryo orduları `tools/export_json.py` içindeki `COMBAT_SCENARIOS` listesindedir; katlar Kat Öfkesi'ne girmeyecek şekilde seçildi. Run döngüsü testi (`_run_loop`) ana karaktere sabit `LOOP_MOUSE_BONUS` verir: Node'suz ilk run kalabalık akışta F1'i bitiremez, test kat geçişini ve alımları sınar.
- **Senaryo:** GDD §15.6-B'deki testler: ilk run/Root, Stamina, tam sayılar, F10 zafer/yenilgi, Momentum Climb, Node fiyatı, R1 Fusion, R10→Endless RC, savaş modeli sapması (süre ±%15, hasar ±%30), kart frekansı ±%1, kayıt/teklif, akış kuralları, dil.
- **Dil:** `crosscheck.py` `game/` altındaki `.gd`/`.tscn` dosyalarını otomatik tarar.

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
| Seslerin dinlenmesi | Sesler ve müzikler ölçümle seçildi, dinlenmedi (§4.22, GDD §13.3.5). Beğenilmeyen ses `audio_import.py redo <ad>` → `make` → `fetch` → `pick` → `process` ile yenilenir. Fusion ve Act 2'ye özel parça yok (element parçası paylaşılır). |
| Elit zayıf noktası | Boss dışındaki elit canavarlarda zayıf nokta (GDD §18, Denge v4 adım 3 önerisi) yapılmadı. |
| Backline Focus seçimi | Şimdilik `Profile.backline` boşsa açık sınıflar sırayla seçilir; oyuncu seçimi arayüzü (Node ekranı) yapılacak. |
| Kontrol etkilerinin dengesi | Vuruştaki kontrol `cc` olasılığıyla tetiklenir. Sim ise `cc_factor` ile düşman DPS'ini sınıfların `cc` toplamı kadar azaltır. Godot'ta Root ve Soak (temel form) vuruşu durdurmaz, yalnızca yürümeyi yavaşlatır ya da durdurur; bu yüzden sim kontrolü fazla sayar (F100 senaryosunda `cc_factor` 0.8). GDD §15.6-B'ye göre düzeltme sınıfların `cc` değerleriyle yapılır; playtest sonrası. |
| Dünya ölçeği (sanat) | Varsayılan ×1.40625 tam sayı değil. Sprite'lar `RENDER_SCALE` ile yumuşak küçültülür; harita pikselleri 1280×720'de ×2.8125 çıkar (tam sayı değil). Pencere büyüdükçe fark azalır; gerekirse `Visuals.WORLD_SCALE` / `MAP_SCALE` yeniden değerlendirilir (§4.10, GDD §18). |
| Sprite animasyonları | Ana karakter (§4.14), 18 Majimon formu, LunaMon ve Act 1'in 50 canavarı (§4.15) animasyonludur. Fusion Majimon ve Act 2 canavarları tek karedir (Character'ları üretilmedi). Normal canavarların durma klibi yoktur (vuruş arası duran poz). Boss yetenek klibi her yetenekte aynıdır. Ölüm kliplerinin ilk üç karesi oyuna girmez (§18.2). Get Up klibi şimdilik yalnızca ölümden sonraki Revive'da oynar; Second Wind için ayrı bir geri bildirim yok. |
| 256 px'i aşan sprite'lar | 9 sprite (ör. `base_life`, `base_light`, `evo_earth`, `fusion_air_light`, `enemy_dread_megalodon`) PixelLab nesne sınırını aşar; PixelLab'te Creator galerisindedir, oyunda sorunsuz çizilir. Animasyon için 256 px'e sığan sürümleri gerekir. |
| Mouse alan vuruşu ↔ sim | Sim alanı "alan başına ek hedef eşdeğeri" (`sim_mouse_aoe_per_area`) ile, oyun gerçek çemberle hesaplar. Şeritler ayrıldığı için oyun artık sim'e daha yakın; kart / Node alan bonuslarıyla gerçek ek hedef sayısı ölçülüp `CombatSim.AREA_BODY` ya da sim katsayısı ayarlanabilir. |
| İmleç ve yüksek DPI | İmleç pencere yüksekliğine göre tam sayı katla büyür (720 px başına ×1). macOS Retina ve 1080p'de boyutu elle denenmedi. |
| Alt ön plan şeridi ve HUD | Şerit ordunun altında başlar ve büyük kısmı alt HUD panelinin arkasında kalır (§4.10). HUD yerleşimi ya da şeridin yeri sanat cilasında ele alınacak. |
| Atmosfer partikülleri | Harita yapısının dördüncü adımı (yaprak, köz, yağmur, yıldız tozu); henüz yok (GDD §13.1). |
| Kart yerleşim dosyası ve dışa aktarma | `game/art/cards/layout.json` kaynak olmayan dosyadır; `export_presets.cfg` eklenince `*.json` süzgecine girmelidir (yoksa `card_picker.gd` sabit oranlara düşer). |
| İngilizce metin redaksiyonu | Anlam ve anahtarlar değişmeden anadil düzeyinde son okuma |
| Playtest telemetrisi | GDD §15.6-C; senaryo testi 10 (ilk run ~20 sn, run'ların %90'ında ≥ 1 Node, tırmanış ≤ 5 dk) |
| Denge v3 onayı | Kullanıcı 8 Aralık 2026'da "run sayısı şimdilik böyle kalsın" dedi (GDD §18.2). Daha az run istenirse `tools/calibrate.py` `COST_FRACTION` ve Stamina Node değerleri. |
| Savaş modeli sapması (10 Aralık 2026 (7)) | Kalabalık akışta (gruplar) ana karakterin aldığı hasar savaşın ince ayrıntılarına duyarlı. İki fark düzeltildi. (1) Godot'ta şerit sırası ve Sürü aralığı `stop`'u değiştiriyordu; sonra gelen gövdeler en son hedefleniyordu. Artık yalnızca görüntü (`back`). (2) Sim, Majimon yeteneklerini sürekli DPS sayıyordu; yetenekler ordunun hasarının ~%60'ı. Artık `tools/sim.py::fight` onları Godot'taki sayaçla patlama olarak atıyor (`RunState.skill_t`, `skill_idle`). Test 7 (4 kat × 8 tohum): süre −%3…−%10; hasar F30 −%6, F60 +%7, F100 +%57. **Açık:** F100'deki fark (büyük Evolved ordusu, 10 şerit) tek bir mekaniğe bağlanamadı. Saniye saniye ordu hasarı iki tarafta aynı, ama ikinci grup Godot'ta ana karaktere daha çok ulaşıyor. Gerçek motorda bot oyunuyla (`--only=playtest`) Act 1 sonunun süresi ölçülmeli. |
| Mekanik kartların sim sapması | Oyun gerçek mekaniği, sim `sim_value` yaklaşımını kullanır (GDD §9.4); prototipte kart başına ölçülüp `sim_value` güncellenecek. |
| Fusion Reserve (kumbara) | Gelir payı modeli uygulama kararıdır (GDD §18.2); sim Reserve'ü modellemiyor (sim oyuncusu %0 kullanır). |
| Ses | Ses kanalları ve ses düzeyleri hazır; müzik ve efekt dosyaları yok (adım 9 / sanat). |
| GodotSteam ve App ID | `addons/godotsteam` (GDExtension) projeye eklenmedi: üçüncü taraf ikili dosyadır, kullanıcı ekler (GDD §20). Steamworks App ID gelince `steam_appid.txt` (geliştirme) ya da Steam istemcisiyle başlatma; o zamana kadar `SteamBridge` kapalı çalışır. Steamworks'te 31 başarım `ACH_<ID>` adlarıyla tanımlanmalıdır. |
| Steam Cloud | Kayıtlar `user://save_<slot>.json/.bak/.tmp` + `meta`. `application/config/use_custom_user_dir` açık: `user://` = `%APPDATA%/Majimon` (macOS `~/Library/Application Support/Majimon`, Linux `~/.local/share/Majimon`). Steamworks Auto-Cloud kuralı bu klasöre göre yazılacak (kullanıcı işi). |
| Dışa aktarma | `export_presets.cfg` yok (Windows / Linux / Steam Deck); Godot dışa aktarma şablonları kurulunca eklenir. 16:10 (1280×800) şu an `aspect = keep` ile kenar boşluklu çalışır. |

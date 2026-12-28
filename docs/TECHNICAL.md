# Majimon — Teknik Dokümantasyon

> Projenin teknik başvuru belgesidir. Elle yazılır ve her değişiklikte güncellenir (§10).
> **Ne yazar:** mimari, veri akışı, sözleşmeler, kurallar ve "hangi iş hangi kodda" dizini (§7).
> **Ne yazmaz:** oyun tasarımı (→ GDD v2.0) ve satır numaraları (hiçbir belgede yazılmaz; yer `grep` ile bulunur). Uzun ayrıntılar `docs/archive/TECHNICAL_details.md`'dedir (aynı bölüm numaraları).
> Bu belgedeki `` `dosya::sembol` `` referansları `tools/build_map.py` tarafından doğrulanır; kırık referans hata verir.

İçindekiler: 0. Hızlı bakış · 1. Depo düzeni · 2. Tek kaynak ve üretim hattı · 3. tools/ modülleri · 4. Godot mimarisi ·
5. Formül referansı · 6. Veri sözleşmeleri · 7. Eylem dizini · 8. Kodlama kuralları · 9. Test ve doğrulama ·
10. Belge bakımı · 11. Açık işler

---

## 0. Hızlı bakış

**Oyun:** Majimon. 2D pixel-art, top-down, elemental-fusion roguelite incremental. 200 kat hikâye, F201–F999 arası Endless.
**Motor:** Godot 4.8 ve GDScript (statik tipli). Hedef platform Steam (Windows, Linux, Steam Deck).
**Dil:** oyuncunun gördüğü her metin **yalnızca İngilizce**dir. Tasarım belgeleri ve bu belge Türkçedir.

| Katman | Durum | Nerede |
|---|---|---|
| Tasarım: GDD v2.0 ve Balance v2.0 | Tamamlandı. Denge donduruldu (simülasyonla doğrulandı). | `GDD & Balance/` |
| Oyun verisi (şema 2.0) | Tamamlandı. 14 JSON, `strings.csv` (840 anahtar), 804 test vektörü | `godot_data/` |
| Üretim ve denetim araçları | Tamamlandı. `crosscheck.py` tüm kontrollerden geçiyor. | `tools/` |
| Kod haritası, teknik belge, değişiklik günlüğü | Kuruldu | `docs/`, `CLAUDE.md` |
| **Godot projesi** | Kuruldu (Godot 4.8; 17 Aralık 2026'da 4.7'den geçildi). Kodlama sırası §4.9'da. | `game/` |

**Nereden başlanır:**

| Soru | Bak |
|---|---|
| X işi hangi dosyada, hangi fonksiyonda? | `docs/CODE_MAP.md` §1 (eylem dizini) ve §3–§4 (sembol tabloları) |
| Bir GDD bölümü nerede? | `grep -n "^## 3\." "GDD & Balance/Majimon_GDD_v2.0.md"` (başlık listesi `docs/CODE_MAP.md` §5) |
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
│   ├── CODE_MAP.md            Dosya → sembol haritası (OTOMATİK, satır numarasız)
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
└── game/                      Godot projesi (= res://), Godot 4.8 (§4.1)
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

**Git'e girmeyen üretilmiş dosyalar** (`.gitignore`, update-v0.06.1): `tools/sim_results.json`, `tools/gdd_blocks.json`, `godot_data/`, `game/tests/test_vectors.json`. Temiz bir klonda önce tam hat (§2.2) çalıştırılır. `game/data/` ve `game/i18n/` oyun klondan çalışsın diye, GDD md/docx ve Excel de okunan belgeler olduğu için depoda kalır.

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

Semboller için `docs/CODE_MAP.md` §3'e bakın. Burada görev, girdi/çıktı ve önemli kurallar yer alır.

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
| `tester_mcp.py` | Tester MCP sunucusu (§4.26): oyunu `TestBridge` üzerinden Claude'a `game_*` araçları olarak sunar | stdio (MCP) ↔ oyun (`127.0.0.1`) → `.tester/` | Yalnızca standart kütüphane; kayıt `.mcp.json`; oyuncunun kaydına dokunmaz |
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
├── autoload/        event_bus.gd · game_data.gd · rng.gd · profile.gd · stat_system.gd · save_manager.gd · run_manager.gd · steam_bridge.gd · audio.gd (§4.22) · telemetry.gd (§4.23) · test_clicker.gd (§4.24) · test_bridge.gd (§4.26)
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
| 12 | `TestBridge` | `autoload/test_bridge.gd` | YALNIZCA TEST: dış tester köprüsü (§4.26); `--test-bridge=<port>` + `--save-dir=` ile açılır, saati tutar, oyunu veri olarak okur; yalnızca debug sürümünde | — |

**Statik sınıflar (autoload DEĞİL):** `Formulas` (`scripts/systems/formulas.gd`) ve `NumberFormat` (`scripts/systems/number_format.gd`).
Dosyada `class_name` vardır ve yalnızca `static func` bulunur; çağrı `Formulas.hp(F)` biçimindedir.
**Bir script'e hem autoload hem aynı adlı `class_name` verme.** Godot 4 bunu "hides an autoload singleton" hatasıyla reddeder.

### 4.3. Savaş döngüsü (sabit 60 Hz)

- Mantık `_physics_process` içinde çalışır (Physics Ticks = 60). Görsel ara değerleme `_process` içindedir.
- Hızlandırma (×2/×4) yalnızca kare başına adım sayısını artırır; `dt` sabit kalır.
- Adım sırası sabittir (GDD §15.4, 11 adım): doğuş → hareket → hedef sıralaması → Mouse → Majimon → durum etkileri → ölümler/coin → öfke → düşman saldırıları → can → dalga sonu (harcama algoritması).
- Simülatör aynı modeli DPS akışı olarak 0.1 sn adımla hesaplar (`sim.fight`). Godot vuruşları ayrık olay olarak uygular. Ortalama dalga süresi farkı ±%15'i, alınan hasar farkı ±%30'u aşmamalıdır (senaryo testi 7; 8 tohum, Majimon yeniden doldurma süresi 2 sn sabit, test oyuncusunun Mouse'u sim gibi önce Arka Sıra'yı hedefler: `game/autoload/run_manager.gd::_sim_mouse_target`).
- **Tam Sayı Kuralı (GDD §3.9):** `game/scripts/combat/combat_sim.gd::whole` her vuruşu ve düşümü `Formulas.roll_int` + `RNG.combat_rng` ile tam sayıya çevirir (10⁶ ve üstü dokunulmaz). DoT `game/scripts/combat/combat_sim.gd::_dot_damage` ile, iyileşme `game/autoload/run_manager.gd::_heal` ile birikimli uygulanır. Düşman canı `Formulas.enemy_hp`, Max HP `Formulas.hero_max_hp`, fiyatlar `Formulas.round_coin`.
- **Ordu (adım 4, `scripts/combat/army.gd`):** sahnedeki her form (temel / Evolved) tek bir atıcıdır. Vuruş başı hasar = birim eşdeğeri (`Formulas.class_units`, MajiMon Power seviyesinden; Round 47 A) × `dmg` × CM × ORT (Evolved: `Formulas.evolved_units(L)` = `class_units` × `evolve_power_mult` × `evolve_row_mult`, × Star Resonance; Fusion: `Formulas.fusion_units(fp seviyesi)` × üç parçanın o anki Evolved birim eşdeğeri; Round 56 E), hız `rate × sınıf hızı × speed_all`. `form_list` bu kayıtları kurar; `expected` aynı kayıtlardan `sim.compute_power`'ın aynısını hesaplar (Blitz Overrun ve test 7 bunu kullanır, 1e-9).
  - Sim'de yetenek patlaması (10 Aralık 2026 (7)): `tools/sim.py::compute_power` her formun yeteneğini `skills` listesine yazar (form anahtarı, `skill_cd × (1 − haste)`, hedef başına ortalama DPS, `skill_targets`). Toplam `maj_st` / `maj_aoe` değişmez, `Army.expected` eşliği korunur. `tools/sim.py::fight` temel saldırıyı (toplam − yetenek payı) sürekli uygular. Yetenekleri Godot'taki `skill_t` sayacıyla atar: savaşta işler, dolunca ilk n hedefe birden vurur, öldürmeyi aşan pay `SPILL_MAX` kez sıradakine geçer, sonra sıfırlanır. Sayaçlar `RunState.skill_t`'de run boyunca kalır; kat geçişi ve Overrun süresi `RunState.skill_idle` ile onları doldurur (en çok bekleme kadar). `tools/sim.py::with_hands` Rally ve sersemleme çarpanını yeteneklere de uygular.
  - Saldırı: birincil hedef = en yakın (`game/scripts/combat/combat_sim.gd::active`: mesafe, eşitlikte akış sırası `seq`; sim'in kararlı sıralamasıyla aynı, 10 Aralık 2026 (7)); ek hedefler birincile en yakın olanlar (`sec` payı; `game/scripts/combat/army.gd::_nearest` her konumu bir kez hesaplayıp en yakın k düşmanı doğrusal tarar: 181 düşmanda savaş adımı 4.1 → 1.8 ms), skill `skill_cd × (1 − haste)` arayla `skill_targets` hedefe tam hasar. Kritik `combat_rng` ile. Ön sıra (Ön/Tank/Sürü) ayaktayken Arka Sıra'ya vurulmaz; Backline Focus sınıfları (`Profile.backline_classes`, şimdilik oyuncu seçmediyse sınıf sırasıyla dolar) önce arka sırayı hedefler. Aynı adımda ölen düşmana atış yapılmaz.
  - Element etkileri (GDD §3.8, süreler `params`): Burn ve Poison `dots` sözlüğünde (form başına `[sn başı hasar, yük, süre]`), Mark/Shred süreli, Execute `CombatSim.execute`. **Vuruştaki kontrol** (Knockback, Soak, Root) formun `cc` değeri olasılığıyla tetiklenir: `cc` etkinin büyüklüğüdür (GDD §4.1) ve sim'in `cc_factor` yaklaşımıyla örtüşür. Skill etkileri: Earth stun (`earth_skill_stun_s`), Air çekme (`pull_radius_px`), Life Hero'yu iyileştirir (`life_skill_heal`). Boss'ta Stagger kuralı (`CombatSim.control`).
  - **Artan hasar (overkill, GDD §3.7; 10 Aralık 2026 (5)):** `game/scripts/combat/army.gd::_spill` öldüren vuruşun (normal, ek hedef ya da skill) artan payını aynı havuzun sıradaki canlı düşmanına aktarır (`SPILL_MAX` kez, durum etkisi yok); havuzda canlı yoksa pay `Army.carry`'ye yazılır ve ordunun bir sonraki birincil vuruşuna eklenir, sahne boşalınca silinir. Neden: dalgasız akışta sahnede çoğu an tek Ön Sıra canavarı vardır; ayrık vuruşlar sim'in sürekli akışına göre hasarın ~%25'ini boşa harcıyordu (test 7'de kat süresi +%19–21; kural ile −%4…0).
  - Düşman saldırısı: sayaç rastgele fazda başlar (`combat_rng`; ortalamada sim'in sürekli hasarına eşit). Düşman durma mesafesine ilk vardığında "engaged" olur; geri itilse de hazırlığı sürer ve menzile dönünce vurur.
  - **Focus / Spread** (GDD §3.1, §4.2): `volley` formu (x`stack_tier_volley`+ ya da Evolved) normal saldırısını `volley_bolts` parçaya böler. `Army.volley_shares` payları üretir: Focus = tümü birincile; Spread = parçalar sırayla havuzun en yakın düşmanlarına (tek düşmanda hepsi ona). Toplam hasar aynı, kontrol şansı `cc × pay`. Seçim `Profile.focus` (sınıf → bool, varsayılan `volley_focus_default`), sınıf kartındaki anahtar `game/scenes/ui/right_panel.gd::_refresh_mode`. Test 7 varsayılan Focus ile çalışır (Spread'de F30 hasar sapması +%15'e çıkıyor).
  - **Sınıf başına tek MajiMon** (GDD §4.2–4.3, karar 17 Aralık 2026, Round 47 A+B): birim alımı yoktur. `game/autoload/run_manager.gd::start_army` her run'a açık her sınıftan bir temel MajiMon koyar (Evolved Start Node'u: Evolved; Veteran Squad: Power seviyeleri). `RunState.base[c]` 1/0, `evolved[c]` 1/0, `evo_base[c]` Evolve anındaki seviye (yalnızca satır yazısı); **Evolve tek alımdır (Round 56 E):** `game/scripts/systems/spending.gd::evolve` MonCoin'le (`Spending.evolve_price` → `Formulas.evolve_cost`) temel formu Evolved'e çevirir, satır aynı seviyeden sürer (`game/scripts/systems/spending.gd::line_cap`: Upgrade Cap + `evolve_cap_bonus`; Twin Evolution `twin_evolution_levels` bedava seviye). Fusion parçaları harcamaz (`FusionTable.fuse`). xN sayacı birim eşdeğeridir (görsel eşikler `stack_tier_*`). `export_json.COMBAT_SCENARIOS`'taki eski birim sayıları yalnızca sahnede olan sınıfları söyler.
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
- **Fusion (adım 7, GDD §4.5):** `RunState.fusions = {fid: 1}` (run'da alınmış tarifler; Round 56 E: tarif başına tek alım, yıldız yok); `FusionTable.fuse` fiyatı (`FusionTable.fee` → `Formulas.fusion_cost`, run'ın başlangıç katından) öder, parçalar Evolved kalır; her tarifin tavansız **Fusion Power** satırı `fp:<fid>` `RunState.upg`'dedir (`Spending.fusion_lines`, fiyat `Formulas.fusion_power_cost`, çarpan `Formulas.fusion_units`). Fusion formları `Army.form_list` içinde sınıf formlarından sonra gelir (`fusion: true`, `elems: [a, b]`); vuruş her element için ayrı `_element_hit` çağırır. Form ağırlığı (`RunState.form_weight`): Evolved form = 1, Fusion = `fusion_weight`. **Fusion Reserve:** `RunManager._pay` her MonCoin gelirinin `automation.fusion_reserve` payını `RunState.fusion_bank`'a ekler; `Spending.spendable` = MonCoin − kumbara; tarif önce kumbaradan ödenir. Yeni tarif harcama döngüsünde Evolve gibi `evolve_spend_weight` ile tartılan bir adaydır (`Spending._buy_loop`; "Fusion en son" kuralının yerine): **Auto-Fusion Favorite** yalnızca favori tarifleri, sim (`auto_spend(run, true)`) tüm tarifleri alır.

- **Prolog (GDD §6.2):** ayrı durum yoktur. `Profile.prologue_done` yanlışken `game/scenes/main.gd::revive` önce ara sahneyi oynatır, sonra sıradan bir run başlatır. `RunManager._end` ilk run'da NodeCoin'i Root fiyatına tamamlar.
- **Stamina (GDD §2.6):** `RunState.stamina` / `max_stamina` (kayıtta). `game/autoload/run_manager.gd::_stamina_tick` her savaş adımının başında çalışır; `game/autoload/run_manager.gd::stamina_draining` FIGHT, BOSS ve FLOOR_TRANSITION'da doğrudur (PREP ve OVERRUN'da yanlış; Boss 12 Aralık 2026 (3)'ten beri tüketir). Tüketim `game/autoload/run_manager.gd::stamina_drain_per_s`. 0'da run `&"exhausted"` ile biter. Kat kesimi, Boss kesimi ve Boss Pass Stamina'yı doldurmaz (12 Aralık 2026 (3), Round 47 D: kat iadesi kalktı); `game/autoload/run_manager.gd::refresh_max_stamina` stat değişince: run içinde yalnızca Max büyür, çubuk artmaz (Round 52; `leave_prep` run'ı dolu başlatır). `EventBus.stamina_changed` HUD'u besler. Testlerde `RunManager.stamina_free` tüketimi kapatır. **Basamak:** Max Stamina çarpanı Rebirth sayısına değil Rekor Boss'a bağlıdır (`Formulas.stamina_steps(Profile.record_boss())`); `game/autoload/run_manager.gd::_on_boss_killed` yeni Rekor Boss'ta `refresh_max_stamina(false)` çağırır: yalnızca Max büyür. **Sert Upgrade tavanı (GDD §5.2, Round 47 F):** `Spending.level_cap` her satırı (Skill Mastery dahil) durdurur: `Spending.at_cap`, `Spending.amount` tavanı aşmaz, `Spending.buy_upgrade` reddeder, otomatik alım geçer; fiyat tavandan bağımsız (`Formulas.upgrade_cost(base, L, growth)`). Sağ panel `Lv n/cap` yazar, tavanda altın ayrıntı + MAX düğmesi + Upgrade Cap ipucu (`game/scenes/ui/right_panel.gd::_refresh_rows`). Özet ekranı bitiş nedenine göre Node önerir (`game/scenes/ui/summary.gd::_ready`).
- Momentum Climb (GDD §2.4; başlangıç katı ve Revive durağı 10 Aralık 2026 (3); bitirilmiş bölge kuralı ve başlangıç parası 10 Aralık 2026 (4)): `game/autoload/run_manager.gd::start_run` (`start` = `Profile.start_floor`; 0 = en yüksek) katı `game/autoload/run_manager.gd::max_start_floor` ile sınırlar: Head Start yoksa 1, varsa `Formulas.top_start_floor(Profile.cycle_cleared)` (F1 ile `max_floor − 1` arası). `Profile.cycle_cleared` bu döngüde bir run'ın **oynayarak** geçtiği en yüksek Boss katıdır (`_on_boss_killed` ve `_boss_pass` yazar, `Profile.do_rebirth` sıfırlar; Remembered Path'in Boss'ları saymaz; eski kayıtta yoksa `record_boss()`). Sim karşılığı `tools/sim.py::Profile` `cycle_cleared` ve `start_drop` (sim oyuncusu başlangıç katında takılırsa bir bölge aşağıdan başlar). Seçici seçenekleri `game/autoload/run_manager.gd::start_floors` (F1 ve en yüksek başlangıca kadar her bölgenin ilk katı; `game/scenes/ui/node_tree_screen.gd::_fill_start_pick`, Head Start yokken kilitli ipucu `ui.nodes.start_floor_locked`).
  - **Atlanan katlar (oynanmaz):** F1 … S−1 için `game/autoload/run_manager.gd::_skip_floor` coin vermez; Boss katında Ascension yükü ve `bosses_passed`, kart hakkı (`game/autoload/run_manager.gd::_card_right`), `blitz_floors` sayacı. Atlanan aralık `RunManager.blitz_to` (= S−1); `EventBus.blitz_finished(1, S−1, mc, 0)` HUD bildirimini (`ui.climb.blitz_reward`) açar. Başlangıç parası: `Formulas.head_start_moncoin(S, density, head_start + Swift Return)` × `moncoin_pct` × Rebirth çarpanı (`CombatSim.whole`).
  - `PREP` (Revive durağı): `run.moncoin > 0` ya da bekleyen kart varsa `game/autoload/run_manager.gd::_enter_prep` kat anlık görüntüsünü `"prep": true` ile alır (yeniden açılınca `resume` ödemeyi tekrarlamadan durağa döner), `auto_pick_cards` ve `Spending.auto_spend` çalıştırır. Durakta düşman doğmaz, Stamina azalmaz, ordu ve Mouse görsel olarak işler. `game/autoload/run_manager.gd::leave_prep` (HUD Start Floor düğmesi) `_begin_floor`'u çağırır; `game/autoload/run_manager.gd::auto_start_on` (`auto_wave_start` Node'u = Auto Floor Start + `Profile.automation["wave"]`, şeritte "Start") açıksa durak ilk adımda otomatik alımdan sonra biter. `RunManager.force_floor_start` (testler, `--autoplay`) durağı hep atlar; `--prep` bunu ve Auto Floor Start anahtarını kapatır (durak görünür).
  - `OVERRUN`: `game/autoload/run_manager.gd::_try_overrun` her savaşılan katın başında `army_dps() × overrun_s ≥ CombatSim.floor_hp(kat)` ise katın bütün akışını hasarsız doğurur (`add_floor(..., harmless)`); `overrun_floor_s` sonra hepsi ölür (coin öldürmeyle, Cruise'da `coin_scale` ile), Stamina azalmaz, `_floor_done` kat geçişini atlar (`RunManager.overrun`). Kesilmemiş Boss yine savaşılır. `RunManager.no_overrun` (testler) her katı savaştırır.
  - **Kat akışı (`FIGHT`; dalga yok, karar 10 Aralık 2026 (5)):** `game/autoload/run_manager.gd::_start_fight` `CombatSim.add_floor(F, density, …, count = RunManager.floor_count)` ile katın bütün yuvalarını kalabalık akışın saatine göre (`Formulas.slot_spawn_s`: `floor_groups` grup, grup k `k × group_every_s`'de, üyeler `group_spread_s` içinde, Sürü grubun arkasından; karar 10 Aralık 2026 (7)) sıraya koyar; `game/autoload/run_manager.gd::_floor_count` = `Formulas.floor_slots(density)`, Cruise'da `Formulas.trail_count(yuva, trail_thin)` (öldürme coin'i × `trail_coin_scale`, katın toplamı korunur). `RunManager.floor_creatures` (= `CombatSim.floor_members`) ve `game/autoload/run_manager.gd::creatures_left` HUD sayacını (`ui.hud.wave` "Enemies {left}/{total}") besler. Akış bitince (`FIGHT` ya da `OVERRUN` ve sahne boş) `game/autoload/run_manager.gd::_on_floor_fight_cleared` `EventBus.fight_cleared(kat)` yayar, savaşılan katta sandık ve tüccarı çalıştırır, sonra Boss / Boss Pass / kat sonu gelir. Dalga arası bekleme, Continuous Wave ve `WAVE_GAP` durumu kalktı; Kat Öfkesi (`floor_rage_*`) `RunManager.rage_mult` içinde katın süresine bakar.
  - `BOSS_PASS`: bu döngüde kesilmiş Boss savaşılmaz; coin, can %100 ve Endless Ascension yükü verilir (MC/RC verilmez).
- **Resolve (GDD §2.4):** `Profile.resolve` (kayıtta `resolve`). Run başında `RunState.resolve = Profile.resolve` sabitlenir; `game/autoload/stat_system.gd::rebuild` `"resolve"` kaynağını ekler (`dmg_all_pct`, `hero_hp_pct`, `stamina_pct` = `game/scripts/systems/formulas.gd::resolve_bonus`: ilk `resolve_late_from` yük `resolve_per_stack`, sonrakiler `resolve_late_per_stack`). Boss savaşında Stamina 1'in altına inmez (`game/autoload/run_manager.gd::_stamina_tick`, sim `tools/sim.py::resolve_bonus` ile aynı run akışı; MC Round 29). İlk kez kesilen Region Boss `RunState.new_boss`'u işaretler; `RunManager._end` `Formulas.resolve_after_run(yük, new_boss, ölüm ya da yorulma)` yazar; `Profile.do_rebirth` sıfırlar. HUD: kat numarasının yanındaki rozet (`ui.climb.resolve`, ipucu `ui.climb.resolve_tip`).
- **Rebirth ölçeği (GDD §7.1):** `RunManager._reset_run_side` `CombatSim.dmg_mult = Formulas.rebirth_enemy_dmg_mult(Profile.rebirths)` yazar; `add_floor` / `add_boss` / `add_summons` düşman hasarını bununla çarpar. Boss canı `Formulas.boss_hp` içinde `boss_act2_mult` ile büyür.
- `BOSS_REWARD` sırası sabittir: coin → MC (döngüde ilk kesimse) → Endless RC ve Ascension → can %100 → `boss_killed_cycle` (Rekor Boss) (GDD §15.5).
- **Kart hakları (GDD §9.1):** her `card_every_floors` (10) kat temizlenince `RunState.card_floors` listesine kat eklenir (`pending_cards()` = uzunluk); Boss'un kesilmesi ya da geçilmesi fark etmez. Kart seçimi durum makinesinde bir durum **değildir**: `card_picker.gd` katmanı Select Card (ya da `K`) ile açılır ve `RunManager.card_open = true` yapar (savaş adımları durur, arayüz çalışır). Teklif hak ilk gösterildiğinde `RunManager.card_offer` ile üretilir ve `RunState.offer`'da seçime kadar kalır (Later aynı teklifi geri getirir; kayıt adım 6). `pick_card` kartı ekler; Double Card tetiklenirse teklifin kalanı `double_left` ile ikinci seçime açık kalır, yoksa hak düşer. `reroll_cards` Card Reroll hakkını kullanır (Double Card seçiminde kapalı). Tuşlar: 1–4 kart, K/Esc Later. END'de kalan haklar özete `cards_unpicked` olarak yazılır.
  - **Auto-Pick Cards** (Node `auto_pick_cards`, GDD §9.1): Node alınmış ve Realm Auto şeridindeki anahtar açıksa (`Profile.automation["cards"]`) hak geldiği an `RunManager.auto_pick_cards` → `CardOffer.generate()` + `CardOffer.auto_pick()` çalışır: en yüksek nadirlik, eşitlikte en soldaki; Reroll kullanılmaz, Double Card aynı kuralla ikinci kartı alır. `CardPicker` açılmaz, oyun durmaz, Select Card karosu gizlenir, "Auto-picked: {card}" bildirimi 2 sn görünür. Anahtar açılınca bekleyen haklar hemen seçilir. Referans: `tools/sim.py::pick_card_auto`.
  - Sim oyuncusu (`sim.do_run`): Auto-Pick Cards varsa her hak anında ve süresiz seçilir; yoksa bekleyen hakların hepsini hemen (atlanan katların haklarını Revive durağında) seçer; süre `CARD_OPEN_S` + hak başına `CARD_PICK_S`.
- Durumlar `enum State` olarak tanımlanır. Geçişler yalnızca `RunManager._enter(state)` içinden yapılır ve her geçiş bir `EventBus` sinyali yayar.
- **Uygulama (adım 3; 10 Aralık 2026 (5)):** `enum State { IDLE, PREP, FIGHT, BOSS, FLOOR_TRANSITION, END, OVERRUN }` ve ayrı `enum Zone { NEW_GROUND, CRUISE }`. Cruise katı `FIGHT` durumunda `zone == CRUISE` ile oynanır (yuva sayısı `trail_count`, öldürme coin'i × `trail_coin_scale`). Boss Pass anlıktır (`RunManager._boss_pass`; `EventBus.boss_passed`). Overrun kararı `RunManager.army_dps` ile verilir (Mouse + ordu, `Army.expected`; `sim.army_total_dps` ile aynı). Ekran akışı `scenes/main.gd`: ölüm/Retreat → Özet → (Upgrade) Node Tree → Revive; Prolog → ara sahne → Node Tree. Kayıt yok (adım 6); profil bellektedir.

### 4.5. EventBus sinyalleri

`game/autoload/event_bus.gd` (`EventBus`): oyun mantığı UI'ya dokunmaz, UI yalnızca bu sinyalleri dinler. Sinyal tablosu arşivde. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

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
  - Okuma `JSON.new().parse` ile yapılır; bozuk `.json` motor hatası basmaz, `.bak` denenir. `migrate` her sürümü sırayla yükseltir. **Sürüm 2 (Round 56 D, `_to_v2`):** sınıf alım sırası (`class_order` = ağaç sırası, `P.slot_tree_order`), fiyatı değişen Node'lara gerçekten ödenen eski tutar (`node_paid` ← `P.legacy_node_costs`) ve seviye sayısı değişen Node'un yeni seviyesi (`P.legacy_node_levels`: Upgrade Cap II 3 × +50 → 5 × +30); profil yeniden ücretlendirilmez. **Sürüm 3 (Round 56 E, `_to_v3` → `game/scripts/systems/run_state.gd::lift_stars`):** yıldızlı run kaydı tek alımlı modele çevrilir: yıldızı olan sınıf Evolved, yıldızı olan Fusion alınmış sayılır; Evolved satırın ve Fusion Power satırının seviyesi yeni güç eskisinden düşük olmayacak kadar yükseltilir (`P.legacy_evolve_power_mult`, `P.legacy_evolve_star_bonus`).
  - Profil yuvaları: `user://save_{0..2}.json`, son yuva `user://meta.json`, profiller arası veri (görülen kılavuzlar) `user://account.json` (`SaveManager.guides_seen` / `mark_guide`; dosya yoksa yuvaların görülen kılavuzlarından kurulur). Ana Menü → Profile ile yuva seçilir; seçimde önce mevcut yuva yazılır.
  - Kayıt silme (karar 12 Aralık 2026, GDD §14.3): `game/scenes/ui/main_menu.gd::_delete_button` dolu yuvanın yanına çöp kutusu koyar. İlk tıklama `DELETE_ARM_S` (3 sn) kurar, ikinci tıklama `profile_deleted` sinyalini verir. `game/scenes/main.gd::_delete_profile` `game/autoload/save_manager.gd::delete_slot` ile `.json` / `.bak` / `.tmp` dosyalarını siler; etkin yuvada önce `RunManager.suspend`, sonra `load_slot` (yeni profil). Menü `show_menu(notice)` ile seçici açık ve "Profile deleted" yazısıyla döner.
  - Run tohumu `Profile.run_seed()` = `hash([profile_seed, runs])`.

### 4.8. Yerelleştirme (yalnızca İngilizce)

- `res://i18n/strings.csv` (`keys,en`), Project Settings → Localization: yalnızca `strings.en.translation`, `locale/fallback = "en"`. Açılışta `TranslationServer.set_locale("en")`.
- Her `Label`/`Button` metni `tr("anahtar")` ile verilir; değişkenli metinler `tr(key).format({...})` ile doldurulur. `.gd`/`.tscn` içinde oyuncuya görünen sabit metin bulunmaz (geliştirici menüsü hariç).
- Anahtar aileleri: `ui.*`, `story.*`, `node.<id>.*`, `rb.<id>.*`, `card.<id>.*`, `class.<id>.*`, `region.<idx>.*`, `fusion.<a+b>.*`, `boss_ability.<id>.*`, `passive.<el>.text`, `upgrade.<id>.name`, `role.<id>.name`, `element.<id>.name`, `rarity.<id>.name`, `ach.<id>.*`.
- Yeni metin önce `content.py` §11'e eklenir, sonra `export_json.py` çalıştırılır. Anahtar CSV'ye elle eklenmez.

### 4.9. Kodlama sırası (GDD §15.7)

GDD §15.7'deki 9 adımlık kodlama sırası ve her adımın durumu arşivde. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.10. Görseller: sprite varsa sprite, yoksa yer tutucu (GDD §13, §18)

Görsel `res://art/<tür>/<id>.png`'den yüklenir (`Visuals.texture`); dosya yoksa yer tutucu çizilir (renk = element, şekil = rol; `Visuals.draw_shape`). → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.11. UI/UX referans tasarımları

Stil referansı `Majimon UI UX Referans Tasarımları.html` (1280×720, Fredoka + Nunito); tema kodda kurulur: `game/ui/theme/ui_theme.gd` (`UiTheme`). → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.12. Görsel üretim hattı: konsept → PixelLab → oyun (GDD §13, §18)

Tek araç `tools/art_import.py` (konsept → PixelLab → `game/art/`, durum `tools/art_manifest.json`); komutlar CLAUDE.md "Komutlar"da. PixelLab'in görsel araçları kullanılmaz. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.13. Mouse vuruşu, şeritler ve kamera (GDD §2.3, §3.7, §13.1, §18)

Tıklama `game/scenes/realm/world_view.gd::_unhandled_input` → `RunManager.click`; şerit `CombatSim.lanes_for`; kamera yalnızca görüntüdür (`game/scenes/realm/world_view.gd::map_zoom`, `CombatSim.far_stretch`). → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.14. Ana karakter animasyonu, run bitiş yazısı ve Revive esi (GDD §2.5, §13, §18)

Ana karakter sayfaları `game/art/hero/anim/`, klip tablosu `Visuals.HERO_ANIMS`, seçim `HeroAnim` (`game/scripts/systems/hero_anim.gd`); run bitiş yazısı ve Revive esi. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.15. Majimon, LunaMon ve canavar animasyonları (GDD §13, §18.2)

`art_import.py anims` → `game/art/<tür>/anim/<kimlik>_<klip>.png`; tarif `tools/art_anims.json`, klip seçimi `UnitAnim`. Sağa bakan çizilmiş canavar `art_anims.json` `"mirror": true` ile aynalanır (`tools/art_import.py::anim_mirror`). Boss yeteneğinin vuruşu `attack` klibinin darbe karesine denk gelir (Round 47). → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.16. Vuruş ve skill efektleri (GDD §13.2, §18)

18 efekt PixelLab VFX aracıyla (My effects); tarif `tools/art_vfx.json`, sayfalar `game/art/vfx/` (`art_import.py vfx-fetch` / `vfx`). → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.17. DPS metre (GDD §12.2, §18)

Veri `game/scripts/systems/damage_meter.gd` (`DamageMeter`, `RunManager.meter`), ekran `dps_meter.gd`. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.18. Oyuncunun elleri: Boss'un yüklü saldırısı, sandık, otomasyon molası (GDD §3.10, §5.4, §18)

Ana karakterin Q/W/E yetenekleri 17 Aralık 2026'da kalktı (Round 47 C). Boss'un yüklü saldırısı ve sandık `RunManager`'da; sayılar `boss_charge_*`, `boss_stagger_*`, `chest_*`. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.19. Tüccar, Skill Mastery ve yeni Node kuralları (GDD §5.4.1, §6.6, §18)

Tüccar `RunManager._merchant_visit` (mallar `wares.json`), Skill Mastery `sk:<sınıf>` satırı, Node alanları `excludes` / `needs` / `per_class` / `req_rebirth` (`Profile.can_buy_node`). → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.20. Kılavuzlar, Achievements ekranı, fiyat kuralları (GDD §3.7, §4.2, §6.5, §12, §18; 10 Aralık 2026 (2))

Kılavuz `game/scripts/systems/guide.gd` (`Guide.STEPS`) + `guide_layer.gd`; Achievements `game/scenes/ui/achievements_screen.gd`. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.21. Sürü paketleri, sayı birleştirme, Element Kalkanı ve Denge v5 (GDD §2.3, §3.1, §6.6, §18; 10 Aralık 2026 (3))

Paket `CombatSim.add_floor` (`Formulas.horde_size`), üyeler `CombatSim.alive_members`, Element Kalkanı `Formulas.act2_ward`. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.22. Ses ve müzik (`Audio`; GDD §13.3, §18; 10 Aralık 2026 (3))

Tarif `tools/audio.json` + `tools/audio_import.py` → `game/audio/index.json`; çalan `Audio` autoload'u (`game/autoload/audio.gd`). Müzik döngüsü: çözücünün saati aracınkinden geç olabilir (Godot 4.8 LAME boşluksuz başlığını uygulamaz, 26–45 ms); `audio.gd` döngü başını dosya sonuyla aynı kadar kaydırır, en çok `game/autoload/audio.gd::MP3_SHIFT_MAX`. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.23. Denge günlüğü (`Telemetry`; test telemetrisi, 12 Aralık 2026)

`game/autoload/telemetry.gd` yalnızca dinler; CSV'ler `user://telemetry/` + `~/Documents/Majimon_Telemetry/`, F9 yolu gösterir. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.24. Test tıklayıcısı (`TestClicker`; YALNIZCA TEST, 12 Aralık 2026)

`game/autoload/test_clicker.gd`, yalnızca debug sürümünde; F10 aç / kapat, `[` / `]` / F11 hız. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.25. Test raporu kuralları (GDD §2.4, §2.6, §3.5, §4, §5.4.1, §6; karar 12 Aralık 2026 (3))

12 Aralık 2026 (3) test raporu kuralları (Stamina, başlangıç katı, Armor, yetenek alanları, ilk kesim, tüccar, Node fiyatı): kodda nerede oldukları arşivde. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

### 4.26. Tester köprüsü (`TestBridge`; YALNIZCA TEST, 17 Aralık 2026)

`game/autoload/test_bridge.gd`, yalnızca debug sürümünde ve `--test-bridge=<port>` + `--save-dir=<klasör>` ile; `127.0.0.1`'de satır başına bir JSON komutu dinler, oyunu tutar (sahne ağacı duraklar) ve yalnızca `advance` ile ilerletir. Claude bunu `tools/tester_mcp.py` MCP sunucusuyla (`.mcp.json`, araçlar `game_*`) kullanır. Arayüz katmanı ekranın kendisini sınar: düğme / yazı listesi (`game_ui`), oyunun girdi yolundan gerçek tıklama ve tuş (`game_click`, `game_key`), ekran görüntüsü (`game_screenshot`); oyun varsayılan olarak pencereli açılır (kullanıcı izler), `speed` saati hızlandırır. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

## 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri)

Godot `Formulas` sim fonksiyonlarının birebir aynısıdır; vektörler `export_json.py` §3'te sim çağrılarak üretilir, tolerans `abs(a − b) ≤ 1e-9 × max(1, |b|)`. Fonksiyon ↔ sim ↔ vektör tablosu arşivde. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

---

## 6. Veri sözleşmeleri (`godot_data` → `res://`)

Üretici `export_json.py`'dir: doğrulama `tools/export_json.py::§1)`, dosyalar `tools/export_json.py::§2)`. Tüketici `GameData`'dır.
Alan listesi ve anlamları GDD §15.1'dedir; anlık şekil `docs/CODE_MAP.md` §6'dadır.

| Dosya | Godot yeri | `int()` ile çevrilecek alanlar | Not |
|---|---|---|---|
| `params.json` | `res://data/` | JSON'da tam sayı yazılan anahtarlar (tam liste `GameData.INT_PARAMS`): `stack_tier_volley`, `stack_tier_trail`, `volley_bolts`, `volley_focus_default`, `poison_max_stacks`, `visible_army_max`, `fusion_weight`, `evolve_cap_bonus`, `twin_evolution_levels`, `sim_mouse_aoe_max`, `floor_slots`, `density_slots`, `floor_groups`, `group_first`, `map_cap_base`, `map_cap_step`, `map_cap_max`, `map_lanes_min`, `boss_every`, `milestone_every`, `act1_last_floor`, `act2_last_floor`, `endless_last_floor`, `endless_upgrade_cap_per_floor`, `endless_asc_floors`, `endless_asc_band`, `mouse_base_radius_px`, `upgrade_cap_base`, `upgrade_cap_per_rebirth`, `crown_ascension`, `region_advantage_tier`, `card_choices_base`, `rebirth_rc_per_rebirth`, `endless_rc_per_threshold`, `swarm_group_size` | `version` = "2.0", `language` = "en". `hp_base` gibi tam görünen float'lar float kalır. |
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

## 7. Eylem dizini

"Şunu yapmak/değiştirmek istiyorum → hangi kod?" sorusunun cevabıdır. `docs/CODE_MAP.md` §1 bu tablodan otomatik üretilir ve her referansı doğrular.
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
| Başarım bildiriminin yeri (hiçbir düğme, kart ya da yazıyı örtmez; alttan yukarı, ortadan dışa ilk boş yer; sığmazsa açıklamasız kısa kart) | — | `game/scenes/ui/achievement_toast.gd::fit` `game/scenes/ui/achievement_toast.gd::spot` `game/scenes/ui/achievement_toast.gd::taken` | §12 |
| Vuruş ve skill efektleri (üretim, sinyal, çizim) | — | `tools/art_import.py::vfx_fetch` `tools/art_import.py::vfx` `game/scripts/combat/army.gd::_attack` `game/scenes/realm/world_view.gd::_on_hit_fx` `game/scenes/realm/world_view.gd::_fx_busy` `game/scenes/realm/world_view.gd::_tick_fx` `game/scenes/realm/world_view.gd::_draw_fx` `game/scripts/systems/visuals.gd::fx_spec` `game/scripts/systems/visuals.gd::fx_scale` `game/scripts/systems/visuals.gd::draw_fx` | §13.2 |
| Ordunun sahnedeki dizilişi (sınıf başına tek gövde, sabit yuva) | — | `game/scenes/realm/world_view.gd::_sync_army` `game/scenes/realm/world_view.gd::_draw_army` `game/scenes/realm/world_view.gd::_slot_pos` `game/scenes/realm/world_view.gd::_on_shot` | §13.2 |
| DPS metre (kim ne kadar hasar veriyor) | — | `game/scripts/systems/damage_meter.gd::add` `game/scripts/systems/damage_meter.gd::rows` `game/scripts/combat/combat_sim.gd::hit` `game/scripts/combat/combat_sim.gd::_dot_damage` `game/scenes/ui/dps_meter.gd::toggle` `game/scenes/ui/dps_meter.gd::_draw` | §12.2 |
| Node karosu durumları (alınabilir / coin yetmiyor / fullenmiş / kilitli / seçili) | — | `game/scenes/ui/node_tree_screen.gd::look` `game/scenes/ui/node_tree_screen.gd::_refresh` `game/scenes/ui/node_tree_screen.gd::_make_tile` `game/scenes/ui/node_tree_screen.gd::_draw_level_bar` `game/scenes/ui/node_tree_screen.gd::_legend` `game/scenes/ui/node_tree_screen.gd::_build_links_layer` `game/scenes/ui/node_tree_screen.gd::_draw_links` `game/scenes/ui/node_tree_screen.gd::_whole_tree_zoom` | §12.2 |
| Atmosfer partikülü, yer gölgesi | — | `game/scripts/systems/atmosphere.gd::set_region` `game/scripts/systems/atmosphere.gd::tick` `game/scripts/systems/atmosphere.gd::draw` `game/scripts/systems/visuals.gd::draw_shadow` `game/scenes/realm/world_view.gd::_draw_shadows` `tools/art_import.py::fx` | §13.1 |
| Majimon / LunaMon / canavar animasyonu (sayfa, klip seçimi, çizim, ölüm) | — | `tools/art_import.py::unit_anims` `game/scripts/systems/unit_anim.gd::tick` `game/scripts/systems/unit_anim.gd::play` `game/scripts/systems/unit_anim.gd::enemy_pose` `game/scripts/systems/visuals.gd::unit_sheet` `game/scripts/systems/visuals.gd::draw_unit` `game/scripts/systems/visuals.gd::drop_unit_sheets` `game/scenes/realm/world_view.gd::_tick_units` `game/scenes/realm/world_view.gd::_on_enemy_fell` `game/scenes/realm/world_view.gd::_on_shot` | §13 |
| Majimon yeteneğinin uçuşu ve canavar vuruş efekti (MC Round 27) | `skill_cast_s` | `game/scripts/combat/army.gd::_land_skills` `game/scripts/combat/army.gd::_resolve_skill` `game/scenes/realm/world_view.gd::_on_skill_cast` `game/scenes/realm/world_view.gd::_draw_casts` `game/scenes/realm/world_view.gd::_on_enemy_struck` `game/scenes/realm/world_view.gd::_draw_strikes` `tools/art_import.py::walk_reverse` `tools/art_import.py::scrub_effects` | §13.2 |
| Ana karakterin aldığı vuruşun görünmesi (Round 56 A: Arka Sıra atışı varınca vurur, "-N", dalga / ışın) | `CombatSim.SHOT_S`, `BossAI.WAVE_S` | `game/scripts/combat/combat_sim.gd::enemy_attacks` `game/scripts/combat/combat_sim.gd::_land_shots` `game/scripts/combat/boss_ai.gd::_hit` `game/autoload/run_manager.gd::_hero_tick` `game/scenes/realm/world_view.gd::_on_hero_hit` `game/scenes/realm/world_view.gd::_on_enemy_struck` `game/scenes/realm/world_view.gd::_draw_boss_kit` `game/scripts/systems/hero_anim.gd::hurt` | §3.4, §13.2 |
| Boss'un sakin açılışı ve Öfke'ye girişi (Round 56 B) | `boss_calm_s`, `boss_calm_from_region`, `boss_calm_step_s`, `boss_calm_min_s`, `boss_charge_first_s` | `tools/sim.py::boss_calm_s` `tools/sim.py::boss_hands` `game/scripts/systems/formulas.gd::boss_calm_s` `game/scripts/combat/boss_ai.gd::tick` `game/autoload/run_manager.gd::_charge_tick` `game/autoload/run_manager.gd::boss_enraged` `game/scenes/realm/world_view.gd::_on_boss_rage` | §3.4 |
| Normal katların tehdidi (Round 56 C: tehdit rampası, geç Act 1 Stamina çarpanı, Act 1 Boss can çarpanı, Overrun yalnızca Rekor Boss'a kadar) | `threat_*`, `stamina_late_*`, `boss_hp_act1`, `start_ramp_cut`, `start_ramp_drain_cut`, `ENEMY_ROLES.back.dmg` | `tools/sim.py::threat` `tools/sim.py::stamina_late_mult` `tools/sim.py::boss_hp_region` `game/scripts/systems/formulas.gd::threat` `game/scripts/systems/formulas.gd::stamina_late_mult` `game/scripts/systems/formulas.gd::boss_hp_region` `game/scripts/combat/combat_sim.gd::add_floor` `game/autoload/run_manager.gd::_try_overrun` | §2.3, §2.4, §2.6, §3.4 |
| Alım sırasına göre Node fiyatı (Round 56 D: Unlock NodeCoin ücreti, Passive / Affinity / Evolved Start yuva fiyatı, ödenenin iadesi, eski kayıt) | `tools/content.py::apply_slots` `tools/content.py::node_slot` `tools/sim.py::class_slot` `tools/sim.py::node_slot_cost` `tools/sim.py::node_level_cost` `tools/sim.py::node_nc_fee` `tools/sim.py::buy_mc_nodes` | `game/scripts/systems/formulas.gd::class_slot` `game/scripts/systems/formulas.gd::node_slot_cost` `game/autoload/profile.gd::node_level_cost` `game/autoload/profile.gd::node_next_fee` `game/autoload/profile.gd::node_refund` `game/autoload/profile.gd::respec` `game/autoload/profile.gd::fill_template` `game/autoload/save_manager.gd::_to_v2` `game/scenes/ui/node_tree_screen.gd::link_points` `game/scenes/ui/node_tree_screen.gd::_cost_text` | §6.1, §6.4 |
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
| Boss'un yüklü saldırısı ve zayıf nokta | `tools/sim.py::with_hands` | `game/autoload/run_manager.gd::_charge_tick` `game/autoload/run_manager.gd::_break_charge` `game/scenes/realm/world_view.gd::_draw_hands` | §3.10 |
| Tüccar (Merchant) ve malları | `tools/content.py::WARES` `tools/sim.py::shop_floor` `tools/sim.py::ware_price` | `game/autoload/run_manager.gd::_merchant_visit` `game/autoload/run_manager.gd::_open_offer` `game/scripts/systems/spending.gd::buy_ware` `game/scenes/ui/shop_picker.gd` `game/scenes/ui/hud.gd::_build_shop_button` | §5.4.1 |
| Skill Mastery satırı | `tools/sim.py::skill_mastery_mult` `tools/sim.py::upgrade_cost` | `game/scripts/systems/spending.gd::level_cap` `game/scripts/systems/spending.gd::growth` `game/scripts/combat/army.gd::form_list` | §5.4.1 |
| Node kuralları: dışlama, sınıf bağı, sınıf sayısı, Rebirth mührü | `tools/content.py::N` `tools/sim.py::node_available` `tools/sim.py::node_parent_ok` `tools/sim.py::build_stats` | `game/autoload/profile.gd::node_parent_ok` `game/scenes/ui/node_tree_screen.gd::_parent_text` `game/autoload/profile.gd::node_barred_by` `game/autoload/profile.gd::can_buy_node` `game/autoload/stat_system.gd::rebuild` `game/scenes/ui/node_tree_screen.gd::_block_text` | §6.6 |
| Node fiyat eğrisini ileri katlarda germek | `tools/content.py::node_cost_log10` (`node_cost_stretch`) | (fiyat `nodes.json` `costs` içinde gelir) | §6.5 |
| Node simgesi seç / değiştir, yeni simge ekle | `tools/content.py::node_icon` `tools/art_import.py::icons` (`tools/art_icons.json`) | `game/scripts/systems/visuals.gd::icon` `game/ui/ui_icon.gd::_draw_art` | §13.1 |
| Sandık animasyonu (düşüş, bekleme, açılış, coin saçılması) | — | `game/scenes/realm/world_view.gd::_draw_chest` `game/scenes/realm/world_view.gd::_draw_chest_open` `game/scenes/realm/world_view.gd::_on_chest_opened` | §3.10 |
| Sınıfa göre Power fiyatı (`price` × `price_step`) | `tools/sim.py::class_power_cost` `tools/content.py::CLASSES` | `game/scripts/systems/spending.gd::base_cost` | §4.2 |
| Node seviye merdiveni, basamak fiyatı (üst basamak alt basamağın son iki seviyesi arasında), seviye sayısı | `tools/content.py::apply_ladders` `tools/content.py::ladder_ratio` `tools/content.py::chain_parent` `tools/content.py::apply_relevel` | — | §6.3 |
| Sandık | `tools/sim.py::chest_bonus` | `game/autoload/run_manager.gd::_drop_chest` `game/autoload/run_manager.gd::_open_chest` `game/scenes/realm/world_view.gd::_draw_chest` | §3.10 |
| Otomatik alım en ucuzdan, sınırsız | `tools/sim.py::spend` (aynı sıra) | `game/scripts/systems/spending.gd::auto_spend` `game/scripts/systems/spending.gd::_buy_loop` `game/scenes/ui/right_panel.gd::_refresh_auto` | §5.4 |
| Stamina (run saati, bölge tüketimi, dolum, Endurance Node'ları) | `tools/sim.py::stamina_drain` `tools/sim.py::max_stamina` `tools/sim.py::do_run` `tools/calibrate.py::stamina_need` | `game/autoload/run_manager.gd::_stamina_tick` `game/autoload/run_manager.gd::refresh_max_stamina` `game/scenes/ui/hud.gd::_update_stamina` | §2.6 |
| Tam Sayı Kuralı (vuruş, düşüm, havuz, fiyat) | `tools/sim.py::roll_int` `tools/sim.py::round_coin` `tools/sim.py::round_stat` | `game/scripts/combat/combat_sim.gd::whole` `game/scripts/combat/combat_sim.gd::_dot_damage` `game/autoload/run_manager.gd::_heal` | §3.9 |
| Node fiyat dayanakları ve hedef katlar (kalibrasyon) | `tools/calibrate.py::fit_anchors` `tools/calibrate.py::run_income` | — (`nodes.json` `costs[]`) | §6.3 |
| LunaMon (savaş dışı yoldaş, yer tutucu) | — | `game/scripts/systems/visuals.gd::draw_lunamon` | §3.1 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` `tools/sim.py::upg_hp_mult` `tools/sim.py::upg_passive_mult` `tools/sim.py::upgrade_cost` `tools/sim.py::upgrade_cap` | `formulas.gd`, `game/scripts/systems/spending.gd::level_cap` `game/scripts/systems/spending.gd::at_cap` `game/scripts/systems/spending.gd::amount` (sert tavan) | §5.2 |
| Tek MajiMon (birim eşdeğeri), Evolve (tek alım, Evolved satır, tavan + 20), Evolved Start | `tools/sim.py::class_units` `tools/sim.py::evolved_units` `tools/sim.py::evolve_row_mult` `tools/sim.py::evolve_cost` `tools/sim.py::start_army` `tools/sim.py::spend` | `game/autoload/run_manager.gd::start_army` `game/scripts/systems/formulas.gd::evolved_units` `game/scripts/systems/spending.gd::evolve_price` `game/scripts/systems/spending.gd::evolve` `game/scripts/systems/spending.gd::line_cap` `game/scenes/ui/right_panel.gd::_refresh_card` `game/scenes/ui/right_panel.gd::_refresh_rows` | §4.2, §4.3, §5.3 |
| Stat birleştirme ve pasifler | `tools/sim.py::Stats` `tools/sim.py::is_pct` `tools/sim.py::build_stats` | `game/autoload/stat_system.gd::rebuild` `game/autoload/stat_system.gd::_add_passives` | §3.6, §4.4 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` `tools/sim.py::crit_factor` | `game/scripts/combat/army.gd::form_list` `game/scripts/combat/army.gd::expected` | §3.7 |
| Ordu saldırısı, hedefleme, element etkileri, yetenek patlamaları | `tools/sim.py::fight` `tools/sim.py::compute_power` `tools/sim.py::with_hands` | `game/scripts/combat/combat_sim.gd::active` `game/scripts/combat/combat_sim.gd::pos_of` `game/scripts/combat/army.gd::tick` `game/scripts/combat/army.gd::_attack` `game/scripts/combat/army.gd::volley_shares` `game/scripts/combat/army.gd::_on_hit` `game/scripts/combat/combat_sim.gd::control` `game/scripts/combat/combat_sim.gd::status_tick` | §3.1, §3.8 |
| Kat akışı (yuvalar, kalabalık gruplar, harita kapasitesi, doğuş mesafesi, harita hızı; dalga yok) | `tools/sim.py::make_floor` `tools/sim.py::floor_slots` `tools/sim.py::group_size` `tools/sim.py::slot_spawn_s` `tools/sim.py::map_speed_mult` `tools/sim.py::map_cap` `tools/sim.py::map_spawn_distance` `tools/sim.py::fight` | `game/scripts/combat/combat_sim.gd::add_floor` `game/scripts/combat/combat_sim.gd::advance` `game/scripts/systems/formulas.gd::group_size` `game/scripts/systems/formulas.gd::slot_spawn_s` `game/scripts/systems/formulas.gd::map_speed_mult` `game/autoload/run_manager.gd::_start_fight` `game/autoload/run_manager.gd::_on_floor_fight_cleared` `game/autoload/run_manager.gd::creatures_left` | §2.3 |
| Haritaya göre sabit kamera | — (görüntü) | `game/scenes/realm/world_view.gd::map_zoom` `game/scenes/realm/world_view.gd::lowest_zoom` `game/scenes/realm/world_view.gd::_update_camera` | §13.1 |
| Savaş adımı (kat/Boss, öfke, ölüm) | `tools/sim.py::fight` | `combat_sim.gd`, `boss_ai.gd` | §3.4, §15.4 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` | `game/scripts/systems/spending.gd::auto_spend` `game/scripts/systems/spending.gd::_buy_loop` `game/scripts/systems/spending.gd::evolve` | §5.4 |
| Fusion tarifi (tek alım), Fusion Power satırı, otomatik sıra, form ağırlığı | `tools/sim.py::next_fusion` `tools/sim.py::fusion_cost` `tools/sim.py::fusion_power_cost` `tools/sim.py::fusion_units` `tools/sim.py::form_weight` | `game/scripts/systems/fusion_table.gd::fuse` `game/scripts/systems/fusion_table.gd::fee` `game/scripts/systems/fusion_table.gd::auto_choice` `game/scripts/systems/spending.gd::fusion_lines` `game/scripts/systems/formulas.gd::fusion_cost` `game/scripts/systems/formulas.gd::fusion_power_cost` `game/scripts/systems/run_state.gd::form_weight` | §4.5, §5.4 |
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
| Upgrade satırının genişliği (ayrıntı metni satırı genişletmez; uzun ad küçük yazıyla sığar) | — | `game/scenes/ui/right_panel.gd::_make_row` `game/scenes/ui/right_panel.gd::name_room` `game/scenes/ui/right_panel.gd::name_size` | §12 |
| Kayıt (atomik yazma, `.bak`, göç, profil yuvaları, kayıt silme) | — | `game/autoload/save_manager.gd::write_slot` `game/autoload/save_manager.gd::delete_slot` `game/scenes/main.gd::_delete_profile` `game/scenes/ui/main_menu.gd::_delete_button` `game/autoload/save_manager.gd::read_slot` `game/autoload/save_manager.gd::migrate` `game/autoload/save_manager.gd::load_slot` `game/autoload/save_manager.gd::request_save` `game/autoload/profile.gd::to_dict` `game/autoload/profile.gd::from_dict` | §14.3 |
| Test tıklayıcısı (F10, [ / ], F11, insan hızında tıklama, yalnızca debug) | — | `game/autoload/test_clicker.gd::tick` `game/autoload/test_clicker.gd::target` `game/autoload/test_clicker.gd::_send` `game/autoload/test_clicker.gd::set_on` `game/autoload/test_clicker.gd::step_rate` `game/autoload/test_clicker.gd::next_rate` `game/autoload/telemetry.gd::_on_test_clicker` `game/scenes/realm/world_view.gd::_unhandled_input` | §14 |
| Tester köprüsü (dış tester: saat tutma, `advance`, `observe`, olaylar, el modeli, eylemler, arayüz katmanı; yalnızca debug) | — | `game/autoload/test_bridge.gd::_run` `game/autoload/test_bridge.gd::_start_advance` `game/autoload/test_bridge.gd::_finish_advance` `game/autoload/test_bridge.gd::_blocked` `game/autoload/test_bridge.gd::observe` `game/autoload/test_bridge.gd::_event` `game/autoload/test_bridge.gd::_act` `game/autoload/test_bridge.gd::_hold` `game/autoload/test_bridge.gd::_hand_tick` `game/autoload/test_bridge.gd::_set_hands` `game/autoload/test_bridge.gd::_condition` `game/autoload/test_bridge.gd::_panel` `game/autoload/test_bridge.gd::_node_tree` `game/autoload/test_bridge.gd::_clickable` `game/autoload/test_bridge.gd::_ui` `game/autoload/test_bridge.gd::_ui_click` `game/autoload/test_bridge.gd::_ui_key` `game/autoload/test_bridge.gd::_screenshot` `game/autoload/test_bridge.gd::_settle` `game/autoload/test_bridge.gd::_brief_state` `tools/tester_mcp.py::handle` `tools/tester_mcp.py::call` `tools/tester_mcp.py::launch` `tools/tester_mcp.py::send` | §14 |
| Denge günlüğü (oturum CSV'si, run özeti, F9 yolu) | — | `game/autoload/telemetry.gd::_start` `game/autoload/telemetry.gd::_log` `game/autoload/telemetry.gd::_write_summary` `game/autoload/telemetry.gd::_killer` `game/autoload/telemetry.gd::_show_path` `game/autoload/run_manager.gd::_pay` `game/autoload/profile.gd::buy_node` | §14 |
| Kat başından devam, NC koruması, kart hakkı tekrarı, eski kayıttaki orduyu tek MajiMon kuralına uydurma (Round 49) | — | `game/autoload/run_manager.gd::resume` `game/autoload/run_manager.gd::fix_old_army` `game/autoload/run_manager.gd::save_dict` `game/autoload/run_manager.gd::_begin_floor` `game/autoload/run_manager.gd::_pay` `game/scripts/systems/run_state.gd::pack` `game/scripts/systems/run_state.gd::unpack` | §14.3 |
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
| Run Yorgunluğu, bölge başı rampası, Geç Yorgunluk rozeti, yoğun katlar (kat iadesi ve kese Round 47'de kalktı) | `tools/sim.py::run_fatigue_mult` `tools/sim.py::group_size` `tools/sim.py::do_run` `tools/sim.py::start_ramp` | `game/scripts/systems/formulas.gd::run_fatigue_mult` `game/scripts/systems/formulas.gd::late_fatigue_mult` `game/scripts/systems/formulas.gd::group_size` `game/autoload/run_manager.gd::_on_boss_killed` `game/autoload/run_manager.gd::stamina_drain_per_s` `game/autoload/stat_system.gd::rebuild` `game/scenes/ui/hud.gd::_update_zone` `game/scenes/ui/hud.gd::_update_fatigue` `game/scripts/systems/formulas.gd::overrun_window` `game/scenes/ui/hud.gd::_watch_purchases` `game/scripts/systems/formulas.gd::start_ramp` `game/autoload/run_manager.gd::floor_ramp` | §2.3, §2.4, §2.6, §12.4 |
| Kat başına düzgün zorluk (bölge sayacı, sürü, Act 2 basamağı, grup sayısı, tüketim) | `tools/sim.py::region_pos` `tools/sim.py::horde_members` `tools/sim.py::horde_size` `tools/sim.py::act2_steps` `tools/sim.py::floor_groups` `tools/sim.py::stamina_drain` | `game/scripts/systems/formulas.gd::region_pos` `game/scripts/systems/formulas.gd::horde_members` `game/scripts/systems/formulas.gd::horde_size` `game/scripts/systems/formulas.gd::act2_steps` `game/scripts/systems/formulas.gd::floor_groups` `game/scripts/systems/formulas.gd::stamina_drain` `game/scripts/combat/combat_sim.gd::add_floor` `game/scripts/combat/combat_sim.gd::floor_members` | §2.3, §2.6 |
| Boss iyileşmesi (%25), Max payı (Auto-distribute 17 Aralık 2026'da kalktı) | `tools/sim.py::do_run` | `game/autoload/run_manager.gd::_boss_heal` `game/scripts/systems/spending.gd::amount` | §2.4, §2.6, §5 |
| Başlangıç katı (aşılan Boss'un ardındaki bölge; para yalnızca Head Start'tan), atlanan katlar, Revive durağı, Start Floor, Head Start I–III, Auto Floor Start | `tools/sim.py::do_run` (`PREP_S`) `tools/sim.py::head_start_moncoin` `tools/sim.py::top_start_floor` | `game/autoload/run_manager.gd::start_run` `game/autoload/run_manager.gd::max_start_floor` `game/autoload/run_manager.gd::start_floors` `game/autoload/run_manager.gd::_skip_floor` `game/scenes/ui/node_tree_screen.gd::_fill_start_pick` `game/autoload/run_manager.gd::_enter_prep` `game/autoload/run_manager.gd::leave_prep` `game/autoload/run_manager.gd::auto_start_on` `game/scenes/ui/hud.gd::_build_start_floor` `game/scenes/ui/node_tree_screen.gd::_build_top_bar` | §2.4 |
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
- **Round 47 işlev listesi:** `-- --only=r47` MC'nin 9 maddelik oyun içi kontrolünü başsız sınar (`game/tests/run_tests.gd::_run_r47`; kontrol adları "R47 #n").
- **Round 54 hata listesi:** `-- --only=r54` Round 53'ün 5 hatasını sınar (`game/tests/run_tests.gd::_run_r54`: tavandaki satırlarda düğmeler panelde, kısaltılmayan satır adı, başarım bildiriminin yeri, ★ etiketi, cutscene kırpması, günlükte ≥ 1e15 sayılar). Ekranları gerçek karelerde yerleştirdiği için süit döngüsünden sonra `await` ile çalışır. `--show` geçen kontrolleri de (ölçülen sayılarla) yazar.
- **Round 56 süiti:** `-- --only=r56` (`game/tests/run_tests.gd::_run_r56`). A: can düşen her adımda aynı adımda renk parlaması + kırmızı sayı + efekt var mı (yakın, uzak, Boss vuruşu, altı yetenek, yüklü saldırı; efektler Full ve Minimal), Arka Sıra atışı `CombatSim.SHOT_S` sonra mı vuruyor. B: sakin evre süreleri, Öfke'den önce yalnızca düz vuruş, yetenek ve yüklü saldırının başlama anı. Geliştirici sondası `-- --only=boss_dps` (`game/tests/run_tests.gd::_boss_dps_probe`): Boss'un 45 / 60 sn'de verdiği hasarı sakin evreli ve evresiz karşılaştırır. C: tehdit rampası, Arka Sıra vuruşu, geç Act 1 Stamina çarpanı, Act 1 Boss can çarpanları, bölge başı rampası; Overrun kuralı `overrun` süitinde. D (`game/tests/run_tests.gd::_r56_tree`): üst Node'lar, Unlock ücreti, yuva fiyatları, respec iadesi, şablonun sırayı yeniden oynaması, Rebirth, sürüm 1 kaydın göçü, Upgrade Cap I / II, karodaki fiyat ve Passive'in çevresinden dolanan çizgi. E (`game/tests/run_tests.gd::_r56_evolve`): Evolve tek alım ve ×2, Evolved satırın çarpanı, Lv 0 / Lv 50 / tavanda Evolve aynı seviye + toplam maliyet + güç, satır tavanı + 20 ve Twin Evolution, satır adı ve "Lv n/cap · +base" yazısı, metinlerde ★ yok, yıldızlı kaydın göçü (`lift_stars`, sürüm 2 → 3); Fusion kuralları `fusion` süitinde. Round 57 (`_r57`): Upgrade satırının ayrıntı yazısı sığıyor mu (`game/scenes/ui/right_panel.gd::detail_size`), yeni Fusion Power satırı tavan yazmıyor mu, Boss savaşında ana karakterin "-N" sayısı Boss'un dışında ve büyük mü (`game/scenes/realm/world_view.gd::_on_hero_hit`); eski kayıtta seviye al → Respec iadesi (`game/autoload/profile.gd::buy_node`). Round 58: parasız bölge başlangıcının rampası (`game/autoload/run_manager.gd::floor_ramp`, `P.start_ramp_cut_empty`). **Başlangıç ölçümü** (geliştirici, `game/tests/run_tests.gd::_start_probe`): `-- --only=start_probe --nodes=id:sv,... [--cleared=10] [--resolve=1] [--runs=3] [--starts=100] [--cps=4] [--set=param:değer] [--list]` bir profilin bölge başlangıcını farklı tohumlarla oynar, erken biten run'ların payını yazar.
- **Bot oyunu (gerçek motor):** `-- --only=playtest [--policy=cheapest|random|no_stamina|no_build] [--seeds=3] [--hours=1] [--until=act1|crown|f999] [--runs]` yeni profilden başlayıp oyunu gerçek `RunManager` döngüsüyle oynatır (`game/tests/run_tests.gd::_run_playtest`); ilk Boss, Act 1, Crown, en uzun run ve en uzun alımsız süreyi yazar. Varsayılan test çalıştırmasına dahil değildir. Simülasyonla (`playtest.py`) karşılaştırmak için kullanılır.
- **Uygulanan senaryolar:** run döngüsü, ilk run (`_run_first_run`), Stamina (`_run_stamina`), tam sayılar (`_run_integers`), Momentum Climb (`_run_climb`: başlangıç katı seçenekleri, toplu ödül, Boss Pass, kart hakları, Revive durağı: doğuş yok, Stamina yok, kaydet / devam et, Start Floor, Head Start, Auto Floor Start), Element Affinity (`_run_affinity`: element çarpanı, Fusion'da iki elementin çarpımı, Element Kalkanı), Overrun ve Rebirth ölçeği (`_run_overrun`), Resolve (`_run_resolve`), oyuncunun elleri (`_run_hands`: yetenek açılışı / etki / bekleme, yüklü saldırının kesilmesi ve büyümesi, sandık, otomasyon molası), ordu (birim fiyatı, sınırsız ordu, Evolve, pasifler, otomasyon kapısı), arka sıra kuralı, Focus/Spread payları, Boss kiti (hasar bütçesi F10/30/90 ±%5, Phase 2, Regen + Mark, Armor Stance, çağrılar, mermi düşürme), **test 8** (`_run_cards`: aynı tohumla 10 000 teklif, ilk yuvanın nadirlik frekansı ağırlığın ±%1'i, kopya ve uygunsuz kart yok; sınıf kilidi, Card Luck, Auto-Pick kuralı, teklifin korunması, Double Card, Reroll, Auto-Pick anahtarı), kart mekanikleri (`_run_card_fx`), kayıt (`_run_save`: tam hassasiyetle profil gidiş-dönüşü, `.bak`'a düşüş, göç, şablon, ipucu), **test 9** (`_run_resume`: açık teklifle çıkış → aynı teklif, reroll, hak ve `card_rng`; kat ortasında çıkış → kat baştan, MonCoin snapshot'a döner, NC yalnızca aşım kadar; tekrar oynanan kart katı ikinci hak vermez) ayarlar (`_run_settings`: varsayılan tuşlar, yeniden atama ve çakışan tuşun kaldırılması, Esc/değiştirici reddi, varsayılana dönüş, bilimsel biçim, ayar birleştirme, ara sahne atlama), Act 2 (`_run_power`, `_run_fusion`, `_run_rebirth`), başarımlar (`_run_achievements`: 31 koşulun geçerliliği ve `ACH_` adları, tek seferlik açılma ve bildirim, canlı run sayaçları, kayıt, Steam'siz `SteamBridge`), performans (`_run_perf`: F420'de 100+ düşman, tam Endless ordusu; savaş adımı < 4 ms, ölçülen ~0.7 ms), **test 6** (`_run_endless`: F190 kapısı → R10 → F200 Relic/Crown → F210–F250 ilk ilerleme +5 RC, kayıttan sonra F250 +0, F210 tekrarı +0, F260 +1; Ascension yükü ve bandı, Boss Pass yükü, düşman kaydırması, esneyen Upgrade/Armor/Regen tavanları, F999 Eternity, Endless kayıt alanları, test profilleri) ve **test 7**: `test_vectors.json` → `combat` (F30/F60/F100 sabit ordu). `Army.expected` = `sim.compute_power` (1e-9); `floors` (`tools/export_json.py` `SCEN_FLOORS` = 4) tam kat × `SCENARIO_SEEDS` (8) tohum; katlardan önce 2 sn yeniden dolma (`SCENARIO_RELOAD_S`; sim'de `SCEN_RELOAD_S`, yetenek sayaçlarını iki tarafta da doldurur). Ortalama süre sim'in ±%15'i, hasar `dmg_tolerance` (`SCEN_DMG_TOL`: %30, F100 %70) içinde olmalı. Her senaryo `RunManager._reset_run_side()` ile temiz başlar (önceki test takımlarından bağımsız). Senaryo orduları `tools/export_json.py` içindeki `COMBAT_SCENARIOS` listesindedir; katlar Kat Öfkesi'ne girmeyecek şekilde seçildi. Run döngüsü testi (`_run_loop`) ana karaktere sabit `LOOP_MOUSE_BONUS` verir: Node'suz ilk run kalabalık akışta F1'i bitiremez, test kat geçişini ve alımları sınar.
- **Senaryo:** GDD §15.6-B'deki testler: ilk run/Root, Stamina, tam sayılar, F10 zafer/yenilgi, Momentum Climb, Node fiyatı, R1 Fusion, R10→Endless RC, savaş modeli sapması (süre ±%15, hasar ±%30), kart frekansı ±%1, kayıt/teklif, akış kuralları, dil.
- **Dil:** `crosscheck.py` `game/` altındaki `.gd`/`.tscn` dosyalarını otomatik tarar.

---

## 10. Belge bakımı (zorunlu iş akışı)

| Belge | Ne zaman okunur | Ne zaman güncellenir | Kim günceller |
|---|---|---|---|
| `CLAUDE.md` | Her oturumda otomatik | Çalışma kuralı değişince | Elle |
| `docs/CODE_MAP.md` | Kodu açmadan önce (`grep`) | Yalnızca dosya / sembol eklenince, adı değişince ya da silinince (satır numarası yok) | **Otomatik** (hook + `build_map.py`) |
| `docs/TECHNICAL.md` | İlgili bölüm, işe başlamadan önce | Mimari, sözleşme, akış ya da dosya görevi değişince; yeni sembolün §7 satırı | Elle, hedefli satır |
| `docs/archive/` | Yalnızca ayrıntı gerekince | Ayrıntı değişince ilgili satır | Elle |
| `docs/CHANGELOG.md` | Yakın geçmişi anlamak için | Sürüm başına bir girdi, en çok 5 satır; son 5 sürüm (eskiler `docs/archive/CHANGELOG_old.md`) | Elle |
| GDD v2.0 | Yalnızca ilgili bölüm (`grep -n "^## "`) | Tasarım değişince (`gdd_src` → hat) | Elle + üretim |

**Önce:** `grep -n "<anahtar>" docs/CODE_MAP.md` ile dosyayı ve sembolü bul, sonra dosyada `grep -n` ile yerini bul ve yalnızca o bölümü oku. Büyük dosyalar (content.py, sim.py, GDD md, build_excel.py) baştan sona okunmaz.

**Sonra:** hook CODE_MAP'i günceller (hata bildirirse aynı turda düzeltilir); davranış ya da mimari değiştiyse bu belgede yalnızca ilgili satır düzeltilir; CHANGELOG'a sürümün girdisi yazılır; `content.py`, `sim.py` ya da `gdd_src` değiştiyse §2.2'deki hat çalışır ve `crosscheck.py` geçer; yeni kullanıcı kararı GDD §18'e yazılır. Kurallar CLAUDE.md "Düzenleme kuralları"ndadır.

---

## 11. Açık işler

Açık işler listesi arşivde. → Ayrıntı: `docs/archive/TECHNICAL_details.md` (aynı başlık).

# Majimon v2.0 — Çalışma Durumu (2026-12-07)

## Durum: TAMAMLANDI (GDD + Balance Excel + Godot verisi)

| Çıktı | Yol | Üretici |
|---|---|---|
| GDD (Markdown) | `GDD & Balance/Majimon_GDD_v2.0.md` | `tools/build_gdd.py` (gdd_src/*.md + v1 docx metinleri + content.py) |
| GDD (Word) | `GDD & Balance/Majimon_GDD_v2.0.docx` | `tools/md2docx.js` (docx-js, gdd_blocks.json'dan) |
| Balance Excel | `GDD & Balance/Majimon_Balance_v2.0.xlsx` | `tools/build_excel.py` (16 sayfa, 8.739 canlı formül; `Oyun_Metinleri` dahil) |
| Godot verisi | `godot_data/*.json`, `achievements.json`, `test_vectors.json`, `i18n/strings.csv` (`keys,en`, 835 anahtar) | `tools/export_json.py` |
| Çapraz kontrol | — | `tools/crosscheck.py` (46 kontrol: GDD ↔ Excel ↔ JSON ↔ sim + 12 dil kontrolü + CODE_MAP güncelliği) |

Yeniden üretim (content.py değişince):
`python tools/sim_report.py && python tools/build_gdd.py && node tools/md2docx.js && python tools/build_excel.py && python tools/export_json.py && python3 tools/build_map.py && python tools/crosscheck.py`

Notlar:
- `md2docx.js` npm `docx` paketini ister (`NODE_PATH` ile).
- `build_excel.py` formül sonuçlarını Excel dışı okuyucular için önbelleğe yazar; bu adım için `formulas` paketi gerekir (yoksa atlanır, Excel açılışta zaten hesaplar).
- `crosscheck.py` `python-docx` ister.

## Belge sistemi (2026-12-07)
- `CLAUDE.md` (kurallar, her oturumda yüklenir) · `docs/TECHNICAL.md` (tam teknik dokümantasyon, eylem dizini) ·
  `docs/CODE_MAP.md` (OTOMATİK: dosya → sembol, satır numarasız; `tools/build_map.py`) · `docs/CHANGELOG.md`.
- `.claude/settings.json` hook'u her Edit/Write sonrası haritayı yeniler; `crosscheck.py` haritanın güncelliğini de denetler.

## Oyun dili: YALNIZCA İNGİLİZCE (kullanıcı kararı, 2026-12-07)
- Oyuncunun gördüğü her metin İngilizcedir: arayüz, hikâye, Node/kart/Rebirth açıklamaları, başarımlar, Steam sayfası. Dil seçeneği yok.
- Tek kaynak: `content.py` §11 (`GAME_LANGUAGE="en"`, `UI_STRINGS`, `STORY_STRINGS`, `ACHIEVEMENTS`, `*_EN` sözlükleri) ve `content.game_strings()`.
- Türkçe alanlar (`desc_tr`, `text_tr`, `name_tr`, `hit_type_tr`, `theme`, STAT_DEFS açıklaması) yalnızca GDD/Excel tasarım notudur; `godot_data`'ya girmez.
- `export_json.py` Türkçe harf, boş metin ya da izinsiz karakter görürse hiçbir dosya yazmadan durur. İzinli ASCII dışı semboller: `★×→–—…·`.
- Godot: her Label/Button `tr(anahtar)`; değişkenli metin `tr(key).format({...})`; `.gd`/`.tscn` içinde sabit oyuncu metni yok. Godot projesi oluşunca `crosscheck.py` bu dosyaları da otomatik tarar.
- GDD: §0.2 (kural + terim sözlüğü), §14.6 (Godot/Steam kuralları), §15.6 test 11, §21 (İngilizce metin kataloğu, 31 başarım).

## Denge DONDURULDU (sim_results.json, 6 tohum, sim oyuncusu)
- Act 1 (F100 kapısı): 3.18–3.33 sa (ort. 3.22) · F200 (Crown): 16.8–17.8 sa (ort. 17.34) · 65–69 run
- Endless Crown → F999 Final Boss: 13.0 sa, 31 run (Ascension 110, Eternal Power 64, RC 89)
- Run medyanı ~13.7 dk / 19 kat · Node alamadan biten ölüm: %0
- Normal Boss: ort. 1.37 run, en fazla 3 (hiç >3 yok) · Milestone: 1–5 run
- Checkpoint adaleti: 10 kat aşağıdan +%8 MonCoin / +%24 NodeCoin; 20 kat aşağıdan +%9 / +%28
- Gerçek oyuncu tahmini ≈ ×1.3–1.5 (Act 1 ≈ 4–5 sa, F200 ≈ 22–26 sa). Saat ayarı için zaman düğmeleri: wave_gap_s, slot_stagger_s, floor_transition_s (Boss başına run sayısını değiştirmez).

## Son oturumda verilen kararlar (GDD §18.2)
- Prolog: ilk run senaryolu, 2 kesim → 2 NC → Awakening.
- F999 = Final Milestone Boss; Endless Haste tavanı 0.65; Ascension düşmanı F201'in altına çekemez.
- Fusion ücreti = 20 × MonCoinBase(F), çarpansız (gerçek düşüme bağlamak Endless'ı 40+ sa yaptı).
- Node fiyat yuvarlaması: yarım değerler yukarı (16.5 → 17), Excel ROUND / GDScript round() ile aynı. Tek etkilenen: naji_mastery_1 L4 16K → 17K; sim sonuçları değişmedi.

## Açık kalanlar (Godot aşaması)
- İngilizce metinlerin anadil düzeyinde son redaksiyonu (anlam/terim değişmeden; anahtarlar sabit).
- GDD §15.6-B senaryo testleri ve playtest telemetrisi Godot prototipinde yapılacak.

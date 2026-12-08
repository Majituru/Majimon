# Majimon — Çalışma Kuralları (Claude bunu her oturumda okur)

Majimon: Godot 4 (GDScript) ile yapılan 2D elemental-fusion roguelite incremental. Tasarım GDD v2.0'da, denge `tools/content.py`'de.
Kullanıcı Türkçe konuşur; yanıtlar ve belgeler Türkçedir. **Oyunun kendisi yalnızca İngilizcedir.**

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

## Kesin kurallar

- **Tek veri kaynağı:** her sayı, id ve oyun metni `tools/content.py`'dedir. GDD md/docx, Excel ve `godot_data/` ÜRETİLİR; elle düzenlenmez.
- **Oyun yalnızca İngilizce:** oyuncuya görünen metin yalnızca `content.py` §11'de bulunur ve Godot'ta `tr()` ile gelir. `.gd`/`.tscn` içinde sabit oyuncu metni olmaz. İzinli ASCII dışı semboller: `★×→–—…·`.
- **Formül sırası:** önce `sim.py` → hat → test vektörleri → en son Godot. Godot formülleri `test_vectors.json` ile birebir aynıdır (1e-9).
- **Kullanıcı kararları kesindir** (GDD §18): GDScript; kat başından devam; Revive her zaman F1'den (Momentum Climb: Boss Pass + Blitz, checkpoint/Stipend yok); yıldızlar toplamsal (Fusion ★ = 3); float + F999 tavanı; Merge Mastery orantılı; Hero Vitality. Değiştirmeden önce kullanıcıya sor.
- **Pacing kabulü:** normal Boss için ≤ 3 run (ortalama ~1.4), ölümlerin hemen hepsinde ≥ 1 Node, Rekor Boss'a yeniden tırmanış medyanı ≤ 5 dk.
- **Godot:** `Formulas` ve `NumberFormat` statik `class_name`'dir, autoload değildir. Dosya adları `snake_case.gd`. Her üst seviye tanımın üstünde `##` İngilizce tek satır özet bulunur (CODE_MAP bunu okur). Ayrıntılar TECHNICAL §4 ve §8'de.

## Ortam

- Python araçları: `openpyxl`, `python-docx`, `formulas` (`tools/requirements.txt`). Node: npm `docx`. `build_map.py` yalnızca standart kütüphaneyle çalışır.
- Godot projesi `game/` altına kurulacak (henüz yok). `godot_data/` içeriği oraya kopyalanır (TECHNICAL §6).

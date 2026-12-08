# godot_data (Majimon v2.0)

Bu klasör `tools/export_json.py` tarafından `tools/content.py`'den üretilir. **Elle düzenlemeyin.**

| Dosya | Godot'taki yeri |
|---|---|
| `*.json` (test_vectors hariç) | `res://data/` |
| `test_vectors.json` | `res://tests/test_vectors.json` |
| `achievements.json` | `res://data/` (Steam başarımları: `id`, `steam_api_name`, `condition`) |
| `i18n/strings.csv` | `res://i18n/strings.csv` (TranslationServer CSV içe aktarımı, tek dil: `en`) |

- `JSON.parse_string()` tüm sayıları float döndürür. `GameData` int alanlarını (`max_lv`, `cost` (RC), `max_stack`,
  `idx`, `d`, `l`, `adds`, `hits`, `tier`, `grid`) `int()` ile çevirir (GDD §15.1).
- `params.version` "2.0" değilse `GameData` hata verir.
- `test_vectors.json`: her vektör `Formulas.<fn>(args...)` çağrısıdır; `abs(a-b) <= 1e-9 * max(1, |b|)` (GDD §15.6-A).
- **Oyun tamamen İngilizcedir** (GDD §0.2, §14.6). `i18n/strings.csv` başlığı `keys,en`; Project Settings →
  Localization'a yalnızca `strings.en.translation` eklenir, `locale/fallback = "en"`. Oyuncuya görünen her metin
  `tr("anahtar")` ile gelir; `.gd`/`.tscn` içinde sabit oyuncu metni yazılmaz. Değişkenli metinler
  `tr(key).format({...})` kullanır (ör. `ui.hud.floor` → `"Floor {floor}"`).
- Metinler yalnızca ASCII ve `★×→–—…·` sembollerini içerir; pixel font bu sembolleri de içermelidir (GDD §13).
- `res://data/` altındaki hiçbir dosyada Türkçe metin yoktur; stat açıklamaları yalnızca GDD §3'tedir.

Yeniden üretmek için: `python tools/sim_report.py && python tools/build_gdd.py && node tools/md2docx.js && python tools/build_excel.py && python tools/export_json.py && python3 tools/build_map.py && python tools/crosscheck.py`

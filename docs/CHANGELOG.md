# Majimon — Değişiklik Günlüğü

En yeni girdi en üsttedir. Her girdi şu soruları cevaplar: ne değişti, neden, hangi dosyalar, doğrulama nasıl yapıldı.
Satır numarası yazılmaz; güncel yerler için `docs/CODE_MAP.md`'ye bakılır (harita otomatik güncellenir).

---

## 2026-12-07 — Auto-Pick Cards Node'u, Realm Auto şeridi, sade Ayarlar

**Neden:** kullanıcı kararı. Otomasyon anahtarları oyuncunun oynarken anında açıp kapatabilmesi için Ayarlar'dan Realm ekranına taşındı. Kart seçimini otomatikleştirmek bir Node ile açılan bir ilerleme ödülü oldu. Ayarlar yalnızca oyunu etkilemeyen seçenekleri tutar.

**Ne değişti**
- **Yeni Node `auto_pick_cards`** (Chance dalı, Card Luck I'den sonra, 1 seviye, `NODE_TF` 24): hak gelince en yüksek nadirlikteki kart alınır (eşitlikte en soldaki, Reroll yok, Double Card aynı kural); seçim ekranı açılmaz, oyun durmaz, "Auto-picked: {card}" bildirimi çıkar. Node sayısı 78 → 79.
- **content.py:** Node, `STATS.auto_pick_cards`; metinler `ui.auto.*`, `ui.fusion.reserve*`, `ui.fusion.exclude*`, `ui.card.auto_picked`, `ui.settings.display/audio/controls/window_mode/saved/rebind/reset_keys/key_fixed`, `ui.opt.fullscreen/windowed`, `ui.key.*` eklendi; `ui.settings.spending`, `spend_upgrades`, `spend_units`, `fusion_reserve`, `exclude` kaldırıldı.
- **sim.py:** `pick_card_auto`; `grant_card_pick(auto=...)`; `do_run` Node varken her hakkı anında ve süresiz seçer.
- **Sim sonucu (kabul kontrolleri geçti):** Act 1 3.27–3.78 sa, F200 16.6–17.7 sa, normal Boss başına run en çok 3 (ortalama 1.38), sıfır Node'lu ölüm %0, yeniden tırmanış medyanı 2.22 dk (önce 2.67). Endless: F999 Final Boss 12.6 sa'te (önce 14.67), Endless yeniden tırmanış 7.0 dk (önce 11.0).
- **GDD kaynakları:** §1 (otomasyon listesi), §5.4 (oyuncu kontrolleri: Realm Auto şeridi + Fusion sekmesi), §6 (79 Node), §9.1 ve §9.3, §12 (ekran tablosu, HUD, §12.3 Settings ve tuş atama, FTUE), §14 (kayıt `automation`, `settings.window_mode/audio/keys`), §15 (79 Node, Auto-Pick akışı, senaryo testi 12), §18 (iki karar + iki varsayılan).
- **Araçlar:** `export_json.py`, `build_excel.py`, `crosscheck.py` beklenen Node sayısı 79.
- **Belgeler:** `docs/TECHNICAL.md` §4.4 (Auto-Pick akışı), §4.11 (Auto şeridi, Fusion kuralları, Settings), §7.3 (yeni satır).
- **Tasarım tuvali:** Realm Upgrade / MajiMon / Fusion sekmelerine Auto şeridi; Fusion sekmesi yeniden düzenlendi (Fusion Reserve + Excluded Classes altta); Realm bileşenine `autopick` girdisi ve bildirim; Node Tree'ye Auto-Pick Cards Node'u; Settings Display / Audio / Controls olarak yeniden yazıldı; UI Kit'e Auto şeridi örneği; tuval notları güncellendi.

**Doğrulama:** üretim hattı çalıştırıldı, `crosscheck.py` 46/46.

---

## 2026-12-07 — Kart Kilometre Taşı + Select Card, modern arayüz stili

**Neden:** kullanıcı kararı. Momentum Climb'da hızlı run'larda Boss savaşı olmadığı için kartlar Boss'a bağlı kalamazdı. Kart ekranının her 10 katta kendiliğinden açılması Blitz'te sürekli ekran kesintisi yaratacaktı; bunun yerine oyuncu kartı istediği an açar. Kullanıcı ayrıca pixel arayüzü "kare kare" bulduğu için modern bir arayüz istedi; karakterler ve dünya pixel art kalır.

**Ne değişti**
- **Kural (GDD §9.1):** her `card_every_floors` (10) katta 1 kart hakkı, Boss savaşılmış, geçilmiş (Boss Pass) ya da Blitz'le atlanmış olsun. Hak `pending_cards`'a eklenir; HUD'da rozetli "Select Card" karosu görünür (kısayol `K`). Seçim ekranı oyunu durdurur; teklif hak ilk açıldığında üretilir ve kaydedilir; "Later" kapatır, haklar bekler. Run sonunda seçilmeyen haklar yanar; özet "Cards left unpicked: {count}" gösterir. Boss Pass artık kart vermez (coin + can).
- **content.py:** `PARAMS.card_every_floors`; metinler `ui.card.select`, `ui.card.waiting`, `ui.card.milestone`, `ui.card.later`, `ui.summary.cards_unpicked`, `ui.hint.card_ready` eklendi; `ui.card.boss_pass`, `ui.climb.cards_ready`, `ui.hint.boss_card` kaldırıldı.
- **sim.py:** `RunState.pending_cards`, `RunState.cards_unpicked`; `CARD_OPEN_S` (1 sn), `SIM_CARD_BATCH_BLITZ` (3). Kart seçimi Boss dallarından çıkarıldı; `do_run` kat geçişinde hak biriktirir, normal oyunda hemen, Blitz'te 3 hak birikince seçer.
- **Tasarım bulgusu:** kartlar yalnızca Blitz bittikten sonra seçilince Endless F440'ta takıldı (40 sa, Final Boss yok): Blitz gücü kartlara bağlıdır. Sim politikası bu yüzden Blitz sırasında da seçer; GDD §9.1'de not edildi.
- **Arayüz stili (GDD §12.2.1, §13.1, §18):** modern yuvarlak karolar, altın seçim çerçevesi ve onay rozeti, sayı rozetleri, elmas sekmeler, Fredoka + Nunito; dünya 640×360 SubViewport (Nearest), arayüz 1280×720 `canvas_items` (Linear, MSDF). Godot'ta tek Theme.
- **GDD kaynakları:** §0, §2 (döngü, Boss adımları, ölüm özeti), §9.1, §12 (HUD, Select Card, kısayol, FTUE F10, §12.2.1), §13.1, §14 (RunManager, EventBus `card_earned` / `card_offered` / `card_picked`, kayıt), §15 (durum makinesi, CardPicker, senaryo testleri 2, 3, 9), §17, §18 (kart zamanlaması, arayüz stili, dahili çözünürlük), §20.
- **Belgeler:** `docs/TECHNICAL.md` §4.4, §4.11, §7 (yeni satır: kart hakkı ve Select Card).
- **Tasarım tuvali:** bütün ekranlar modern stile çevrildi; "00 UI Kit" sayfası eklendi; Realm bileşenine Select Card karosu (`cards` girdisi) eklendi; Card Pick yalnızca Select Card'dan açılır ("Later" ile); Settings'e `K Select Card` kısayolu; Summary'ye "Cards left unpicked" eklendi.

**Doğrulama (6 tohum + Endless):** Act 1 3.30–3.75 sa (hedef 3–4), F200 17.0–17.8 sa (16–20), Endless 14.67 sa (10–16, Final Boss kesildi), normal Boss en kötü 3 run (ort. 1.38), Node'suz ölüm %0, tırmanış medyanı ~2.7 dk (Endless ~11.0 dk). Tam hat çalıştırıldı; `crosscheck.py` 46/46 geçti.

---

## 2026-12-07 — Momentum Climb: Revive her zaman F1'den (checkpoint / Stipend / Hazırlık kaldırıldı)

**Neden:** kullanıcı kararı. Stipend ve Hazırlık ekranı incremental oyunda ikinci bir taktik katmanıydı; taktik Node ağacında kalmalı. Kullanıcının önerisi geliştirildi: her run F1'den, kesilmiş Boss'lar tekrar çıkmaz, alt katlar Node'larla hızlanan bir akışla geçilir, Rekor Boss'a yakın katlarda daha az düşman gelir. Benzer oyunlara bakıldı: Tap Titans 2 Stage Skip, Idle Champions Briv (atlanan Boss ödül verir), Clicker Heroes Iris, NGU/Trimps otomasyonu.

**Ne değişti**
- **Kural (GDD §2.4):** Rekor Boss (B) → Blitz (F1…B−Cruise: dalgalar tek seferde, düşmanlar hasarsız, ezici güçte kat anında düşer, 8 sn koruması) → Cruise (Trail Memory ile seyreltilmiş, coin toplamı korunur) → New Ground. Boss Pass: kesilmiş Boss savaşılmaz, coin/can/kart/Ascension yükü verilir.
- **content.py:** `stipend_base` silindi; `blitz_cruise_floors` [20,16,12,9,7,5], `blitz_*`, `cruise_*`, `trail_thin_cap`, `swift_return_*` eklendi. Node'lar: Supply Cache I/II → Blitz Path I/II, Skip Compensation → Trail Memory (5 sv). RC: Starting Treasury → Swift Return, City Checkpoints → Remembered Path. Statlar `blitz_level`, `trail_thin`. Metinler: `ui.checkpoint.*`, `ui.prep.*`, `ui.card.compensation`, `ui.hint.checkpoint` → `ui.climb.*`, `ui.card.boss_pass`, `ui.hint.boss_pass`, `ui.hint.blitz`. Başarım `shortcut` → `blitz`. Sözlük güncellendi. `TARGETS.reclimb_minutes` (0–5 dk).
- **sim.py:** `stipend_base`, `choose_start`, `start_surplus` silindi; `blitz_cruise_len`, `blitz_last_floor`, `trail_waves`, `trail_coin_scale`, `army_total_dps`, `blitz_overrun`, `Profile.record_boss` eklendi; `do_run` Momentum Climb'ı oynatır; `fight(harmless=)`; `floor_coin_units(waves=)`; run başı ek süre 35 → 30 sn (hazırlık yok).
- **Rapor/araçlar:** `sim_report.climb_stats` (checkpoint adaleti yerine), `analyze.reclimb_min_median`; test vektörleri `stipend` → `blitz_last_floor`/`trail_waves`/`trail_coin_scale` (804 vektör); Excel `Kat_Tablosu` 17. sütun "Blitz son katı" (`in_BL` girdisi), Simulasyon E) tırmanış tablosu, Akis_Kontrol tırmanış ölçütü; crosscheck Blitz sütununu test vektörüyle karşılaştırır.
- **GDD kaynakları:** §0, §1, §2.1/2.3/2.4/2.5, §5, §6, §7, §8.3, §9, §12, §14, §15 (GDScript formülleri, durum makinesi, senaryo testi 3), §17, §18 (karar satırı ve varsayılanlar), §19.
- **Belgeler:** `CLAUDE.md` kesin kurallar ve pacing kabulü, `docs/TECHNICAL.md` §0, §3, §4.4, §4.11, §5, §7, §8.
- **Tasarım tuvali:** Checkpoint ve Run Prep ekranları kaldırıldı; "02 Momentum Climb (Blitz)" ve "03 New Ground" eklendi; Revive bağlantıları yeni akışa, Rebirth ekranı "Record Boss" ve "Swift Return" olarak güncellendi.

**Doğrulama (6 tohum + Endless):** Act 1 3.31–3.75 sa (hedef 3–4), F200 16.9–17.7 sa (16–20), Endless 15.1 sa (10–16), normal Boss en kötü 3 run (ort. ~1.38), Node'suz ölüm %0, tırmanış medyanı ~2.8 dk (Endless ~11.9 dk). Tam hat çalıştırıldı (sim_report → build_gdd → md2docx → build_excel → export_json → build_map); `crosscheck.py` 46/46 geçti.

---

## 2026-12-07 — UI/UX referans tasarımları

**Neden:** kullanıcı, Godot'tan önce tüm menü ve arayüzlerin görsel referansını istedi; beğenmediği yerleri tuval üzerinde değiştirecek.

- Tasarım tuvali oluşturuldu: https://claude.ai/artifact/G55bKPAPb1iivtu6NBwpzp (14 ekran + paylaşılan Realm bileşeni, oyunun gerçek İngilizce `ui.*` metinleri, yaratıklar basit şekil).
- `docs/TECHNICAL.md` §4.11: referans kuralı, yeni metinlerin `content.py`'ye eklenmesi, renk paleti.

---

## 2026-12-07 — Görseller: önce basit şekiller, pixel art sonra

**Neden:** kullanıcı kararı. 100'den fazla yaratık var; oynanış değişirse çizimler boşa gitmesin.

- GDD §13 başına üretim notu, §18 karar satırı ve §15.7 madde 2 notu eklendi (`tools/gdd_src/13_sanat.md`, `18_kararlar.md`, `15_godot.md`).
- `docs/TECHNICAL.md` §4.10: görsel yolu veriden gelir, dosya yoksa renkli şekil çizilir; çarpışma boyutu görselden bağımsızdır.

---

## 2026-12-07 — Proje haritası ve teknik dokümantasyon sistemi

**Neden:** Claude her oturumda projeyi baştan okumasın. "Önce haritayı oku, sonra değişikliği haritaya işle" akışı kuruldu (kullanıcı isteği).

**Eklenenler**
- `CLAUDE.md`: her oturumda otomatik yüklenen çalışma kuralları (önce/sonra akışı, kesin kurallar).
- `docs/TECHNICAL.md`: tam teknik dokümantasyon. Depo düzeni, üretim hattı, `tools/` modülleri, Godot mimarisi (yerleşim, autoload sırası, savaş döngüsü, run durum makinesi, EventBus, sayılar, kayıt, yerelleştirme), formül ↔ sim ↔ test vektörü tablosu, veri sözleşmeleri, eylem dizini (§7), kodlama kuralları, testler, bakım akışı, açık işler.
- `tools/build_map.py` (yalnızca standart kütüphane): `docs/CODE_MAP.md` üretir. İçerik: dosya → sembol → satır aralığı (Python `ast`, JS, GDScript, `.tscn`), GDD/belge başlık satırları, `godot_data` şekilleri. TECHNICAL.md'deki `` `dosya::sembol` `` referanslarını çözer; kırık referans hata verir.
- `.claude/settings.json`: PostToolUse hook'u. Her Edit/Write sonrası `build_map.py --quiet` çalışır, böylece harita hep güncel kalır.
- `crosscheck.py`: CODE_MAP güncelliği ve referans kontrolü eklendi.
- `tools/requirements.txt`.
- `docs/CHANGELOG.md` (bu dosya).

**Değişenler**
- `tools/sim.py`: 42 fonksiyona tek satırlık docstring eklendi (yalnızca belge; mantık değişmedi, test vektörleri aynı).
- GDD §14.1 ve §14.2 (`tools/gdd_src/14_teknik.md`): `Formulas` autoload değil, statik `class_name` olarak düzeltildi. Godot 4'te aynı adlı autoload ve `class_name` "hides an autoload singleton" hatası verir. Formül listesi §15.2 ile eşitlendi; GDD'de geçen `node_cost()` kaldırıldı (Node fiyatı JSON'dan okunur).
- `tools/PROGRESS.md` ve `godot_data/README.md`: yeniden üretim komutlarına `build_map.py` eklendi.

**Doğrulama:** `build_gdd.py` → `md2docx.js` → `export_json.py` → `build_map.py` → `crosscheck.py`: 46/46 kontrol geçti. `test_vectors.json` bayt bayt aynı kaldı (sim.py mantığı değişmedi). GDD'de yalnızca §14.1/§14.2 satırları değişti. `build_map.py --check`: 0 kırık referans. Hook'un tetiklendiği bu oturumda doğrulandı.

---

## 2026-12-07 — Oyun yalnızca İngilizce

**Neden:** kullanıcı kararı. Oyuncuya görünen her metin İngilizcedir, dil seçeneği yoktur.

- `content.py` §11: `GAME_LANGUAGE`, `UI_STRINGS`, `STORY_STRINGS`, `ACHIEVEMENTS` (31), `GLOSSARY`, `*_EN` sözlükleri ve `game_strings()` eklendi.
- `export_json.py`: `i18n/strings.csv` (`keys,en`, 835 anahtar) ve `achievements.json` üretir. Türkçe harf, boş metin ya da izinsiz sembol görürse **hiçbir dosya yazmadan** durur. `stats.json` yalnızca `{kind, cap}` taşır.
- `build_excel.py`: `Oyun_Metinleri` sayfası eklendi. `crosscheck.py`: 12 dil kontrolü eklendi (toplam 45).
- GDD: §0.2 (kural ve terim sözlüğü), §14.6, §15.6 test 11, §21 (İngilizce metin kataloğu).

---

## 2026-12-07 — Node fiyatı yarım-yukarı yuvarlama

- `content.round_price` artık yarım değerleri yukarı yuvarlıyor (16.5 → 17); Excel `ROUND` ve GDScript `round()` ile aynı.
- Etkilenen tek değer: `naji_mastery_1` L4, 16K → 17K. Simülasyon sonuçları değişmedi.

---

## 2026-12-07 — v2.0 final teslim

- GDD v2.0 (md + docx), Balance v2.0 Excel (16 sayfa, canlı formüller), `godot_data` (şema 2.0) ve test vektörleri teslim edildi.
- Denge donduruldu (6 tohum): Act 1 ≈ 3.2 sa, F200 ≈ 17.3 sa, Endless F999 ≈ +13 sa. Normal Boss için ortalama 1.37 run, en fazla 3. Node alınamadan biten ölüm %0.
- Kullanıcı kararları GDD §18'e işlendi. Ayrıntılı özet `tools/PROGRESS.md`'de.

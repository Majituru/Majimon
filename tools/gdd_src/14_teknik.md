## 14. Teknik Mimari, Kayıt ve Steam

### 14.1. Motor ve Proje Yapısı

- **Motor:** Godot 4.x (4.3+), **GDScript** (karar).
- **Hedef:**
  - Windows, Linux ve Steam Deck; macOS isteğe bağlıdır.
  - Yoğun geç oyunda 1080p'de sabit 60 FPS: ekranda 100+ Monster, 50+ mermi, aktif alan skilleri.
- **Klasör düzeni:**

| Yol | İçerik |
|---|---|
| `res://data/*.json` | Oyun verisi. Elle düzenlenmez; `tools/export_json.py` üretir. |
| `res://autoload/` | Global tekil script'ler (§14.2) |
| `res://scenes/realm/` | Realm (savaş) sahnesi: Hero, ArmySlot, Enemy, Projectile, DamageNumber |
| `res://scenes/ui/` | HUD (Cruise/New Ground şeridi dahil), sağ panel, kart seçimi, Node ağacı, Rebirth, özet |
| `res://scripts/combat/` | `CombatSim.gd`, `StatusEffects.gd`, `BossAI.gd` |
| `res://scripts/systems/` | `Formulas.gd` (statik, §14.2), `CardOffer.gd`, `Spending.gd`, `FusionTable.gd`, `NodeTree.gd`, `NumberFormat.gd` |
| `res://tests/` | GUT/GdUnit testleri ve `test_vectors.json` (§15.6) |
| `res://scripts/systems/dev_saves.gd` | Geliştirici test profilleri (R1, R5/F150, Crown/F201); veriden kurulur, F12 geliştirici menüsünden yüklenir (§12.5) |

### 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar

| Autoload | Sorumluluk | Not |
|---|---|---|
| `GameData` | `data/*.json` dosyalarını açılışta bir kez okur; id → sözlük indeksleri kurar (`node_by_id`, `card_by_id`, `class_by_id`). Salt okunurdur. | Şema sürümü `params.version == "2.0"` değilse hata verir. |
| `Formulas` | §3–§8'deki saf fonksiyonlar: `enemy_floor()`, `hp()`, `dmg()`, `moncoin()`, `nodecoin()`, `is_boss_floor()`, `is_milestone_floor()`, `region_index()`, `M(L)`, `V(L)`, `upgrade_cost()`, `upgrade_cost_bulk()`, `class_units()`, `evolved_units()`, `evolve_cost()`, `fusion_cost()`, `fusion_power_cost()`, `fusion_units()`, `floor_coin_units()`, `top_start_floor()`, `trail_waves()`, `trail_coin_scale()`, `can_afford()` (§15.2). Node fiyatı hesaplanmaz; `nodes.json` → `costs[]` okunur. | **Autoload değildir:** `class_name Formulas` + yalnızca `static func`; her yerden `Formulas.hp(F)` ile çağrılır. (Godot 4'te aynı adlı autoload ve `class_name` "hides an autoload singleton" hatası verir.) `test_vectors.json` ile birebir doğrulanır. |
| `StatSystem` | Kaynaklardan (Node, kart, pasif, Rebirth, Eternal Power) stat toplar; §3.6 kuralını uygular. `mult(stat)`, `add(stat)`. | Her kaynak değişiminde "kirli" işaretlenir; bir sonraki sorguda yeniden hesaplanır. |
| `Profile` | Kalıcı durum: Node seviyeleri, NC/MC/RC, Rebirth, Rebirth Node'ları, kesilen Boss'lar (Rekor Boss bunlardan hesaplanır), Fusion koleksiyonu, Endless rekoru, Ascension, Eternal Power, otomasyon anahtarları ve harcama kuralları (`automation`), ayarlar, şablonlar. | Tek doğruluk kaynağı; `SaveManager` bunu yazar. |
| `RunManager` | Bir run'ın durum makinesi (§15.5): başlangıç katı (altı atlanır) → Cruise katları (Boss Pass) → New Ground katları (tek canavar akışı) → Boss → … → bitiş. Her 10 katta `pending_cards` 1 artar; kart seçimi oyun durumundan bağımsız bir katmandır (Select Card). MonCoin, ordu, kartlar, `card_rng`. | Run durumu `RunState` nesnesinde tutulur. |
| `SaveManager` | Atomik kayıt, yedek, sürüm göçü (§14.3). | |
| `EventBus` | Sinyaller: `enemy_killed`, `fight_cleared`, `floor_cleared`, `boss_killed`, `run_ended`, `currency_changed`, `card_earned`, `card_offered`, `card_picked`, `rebirth_done`. | UI yalnızca sinyal dinler; oyun mantığı UI'ya bağımlı değildir. |
| `RNG` | `RandomNumberGenerator` örnekleri: `combat_rng` (kritik, Lucky Drop), `card_rng` (teklifler), `twin_rng` (Twin Evolution). Run başında profil tohumundan türetilir. | Durumlar (`state`) kayda yazılır. |

### 14.3. Kayıt Sistemi

- **Dosya:** `user://save_0.json` ve yedeği `user://save_0.bak`. Profil yuvası 3'tür (0–2).
- **Kayıt silme (kullanıcı kararı 12 Aralık 2026):** Ana Menü'deki profil seçicide dolu her yuvanın yanında çöp kutusu düğmesi vardır (`ui.menu.delete_save`). İlk tıklama düğmeyi kırmızı yapar ve "Click again to delete — this cannot be undone" yazar; 3 sn içindeki ikinci tıklama yuvanın `.json`, `.bak` ve `.tmp` dosyalarını siler (`SaveManager.delete_slot`). Etkin yuva silinirse yeni bir profil olarak yeniden başlar (bekleyen run da gider). Ayarlar ve Steam başarımları yuvaya bağlı değildir, kalır.
- **Denge günlüğü (test telemetrisi, kullanıcı isteği 12 Aralık 2026):** `Telemetry` autoload'u her oyun açılışında `user://telemetry/balance_log_<YYYYMMDD_HHMMSS>.csv` dosyasını açar (eski dosyalar ezilmez), run, kat, bölge, Boss, ölüm nedeni, 5 sn'lik coin özeti ve Node alım / açılma satırlarını yazar ve her satırdan sonra diske boşaltır; her run sonunda `run_summary_<YYYYMMDD_HHMMSS>.csv` yazar. Her dosyanın aynı adlı, aynı içerikli kopyası `~/Documents/Majimon_Telemetry/` klasörüne de yazılır (klasör yoksa açılır). F9 günlüğün tam yolunu ekranda gösterir. Günlük yalnızca dinler: oyun mantığını, dengeyi ve davranışı değiştirmez. Test sahnesi günlük yazmaz.
- **Test tıklayıcısı (yalnızca test, kullanıcı isteği 12 Aralık 2026):** `TestClicker` autoload'u yalnızca debug sürümünde çalışır, açılışta kapalıdır. F10 açar / kapatır; `[` hızı düşürür, `]` yükseltir (4 / 6 / 8 tık / sn, varsayılan 4; macOS F11'i aldığı için, kullanıcı isteği 12 Aralık 2026 (2)); F11 de hızı döndürür; açıkken "TEST CLICKER: N CPS" etiketi görünür. Run sürerken kahramana en yakın canavara, gerçek fare tıklamasının dünya görünümüne giren yolundan tıklar (aynı isabet, aynı hasar, aynı tıklama tavanı, ek bonus yok). Node almaz, kart seçmez, Revive'a basmaz, menüye dokunmaz; duraklamada, Card Pick'te ve kılavuz açıkken bekler. Denge günlüğüne `test_clicker_on` / `test_clicker_off` (ayrıntı = hız) yazar. Oyun kuralı ve denge değişmez (TECHNICAL §4.24).
- **Atomik yazma:**
  1. Kayıt `save_0.tmp` dosyasına yazılır ve kapatılır.
  2. Eski `save_0.json` dosyasının adı `save_0.bak` olarak değiştirilir.
  3. `save_0.tmp` dosyasının adı `save_0.json` olarak değiştirilir.
  4. Okumada JSON ayrıştırılamazsa `.bak` yüklenir.
- **Biçim:** JSON, UTF-8. Float'lar `"%.17g"` hassasiyetiyle yazılır (Godot `JSON.stringify(data, "", true, true)`, `full_precision = true`). MC, RC, seviye ve kat değerleri int'tir.
- **Tetikleyiciler:** her kat geçişi, Boss ödülü, kart hakkının doğması, kart teklifinin oluşması ve seçimi, Node/Rebirth alımı, şablon değişimi, run sonu ve oyundan çıkış.
- **Run ortasında çıkış (karar: "kat başından devam"):**
  - Her kat başında `floor_snapshot` alınır. Snapshot şunları içerir: kat, MonCoin, ordu ve formlar, Upgrade seviyeleri, kartlar, can, Second Wind durumu, RNG durumları.
  - O katta kazanılan NodeCoin ve MutateCoin **anında** profile yazılır ve kaybolmaz.
  - Oyuna dönüşte run, `floor_snapshot`'tan, yani o katın başından (akışın ilk canavarından) devam eder. Kısmi kattaki MonCoin snapshot değerine döner; tekrar kazanılır.
  - Kayıtta run varken Ana Menü'deki altın buton `Continue` olur (`ui.menu.continue`, altında kat bilgisi). Yeni run yine yalnızca Revive ile başlar; sürmekte olan run Retreat ile bitirilir.
  - NodeCoin'in kısmi katta ikinci kez kazanılmasını önlemek için snapshot'ta `nc_floor_earned_at_snapshot` tutulur. Aynı kat tekrar oynanırken o katın NC'si yalnızca bu değeri **aşan** kısım kadar eklenir.
- **Bekleyen kart hakları ve teklif:**
  - `pending_cards = [kazanıldığı kat, …]` run kaydında tutulur; floor_snapshot'a da girer. Kat başından devam edildiğinde haklar kaybolmaz ve iki kez verilmez.
  - Teklif, hak ilk kez gösterildiğinde oluşur: `pending_offer = {kat, kartlar, kalan_reroll, double_card_pending}` ve `card_rng` durumu kaydedilir. "Later" ile kapatılıp açılınca aynı teklif gelir.
  - Dönüşte aynı teklif gösterilir. Ödül bir kez verilir; çıkış ücretsiz reroll üretmez (inceleme s.8).
- **Boss ödülü:** MC ve coin'ler Boss öldüğü anda profile/run'a yazılır ve `boss_killed_cycle` işaretlenir. Aynı Boss'un MC'si bu döngüde ikinci kez verilmez.
- **Sürüm göçü:** kayıtta `save_version` vardır. `SaveManager.migrate(data)` sürüm sürüm yükseltir.

**Kayıt şeması (özet):**

```json
{
  "save_version": 1, "game_version": "2.0.0", "profile_seed": 123456789,
  "currencies": {"nc": 0.0, "mc": 0, "rc": 0, "rc_earned": 0},
  "nodes": {"awakening": 1, "sharp_click_1": 3},
  "templates": [{"name": "Crit", "nodes": {"crit_chance_1": 5}}, null, null, null, null],
  "rebirths": 0, "rb_nodes": ["rb_elemental_fusion"], "eternal_power": 0,
  "boss_killed_cycle": [10, 20], "boss_killed_ever": [10, 20], "cycle_cleared": 20,
  "cycle_best": 27, "crown": false, "relic": false,
  "endless": {"record": 200, "rewarded": 200, "ascension": 0, "eternity_complete": false},
  "fusion_collection": ["fire+air"], "fusion_favorites": ["fire+air"],
  "automation": {"upgrades": true, "units": true, "cards": true, "fusion_reserve": 0.0, "exclude": []},
  "settings": {"window_mode": "fullscreen", "numbers": "short", "dmg_numbers": "all", "vfx": "full",
               "skip_seen_cutscenes": true, "audio": {"master": 0.8, "music": 0.6, "sfx": 0.7},
               "keys": {"tab_upgrade": "1", "tab_majimon": "2", "tab_fusion": "3", "pause": "Space",
                        "revive": "R", "select_card": "K"}},
  "stats": {"runs": 12, "play_seconds": 10234.5, "kills": 48211, "evolves": 3, "fusions_made": 0,
            "cards_picked": 9, "mythic_cards": 0, "best_boss_kill_seconds": 14.2, "best_run_blitz_floors": 40},
  "achievements": ["first_steps", "awakening", "first_boss"],
  "run": null
}
```

`run` alanı run sürerken `floor_snapshot`, `pending_offer`, `record_boss` (run başındaki Rekor Boss), `blitz_floors`, `pending_cards` (bekleyen kart hakları) ve RNG durumlarını taşır. Run bitince `null` olur.

### 14.4. Sayı Hassasiyeti ve Biçim

- **Tür kuralları:**
  - Para, HP ve hasar: `float` (64-bit).
  - MC, RC, seviye, kat, Ascension, sayaçlar: `int` (64-bit).
- **En büyük değerler:** F999'da coin ~10^105, Upgrade fiyatı ~10^102, düşman HP'si ~10^51. 64-bit float sınırı ~1.8 × 10^308 olduğundan BigNumber sınıfı **gerekmez**.
- **Satın alma karşılaştırması:** `bakiye >= fiyat * (1.0 - 1e-9)`. Satın alımdan sonra `bakiye = max(0.0, bakiye - fiyat)`.
- **Biçimlendirme (`NumberFormat.gd`):** §12.3 kuralları. Örnekler:
  - 999 → "999"
  - 1 234 → "1.23K"
  - 12 345 678 → "12.3M"
  - 1.0e33 → "1.00Dc"
  - 1.25e36 → "1.25e36"
- **Excel uyumu:** Excel 15 anlamlı basamakla hesaplar. Balance dosyasındaki büyük değerler yalnızca inceleme amaçlıdır; oyun JSON'daki parametrelerle kendi hesabını yapar.

### 14.5. Performans

- **Object pooling:** düşmanlar, mermiler, hasar sayıları ve partiküller havuzdan gelir. Varsayılan havuz boyutları: düşman 64, mermi 128, sayı 96, partikül 256.
- **Toplu hasar sayıları:** aynı karede aynı düşmana gelen vuruşlar tek sayıda toplanır. Ayar "Sadece kritik" ise kritik olmayanlar çizilmez.
- **Savaş mantığı ayrıdır:** savaş hesabı `_physics_process` içinde sabit 60 Hz adımla yapılır; görsel ara değerleme `_process` ile yapılır. Hızlandırma (×2/×4) yalnızca adım sayısını artırır.
- **Ses kısıtlama:** ses başına kopya sınırı ve bekleme, savaş dokusu en çok 7, toplam en çok 14 ses, öncelikle çalma, savaş dokusunda ±%5–10 perde (§13.3; `Audio`).

### 14.6. Steam ve Yerelleştirme

- **Steamworks Entegrasyonu:**
- **Steam Cloud:** Kayıt dosyalarının cihazlar arası otomatik senkronizasyonu.
- **Steam Başarımları (Achievements):** 31 başarım; İngilizce adları ve koşulları §21.6'dadır (ör. Evolution, Elemental Fusion, Master of Elements, Hearthwood Saved, Tenfold, Crown of Eternity, Mythic Draw, Legion).
- **Steam Deck / Çözünürlük Desteği:** 16:9 ve 16:10 (1280×800) uyumlu ölçeklenebilir UI, trackpad/fare tam desteği.
- **Yerelleştirme (Localization):** Tüm metinler anahtar-değer (localization key) tablolarıyla yönetilir; oyun yalnızca **İngilizce** yayınlanır (v2.0 kullanıcı kararı, §0.2). Anahtar tablosu korunur; metin koda gömülmez.

- **GodotSteam:** GDExtension sürümü kullanılır (`addons/godotsteam`). Steam yoksa (geliştirme, itch build) `SteamBridge.gd` sessizce devre dışı kalır.
- **Steam Cloud:** `user://save_*.json` ve `.bak` dosyaları senkronlanır.
- **Dil: yalnızca İngilizce** (kullanıcı kararı, §0.2):
  - `res://i18n/strings.csv` tek dil sütunu taşır: başlık satırı `keys,en`. Godot bunu `TranslationServer`'a "en" çevirisi olarak içe aktarır.
  - Proje ayarları: `internationalization/locale/fallback = "en"`; açılışta `TranslationServer.set_locale("en")`. Oyunda dil seçeneği yoktur.
  - Anahtarlar: `ui.*`, `story.*`, `node.<id>.name/desc`, `rb.<id>.name/desc`, `card.<id>.name/desc`, `class.<id>.*`, `region.<idx>.*`, `fusion.<a+b>.*`, `boss_ability.<id>.name/desc`, `passive.<el>.text`, `upgrade.<id>.name`, `role.<id>.name`, `element.<id>.name`, `rarity.<id>.name`, `ach.<id>.name/desc`.
  - Her `Label`/`Button` metni `tr(anahtar)` ile atanır; değişkenli metinler `tr(anahtar).format({"floor": 12})` ile doldurulur. `.gd` ve `.tscn` içinde oyuncuya görünen sabit metin yoktur (yalnızca geliştirici menüsü hariç).
  - `export_json.py` metinleri `content.py`'den bu CSV'ye yazar; Türkçe tasarım alanları aktarılmaz.
- **Steam:** mağaza sayfası, başarım adları ve açıklamaları İngilizcedir. Başarım API adları `ACH_<ID>` biçimindedir (`achievements.json`, §21.6).

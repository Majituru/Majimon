## 15. Godot Uygulama Rehberi

Bu bölüm, oyunu Godot'ta yazarken sırayla izlenecek tariftir. Sayılar her zaman `GameData`'dan okunur; aşağıdaki kodlarda sabit sayı yoktur.

### 15.1. Veri Dosyaları (`res://data/`)

Dosyalar proje klasöründe `godot_data/` altında üretilir ve Godot projesine kopyalanır (yerleşim: `godot_data/README.md`). Metinler JSON'da değil `i18n/strings.csv`'dedir; JSON yalnızca id ve sayı taşır (`name` alanları yalnızca geliştirici kolaylığı içindir).

| Dosya | İçerik | Ana alanlar |
|---|---|---|
| `params.json` | Tüm global parametreler (§0'daki `P:` değerleri) | `version`, `hp_base`, `hp_growth`, … |
| `enemy_roles.json` | 5 rol + kat deseni + açılış katları | `roles{front:{hp,dmg,interval,speed,stop,resist,coin,ranged}}`, `wave_pattern[10]`, `role_unlock_floor{}` |
| `regions.json` | 20 bölge | `idx, act, name, theme, element, advantage, monsters[{role,name}], boss_kit[]` |
| `boss_abilities.json` | 10 yetenek şablonu | `cd, dmg_mult, hits, duration, resist_add, regen_pct, adds, phase_hp` |
| `classes.json` | 9 sınıf, temel + Evolved statlar | §4.1 tablosundaki tüm alanlar |
| `passives.json` | 8 pasif | `stat, base` |
| `upgrade_lines.json` | 4 Upgrade satırı türü | `base_cost, kind` |
| `nodes.json` | {{X:node_count}} Node | `id, branch, tier, d, l, grid, parent, max_lv, currency, costs[], level_tf[], effects[[stat,value]], unlocks[], sealed_until_rebirth` |
| `rebirth_nodes.json` | 18 kayıt (16 RC + Crown + Eternal Power) | `id, path, cost, parent, special_cost, repeatable` |
| `cards.json` | 42 kart + nadirlik ağırlıkları | `cards[{id,rarity,req,max_stack,effects}]`, `rarity_weights`, `luck1_delta`, `luck2_delta`, `mythic_awakening_mult` |
| `fusions.json` | 28 tarif | `id` (`"fire+air"`, kayıttaki `fusion_collection` anahtarı), `a, b, name, theme, skill` |
| `stats.json` | Stat sözlüğü (StatSystem; açıklamalar GDD §3'te) | `stat: {kind, cap}` |
| `achievements.json` | 31 Steam başarımı | `id, steam_api_name, condition` (metinler `ach.<id>.*`) |
| `i18n/strings.csv` | Oyundaki tüm İngilizce metinler (§21) → `res://i18n/` | `keys,en` |
| `test_vectors.json` | Formül doğrulama girdileri ve beklenen çıktılar (§15.6); `res://tests/` altına konur | `version, tolerance_rel, vectors[{fn, args, expect}]` |

**Godot JSON tuzağı:** `JSON.parse_string()` tüm sayıları **float** döndürür. `GameData` yüklerken int alanlarını (`max_lv`, `cost` (RC), `max_stack`, `idx`, `d`, `l`, `adds`, `hits`) `int()` ile çevirir.

### 15.2. Çekirdek Formüller (`Formulas.gd`)

```gdscript
class_name Formulas
# Tum sayilar GameData.P (params.json) uzerinden gelir.

static func enemy_floor(F: int, asc: int) -> int:
    var P := GameData.P
    if F > int(P.act2_last_floor):
        return max(int(P.act2_last_floor) + 1, F - int(P.endless_asc_floors) * asc)
    return F

static func hp(F: int, asc: int = 0) -> float:
    var P := GameData.P
    return P.hp_base * pow(P.hp_growth, enemy_floor(F, asc) - 1)

static func dmg(F: int, asc: int = 0) -> float:
    var P := GameData.P
    var A := int(P.act2_last_floor)
    if F > A:
        return P.dmg_base * pow(P.dmg_growth, A - 1) * pow(P.endless_dmg_growth, enemy_floor(F, asc) - A)
    return P.dmg_base * pow(P.dmg_growth, F - 1)

static func moncoin(F: int) -> float:          # gercek kat, carpansiz
    return GameData.P.moncoin_base * pow(GameData.P.moncoin_growth, F - 1)

static func nodecoin(F: int, overflow: bool) -> float:
    var g: float = GameData.P.nodecoin_growth_overflow if overflow else GameData.P.nodecoin_growth
    return GameData.P.nodecoin_base * pow(g, F - 1)

static func is_boss_floor(F: int) -> bool:
    return F % int(GameData.P.boss_every) == 0 or F == int(GameData.P.endless_last_floor)

static func is_milestone_floor(F: int) -> bool:
    return F % int(GameData.P.milestone_every) == 0 or F == int(GameData.P.endless_last_floor)

static func region_index(F: int) -> int:        # 1..20, Endless'ta dongusel
    return ((F - 1) / 10) % 20 + 1

static func M(L: int) -> float:                 # Upgrade hasar egrisi (surekli us)
    return (1.0 + GameData.P.upg_dmg_linear * L) * pow(GameData.P.upg_dmg_step, L / 10.0)

static func V(L: int) -> float:                 # Hero Vitality
    return (1.0 + GameData.P.upg_hp_linear * L) * pow(GameData.P.upg_hp_step, L / 10.0)

static func upgrade_cost(base_cost: float, L: int) -> float:
    return base_cost * pow(GameData.P.upgrade_cost_growth, L)

static func upgrade_cost_bulk(base_cost: float, L: int, n: int) -> float:   # x10 / Max
    var g: float = GameData.P.upgrade_cost_growth
    return base_cost * pow(g, L) * (pow(g, n) - 1.0) / (g - 1.0)

static func unit_cost(k: int) -> float:
    return GameData.P.unit_cost_base * pow(GameData.P.unit_cost_growth, k) * pow(GameData.P.unit_cost_accel, k * k)

static func floor_slots(density: int) -> int:   # katin canavar yuvasi (dalga yok: kat tek akistir)
    return int(GameData.P.floor_slots) + int(GameData.P.density_slots) * density

static func floor_coin_units(density: int, F: int, count: int = -1) -> float:   # ilk `count` yuvanin Front-esdeger coin birimi
    var tot := 0.0
    var n := floor_slots(density) if count < 0 else mini(count, floor_slots(density))
    for i in n:
        var role: String = GameData.wave_pattern[(3 * i) % 10]
        if F < GameData.role_unlock_floor[role]:
            role = "front"
        var cnt := int(GameData.P.swarm_group_size) if role == "swarm" else 1
        tot += GameData.roles[role].coin * cnt
    return tot

static func map_spawn_distance(F: int) -> float:   # haritanin dogus mesafesi, bolge basina buyur
    return minf(GameData.P.map_spawn_max_px, GameData.P.map_spawn_base_px + GameData.P.map_spawn_step_px * (region_number(F) - 1))

static func map_cap(F: int) -> int:   # sahnede ayni anda en cok bu kadar govde; fazlasi kapida bekler
    return int(minf(GameData.P.map_cap_max, GameData.P.map_cap_base + GameData.P.map_cap_step * (region_number(F) - 1)))

static func map_speed_mult(F: int) -> float:   # canavar her haritayi ayni surede gecer
    return map_spawn_distance(F) / GameData.P.map_spawn_base_px

static func group_size(F: int, n_slots: int) -> int:   # kalabalik akis: ceil(yuva / floor_groups), ilk katlarda kucuk
    return maxi(1, mini((n_slots + GameData.P.floor_groups - 1) / GameData.P.floor_groups, GameData.P.group_first + F - 1))

static func slot_spawn_s(i: int, F: int, n_slots: int) -> float:   # grup k, k x group_every_s'de; Suru grubun arkasindan
    var g := group_size(F, n_slots)
    var t0 := float(i / g) * GameData.P.group_every_s
    if slot_role(i, F) == "swarm":
        return t0 + GameData.P.group_spread_s + GameData.P.swarm_delay_s
    return t0 + float(i % g) * GameData.P.group_spread_s / g

static func top_start_floor(record_boss: int) -> int:   # en yuksek baslangic: bitmis en yuksek bolgenin ilk kati
    var every := int(GameData.P.boss_every)
    return maxi(1, (record_boss / every - 1) * every + 1)

static func trail_count(slots: int, trail_thin: float) -> int:   # Cruise katinin canavar yuvasi (yarim yukari)
    var thin := clampf(trail_thin, 0.0, GameData.P.trail_thin_cap)
    return maxi(1, int(floor(slots * (1.0 - thin) + 0.5 + 1e-9)))

static func trail_coin_scale(density: int, F: int, count: int) -> float:   # katin toplam coin'i korunur
    if count >= floor_slots(density):
        return 1.0
    return floor_coin_units(density, F) / floor_coin_units(density, F, count)

static func can_afford(balance: float, price: float) -> bool:
    return balance >= price * (1.0 - 1e-9)
```

**Node fiyatı** JSON'da her seviye için hazırdır (`costs[L-1]`). Oyun fiyat üretmez, yalnızca okur.

### 15.3. StatSystem

```gdscript
# StatSystem.gd (autoload)
var _src := {}      # "pct" statlar: stat -> {kaynak_id: toplam}
var _add := {}      # "add"/"count"/"flag": stat -> toplam

func rebuild(profile, run) -> void:
    _src.clear(); _add.clear()
    for id in profile.nodes:                         # her Node = bir kaynak
        var n = GameData.node_by_id[id]
        for e in n.effects:
            put("node:" + id, e[0], e[1] * profile.nodes[id])
    for id in profile.rb_nodes:                      # Rebirth Node'lari (bayraklar)
        pass                                         # etkileri RunManager/Formulas icinde dogrudan okunur
    if profile.eternal_power > 0:
        put("eternal", "dmg_all_pct", 0.10 * profile.eternal_power)
        put("eternal", "hero_hp_pct", 0.10 * profile.eternal_power)
    if run:
        for id in run.cards:                         # her kart = bir kaynak, yiginlar toplanir
            for e in GameData.card_by_id[id].effects:
                put("card:" + id, e[0], e[1] * run.cards[id])
        for el in run.active_passives():             # §4.4
            put("passive:" + el, GameData.passives[el].stat, run.passive_value(el))

func put(source: String, stat: String, v: float) -> void:
    # "class_dmg_pct:fire+air" -> iki ayri stat
    var parts := stat.split(":")
    if parts.size() == 2 and "+" in parts[1]:
        for c in parts[1].split("+"):
            put(source, parts[0] + ":" + c, v)
        return
    var base := parts[0]
    if GameData.stats[base].kind == "pct":
        if not _src.has(stat): _src[stat] = {}
        _src[stat][source] = _src[stat].get(source, 0.0) + v
    else:
        _add[stat] = _add.get(stat, 0.0) + v

func mult(stat: String) -> float:
    var m := 1.0
    for v in _src.get(stat, {}).values():
        m *= max(0.0, 1.0 + v)
    return m

func add(stat: String) -> float:
    var v: float = _add.get(stat, 0.0)
    var cap = GameData.stats[stat.split(":")[0]].cap
    return v if cap == null else min(v, cap)    # Endless tavanlari ayrica (§8.1)
```

### 15.4. Savaş Döngüsü (sabit 60 Hz)

Her `_physics_process(delta)` adımında `RunManager.combat_step(dt)` şu **sabit sırayla** çalışır:

1. **Doğuş:** zamanı gelen yuvalar doğar (`Formulas.slot_spawn_s`: gruplar hâlinde). Sahnede canlı düşman yoksa bekleyen akışın hepsi öne çekilir, sıradaki grup hemen gelir (hızlı doğma kuralı). Sahnedeki gövde sayısı harita kapasitesini (`Formulas.map_cap`) aşarsa en yeni gövdeler kapıda bekler; sahneye giren gövde en boş şeridi alır (§2.3).
2. **Hareket:** düşmanlar `stop` mesafesine kadar yürür (`speed × Π(1+enemy_speed_pct)`). Durum etkilerinin yavaşlatma ve sabitleme kuralları uygulanır.
3. **Hedef sıralaması:** aktif düşmanlar ana karaktere uzaklığa göre sıralanır (§3.1).
4. **Mouse:** bekleme süresi dolduysa (manuel tık veya Auto-Strike) imleç alanındaki tüm düşmanlara vuruş (§3.7).
5. **Majimon:** her form kendi saldırı zamanlayıcısıyla vurur; skill zamanlayıcıları dolduysa skill kullanılır.
6. **Durum etkileri:** DoT tikleri, Mark/Shred süreleri, Boss yenilenmesi.
7. **Ölümler:** canı ≤ 0 olanlar ölür. Execute kontrolü yapılır. Coin'ler eklenir (`EventBus.enemy_killed`).
8. **Öfke çarpanı:** kat veya Boss süresine göre hesaplanır (§3.4).
9. **Düşman saldırıları:** zamanlayıcısı dolan ve menzilde olan düşmanlar vurur (§3.5 hasar formülü).
10. **Can:** önce yenilenme (tavanlı), sonra alınan hasar uygulanır. Can ≤ 0 ise Second Wind kontrol edilir, yoksa ölüm.
11. **Kat sonu:** akışın bütün canavarları kesildiyse `fight_cleared` sinyali verilir; sandık ve tüccar gelir, sonra Boss, Boss Pass ya da kat geçişi başlar.

> Simülatör aynı sırayı 0.1 sn adımla yaklaşık hesaplar (`tools/sim.py::fight`): temel saldırılar DPS akışıdır, Majimon yetenekleri oyundaki sayaçla patlama olarak atılır (§16.7). Godot, vuruşları ayrık olaylar olarak uygular. Aynı mesafedeki canavarlar akış sırasıyla hedeflenir (sim'in kararlı sıralaması, `CombatSim.active`). Şeritteki sıra farkı ve Sürü aralığı yalnızca görüntüdür. İki modelin ortalama sonucu aynı olmalıdır; sapma §15.6'daki test 7 ile ölçülür.

### 15.5. Run Akışı (`RunManager` durum makinesi)

```
IDLE → START (başlangıç katı S ≤ top_start_floor(cycle_cleared); F1 … S−1 atlanır: coin yok, kart hakları ve Boss Pass sayacı;
              Head Start MonCoin'i) → [harcanacak coin / kart varsa] PREP (Revive durağı, Start Floor)
     → FIGHT (katin tek canavar akisi; [F ≤ B] Cruise: trail_count yuva, coin × trail_coin_scale)
     → [Boss katı] (F ≤ B ise BOSS_PASS → ödüller | değilse BOSS → BOSS_REWARD → F100 kapısı (R0) / Crown ise END; Act 2 kapı Boss'u hak biriktirir, run sürer)
     → [F % 10 == 0] pending_cards += 1 (card_earned sinyali; ekran açılmaz)
     → FLOOR_TRANSITION (Cruise {{P:cruise_floor_transition_s}} / normal {{P:floor_transition_s}} sn, Swift March {{P:swift_march_transition_s}} sn; Overrun katında yok; otomatik kayıt, snapshot) → ...
     → END (ölüm | Stamina 0 ("exhausted") | Retreat → SUMMARY; kapı → [ilk kez: Act 1 ara sahnesi] → REBIRTH_SCREEN; Crown → final ara sahnesi; F999)
     → NODE_SCREEN → IDLE
```

- **Prolog:** ayrı bir durum değildir. `profile.prologue_done` yanlışken ilk Revive önce ara sahneyi oynatır, sonra sıradan bir run başlatır (§6.2). NodeCoin yalnızca kesimle gelir (ilk run'ın Root garantisi 12 Aralık 2026'da kalktı).
- **Stamina:** her savaş adımının başında `RunManager._stamina_tick` çalışır: FIGHT, BOSS ve FLOOR_TRANSITION durumlarında `Formulas.stamina_drain(F) × stamina_drain_mult` kadar azaltır; PREP'te ve Overrun katında azaltmaz. 0'da run `exhausted` nedeniyle biter. Boss kesimi ve Boss Pass Stamina'yı doldurmaz (12 Aralık 2026 (3), §2.6). Max Stamina `Formulas.stamina_steps(Profile.record_boss())` basamağını kullanır; `refresh_max_stamina` Max Stamina büyüdüğünde mevcut Stamina'ya farkı ekler (Boss kesimi, tüccar malı, Node).
- **Tam sayılar:** vuruş, düşüm ve alınan hasar `CombatSim.whole` (`Formulas.roll_int`, `RNG.combat_rng`) ile tam sayıya çevrilir; DoT, yenilenme ve iyileşme birikimli uygulanır (§3.9).
- **Auto-Pick Cards:** `profile.automation.cards` açık ve Node alınmışsa `RunManager` hak doğduğu anda `CardOffer.generate()` + `CardOffer.auto_pick()` çağırır; `CardPicker` açılmaz, oyun durmaz, `card_offered` ve `card_picked` sinyalleri yine verilir. Anahtar açıldığında bekleyen haklar aynı yoldan sırayla işlenir.
- **Kart seçimi (durum makinesinin dışında):** `CardPicker` bir arayüz katmanıdır. Oyuncu Select Card'a (ya da `K`'ye) basınca `RunManager.card_open = true` olur ve savaş adımları durur (arayüz çalışmaya devam eder). `card_floors[0]` için teklif yoksa üretilir (`card_offered`), seçim yapılınca kart run'a eklenir (`card_picked`) ve sıradaki hak gösterilir. "Later" ya da son hak seçilince oyun devam eder. Run hangi durumda olursa olsun (Revive durağı, kat savaşı, Boss) açılabilir; END'de kalan haklar `cards_unpicked` olarak özete yazılır.
- **BOSS_PASS sırası:** coin'ler eklenir → Endless ise Ascension yükü → can + Max HP'nin {{P:boss_kill_heal_pct}}'i (en çok Max HP; 13 Aralık 2026 (4)). MC ve RC verilmez (ilk kesimde alınmıştı).
- **BOSS_REWARD sırası:**
  1. Coin'ler eklenir.
  2. MC verilir (döngüde ilk kesimse).
  3. Endless ise RC ve Ascension yükü işlenir.
  4. Can, Max HP'nin {{P:boss_kill_heal_pct}}'i kadar artar, en çok Max HP (13 Aralık 2026 (4); önceden %100).
  5. Rekor Boss güncellenir (`boss_killed_cycle`).
  6. Kat temizlendiği için kart hakkı doğar (her 10 katta; Boss'tan bağımsız kural).

### 15.6. Prototip Ölçümleri ve Kabul Testleri

**A. Birim testleri (`tests/test_formulas.gd`):** `test_vectors.json` içindeki her girdi `Formulas` fonksiyonuna verilir ve sonuç beklenen değerle `abs(a−b) ≤ 1e-9 × max(1, |b|)` toleransıyla karşılaştırılır. Vektörler `tools/export_json.py` tarafından simülatörün kendi fonksiyonlarından üretilir. Godot ve simülasyon bu yüzden **aynı sayıyı** vermek zorundadır.

**B. Senaryo testleri (inceleme s.9'dan):**

| # | Senaryo | Geçiş ölçütü |
|---|---|---|
| 1 | İlk run ve Root | Yeni profilde ilk run F1'den sıradan bir run olarak başlar ve Node'suz Stamina ile ~{{P:stamina_base}} sn'de biter ("exhausted"). Root 1 NC'dir; sıfır kesimli run NodeCoin vermez. Endurance II, Endurance I'in 1 seviyesiyle açılır ama fiyatı ilk run'ın NodeCoin'inin çok üstünde ve Endurance I'in 4. seviyesinden pahalıdır (kilit yok, fiyat sıralar). Root sonrası dallar görünür. |
| 1b | Stamina | Tüketim kat savaşında, Boss savaşında ve kat geçişinde işler; Revive durağında ve Overrun katında durur. Boss kesimi ve Boss Pass Stamina'yı doldurmaz; Max Stamina büyüyünce Stamina farkı kadar artar. Bölge 2'de tüketim bölge 1'in {{P:stamina_drain_r2}} katıdır. |
| 1c | Tam sayılar | Bir run boyunca ana karakterin canı, alınan vuruşlar, MonCoin ve NodeCoin tam sayı kalır; {{P:coin_round_below}} altındaki fiyatlar tam sayıdır (§3.9). |
| 2 | F10 zafer / yenilgi | Boss'a 0 kartla girilir; zaferde 1 kart hakkı doğar ve seçim ekranı kendiliğinden açılmaz. Yenilgide Boss ödülü ve kart hakkı 0'dır. Aynı döngüde ikinci kesim MC vermez, kart hakkı verir. |
| 3 | Momentum Climb | Rekor Boss F50 ile Revive F41'de başlar ve Revive durağında bekler (düşman yok, Stamina azalmaz); seçenekler F1, F11, F21, F31, F41; F1 … F40 oynanmaz ve coin vermez (NodeCoin değişmez), 4 Boss Pass ve 4 kart hakkı gelir, MonCoin yalnızca Head Start'tan gelir; Remembered Path'in Boss'ları başlangıç açmaz; durak kaydedilip yeniden açılınca hiçbir şey iki kez ödenmez; Start Floor F41'i (Cruise) başlatır; seçilen başlangıç F11 yalnızca F1–10'u atlar; bölge ortası (F45) sunulmaz; Head Start'sız run da bitirilmiş bölgeden başlar (yalnızca parası yoktur); Head Start 2 iki katlık F1 MonCoin'i verir; Auto Floor Start durağı kendiliğinden bitirir. Trail Memory 5 ile Cruise katı {{P:floor_slots}} yerine 14 yuvadır ve katın MonCoin toplamı tam katla aynıdır (±1e-9). Ordunun {{P:overrun_s}} sn'de erittiği kat Overrun ile anında düşer ve Stamina harcamaz. |
| 4 | Node fiyatı | Coin Gain I'in bütün seviyeleri tek tek ve toplu alındığında aynı toplamı verir (`costs[]` toplamı). |
| 5 | R1 ve ilk Fusion | Masa açıktır ve malzemeler yeni ordudan gelir. 13 FajiMon ile Evolve sonrası 3 temel + 1 ★ kalır. Fusion, NovajiMon ve iki Evolved'dan birer ★ düşürür. Aynı tarif tekrarlanınca tek Fusion türünün ★'ı artar. |
| 6 | R10 → F200 → Endless RC | F190 kapı Boss'u son Rebirth hakkını verir (run durmaz); F200 ilk Rebirth'ten beri açıktır. F200 Relic'i, Relic de Crown'u açar. F200→F250 ilk ilerleme +5 RC verir. F250'de kayıt yükleme +0, F210 tekrarı +0, F260'ın ilk kesimi +1 RC verir. |
| 7 | Savaş modeli sapması | Sabit bir orduyla F30, F60 ve F100'de dörder tam kat (tek canavar akışı) oynatılır. Yetenek patlamaları kat sonuçlarını zamanlamaya duyarlı yapar; bu yüzden sim'de 4 katın, Godot'ta 8 tohum × 4 katın ortalaması alınır. Godot'taki ortalama kat süresi `sim.py::fight` sonucunun ±%15 içinde olmalıdır. Alınan hasar ±%30 içinde olmalıdır; F100'de bilinen model farkı yüzünden ±%70 (§16.7). Tam sayı vuruşları ve gerçek kontrol süreleri hasar gürültüsünü büyütür; katlar arası Majimon yeniden doldurma süresi senaryoda 2 sn sabittir ve iki tarafta da yetenek sayaçlarını doldurur. Kontrol etkilerinin gerçek etkisi `cc_factor` yaklaşımıyla karşılaştırılır; fark büyükse `ENEMY_ROLES.interval` değil, sınıfların `cc` değerleri güncellenir. |
| 8 | Kart teklifi | Aynı tohumla 10 000 teklif üretilir. Nadirlik frekansları ağırlıkların ±%1 içinde olmalıdır. Kopya teklif ve uygunsuz kart görülmemelidir. |
| 9 | Kayıt | Kart teklifi açıkken ya da "Later" ile kapatılmışken çıkış yapılıp girilir: aynı teklif ve aynı sayıda bekleyen hak gelir. Kat ortasında çıkış yapılıp girilir: kat başından devam edilir ve o katın NC'si iki kez verilmez. |
| 10 | Akış kuralları | Gerçek oyuncu playtest'inde ilk run ~{{P:stamina_base}} sn sürmeli, run'ların %90'ında ≥ 1 Node alınmalı ve tırmanış medyanı ≤ 5 dk olmalıdır. Değilse yalnızca `node_cost_scale` (±0.1), Stamina parametreleri veya Head Start kat sayıları ayarlanır. |
| 11 | Dil (yalnızca İngilizce) | `crosscheck.py` geçer: her anahtar dolu, Türkçe harf yok, yalnızca izinli semboller. Godot'ta `grep` ile `.gd`/`.tscn` dosyalarında oyuncuya görünen sabit metin bulunmaz; eksik anahtar çalışma zamanında anahtarın kendisi olarak görünür ve test bunu yakalar. |
| 12 | Auto-Pick Cards | Teklif [Common, Epic, Rare, Epic] iken ilk Epic alınır; seçim ekranı açılmaz, oyun durmaz. Anahtar kapalıyken 2 hak birikir; anahtar açılınca ikisi de hemen seçilir ve Select Card butonu gizlenir. Reroll hakkı harcanmaz. |

**C. Ölçülecek telemetri (playtest):**

- **Run bazında:** run başına başlangıç/bitiş katı, süre, NC, alınan Node sayısı, ölüm nedeni.
- **Kart bazında:** teklif edilen, seçilen ve o run'daki Boss sonucu (Slay the Spire yaklaşımı: teklif / seçilme / kazanma oranları ayrı izlenir).

### 15.7. Önerilen Kodlama Sırası

1. `GameData` + `Formulas` + birim testleri (test_vectors yeşil olmadan ilerleme yok).
2. Realm sahnesi (görseller yer tutucu şekil, §13 üretim notu): Hero, Mouse, tek düşman rolü, dalga ve kat döngüsü, MonCoin, Mouse Attack / Hero Vitality Upgrade'leri.
3. Ölüm → Özet → Node ekranı (Root + 4 dal, fiyatlar JSON'dan) → Revive (seçilen başlangıç katından) ve Momentum Climb: Rekor Boss, Boss Pass, başlangıç katı, Cruise.
4. Ordu: NajiMon, sınıf Unlock'ları (MC), Evolve, pasifler, harcama algoritması (§5.4).
5. Boss: kit yetenekleri, öfke, kontrol kuralları; kart teklifi ve 42 kart.
6. Kayıt sistemi (§14.3) ve Prolog / FTUE.
7. Rebirth, Fusion, Rebirth ağacı (Act 2).
8. Endless, Ascension, F999.
9. Steam, yerelleştirme, cila.

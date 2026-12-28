## 16. Simülasyon Doğrulaması

### 16.1. Yöntem

`tools/sim.py`, oyunun tüm kurallarını içeren bir oyuncu simülatörüdür:

- kat (tek canavar akışı, harita kapasitesi) ve Boss savaşı (0.1 sn adım);
- harcama algoritması (§5.4);
- kart teklifi (§9.3);
- Node, MC ve RC alım politikası;
- Rebirth, Fusion ve Endless.

`tools/sim_report.py` 6 farklı tohumla (1–6) tam oyunu F200'e kadar oynatır. Ayrıca tohum 1 için Endless'ı F999 Final Boss'una kadar sürdürür. Sonuçlar `tools/sim_results.json` dosyasına yazılır; aşağıdaki tablolar bu dosyadan üretilir.

**Simülasyon oyuncusu** hızlı karar verir ve harcama algoritmasını kusursuz uygular. Gerçek oyuncunun süresi tahminen **×1.3–1.5** olur: menülerde düşünme, ara sahneler, manuel tıklama. Süre hedefleri bu yüzden "simülasyon saati" olarak okunmalıdır. **Run arası süre (Round 56 E, 28 Aralık 2026):** sim her run'ın sonuna bitiş esi + Özet + Node ağacı için 45 sn + alınan Node seviyesi başına 2 sn ekler (en çok 90 sn; `sim.OVERHEAD_*`). Eski değer 10–40 sn idi; denge günlüğündeki gerçek oyunda (12–17 Aralık 2026, 191 ardışık run çifti) bu ara medyan 91 sn (çeyrekler 71–113) ölçüldü, sim hâlâ yaklaşık yarısını sayar.

### 16.2. Kabul Ölçütleri

{{T:sim_summary}}

**Karar notu (8 Aralık 2026, Denge v3):** denge baştan kuruldu (§18): Stamina run saati, tam sayılar, düşük sayılı oyun başı, 1–2 NC'lik ilk Node'lar. Run'lar kısadır (Act 1 medyanı ~{{X:act1_run_len}} dk) ve Act 1 ~{{X:act1_runs}} run sürer; normal bir Boss Act 1'de ortalama ~{{X:act1_boss_runs}} run ister. Önceki "normal Boss ≤ 3 run" ölçütü bu sürümde **geçerli değildir**; yerine "ilk run ~20 sn", "neredeyse her run sonunda Node" ve "tırmanış ≤ 5 dk" ölçütleri kullanılır. Simülasyonda Act 1 ≈ {{X:act1_h}} saat ve F200 ≈ {{X:f200_h}} saattir; gerçek oyuncu ×1.3–1.5 sürer.

### 16.3. Boss Başına Run Sayısı

Her Boss için ölçülen değer: o bölgeye bu Rebirth döngüsünde ilk girişten Boss'un kesildiği run'a kadar geçen run sayısıdır. 6 tohum üzerinden ortalama ve en yüksek değer verilir.

{{T:boss_runs}}

### 16.4. Rebirth Döngüleri

{{T:cycles}}

### 16.5. Endless İlerlemesi (tohum 1)

{{T:endless_progress}}

### 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı)

| Parametre | Şimdi | Etki |
|---|---|---|
| `floor_groups`, `group_every_s` | {{P:floor_groups}} grup; {{P:group_every_s}} sn | Kalabalık akış (§2.3): katın kaç grupta geldiği ve grupların aralığı. Az grup = büyük grup, canavar daha uzun yaşar ve daha çok ulaşır; kısa aralık zayıf orduda grupları üst üste bindirir (baskı). |
| `spawn_jitter`, `group_first` | {{P:spawn_jitter}}; {{P:group_first}} | Gövdenin doğuş zamanının rastgele kayması (yuva aralığının payı; yalnızca oyun) ve ilk katlarda grup penceresinin sınırı (F1'de {{P:group_first}}, kat başına +1; ilk run'ı korur). |
| `map_cap_*`, `map_spawn_*` | {{P:map_cap_base}} + {{P:map_cap_step}}/bölge (en çok {{P:map_cap_max}}); {{P:map_spawn_base_px}} + {{P:map_spawn_step_px}} px/bölge (en çok {{P:map_spawn_max_px}}) | Harita kapasitesi ve doğuş mesafesi (§2.3). Kapasite artınca aynı anda saldıran canavar artar (baskı). Hız haritayla büyüdüğü için (`map_speed_mult`) yürüme süresi her haritada aynıdır. |
| `floor_transition_s` | {{P:floor_transition_s}} sn | Kat geçişi yürüme animasyonu |
| `upgrade_cap_base` | {{P:upgrade_cap_base}} | Sert Upgrade tavanı (Round 47 F): tavandaki satır alınmaz; Upgrade Cap Node'ları yükseltir. Büyütmek run içi alımı uzatır, küçültmek MonCoin'i Evolve aşamalarına iter. |
| `stamina_step_mult`, `stamina_step_max` | ×{{P:stamina_step_mult}}, {{P:stamina_step_max}} | Act 2 / Endless'ta sınır bölgesinin Stamina bütçesi. Tüketim artışından ({{P:stamina_drain_growth}}) büyük seçilirse Act 2 run'ları uzar. |
| `stamina_base`, `stamina_drain_*` | {{P:stamina_base}}; {{P:stamina_drain_base}} / {{P:stamina_drain_r2}} / ×{{P:stamina_drain_growth}} | Run uzunluğunu ve bölge başına gereken Endurance yatırımını belirler (§2.6). |
| `node_cost_scale` | {{P:node_cost_scale}} | +0.1 → tüm Node'lar %26 pahalı. Run sayısını **artırır**; akış kuralı yeniden doğrulanmalıdır. |

### 16.7. Bilinen Yaklaşımlar

- **Kontrol etkileri:** simülasyonda `cc_factor` ile alınan hasar azaltması olarak temsil edilir (§3.8).
- **Mekanik kartlar:** `sim_value` ile yaklaşık stat değerine çevrilir (§9.4).
- **Mouse alanı:** ek hedeflere tam hasar oranıyla, düşman yoğunluğundan bağımsız modellenir.
- **Boss yetenekleri:** ortalama DPS'i değiştirmez (bütçe kuralı, §3.4). Simülasyon yalnızca normal vuruş DPS'ini kullanır.
- **Majimon yetenekleri patlamadır (10 Aralık 2026 (7)):** ordunun hasarının yarıdan fazlası yeteneklerden gelir. Simülasyon onları oyundaki gibi atar: her formun sayacı savaşta işler, bekleme dolunca ilk hedeflerine birden vurur (öldürmeyi aşan pay sıradakine geçer, §3.7) ve sıfırlanır. Sahne boşken ve kat geçişinde sayaç dolu bekler; sayaçlar run boyunca kalır. Güç tablosu (`compute_power`, Godot `Army.expected`) yeteneği ortalama DPS olarak gösterir; savaş ise temel saldırıyı (toplam − yetenek payı) sürekli, yeteneği patlama olarak uygular. Kalabalık akışta canavarlar iki yetenek arasında ana karaktere ulaşır. Yetenekler sürekli sayılsaydı ana karakterin aldığı hasar yarı yarıya eksik görünürdü.

Bu yaklaşımların oyundaki gerçek karşılığı §15.6 test 7 ile ölçülür. Büyük Evolved ordusu ve geniş harita (F100, 10 şerit) Godot'ta sim'den yaklaşık %50–60 fazla hasar alır. Bu bilinen bir model farkıdır, test toleransı orada %70'tir.

### 16.8. Oyuncu Tipi Testi (Denge v3.1)

`tools/playtest.py` aynı oyunu farklı Node alım alışkanlıklarıyla oynatır ({{X:playtest_seeds}} tohum, {{X:playtest_hours}} saat sınırı) ve şunları ölçer: ilk Boss, Act 1 ve Crown süresi; en uzun tıkanma (rekor kat ilerlemeden geçen run ve süre); Node alınamayan run oranı; run içinde alımsız geçen süreler. Sonuçlar `sim_report.py` ile `sim_results.json`'a yazılır.

{{T:playtest}}

**Okuma:**

- **Sıra önemsiz, ihmal önemli.** Planlı, en ucuzu alan ve rastgele alan oyuncu birbirine yakın sürede bitirir: her run'da bir şey alan oyuncu cezalandırılmaz. Tek dala yüklenen ya da yalnızca pahalı Node'u bekleyen oyuncu yavaşlar ama bitirir.
- **Stamina almayan oyuncu Act 1'i bitiremez** (kullanıcı kararı: Stamina Node'u almadan derine gidilemez; Round 56 C'den beri F49'da kalır: tehdit rampası + bölge başında tam tüketim + geç Act 1 tüketim çarpanı. "Her oyuncu tipi Act 1'i bitirir" beklentisi bu tip için geçerli değildir; Endurance her an alınabildiği için çıkmaz değildir, MC kararı 28 Aralık 2026). Özet ekranı bitiş nedenine göre ne alınacağını söyler (`ui.summary.tip_exhausted`, `ui.summary.tip_death`), ipuçları Stamina dalını gösterir.
- **Build yapmayan oyuncu Act 2'yi geçemez** (kullanıcı kararı): element sınıfı ve Evolve açmayan oyuncu ilk Rebirth'lerden sonra duvara toslar.
- **Alımsız süre:** hiçbir oyuncu tipinde run içinde {{X:idle_target_s}} sn'den uzun alımsız dönem kalmadı (yumuşak Upgrade tavanı, §5.2). Planlı oyuncuda en uzun değer {{X:idle_max_s}} sn, en uzun run {{X:run_max_min}} dk'dır (Endless {{X:endless_run_max_min}} dk).
- **En uzun run:** hedef Act 1 ve Endless'ta {{X:run_target_min}} dk, Act 2'de {{X:run_target_act2_min}} dk'dır (karar 9 Aralık 2026). Act 2'de kat sınırı olmadığı için tek run'da 60–80 kat çıkılan büyük tırmanışlar uzar; oyuncu tiplerinde en uzun run {{X:pt_run_max_min}} dk'dır ve bu sürede alımsız dönem yoktur.

**Gerçek motorda karşılaştırma:** aynı test Godot'ta bot ile de oynatılır (`game/tests/run_tests.gd`, `-- --only=playtest --until=crown`): bot yeni profilden başlar, Auto-Strike gibi vurur, harcama algoritmasıyla (§5.4) alır, kartları Auto-Pick kuralıyla seçer, Node'ları politikasına göre alır ve her Rebirth'ü yapar. İlk Boss, Act 1, Crown süreleri ve en uzun alımsız süre simülasyonla karşılaştırılır; fark büyükse önce simülasyon düzeltilir (§15.6).

**Bu testle bulunan ve düzeltilenler (8 Aralık 2026):** sert Upgrade tavanı (Act 2'de 5–40 dk alımsız süre) → yumuşak tavan; Act 2'de etkisiz Stamina (10 katta 23 dakikalık sürünme, 70 dakikalık run) → Rekor Boss basamağı; Endless'ın 2 saatlik ilk run'ı → Ascension tabanı F{{P:endless_enemy_floor_min}} ve {{P:crown_ascension}} başlangıç seviyesi; simülasyonda MutateCoin'in bir run gecikmeyle harcanması ve Sovereign's Decree'nin çift sayılması.

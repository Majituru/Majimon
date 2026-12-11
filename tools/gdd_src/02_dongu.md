## 2. Temel Oynanış Döngüsü ve Oyun Modları

### 2.1. Üç Katmanlı Döngü

| Katman | Akış | Ritim (simülasyon) |
|---|---|---|
| Mikro (savaş) | Sağdan gelen canavar akışına Mouse ve Majimon ordusuyla saldır. MonCoin ve NodeCoin topla. Sağ panelden Upgrade, Majimon, Evolve ve (Act 2'de) Fusion al. | Saniyeler |
| Mezo (run ve Node) | 1 kat = tek canavar akışı (hepsi kesilince kat geçilir); her 10. katta Region Boss. Boss kesilince MutateCoin (döngüde ilk kesimde) gelir ve Boss Rekor Boss olur. Her {{P:card_every_floors}} katta bir kart hakkı birikir; oyuncu kartını HUD'daki **Select Card** butonuyla istediği an seçer (§9.1). Can ya da Stamina 0 olunca run biter (§2.6). Node ağacında kalıcı güçlenme alınır; Revive, oyuncunun Node ağacında seçtiği başlangıç katından girer, alttaki geçilmiş katların ödülü anında gelir (Momentum Climb, §2.4). | Run medyanı ~{{X:run_len}} dk / ~{{X:run_floors}} kat |
| Makro (Rebirth, Act 2, Endless) | F100 Boss'unu kes (Act 1 biter), Rebirth yap ve Act 2'ye gir. Act 2'de kat sınırı yoktur: F110, F120 … F190 Boss'ları birer Rebirth hakkı biriktirir, run durmaz. Rebirth biriken hakları birden kullanır: basamak başına x10 MonCoin, x3 NodeCoin, +1 RC. F200 = Crown → Endless F201–F999. | Act 1 ~{{X:act1_h}} sa · F200 ~{{X:f200_h}} sa · Endless ~{{X:endless_h}} sa |

### 2.2. Realm ve "Revive" Felsefesi

Oyunun geçtiği dünyaya şimdilik **Realm** adı verilir; ana karakterin adını oyuncu belirler. Oyunda klasik "Start" veya "Play" butonu yoktur. Oyuncu ister ana menüden, ister ölüm özet ekranından, ister Node ekranından oyuna girerken her zaman **Revive** butonuna basar. Bu tercih, ölümün bir yenilgi değil, kalıcı güçlenme döngüsünün doğal bir parçası olduğunu vurgular. Revive'dan sonra harcanacak MonCoin ya da bekleyen kart varsa run **Start Floor** durağında bekler (§2.4; kullanıcı kararı 10 Aralık 2026 (3)).

### 2.3. Kat, Harita ve Boss Akışı

**Dalga yoktur (kullanıcı kararı 10 Aralık 2026 (5)).** Bir kat, sağdan gelen **tek bir canavar akışıdır**; akıştaki canavarların hepsi kesilince kat geçilir ve **kat geçişi** gelir: {{P:floor_transition_s}} sn koşu (Swift March Node'u ile {{P:swift_march_transition_s}} sn). Bu sırada coin'ler toplanır ve otomatik kayıt alınır. Dalga arası bekleme ve dalga arasında can yenileme yoktur: ordu akışı durduramazsa canavarlar birikir ve ana karaktere ulaşır. Böylece normal canavarlar da run'ı bitirebilir; build'in ve yaratık kesmenin bir anlamı olur.

**Yuvalar:** katın canavar **yuvası** = {{P:floor_slots}} + {{P:density_slots}} × Crowd Density seviyesi (en fazla 5 seviye). Yuvaların hangi düşman rolüyle dolacağı sabit bir desenle belirlenir:

- **Rol formülü:** yuva `i` için `rol = WAVE_PATTERN[3·i mod 10]`; her 10 yuvada desenin hepsi bir kez gelir.
- **Rol kilitleri:** bir rolün açılış katından önce o yuvaya Ön Sıra gelir (§3.2).
- **Sürü:** "Sürü" yuvası tek düşman değil, {{P:swarm_group_size}} kişilik bir gruptur. Üyeler **ayrı noktalardan** gelir (kullanıcı kararı, §18): her biri kendi şeridinde yürür ve aralarında bir gövde boyu mesafe vardır; tek vuruş grubun tamamını düşüremez.
- **Sürü paketleri (horde; kullanıcı kararı 10 Aralık 2026 (3)):** her yuva tek canavar değil, `Formulas.horde_size(F)` üyeli bir pakettir: 1. bölgede 1, sonra bölge başına +{{P:horde_per_region}}, en çok {{P:horde_max}} (F160'ta 16 üye, bir katta yüzlerce gövde). Paketin canı bir havuzdur: tek canavarın canı × `Formulas.pack_hp_mult(F)` = max(1, üye sayısı × {{P:horde_member_hp}}) (Act 2'de ayrıca F100'ün üstündeki her bölge için ×{{P:act2_wave_growth}}). Can azaldıkça üyeler önden başlayarak tek tek düşer ve her biri paketin coin'inden payını öder: **katın toplam coin'i değişmez, yaratık başına coin azalır.** Paket, son üyesi düşene dek tek bir canavar gibi vurur; Boss da sürü çarpanıyla büyür (`Formulas.boss_hp`). Üyeler paketin arkasına sıra sıra dizilir; can çubuğu paket başına birdir, vuruş efekti paket başına en çok bir tanedir.

**Harita (kullanıcı kararı 10 Aralık 2026 (5)):** her bölgenin haritası bir büyüklüktür. İlk haritalar küçüktür: canavar yakından gelir. Bölge ilerledikçe harita büyür: canavarlar daha uzaktan, daha kalabalık ve daha güçlü gelir. Canavar her haritayı **aynı sürede** geçer: büyük haritada daha hızlı yürür (karar 10 Aralık 2026 (7)).

- **Doğuş mesafesi:** `Formulas.map_spawn_distance(F)` = {{P:map_spawn_base_px}} + {{P:map_spawn_step_px}} × (bölge − 1) px, en çok {{P:map_spawn_max_px}} px (bölge = 1…20, F200'ün üstünde 20).
- **Hız çarpanı:** `Formulas.map_speed_mult(F)` = doğuş mesafesi / {{P:map_spawn_base_px}}; normal canavarların rol hızı bununla çarpılır (Boss ve çağırdıkları hariç).
- **Harita kapasitesi:** `Formulas.map_cap(F)` = {{P:map_cap_base}} + {{P:map_cap_step}} × (bölge − 1), en çok {{P:map_cap_max}}. Sahnede aynı anda en çok bu kadar gövde (paket ya da Sürü üyesi) bulunur; fazlası **kapıda bekler** ve sahnede yer açılınca girer. Boss savaşında sınır yoktur.
- **Şeritler:** haritanın şerit sayısı max({{P:map_lanes_min}}, bölge)'dir, en çok 11 (`CombatSim.lanes_for`; yalnızca görüntü, kamera buna göre ayarlanır). Sahneye giren gövde en boş şeridi alır (eşitlikte ana karakterin hizasına en yakını); şeritler doluysa öndekinin arkasında sıraya girer (en çok 3 sıra). Dış şeritlerdeki düşmanlar biraz geride durur; kalabalık, ana karakterin önünde bir yay oluşturur.

{{T:map_table}}

**Doğuş zamanlaması: kalabalık akış (kullanıcı kararı 10 Aralık 2026 (7)).** Canavarlar tek tek değil, **gruplar hâlinde** gelir. Gruplar saate bağlıdır, ordunun öldürme hızını beklemez: ordu yetişemezse grup ana karakterin önünde birikir ve ona vurur. Ordu güçlüyse grup yolda erir. Öne koşanlar ilk vurulur, arkadakiler daha uzun yaşar.

- **Grup boyu:** `Formulas.group_size(F, yuva)` = ⌈yuva / {{P:floor_groups}}⌉; ilk katlarda grup küçük başlar: en çok {{P:group_first}} + (F − 1) yuva (F1'de {{P:group_first}}). Kat böylece çoğunlukla {{P:floor_groups}} grupta gelir.
- **Doğuş zamanı:** `Formulas.slot_spawn_s(i, F, yuva)`: grup `k = i // grup boyu`, kat başlangıcından `k × {{P:group_every_s}}` sn sonra gelir; grubun üyeleri {{P:group_spread_s}} sn içinde eşit aralıkla, ayrı şeritlerden girer. **Sürü** yuvaları grubun en arkasından gelir ({{P:group_spread_s}} + {{P:swarm_delay_s}} sn) ve hızlı oldukları için kalabalığın içinden koşarak öne geçer.
- **Hızlı doğma kuralı:** sahnede canlı düşman kalmadıysa bekleyen akışın hepsi öne çekilir, sıradaki grup **beklemeden** gelir (grubun iç aralıkları korunur). Böylece güçlü oyuncu boş ekranda beklemez ve canavarlar yine grup hâlinde görünür.

**Region Boss:** her 10. katın ({{P:boss_every}}) canavar akışı bittikten sonra gelir. Boss kesilince sırasıyla şunlar olur:

1. Ödüller verilir: 10x Ön Sıra coin'i (Milestone'da 20x) ve döngüde ilk kesimse MutateCoin.
2. Ana karakter Max HP'nin %{{X:boss_heal_pct}}'üne iyileşir ve **Stamina tamamen dolar** (§2.6).
3. Kat temizlendiği için Kart Kilometre Taşı dolar: bekleyen kart sayısı 1 artar (§9.1). Seçim ekranı kendiliğinden **açılmaz**.
4. Boss bu döngüde ilk kez kesildiyse **Rekor Boss** güncellenir (§2.4).
5. Bölge değişir.

**Milestone Boss:** her {{P:milestone_every}} katta bir (F50, F100, F150, F200 ve Endless'ta F250, F300 … F999) gelir. Canı ek x{{P:milestone_boss_hp_mult}}, ödülü ek x{{P:milestone_boss_coin_mult}}'dir ve %50 HP'de Faz 2'ye geçer (§3.4).

### 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve başlangıç katı

**Karar (§18; 10 Aralık 2026 (3) ve (4) ile güncellendi):** Revive **0 Majimon ve 0 MonCoin** ile, oyuncunun Node ağacında Revive'ın yanındaki seçiciden seçtiği **başlangıç katından** başlar. Başlangıç katı yalnızca **bitirilmiş bir bölgenin ilk katı** olabilir: F91'den başlamak için F100 Boss'unu kesmiş olmak gerekir, F91'e ulaşmak yetmez (kullanıcı: "Region bitince o Region'dan başlama özelliği açılır"). Böylece oyuncu, başladığı bölgenin ilk katlarını rahat geçecek güçtedir. Seçenekler F1 ve bu döngüde **oynanarak** bitirilmiş her bölgenin ilk katıdır (`RunManager.start_floors`); en yüksek olanı varsayılandır (`RunManager.max_start_floor` = `Formulas.top_start_floor(Profile.cycle_cleared)`, `Profile.start_floor` = 0). `Profile.cycle_cleared`, bu döngüde bir run'ın kesip ya da Boss Pass ile geçip **oynayarak** aştığı en yüksek Boss katıdır; Remembered Path'in Rebirth'te kesilmiş saydığı Boss'lar başlangıç açmaz (Node'ları sıfırlanmış oyuncu oynamadığı bir bölgeden başlayıp ilk vuruşta ölüyordu). F1'in üstünden başlamak **Head Start** Node'unu ister; Head Start'sız her run F1'den başlar.

- **Atlanan katlar:** başlangıç katının altındaki katlar **oynanmaz ve coin vermez** (ne MonCoin ne NodeCoin; kullanıcı: "91. kata kadar kazanacağı parayı vermek yerine node ağacından belirli bir coin ile başlamayı açsın"). Kart hakları (her {{P:card_every_floors}} kat) ve Boss Pass sayacı / Ascension yükü Revive anında gelir (`RunManager._skip_floor`).
- **Başlangıç parası (Head Start):** run, başlangıç katının **N katlık MonCoin geliriyle** başlar (`Formulas.head_start_moncoin` × MonCoin çarpanları × Rebirth çarpanı); N Head Start I–III ve Swift Return'den gelir:

{{T:head_start}}

  Miktar simülasyonla ayarlandı: Head Start I'in ilk seviyesi bitmiş bölgenin ilk katını geçmeye yeter; seviyeler arttıkça oyuncu başlangıç bölgesini Overrun ile hızla geçip sınıra varır. Act 1 süresi eski toplu ödeme düzenindeki gibi kalır (§16).
- **Revive durağı** (`RunManager.State.PREP`): düşman doğmaz, Stamina azalmaz; oyuncu Head Start parasını harcar, kartını seçer ve HUD'daki **Start Floor** düğmesine basar. Harcanacak coin ve kart yoksa (ör. Head Start'sız F1) durak atlanır. **Auto Floor Start** Node'u (Auto şeridinde **Start** anahtarı) durağı otomatik alım harcadıktan hemen sonra kendiliğinden bitirir. Checkpoint seçici, Stipend ve telafi kartları yoktur.
- **Rekor Boss (B):** bu Rebirth döngüsünde kesilen en yüksek Boss katı. Rebirth'te sıfırlanır; Remembered Path Rebirth Node'u ile bir kısmı korunur (§7.2; Boss Pass verir ama başlangıç açmaz). Run iki bölgeye ayrılır:

| Bölge | Katlar | Kural |
|---|---|---|
| **Cruise** | başlangıç katı … B | Normal savaş, ama kat geçişi {{P:cruise_floor_transition_s}} sn. Trail Memory ile daha az canavar. Boss yok (Boss Pass). |
| **New Ground** | B + 1 ve üstü | Normal oyun: katın bütün canavarları, Boss savaşı, tam kat geçişi. |

- **Neden oynanmaz (kullanıcı kararları, 9 Aralık 2026 (7), 10 Aralık 2026 (3) ve (4)):** geçilmiş katları her run yeniden izlemek oyuncuya yapacak iş bırakmıyordu; ardından gelen savaşsız koşu sahnesi de "karakter boş sahnede koşuyor" görüntüsü verdi. Atlanan katların toplu ödemesi de kaldırıldı: başlangıç parası artık açıkça bir Node'dan gelir.
- **Ezici güç (Overrun):** başlangıç katından itibaren **her katta** (Cruise ya da New Ground) ordunun toplam DPS'i (tek hedef + AoE) katın toplam canını {{P:overrun_s}} sn içinde eritiyorsa kat anında düşer ({{P:overrun_floor_s}} sn; düşmanlar doğar doğmaz patlar, ödül tam, **Stamina azalmaz**, kat geçişi beklenmez). Boss katında Boss yine savaşılır. Böylece "her şey anında ölüyor, ben izliyorum" durumu oluşmaz: oyuncu saniyeler içinde gücünün yettiği son kata gelir ve run saati (Stamina) yalnızca gerçek savaşta işler. Rebirth sonrası ilk katlar da bu kuralla saniyeler içinde geçilir.
- **Resolve (kullanıcı kararı, 9 Aralık 2026 (7)):** yeni bir Region Boss kesilmeden biten her run (ölüm, yorulma, Boss yenilgisi) 1 Resolve yükü verir (`Formulas.resolve_after_run`; en çok {{P:resolve_max}}). Yük başına tüm hasar, Max HP ve Max Stamina +%{{X:resolve_pct}} (tek kaynak, toplanır). Yeni bir Region Boss kesilince ve Rebirth'te sıfırlanır; Retreat yük vermez; yük run başında sabitlenir. Amaç: oyun hiçbir yerde kilitlenmez (yanlış Node seçen oyuncu da yavaş yavaş ilerler); HUD'da küçük bir rozet olarak görünür.
- **Boss Pass:** bu döngüde kesilmiş bir Boss tekrar karşına çıkmaz; **ödülleri yine verilir**: 10x coin (Milestone 20x), %{{X:boss_heal_pct}} iyileşme, tam Stamina ve (Endless'ta) Ascension yükü. MutateCoin döngüde yalnızca ilk kesimde verildiği için tekrar gelmez. Kart Boss'a bağlı değildir: her {{P:card_every_floors}} katta bir kart hakkı birikir; atlanan katların hakları Revive anında gelir ve **Select Card** butonunda bekler (§9.1). Rekor Boss'un iyileşmesi sayesinde oyuncu New Ground'a tam canla girer.
- **Trail Memory (seyreltme):** Cruise katlarının canavar yuvası `Formulas.trail_count(yuva, azaltma)` = `round_half_up(yuva × (1 − azaltma))`'dır; azaltma Trail Memory ile seviye başına 0.06 artar, tavanı {{P:trail_thin_cap}}'dur ({{P:floor_slots}} → 14 yuva). **Katın toplam MonCoin ve NodeCoin'i değişmez:** öldürme başına düşüm `floor_coin_units(tüm yuvalar) / floor_coin_units(n yuva)` ile çarpılır (`Formulas.trail_coin_scale`). Böylece daha az düşman, daha az hasar ve daha hızlı geçiş demektir; daha az coin demek değildir.
- **Ekonomi:** Cruise katı normal katla aynı MonCoin ve NodeCoin'i verir. Daha düşük bir başlangıç katı seçmek coin'i azaltmaz, artırır: aradaki katlar savaşılarak (Cruise) coin verir, yalnızca daha uzun sürer. `moncoin_growth` 1.24 olduğu için atlanan katların toplam coin'i başlangıç katının ~4–5 katlık geliri kadardı; Head Start bunun yerini alır.
- **Respec güvenliği:** ordu her run güncel Node ağacıyla sıfırdan kurulur. Eski run'dan taşınan ordu ya da iade kuralı yoktur.
- **Ölçülen tırmanış (simülasyon, 6 tohum):** Rekor Boss'un üstüne çıkış medyanı ~{{X:reclimb_min}} dk (Act 1–2); Endless'ta ~{{X:endless_reclimb}} dk. Kabul ölçütü: en kötü tohumda medyan ≤ 5 dk.

{{T:climb}}

### 2.5. Ölüm, Özet Ekranı ve Retreat

- **Ölüm:** run, ana karakterin canı ya da Stamina'sı 0 olunca biter; Majimon'lar hasar almaz. Özet ekranında şunlar gösterilir: ulaşılan kat, kesilen düşman, kazanılan NodeCoin ve MutateCoin, alınan kartlar, seçilmeden kalan kart hakları (`ui.summary.cards_unpicked`) ve bitiş nedeni (dalga / Boss / Öfke / Stamina bitti: `ui.summary.cause_exhausted`).
- **Bitiş anı (karar 9 Aralık 2026):** run bitince Özet hemen açılmaz. Önce kısa bir es verilir (`P.run_end_pause_s`): ana karakter o bitişe özel animasyonunu oynar, ekranı koyu bir şerit keser ve üstünde tek kelime ile ulaşılan kat yazar; kelimenin yanında aynı animasyon büyük hâliyle yeniden oynar. Bitişler: can bitti **DEFEATED** (yere düşer), Stamina bitti **EXHAUSTED** (tek dizinin üstüne çöker, soluklanır), Retreat **RETREAT** (büyü girdabıyla çekilir), F100 kapısı / Crown / F999 **VICTORY** (alevi havaya kaldırır). Oyunun son katına yeniden varılırsa (Rebirth yapmadan F100, ya da finali kesilmiş F999) run **COMPLETE** yazısıyla biter. Tıklama ya da herhangi bir tuş esi atlar (`P.run_end_skip_after_s` sonra). Es bitince Özet ya da ara sahne açılır.
- **Revive anı:** Revive'dan sonra run `P.revive_pause_s` kadar bekler (sonra varsa Revive durağı gelir, §2.4); ana karakter bu sırada doğuş animasyonunu oynar (önceki run ölümle bittiyse yerden kalkar, öteki durumlarda çömelip alevini parlatır). Bu es yalnızca görüntüdür: run saati işlemez, Stamina harcanmaz.
- **Özet ekranı butonları:** **Upgrade** (Node ağacına gider) ve **Revive** (seçili başlangıç katından yeni run başlatır; başlangıç katı Node ağacında seçilir).
- **Retreat:** Realm'de her zaman bulunan bir butondur. Run'ı güvenle bitirir; o ana kadar kazanılan NodeCoin ve MutateCoin korunur. Kilitlenme ayrıca Kat ve Boss Öfkesi ile de engellenir (§3.4).
- **Kalıcılık:** NodeCoin anında profile yazılır, ama yalnızca Node ekranında harcanır. MonCoin ve kartlar run'a özeldir; run bitince silinir.

### 2.6. Stamina: Run Saati

**Karar (§18, 8 Aralık 2026):** her run'ın bir **Stamina** bütçesi vardır. Ana karakter ilerledikçe Stamina saniyede sabit bir hızla azalır; 0 olunca run biter (Özet ekranında "Out of Stamina") ve oyuncu kazandığı NodeCoin ile Node ağacına gider. Güçlü bir ordu tek başına derine götürmez: derin katlar Stamina Node'ları ister. Benzer oyunlardaki "run saati" mekaniklerinin (sürekli can kaybı, pil, yakıt) Majimon karşılığıdır (§18).

- **Max Stamina:** `round(({{P:stamina_base}} + Σstamina_add) × Π(1 + stamina_pct) × {{P:stamina_step_mult}}^basamak)`.
  - **Basamak (Rekor Boss):** `basamak = clamp((Rekor Boss − {{P:stamina_step_from_boss}}) div 10 + 1, 0, {{P:stamina_step_max}})`. Act 1'de 0'dır (yalnızca Node'lar). F{{P:stamina_step_from_boss}}'den itibaren bu döngüde kesilen (ya da Remembered Path ile kesilmiş sayılan) her Region Boss Max Stamina'yı ×{{P:stamina_step_mult}} yapar; bu, sıradaki bölgenin tüketim artışından (×{{P:stamina_drain_growth}}) bilerek küçüktür (Denge v5): Rebirth sonrası güçlü bir run Boss üstüne Boss keserek sonsuza dek süremez, en uzun run Act 2'de de ~36 dk'yı aşmaz. Boss kesilince Max Stamina hemen büyür ve çubuk dolar.
  - **Rebirth çarpanı yoktur (Denge v3.1, §18.2).** Rebirth Stamina Node'larını sıfırlar; oyuncu her döngüde Stamina dalını yeniden kurar. Böylece Stamina Act 2 ve Endless'ta da run saatidir: sınırdaki bölgenin bütçesi her zaman Act 1'in son bölgesindeki kadardır.
- **Tüketim (Stamina/sn):** bölge 1'de (F1–10) {{P:stamina_drain_base}}, bölge 2'de (F11–20) {{P:stamina_drain_r2}}, sonraki her bölgede ×{{P:stamina_drain_growth}}. Bölge 20'den sonra artmaz; Endless katları F191–200 tüketimini kullanır. Node'lar tüketimi `max({{P:stamina_drain_min_mult}}, Π(1 + stamina_drain_pct))` ile çarpar.
- **Ne zaman azalır:** kat savaşında ve kat geçişinde (Cruise ve New Ground). **Revive durağı, Overrun katları ve Boss savaşları Stamina harcamaz.**
- **Dolum:** Boss kesimi ve Boss Pass Stamina'yı %{{X:stamina_refill_pct}} doldurur (canla birlikte). Böylece **her bölge kendi bütçesidir**: oyuncu bir bölgenin 10 katını tek Stamina çubuğuyla geçmeli, Boss'u ise canıyla yenmelidir.
- **Ritim:** ilk run Node'suz ~{{X:first_run_s}} sn sürer. Endurance I–II alındıkça bölge 1 rahatlar ve F10 Boss'u can ile dövüşülür; F11'de tüketim ×{{P:stamina_drain_r2}} olur ve Stamina baskısı geri döner. Her bölgenin kendi Endurance Node'u vardır (§6).
- **Node'lar (Stamina dalı):** Endurance I–XI (Max Stamina), Steady Pace ve Deep Breath (tüketim azaltma).
- **Simülasyon:** run'ların ~%{{X:exhausted_pct}}'i Stamina bitince, kalanı ölümle sona erer.

{{T:stamina}}

Node'suz Max Stamina (Rekor Boss basamağı):

{{T:stamina_steps}}

### 2.7. Oyun Modları

| Mod | Kat | Açılış | Özellik |
|---|---|---|---|
| Act 1 — Vahşi Bölgeler | 1–100 | Oyun başı | 10 doğa bölgesi ve Normal Node ağacı. Rebirth ve Fusion tamamen gizlidir (Fusion sekmesi "???" ile maskeli). |
| Act 2 — Kuşatma Altındaki Şehirler | 101–200 | F100 Boss + 1. Rebirth | Her Rebirth +10 kat açar: R1 → F110 … R10 → F200. Fusion, Rebirth ağacı ve Act 2 Mythic kartları açılır. |
| Endless | 201–999 | F200 Boss → Aurelia Sovereign Relic → Crown of Eternity | Bölgeler 1'den itibaren döngüsel tekrar eder; tavanlar esner; Eternal Ascension devreye girer (§8). F999 final Milestone'dur. |
| Zorluk / Ascension katmanları | — | Çıkış sonrası | Veri odaklı mimariyle eklenecek isteğe bağlı zorluklar (§19). |

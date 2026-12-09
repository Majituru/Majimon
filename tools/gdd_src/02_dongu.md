## 2. Temel Oynanış Döngüsü ve Oyun Modları

### 2.1. Üç Katmanlı Döngü

| Katman | Akış | Ritim (simülasyon) |
|---|---|---|
| Mikro (savaş) | Sağdan gelen dalgalara Mouse ve Majimon ordusuyla saldır. MonCoin ve NodeCoin topla. Sağ panelden Upgrade, Majimon, Evolve ve (Act 2'de) Fusion al. | Saniyeler |
| Mezo (run ve Node) | 10 dalga = 1 kat; her 10. katta Region Boss. Boss kesilince MutateCoin (döngüde ilk kesimde) gelir ve Boss Rekor Boss olur. Her {{P:card_every_floors}} katta bir kart hakkı birikir; oyuncu kartını HUD'daki **Select Card** butonuyla istediği an seçer (§9.1). Can ya da Stamina 0 olunca run biter (§2.6). Node ağacında kalıcı güçlenme alınır, Revive ile her zaman F1'den tekrar girilir; geçilmiş katlar Momentum Climb ile hızla geçilir (§2.4). | Run medyanı ~{{X:run_len}} dk / ~{{X:run_floors}} kat |
| Makro (Rebirth, Act 2, Endless) | F100 Boss'unu kes (Act 1 biter), Rebirth yap ve Act 2'ye gir. Act 2'de kat sınırı yoktur: F110, F120 … F190 Boss'ları birer Rebirth hakkı biriktirir, run durmaz. Rebirth biriken hakları birden kullanır: basamak başına x10 MonCoin, x3 NodeCoin, +1 RC. F200 = Crown → Endless F201–F999. | Act 1 ~{{X:act1_h}} sa · F200 ~{{X:f200_h}} sa · Endless ~{{X:endless_h}} sa |

### 2.2. Realm ve "Revive" Felsefesi

Oyunun geçtiği dünyaya şimdilik **Realm** adı verilir; ana karakterin adını oyuncu belirler. Oyunda klasik "Start" veya "Play" butonu yoktur. Oyuncu ister ana menüden, ister ölüm özet ekranından, ister Node ekranından oyuna girerken her zaman **Revive** butonuna basar. Bu tercih, ölümün bir yenilgi değil, kalıcı güçlenme döngüsünün doğal bir parçası olduğunu vurgular.

### 2.3. Dalga, Kat ve Boss Akışı

**Kat:** {{P:waves_per_floor}} dalgadan oluşur. Son dalga temizlenince **kat geçişi** gelir: {{P:floor_transition_s}} sn yürüme animasyonu. Bu sırada coin'ler toplanır ve otomatik kayıt alınır.

**Dalga:** dalga başına düşman **yuvası** = {{P:wave_base_slots}} + Wave Density seviyesi (en fazla 7). Yuvaların hangi düşman rolüyle dolacağı sabit bir desenle belirlenir:

- **Rol formülü:** dalga `w` (0–9) ve yuva `i` için `rol = WAVE_PATTERN[(w + 3·i) mod 10]`.
- **Rol kilitleri:** bir rolün açılış katından önce o yuvaya Ön Sıra gelir (§3.2).
- **Sürü:** "Sürü" yuvası tek düşman değil, {{P:swarm_group_size}} kişilik bir gruptur. Üyeler **ayrı noktalardan** gelir (kullanıcı kararı, §18): her biri kendi şeridinde yürür ve aralarında bir gövde boyu mesafe vardır; tek vuruş grubun tamamını düşüremez.
- **Şeritler:** sahadaki her düşman kendi şeridini alır: önce ana karakterin hizası, sonra sırayla bir üst ve bir alt şerit. 7 şerit normal görüşe sığar. Daha kalabalık sahada şerit sayısı 11'e çıkar ve kamera geri çekilir (§13.1). 11'den fazla düşman şerit paylaşır ve öndekinin arkasında sıraya girer (en çok 3 sıra). Dış şeritlerdeki düşmanlar biraz geride durur; kalabalık, ana karakterin önünde bir yay oluşturur.

**Doğuş zamanlaması:**

- **Yuva arası:** yuva `i`, dalga başlangıcından `i × {{P:slot_stagger_s}}` sn sonra sahnenin sağ kenarından ({{P:spawn_distance_px}} px uzaktan) doğar.
- **Hızlı doğma kuralı:** sahnede canlı düşman kalmadıysa sıradaki yuva **beklemeden** hemen doğar. Böylece güçlü oyuncu boş ekranda beklemez.
- **Dalga arası:** bir dalga tamamen temizlenince sonraki dalga {{P:wave_gap_s}} sn sonra başlar. Continuous Wave açıkken bu süre {{P:continuous_wave_gap_s}} sn'dir.

**Region Boss:** her 10. katın ({{P:boss_every}}) 10 dalgası bittikten sonra gelir. Boss kesilince sırasıyla şunlar olur:

1. Ödüller verilir: 10x Ön Sıra coin'i (Milestone'da 20x) ve döngüde ilk kesimse MutateCoin.
2. Ana karakter Max HP'nin %{{X:boss_heal_pct}}'üne iyileşir ve **Stamina tamamen dolar** (§2.6).
3. Kat temizlendiği için Kart Kilometre Taşı dolar: bekleyen kart sayısı 1 artar (§9.1). Seçim ekranı kendiliğinden **açılmaz**.
4. Boss bu döngüde ilk kez kesildiyse **Rekor Boss** güncellenir (§2.4).
5. Bölge değişir.

**Milestone Boss:** her {{P:milestone_every}} katta bir (F50, F100, F150, F200 ve Endless'ta F250, F300 … F999) gelir. Canı ek x{{P:milestone_boss_hp_mult}}, ödülü ek x{{P:milestone_boss_coin_mult}}'dir ve %50 HP'de Faz 2'ye geçer (§3.4).

### 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve Blitz

**Karar (§18):** Revive her zaman **F1'den, 0 Majimon ve 0 MonCoin** ile başlar. Checkpoint seçici, Stipend, Hazırlık ekranı ve telafi kartları **yoktur**. Taktik kararı yalnızca Node ağacındadır; Revive'a basınca oyun hemen başlar ve otomatik alım orduyu canlı kurar. Daha önce geçilen katlar Momentum Climb ile hızla ve zorlanmadan geçilir.

- **Rekor Boss (B):** bu Rebirth döngüsünde kesilen en yüksek Boss katı. Rebirth'te sıfırlanır; Remembered Path Rebirth Node'u ile bir kısmı korunur (§7.2). Run üç bölgeye ayrılır:

| Bölge | Katlar | Kural |
|---|---|---|
| **Blitz** | F1 … B − Cruise | Katın {{P:waves_per_floor}} dalgası tek seferde gelir (dalgalar {{P:blitz_wave_stagger_s}} sn arayla doğar, düşmanlar ×{{P:blitz_enemy_speed_mult}} hızlı). Blitz düşmanları **hasar vermez** (geçilmiş katın "yankı"ları). Boss yok (Boss Pass). Kat geçişi {{P:blitz_floor_transition_s}} sn. |
| **Cruise** | B − Cruise + 1 … B | Normal savaş, ama dalga arası {{P:cruise_wave_gap_s}} sn ve kat geçişi {{P:cruise_floor_transition_s}} sn. Trail Memory ile daha az dalga. Boss yok (Boss Pass). |
| **New Ground** | B + 1 ve üstü | Normal oyun: 10 dalga, Boss savaşı, tam kat geçişi. |

- **Cruise uzunluğu:** Blitz Path Node seviyesine göre, Rekor Boss'un kaç kat altında Blitz'in bittiğini belirler. Taban değer Node gerektirmez:

{{T:climb_zones}}

  - Swift Return (RC): Cruise {{P:swift_return_reach}} kat kısalır (en az {{P:blitz_min_cruise}} kat kalır) ve Blitz düşmanları ek ×{{P:swift_return_speed_mult}} hızlı gelir.
- **Ezici güç (Overrun):** ordunun toplam DPS'i (tek hedef + AoE) Blitz katının toplam canını {{P:blitz_overrun_s}} sn içinde eritiyorsa kat anında düşer ({{P:blitz_overrun_floor_s}} sn; düşmanlar doğar doğmaz patlar). Tap Titans'ın kat atlamasına benzer: fark büyüdükçe tırmanış hızlanır.
- **Blitz koruması:** bir Blitz katı {{P:blitz_guard_s}} sn içinde temizlenemezse o katın kalan düşmanları **kendi dalgaları hâlinde normal** gelir (hasar verirler). Sonraki kat yine Blitz olarak denenir. Bu kural, Node respec'i ya da Rebirth sonrası zayıf ordunun Blitz'te takılmasını önler.
- **Boss Pass:** bu döngüde kesilmiş bir Boss tekrar karşına çıkmaz; **ödülleri yine verilir**: 10x coin (Milestone 20x), %{{X:boss_heal_pct}} iyileşme, tam Stamina ve (Endless'ta) Ascension yükü. MutateCoin döngüde yalnızca ilk kesimde verildiği için tekrar gelmez. Kart Boss'a bağlı değildir: her {{P:card_every_floors}} katta bir kart hakkı Blitz'te de birikir ve **Select Card** butonunda bekler; hız kesilmez (§9.1). Rekor Boss'un iyileşmesi sayesinde oyuncu New Ground'a tam canla girer.
- **Trail Memory (seyreltme):** Cruise katlarının dalga sayısı `round_half_up(10 × (1 − azaltma))`'dır; azaltma Trail Memory ile seviye başına 0.06 artar, tavanı {{P:trail_thin_cap}}'dur (10 → 7 dalga). **Katın toplam MonCoin ve NodeCoin'i değişmez:** öldürme başına düşüm `floor_coin_units(10 dalga) / floor_coin_units(n dalga)` ile çarpılır. Böylece daha az düşman, daha az hasar ve daha hızlı geçiş demektir; daha az coin demek değildir.
- **Ekonomi:** Blitz düşmanları normal katın düşmanlarıdır; Blitz katı ve Cruise katı, normal katla aynı MonCoin ve NodeCoin'i verir. `moncoin_growth` 1.24 olduğu için F1 – B−10 arasının toplam coin'i, son katların yalnızca küçük bir kısmıdır. Ordunun asıl gücü Cruise ve New Ground'dan gelir; Blitz ekonomiyi şişirmez.
- **Respec güvenliği:** ordu her run güncel Node ağacıyla sıfırdan kurulur. Eski run'dan taşınan ordu ya da iade kuralı yoktur.
- **Ölçülen tırmanış (simülasyon, 6 tohum):** Rekor Boss'un üstüne çıkış medyanı ~{{X:reclimb_min}} dk (Act 1–2); Endless'ta ~{{X:endless_reclimb}} dk. Kabul ölçütü: en kötü tohumda medyan ≤ 5 dk.

{{T:climb}}

### 2.5. Ölüm, Özet Ekranı ve Retreat

- **Ölüm:** run, ana karakterin canı ya da Stamina'sı 0 olunca biter; Majimon'lar hasar almaz. Özet ekranında şunlar gösterilir: ulaşılan kat, kesilen düşman, kazanılan NodeCoin ve MutateCoin, alınan kartlar, seçilmeden kalan kart hakları (`ui.summary.cards_unpicked`) ve bitiş nedeni (dalga / Boss / Öfke / Stamina bitti: `ui.summary.cause_exhausted`).
- **Bitiş anı (karar 9 Aralık 2026):** run bitince Özet hemen açılmaz. Önce kısa bir es verilir (`P.run_end_pause_s`): ana karakter o bitişe özel animasyonunu oynar, ekranı koyu bir şerit keser ve üstünde tek kelime ile ulaşılan kat yazar; kelimenin yanında aynı animasyon büyük hâliyle yeniden oynar. Bitişler: can bitti **DEFEATED** (yere düşer), Stamina bitti **EXHAUSTED** (tek dizinin üstüne çöker, soluklanır), Retreat **RETREAT** (büyü girdabıyla çekilir), F100 kapısı / Crown / F999 **VICTORY** (alevi havaya kaldırır). Oyunun son katına yeniden varılırsa (Rebirth yapmadan F100, ya da finali kesilmiş F999) run **COMPLETE** yazısıyla biter. Tıklama ya da herhangi bir tuş esi atlar (`P.run_end_skip_after_s` sonra). Es bitince Özet ya da ara sahne açılır.
- **Revive anı:** Revive'dan sonra ilk dalga `P.revive_pause_s` kadar bekler; ana karakter bu sırada doğuş animasyonunu oynar (önceki run ölümle bittiyse yerden kalkar, öteki durumlarda çömelip alevini parlatır). Bu es yalnızca görüntüdür: run saati işlemez, Stamina harcanmaz.
- **Özet ekranı butonları:** **Upgrade** (Node ağacına gider) ve **Revive** (F1'den yeni run başlatır; seçim ekranı yoktur).
- **Retreat:** Realm'de her zaman bulunan bir butondur. Run'ı güvenle bitirir; o ana kadar kazanılan NodeCoin ve MutateCoin korunur. Kilitlenme ayrıca Dalga ve Boss Öfkesi ile de engellenir (§3.4).
- **Kalıcılık:** NodeCoin anında profile yazılır, ama yalnızca Node ekranında harcanır. MonCoin ve kartlar run'a özeldir; run bitince silinir.

### 2.6. Stamina: Run Saati

**Karar (§18, 8 Aralık 2026):** her run'ın bir **Stamina** bütçesi vardır. Ana karakter ilerledikçe Stamina saniyede sabit bir hızla azalır; 0 olunca run biter (Özet ekranında "Out of Stamina") ve oyuncu kazandığı NodeCoin ile Node ağacına gider. Güçlü bir ordu tek başına derine götürmez: derin katlar Stamina Node'ları ister. Benzer oyunlardaki "run saati" mekaniklerinin (sürekli can kaybı, pil, yakıt) Majimon karşılığıdır (§18).

- **Max Stamina:** `round(({{P:stamina_base}} + Σstamina_add) × Π(1 + stamina_pct) × {{P:stamina_step_mult}}^basamak)`.
  - **Basamak (Rekor Boss):** `basamak = clamp((Rekor Boss − {{P:stamina_step_from_boss}}) div 10 + 1, 0, {{P:stamina_step_max}})`. Act 1'de 0'dır (yalnızca Node'lar). F{{P:stamina_step_from_boss}}'den itibaren bu döngüde kesilen (ya da Remembered Path ile kesilmiş sayılan) her Region Boss Max Stamina'yı ×{{P:stamina_step_mult}} yapar; bu, sıradaki bölgenin tüketim artışını tam karşılar. Boss kesilince Max Stamina hemen büyür ve çubuk dolar.
  - **Rebirth çarpanı yoktur (Denge v3.1, §18.2).** Rebirth Stamina Node'larını sıfırlar; oyuncu her döngüde Stamina dalını yeniden kurar. Böylece Stamina Act 2 ve Endless'ta da run saatidir: sınırdaki bölgenin bütçesi her zaman Act 1'in son bölgesindeki kadardır.
- **Tüketim (Stamina/sn):** bölge 1'de (F1–10) {{P:stamina_drain_base}}, bölge 2'de (F11–20) {{P:stamina_drain_r2}}, sonraki her bölgede ×{{P:stamina_drain_growth}}. Bölge 20'den sonra artmaz; Endless katları F191–200 tüketimini kullanır. Node'lar tüketimi `max({{P:stamina_drain_min_mult}}, Π(1 + stamina_drain_pct))` ile çarpar.
- **Ne zaman azalır:** dalgada, dalga arasında ve kat geçişinde (Cruise ve New Ground). **Blitz katları ve Boss savaşları Stamina harcamaz.** Blitz koruması devreye girerse o katın normal gelen dalgaları harcar.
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

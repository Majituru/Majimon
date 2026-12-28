## 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion

### 4.1. Temel Sınıflar ve Taban Statlar

{{T:classes}}

- `dmg` = birim başına vuruş hasarı; `hız` = vuruş/sn; `krit` = **taban** kritik şansı (§3.6).
- `hedef` = bir vuruşun vurduğu düşman sayısı; `ikincil` = ek hedeflere hasar oranı; `dot` = Burn/Poison oranı.
- `mark` / `shred` / `infaz` / `cc` değerleri §3.8'deki etkilerin büyüklüğüdür.
- **Skill:** `x` = vuruş başı hasar çarpanı, `hedef` = skill'in vurduğu düşman sayısı, `cd` = bekleme süresi (sn).
- **Skill alanı (karar 12 Aralık 2026 (3), test raporu):** her sınıfın skill'i kendi alanına vurur; birincil hedef (Ana karaktere en yakın ön sıra canavarı) hep vurulur, ek hedefler yalnızca alanın içinden seçilir (`Army.area_targets`). Alan kısa bir süre yerde sınıfın renginde görünür (`P.skill_area_flash_s`). Boyutlar bölge 1 haritası için `content.SKILL_SHAPES`'tedir; Evolved alanı ×{{P:skill_shape_evo_mult}} büyüktür, Fusion iki Evolved alanın birleşimine vurur. **Alan haritayla büyür** (`CombatSim.area_scale` = doğuş mesafesi / {{P:map_spawn_base_px}} px; koninin açısı değil menzili büyür): kamera haritayla uzaklaştığı için alan ekranda her bölgede aynı boyda görünür ve aynı payı kaplar.
  - **NajiMon (Sekme):** vurulan canavardan yakınındaki vurulmamış canavara seker.
  - **FajiMon (Koni):** Ana karakterden birincil hedefe açılan koni; menzil birincil hedefin {{P:skill_cone_reach_px}} px ardına kadar.
  - **WajiMon (Dalga):** birincil hedefin şeridi boyunca dalga.
  - **EajiMon (Yarık):** birincil hedefin hizasında şeritleri dikine kesen yarık.
  - **AajiMon (Girdap):** birincil hedefin çevresinde geniş çember (+ çekme).
  - **LajiMon (Sütun):** birincil hedefin üstünde dar ışık sütunu.
  - **VajiMon (Kara Delik):** birincil hedefin çevresinde orta çember.
  - **LiajiMon (Halka):** Ana karakterin çevresindeki halka (yakına gelenleri vurur).
  - **DajiMon (Hasat):** birincil hedefin çevresindeki en az canlı canavarlar.
  - **Nişan:** yetenek, kahramana en yakın 3 canavardan alanına en çok hedef sığanın üstüne atılır (`Army._aim`); temel saldırı en yakını hedefler.
  - **Toplam hasar korunur:** alanda yeterli canavar yoksa bulunamayan ek hedeflerin payı birincil hedefe **ayrı vuruşlar** olarak iner, her biri kendi Overkill taşmasıyla (birincil düşerse sahnedeki sıradaki canlı canavara; yalnızca sahnede o kadar canavar varsa): skill'in toplam hasarı canavarların nerede durduğuna bağlı değildir, alan yalnızca hasarın nereye düştüğünü belirler. Simülasyon değişmez. Ölçülmüş bir payla yaklaşan ilk deneme, canavarların şeritlere dağılıp tek tek geldiği geniş haritalarda (F100) yetenekleri boşa düşürdü ve eşikteki orduları öldürdü (senaryo testi 7).
- **Evolved form:** `targets`, `sec`, `dot`, `skill` değerleri ayrı tanımlıdır (Excel "Siniflar" sayfası, `classes.json`). NovajiMon ayrıca krit +0.15 ve krit hasarı +0.5 alır.

Her Majimon sınıfının kendine özgü bir düz vuruşu, vuruş etkisi ve belirli aralıklarla (Skill Haste ile kısaltılabilen bekleme süresi / vuruş eşiği) tetiklenen aktif skilli vardır:

**NajiMon**

- **Düz Vuruş:** Kinetic Bolt (Hızlı, sade ve parlak beyaz bir enerji mermisi fırlatır.)
- **Düz Vuruş Özelliği:** Precision Crit (Yüksek kritik vuruş şansına sahiptir; kritik vurduğunda hedefi hafifçe geri iter.)
- **Skill:** Kinetic Shockwave
- **Skill Özelliği:** Hedef alanda saf enerji şok dalgası patlatır; yüksek alan hasarı verir ve alandaki tüm düşmanları dışa doğru iter (Knockback).

**FajiMon**

- **Düz Vuruş:** Ember Bolt
- **Düz Vuruş Özelliği:** Burn (Zamanla yanma hasarı)
- **Skill:** Magma Eruption
- **Skill Özelliği:** Yüksek alan patlaması + Alana yanma hasarı

**WajiMon**

- **Düz Vuruş:** Aqua Jet
- **Düz Vuruş Özelliği:** Soak (Hareket hızı düşürme)
- **Skill:** Tidal Bomb
- **Skill Özelliği:** Geniş alan hasarı + Alana Hareket hızı düşürme

**EajiMon**

- **Düz Vuruş:** Venom Stone
- **Düz Vuruş Özelliği:** Poison (Üst üste biriken zehir)
- **Skill:** Tectonic Rupture
- **Skill Özelliği:** Alan sersemletme (stun) + zehir bulutu (Alana zehir)

**AajiMon**

- **Düz Vuruş:** Gale Blade
- **Düz Vuruş Özelliği:** Pierce (Düşmanı delip geçme)
- **Skill:** Tempest Vortex
- **Skill Özelliği:** Düşmanları merkeze çeken hortum (pull)

**LajiMon**

- **Düz Vuruş:** Radiant Bolt
- **Düz Vuruş Özelliği:** Mark (Düşmanın aldığı hasarı artırma)
- **Skill:** Solar Pillar
- **Skill Özelliği:** Işık sütunu hasarı + alana Mark

**VajiMon**

- **Düz Vuruş:** Null Orb
- **Düz Vuruş Özelliği:** Armor Shred (Zırh/direnç kırma)
- **Skill:** Singularity
- **Skill Özelliği:** Kara delik + gecikmeli dev patlama + Alana Zırh/direnç kırma

**LiajiMon**

- **Düz Vuruş:** Thorn Dart
- **Düz Vuruş Özelliği:** Root (Kısa süreli yere sabitleme)
- **Skill:** Overgrowth
- **Skill Özelliği:** Dikenli zemin hasarı + ana karaktere can yenileme + Alana Kısa süreli yere sabitleme

**DajiMon**

- **Düz Vuruş:** Soul Scythe
- **Düz Vuruş Özelliği:** Execute (Düşük canlıya infaz)
- **Skill:** Reaper's Harvest
- **Skill Özelliği:** Geniş alan infaz + zincirleme ruh patlaması

### 4.2. Sınıf Başına Tek MajiMon (karar 17 Aralık 2026, Round 47 A)

- **Açılış:** NajiMon Awakening (Root) ile, diğer 8 sınıf **Unlock** Node'larıyla (1 MutateCoin + açılış sırasına göre NodeCoin ücreti, §6.1) açılır. Açık her sınıf **her run'a tek MajiMon olarak, temel formda** gelir (`RunManager.start_army`, `sim.start_army`); NajiMon başlangıçtan beri oradadır.
- **Birim alımı yoktur:** x1 / x10 / Max birim düğmeleri, birim fiyatı, "Owned" ve ordu sayısı, Auto Majimon anahtarı ve Revive durağının Auto-distribute düğmesi kalktı.
- **Güç yalnızca Upgrade sekmesinden** (MajiMon Power, Skill Mastery, Pasif) ve Node / kart / mal çarpanlarından gelir. Eski ordunun birim sayısının yerini **birim eşdeğeri** alır: `n = 1 + {{P:cp_unit_coef}} × L^{{P:cp_unit_exp}}` (`Formulas.class_units`; L = sınıfın MajiMon Power seviyesi). Bu eğri eski sim oyuncusunun sınıf başına birim sayısına (F12 ~14, F50 ~37, F100 ~58) oturtuldu; böylece tek MajiMon eski ordunun yükünü taşır.
- **Güç:** temel formun DPS'i `n × dmg × hız × CM × ORT` (§3.7). Sınıfın fiyat çarpanı (`classes.json` `price`, `price_step`) artık MajiMon Power satırının fiyatını belirler (Trainer I–III Node'ları bu satırların fiyatını düşürür).

{{T:class_prices}}

Sahnede her sınıftan tek gövde vardır; altındaki **xN sayacı gücü** gösterir (birim eşdeğeri, yuvarlanır) ve eşiklerde saldırı görseli büyür (FajiMon örneği — tüm sınıflar kendi efektleriyle aynı eşikleri izler):

- **x1 FajiMon:** Saldırısı tek parçadır; vuruş efekti canavarın üstünde oynar (temel saldırıda uçan ışın çizilmez, §13.2).
- **x3 FajiMon:** (yaylım ve Focus / Spread anahtarı Round 49'dan beri baştan vardır, §3.1).
- **x6 FajiMon:** Gövdenin çevresinde element rengiyle hale yanar.
- Evolve alınabilecek durumdayken (Node alınmış, MonCoin yetiyor) gövdenin etrafında altın halka yanar.
- Eşikler veridedir: `stack_tier_volley` = {{P:stack_tier_volley}}, `stack_tier_trail` = {{P:stack_tier_trail}} (birim eşdeğeri). Eşikler görseldir; güç birim eşdeğeriyle doğrusal artar, böylece sim ile oyun aynı kalır.
- **Focus / Spread:** her sınıf kartında baştan bir anahtar vardır (karar 17 Aralık 2026, Round 49). Sahnede temel formun altında sayaç (xN / Lv) yazmaz; Evolved ve Fusion da sayaç taşımaz (Round 56 E: yıldız yok). **Focus** bütün yaylımı tek düşmana (en yakın) yollar; Tank ve Boss'a karşı iyidir. **Spread** parçaları yakındaki farklı düşmanlara dağıtır; Sürü'de boşa giden (öldürmeyi aşan) hasarı azaltır. Seçim sınıf başınadır ve run'lar arasında kalır; ilk değer `volley_focus_default` (1 = Focus). Simülasyon Focus varsayar (§3.1).
- **MajiMon sekmesi** yalnızca sınıf kartlarını gösterir: ad, vuruş türü, Focus / Spread ve Evolve alanı (§4.3).

### 4.3. Evolve (Tier 2; karar 17 Aralık 2026, Round 47 B; tek alım: karar 28 Aralık 2026, Round 56 E)

- **Evolve Node'u alınmadan:** sınıf kartının Evolve alanında yalnızca **"?"** görünür (çubuk, Evolved adı, fiyat yok).
- **Node alındıktan sonra:** 10 parçalı çubuk (elindeki MonCoin'in Evolve fiyatına oranı) ve **Evolve** düğmesi; MonCoin yetince düğme açılır. Ödenince MajiMon o run boyunca Evolved forma geçer (yeni sprite, ad ve vuruş; temel form sahneden çıkar).
- **Fiyat:** `Formulas.evolve_cost(F, yoğunluk, price, çarpan)` = run'ın **başlangıç katının** {{P:evolve_cost_floors}} katlık MonCoin geliri × sınıfın `price`'ı × Merge Mastery × Rebirth MonCoin çarpanı; fiyat run boyu sabittir, 10 parçalı çubuk yalnızca dolar (karar 17 Aralık 2026, Round 49). Evolve Node'u alınmadan kartta yalnızca ipucusuz "?" görünür. **Evolve tek alımdır (karar 28 Aralık 2026, Round 56 E):** ★ aşaması yoktur; alınınca kart "Evolved" yazar, çubuk kalkar.
- **Tek satır:** sınıfın MajiMon Power satırı Evolve'dan sonra yerinde **"<Evolved ad> Power"** olur; temel seviyeler geçerli kalır ve ayrı satır olarak görünmez. Satır "Lv 0/40 · +30 base" biçiminde yazar (Evolve'dan sonra alınan seviye / kalan tavan · Evolve anındaki temel seviye; `RunState.evo_base`). Evolved satırın tavanı Upgrade Cap + {{P:evolve_cap_bonus}}'dir (`Spending.line_cap`).
- **Yoldan bağımsız:** güç ve fiyat yalnızca satırın **toplam** seviyesi L'nin fonksiyonudur; Lv 0'da, Lv 50'de ya da tavanda Evolve etmek aynı güce ve aynı toplam maliyete varır (test `R56 E3`).
- **Güç:** Evolved DPS = `Formulas.evolved_units(L) × dmg × hız × CM × ORT × StarRes`; `evolved_units(L)` = `class_units(L)` × {{P:evolve_power_mult}} × {{P:evolve_row_growth}}^(L / 10) (`Formulas.evolve_row_mult`: Evolved form toplam seviyenin her 10'unda ×{{P:evolve_row_growth}} ek güç alır).
- **Twin Evolution** (Rebirth): Evolve anında %25 şansla satır +{{P:twin_evolution_levels}} bedava seviye kazanır (tavanı aşabilir).
- **Evolved statlar:** kritik `taban krit + evo_crit_bonus + Σcrit_chance_add`. Hedef, ikincil, dot, skill ve kontrol değerleri Evolved satırından gelir.
- **Her run temel formda başlar.** **Evolved Start** Node'ları (sınıf başına bir tane, Evolve / Affinity Node'undan sonra, geç ve pahalı) o sınıfı run'a Evolved başlatır.
- **Harcama algoritmasında** Evolve bir adaydır; fiyatı {{P:evolve_spend_weight}} ile tartılır, en ucuz görünürse ona biriktirilir (§5.4). Otomasyon Evolve'u yalnızca Auto-Evolve (Rebirth) alınmışsa ve Auto-Upgrade açıkken yapar.
- **Star Resonance** (Rebirth): Evolved form hasarı `x(1 + {{P:resonance_per_weight}})`, Fusion `x(1 + {{P:resonance_per_weight}} × {{P:fusion_weight}})` (yıldız sayılmaz; ad kaldı).

Her temel Majimon sınıfının kendi Node ağacındaki **Evolve Node**'u (1 MutateCoin) açıldığında MonCoin'le **Evolve** yapılabilir. Evolve edildiğinde sprite görseli, saldırı animasyonu ve skill mekaniği güçlenir; anında **×{{P:evolve_power_mult}} DPS sıçraması** sağlanır.

**0. NajiMon → NovajiMon (Nova / Saf Güç)**

- **Düz Vuruş:** Hyper Pulse (Çarptığı düşmandan yakındaki bir başka düşmana seken (Ricochet) yüksek hızlı saf enerji atışı.)
- **Düz Vuruş Özelliği:** Overcrit (Çok yüksek kritik vuruş şansı ve kritik hasar çarpanı; her kritik vuruş düşmanı geri iter ve seken atışlarda kritik şansı korunur.)
- **Skill:** Astral Shockwave
- **Skill Özelliği:** Geniş alanda art arda iki büyük şok dalgası yaratır; garantili kritik alan hasarı verir ve düşmanları şiddetle geri savurarak (Heavy Knockback) ana karakterden uzak tutar.

**1. FajiMon → InfajiMon (Inferno)**

- **Düz Vuruş:** Blaze Orb (Çarptığında küçük bir alana sıçrayan ateş küresi)
- **Düz Vuruş Özelliği:** Intense Burn (Üst üste birikebilen yanma hasarı; düşman ölürse yanık yakındaki düşmana sıçrar)
- **Skill:** Supernova
- **Skill Özelliği:** Geniş alanda art arda iki büyük patlama + alana ağır ve sıçrayan yanma hasarı

**2. WajiMon → TsujiMon (Tsunami)**

- **Düz Vuruş:** Hydro Spear (Yüksek basınçlı, çarptığında etrafa su sıçratan mızrak)
- **Düz Vuruş Özelliği:** Deep Soak (Çok daha güçlü hareket hızı düşürme + düşmanın saldırı hızını da düşürür)
- **Skill:** Abyssal Tsunami
- **Skill Özelliği:** Geniş alanı süpüren dev dalga + yüksek alan hasarı + ağır hareket/saldırı hızı düşürme

**3. EajiMon → QuajiMon (Quake)**

- **Düz Vuruş:** Blight Boulder (Çarptığında parçalanıp çevreye diken saçan zehirli kaya)
- **Düz Vuruş Özelliği:** Corrosive Poison (Çok daha hızlı biriken zehir; belirli yüke ulaşınca düşmanı kısa süreli sersemletir)
- **Skill:** Cataclysmic Quake
- **Skill Özelliği:** Artçı sarsıntılı büyük deprem + uzun süreli alan sersemletme (stun) + yoğun çok katmanlı zehir bulutu

**4. AajiMon → HurjiMon (Hurricane)**

- **Düz Vuruş:** Cyclone Crescent (Geniş, birden fazla düşmanı delip geçen dev rüzgar hilali)
- **Düz Vuruş Özelliği:** Multi-Pierce (Yolundaki tüm düşmanları delip geçer ve deldiği her düşman için hasar kaybetmez)
- **Skill:** Eye of the Hurricane
- **Skill Özelliği:** Çok daha geniş ve güçlü merkeze çeken dev kasırga (pull) + hortum boyunca etrafa delici rüzgar bıçakları savurur

**5. LajiMon → RadjiMon (Radiant)**

- **Düz Vuruş:** Solar Lance (Anında hedefe ulaşan parlak ışık mızrağı)
- **Düz Vuruş Özelliği:** Radiant Mark (Düşmanın aldığı hasarı daha yüksek oranda artırır; işaretli düşman ölürse işareti yakındakine aktarır)
- **Skill:** Heavenly Convergence
- **Skill Özelliği:** Alana art arda birden fazla dev ışık sütunu indirir + yüksek alan hasarı + alana güçlü ve uzun süreli Mark

**6. VajiMon → SinjiMon (Singularity)**

- **Düz Vuruş:** Abyssal Sphere (Geçtiği yoldaki düşmanlara da temas hasarı veren karanlık enerji küresi)
- **Düz Vuruş Özelliği:** Total Shred (Düşmanın zırh/direncini çok daha hızlı kırar; zırhı sıfırlanan düşman ekstra gerçek hasar alır)
- **Skill:** Supermassive Collapse
- **Skill Özelliği:** Devasa kara delik + alandaki tüm zırh/dirençleri parçalama + gecikmeli çok yüksek alan patlaması

**7. LiajiMon → VerjiMon (Verdant)**

- **Düz Vuruş:** Briar Volley (Aynı anda birden fazla dikenli sarmaşık oku fırlatır)
- **Düz Vuruş Özelliği:** Entangle (Daha uzun süreli yere sabitleme + sabitlenen düşman her saniye diken hasarı alır)
- **Skill:** World Tree's Embrace
- **Skill Özelliği:** Çok geniş kadim sarmaşık alanı + sürekli yüksek diken hasarı + uzun süreli sabitleme (Root) + ana karaktere yüksek can yenileme

**8. DajiMon → ReajiMon (Reaper)**

- **Düz Vuruş:** Phantom Cleaver (Gidişte ve dönüşte vurabilen büyük ruh tırpanı)
- **Düz Vuruş Özelliği:** Grim Execute (Daha yüksek can eşiğindeki düşmanları anında infaz eder)
- **Skill:** Soul Apocalypse
- **Skill Özelliği:** Devasa ölüm dalgası + yüksek eşikli geniş alan infaz (Execute) + ölen her düşmandan zincirleme ruh patlaması

### 4.4. Pasifler

{{T:passives}}

- **Değer:** `pasif = taban × P(L) × (1.5 Evolved/Fusion formu sahnedeyse) × katlama × Π(1+passive_power_pct)`
  - `P(L) = 1 + {{P:upg_passive_linear}} × L`. L = Realm Upgrade menüsündeki "<Sınıf> Pasifi" satırının seviyesi.
  - **Katlama:** `max(1, k × o elementi içeren farklı Fusion türü sayısı)`. `k` = 1, Passive Mastery ile 1.5. Bir tarif run'da bir kez alınır.
- **Kaynak türü:** her pasif ayrı bir **kaynaktır**; aynı stattaki Node ve kart kaynaklarıyla çarpılır.
- **Aktiflik:** pasifin Node'u alınmış ve o sınıfın herhangi bir formu sahnede olmalı. NajiMon/NovajiMon'un pasifi yoktur.

- **Tekil Pasif Kuralı:** Her Majimon sınıfının pasif yeteneği ilgili Node satın alındığında açılır ve Realm Upgrade menüsünden güçlendirilir. Bir sınıftan sahnede 1 adet bulunması pasifin devreye girmesi için yeterlidir; aynı sınıftan temel ve Evolved formun birlikte bulunması (örn. FajiMon + InfajiMon) pasifi ikiye katlamaz. Evolved formların pasif etkisi temel formlardan daha güçlüdür.
- **NajiMon İstisnası:** NajiMon ve NovajiMon'un pasif stat yeteneği yoktur; bunun yerine Fusion sisteminin zorunlu temel birimi ve yüksek kritik odaklı saf güç birimi olarak çalışır.
- **Fusion Pasif Katlaması:** Bir Fusion, içerdiği iki elementin pasifini de taşır (örn. StajiMon hem Fire hem Water pasifine sahiptir). Farklı Fusion türleri pasifi katlar: Sahnede InfajiMon içeren **3 farklı Fusion türü** varsa Fire pasifi **x3** güçlenir (Rebirth Passive Mastery ile her farklı tür +x1 yerine +x1.5 verir). Ancak aynı Fusion türünden birden fazla yıldız (★) bulunması pasifi katlamaz; oyuncuyu farklı kombinasyonlar kurmaya teşvik eder.

### 4.5. Elemental Fusion (Tier 3, Act 2)

- **Açılış:** 1. Rebirth'te zorunlu ilk RC Node'u Elemental Fusion (Root) alınınca Fusion sekmesi, Birleşim Masası ve Koleksiyon açılır.
- **Tarif:** NovajiMon + iki **farklı** elementin Evolved formu. 8 elementten 2'li seçim = **28 tarif**, sıra önemsizdir.
- **Tek alım (karar 28 Aralık 2026, Round 56 E):** bir tarif run'da **bir kez** alınır; fiyatı `Formulas.fusion_cost` = run'ın başlangıç katının {{P:fusion_cost_floors}} katlık MonCoin geliri × Rebirth MonCoin çarpanı (run boyu sabit; üç parçanın Evolve fiyatı kadar). Eski "çarpansız küçük ücret + yıldız harcama" kuralı kalktı.
- **Parçalar harcanmaz:** NovajiMon ve iki Evolved form Evolved kalır ve Fusion'ın yanında savaşmaya devam eder.
- **Fusion Power satırı (`fp:<tarif>`):** alınan her tarif Upgrade sekmesinde kendi satırını açar. Tavanı yoktur; fiyatı `Formulas.fusion_power_cost` = başlangıç katının {{P:fp_cost_floors}} katlık geliri × {{P:fp_cost_growth}}^L; çarpanı `Formulas.fusion_units(L)` = 1 + {{P:fp_unit_coef}} × L^{{P:fp_unit_exp}}. Act 2'de MonCoin'in gittiği yer burasıdır (eski sınırsız ★ aşamalarının yerine).
- **Fusion gücü (DPS):**
  - `fusion_units(Fusion Power) × (u_naji × dmg_naji × hız_naji + u_A × dmg_A × hız_A + u_B × dmg_B × hız_B) × ortalama hız çarpanı × Aktarım × √(CM_A × CM_B) × ORT × StarRes`; `u` = parçanın **o anki** Evolved birim eşdeğeri (`Formulas.evolved_units`, §4.3), yani Fusion parçalarının Power satırlarıyla büyümeye devam eder.
  - **Aktarım:** `{{P:fusion_transfer_base}} + Fusion Synergy (5 sv × 0.05) + Fusion Overdrive (0.30)`, en fazla 1.55.
  - **Bölge avantajı:** Fusion'a **bir kez** uygulanır, iki elementi de avantajlı olsa bile.
  - **StarRes:** Star Resonance ile `1 + {{P:resonance_per_weight}} × {{P:fusion_weight}}`.
- **Fusion statları:**
  - Hız: iki elementin ortalaması.
  - Kritik: ikisinin büyüğü + 0.05.
  - Hedef: büyük Evolved hedef sayısı + 1.
  - İkincil hasar oranı: büyük olan.
  - DoT: toplam.
  - Skill çarpanı: Evolved ortalaması × 1.3; skill hedefi: büyük + 2; bekleme süresi: ortalama.
  - Mark, Shred ve İnfaz: büyük olan.
- **Yıldız yok (Round 56 E):** aynı tarif ikinci kez alınamaz; Fusion'ı güçlendiren şey parçalarının Power satırları ve kendi Fusion Power satırıdır.
- **Form ağırlığı:** Evolved form = 1, Fusion = {{P:fusion_weight}} (`RunState.form_weight`). Sovereign's Decree (+%35 / ağırlık, toplamsal) bu ağırlığı kullanır.
- **Koleksiyonun hızı:** bir run'da alınabilen tarif sayısını MonCoin belirler (her tarif {{P:fusion_cost_floors}} katlık gelir); 28 tariflik koleksiyon birkaç run'a yayılır. Sim'de geç Act 2 run'ı 28 tarifin hepsini alır.
- **Koleksiyon:** keşfedilen tarif kalıcıdır; ölüm ve Rebirth'te silinmez. Favori tarifler Auto-Fusion Favorite ile otomatik üretilir. Keşfedilmemiş tarifler "?" olarak görünür.

- **Üst Alan (Envanter):** Oyuncunun o anki NovajiMon ve Evolved MajiMon'ları listelenir (Evolved olmayan soluk).
- **Alt Alan (3'lü Birleşim Masası / Fusion Table):** Ortada büyük bir **Fusion** butonu, etrafında üçgen dizilimli 3 yuvarlak slot ve her slottan merkeze uzanan 3 enerji yolu yer alır. Slotlardan birinin içinde her zaman silik bir **NovajiMon silueti** görünür; böylece oyuncu o slota NovajiMon yerleştirmesi gerektiğini sezgisel olarak anlar. Diğer 2 slota aynı sınıftan iki Evolved koyulamaz (örn. InfajiMon + InfajiMon engellenir).
- **Birleşim Animasyonu:** Slotlar doldukça her slottan merkeze kendi element renginde ışık hüzmesi akar. 3 slot da dolduğunda merkezdeki buton parlar. Basıldığında fiyat ödenir, parçalar yerinde kalır ve Fusion sahneye iner; masa sıradaki tarif için boşalır. Alınmış tarif "On the field" yazar ve yeniden alınamaz.
- **Template / Collection ve Tek Tık Hızlı Satın Alma:** Keşfedilen her tarif kalıcı olarak **Template / Collection** listesine kaydedilir; ölümde ve Rebirth'te asla silinmez. Keşfedilmemiş tarifler gizlidir. Oyuncu keşfettiği tarifleri favorilere ekleyerek Fusion Table ile uğraşmadan tek tıkla (MonCoin harcayarak) alabilir; Rebirth'teki Auto-Fusion Favorite ile bu süreç tamamen otomatize edilir.

**Birleşim Katmanları Güç Karşılaştırması (Örnek: temel MajiMon = 100 DPS, aynı Power seviyesi)**

| Katman / Durum | Efektif DPS | Kat | Sinerji & Denge Notu |
|---|---|---|---|
| Temel MajiMon (Evolve öncesi) | 100 DPS | 1x | Tekil efekt (referans) |
| Evolved (aynı seviye, Lv 0) | 200 DPS | 2x | Gelişmiş skill (Evolve yapınca anında ×2; satır büyüdükçe 10 seviyede bir ×1.05 daha) |
| 3 ayrı Evolved | 600 DPS | 6x | Fusion öncesi üç Evolved toplamı |
| Fusion — Taban (%100), Fusion Power Lv 0 | 600 DPS | 6x | Çift efekt + pasif; üç parça Evolved kalır ve yanında savaşır (toplam 1200 DPS) |
| Fusion — Node (%125) | 750 DPS | 7.5x | Fusion Synergy (Max Lv5) ile +%25 |
| Fusion — Rebirth (%155) | 930 DPS | 9.3x | Fusion Overdrive + Synergy birleşimi |
| Fusion Power Lv 5 | ×6 | | Fusion Power satırı çarpanı 1 + L |

### 4.6. Fusion Kataloğu (28)

{{T:fusions}}

**1. InfajiMon (Fire) Temelli Fusionlar**

| Birleşim | Fusion MajiMon | Düz Vuruş Özelliği | Skill & Özelliği |
|---|---|---|---|
| InfajiMon + TsujiMon | StajiMon (Steam) | Intense Burn + Deep Soak (Sıçrayan yanık + hareket/saldırı hızı düşürme) | Scalding Geyser: Kaynar buhar patlaması; geniş alana sıçrayan ağır yanık bırakır, düşmanların hareket ve saldırı hızını ağır şekilde düşürür. |
| InfajiMon + QuajiMon | MagjiMon (Magma) | Intense Burn + Corrosive Poison (Sıçrayan yanık + biriken zehir) | Volcanic Fissure: Artçı sarsıntılı lav patlaması; düşmanları yakar, uzun süreli sersemletir (Stun) ve yoğun zehir bulutu bırakır. |
| InfajiMon + HurjiMon | PlajiMon (Plasma) | Multi-Pierce + Intense Burn (Tam delme + sıçrayan yanık) | Inferno Cyclone: Dev alev kasırgası; düşmanları merkeze çeker (Pull), etrafa delici alev bıçakları savurur ve sıçrayan yanık uygular. |
| InfajiMon + RadjiMon | SolajiMon (Solar) | Intense Burn + Radiant Mark (Sıçrayan yanık + aktarılan Mark) | Solar Flare: Art arda güneş patlamaları; alana ağır sıçrayan yanık verir ve düşman ölünce yakındakine aktarılan yüksek Mark uygular. |
| InfajiMon + SinjiMon | NethajiMon (Nether) | Intense Burn + Total Shred (Sıçrayan yanık + tam zırh kırma) | Abyssal Nova: Kara alev süpernovası; düşmanların zırh/direncini tamamen parçalar ve alana yüksek sıçrayan yanık bırakır. |
| InfajiMon + VerjiMon | PhojiMon (Phoenix) | Intense Burn + Entangle (Sıçrayan yanık + dikenli sabitleme) | Ashen Bloom: Yanan kadim sarmaşık alanı; düşmanları uzun süre sabitler (Root), yakar ve yanan her düşman başına ana karaktere can yeniler. |
| InfajiMon + ReajiMon | HelajiMon (Hellfire) | Intense Burn + Grim Execute (Sıçrayan yanık + yüksek eşikli infaz) | Cremation: Cehennem patlaması; ağır yanık bırakır, eşik altındaki düşmanları anında infaz eder (Execute) ve zincirleme alev-ruh patlaması tetikler. |

**2. TsujiMon (Water) Temelli Fusionlar**

| Birleşim | Fusion MajiMon | Düz Vuruş Özelliği | Skill & Özelliği |
|---|---|---|---|
| TsujiMon + QuajiMon | SwajiMon (Swamp) | Deep Soak + Corrosive Poison (Ağır yavaşlatma + biriken zehir) | Toxic Mire: Dev zehirli bataklık; düşmanların hareket/saldırı hızını ağır düşürür, çok katmanlı zehir yükler ve belirli yükte Stun atar. |
| TsujiMon + HurjiMon | BliajiMon (Blizzard) | Multi-Pierce + Deep Soak (Tam delme + ağır yavaşlatma) | Raging Blizzard: Dev tipi fırtınası; kenardakileri ağır yavaşlatır, ortadakileri merkeze çeker (Pull) ve etrafa delici buz bıçakları savurur. |
| TsujiMon + RadjiMon | PrijiMon (Prism) | Deep Soak + Radiant Mark (Ağır yavaşlatma + aktarılan Mark) | Prismatic Deluge: Işık kıran tsunami; geniş alanı süpürür, hareket/saldırı hızını düşürür ve alana yüksek çarpanlı Mark uygular. |
| TsujiMon + SinjiMon | AbajiMon (Abyss) | Deep Soak + Total Shred (Ağır yavaşlatma + tam zırh kırma) | Crushing Trench: Derin okyanus basıncı; düşmanları ağır yavaşlatır, zırhlarını tamamen parçalar ve gecikmeli basınç patlaması yapar. |
| TsujiMon + VerjiMon | OajiMon (Oasis) | Deep Soak + Entangle (Ağır yavaşlatma + dikenli sabitleme) | Tidal Sanctuary: Yosunlu su alanı; düşmanları yavaşlatıp uzun süre sabitler (Root), sürekli diken hasarı verir ve ana karaktere yüksek can yeniler. |
| TsujiMon + ReajiMon | StyjiMon (Styx) | Deep Soak + Grim Execute (Ağır yavaşlatma + yüksek eşikli infaz) | Undertow Harvest: Karanlık tsunami; düşmanları ağır yavaşlatır, yüksek can eşiğindeki düşmanları infaz eder (Execute) ve zincirleme ruh patlaması başlatır. |

**3. QuajiMon (Earth) Temelli Fusionlar**

| Birleşim | Fusion MajiMon | Düz Vuruş Özelliği | Skill & Özelliği |
|---|---|---|---|
| QuajiMon + HurjiMon | SanjiMon (Sandstorm) | Multi-Pierce + Corrosive Poison (Tam delme + biriken zehir) | Venom Sandstorm: Zehirli kum kasırgası; düşmanları merkeze çeker (Pull), sersemletir (Stun) ve yoğun zehir bulutu bırakır. |
| QuajiMon + RadjiMon | CryjiMon (Crystal) | Corrosive Poison + Radiant Mark (Biriken zehir + aktarılan Mark) | Radiant Spires: Yerden parlayan zehirli kristaller fırlatır; uzun Stun, çok katmanlı zehir ve yüksek çarpanlı Mark uygular. |
| QuajiMon + SinjiMon | ObjiMon (Obsidian) | Corrosive Poison + Total Shred (Biriken zehir + tam zırh kırma) | Gravity Quake: Yerçekimi depremi; uzun Stun ve zehir uygularken zırhları tamamen parçalayan gecikmeli patlama yaratır. |
| QuajiMon + VerjiMon | BriajiMon (Briar) | Corrosive Poison + Entangle (Biriken zehir + dikenli sabitleme) | Bramble Prison: Zehirli kadim kökler; düşmanları sersemletip sabitler (Stun + Root), zehirler ve zehirlenen düşmanlardan ana karaktere can yeniler. |
| QuajiMon + ReajiMon | GrajiMon (Grave) | Corrosive Poison + Grim Execute (Biriken zehir + yüksek eşikli infaz) | Plague Tomb: Mezar taşı depremi; uzun Stun ve yoğun zehir bırakır, eşik altındaki düşmanları infaz edip (Execute) zincirleme ruh patlaması yayar. |

**4. HurjiMon (Air) Temelli Fusionlar**

| Birleşim | Fusion MajiMon | Düz Vuruş Özelliği | Skill & Özelliği |
|---|---|---|---|
| HurjiMon + RadjiMon | AurojiMon (Aurora) | Multi-Pierce + Radiant Mark (Tam delme + aktarılan Mark) | Luminous Cyclone: Parlayan ışık kasırgası; düşmanları merkeze toplar (Pull), delici ışık bıçakları savurur ve hepsine kalıcı Mark uygular. |
| HurjiMon + SinjiMon | RifjiMon (Rift) | Multi-Pierce + Total Shred (Tam delme + tam zırh kırma) | Vacuum Rift: Boyutsal vakum kasırgası; düşmanları hızla merkeze çeker (Pull), zırhlarını tamamen parçalar ve süre bitiminde dev patlama yapar. |
| HurjiMon + VerjiMon | SpojiMon (Spore) | Multi-Pierce + Entangle (Tam delme + dikenli sabitleme) | Pollen Whirlwind: Polen kasırgası; düşmanları merkeze çeker (Pull), uzun süre sabitler (Root), diken hasarı verir ve ana karaktere can yeniler. |
| HurjiMon + ReajiMon | WrajiMon (Wraith) | Multi-Pierce + Grim Execute (Tam delme + yüksek eşikli infaz) | Soul Maelstrom: Hayalet kasırgası; düşmanları merkeze toplar (Pull), yüksek eşikli infaz (Execute) uygular ve zincirleme ruh patlaması yaratır. |

**5. RadjiMon (Light) Temelli Fusionlar**

| Birleşim | Fusion MajiMon | Düz Vuruş Özelliği | Skill & Özelliği |
|---|---|---|---|
| RadjiMon + SinjiMon | EclijiMon (Eclipse) | Radiant Mark + Total Shred (Aktarılan Mark + tam zırh kırma) | Total Eclipse: Tutulma sütunu ve kara delik; alana kalıcı Mark ve tam zırh parçalama uygular, ardından gecikmeli dev patlama yapar. |
| RadjiMon + VerjiMon | BlojiMon (Bloom) | Radiant Mark + Entangle (Aktarılan Mark + dikenli sabitleme) | Sanctuary Beam: Kutsal ışık sütunları; düşmanlara kalıcı Mark ve uzun süreli Root uygular, ana karaktere yüksek can yenilemesi sağlar. |
| RadjiMon + ReajiMon | JudjiMon (Judgment) | Radiant Mark + Grim Execute (Aktarılan Mark + yüksek eşikli infaz) | Final Verdict: Art arda yargı sütunları; kalıcı Mark uygular, yüksek can eşiğindeki düşmanları infaz eder (Execute) ve zincirleme ruh patlaması tetikler. |

**6. SinjiMon (Void) Temelli Fusionlar**

| Birleşim | Fusion MajiMon | Düz Vuruş Özelliği | Skill & Özelliği |
|---|---|---|---|
| SinjiMon + VerjiMon | ParajiMon (Parasite) | Total Shred + Entangle (Tam zırh kırma + dikenli sabitleme) | Siphon Singularity: Parazitik kara delik; zırhları tamamen parçalar, düşmanları uzun süre sabitler (Root) ve gecikmeli patlama hasarıyla ana karaktere yüksek can aktarır. |
| SinjiMon + ReajiMon | OblijiMon (Oblivion) | Total Shred + Grim Execute (Tam zırh kırma + yüksek eşikli infaz) | Event Horizon: Ölümcül kara delik; alandaki tüm zırhları parçalar, gecikmeli patlamada yüksek eşikli infaz (Execute) ve zincirleme ruh patlaması başlatır. |

**7. VerjiMon (Life) Temelli Fusion**

| Birleşim | Fusion MajiMon | Düz Vuruş Özelliği | Skill & Özelliği |
|---|---|---|---|
| VerjiMon + ReajiMon | CycjiMon (Cycle) | Entangle + Grim Execute (Dikenli sabitleme + yüksek eşikli infaz) | Circle of Fate: Yaşam-ölüm döngüsü alanı; düşmanları uzun süre sabitler (Root), eşik altındakileri infaz eder (Execute), infaz edilen her düşman başına ana karaktere yüksek can yeniler ve zincirleme ruh patlaması yayar. |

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

### 4.2. Satın Alma ve Öz Birikimi (sınırsız ordu)

- **Açılış:** NajiMon Awakening (Root) ile, diğer 8 sınıf **Unlock** Node'larıyla (1 MutateCoin) açılır.
- **Birim fiyatı:** `UnitCost(k) = {{P:unit_cost_base}} × {{P:unit_cost_growth}}^k × {{P:unit_cost_accel}}^(k²)`. `k` = bu run'da o sınıftan **satın alınmış** birim sayısıdır (Evolve ile harcananlar dahil). Recruiter I/II/III Node'ları fiyatı (Evolve ücreti dahil) yüzdeyle düşürür.
- **Sınıf fiyatı (kullanıcı kararı 10 Aralık 2026 (2), §18):** her sınıfın fiyatı farklıdır. Ödenen fiyat = `UnitCost(k)` × sınıfın **taban çarpanı** × **adım**^k (`Formulas.class_cost_mult`; `classes.json` `price`, `price_step`). Ucuz başlayıp her birimde biraz daha hızlı pahalanan sınıflar da, pahalı başlayıp daha yumuşak artan sınıflar da vardır; Evolve ücreti aynı çarpanı kullanır. NajiMon ölçüdür (çarpan 1, adım 1).

{{T:class_prices}}
- **Ordu sınırı yoktur** (kullanıcı kararı, §18). Fiyattaki `k²` terimi coin katlanarak büyüse de birim sayısını kendiliğinden sınırlar; "ordu dolu" durumu oluşmaz.
- **Ordu esnetmesi (kullanıcı kararı 14 Aralık 2026 (1), MC Round 26: "10 units hitting 3 instead of 3 units hitting 10"):** birim `content.ARMY_STRETCH` (2,5) kat zayıf, fiyat eğrisi `k` ekseninde aynı kat esner (taban / 2,5, büyüme ^(1/2,5), ivme ^(1/2,5²), sınıfın `price_step`'i ^(1/2,5)); aynı MonCoin ile 2,5 kat birim, aynı toplam güç. Sim oyuncusunda sınıf başına birim F50'de ~38, F100'de ~59 (önce 15 / 23); NajiMon Act 1'de ~7 kez Evolve olur (Fusion'lar için 30+ NajiMon olağandır).
- **Güç:** temel formun DPS'i `n × dmg × hız × CM × ORT`. `n` = sahnedeki temel birim sayısıdır (§3.7).

Oyuncu bir temel sınıfı ilk kez satın aldığında Majimon sahneye iner (x1). Aynı sınıftan yeni alımlar yapıldıkça sahneye kopya eklenmez; menüden sahnedeki tek Majimon'un içine element renginde bir enerji küresi uçar. Karakter anlık parlar/zıplar, altındaki sayaç (x2, x3...) artar ve belirli eşiklerde saldırı görseli ile gücü doğrudan büyür (FajiMon örneği — tüm sınıflar kendi efektleriyle aynı eşikleri izler):

- **x1 FajiMon:** Saldırısı tek parçadır; vuruş efekti canavarın üstünde oynar (temel saldırıda uçan ışın çizilmez, §13.2).
- **x3 FajiMon:** Saldırı yaylım olur (Focus / Spread anahtarı açılır, §3.1).
- **x6 FajiMon:** Gövdenin çevresinde element rengiyle hale yanar.
- **x10 FajiMon:** Karakterin etrafı altın/alev halkasıyla parlar (**"Evolve Hazır!"** görsel sinyali).
- **x10+ FajiMon:** Görsel animasyon x10 seviyesinde sabit kalır; ancak hasar ve statlar toplam satın alma adediyle orantılı olarak artmaya devam eder. Sayaç x20, x30 ve ötesine gider.
- Eşikler veridedir: `stack_tier_volley` = {{P:stack_tier_volley}}, `stack_tier_trail` = {{P:stack_tier_trail}}; halka Evolve hazır olunca (`gerekli` birim) yanar. Eşikler görseldir; güç her birimle doğrusal artar (`n × dmg …`), böylece sim ile oyun aynı kalır.
- **Focus / Spread:** x3 yaylımı başlayınca sınıf kartında bir anahtar belirir. **Focus** bütün yaylımı tek düşmana (en yakın) yollar; Tank ve Boss'a karşı iyidir. **Spread** parçaları yakındaki farklı düşmanlara dağıtır; Sürü'de boşa giden (öldürmeyi aşan) hasarı azaltır. Seçim sınıf başınadır ve run'lar arasında kalır; ilk değer `volley_focus_default` (1 = Focus). Simülasyon Focus varsayar (§3.1).

### 4.3. Evolve (Tier 2)

- **Koşullar:**
  - O sınıfın Evolve Node'u (1 MC) alınmış olmalı.
  - Temel stok en az `gerekli = max({{P:evolve_req_min}}, {{P:evolve_req_base}} − Merge Mastery seviyesi)` olmalı.
  - Evolve ücreti ödenmeli: o sınıfın **sıradaki birim fiyatı** × {{P:evolve_fee_units}}.
- **Sonuç:** `gerekli` kadar temel birim harcanır ve Evolved forma **+1 ★** eklenir. Twin Evolution ile %25 şansla +2 ★ gelir; ikinci yıldız aynı birim gücünü taşır.
- **Güç (Merge Mastery kararı: "harcanan birimle orantılı"):**
  - Evolved DPS = `harcanan_birim × dmg × hız × {{P:evolve_power_mult}} × CM × ORT × StarRes`.
  - Bir ★ her zaman onu oluşturan birim sayısı kadar güç taşır. 5 birimle yapılan Evolve 7.5, 10 birimle yapılan 15 birim-eşdeğeri güç verir. Otomasyon oyuncunun gücünü gizlice azaltmaz; Merge Mastery'nin kazancı **daha sık Evolve ve daha erken Fusion**dur.
- **Evolved statlar:** kritik `taban krit + evo_crit_bonus + Σcrit_chance_add`. Hedef, ikincil, dot, skill ve kontrol değerleri Evolved satırından gelir.
- **Kalan kuralı:** 13 FajiMon ile Evolve yapılırsa 10 birim harcanır. Sahnede InfajiMon ★1 ve FajiMon x3 birlikte savaşır.
- **Star Resonance** (Rebirth): Evolved form hasarı `x(1 + 0.25 × ★)`.

Her temel Majimon sınıfının kendi Node ağacındaki **Evolve Node**'u (1 MutateCoin) açıldığında ve gerekli birleşim adedine (başlangıçta **10**, Merge Mastery ile **5**) ulaşıldığında **Evolve** yapılabilir. Evolve edildiğinde sprite görseli, saldırı animasyonu ve skill mekaniği güçlenir; anında **+%50 DPS sıçraması** sağlanır.

**0. NajiMon (x10) → NovajiMon (Nova / Saf Güç)**

- **Düz Vuruş:** Hyper Pulse (Çarptığı düşmandan yakındaki bir başka düşmana seken (Ricochet) yüksek hızlı saf enerji atışı.)
- **Düz Vuruş Özelliği:** Overcrit (Çok yüksek kritik vuruş şansı ve kritik hasar çarpanı; her kritik vuruş düşmanı geri iter ve seken atışlarda kritik şansı korunur.)
- **Skill:** Astral Shockwave
- **Skill Özelliği:** Geniş alanda art arda iki büyük şok dalgası yaratır; garantili kritik alan hasarı verir ve düşmanları şiddetle geri savurarak (Heavy Knockback) ana karakterden uzak tutar.

**1. FajiMon (x10) → InfajiMon (Inferno)**

- **Düz Vuruş:** Blaze Orb (Çarptığında küçük bir alana sıçrayan ateş küresi)
- **Düz Vuruş Özelliği:** Intense Burn (Üst üste birikebilen yanma hasarı; düşman ölürse yanık yakındaki düşmana sıçrar)
- **Skill:** Supernova
- **Skill Özelliği:** Geniş alanda art arda iki büyük patlama + alana ağır ve sıçrayan yanma hasarı

**2. WajiMon (x10) → TsujiMon (Tsunami)**

- **Düz Vuruş:** Hydro Spear (Yüksek basınçlı, çarptığında etrafa su sıçratan mızrak)
- **Düz Vuruş Özelliği:** Deep Soak (Çok daha güçlü hareket hızı düşürme + düşmanın saldırı hızını da düşürür)
- **Skill:** Abyssal Tsunami
- **Skill Özelliği:** Geniş alanı süpüren dev dalga + yüksek alan hasarı + ağır hareket/saldırı hızı düşürme

**3. EajiMon (x10) → QuajiMon (Quake)**

- **Düz Vuruş:** Blight Boulder (Çarptığında parçalanıp çevreye diken saçan zehirli kaya)
- **Düz Vuruş Özelliği:** Corrosive Poison (Çok daha hızlı biriken zehir; belirli yüke ulaşınca düşmanı kısa süreli sersemletir)
- **Skill:** Cataclysmic Quake
- **Skill Özelliği:** Artçı sarsıntılı büyük deprem + uzun süreli alan sersemletme (stun) + yoğun çok katmanlı zehir bulutu

**4. AajiMon (x10) → HurjiMon (Hurricane)**

- **Düz Vuruş:** Cyclone Crescent (Geniş, birden fazla düşmanı delip geçen dev rüzgar hilali)
- **Düz Vuruş Özelliği:** Multi-Pierce (Yolundaki tüm düşmanları delip geçer ve deldiği her düşman için hasar kaybetmez)
- **Skill:** Eye of the Hurricane
- **Skill Özelliği:** Çok daha geniş ve güçlü merkeze çeken dev kasırga (pull) + hortum boyunca etrafa delici rüzgar bıçakları savurur

**5. LajiMon (x10) → RadjiMon (Radiant)**

- **Düz Vuruş:** Solar Lance (Anında hedefe ulaşan parlak ışık mızrağı)
- **Düz Vuruş Özelliği:** Radiant Mark (Düşmanın aldığı hasarı daha yüksek oranda artırır; işaretli düşman ölürse işareti yakındakine aktarır)
- **Skill:** Heavenly Convergence
- **Skill Özelliği:** Alana art arda birden fazla dev ışık sütunu indirir + yüksek alan hasarı + alana güçlü ve uzun süreli Mark

**6. VajiMon (x10) → SinjiMon (Singularity)**

- **Düz Vuruş:** Abyssal Sphere (Geçtiği yoldaki düşmanlara da temas hasarı veren karanlık enerji küresi)
- **Düz Vuruş Özelliği:** Total Shred (Düşmanın zırh/direncini çok daha hızlı kırar; zırhı sıfırlanan düşman ekstra gerçek hasar alır)
- **Skill:** Supermassive Collapse
- **Skill Özelliği:** Devasa kara delik + alandaki tüm zırh/dirençleri parçalama + gecikmeli çok yüksek alan patlaması

**7. LiajiMon (x10) → VerjiMon (Verdant)**

- **Düz Vuruş:** Briar Volley (Aynı anda birden fazla dikenli sarmaşık oku fırlatır)
- **Düz Vuruş Özelliği:** Entangle (Daha uzun süreli yere sabitleme + sabitlenen düşman her saniye diken hasarı alır)
- **Skill:** World Tree's Embrace
- **Skill Özelliği:** Çok geniş kadim sarmaşık alanı + sürekli yüksek diken hasarı + uzun süreli sabitleme (Root) + ana karaktere yüksek can yenileme

**8. DajiMon (x10) → ReajiMon (Reaper)**

- **Düz Vuruş:** Phantom Cleaver (Gidişte ve dönüşte vurabilen büyük ruh tırpanı)
- **Düz Vuruş Özelliği:** Grim Execute (Daha yüksek can eşiğindeki düşmanları anında infaz eder)
- **Skill:** Soul Apocalypse
- **Skill Özelliği:** Devasa ölüm dalgası + yüksek eşikli geniş alan infaz (Execute) + ölen her düşmandan zincirleme ruh patlaması

### 4.4. Pasifler

{{T:passives}}

- **Değer:** `pasif = taban × P(L) × (1.5 Evolved/Fusion formu sahnedeyse) × katlama × Π(1+passive_power_pct)`
  - `P(L) = 1 + {{P:upg_passive_linear}} × L`. L = Realm Upgrade menüsündeki "<Sınıf> Pasifi" satırının seviyesi.
  - **Katlama:** `max(1, k × o elementi içeren farklı Fusion türü sayısı)`. `k` = 1, Passive Mastery ile 1.5. Aynı Fusion türünün fazladan yıldızı katlamaz.
- **Kaynak türü:** her pasif ayrı bir **kaynaktır**; aynı stattaki Node ve kart kaynaklarıyla çarpılır.
- **Aktiflik:** pasifin Node'u alınmış ve o sınıfın herhangi bir formu sahnede olmalı. NajiMon/NovajiMon'un pasifi yoktur.

- **Tekil Pasif Kuralı:** Her Majimon sınıfının pasif yeteneği ilgili Node satın alındığında açılır ve Realm Upgrade menüsünden güçlendirilir. Bir sınıftan sahnede 1 adet bulunması pasifin devreye girmesi için yeterlidir; aynı sınıftan temel ve Evolved formun birlikte bulunması (örn. FajiMon + InfajiMon) pasifi ikiye katlamaz. Evolved formların pasif etkisi temel formlardan daha güçlüdür.
- **NajiMon İstisnası:** NajiMon ve NovajiMon'un pasif stat yeteneği yoktur; bunun yerine Fusion sisteminin zorunlu temel birimi ve yüksek kritik odaklı saf güç birimi olarak çalışır.
- **Fusion Pasif Katlaması:** Bir Fusion, içerdiği iki elementin pasifini de taşır (örn. StajiMon hem Fire hem Water pasifine sahiptir). Farklı Fusion türleri pasifi katlar: Sahnede InfajiMon içeren **3 farklı Fusion türü** varsa Fire pasifi **x3** güçlenir (Rebirth Passive Mastery ile her farklı tür +x1 yerine +x1.5 verir). Ancak aynı Fusion türünden birden fazla yıldız (★) bulunması pasifi katlamaz; oyuncuyu farklı kombinasyonlar kurmaya teşvik eder.

### 4.5. Elemental Fusion (Tier 3, Act 2)

- **Açılış:** 1. Rebirth'te zorunlu ilk RC Node'u Elemental Fusion (Root) alınınca Fusion sekmesi, Birleşim Masası ve Koleksiyon açılır.
- **Tarif:** NovajiMon ★1 + iki **farklı** elementin Evolved formu (★1 + ★1). 8 elementten 2'li seçim = **28 tarif**, sıra önemsizdir.
- **Ücret:** `FusionFee(F) = {{P:fusion_fee_front_drops}} × MonCoinBase(F)`. Bu, o katın **çarpansız** taban Ön Sıra düşümüdür; Rebirth (x10^R) ve Coin Gain çarpanları uygulanmaz. Act 2'de ücret küçük bir coin harcamasıdır; Fusion'ın asıl bedeli harcanan yıldızlar ve birimlerdir. Ücret gerçek düşüme bağlanırsa Endless'ta Upgrade'lerle aynı MonCoin'e rakip olur ve simülasyonda F999 süresini 12.75 saatten 40+ saate çıkarır; bu nedenle kullanılmaz (§18).
- **Harcama:** her malzemeden 1 ★ ve o yıldızın **birim gücü** (o formun birim/yıldız ortalaması) harcanır.
- **Fusion gücü (DPS):**
  - `(u_naji × 10 × 1.2 + u_A × dmg_A × hız_A + u_B × dmg_B × hız_B) × ortalama hız çarpanı × {{P:evolve_power_mult}} × Aktarım × √(CM_A × CM_B) × ORT × StarRes`.
  - **Aktarım:** `{{P:fusion_transfer_base}} + Fusion Synergy (5 sv × 0.05) + Fusion Overdrive (0.30)`, en fazla 1.55.
  - **Bölge avantajı:** Fusion'a **bir kez** uygulanır, iki elementi de avantajlı olsa bile.
  - **StarRes:** Star Resonance ile `1 + 0.75 × Fusion ★`. Fusion ★ 3 yıldız sayılır.
- **Fusion statları:**
  - Hız: iki elementin ortalaması.
  - Kritik: ikisinin büyüğü + 0.05.
  - Hedef: büyük Evolved hedef sayısı + 1.
  - İkincil hasar oranı: büyük olan.
  - DoT: toplam.
  - Skill çarpanı: Evolved ortalaması × 1.3; skill hedefi: büyük + 2; bekleme süresi: ortalama.
  - Mark, Shred ve İnfaz: büyük olan.
- **Yıldız:** aynı tarif tekrarlanınca aynı Fusion türüne +1 ★ ve harcanan birim gücü eklenir.
- **Ağırlıklı yıldız:** Evolved ★ = 1, Fusion ★ = 3. Sovereign's Decree (+%35 / ağırlıklı yıldız, toplamsal) ve Star Resonance için bu ağırlık kullanılır. 3 Evolved yıldızı tek Fusion yıldızına çevirmek, kartın verdiği gücü **azaltmaz**.
- **NovajiMon darboğazı:** sınıf başına 100 satın alma ve 5 birimlik Evolve ile bir run'da en fazla 20 NovajiMon ★ (Twin Evolution hariç), yani en fazla 20 Fusion üretilir. 28 tariflik koleksiyon birden fazla run'a yayılır.
- **Koleksiyon:** keşfedilen tarif kalıcıdır; ölüm ve Rebirth'te silinmez. Favori tarifler Auto-Fusion Favorite ile otomatik üretilir. Keşfedilmemiş tarifler "?" olarak görünür.

- **Üst Alan (Envanter):** Oyuncunun o anki NovajiMon ve Evolved Majimon stokları mevcut yıldız (★) sayılarıyla listelenir.
- **Alt Alan (3'lü Birleşim Masası / Fusion Table):** Ortada büyük bir **Fusion** butonu, etrafında üçgen dizilimli 3 yuvarlak slot ve her slottan merkeze uzanan 3 enerji yolu yer alır. Slotlardan birinin içinde her zaman silik bir **NovajiMon silueti** görünür; böylece oyuncu o slota NovajiMon yerleştirmesi gerektiğini sezgisel olarak anlar. Diğer 2 slota aynı sınıftan iki Evolved koyulamaz (örn. InfajiMon + InfajiMon engellenir).
- **Birleşim Animasyonu ve Yıldız Harcaması:** Slotlar doldukça her slottan merkeze kendi element renginde ışık hüzmesi akar. 3 slot da dolduğunda merkezdeki buton parlar. Basıldığında 3 Evolved birimden 1'er ★ harcanır (★1 → 0 olan sahneden kalkar; ★2 → ★1 olan kalır) ve ortaya çıkan Fusion sahneye büyük **★1** formuyla iner. Aynı kombinasyon tekrar yapıldığında 2. kopya çıkmaz; mevcut Fusion **★2, ★3...** seviyesine yükselir.
- **Template / Collection ve Tek Tık Hızlı Satın Alma:** Keşfedilen her tarif kalıcı olarak **Template / Collection** listesine kaydedilir; ölümde ve Rebirth'te asla silinmez. Keşfedilmemiş tarifler gizlidir. Oyuncu keşfettiği tarifleri favorilere ekleyerek Fusion Table ile uğraşmadan tek tıkla (stok + MonCoin harcayarak) üretebilir; Rebirth'teki Auto-Fusion Favorite ile bu süreç tamamen otomatize edilir.

**Birleşim Katmanları Güç Karşılaştırması (Örnek Taban DPS = 100)**

| Katman / Durum | Gereken Birim | Efektif DPS | Kat | Sinerji & Denge Notu |
|---|---|---|---|---|
| 10x Temel Majimon (Evolve Oncesi) | 10 birim | 100 DPS | 1x | Tekil Efekt (Referans taban (100 DPS)) |
| 1x Evolved (★1) [10 Birimden] | 10 birim | 150 DPS | 1.5x | Gelismis Skill (Evolve yapinca aninda +%50 guc sicramasi) |
| 3x Ayri Evolved (★1 + ★1 + ★1) | 30 birim | 450 DPS | 4.5x | 3 Ayri Skill (Fusion oncesi 3 ayri Evolved toplami (450 DPS)) |
| 1x Fusion (★1) — Taban (%100) | 30 birim | 450 DPS | 4.5x | Cift Efekt + Pasif (Kayip yok + cift element sinerjisi) |
| 1x Fusion (★1) — Node (%125) | 30 birim | 562.5 DPS | 5.625x | Cift Efekt + Pasif (Fusion Synergy (Max Lv5) ile +%25 net artis) |
| 1x Fusion (★1) — Rebirth (%155) | 30 birim | 697.5 DPS | 6.975x | Cift Efekt + x1.5 Pasif (Fusion Overdrive + Synergy birlesimi) |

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

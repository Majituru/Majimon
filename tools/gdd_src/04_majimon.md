## 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion

### 4.1. Temel Sınıflar ve Taban Statlar

{{T:classes}}

- `dmg` = birim başına vuruş hasarı; `hız` = vuruş/sn; `krit` = **taban** kritik şansı (§3.6).
- `hedef` = bir vuruşun vurduğu düşman sayısı; `ikincil` = ek hedeflere hasar oranı; `dot` = Burn/Poison oranı.
- `mark` / `shred` / `infaz` / `cc` değerleri §3.8'deki etkilerin büyüklüğüdür.
- **Skill:** `x` = vuruş başı hasar çarpanı, `hedef` = skill'in vurduğu düşman sayısı, `cd` = bekleme süresi (sn).
- **Evolved form:** `targets`, `sec`, `dot`, `skill` değerleri ayrı tanımlıdır (Excel "Siniflar" sayfası, `classes.json`). NovajiMon ayrıca krit +0.15 ve krit hasarı +0.5 alır.

{{V1:Temel Sınıfların Düz Vuruş ve Skill Özellikleri|4.2. Tier 2: Evolve (Gelişim) Formları}}

### 4.2. Satın Alma, Öz Birikimi ve Ordu Limiti

- **Açılış:** NajiMon Awakening (Root) ile, diğer 8 sınıf **Unlock** Node'larıyla (1 MutateCoin) açılır.
- **Birim fiyatı:** `UnitCost(k) = {{P:unit_cost_base}} × {{P:unit_cost_growth}}^k`. `k` = bu run'da o sınıftan **satın alınmış** birim sayısıdır (Evolve ile harcananlar dahil).
- **Ordu limiti:** sınıf başına run içi satın alma limiti = {{P:army_cap_base}} + Army Cap I/II/III. Sırasıyla 10 → 20 → 40 → 100.
- **Güç:** temel formun DPS'i `n × dmg × hız × CM × ORT`. `n` = sahnedeki temel birim sayısıdır (§3.7).

{{V1:Tier 1 Satın Alma: "Öz Birikimi (Stack)" ve Görsel Evrim|Tier 2 — Evolve Mantığı ve Artık (Kalan) Kuralı}}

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

{{V1:4.2. Tier 2: Evolve (Gelişim) Formları|4.3. Tier 3: Elemental Fusion Sistemi ve Birleşim Masası}}

### 4.4. Pasifler

{{T:passives}}

- **Değer:** `pasif = taban × P(L) × (1.5 Evolved/Fusion formu sahnedeyse) × katlama × Π(1+passive_power_pct)`
  - `P(L) = 1 + {{P:upg_passive_linear}} × L`. L = Realm Upgrade menüsündeki "<Sınıf> Pasifi" satırının seviyesi.
  - **Katlama:** `max(1, k × o elementi içeren farklı Fusion türü sayısı)`. `k` = 1, Passive Mastery ile 1.5. Aynı Fusion türünün fazladan yıldızı katlamaz.
- **Kaynak türü:** her pasif ayrı bir **kaynaktır**; aynı stattaki Node ve kart kaynaklarıyla çarpılır.
- **Aktiflik:** pasifin Node'u alınmış ve o sınıfın herhangi bir formu sahnede olmalı. NajiMon/NovajiMon'un pasifi yoktur.

{{V1:3.5. Pasif Yetenek Aktarımı ve Fusion Katlama Kuralı|4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion}}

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

{{V1:Fusion Arayüzü (UI) ve Etkileşim Akışı|4.4. Tam Elemental Fusion Kataloğu (28 Fusion)}}

### 4.6. Fusion Kataloğu (28)

{{T:fusions}}

{{V1:4.4. Tam Elemental Fusion Kataloğu (28 Fusion)|5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli}}

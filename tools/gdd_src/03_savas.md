## 3. Savaş Mekaniği ve Stat Mimarisi

### 3.1. Kamera, Konumlandırma ve Hedefleme

{{V1:3.1. Kamera, Konumlandırma ve Akış|3.2. Hasar, Zırh ve DPS Check Kuralları}}

**Kesinleşen hedefleme kuralları:**

- **Birincil hedef:** ana karaktere en yakın, sahnede **aktif** (doğmuş) düşmandır.
- **Ek hedefler:** bir saldırının vurduğu diğer düşmanlar (`targets` > 1), birincil hedefe en yakın düşmanlardır.
- **Arka sıra:** Arka Sıra (menzilli) düşmanlara Majimon'lar ancak önlerinde Ön Sıra / Tank / Sürü kalmadığında vurabilir. İstisnalar:
  - Backline Focus ile seçilen sınıflar arka sıraya doğrudan vurabilir.
  - Mouse her yere vurur.
- **Düşmanın durma mesafesi:** düşmanlar `stop` mesafesine kadar yürür ve orada saldırır (§3.2).

### 3.2. Düşman Rolleri

{{T:enemy_roles}}

- `hp` ve `dmg` çarpanları o katın temel eğrisine uygulanır (§3.3). `interval` = iki saldırı arası saniye; `resist` = aldığı hasarı azaltan direnç; `coin` = Ön Sıra'ya göre coin düşümü.
- **Rol açılış katları** (bu kattan önce o rolün yuvasına Ön Sıra gelir): {{X:role_unlock}}.
- **Dalga deseni** (`WAVE_PATTERN`, dalga w=0..9, yuva i):

{{T:wave_pattern}}

### 3.3. Düşman Eğrileri

| Değer | Formül (F ≤ 200) | Endless (F > 200) |
|---|---|---|
| Ön Sıra HP | `HP(F) = {{P:hp_base}} × {{P:hp_growth}}^(Fe − 1)` | aynı formül, `Fe = max(201, F − {{P:endless_asc_floors}} × Ascension)` |
| Ön Sıra hasarı (vuruş başı) | `DMG(F) = {{P:dmg_base}} × {{P:dmg_growth}}^(F − 1)` | `DMG(200) × {{P:endless_dmg_growth}}^(Fe − 200)` |
| MonCoin düşümü (Ön Sıra) | `{{P:moncoin_base}} × {{P:moncoin_growth}}^(F − 1)` | aynı (gerçek kat F) |
| NodeCoin düşümü (Ön Sıra) | `{{P:nodecoin_base}} × {{P:nodecoin_growth}}^(F − 1)` (Node Overflow ile {{P:nodecoin_growth_overflow}}) | aynı (gerçek kat F) |

- **Fe (düşman katı):** F ≤ 200 için `Fe = F`. Endless'ta Eternal Ascension düşmanları aşağı çeker; coin'ler her zaman gerçek kattan hesaplanır.
- **Gerçek düşüm:** `düşüm = temel × rol.coin × Π(1+moncoin_pct veya nodecoin_pct) × Rebirth çarpanı`. Lucky Drop tetiklenirse x2, Golden Crit varsa kritik öldürmede +%.
- **Rebirth çarpanı:** MonCoin için `10^R`, NodeCoin için `3^R`.
- **Yuvarlama yok:** düşümler float'tır. Arayüz kısaltılmış biçimde gösterir (§14.4).

**Örnek katlar** (çarpansız temel değerler; tam F1–F200 tablosu Excel "Kat_Tablosu" sayfasındadır):

{{T:floor_table}}

### 3.4. Boss, Öfke ve Kontrol Kuralları

| Kural | Değer |
|---|---|
| Boss HP | `HP(F) × {{P:boss_hp_mult}}` (Milestone: ek x{{P:milestone_boss_hp_mult}}) |
| Boss normal vuruşu | `DMG(F) × {{P:boss_dmg_mult}}`, {{X:boss_interval}} sn arayla, direnç {{X:boss_resist}}, hız 50 px/sn, durma 50 px |
| Boss Öfkesi | Savaş {{P:boss_rage_start_s}} sn'yi geçerse Boss hasarı `x{{P:boss_rage_mult}}^(1 + ⌊(t − {{P:boss_rage_start_s}}) / {{P:boss_rage_step_s}}⌋)` |
| Dalga Öfkesi | Normal bir dalga {{P:wave_rage_start_s}} sn'de temizlenmezse tüm düşman hasarı `x{{P:wave_rage_mult}}^(1 + ⌊(t − {{P:wave_rage_start_s}}) / {{P:wave_rage_step_s}}⌋)`. Ekranda kırmızı kenar uyarısı gösterilir. |
| Yetenek hasar bütçesi | Bir Boss yeteneği kullanıldığında Boss, yeteneğin toplam hasar çarpanı kadar normal vuruşu atlar. Örnek: Heavy Strike 2.5x → sonraki normal vuruş 2.5 × aralık sonra gelir. Böylece yetenekler ortalama Boss DPS'ini değiştirmez, yalnızca ritim ve uyarı verir. |
| Milestone Faz 2 | %50 HP'de saldırı hızı +%25, yetenek bekleme süreleri −%20 (bütçe kuralı yine geçerli) |
| Boss yenilenmesi | "regen" kitine sahip Boss'lar saniyede Max HP'nin %1'ini yeniler. Mark veya Poison altında yenilenme durur. |
| Kontrol (Stun, Root, Freeze, Knockback, Pull) | Boss'ta süre x{{P:boss_cc_duration_mult}} ("Stagger"), ardından {{P:boss_cc_immunity_s}} sn bağışıklık |
| İnfaz (Execute) | Boss'lar infaza bağışıktır. Execute, Boss'a yalnızca kart bonuslarını (Soul Siphon vb.) tetikler. |
| Max HP yüzdesi hasarı | Boss'ta /6 (Magma Tempest: %3 → %0.5) |
| Boss mermileri | Projectile Volley mermileri Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i) |

**Boss yetenek şablonları:**

{{T:boss_abilities}}

### 3.5. Ana Karakter (Hayatta Kalma)

| Değer | Formül / Kural |
|---|---|
| Max HP | `{{P:hero_base_hp}} × V(L_vitality) × Π(1 + hero_hp_pct)`, `V(L) = (1 + {{P:upg_hp_linear}}·L) × {{P:upg_hp_step}}^(L/10)` |
| Can yenileme / sn | `min(tavan, Σregen_pct × Π(1+regen_mult_pct)) × MaxHP`. Tavan {{P:regen_cap}} (Endless {{P:regen_cap_endless}}). LiajiMon/VerjiMon skill iyileşmesi (%3 / %6 Max HP) ayrıca eklenir ve tavana tabi değildir. |
| Armor | `DR = min(tavan, Σarmor_pts)`. 1 puan = 0.01 = %1 hasar azaltma (toplamsal). Tavan {{P:armor_cap}} (Endless {{P:armor_cap_endless}}). |
| Alınan vuruş hasarı | `max({{P:min_damage_per_hit}}, düşman_hasarı × (1 − DR) × Öfke × [menzilli ise Π(1+ranged_dmg_taken_pct)])` |
| Second Wind | Run başına 1 kez: can ≤ 0 olacağı an %{{X:second_wind_pct}} Max HP ile kalır |
| Boss kesimi | Max HP'nin %{{X:boss_heal_pct}}'üne iyileşir |
| Vitality yükseltmesi | Run içinde Hero Vitality seviyesi artınca Max HP artışı kadar mevcut can da artar |

### 3.6. Stat Birleştirme Kuralı (StatSystem)

- **"pct" statlar:**
  - **Aynı kaynak** içindeki değerler **toplanır**. Aynı kaynak şunlardır: bir Node'un tüm seviyeleri, bir kartın tüm yığınları, bir pasif, Eternal Power.
  - **Farklı kaynaklar çarpılır:** `çarpan = Π_kaynak (1 + Σ değer_kaynak)`.
  - **Örnek:** Sharp Click I (5 sv = +1.25) ve Sharp Click II (5 sv = +2.00), iki Sharpened Focus kartıyla (+0.40) birlikte Mouse hasarını `2.25 × 3.00 × 1.40 = 9.45` ile çarpar.
- **"add" statlar** düz toplanır; tavan en sonda uygulanır.
- **"flag"** = toplam ≥ 1 ise açık. **"count"** = tam sayı toplam.
- **Sınıfa özel statlar** `class_dmg_pct:fire` biçimindedir. İki sınıfa birden etki eden kartlarda `class_dmg_pct:fire+air` yazılır ve iki ayrı stat gibi uygulanır.
- **Kritik:** sınıfın `crit` değeri bir **taban**dır, tavan değildir. Etkin şans `taban + Σcrit_chance_add (+ evo bonusu)` ile hesaplanır; tek ortak tavan %100'dür.

**Stat sözlüğü** (Godot `StatSystem` bu tabloyu `stats.json`'dan okur):

{{T:stats}}

### 3.7. Hasar Hattı

**Mouse Attack**

- **Vuruş hasarı:** `{{P:mouse_base_damage}} × M(L_mouse) × Π(1+mouse_dmg_pct) × Π(1+dmg_all_pct) × [Boss ise Π(1+boss_dmg_pct)]`
- **Hız:**
  - Taban {{P:mouse_strike_rate}} vuruş/sn × Π(1+speed_all_pct).
  - Manuel modda her tıklama, bekleme süresi (1/hız) dolmuşsa bir vuruştur.
  - Auto-Strike açıkken imleç altına bu hızla otomatik vurulur.
- **Alan:** {{P:mouse_base_radius_px}} px × Π(1+mouse_area_pct) yarıçapındaki **tüm** düşmanlar tam hasar alır.
- **Kritik:** şans `{{P:mouse_crit_base}} + Σcrit_chance_add`, hasar `{{P:crit_damage_base}} + Σcrit_damage_add`.

**Majimon (sınıf c, form f)**

- **Sınıf çarpanı:** `CM(c) = M(L_cp(c)) × Π(1+class_dmg_pct:c) × (1 + {{P:region_advantage_bonus}} bölge avantajıysa)`
- **Ortak çarpan:** `ORT = Π(1+majimon_dmg_pct) × Π(1+dmg_all_pct) × [Boss: Π(1+boss_dmg_pct)] × Decree`. `Decree = 1 + 0.35 × ağırlıklı_yıldız`; yalnızca Sovereign's Decree kartı varken uygulanır.
- **Saldırı hızı:** `rate(c) × Π(1+class_speed_pct:c) × Π(1+speed_all_pct)`
- **Formun vuruş başı hasarı:** formun gücü (`n` birim × sınıf `dmg`; Evolve ve Fusion için §4) `× CM × ORT`. Bu değer stack'in **tamamını** temsil eder, çünkü sahnede tek sprite vardır.
- **Hedefler:** bir vuruş `targets` düşmana gider. Birincil hedef tam hasar, diğerleri `sec` oranında hasar alır.
- **DoT:** Burn ve Poison, vuruş DPS'inin `dot` oranı kadar ek saniyelik hasar verir (§3.8).
- **Skill:** her `skill_cd × (1 − Haste)` saniyede bir kullanılır. `skill_mult × formun vuruş başı hasarı × Π(1+skill_dmg_pct)` hasarı `skill_targets` düşmana tam olarak verir.
- **Kritik:** her vuruş ve skill kritik olabilir (şans ve çarpan yukarıdaki gibi).

**Düşmana uygulanan sıra**

1. Ham hasar hesaplanır: yukarıdaki formül × kritik.
2. Direnç uygulanır: `× (1 − max(0, resist − Shred))`.
3. Mark uygulanır: birincil hedefe `× (1 + Mark)`, ek hedeflere `× (1 + Mark/2)`.
4. Koşullu kart çarpanları uygulanır (düşük can, yavaşlamış, sabitlenmiş vb.).
5. Düşman canından düşülür. Canı ≤ 0 olursa ölür; normal düşman Execute eşiğinin altına inerse infaz edilir.

**Upgrade hasar eğrisi:** `M(L) = (1 + {{P:upg_dmg_linear}}·L) × {{P:upg_dmg_step}}^(L/10)`. Üs **sürekli**dir; Godot'ta `pow(2.0, L / 10.0)` kullanılır.

### 3.8. Durum Etkileri

| Etki | Sahibi | Kural |
|---|---|---|
| Burn | FajiMon (dot 0.33) / InfajiMon (0.75) | Vuruş, hedefe 2 sn boyunca `dot × formun vuruş DPS'i` kadar saniyelik yanma uygular. Yeni vuruş süreyi yeniler. InfajiMon'da yanma ölümde en yakın düşmana sıçrar. |
| Poison | EajiMon (0.24) / QuajiMon (0.48) | Her vuruş 1 yük ekler (en fazla 5), yük başına `dot/5 × vuruş DPS'i` saniyelik hasar verir ve 4 sn sürer. QuajiMon'da 5 yükte 0.5 sn Stun. |
| Soak | WajiMon / TsujiMon | 2 sn boyunca hareket −%20 (Tsuji: −%35 ve saldırı hızı −%15) |
| Stun | EajiMon skill, QuajiMon | Hareket ve saldırı durur. Boss'ta Stagger kuralı geçerlidir. |
| Root | LiajiMon / VerjiMon | 1.0 / 1.5 sn yere sabitler (saldırabilir). VerjiMon'da sabitlenen düşman saniyede vuruşun %20'si kadar hasar alır. |
| Pull | AajiMon / HurjiMon skill | 120 px / 180 px yarıçapta merkeze çeker |
| Mark | LajiMon (0.15) / RadjiMon (0.30) | 3 sn boyunca alınan tüm hasar +Mark. Radiant Mark ölümde aktarılır. |
| Armor Shred | VajiMon (0.30) / SinjiMon (0.60) | Hedefin direncini 4 sn boyunca bu kadar düşürür (en düşük 0) |
| Execute | DajiMon (0.08) / ReajiMon (0.15) | Normal düşmanın canı Max HP'nin bu oranının altına inince ölür. Boss bağışıktır. |
| Knockback | NajiMon kritiği / NovajiMon | Hedef 20 px geri itilir (Boss: Stagger) |

**Kontrolün hasar azaltmaya katkısı (simülasyon yaklaşımı).** Simülatör, kontrol etkilerinin alınan hasarı ne kadar azalttığını sınıf `cc` değerleriyle yaklaşık hesaplar: `x max(0.4, 1 − min(0.6, Σcc))`, Boss'ta bu azalmanın %25'i. Godot'ta etkiler gerçek süreleriyle uygulanır. Bu sapma prototipte ölçülecek (§15.6).

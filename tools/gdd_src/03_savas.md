## 3. Savaş Mekaniği ve Stat Mimarisi

### 3.1. Kamera, Konumlandırma ve Hedefleme

- **2D Top-Down Perspektif:** Ana karakter ekranın sol tarafında sağa doğru yürüyormuş gibi animasyon yapar; arka plan yavaşça sola doğru akarak sürekli ilerleme hissi yaratır.
- **Ordu Dizilimi:** Majimon'lar ana karakterin arkasında, düzenli bir savaş formasyonu halinde dizilir. En yakın dost **LunaMon**, savaş dışı görsel yoldaş olarak her zaman ana karakterin hemen yanında yer alır.
- **Düşman Girişi ve Menzil:** Monster'lar ekranın sağından, haritanın doğuş noktasından gelir (§2.3) ve ana karakterin dibine kadar yapışmak yerine rollerine göre belirli bir saldırı mesafesinde durur. Yakın dövüşçüler (Ön Sıra / Tank / Sürü) önde dururken menzilli yaratıklar (Arka Sıra) geride kalır.
- **Hedefleme Kuralları:**
- Standart Majimon'lar ön sıradakileri temizlemeden arka sıraya vuramaz.
- Attack ağacındaki Backline Focus Node'u ile seçilen 1 / 2 / 3 Majimon sınıfı doğrudan arka sıradaki menzilli Monster'lara odaklanabilir.
- **Mouse Attack** (manuel tıklama veya Auto-Strike) ekranın herhangi bir noktasındaki düşmanlara — arka sıra dahil — doğrudan hasar verebilir.
- **Element Kalkanı (Elemental Ward; Denge v5, kullanıcı kararı 10 Aralık 2026 (3)):** Act 2 canavarları Fusion olmayan Majimon'un hasarını F100'ün üstündeki her bölge için %{{X:ward_pct}} azaltır (en çok %{{X:ward_max_pct}}; `Formulas.act2_ward`). **Fusion'lar ve Mouse tam vurur.** Böylece Fusion yapmayan, element kurmayan oyuncu Act 2'nin sonuna gidemez (sim: Fusion'sız oyuncu 25 saatte F190'da takılır, Fusion'lı oyuncu F200'e ~{{X:f200_h}} sa'te varır). Element Affinity Node'ları (§6) Fusion'ı iki elementin bonusuyla çarparak bu duvarın anahtarı olur.

**Kesinleşen hedefleme kuralları:**

- **Birincil hedef:** ana karaktere en yakın, sahnede **aktif** (doğmuş) düşmandır.
- **Ek hedefler:** bir saldırının vurduğu diğer düşmanlar (`targets` > 1), birincil hedefe en yakın düşmanlardır.
- **Focus / Spread (yaylım, §4.2):** baştan itibaren (karar 17 Aralık 2026, Round 49) her MajiMon'un saldırısı {{P:volley_bolts}} parçalı yaylımdır. **Focus**'ta parçaların hepsi birincil hedefe gider. **Spread**'de birincil hasar parçalara eşit bölünür ve parçalar sırayla en yakın düşmanlara dağıtılır. Tek düşman varsa (ör. Boss) bütün yaylım ona gider. Toplam hasar iki modda da aynıdır; kontrol şansı parça başına `cc × pay` olur. Ek hedefler (`targets`) ve skill bölünmez.
- **Arka sıra:** Arka Sıra (menzilli) düşmanlara Majimon'lar ancak önlerinde Ön Sıra / Tank / Sürü kalmadığında vurabilir. İstisnalar:
  - Backline Focus ile seçilen sınıflar arka sıraya doğrudan vurabilir.
  - Mouse her yere vurur.
- **Düşmanın durma mesafesi:** düşmanlar `stop` mesafesine kadar yürür ve orada saldırır (§3.2).

### 3.2. Düşman Rolleri

{{T:enemy_roles}}

- `hp` ve `dmg` çarpanları o katın temel eğrisine uygulanır (§3.3). `interval` = iki saldırı arası saniye; `resist` = aldığı hasarı azaltan direnç; `coin` = Ön Sıra'ya göre coin düşümü.
- **Rol açılış katları** (bu kattan önce o rolün yuvasına Ön Sıra gelir): {{X:role_unlock}}.
- **Kat deseni** (`WAVE_PATTERN`; yuva i → `WAVE_PATTERN[3i mod 10]`; oyunda kat içindeki sıra rastgele karışır, Round 49):

{{T:wave_pattern}}

### 3.3. Düşman Eğrileri

| Değer | Formül (F ≤ 200) | Endless (F > 200) |
|---|---|---|
| Ön Sıra HP | `HP(F) = {{P:hp_base}} × {{P:hp_growth}}^(Fe − 1)`; düşmanın canı `round(HP(F) × rol.hp)` (tam sayı, en az 1) | aynı formül, `Fe = max({{P:endless_enemy_floor_min}}, F − {{P:endless_asc_floors}} × Ascension)` (F > {{P:endless_enemy_floor_min}} için; Crown'dan sonra Act 2'nin son katları da geri çekilir, §8.2) |
| Ön Sıra hasarı (vuruş başı) | `DMG(F) = {{P:dmg_base}} × {{P:dmg_growth}}^(F − 1)` | Fe > 200 ise `DMG(200) × {{P:endless_dmg_growth}}^(Fe − 200)`, değilse Act formülü Fe ile |
| MonCoin düşümü (Ön Sıra) | `{{P:moncoin_base}} × {{P:moncoin_growth}}^(F − 1)` | aynı (gerçek kat F) |
| NodeCoin düşümü (Ön Sıra) | `{{P:nodecoin_base}} × {{P:nodecoin_growth}}^(F − 1)` (Node Overflow ile {{P:nodecoin_growth_overflow}}) | aynı (gerçek kat F) |

- **Fe (düşman katı):** F ≤ 200 için `Fe = F`. Endless'ta Eternal Ascension düşmanları aşağı çeker; coin'ler her zaman gerçek kattan hesaplanır.
- **Gerçek düşüm:** `düşüm = temel × rol.coin × Π(1+moncoin_pct veya nodecoin_pct) × Rebirth çarpanı`. Lucky Drop tetiklenirse x2, Golden Crit varsa kritik öldürmede +%.
- **Rebirth çarpanı:** MonCoin için `10^R`, NodeCoin için `3^R`.
- **Tam sayı:** her düşüm Tam Sayı Kuralı ile tam sayıya çevrilir (§3.9). Arayüz kısaltılmış biçimde gösterir (§14.4).
- **Oyun başı ölçeği:** F1'de Ön Sıra {{X:f1_enemy_hp}} can ve vuruş başı {{X:f1_enemy_dmg}} hasar; Mouse tabanı {{P:mouse_base_damage}} hasardır. İlk Node'lar düz (+1 hasar, +5 can, +10 Stamina) verir; yüzde çarpanları sonradan gelir.

**Örnek katlar** (çarpansız temel değerler; tam F1–F200 tablosu Excel "Kat_Tablosu" sayfasındadır):

{{T:floor_table}}

### 3.4. Boss, Öfke ve Kontrol Kuralları

| Kural | Değer |
|---|---|
| Boss HP | `HP(F) × {{P:boss_hp_mult}} × sürü çarpanı^{{P:boss_horde_share}}` (Milestone: ek x{{P:milestone_boss_hp_mult}}) × Act 1 bölge çarpanı `Formulas.boss_hp_region(F)` (Round 56 C; F10…F100: {{X:boss_hp_act1}}; Act 2 ve Endless'ta 1) |
| Boss normal vuruşu | `DMG(F) × {{P:boss_dmg_mult}}` (karar 13 Aralık 2026 (9): 3 → {{P:boss_dmg_mult}}, bölge istisnaları kaldırıldı), {{X:boss_interval}} sn arayla, direnç {{X:boss_resist}}, hız {{X:boss_speed}} px/sn, durma {{X:boss_stop}} px |
| Boss Öfkesi | **İki adım, oyuncu için tek ad (Round 56 B, karar 28 Aralık 2026).** 1) Sakin açılış: savaşın ilk `Formulas.boss_calm_s(F)` saniyesinde ({{P:boss_calm_s}} sn; bölge {{P:boss_calm_from_region}}'ten sonra bölge başına −{{P:boss_calm_step_s}} sn, en az {{P:boss_calm_min_s}} sn) Boss yalnızca düz vurur; süre dolunca görünür şekilde Öfke'ye girer (HUD'da `BOSS RAGE`, Boss'un çevresinde kısa bir patlama): yetenek sayaçları ve yüklü saldırı o an başlar. 2) Savaş {{P:boss_rage_start_s}} sn'yi geçerse Boss hasarı `x{{P:boss_rage_mult}}^(1 + ⌊(t − {{P:boss_rage_start_s}}) / {{P:boss_rage_step_s}}⌋)` (aynı rozet çarpanı da yazar) |
| Kat Öfkesi | Bir katın canavar akışı {{P:floor_rage_start_s}} sn'de temizlenmezse (kalabalık duraklamasının tuttuğu süre sayılmaz, karar 13 Aralık 2026 (11)) tüm düşman hasarı `x{{P:floor_rage_mult}}^(1 + ⌊(t − {{P:floor_rage_start_s}}) / {{P:floor_rage_step_s}}⌋)`. Ekranda kırmızı uyarı (`FLOOR RAGE`) gösterilir. |
| Yetenek hasar bütçesi | Bir Boss yeteneği kullanıldığında Boss, yeteneğin toplam hasar çarpanı kadar normal vuruşu atlar. Örnek: Heavy Strike 2.5x → sonraki normal vuruş 2.5 × aralık sonra gelir. Böylece yetenekler ortalama Boss DPS'ini değiştirmez, yalnızca ritim ve uyarı verir. |
| Milestone Faz 2 | %50 HP'de saldırı hızı +%25, yetenek bekleme süreleri −%20 (bütçe kuralı yine geçerli) |
| Boss yenilenmesi | "regen" kitine sahip Boss'lar saniyede Max HP'nin %1'ini yeniler. Mark veya Poison altında yenilenme durur. |
| Kontrol (Stun, Root, Freeze, Knockback, Pull) | Boss'ta süre x{{P:boss_cc_duration_mult}} ("Stagger"), ardından {{P:boss_cc_immunity_s}} sn bağışıklık |
| İnfaz (Execute) | Boss'lar infaza bağışıktır. Execute, Boss'a yalnızca kart bonuslarını (Soul Siphon vb.) tetikler. |
| Max HP yüzdesi hasarı | Boss'ta /6 (Magma Tempest: %3 → %0.5) |
| Boss mermileri | Projectile Volley mermileri Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i) |
| Yüklü saldırı | Her Boss düzenli aralıkla bir saldırı yükler; oyuncu zayıf noktaya tıklayıp kesmezse Max HP'nin bir payı kadar can yakar (§3.10) |

**Boss yetenek şablonları:**

{{T:boss_abilities}}

### 3.5. Ana Karakter (Hayatta Kalma)

| Değer | Formül / Kural |
|---|---|
| Max HP | `round(({{P:hero_base_hp}} + Σhero_hp_add) × V(L_vitality) × Π(1 + hero_hp_pct))`, `V(L) = (1 + {{P:upg_hp_linear}}·L) × {{P:upg_hp_step}}^(L/10)`; run içinde Max HP büyüyünce (Vitality, kart, mal, sahneye giren sınıfın pasifi) mevcut can da o kadar artar (14 Aralık 2026 (3), MC Round 32) |
| Can yenileme / sn | `min(tavan, Σregen_pct × Π(1+regen_mult_pct)) × MaxHP`. Tavan {{P:regen_cap}} (Endless {{P:regen_cap_endless}}). LiajiMon/VerjiMon skill iyileşmesi (%3 / %6 Max HP) ayrıca eklenir ve tavana tabi değildir. |
| Armor | **Düşman hasarına göre azaltma (karar 12 Aralık 2026 (3), test raporu):** vuruşların kesilen payı `A / (A + {{P:armor_k}} × katın vuruşu / Max HP)`, en az `{{P:armor_floor_share}} × A` (karar 13 Aralık 2026 (7)), en çok {{P:armor_cap}} (Endless {{P:armor_cap_endless}}); A = Σarmor_pts (0.01 = +1 puan, toplamsal), katın vuruşu = Ön Sıra taban hasarı × Rebirth düşman çarpanı (`RunManager.floor_hit`). Her vuruşun en az %25'i (Endless %20) hep geçer. Bölgeler sertleştikçe aynı Armor daha az keser, can yatırımı onu yeniden güçlendirir: ilk Armor seviyesi erken bir vuruşun ~%2'sini keser, Act 1'de tam Armor I ~%20. Pay kat boyunca her vuruşa (Boss dahil) aynıdır; HUD bu payı gösterir (`Formulas.armor_reduction`). Vuruş başına bir eğri de denendi: Boss vuruşları (canın %5–25'i) Armor'u neredeyse sıfırladı ve F200 Milestone'u 15 run'a çıktı. Guard Armor'dan sonra çarpılır. |
| Saldıran sınırı | **Karar 13 Aralık 2026 (15), test oyuncusu MC Round 18:** kahramana aynı anda n canavar vuruyorsa ilk {{P:attacker_cap}} tam, fazlası vuruşunun {{P:attacker_extra_share}} payını verir; her vuruş `(cap + pay × (n − cap)) / n` ile ölçeklenir (`Formulas.crowd_hit_mult`). Kalabalık duraklaması ({{P:crowd_pause_at}}) kalır; amaç 5–8 gövdelik yığılmanın kahramanı birkaç saniyede eritmemesi, katın temizlenme hızı değişmez. |
| Alınan vuruş hasarı | `max({{P:min_damage_per_hit}}, düşman_hasarı × (1 − DR) × Öfke × [menzilli ise Π(1+ranged_dmg_taken_pct)] × [run'da henüz kesim yoksa {{P:first_kill_dmg_mult}}])` (ilk kesime dek yumuşak vuruş: yavaş tıklayan yeni oyuncu da ilk NodeCoin'ini alır; 12 Aralık 2026 (3), `RunManager.first_kill_soft`) |
| Second Wind | Run başına 1 kez: can ≤ 0 olacağı an %{{X:second_wind_pct}} Max HP ile kalır |
| Boss kesimi | Max HP'nin %{{X:boss_heal_pct}}'i kadar iyileşir, en çok Max HP'ye (13 Aralık 2026 (4): tam dolum yok); Stamina dolmaz (12 Aralık 2026 (3), §2.6) |
| Stamina | Run saati: 0 olunca run biter (§2.6). Savaş gücünü etkilemez. |
| Vitality yükseltmesi | Run içinde Hero Vitality seviyesi artınca Max HP artışı kadar mevcut can da artar |

### 3.6. Stat Birleştirme Kuralı (StatSystem)

- **"pct" statlar:**
  - **Aynı kaynak** içindeki değerler **toplanır**. Aynı kaynak şunlardır: bir Node'un tüm seviyeleri, bir kartın tüm yığınları, bir pasif, Eternal Power.
  - **Farklı kaynaklar çarpılır:** `çarpan = Π_kaynak (1 + Σ değer_kaynak)`.
  - **Örnek:** Sharp Click II (5 sv = +2.00) ve iki Sharpened Focus kartı (+0.40) birlikte Mouse hasarını `3.00 × 1.40 = 4.20` ile çarpar. Sharp Click I ise düz ekler: 5 sv = taban hasara +5 (`mouse_dmg_add`).
- **"add" statlar** düz toplanır; tavan en sonda uygulanır.
- **"flag"** = toplam ≥ 1 ise açık. **"count"** = tam sayı toplam.
- **Sınıfa özel statlar** `class_dmg_pct:fire` biçimindedir. İki sınıfa birden etki eden kartlarda `class_dmg_pct:fire+air` yazılır ve iki ayrı stat gibi uygulanır.
- **Kritik:** sınıfın `crit` değeri bir **taban**dır, tavan değildir. Etkin şans `taban + Σcrit_chance_add (+ evo bonusu)` ile hesaplanır; tek ortak tavan %100'dür.

**Stat sözlüğü** (Godot `StatSystem` bu tabloyu `stats.json`'dan okur):

{{T:stats}}

### 3.7. Hasar Hattı

**Mouse Attack**

- **Vuruş hasarı:** `({{P:mouse_base_damage}} + Σmouse_dmg_add) × M(L_mouse) × Π(1+mouse_dmg_pct) × Π(1+dmg_all_pct) × [Boss ise Π(1+boss_dmg_pct)]`
- **Hız (kullanıcı kararı 10 Aralık 2026 (2), §18):**
  - **Elle:** oyuncu **tıkladığı kadar vurur**; her tıklama anında bir vuruştur, tıklamalar arasında bekleme ya da zamanlama yoktur (imlecin yanındaki bekleme halkası kaldırıldı). Tek sınır otomatik tıklayıcılara karşıdır: saniyede {{P:mouse_click_cap_cps}} vuruştan hızlı gelen tıklamalar yok sayılır. Attack Speed elle vuruşu etkilemez.
  - **Auto-Strike (Node, 5 seviye):** ana karakter **kendisi nişan alıp** vurur (kullanıcı kararı 13 Aralık 2026 (6), MC Round 3; imlecin yeri önemsizdir): hedef sim'in Mouse hedefidir (ön sıra varken en yakın Arka Sıra canavarı, yoksa en yakın canavar; `RunManager._sim_mouse_target`). Hızı `Formulas.auto_strike_rate` = {{P:auto_strike_step}} × (1 + seviye) × Π(1+speed_all_pct): 1. seviyede saniyede 1 vuruşla **yavaş başlar**, 5. seviyede "normal oyuncu" hızına ({{P:mouse_normal_cps}} tık/sn) gelir, Attack Speed ile en çok bunun {{P:auto_strike_max_mult}} katına çıkar. Elle tıklama Auto-Strike'ın **üstüne eklenir**. Savaş alanında **sağ tık** (ya da Realm Auto şeridindeki Strike anahtarı) Auto-Strike'ı açar / kapatır.
  - **Sim varsayımı:** `Formulas.mouse_rate` = max(normal oyuncu hızı × {{P:manual_click_efficiency}} isabet, Auto-Strike hızı). Oyuncu elle tıklar; Auto-Strike onu geçince o sayılır. Taban hasar bu hıza göre ayarlandı ({{P:mouse_base_damage}}): oyun başı DPS'i önceki dengeyle aynıdır, hızlı tıklayan oyuncu daha çok vurur.
- **Büyü:** vuruş, ana karakterin elinden çıkan bir büyüdür. Büyü hedefe {{P:mouse_bolt_s}} sn'de uçar; yolu her atışta rastgele yukarıdan ya da aşağıdan kavis çizer. Hasar büyü **varınca** işlenir.
- **Hedef (kullanıcı kararı, §18):**
  - **Tek hedef (başlangıç):** hiç `mouse_area_pct` bonusu yokken vuruş yalnızca imlecin altındaki düşmana işler (birkaç düşman üst üsteyse merkezi imlece en yakın olan). Büyü o düşmanı izler. İmlecin altında düşman yoksa vuruş boşa gider.
  - **Alan:** ilk alan bonusuyla (Blast Radius, Wide Sweep, Void pasifi…) **ya da yerleşik alanla** vuruş alana döner: {{P:mouse_base_radius_px}} px × Π(1+mouse_area_pct) × (1 + `Formulas.mouse_floor_area(F)`) yarıçapındaki **tüm** düşmanlar tam hasar alır. **Yerleşik alan (kullanıcı kararı 13 Aralık 2026 (6)):** bölge sayacı {{P:mouse_area_from_pos}}'i geçince bölge başına +{{P:mouse_area_per_region}}, en çok +{{P:mouse_area_max}}; Mouse Act 1 boyunca node'suz da alana vurur (geç oyunda tıklama değerini korur). İmleçteki halka bu yarıçapı gösterir.
  - **İsabet ölçüsü:** düşmanın isabet yarıçapı sprite yüksekliğinin yarısıdır (`Visuals.SPRITE_H`, role göre sabit; görsel dosyasına bağlı değildir). Sprite'ın görünen her yerine tıklamak isabet sayılır.
- **Kritik:** şans `{{P:mouse_crit_base}} + Σcrit_chance_add`, hasar `{{P:crit_damage_base}} + Σcrit_damage_add`.

**Majimon (sınıf c, form f)**

- **Sınıf çarpanı:** `CM(c) = M(L_cp(c)) × Π(1+class_dmg_pct:c) × (1 + Adv(F) bölge avantajıysa)`. `Adv(F) = {{P:region_advantage_bonus}} + {{P:region_advantage_step}} × clamp((bölge sayacı − ({{P:region_advantage_tier}} − 1) / 2) / {{P:region_advantage_tier}}, 0, 3)` (§10.1; kat başına sürekli, karar 13 Aralık 2026 (4); bölge sayacı §2.3): ilerledikçe doğru elementle gelmek daha çok şey değiştirir.
- **Ortak çarpan:** `ORT = Π(1+majimon_dmg_pct) × Π(1+dmg_all_pct) × [Boss: Π(1+boss_dmg_pct)] × Decree`. `Decree = 1 + {{P:decree_per_weight}} × form ağırlığı` (Evolved form 1, Fusion {{P:fusion_weight}}; Round 56 E); yalnızca Sovereign's Decree kartı varken uygulanır.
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
5. Sonuç Tam Sayı Kuralı ile tam sayıya çevrilir (§3.9) ve düşman canından düşülür. Canı ≤ 0 olursa ölür; normal düşman Execute eşiğinin altına inerse infaz edilir.
6. **Artan hasar (overkill; 10 Aralık 2026 (5)):** Majimon vuruşu (normal ya da skill) hedefini öldürürse, hedefin ihtiyaç duymadığı pay aynı hedef havuzundaki sıradaki canlı düşmana geçer (en yakın önce; Ön Sıra kuralı korunur; en çok 3 kez, durum etkisi taşımaz). Havuzda canlı düşman kalmadıysa pay ordunun bir sonraki vuruşuna eklenir; sahne boşalınca silinir. Simülasyon hasarı sürekli bir akış olarak hesaplar (öldüren adımdan sonra akış sıradaki hedefe döner); bu kural oyundaki ayrık vuruşları aynı verime getirir. Kural olmadan, sahnede tek canavarın bulunduğu küçük haritalarda büyük vuruşlar ve skill'ler hasarlarının ~%25'ini boşa harcıyordu (senaryo testi 7: kat süresi simülasyondan %19–21 uzundu).

**Upgrade hasar eğrisi:** `M(L) = (1 + {{P:upg_dmg_linear}}·L) × {{P:upg_dmg_step}}^(L/10)`. Üs **sürekli**dir; Godot'ta `pow(2.0, L / 10.0)` kullanılır.

### 3.8. Durum Etkileri

| Etki | Sahibi | Kural |
|---|---|---|
| Burn | FajiMon (dot 0.33) / InfajiMon (0.75) | Vuruş, hedefe {{P:burn_duration_s}} sn boyunca `dot × formun vuruş DPS'i` kadar saniyelik yanma uygular. Yeni vuruş süreyi yeniler. InfajiMon'da yanma ölümde en yakın düşmana sıçrar. |
| Poison | EajiMon (0.24) / QuajiMon (0.48) | Her vuruş 1 yük ekler (en fazla {{P:poison_max_stacks}}), yük başına `dot/{{P:poison_max_stacks}} × vuruş DPS'i` saniyelik hasar verir ve {{P:poison_duration_s}} sn sürer. QuajiMon'da {{P:poison_max_stacks}} yükte {{P:poison_stun_s}} sn Stun. |
| Soak | WajiMon / TsujiMon | Vuruş, formun `cc` değeri olasılığıyla {{P:soak_duration_s}} sn boyunca hareket hızı ×(1 − {{P:soak_slow}}) (Tsuji: ×(1 − {{P:deep_soak_slow}}) ve saldırı hızı ×(1 − {{P:deep_soak_attack_slow}})) |
| Stun | EajiMon skill, QuajiMon | Hareket ve saldırı durur. Skill stun'u {{P:earth_skill_stun_s}} sn. Boss'ta Stagger kuralı geçerlidir. |
| Root | LiajiMon / VerjiMon | Her vuruş, formun `cc` değeri olasılığıyla {{P:root_duration_s}} / {{P:verdant_root_duration_s}} sn yere sabitler (saldırabilir). VerjiMon'da sabitlenen düşman saniyede `evo_dot × vuruş DPS'i` kadar diken hasarı alır. |
| Pull | AajiMon / HurjiMon skill | {{P:pull_radius_px}} px / {{P:hurricane_pull_radius_px}} px yarıçapta skill hedefine çeker |
| Mark | LajiMon (0.15) / RadjiMon (0.30) | {{P:mark_duration_s}} sn boyunca alınan tüm hasar +Mark. Radiant Mark ölümde aktarılır. |
| Armor Shred | VajiMon (0.30) / SinjiMon (0.60) | Hedefin direncini {{P:shred_duration_s}} sn boyunca bu kadar düşürür (en düşük 0) |
| Execute | DajiMon (0.08) / ReajiMon (0.15) | Normal düşmanın canı Max HP'nin bu oranının altına inince ölür. Boss bağışıktır. |
| Knockback | NajiMon / NovajiMon | Vuruş, formun `cc` değeri olasılığıyla hedefi {{P:knockback_px}} px geri iter; geri itilen düşmanın saldırı hazırlığı sürer, menzile dönünce vurur (Boss'a etkisiz) |

**Kontrolün hasar azaltmaya katkısı (simülasyon yaklaşımı).** Simülatör, kontrol etkilerinin alınan hasarı ne kadar azalttığını sınıf `cc` değerleriyle yaklaşık hesaplar: `x (1 − min({{P:sim_cc_cap}}, Σcc))`, Boss'ta bu azalmanın %25'i. Godot'ta etkiler gerçek süreleriyle uygulanır. Bu sapma prototipte ölçülecek (§15.6).

### 3.9. Tam Sayı Kuralı

**Karar (§18, 8 Aralık 2026):** oyuncu hiçbir zaman kesirli bir vuruş, can ya da düşüm görmez ("4.2 değil, ya 4 ya 5").

- **Havuzlar:** düşman canı, ana karakterin Max HP'si ve Max Stamina en yakın tam sayıya yuvarlanır (en az 1).
- **Vuruşlar ve düşümler (ağırlıklı yuvarlama):** verilen ve alınan her vuruş ile her MonCoin / NodeCoin düşümü `roll_int(x)` ile tam sayıya çevrilir: `⌊x⌋`, kesir kısmı olasılığıyla `+1`; `x > 0` ise en az 1. Örnek: 5.4 hasar %60 olasılıkla 5, %40 olasılıkla 6 vurur. Beklenen değer korunduğu için denge formülleri değişmez.
- **Sürekli etkiler:** DoT, can yenileme, iyileşmeler ve Boss yenilenmesi kesirli olarak birikir ve tam puanlar hâlinde uygulanır.
- **Fiyatlar:** {{P:coin_round_below}} altındaki Upgrade, birim, Evolve ve Fusion fiyatları en yakın tam sayıya yuvarlanır (en az 1). Node fiyatları zaten tam sayıdır.
- **Büyük sayılar:** 10⁶ ve üstündeki vuruşlar yuvarlanmaz; arayüz zaten kısaltılmış gösterir (§14.4).
- **Rastgelelik:** ağırlıklı yuvarlama `RNG.combat_rng` kullanır (§14).

### 3.10. Oyuncunun Elleri: Yüklü Saldırı ve Sandık

**Karar (§18, 9 Aralık 2026 (7), Denge v4 adım 3):** oyun kendi kendine oynamaz; savaşın her dakikasında oyuncunun elle yaptığı bir iş vardır. Hiçbiri refleks istemez: pencereler geniştir, doğru anı seçmek yeter. Bu bölümdeki hiçbir şey otomatikleşmez (Auto-Strike zayıf noktayı kesmez, sandığı açmaz).

**Ana karakterin yetenekleri kaldırıldı (karar 17 Aralık 2026, Round 47 C):** Nova, Rally ve Guard (Q / W / E), düğmeleri, tuşları, kılavuzları ve başarımları oyundan çıktı. Ana karakterin elinde Mouse vuruşu ve Auto-Strike kalır; Majimon'ların kendi yetenekleri (§4) aynen sürer.

**Boss'un yüklü saldırısı** (her Region Boss; "Boss'lar can yakmalı"):

- Sakin açılış evresi bittikten {{P:boss_charge_first_s}} sn sonra (Round 56 B; F10–F50'de savaşın 31. saniyesi), sonra her {{P:boss_charge_every_s}} saniyede bir Boss bir saldırı **yükler**: {{P:boss_charge_s}} sn sürer; HUD uyarır (`ui.hud.boss_charge`) ve Boss'un yanında parlayan bir **zayıf nokta** belirir (daralan kırmızı halka kalan süreyi gösterir).
- Zayıf nokta hiçbir HUD kartının altına düşmez (alanın kartsız bölgesine çekilir, `world_view.gd::WEAK_SAFE`); yüklü saldırı sırasında üst çubuk Boss'un kalan canını can renginde gösterir; Özet açılınca düğmeler {{P:summary_click_guard_s}} sn tıklanmaz (MC Round 34).
- Boss kesiminden sonra hiç canavar kesilmeden Stamina biterse Özet sebebi "Boss defeated, Stamina spent" yazar (`ui.summary.cause_boss_spent`, `RunState.kills_at_boss_win`); Rebirth'ten sonra Node ağacı yeniden Root'ta açılır (MC Round 42).
- Oyuncu zayıf noktaya **elle tıklarsa** (yarıçap {{P:boss_weak_radius_px}} px) saldırı kesilir: Boss {{P:boss_stagger_s}} sn sersemler (saldırmaz) ve bu sürede +%{{X:stagger_pct}} hasar alır.
- Kesilmezse ana karakter Max HP'sinin %{{X:charge_pct}}'i kadar hasar alır (zırh işlemez) ve sonraki yüklü saldırı ×{{P:boss_charge_growth}} güçlenir (%35 → %52 → %79 → %118: dördüncü kesilmeyen saldırı öldürür).
- Hızlı ölen Boss (sakin evre + {{P:boss_charge_first_s}} sn'den kısa savaş) hiç yüklemez. Boss Pass'te ve atlanan katlarda Boss savaşı yoktur.

**Sandık:**

- Savaşılan (atlanmayan ve Overrun olmayan) her katın son canavarı düşünce %{{X:chest_pct}} olasılıkla sahneye bir sandık düşer ve {{P:chest_life_s}} sn bekler (son 3 saniyede yanıp söner).
- Elle tıklanınca katın toplam MonCoin + NodeCoin'inin %{{X:chest_share_pct}}'ini verir (`floor_coin_units × chest_floor_share`, düştüğü katın değerleriyle). Tıklanmazsa kaybolur.

**Simülasyon:** sim oyuncusu yüklü saldırıların %{{X:sim_interrupt_pct}}'ini keser, sandıkların %{{X:sim_chest_pct}}'ini toplar (`sim.with_hands`, `sim.chest_bonus`; ortalama etki olarak). Elle oynamayan oyuncu bu güçten yoksun kalır: elle oynamak belirgin biçimde kârlıdır.

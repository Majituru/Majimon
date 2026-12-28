## 6. Normal Node Ağacı ({{X:node_count}} Node)

### 6.1. Mimari, Satın Alma ve Respec

- **Yapı:** ortada **MajiMon Awakening (Root)** bulunur. Ondan dört ana dal, bir NajiMon gövdesi ve bir Stamina gövdesi çıkar:
  - **Health:** Kuzey.
  - **Attack:** Doğu.
  - **Utility:** Batı.
  - **Chance:** Güney.
  - **NajiMon gövdesi:** Kuzey-Doğu diyagonali.
  - **Pact dalı (Denge v4 adım 6):** Güney-Doğu diyagonali. Sınıf sinerjileri (Kinship, dört Bond) ve **ödünleşimli, birbirini dışlayan** üç yol çifti (§6.6).
  - **Echo dalı (Denge v4 adım 6):** Güney-Batı diyagonali. Her Rebirth yeni bir Node açar (§6.6); Act 1'de hiç görünmez.
  - **Stamina gövdesi:** Kuzey-Batı diyagonali. Endurance I–XI (her bölge için bir Max Stamina Node'u), Steady Pace ve Deep Breath (tüketim azaltma) (§2.6).
- **Element dağılımı:** her ana dalda 2 elementin Unlock + Pasif + Evolve zinciri vardır.
  - **Health:** Water, Life.
  - **Attack:** Fire, Air.
  - **Utility:** Earth, Void.
  - **Chance:** Light, Death.
- **Satın alma koşulu:** bir Node'un ilk seviyesi için **üst Node'unun en az 1 seviyesi** alınmış olmalıdır. Seviyeler tek tek alınır.
- **Kilit yok, fiyat sıralar (kullanıcı kararı 12 Aralık 2026 (2), §18):** üst basamak (Endurance II …) da alt basamağın 1 seviyesiyle açılır. Onu uzak tutan fiyattır: seviye merdiveni ve basamak kuralı (§6.3) üst basamağın ilk seviyesini alt basamağın son iki seviyesinin arasına koyar, ilk run'ın NodeCoin'i ona yetmez. (12 Aralık 2026'daki "alt basamak tam dolmadan açılmaz" kilidi kaldırıldı.)
- **Fiyat tabloları:** NC Node'larının her seviyesinin fiyatı ayrı ayrı tablodadır. MC Node'ları her zaman 1 MutateCoin'dir; Unlock ayrıca NodeCoin ister (aşağıda).
- **Alım sırasına göre fiyat (Round 56 D, karar 28 Aralık 2026):** bir element sınıfının Node'ları, o sınıfın **kaçıncı açıldığına** (yuva) göre fiyatlanır; oyuncu hangi sınıfı önce seçerse onunkiler ucuzdur, sonraki her sınıf daha pahalıdır (`Formulas.class_slot`, `Formulas.node_slot_cost`; `Profile.class_order`).
  - **Unlock:** 1 MutateCoin + NodeCoin ücreti, açılış sırasıyla {{X:slot_unlock_nc}}.
  - **Passive:** {{X:slot_passive_nc}}.
  - **Affinity:** ilk sınıfta {{X:slot_affinity_first}}, sekizincide {{X:slot_affinity_last}} (seviye 1–5).
  - **Evolved Start:** {{X:slot_evo_start_nc}} (NovajiMon'unki yuva dışıdır, kendi fiyatındadır).
  - Karo gerçek fiyatını gösterir; henüz açılmamış sınıfın Node'ları sıradaki yuvanın fiyatını gösterir ve ayrıntı panelinde "her yeni MajiMon daha pahalıdır" satırı vardır (`ui.nodes.slot_note`).
  - Profil sırayı ve her Node'a **gerçekten ödeneni** saklar (`Profile.node_paid`): respec tam olarak onu geri verir ve sırayı siler; şablon kendi sırasını yeniden oynar (`Profile.fill_template`); Rebirth sırayı siler. Eski kayıt (sürüm 1): sıra = ağaç sırası, yeniden ücret alınmaz, respec eski fiyatları geri verir (`SaveManager._to_v2`, `content.LEGACY_NODE_COSTS`).
- **Üst Node'lar (Round 56 D):** `evolve_<sınıf>`'ın üst Node'u `unlock_<sınıf>`'tır (Passive değil: Evolve için Passive almak gerekmez; çizgi aradaki Passive karosunun çevresinden dolanır, `node_tree_screen.gd::link_points`); Air / Void / Death'in Unlock'u Fire / Earth / Light'ın Unlock'una bağlıdır. **NovajiMon Evolve** {{X:novaji_evolve_nc}} NodeCoin'dir, MutateCoin istemez.
- **Ne zaman alınır:** yalnızca Node ekranında, yani run dışında (ölüm, Retreat veya Rebirth sonrası).
- **Respec (ücretsiz):** Node ekranında "Sıfırla" Root dışındaki bütün Node'ların NC ve MC bedelini tam iade eder. Respec yalnızca **run'lar arasında** yapılır. Run içinde ağaç değişmez; böylece run'daki birim fiyatı, Second Wind ve pasiflerle ilgili belirsizlik oluşmaz (inceleme s.8).
- **5 Node Template:** oyuncu mevcut ağacını 5 yuvadan birine kaydeder. "Uygula" respec yapar ve şablondaki Node'ları **en ucuzdan başlayarak** bakiye yettiğince alır. Auto-Node Architect (Rebirth) bunu her run sonunda otomatik yapar.
- **Mühürlü Node:** Fusion Synergy, ilk Rebirth'e kadar adı ve açıklaması "???" ile maskelenir ve alınamaz. Fusion sürprizi böylece Act 1'de korunur (inceleme s.8). Fusion sekmesi de Act 1'de "???" görünür.
- **Izgara konumu (Godot):** dal-yerel `(d = derinlik, l = şerit)` → ekran ızgarası. 1 hücre = 96 px önerilir.
  - Root `(0,0)`.
  - NajiMon gövdesi: `(d, −d)`. Stamina gövdesi: `(−d − l, −d + l)`.
  - Health: `(l, −d)`; Attack: `(d, l)`; Utility: `(−d, l)`; Chance: `(l, d)`.
  - Pact ve Echo Node'larının konumu sabittir (`grid` alanı): Pact `(d, d)` diyagonali ve iki yanı, Echo `(−d, d)` diyagonali.
  - Tablolardaki `ızgara` sütunu bu dönüşümün sonucudur.

### 6.2. Prolog ve Root

**Karar (§18, 8 Aralık 2026):** önce hikâye, sonra savaş; ölmeden (ya da Stamina bitmeden) Node ekranına geçilmez.

1. Yeni profilde **Revive**'a basılınca önce "Realm Collapse" ara sahnesi oynar (§11.4). Ara sahne bitince ilk run başlar.
2. İlk run **sıradan bir run'dır**: F1'den başlar, LunaMon ana karakterin yanındadır ve oyuncu Mouse ile savaşır. Run, can ya da Stamina bitince sona erer; Node'suz ~{{X:first_run_s}} sn sürer (§2.6).
3. Özet ekranından sonra Node ekranında yalnızca parlayan Root görünür: **MajiMon Awakening (1 NC)**. NodeCoin yalnızca kesimle gelir: hiç kesim yapamayan oyuncu Root'u bir sonraki run'da alır (kullanıcı kararı 12 Aralık 2026).
4. Root alınınca NajiMon satın alımı, 4 dal ve Stamina gövdesi açılır.

Ara sahne yalnızca profilin ilk run'ından önce oynanır. Simülasyon da ilk run'ı bu kuralla oynar.

### 6.3. Fiyat Üretimi (tek formül)

Her NC Node seviyesi için bir **hedef kat** (`tf_L`) vardır. Bu kat, tipik oyuncunun o seviyeyi satın alması beklenen kattır ve `tools/calibrate.py` ile üretilir. Kalibrasyonun kuralı: planlanan seviyeler alınmış bir oyuncunun her kattaki savaş fazlası hedef değeri tutturur; hedef oyun başında düşüktür ve katla birlikte artar, Boss katlarında Boss'un kesilebilir olması da aranır (`calibrate.py`: `S_EARLY`, `S_TARGET`, `MILESTONE_S`). Böylece oyun başı zorlar ve ağaç gücü kat kat düzgün dağılır.

- **Fiyat:** `Fiyat(L) = yuvarla(10^(C(tf_L) + {{P:node_cost_scale}}))`.
- **C(tf):** dayanak noktaları arasında doğrusal enterpolasyondur. Dayanaklar, o katta biten bir run'ın beklenen NodeCoin gelirinin sabit bir payıdır (`calibrate.py --fit`, `COST_FRACTION`); böylece her run birkaç Node seviyesi aldırır: {{X:node_anchors}}.
- **F100 sonrası:** kat başına +{{P:node_cost_slope_after}} (Act 2 Node'ları; efektif kat = kat + 6.64 × Rebirth).
- **Seviye merdiveni (kullanıcı kararı 12 Aralık 2026 (2), §18):** bir seviye, önceki seviyenin en az ×g'si ve en az 1 fazlasıdır; hedef kattan gelen fiyat daha yüksekse o kalır. g = max({{P:node_ladder_min}}, {{P:node_ladder_ratio}} − {{P:node_ladder_drop}} × log10(L1 fiyatı)): ilk seviyesi 1 NC olan Node'da ×{{P:node_ladder_ratio}} (1 → 4 → 16 → 64 → 260), pahalı Node'larda en az ×{{P:node_ladder_min}}. Böylece bir Node'un seviyeleri tek run'da değil birkaç run'a yayılarak alınır; ilk run (~10 NC) Endurance I'in 4. seviyesine (64 NC) ve Endurance II'ye (130 NC) yetmez (`content.apply_ladders`).
- **Basamak kuralı (kullanıcı kararı 10 Aralık 2026 (2), §18):** aynı ailenin bir üst basamağı doğrudan alt basamağa bağlıysa (Endurance I → II → … → XI, Majimon Might I → II), üst basamağın **ilk seviyesinin fiyatı, alt basamağın son iki seviyesinin fiyatları arasındadır** (5 seviyeli Node'da 4. ile 5. seviye arası). Böylece alt basamağı dört seviye alan oyuncu "biraz daha verip üst basamağı açayım mı" seçimini yapar; alt basamak neredeyse dolmadan üst basamağa para yetmez. Hesap (12 Aralık 2026 (2)): alt basamağın merdiveni önce kurulur; üst basamağın hedef kattan gelen ilk fiyatı alt basamağın sondan bir önceki seviyesini geçmiyorsa ikisinin geometrik ortasına çekilir; ham fiyat alt basamağın son seviyesini bir merdiven adımından az aşıyorsa da araya çekilir (12 Aralık 2026 (3): fiyat eğrisi gerilince Endurance VI–IX kuralın dışına taşıyordu; `content.apply_ladders`). Çok daha yüksekse (NajiMon Mastery II gibi 2. kademe duvarları, Critical Power III) o kalır.
- **2. kademe duvarları (12 Aralık 2026 (3), test raporunun önerisi 3):** Sharp Click II, Vitality II, Regeneration II ve NajiMon Mastery II'nin seviye hedef katları F37–43'e indi (`content.NODE_LEVEL_TF_FIX`); bir önceki anlamlı alımın ~×10–30'u kadardır (önce ×100'ün üstü, oyuncu ~2 saat anlamlı bir şey alamıyordu). Fiyat eğrisinin F10 sonrası gerilmesi {{P:node_cost_stretch}}, tf 10–{{X:node_lift_end}} arasında yükselip sonra sabit kalan kaldırması +{{P:node_cost_lift}} (log10) olur (14 Aralık 2026 (2), MC Round 28: önce tf 10–20; F30 duvarı); ilk Node'lar (tf ≤ 10) değişmez. Bitirilen bölgeler atlanınca Act 1 2.1 saate inmişti; yalnızca gerilmeyle yapılınca F90 duvarı 14 run'a çıktı. Resolve yük başına {{P:resolve_per_stack}} (önce 0.05). Steady Pace seviye başına −%10'dur (önce −%5).
- **Endurance III istisnası (kullanıcı kararı 12 Aralık 2026 (4)):** basamak kuralı korunur, yalnızca Endurance III'ün ilk seviyesi Endurance II'nin **son** seviyesinin ×{{P:chain_above_mult}} katıdır (`content.CHAIN_ABOVE`; 4.1K → 8.2K) ve etkisi seviye başına +%50'dir (önce +%100): Endurance II dolmadan III'e para yetmez ve tek bir Node oyunu kırmaz. Endurance IV ve sonrası kurala göre III'ün son iki seviyesinin arasındadır.
- **Seviye sayısı (kullanıcı kararı 12 Aralık 2026 (2), §18):** Node'lar 1, 2, 3, 4 ya da 5 seviyelidir ({{X:node_level_mix}}); oyuncu her Node'da 5 seviye almaz. Seviye sayısı değişen Node'larda toplam etki korunur, seviye başına değer büyür (örn. Endurance V: 2 × %100, Crit Chance I: 2 × %5; `content.RELEVEL`).
- **Oyun başı (karar §18):** ilk Node'lar 1–2 NodeCoin'dir (Endurance I ve Sharp Click I'in ilk seviyeleri 1 NC); fiyatlar hedef katla birlikte üstel büyür.
- **Yuvarlama:**
  - 100'ün altı tam sayıya yuvarlanır.
  - 100 ve üstü ilk 2 anlamlı basamağa yuvarlanır (1234 → 1200).
  - Yarım değerler yukarı yuvarlanır (16.5 → 17). Excel `ROUND` ve GDScript `round()` ile aynıdır; Python'un `round()` fonksiyonu (16.5 → 16) kullanılmaz.
  - Her seviye **ayrı** yuvarlanır. Tekli ve toplu alım aynı bedeli verir (inceleme s.3).
- **Yetişme kontrolü:** bir seviye o anda alınamıyorsa bile, oyuncu birkaç kat sonra o kadar NC'yi tek run'da kazanır. Simülasyonda NC'si yetmediği için hiç Node alamadan biten run yoktur.

{{T:node_summary}}

### 6.4. MutateCoin Bütçesi

- **Act 1 bütçesi:** 10 Region Boss (F10…F100) → **10 MC**. 8 element Unlock + 8 Evolve = **16 MC** (NovajiMon Evolve NodeCoin ile alınır, Round 56 D). Act 1'de oyuncu sınıf çeşitliliği ile evrim derinliği arasında seçim yapar (inceleme s.3); sim'in oyuncusu F90'a 6 MajiMon ve 4–5 Evolved ile gelir.
- **Act 2 bütçesi:**
  - Her Rebirth döngüsünde Boss'ların ilk kesim hakları yenilenir.
  - Mutate Abundance I (2 MC/Boss) ve II (3 MC/Boss, +2 MC/Rebirth) ile tüm ağaç 1–2 döngüde tamamlanır.
  - Remembered Path korunan Boss'ların MC'sini Rebirth anında verir (§7.3).
- **Simülasyonun MC sırası (önerilen varsayılan):** Fire, Light, Fire Evolve, Water, Light Evolve, Earth, Water Evolve, Death, Earth Evolve, Air, sonra kalanlar; sıradaki Unlock'un NodeCoin ücreti yetmiyorsa MutateCoin onu bekler (`sim.buy_mc_nodes`). Oyuncu bunu serbestçe değiştirir; simülasyon farklı sıralarla da akış kurallarını sağlar.

### 6.5. Dal Tabloları

Sütunlar:

- **sv:** en yüksek seviye.
- **para:** NC veya MC.
- **fiyatlar:** L1…Lmax.
- **hedef kat:** her seviyenin kalibre edilmiş `tf` değeri. Act 2 Node'larında efektif kattır.
- **etki:** seviye başına; aynı Node'un seviyeleri toplanır.

#### Root ve NajiMon Gövdesi

{{T:nodes:root+naji}}

#### Stamina Gövdesi (Kuzey-Batı)

{{T:nodes:stamina}}

#### Health (Kuzey) — Water, Life

{{T:nodes:health}}

#### Attack (Doğu) — Fire, Air

{{T:nodes:attack}}

#### Utility (Batı) — Earth, Void

{{T:nodes:utility}}

#### Chance (Güney) — Light, Death

{{T:nodes:chance}}

#### Pact (Güney-Doğu) — sınıf bağları ve ödünleşimli yollar

{{T:nodes:pact}}

#### Echo (Güney-Batı) — Rebirth dalı

{{T:nodes:echo}}

### 6.6. Derin Ağaç: Bağlar, Ödünleşimli Yollar ve Rebirth Dalı

**Karar (§18, 9 Aralık 2026 (7), Denge v4 adım 6):** ağaç yalnızca "+% güç" satırlarından oluşmaz; oyun tarzını değiştiren seçimler içerir. Respec ücretsiz olduğu için her seçim run'lar arasında geri alınabilir: amaç ceza değil, **her run'dan önce bir karar**.

- **Kinship (`per_class`):** etkisi sahnedeki **farklı sınıf sayısıyla** çarpılır (NajiMon dahil; Fusion, bileşen sınıflarını sayar). Tek sınıfa yüklenen ordu az, çeşitli ordu çok kazanır.
- **Bond Node'ları (`needs`):** etki yalnızca iki sınıf da sahnedeyken çalışır (pasiflerle aynı "sahnede" kuralı). Dört bağ sekiz elementi eşler: Radiant (Fire + Light), Wraith (Death + Air), Mire (Water + Earth), Cycle (Void + Life). MutateCoin'i hangi sınıflara harcayacağın artık ağaçtaki bağlarla birlikte düşünülür.
- **Ödünleşimli yollar (`excludes`):** üç çift; çiftten yalnızca biri alınabilir (diğeri "Barred" görünür). Her biri bir şeyi büyütür, başka bir şeyi küçültür:
  - **Glass Cannon** (hasar ↑, Max HP ↓) ya da **Iron Hide** (Max HP ↑, hasar ↓).
  - **Spellblade** (Mouse ↑, Majimon ↓) ya da **Beastmaster** (Majimon ↑, Mouse ↓).
  - **Marathoner** (Max Stamina ↑, MonCoin ↓) ya da **Plunderer** (MonCoin ↑, Max Stamina ↓).
  - Eksi değerli `pct` etkiler aynı kuralla işlenir: her Node ayrı kaynaktır, kaynaklar çarpılır (§3.6).
- **Echo dalı (`req_rebirth`):** altı Node; her biri belirli bir Rebirth sayısında açılır (R1, R2, R3, R4, R6, R8). Act 1'de (R0) ağaçta hiç çizilmez; sonrasında sırası gelmemiş olanlar "Rebirth N" etiketiyle mühürlü görünür. Node ağacı her Rebirth'te sıfırlandığı için Echo Node'ları her döngüde yeniden alınır ve döngünün artan NodeCoin'ine yeni bir hedef verir.
- **Element Affinity (kullanıcı kararı 10 Aralık 2026 (3)):** sekiz Node, her biri kendi elementinin Evolve Node'unun yanında (`fire_affinity` … `death_affinity`; 5 seviye, seviye başına +%40, stat `element_dmg_pct:<element>`). Elementin temel ve Evolved formunu güçlendirir; **bir Fusion iki elementinin bonusunu da çarparak alır** (Fire Affinity 5 + Water Affinity 5 → FajiMon ×3, WajiMon ×3, Fire+Water Fusion ×9). Böylece iki elementi birlikte geliştirip Fusion yapmak gerçek bir build olur; Act 2'nin Element Kalkanı (§3.1) bu build'i gerekli kılar. Simge: elementin ikinci PixelLab amblemi (`elem_<element>_b`).
- **Head Start ve Auto Floor Start (kullanıcı kararı 10 Aralık 2026 (3)):** Auto Floor Start anahtarı Node alınınca **kapalı** başlar; oyuncu Auto şeridinden açar (MC Round 25, `Profile.DEFAULT_AUTOMATION`). Utility dalında Auto-Upgrade'in yanında. **Head Start** (5 seviye) her run'a başlangıç katının seviye başına {{X:head_start_1}} katlık MonCoin gelirini verir (Head Start II / III: {{X:head_start_2}} / {{X:head_start_3}}; Head Start II, Head Start I'e bağlıdır). **Upgrade Cap I** Head Start'a bağlı değildir: Head Start I ile aynı ebeveyne (Armor I) bağlanır (karar 17 Aralık 2026, Round 52) (`head_start`, `Formulas.head_start_moncoin`); oyuncu ordusunu Revive durağında kurar, sonra Start Floor'a basar (§2.4). **Auto Floor Start** (1 seviye, `auto_wave_start`) durağı otomatik alım harcadıktan hemen sonra kendiliğinden bitirir; Auto şeridindeki **Start** anahtarıyla açılıp kapanır.
- **Kat akışı Node'ları (kullanıcı kararı 10 Aralık 2026 (5)):** dalga kalktığı için **Wave Density** → **Crowd Density** oldu (seviye başına katın {{P:density_slots}} yuva daha; katın coin'i o oranda artar), **Continuous Wave** → **Swift March** oldu (kat geçişi {{P:floor_transition_s}} sn → {{P:swift_march_transition_s}} sn), **Wave Rush** → **Enemy Rush** (etkisi aynı: düşman yürüme hızı).
- **Fiyat:** yeni Node'ların seviye hedef katları `content.NODE_LEVEL_TF`'tedir (kalibrasyon dosyasında kaydı olmayan Node'lar).
- **Fiyat gerilmesi (son ayar):** Node fiyat eğrisine tf 10'dan sonra `node_cost_stretch` ({{P:node_cost_stretch}} log10 / 90 kat) eklenir. İlk Node'lar 1–2 NC kalır; ileri Node'lar pahalanır. Neden: yetenekler, Tüccar, Skill Mastery ve yeni Node'lar oyuncuyu güçlendirdi; güç artışı bedavaya gelmesin diye ilerleme hızı NodeCoin tarafında dengelendi (§16).

## 6. Normal Node Ağacı ({{X:node_count}} Node)

### 6.1. Mimari, Satın Alma ve Respec

- **Yapı:** ortada **MajiMon Awakening (Root)** bulunur. Ondan dört ana dal, bir NajiMon gövdesi ve bir Stamina gövdesi çıkar:
  - **Health:** Kuzey.
  - **Attack:** Doğu.
  - **Utility:** Batı.
  - **Chance:** Güney.
  - **NajiMon gövdesi:** Kuzey-Doğu diyagonali.
  - **Stamina gövdesi:** Kuzey-Batı diyagonali. Endurance I–XI (her bölge için bir Max Stamina Node'u), Steady Pace ve Deep Breath (tüketim azaltma) (§2.6).
- **Element dağılımı:** her ana dalda 2 elementin Unlock + Pasif + Evolve zinciri vardır.
  - **Health:** Water, Life.
  - **Attack:** Fire, Air.
  - **Utility:** Earth, Void.
  - **Chance:** Light, Death.
- **Satın alma koşulu:** bir Node'un ilk seviyesi için **üst Node'unun en az 1 seviyesi** alınmış olmalıdır. Seviyeler tek tek alınır.
- **Fiyat tabloları:** NC Node'larının her seviyesinin fiyatı ayrı ayrı tablodadır. MC Node'ları her zaman 1 MutateCoin'dir.
- **Ne zaman alınır:** yalnızca Node ekranında, yani run dışında (ölüm, Retreat veya Rebirth sonrası).
- **Respec (ücretsiz):** Node ekranında "Sıfırla" Root dışındaki bütün Node'ların NC ve MC bedelini tam iade eder. Respec yalnızca **run'lar arasında** yapılır. Run içinde ağaç değişmez; böylece run'daki birim fiyatı, Second Wind ve pasiflerle ilgili belirsizlik oluşmaz (inceleme s.8).
- **5 Node Template:** oyuncu mevcut ağacını 5 yuvadan birine kaydeder. "Uygula" respec yapar ve şablondaki Node'ları **en ucuzdan başlayarak** bakiye yettiğince alır. Auto-Node Architect (Rebirth) bunu her run sonunda otomatik yapar.
- **Mühürlü Node:** Fusion Synergy, ilk Rebirth'e kadar adı ve açıklaması "???" ile maskelenir ve alınamaz. Fusion sürprizi böylece Act 1'de korunur (inceleme s.8). Fusion sekmesi de Act 1'de "???" görünür.
- **Izgara konumu (Godot):** dal-yerel `(d = derinlik, l = şerit)` → ekran ızgarası. 1 hücre = 96 px önerilir.
  - Root `(0,0)`.
  - NajiMon gövdesi: `(d, −d)`. Stamina gövdesi: `(−d − l, −d + l)`.
  - Health: `(l, −d)`; Attack: `(d, l)`; Utility: `(−d, l)`; Chance: `(l, d)`.
  - Tablolardaki `ızgara` sütunu bu dönüşümün sonucudur.

### 6.2. Prolog ve Root

**Karar (§18, 8 Aralık 2026):** önce hikâye, sonra savaş; ölmeden (ya da Stamina bitmeden) Node ekranına geçilmez.

1. Yeni profilde **Revive**'a basılınca önce "Realm Collapse" ara sahnesi oynar (§11.4). Ara sahne bitince ilk run başlar.
2. İlk run **sıradan bir run'dır**: F1'den başlar, LunaMon ana karakterin yanındadır ve oyuncu Mouse ile savaşır. Run, can ya da Stamina bitince sona erer; Node'suz ~{{X:first_run_s}} sn sürer (§2.6).
3. Özet ekranından sonra Node ekranında yalnızca parlayan Root görünür: **MajiMon Awakening (1 NC)**. İlk run, oyuncu hiç düşman kesemese bile Root'un fiyatını garanti eder.
4. Root alınınca NajiMon satın alımı, 4 dal ve Stamina gövdesi açılır.

Ara sahne yalnızca profilin ilk run'ından önce oynanır. Simülasyon da ilk run'ı bu kuralla oynar.

### 6.3. Fiyat Üretimi (tek formül)

Her NC Node seviyesi için bir **hedef kat** (`tf_L`) vardır. Bu kat, tipik oyuncunun o seviyeyi satın alması beklenen kattır ve `tools/calibrate.py` ile üretilir. Kalibrasyonun kuralı: planlanan seviyeler alınmış bir oyuncunun her kattaki savaş fazlası hedef değeri tutturur; hedef oyun başında düşüktür ve katla birlikte artar, Boss katlarında Boss'un kesilebilir olması da aranır (`calibrate.py`: `S_EARLY`, `S_TARGET`, `MILESTONE_S`). Böylece oyun başı zorlar ve ağaç gücü kat kat düzgün dağılır.

- **Fiyat:** `Fiyat(L) = yuvarla(10^(C(tf_L) + {{P:node_cost_scale}}))`.
- **C(tf):** dayanak noktaları arasında doğrusal enterpolasyondur. Dayanaklar, o katta biten bir run'ın beklenen NodeCoin gelirinin sabit bir payıdır (`calibrate.py --fit`, `COST_FRACTION`); böylece her run birkaç Node seviyesi aldırır: {{X:node_anchors}}.
- **F100 sonrası:** kat başına +{{P:node_cost_slope_after}} (Act 2 Node'ları; efektif kat = kat + 6.64 × Rebirth).
- **Artış koruması:** bir seviye, önceki seviyenin en az ×1.10'u ve en az 1 fazlası olacak şekilde düzeltilir (küçük fiyatlarda da her seviye bir öncekinden pahalıdır).
- **Oyun başı (karar §18):** ilk Node'lar 1–2 NodeCoin'dir (Endurance I ve Sharp Click I'in ilk seviyeleri 1 NC); fiyatlar hedef katla birlikte üstel büyür.
- **Yuvarlama:**
  - 100'ün altı tam sayıya yuvarlanır.
  - 100 ve üstü ilk 2 anlamlı basamağa yuvarlanır (1234 → 1200).
  - Yarım değerler yukarı yuvarlanır (16.5 → 17). Excel `ROUND` ve GDScript `round()` ile aynıdır; Python'un `round()` fonksiyonu (16.5 → 16) kullanılmaz.
  - Her seviye **ayrı** yuvarlanır. Tekli ve toplu alım aynı bedeli verir (inceleme s.3).
- **Yetişme kontrolü:** bir seviye o anda alınamıyorsa bile, oyuncu birkaç kat sonra o kadar NC'yi tek run'da kazanır. Simülasyonda NC'si yetmediği için hiç Node alamadan biten run yoktur.

{{T:node_summary}}

### 6.4. MutateCoin Bütçesi

- **Act 1 bütçesi:** 10 Region Boss (F10…F100) → **10 MC**. 8 element Unlock + 9 Evolve (NovajiMon dahil) = **17 MC**. Act 1'de oyuncu sınıf çeşitliliği ile evrim derinliği arasında seçim yapar (inceleme s.3).
- **Act 2 bütçesi:**
  - Her Rebirth döngüsünde Boss'ların ilk kesim hakları yenilenir.
  - Mutate Abundance I (2 MC/Boss) ve II (3 MC/Boss, +2 MC/Rebirth) ile tüm ağaç 1–2 döngüde tamamlanır.
  - Remembered Path korunan Boss'ların MC'sini Rebirth anında verir (§7.3).
- **Simülasyonun MC sırası (önerilen varsayılan):** Fire, Light, Fire Evolve, Death, Light Evolve, Air, Death Evolve, Air Evolve, NovajiMon Evolve, sonra kalanlar. Oyuncu bunu serbestçe değiştirir; simülasyon farklı sıralarla da akış kurallarını sağlar.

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

# MAJIMON — Game Design Document v2.0 (Final)

**Tür:** 2D Top-Down Elemental-Fusion Roguelite Node-Base Incremental · **Platform:** PC (Steam) · **Motor:** Godot 4.x (GDScript)
**Sürüm:** 2.0 (Final) · **Tarih:** 7 Aralık 2026 · **Denge dosyası:** Majimon_Balance_v2.0.xlsx · **Oyun verisi:** godot_data/*.json

## 0. Bu Belge Nasıl Okunur

### 0.1. Tek veri kaynağı kuralı

Bu belgedeki **her sayı** tek bir kaynaktan üretilir: `tools/content.py`. Aynı kaynaktan üç çıktı alınır:

| Çıktı | Üreten script | Kim kullanır |
|---|---|---|
| Majimon_GDD_v2.0.md / .docx (bu belge) | tools/build_gdd.py | Tasarım ve geliştirme ekibi |
| Majimon_Balance_v2.0.xlsx | tools/build_excel.py | Denge incelemesi (canlı formüller) |
| godot_data/*.json | tools/export_json.py | Godot oyunu (çalışma zamanında okunur) |

Bir sayı değişecekse **yalnızca content.py** değişir, ardından `python tools/sim_report.py && python tools/build_gdd.py && node tools/md2docx.js && python tools/build_excel.py && python tools/export_json.py && python tools/crosscheck.py` çalıştırılır. Godot koduna sayı gömülmez; kod yalnızca JSON'daki id'leri ve formülleri bilir.

### 0.2. Oyun Dili, Kimlikler ve Terimler

**Karar (kullanıcı, 7 Aralık 2026): oyun tamamen İngilizcedir.** Bu belge tasarım dili olarak Türkçe yazılmıştır; oyuncunun gördüğü hiçbir metin Türkçe değildir.

- **Kapsam:** menüler, HUD, düğmeler, ipuçları, Node/kart/Rebirth açıklamaları, sınıf ve yetenek adları, hikâye altyazıları, başarımlar, hata/onay pencereleri ve Steam mağaza sayfası İngilizcedir.
- **Kimlikler:** tüm id'ler küçük harf, `snake_case` ve İngilizcedir (`sharp_click_1`, `rb_remembered_path`, `prismatic_resonance`). Kayıt dosyası anahtarları ve dosya adları da İngilizcedir.
- **Metin kaynağı:** oyundaki her metin `res://i18n/strings.csv` dosyasındaki bir anahtardan gelir (`keys,en`; yalnızca İngilizce sütun). Godot'ta `tr("ui.menu.revive")` ile okunur; `.gd` ve `.tscn` dosyalarına oyuncuya görünen metin yazılmaz. Tam katalog: §21.
- **Türkçe alanlar:** `content.py` içindeki `desc_tr`, `text_tr`, `name_tr` ve `theme` alanları yalnızca bu belge içindir. `export_json.py` bunları oyuna aktarmaz.
- **Biçim:** sayılar İngilizce biçimdedir (ondalık nokta: `1.25M`; binlik ayırıcı: `100,000`). Süreler `s` / `min` / `h`, yüzdeler `+25%` biçimindedir.
- **Yazı tipi:** yalnızca Basic Latin (ASCII) ve şu semboller gerekir: ★ × → – — … · (§13.1).
- **Denetim:** `tools/crosscheck.py` her İngilizce metni tarar. Türkçe harf (ç ğ ı ö ş ü İ), boş metin veya izinsiz sembol bulursa üretimi durdurur (§15.6, test 11).

**Terimler (tasarım dili → oyundaki İngilizce terim):** bu belgede Türkçe geçen kavramlar oyunda aşağıdaki adlarla görünür. "Run", "Node", "Boss", "Fusion" gibi zaten İngilizce olan terimler aynen kalır.

| Tasarım terimi (GDD) | Oyundaki terim (EN) |
|---|---|
| Kat | Floor |
| Dalga | Wave |
| Bölge | Region |
| Ana karakter | Hero |
| Ordu | Army |
| Ön Sıra | Front Line |
| Arka Sıra | Backline |
| Sürü | Swarm |
| Tank | Tank |
| Region Boss / Bölge Boss'u | Region Boss |
| Milestone Boss | Milestone Boss |
| Dalga Öfkesi | Wave Rage |
| Boss Öfkesi | Boss Rage |
| Sendeleme | Stagger |
| Can / Max HP | HP / Max HP |
| Can yenileme | Health Regen |
| Zırh | Armor |
| Kritik şansı / hasarı | Crit Chance / Crit Damage |
| Saldırı hızı | Attack Speed |
| Yetenek (skill) | Skill |
| Bekleme süresi | Cooldown |
| Yenilenme / Canlanma | Revive |
| Geri çekil | Retreat |
| Rekor Boss | Record Boss |
| Boss geçişi | Boss Pass |
| Hızlı tırmanış bölgesi | Blitz |
| Seyir bölgesi | Cruise |
| Yeni kat (rekor üstü) | New Ground |
| Run özeti | Run Summary |
| Prolog | Prologue |
| Node ağacı | Node Tree |
| Dal | Branch |
| Şablon | Template |
| Mühürlü | Sealed |
| Ücretsiz sıfırlama | Respec |
| Evrim | Evolve |
| Birleşim Masası | Fusion Table |
| Koleksiyon | Collection |
| Yıldız (★) | Star (★) |
| Kart teklifi | Card Offer |
| Nadirlik | Rarity |
| Yenileme hakkı | Reroll |
| Yığın | Stack |
| Yeniden doğuş | Rebirth |
| Kapı Boss'u | Gate Boss |
| Sonsuz mod | Endless Mode |
| Sonsuz Yükseliş | Eternal Ascension |
| Ebedi Güç | Eternal Power |
| Pasif | Passive |
| Element avantajı | Element Advantage |
| Başarım | Achievement |

### 0.3. Formül gösterimi

- `F` = kat numarası, `L` = seviye, `R` = Rebirth sayısı, `k` = o run'da o sınıftan alınmış birim sayısı.
- `Π(1+x)` = farklı kaynakların çarpımı; `Σ` = toplam. Ayrıntı: §3.6 Stat Birleştirme Kuralı.
- Tüm para ve hasar değerleri **64-bit float** olarak tutulur ve hesaplamada **yuvarlanmaz**; yalnızca Node fiyatları tam sayıdır (§6.3). MutateCoin, Rebirth Coin, seviyeler ve sayaçlar **int**'tir.

### 0.4. v1.0 → v2.0 özeti

- Oyuncu güç eğrisi eksiksiz tanımlandı. Mouse, Realm Upgrade, ordu, Evolve, Fusion, kart ve Node etkileri tek bir formül zinciriyle hesaplanıyor (§3–§5).
- Node fiyatları sabit tier aralıklarından değil, **her seviyenin hedef katından** üretiliyor. Bu hedef katlar, 6 farklı tohumla çalışan denge simülatörüyle kalibre edildi (§6.3, §16).
- Kullanıcının akış kuralları kabul ölçütü olarak tanımlandı ve simülatörle doğrulandı:
  - **Normal Boss:** en fazla 3 run.
  - **Ölüm sonrası Node:** neredeyse her ölümde en az 1 Node alınıyor.
  - **Momentum Climb:** her run F1'den başlar; kesilmiş Boss'lar tekrar çıkmaz, geçilmiş katlar Blitz ile hızla geçilir.
- Floor Skip I/II Node'ları kaldırıldı. Ara sürümdeki checkpoint seçici, Stipend, Hazırlık ekranı ve telafi kartları da kaldırıldı; yerlerine **Momentum Climb** (Rekor Boss, Boss Pass, Blitz, Trail Memory) geldi (§2.4).
- **Kartlar Boss'tan bağımsız:** her 10 katta bir kart hakkı birikir; seçim ekranı kendiliğinden açılmaz, oyuncu HUD'daki Select Card butonuyla istediğinde seçer (§9.1).
- **Arayüz modern:** karakterler ve dünya pixel art; arayüz yuvarlak köşeli, yumuşak gradyanlı, Fredoka + Nunito yazı tipli (§12.2.1, §13.1).
- Belirsiz kalan tüm kurallar karara bağlandı:
  - **Kartlar:** teklif algoritması (§9.3).
  - **Kayıt:** run ortasında çıkış (§14.3).
  - **Boss:** kontrol etkileri, öfke, yetenek bütçesi (§3.4).
  - **Endless:** F999'a kadar kendi kendini dengeleyen ilerleme (§8).
- v1.0 incelemesindeki her madde §17'de tek tek karşılandı. Tüm tasarım kararları §18 Karar Kaydı'ndadır.

## 1. Yönetici Özeti ve Oyun Vizyonu

### 1.1. Tek Cümlelik Özet

**Majimon**, oyuncuların düşman sürülerine karşı önce tıklama ve ardından otomatik saldırılarla direnerek kendi **Majimon** ordularını kurduğu, aynı sınıfları birleştirerek **Evolve** ettiği, farklı elementleri üçlü füzyonla bir araya getirdiği ve her ölüm sonrası kalıcı **Node Ağacı** ile **Rebirth** sistemleri üzerinden güçlenerek iki perdelik bir dünyayı kurtardığı **2D Pixel Top-Down Elemental-Fusion Roguelite Node-Base Incremental** oyunudur.

### 1.2. Oyun Kimlik Kartı

| Özellik | Tanım |
|---|---|
| Oyun Adı | Majimon (çalışma başlığı) |
| Tür | 2D Top-Down Elemental-Fusion Roguelite Node-Base Incremental |
| Platform | PC — Steam (offline kazanç yok; aktif oturum odaklı premium PC oyunu), Steam Deck uyumlu |
| Motor | Godot 4.x, GDScript; dahili çözünürlük 640×360, integer scaling |
| Görsel stil | 2D pixel art, yukarıdan bakış, sola akan 3 katmanlı harita |
| İçerik | 2 Act (F1–F200) + Endless (F201–F999), 20 bölge, 100 Monster, 9 temel + 9 Evolved Majimon, 28 Fusion, 42 kart, 79 Normal Node, 16 Rebirth Node + Crown of Eternity + Eternal Power |
| Oynanış süresi (simülasyon) | Act 1 ≈ 3.95 sa · F200 ≈ 17.2 sa · Endless (F201–F999) ≈ 12.7 sa; gerçek oyuncu ≈ ×1.3–1.5 |
| Denge kaynağı | tools/content.py → Majimon_Balance_v2.0.xlsx ve godot_data/*.json (tek kaynak) |
| Oyun dili | Yalnızca İngilizce: oyunda görünen her metin İngilizcedir (§0.2, §21). Bu tasarım belgesi Türkçedir. |

### 1.3. Hedef Kitle ve Oyuncu Fantezisi

- **Hedef Kitle:** Nodebuster, Vampire Survivors, Brotato, Loop Hero, Digimon/Pokémon evrim mekanikleri ve derin Incremental / Prestige ağaçlarını seven PC/Steam oyuncuları.
- **Oyuncu Fantezisi:** Tek bir tıklama ve tek bir sade yaratıkla başlayan savunmasız bir maceracıdan, arkasında element fırtınaları estiren, kara delikler ve süpernovalar patlatan seçkin bir Majimon ordusunun komutanına dönüşmek; her yeni denemede (Run) ve her **Rebirth** sonrasında hissedilir bir güç sıçraması yaşamak.

### 1.4. Tasarım Sütunları

1. **Kesintisiz Gelişim Hissi (kabul ölçütü).** Bu sütun, simülasyonla doğrulanmış sayısal kurallarla tanımlanır:
   - Oyuncu neredeyse her ölümde en az 1 Node seviyesi alır. Simülasyonda NodeCoin'i yetmediği için hiç Node alamadan biten run oranı %0'dır.
   - Normal bir Region Boss'u (F10, F20, … F50/F100/F150/F200 hariç) kesmek, o bölgeye ilk girişten itibaren **en fazla 3 run** sürer.
   - Milestone Boss'ları (her 50 katta bir) biraz daha zorlu olabilir: 1–5 run.
   - Her run F1'den başlar, ama geçilmiş katlar Momentum Climb ile hızla geçilir: kesilmiş Boss'lar tekrar çıkmaz (Boss Pass), alt katlar tek seferde düşer (Blitz). Rekor Boss'un üstüne çıkış birkaç dakika sürer (§2.4).
2. **Temiz Sahne, Görkemli Etki.** Her benzersiz Majimon formundan sahnede en fazla 1 büyük sprite bulunur. Güç artışı kopya yerine Öz Birikimi (xN), Yıldız (★) ve büyüyen efektlerle gösterilir (§4.2).
3. **Esnek Build Özgürlüğü.** Act 1'de 10 Boss 10 MutateCoin verir. Oysa tüm sınıflar ve evrimler için 17 MC gerekir. Bu yüzden oyuncu sınıf çeşitliliği ile evrim derinliği arasında seçim yapar. Respec run'lar arasında ücretsizdir ve 5 Node Template bulunur.
4. **Sürtünmesiz Otomasyon.** Tekrar eden işler, sıkıcılık eşiğinden önce Node ve Rebirth ağaçlarıyla otomatikleşir:
   - **Tıklama:** Auto-Strike, ~F22.
   - **Upgrade:** Auto-Upgrade, ~F29.
   - **Kart seçimi:** Auto-Pick Cards, ~F60 (en yüksek nadirliği seçer; Realm'de aç/kapa).
   - **Birim alma:** Auto-Recruit, R1–R2.
   - **Evolve:** Auto-Evolve.
   - **Fusion:** Auto-Fusion.
   - **Node yerleşimi:** Auto-Node.

### 1.5. Kapsam Dışı Kurallar (Non-Goals)

- **Offline Kazanç Yoktur:** Oyun kapalıyken kaynak birikmez; tüm ilerleme aktif oynanış ve stratejik run optimizasyonuna dayanır.
- **Refleks / Kaçınma (Dodge / Parry) Yoktur:** Savaş tamamen **DPS Check**, zırh (Armor), can yenileme (Regen), hedef önceliği ve element sinerjisi üzerine kuruludur.
- **Kopya Sprite Kalabalığı Yoktur:** Sahnede aynı Majimon sınıfının birden fazla kopyası yan yana dizilmez.
- **Erken Spoiler Yoktur:** **Rebirth** ve **Act 2** mekanikleri 100. Floor'daki Act 1 Final Boss'u kesilene kadar oyuncuya açıklanmaz; Fusion sekmesi kilitli ve gizemli tutulur.

## 2. Temel Oynanış Döngüsü ve Oyun Modları

### 2.1. Üç Katmanlı Döngü

| Katman | Akış | Ritim (simülasyon) |
|---|---|---|
| Mikro (savaş) | Sağdan gelen dalgalara Mouse ve Majimon ordusuyla saldır. MonCoin ve NodeCoin topla. Sağ panelden Upgrade, Majimon, Evolve ve (Act 2'de) Fusion al. | Saniyeler |
| Mezo (run ve Node) | 10 dalga = 1 kat; her 10. katta Region Boss. Boss kesilince MutateCoin (döngüde ilk kesimde) gelir ve Boss Rekor Boss olur. Her 10 katta bir kart hakkı birikir; oyuncu kartını HUD'daki **Select Card** butonuyla istediği an seçer (§9.1). Can 0 olunca run biter. Node ağacında kalıcı güçlenme alınır, Revive ile her zaman F1'den tekrar girilir; geçilmiş katlar Momentum Climb ile hızla geçilir (§2.4). | Run medyanı ~14.4 dk / ~79.2 kat |
| Makro (Rebirth, Act 2, Endless) | Kapı Boss'unu kes (R0: F100, R1: F110 … R9: F190). Rebirth yap: x10 MonCoin, x3 NodeCoin, +1 RC ve +10 kat kazanılır. F200 = Crown → Endless F201–F999. | Act 1 ~3.95 sa · F200 ~17.2 sa · Endless ~12.7 sa |

### 2.2. Realm ve "Revive" Felsefesi

Oyunun geçtiği dünyaya şimdilik **Realm** adı verilir; ana karakterin adını oyuncu belirler. Oyunda klasik "Start" veya "Play" butonu yoktur. Oyuncu ister ana menüden, ister ölüm özet ekranından, ister Node ekranından oyuna girerken her zaman **Revive** butonuna basar. Bu tercih, ölümün bir yenilgi değil, kalıcı güçlenme döngüsünün doğal bir parçası olduğunu vurgular.

### 2.3. Dalga, Kat ve Boss Akışı

**Kat:** 10 dalgadan oluşur. Son dalga temizlenince **kat geçişi** gelir: 4 sn yürüme animasyonu. Bu sırada coin'ler toplanır ve otomatik kayıt alınır.

**Dalga:** dalga başına düşman **yuvası** = 2 + Wave Density seviyesi (en fazla 7). Yuvaların hangi düşman rolüyle dolacağı sabit bir desenle belirlenir:

- **Rol formülü:** dalga `w` (0–9) ve yuva `i` için `rol = WAVE_PATTERN[(w + 3·i) mod 10]`.
- **Rol kilitleri:** bir rolün açılış katından önce o yuvaya Ön Sıra gelir (§3.2).
- **Sürü:** "Sürü" yuvası tek düşman değil, 3 kişilik bir gruptur.

**Doğuş zamanlaması:**

- **Yuva arası:** yuva `i`, dalga başlangıcından `i × 0.6` sn sonra sahnenin sağ kenarından (440 px uzaktan) doğar.
- **Hızlı doğma kuralı:** sahnede canlı düşman kalmadıysa sıradaki yuva **beklemeden** hemen doğar. Böylece güçlü oyuncu boş ekranda beklemez.
- **Dalga arası:** bir dalga tamamen temizlenince sonraki dalga 2 sn sonra başlar. Continuous Wave açıkken bu süre 0.5 sn'dir.

**Region Boss:** her 10. katın (10) 10 dalgası bittikten sonra gelir. Boss kesilince sırasıyla şunlar olur:

1. Ödüller verilir: 10x Ön Sıra coin'i (Milestone'da 20x) ve döngüde ilk kesimse MutateCoin.
2. Ana karakter Max HP'nin %100'üne iyileşir.
3. Kat temizlendiği için Kart Kilometre Taşı dolar: bekleyen kart sayısı 1 artar (§9.1). Seçim ekranı kendiliğinden **açılmaz**.
4. Boss bu döngüde ilk kez kesildiyse **Rekor Boss** güncellenir (§2.4).
5. Bölge değişir.

**Milestone Boss:** her 50 katta bir (F50, F100, F150, F200 ve Endless'ta F250, F300 … F999) gelir. Canı ek x1.3, ödülü ek x2'dir ve %50 HP'de Faz 2'ye geçer (§3.4).

### 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve Blitz

**Karar (§18):** Revive her zaman **F1'den, 0 Majimon ve 0 MonCoin** ile başlar. Checkpoint seçici, Stipend, Hazırlık ekranı ve telafi kartları **yoktur**. Taktik kararı yalnızca Node ağacındadır; Revive'a basınca oyun hemen başlar ve otomatik alım orduyu canlı kurar. Daha önce geçilen katlar Momentum Climb ile hızla ve zorlanmadan geçilir.

- **Rekor Boss (B):** bu Rebirth döngüsünde kesilen en yüksek Boss katı. Rebirth'te sıfırlanır; Remembered Path Rebirth Node'u ile bir kısmı korunur (§7.2). Run üç bölgeye ayrılır:

| Bölge | Katlar | Kural |
|---|---|---|
| **Blitz** | F1 … B − Cruise | Katın 10 dalgası tek seferde gelir (dalgalar 0.15 sn arayla doğar, düşmanlar ×2.5 hızlı). Blitz düşmanları **hasar vermez** (geçilmiş katın "yankı"ları). Boss yok (Boss Pass). Kat geçişi 0.3 sn. |
| **Cruise** | B − Cruise + 1 … B | Normal savaş, ama dalga arası 0.5 sn ve kat geçişi 1 sn. Trail Memory ile daha az dalga. Boss yok (Boss Pass). |
| **New Ground** | B + 1 ve üstü | Normal oyun: 10 dalga, Boss savaşı, tam kat geçişi. |

- **Cruise uzunluğu:** Blitz Path Node seviyesine göre, Rekor Boss'un kaç kat altında Blitz'in bittiğini belirler. Taban değer Node gerektirmez:

| Blitz seviyesi | Kaynak | Cruise uzunluğu (kat) | Blitz bölgesi (Rekor Boss F50) | Blitz bölgesi (Rekor Boss F150) |
|---|---|---|---|---|
| 0 | Taban (Node yok) | 20 | F1 – F30 | F1 – F130 |
| 1 | Blitz Path I, Sv 1 | 16 | F1 – F34 | F1 – F134 |
| 2 | Blitz Path I, Sv 2 | 12 | F1 – F38 | F1 – F138 |
| 3 | Blitz Path I, Sv 3 | 9 | F1 – F41 | F1 – F141 |
| 4 | Blitz Path II, Sv 1 | 7 | F1 – F43 | F1 – F143 |
| 5 | Blitz Path II, Sv 2 | 5 | F1 – F45 | F1 – F145 |

  - Swift Return (RC): Cruise 2 kat kısalır (en az 3 kat kalır) ve Blitz düşmanları ek ×1.5 hızlı gelir.
- **Ezici güç (Overrun):** ordunun toplam DPS'i (tek hedef + AoE) Blitz katının toplam canını 1 sn içinde eritiyorsa kat anında düşer (0.25 sn; düşmanlar doğar doğmaz patlar). Tap Titans'ın kat atlamasına benzer: fark büyüdükçe tırmanış hızlanır.
- **Blitz koruması:** bir Blitz katı 8 sn içinde temizlenemezse o katın kalan düşmanları **kendi dalgaları hâlinde normal** gelir (hasar verirler). Sonraki kat yine Blitz olarak denenir. Bu kural, Node respec'i ya da Rebirth sonrası zayıf ordunun Blitz'te takılmasını önler.
- **Boss Pass:** bu döngüde kesilmiş bir Boss tekrar karşına çıkmaz; **ödülleri yine verilir**: 10x coin (Milestone 20x), %100 iyileşme ve (Endless'ta) Ascension yükü. MutateCoin döngüde yalnızca ilk kesimde verildiği için tekrar gelmez. Kart Boss'a bağlı değildir: her 10 katta bir kart hakkı Blitz'te de birikir ve **Select Card** butonunda bekler; hız kesilmez (§9.1). Rekor Boss'un iyileşmesi sayesinde oyuncu New Ground'a tam canla girer.
- **Trail Memory (seyreltme):** Cruise katlarının dalga sayısı `round_half_up(10 × (1 − azaltma))`'dır; azaltma Trail Memory ile seviye başına 0.06 artar, tavanı 0.3'dur (10 → 7 dalga). **Katın toplam MonCoin ve NodeCoin'i değişmez:** öldürme başına düşüm `floor_coin_units(10 dalga) / floor_coin_units(n dalga)` ile çarpılır. Böylece daha az düşman, daha az hasar ve daha hızlı geçiş demektir; daha az coin demek değildir.
- **Ekonomi:** Blitz düşmanları normal katın düşmanlarıdır; Blitz katı ve Cruise katı, normal katla aynı MonCoin ve NodeCoin'i verir. `moncoin_growth` 1.24 olduğu için F1 – B−10 arasının toplam coin'i, son katların yalnızca küçük bir kısmıdır. Ordunun asıl gücü Cruise ve New Ground'dan gelir; Blitz ekonomiyi şişirmez.
- **Respec güvenliği:** ordu her run güncel Node ağacıyla sıfırdan kurulur. Eski run'dan taşınan ordu ya da iade kuralı yoktur.
- **Ölçülen tırmanış (simülasyon, 6 tohum):** Rekor Boss'un üstüne çıkış medyanı ~2.4 dk (Act 1–2); Endless'ta ~6.45 dk. Kabul ölçütü: en kötü tohumda medyan ≤ 5 dk.

| Rekor Boss | Run | Tırmanış (dk, medyan) | Tırmanış (dk, en çok) | Blitz kat (medyan) | Blitz sn/kat | Koruma devreye giren run | Boss Pass (medyan) | Rekoru aşan run |
|---|---|---|---|---|---|---|---|---|
| F1–F50 | 97 | 2.8 | 4 | 11 | 0.77 | %33 | 3 | %100 |
| F51–F100 | 166 | 2.5 | 9.6 | 71 | 0.94 | %27.1 | 8 | %78.3 |
| F101–F150 | 92 | 1.6 | 1.9 | 95 | 1.06 | %52.2 | 9 | %47.8 |
| F151–F200 | 6 | 2.2 | 3 | 187 | 0.28 | %0 | 19 | %100 |

### 2.5. Ölüm, Özet Ekranı ve Retreat

- **Ölüm:** run, ana karakterin canı 0 olunca biter; Majimon'lar hasar almaz. Özet ekranında şunlar gösterilir: ulaşılan kat, kesilen düşman, kazanılan NodeCoin ve MutateCoin, alınan kartlar, seçilmeden kalan kart hakları (`ui.summary.cards_unpicked`) ve ölüm nedeni (dalga / Boss / Öfke).
- **Özet ekranı butonları:** **Upgrade** (Node ağacına gider) ve **Revive** (F1'den yeni run başlatır; seçim ekranı yoktur).
- **Retreat:** Realm'de her zaman bulunan bir butondur. Run'ı güvenle bitirir; o ana kadar kazanılan NodeCoin ve MutateCoin korunur. Kilitlenme ayrıca Dalga ve Boss Öfkesi ile de engellenir (§3.4).
- **Kalıcılık:** NodeCoin anında profile yazılır, ama yalnızca Node ekranında harcanır. MonCoin ve kartlar run'a özeldir; run bitince silinir.

### 2.6. Oyun Modları

| Mod | Kat | Açılış | Özellik |
|---|---|---|---|
| Act 1 — Vahşi Bölgeler | 1–100 | Oyun başı | 10 doğa bölgesi ve Normal Node ağacı. Rebirth ve Fusion tamamen gizlidir (Fusion sekmesi "???" ile maskeli). |
| Act 2 — Kuşatma Altındaki Şehirler | 101–200 | F100 Boss + 1. Rebirth | Her Rebirth +10 kat açar: R1 → F110 … R10 → F200. Fusion, Rebirth ağacı ve Act 2 Mythic kartları açılır. |
| Endless | 201–999 | F200 Boss → Aurelia Sovereign Relic → Crown of Eternity | Bölgeler 1'den itibaren döngüsel tekrar eder; tavanlar esner; Eternal Ascension devreye girer (§8). F999 final Milestone'dur. |
| Zorluk / Ascension katmanları | — | Çıkış sonrası | Veri odaklı mimariyle eklenecek isteğe bağlı zorluklar (§19). |

## 3. Savaş Mekaniği ve Stat Mimarisi

### 3.1. Kamera, Konumlandırma ve Hedefleme

- **2D Top-Down Perspektif:** Ana karakter ekranın sol tarafında sağa doğru yürüyormuş gibi animasyon yapar; arka plan yavaşça sola doğru akarak sürekli ilerleme hissi yaratır.
- **Ordu Dizilimi:** Majimon'lar ana karakterin arkasında, düzenli bir savaş formasyonu halinde dizilir. En yakın dost **LunaMon**, savaş dışı görsel yoldaş olarak her zaman ana karakterin hemen yanında yer alır.
- **Düşman Girişi ve Menzil:** Monster'lar ekranın sağından gelir ve ana karakterin dibine kadar yapışmak yerine rollerine göre belirli bir saldırı mesafesinde durur. Yakın dövüşçüler (Ön Sıra / Tank / Sürü) önde dururken menzilli yaratıklar (Arka Sıra) geride kalır.
- **Hedefleme Kuralları:**
- Standart Majimon'lar ön sıradakileri temizlemeden arka sıraya vuramaz.
- Attack ağacındaki Backline Focus Node'u ile seçilen 1 / 2 / 3 Majimon sınıfı doğrudan arka sıradaki menzilli Monster'lara odaklanabilir.
- **Mouse Attack** (manuel tıklama veya Auto-Strike) ekranın herhangi bir noktasındaki düşmanlara — arka sıra dahil — doğrudan hasar verebilir.

**Kesinleşen hedefleme kuralları:**

- **Birincil hedef:** ana karaktere en yakın, sahnede **aktif** (doğmuş) düşmandır.
- **Ek hedefler:** bir saldırının vurduğu diğer düşmanlar (`targets` > 1), birincil hedefe en yakın düşmanlardır.
- **Focus / Spread (yaylım, §4.2):** x3'ten itibaren (ve Evolved formda) bir saldırı 3 parçalı yaylımdır. **Focus**'ta parçaların hepsi birincil hedefe gider. **Spread**'de birincil hasar parçalara eşit bölünür ve parçalar sırayla en yakın düşmanlara dağıtılır. Tek düşman varsa (ör. Boss) bütün yaylım ona gider. Toplam hasar iki modda da aynıdır; kontrol şansı parça başına `cc × pay` olur. Ek hedefler (`targets`) ve skill bölünmez.
- **Arka sıra:** Arka Sıra (menzilli) düşmanlara Majimon'lar ancak önlerinde Ön Sıra / Tank / Sürü kalmadığında vurabilir. İstisnalar:
  - Backline Focus ile seçilen sınıflar arka sıraya doğrudan vurabilir.
  - Mouse her yere vurur.
- **Düşmanın durma mesafesi:** düşmanlar `stop` mesafesine kadar yürür ve orada saldırır (§3.2).

### 3.2. Düşman Rolleri

| Rol | hp | dmg | interval (sn) | hız (px/sn) | durma (px) | resist | coin | menzilli | açılış |
|---|---|---|---|---|---|---|---|---|---|
| Ön Sıra | ×1 | ×1 | 1 | 80 | 30 | 0 | ×1 | hayır | F1 |
| Tank | ×2.5 | ×1.3 | 1.6 | 50 | 30 | 0.2 | ×2 | hayır | F6 |
| Arka Sıra | ×0.7 | ×0.5 | 1.8 | 70 | 200 | 0 | ×1.2 | evet | F4 |
| Sürü (x3 grup) | ×0.3 | ×0.35 | 0.7 | 120 | 30 | 0 | ×0.4 | hayır | F2 |
| Region Boss | §3.4 | §3.4 | 1.5 | 50 | 50 | 0.25 | §2.3 | hayır | her 10. kat |

- `hp` ve `dmg` çarpanları o katın temel eğrisine uygulanır (§3.3). `interval` = iki saldırı arası saniye; `resist` = aldığı hasarı azaltan direnç; `coin` = Ön Sıra'ya göre coin düşümü.
- **Rol açılış katları** (bu kattan önce o rolün yuvasına Ön Sıra gelir): Ön Sıra F1, Sürü F2, Arka Sıra F4, Tank F6.
- **Dalga deseni** (`WAVE_PATTERN`, dalga w=0..9, yuva i):

| Dalga | yuva 0 (temel) | yuva 1 (temel) | yuva 2 (+WD1) | yuva 3 (+WD2) | yuva 4 (+WD3) | yuva 5 (+WD4) | yuva 6 (+WD5) |
|---|---|---|---|---|---|---|---|
| w=0 | Ön | Ön | Sürü | Ön | Sürü | Ön | Arka |
| w=1 | Ön | Arka | Tank | Ön | Ön | Sürü | Ön |
| w=2 | Sürü | Ön | Arka | Ön | Arka | Tank | Ön |
| w=3 | Ön | Sürü | Ön | Sürü | Ön | Arka | Ön |
| w=4 | Arka | Tank | Ön | Ön | Sürü | Ön | Sürü |
| w=5 | Ön | Arka | Ön | Arka | Tank | Ön | Ön |
| w=6 | Sürü | Ön | Sürü | Ön | Arka | Ön | Arka |
| w=7 | Tank | Ön | Ön | Sürü | Ön | Sürü | Ön |
| w=8 | Arka | Ön | Arka | Tank | Ön | Ön | Sürü |
| w=9 | Ön | Sürü | Ön | Arka | Ön | Arka | Tank |

### 3.3. Düşman Eğrileri

| Değer | Formül (F ≤ 200) | Endless (F > 200) |
|---|---|---|
| Ön Sıra HP | `HP(F) = 10 × 1.23^(Fe − 1)` | aynı formül, `Fe = max(201, F − 4 × Ascension)` |
| Ön Sıra hasarı (vuruş başı) | `DMG(F) = 2 × 1.14^(F − 1)` | `DMG(200) × 1.23^(Fe − 200)` |
| MonCoin düşümü (Ön Sıra) | `1 × 1.24^(F − 1)` | aynı (gerçek kat F) |
| NodeCoin düşümü (Ön Sıra) | `1 × 1.18^(F − 1)` (Node Overflow ile 1.19) | aynı (gerçek kat F) |

- **Fe (düşman katı):** F ≤ 200 için `Fe = F`. Endless'ta Eternal Ascension düşmanları aşağı çeker; coin'ler her zaman gerçek kattan hesaplanır.
- **Gerçek düşüm:** `düşüm = temel × rol.coin × Π(1+moncoin_pct veya nodecoin_pct) × Rebirth çarpanı`. Lucky Drop tetiklenirse x2, Golden Crit varsa kritik öldürmede +%.
- **Rebirth çarpanı:** MonCoin için `10^R`, NodeCoin için `3^R`.
- **Yuvarlama yok:** düşümler float'tır. Arayüz kısaltılmış biçimde gösterir (§14.4).

**Örnek katlar** (çarpansız temel değerler; tam F1–F200 tablosu Excel "Kat_Tablosu" sayfasındadır):

| Kat | Ön Sıra HP | Ön Sıra hasar | Boss HP | MonCoin (Ön) | NodeCoin (Ön) | NodeCoin (Overflow) | Bölge |
|---|---|---|---|---|---|---|---|
| F1 | 10 | 2 | — | 1 | 1 | 1 | Hearthwood Village |
| F2 | 12.3 | 2.28 | — | 1.24 | 1.18 | 1.19 | Hearthwood Village |
| F5 | 22.9 | 3.38 | — | 2.36 | 1.94 | 2.01 | Hearthwood Village |
| F10 | 64.4 | 6.5 | 644 | 6.93 | 4.44 | 4.79 | Hearthwood Village |
| F20 | 511 | 24.1 | 5.11K | 59.6 | 23.2 | 27.3 | Brambledeep Wilds |
| F30 | 4.05K | 89.4 | 40.5K | 512 | 122 | 155 | Tidebreak Coast |
| F40 | 32.1K | 331 | 321K | 4.4K | 636 | 884 | Windspire Ridge |
| F50 | 254K | 1.23K | 3.31M | 37.8K | 3.33K | 5.03K | Cinderfall Caldera |
| F60 | 2.02M | 4.55K | 20.2M | 325K | 17.4K | 28.7K | Elderbloom Canopy |
| F70 | 16M | 16.9K | 160M | 2.79M | 91.2K | 163K | Ashen Hollow |
| F80 | 127M | 62.6K | 1.27B | 24M | 477K | 929K | Sunspire Sanctum |
| F90 | 1B | 232K | 10B | 206M | 2.5M | 5.29M | Nullveil Expanse |
| F100 | 7.95B | 860K | 103B | 1.77B | 13.1M | 30.1M | Shattered Hearthwood |
| F110 | 63B | 3.19M | 630B | 15.2B | 68.4M | 172M | Ironwall Bastion |
| F120 | 500B | 11.8M | 5T | 131B | 358M | 977M | Stonebloom Keep |
| F150 | 249T | 602M | 3.23Qa | 83.1T | 51.3B | 181B | Pyreforge Foundry |
| F190 | 982Qa | 114B | 9.82Qi | 454Qa | 38.5T | 190T | Riftwatch Outpost |
| F200 | 7.78Qi | 422B | 101Qi | 3.9Qi | 202T | 1.08Qa | Aurelia Capital |
| F250 | 243Sx | 13.2Qa | 3.16Sp | 183Sx | 792Qa | 6.47Qi | Cinderfall Caldera |
| F300 | 7.61Oc | 413Qi | 99Oc | 8.57Oc | 3.11Sx | 38.8Sx | Shattered Hearthwood |
| F500 | 7.29e45 | 3.95e38 | 9.48e46 | 4.14e46 | 740Dc | 4.99e37 | Shattered Hearthwood |
| F750 | 2.18e68 | 1.18e61 | 2.84e69 | 9.39e69 | 6.91e53 | 3.84e56 | Pyreforge Foundry |
| F999 | 5.31e90 | 2.88e83 | 6.91e91 | 1.72e93 | 5.47e71 | 2.49e75 | Aurelia Capital |

Endless satırları Ascension 0 içindir; Ascension L'de düşman değerleri `F − 4L` katından okunur.

### 3.4. Boss, Öfke ve Kontrol Kuralları

| Kural | Değer |
|---|---|
| Boss HP | `HP(F) × 10` (Milestone: ek x1.3) |
| Boss normal vuruşu | `DMG(F) × 3`, 1.5 sn arayla, direnç 0.25, hız 50 px/sn, durma 50 px |
| Boss Öfkesi | Savaş 45 sn'yi geçerse Boss hasarı `x1.5^(1 + ⌊(t − 45) / 10⌋)` |
| Dalga Öfkesi | Normal bir dalga 20 sn'de temizlenmezse tüm düşman hasarı `x1.5^(1 + ⌊(t − 20) / 5⌋)`. Ekranda kırmızı kenar uyarısı gösterilir. |
| Yetenek hasar bütçesi | Bir Boss yeteneği kullanıldığında Boss, yeteneğin toplam hasar çarpanı kadar normal vuruşu atlar. Örnek: Heavy Strike 2.5x → sonraki normal vuruş 2.5 × aralık sonra gelir. Böylece yetenekler ortalama Boss DPS'ini değiştirmez, yalnızca ritim ve uyarı verir. |
| Milestone Faz 2 | %50 HP'de saldırı hızı +%25, yetenek bekleme süreleri −%20 (bütçe kuralı yine geçerli) |
| Boss yenilenmesi | "regen" kitine sahip Boss'lar saniyede Max HP'nin %1'ini yeniler. Mark veya Poison altında yenilenme durur. |
| Kontrol (Stun, Root, Freeze, Knockback, Pull) | Boss'ta süre x0.25 ("Stagger"), ardından 8 sn bağışıklık |
| İnfaz (Execute) | Boss'lar infaza bağışıktır. Execute, Boss'a yalnızca kart bonuslarını (Soul Siphon vb.) tetikler. |
| Max HP yüzdesi hasarı | Boss'ta /6 (Magma Tempest: %3 → %0.5) |
| Boss mermileri | Projectile Volley mermileri Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i) |

**Boss yetenek şablonları:**

| id | oyundaki ad (EN) | bekleme (sn) | etki |
|---|---|---|---|
| heavy_strike | Heavy Strike | 6 | Ağır yakın darbe: 1.0 sn uyarı halkası, ardından normal hasarın 2.5 katı. |
| multi_strike | Multi-Strike | 7 | Çoklu darbe: 0.25 sn arayla 3 vuruş, her biri normal hasarın 0.8 katı. |
| projectile_volley | Projectile Volley | 8 | Mermi salvosu: 3 mermi, her biri normal hasarın 0.6 katı; mermiler Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i). |
| armor_stance | Armor Stance | 12 | Zırh duruşu: 4 sn boyunca direnç +%30 (Armor Shred bunu da kırar). |
| regen | Regeneration | sürekli | Yenilenme: saniyede Max HP'nin %1'i (Mark veya Poison altında durur). Örn. Verdant Stag, Bramble Sovereign. |
| breath_cone | Flame Breath | 9 | Alev nefesi: 2 sn boyunca saniyede normal hasarın 0.5 katı. |
| wave_blast | Wave Blast | 10 | Geniş dalga: tüm ekrana normal hasarın 1.8 katı; ön sıradaki Majimon skill'lerini 1 sn geciktirir. |
| laser_rain | Laser Rain | 9 | Lazer yağmuru: 5 vuruş x normal hasarın 0.5 katı. |
| summon_adds | Royal Summons | 15 | Kraliyet çağrısı: 2 Tank rolünde 'Royal Beast' çağırır (Boss HP'sinin %5'i kadar HP). |
| milestone_phase | Milestone Phase | sürekli | Milestone Evresi: Boss %50 HP'de Faz 2'ye geçer; saldırı hızı +%25 ve tüm yetenek bekleme süreleri -%20. |

### 3.5. Ana Karakter (Hayatta Kalma)

| Değer | Formül / Kural |
|---|---|
| Max HP | `20 × V(L_vitality) × Π(1 + hero_hp_pct)`, `V(L) = (1 + 0.1·L) × 2^(L/10)` |
| Can yenileme / sn | `min(tavan, Σregen_pct × Π(1+regen_mult_pct)) × MaxHP`. Tavan 0.1 (Endless 0.12). LiajiMon/VerjiMon skill iyileşmesi (%3 / %6 Max HP) ayrıca eklenir ve tavana tabi değildir. |
| Armor | `DR = min(tavan, Σarmor_pts)`. 1 puan = 0.01 = %1 hasar azaltma (toplamsal). Tavan 0.8 (Endless 0.85). |
| Alınan vuruş hasarı | `max(1, düşman_hasarı × (1 − DR) × Öfke × [menzilli ise Π(1+ranged_dmg_taken_pct)])` |
| Second Wind | Run başına 1 kez: can ≤ 0 olacağı an %30 Max HP ile kalır |
| Boss kesimi | Max HP'nin %100'üne iyileşir |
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

| stat | tür | tavan | açıklama |
|---|---|---|---|
| `mouse_dmg_pct` | pct | — | Mouse Attack hasarı çarpanı |
| `majimon_dmg_pct` | pct | — | Tüm Majimon (temel/evolved/fusion) hasar çarpanı |
| `class_dmg_pct` | pct | — | class_dmg_pct:<sınıf> — o sınıfın tüm formlarının (ve onu içeren Fusion'ların) hasarı |
| `class_speed_pct` | pct | — | class_speed_pct:<sınıf> — o sınıfın saldırı hızı |
| `speed_all_pct` | pct | — | Mouse + tüm Majimon saldırı hızı |
| `dmg_all_pct` | pct | — | Mouse + tüm Majimon hasarı (Fire pasifi, Eternal Power, Executioner's Mark sim değeri) |
| `boss_dmg_pct` | pct | — | Region Boss'lara karşı tüm hasar |
| `skill_dmg_pct` | pct | — | Majimon skill hasarı |
| `crit_chance_add` | add | 1 | Kritik şansı (mutlak, +0.02 = +%2). Sınıfın TABAN şansına eklenir; ortak tavan %100 |
| `crit_damage_add` | add | — | Kritik hasar çarpanına eklenir (taban x1.5) |
| `skill_haste` | add | 0.55 | Skill bekleme süresi azaltma (tavan 0.55; Chrono Overdrive veya Endless'ta 0.65) |
| `mouse_area_pct` | pct | — | Mouse Attack yarıçap çarpanı (taban 18 px) |
| `hero_hp_pct` | pct | — | Ana karakter Max HP çarpanı |
| `regen_pct` | add | 0.1 | Saniyede Max HP oranı kadar yenilenme (tavan 0.10; Endless 0.12) |
| `regen_mult_pct` | pct | — | Tüm yenilenme çarpanı (regen_pct'ye uygulanır, tavan sonrası değil önce) |
| `armor_pts` | add | 0.8 | Armor puanı: 0.01 = %1 hasar azaltma (toplamsal, tavan %80; Endless %85) |
| `second_wind` | flag | — | Run başına 1 kez ölümcül hasarda %30 HP ile kalır |
| `ranged_dmg_taken_pct` | pct | — | Menzilli (Arka Sıra) düşmanlardan alınan hasar çarpanı (negatif = azalma) |
| `enemy_dps_taken_pct` | pct | — | SADECE SİMÜLASYON: kontrol kartlarının alınan hasara yaklaşık etkisi |
| `moncoin_pct` | pct | — | MonCoin kazanımı |
| `nodecoin_pct` | pct | — | NodeCoin kazanımı |
| `lucky_drop` | add | 1 | Öldürmede 2x MonCoin+NodeCoin düşme şansı |
| `crit_coin_bonus` | add | — | Kritik vuruşla öldürülen düşmandan +MonCoin oranı |
| `unit_cost_pct` | pct | — | Majimon birim fiyatı çarpanı (Evolve ücreti dahil; Recruiter Node'ları, negatif) |
| `upgrade_cap` | count | — | Realm Upgrade maks. seviye eklentisi (taban 20) |
| `evolve_req` | count | — | Evolve için gereken birim eklentisi (negatif; taban 10, en az 5) |
| `fusion_transfer` | add | — | Fusion güç aktarım oranına eklenir (taban 1.00) |
| `wave_density` | count | — | Dalga başına ek düşman yuvası (taban 2) |
| `enemy_speed_pct` | pct | — | Düşman yürüme hızı (Wave Rush) |
| `blitz_level` | count | 5 | Blitz Path seviyesi (0 = Blitz yok; 1..5 -> blitz_cruise_floors) |
| `trail_thin` | add | 0.3 | Geçilmiş katlarda dalga azaltma oranı (Trail Memory; tavan 0.30) |
| `auto_strike` | flag | — | İmlecin altına otomatik Mouse vuruşu |
| `auto_upgrade` | flag | — | Realm Upgrade otomatik alım (aç/kapa) |
| `continuous_wave` | flag | — | Dalga arası 2.0 sn → 0.5 sn (aç/kapa) |
| `auto_pick_cards` | flag | — | Kart hakkı otomatik seçimi: en yüksek nadirlik, eşitlikte en soldaki (aç/kapa) |
| `backline_focus` | count | — | Arka sıraya doğrudan hedef alabilen sınıf sayısı (oyuncu seçer) |
| `card_luck_1` | count | — | Card Luck I seviyesi (nadirlik delta x seviye) |
| `card_luck_2` | count | — | Card Luck II seviyesi |
| `card_rerolls` | count | — | Her teklifte ücretsiz yenileme hakkı |
| `card_choices` | count | — | Teklif edilen kart sayısı eklentisi (taban 3) |
| `double_card` | flag | — | Boss sonrası %20 şansla aynı tekliften 2. kart |
| `passive_power_pct` | pct | — | Tüm aktif pasiflerin değeri |
| `skill_haste_cap_chrono` | flag | — | Skill Haste tavanı 0.55 → 0.65 |
| `chain_strike` | add | — | Her 5. Mouse vuruşu en yakın 3 düşmana (değer x %100) Mouse hasarı zincirler |
| `chill_field` | add | 0.6 | Ana karakterin önündeki 120 px alanda düşman yavaşlatma (değer; tavan %60) |
| `heal_per_10_kills` | add | — | Her 10 öldürmede değer x Max HP iyileşme |
| `mouse_vs_ranged_pct` | pct | — | Mouse'un menzilli düşmanlara hasarı |
| `dmg_vs_low_hp_pct` | pct | — | Canı %30 altındaki düşmanlara tüm hasar |
| `skill_echo` | add | 1 | Skill'in %50 güçle tekrar tetiklenme şansı |
| `naji_crit_shockwave` | add | — | NajiMon/NovajiMon kritiğinde 60 px alana (değer x vuruş) hasar + 20 px geri itme |
| `burn_spread` | count | — | Yanan düşman ölünce Burn'ün sıçradığı yakın düşman sayısı |
| `soak_bonus` | add | — | Soak yavaşlatmasına eklenir |
| `dmg_vs_slowed_pct` | pct | — | Yavaşlamış düşmanlara tüm hasar |
| `poison_rate_mult` | add | — | Poison yük hızı: 1 + yigin x (değer - 1) |
| `stun_poison_wave` | flag | — | Stun bitince 80 px zehir dalgası (o sınıfın Poison'unu uygular) |
| `pierce_ramp` | add | — | Delici atış her delinen düşmanda +değer hasar |
| `pull_radius_pct` | pct | — | Pull (hortum) yarıçapı |
| `mark_bonus` | add | — | Mark değerini (1 + değer) ile çarpar |
| `crit_vs_marked` | add | — | İşaretli düşmana ek kritik şansı |
| `shred_rate_mult` | add | — | Armor Shred miktarı: 1 + yigin x (değer - 1) |
| `true_dmg_at_zero_resist` | pct | — | Direnci 0'a inmiş düşmana tüm hasar |
| `root_duration_pct` | pct | — | Root süresi |
| `dmg_vs_rooted_pct` | pct | — | Sabitlenmiş düşmana tüm Majimon hasarı |
| `execute_threshold_add` | add | — | İnfaz eşiğine eklenir |
| `execute_frenzy` | add | — | Her infazdan sonra 3 sn tüm hasar +değer (yenilenir, birikmez) |
| `eternal_fire` | flag | — | Fire+Air vuruşları sınırsız delip geçer ve Burn uygular |
| `permafrost` | flag | — | Soak+Poison altındaki düşman 2 sn donar (Boss: Stagger kuralı) ve +%100 Poison hasarı alır |
| `solar_eclipse` | flag | — | Mark+Shred altındaki düşmana Void skill patlamaları garantili kritik |
| `execute_heal` | add | — | Her infaz değer x Max HP iyileştirir |
| `overheal_to_dmg` | add | — | Taşan iyileşme, 5 sn boyunca en fazla +değer tüm hasara dönüşür |
| `magma_tempest` | add | — | Burn+Stun altındaki düşman saniyede değer x Max HP hasar alır (Boss'ta %0.5) |
| `astral_storm` | add | — | Pull hortumu içindeki düşmanlara +değer alan hasarı (buz sarkıtı) |
| `decree_per_star` | add | — | Ordu hasarı x (1 + değer x ağırlıklı yıldız); Evolved ★=1, Fusion ★=3 |
| `convergence_nova` | count | — | Her N. Majimon skill'i ekran çapı nova (o skill'in 5 katı) |

### 3.7. Hasar Hattı

**Mouse Attack**

- **Vuruş hasarı:** `5 × M(L_mouse) × Π(1+mouse_dmg_pct) × Π(1+dmg_all_pct) × [Boss ise Π(1+boss_dmg_pct)]`
- **Hız:**
  - Taban 2 vuruş/sn × Π(1+speed_all_pct).
  - Manuel modda her tıklama, bekleme süresi (1/hız) dolmuşsa bir vuruştur.
  - Auto-Strike açıkken imleç altına bu hızla otomatik vurulur.
- **Alan:** 18 px × Π(1+mouse_area_pct) yarıçapındaki **tüm** düşmanlar tam hasar alır.
- **Kritik:** şans `0.05 + Σcrit_chance_add`, hasar `1.5 + Σcrit_damage_add`.

**Majimon (sınıf c, form f)**

- **Sınıf çarpanı:** `CM(c) = M(L_cp(c)) × Π(1+class_dmg_pct:c) × (1 + 0.2 bölge avantajıysa)`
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

**Upgrade hasar eğrisi:** `M(L) = (1 + 0.1·L) × 2^(L/10)`. Üs **sürekli**dir; Godot'ta `pow(2.0, L / 10.0)` kullanılır.

### 3.8. Durum Etkileri

| Etki | Sahibi | Kural |
|---|---|---|
| Burn | FajiMon (dot 0.33) / InfajiMon (0.75) | Vuruş, hedefe 2 sn boyunca `dot × formun vuruş DPS'i` kadar saniyelik yanma uygular. Yeni vuruş süreyi yeniler. InfajiMon'da yanma ölümde en yakın düşmana sıçrar. |
| Poison | EajiMon (0.24) / QuajiMon (0.48) | Her vuruş 1 yük ekler (en fazla 5), yük başına `dot/5 × vuruş DPS'i` saniyelik hasar verir ve 4 sn sürer. QuajiMon'da 5 yükte 0.5 sn Stun. |
| Soak | WajiMon / TsujiMon | Vuruş, formun `cc` değeri olasılığıyla 2 sn boyunca hareket hızı ×(1 − 0.2) (Tsuji: ×(1 − 0.35) ve saldırı hızı ×(1 − 0.15)) |
| Stun | EajiMon skill, QuajiMon | Hareket ve saldırı durur. Skill stun'u 0.5 sn. Boss'ta Stagger kuralı geçerlidir. |
| Root | LiajiMon / VerjiMon | Her vuruş, formun `cc` değeri olasılığıyla 1 / 1.5 sn yere sabitler (saldırabilir). VerjiMon'da sabitlenen düşman saniyede `evo_dot × vuruş DPS'i` kadar diken hasarı alır. |
| Pull | AajiMon / HurjiMon skill | 120 px / 180 px yarıçapta skill hedefine çeker |
| Mark | LajiMon (0.15) / RadjiMon (0.30) | 3 sn boyunca alınan tüm hasar +Mark. Radiant Mark ölümde aktarılır. |
| Armor Shred | VajiMon (0.30) / SinjiMon (0.60) | Hedefin direncini 4 sn boyunca bu kadar düşürür (en düşük 0) |
| Execute | DajiMon (0.08) / ReajiMon (0.15) | Normal düşmanın canı Max HP'nin bu oranının altına inince ölür. Boss bağışıktır. |
| Knockback | NajiMon / NovajiMon | Vuruş, formun `cc` değeri olasılığıyla hedefi 20 px geri iter; geri itilen düşmanın saldırı hazırlığı sürer, menzile dönünce vurur (Boss'a etkisiz) |

**Kontrolün hasar azaltmaya katkısı (simülasyon yaklaşımı).** Simülatör, kontrol etkilerinin alınan hasarı ne kadar azalttığını sınıf `cc` değerleriyle yaklaşık hesaplar: `x (1 − min(0.6, Σcc))`, Boss'ta bu azalmanın %25'i. Godot'ta etkiler gerçek süreleriyle uygulanır. Bu sapma prototipte ölçülecek (§15.6).

## 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion

### 4.1. Temel Sınıflar ve Taban Statlar

| Temel form | dmg | hız | krit | hedef | ikincil | dot | özel | cc | skill x / hedef / cd | vuruş tipi |
|---|---|---|---|---|---|---|---|---|---|---|
| NajiMon (Normal) | 10 | 1.2 | 30% | 1 | 0 | 0 | — | 0.03 | 4× / 4 / 8s | Tekli / Ricochet |
| FajiMon (Fire) | 16 | 0.75 | 15% | 3 | 0.5 | 0.33 | — | 0 | 5× / 5 / 10s | Alan (AoE) |
| WajiMon (Water) | 11 | 1.1 | 15% | 2 | 0.4 | 0 | — | 0.08 | 4× / 5 / 9s | Tekli / Dalga |
| EajiMon (Earth) | 15 | 0.7 | 10% | 3 | 0.5 | 0.24 | — | 0.08 | 3.5× / 5 / 11s | Alan (AoE) |
| AajiMon (Air) | 9 | 1.5 | 20% | 3 | 0.6 | 0 | — | 0.05 | 3× / 6 / 10s | Delici (Pierce) |
| LajiMon (Light) | 12 | 1.05 | 30% | 1 | 0 | 0 | Mark 0.15 | 0 | 5× / 3 / 9s | Tekli / Sütun |
| VajiMon (Void) | 14 | 0.85 | 15% | 2 | 0.5 | 0 | Shred 0.3 | 0.04 | 6× / 5 / 12s | Temas / Kara Delik |
| LiajiMon (Life) | 10 | 1.15 | 10% | 2 | 0.5 | 0 | — | 0.08 | 3× / 5 / 10s | Çoklu Ok / Alan |
| DajiMon (Death) | 13 | 1 | 25% | 1 | 0 | 0 | İnfaz 0.08 | 0 | 4× / 5 / 10s | Tırpan / İnfaz |

**Evolved formlar** (dmg, hız ve skill bekleme süresi temel formla aynıdır; güç §4.3):

| Evolved form | hedef | ikincil | dot | özel | cc | skill x / hedef | vuruş → etki → skill |
|---|---|---|---|---|---|---|---|
| NovajiMon | 2 | 0.6 | 0 | krit +0.15, krit hasarı +0.5 | 0.05 | 7× / 6 | Hyper Pulse → Overcrit → Astral Shockwave |
| InfajiMon | 4 | 0.6 | 0.75 | — | 0 | 8× / 8 | Blaze Orb → Intense Burn → Supernova |
| TsujiMon | 3 | 0.5 | 0 | — | 0.15 | 6× / 8 | Hydro Spear → Deep Soak → Abyssal Tsunami |
| QuajiMon | 4 | 0.6 | 0.48 | — | 0.14 | 5.5× / 8 | Blight Boulder → Corrosive Poison → Cataclysmic Quake |
| HurjiMon | 5 | 1 | 0 | — | 0.1 | 4.5× / 9 | Cyclone Crescent → Multi-Pierce → Eye of the Hurricane |
| RadjiMon | 1 | 0 | 0 | Mark 0.3 | 0 | 8× / 5 | Solar Lance → Radiant Mark → Heavenly Convergence |
| SinjiMon | 3 | 0.6 | 0 | Shred 0.6 | 0.06 | 9× / 8 | Abyssal Sphere → Total Shred → Supermassive Collapse |
| VerjiMon | 3 | 0.6 | 0.12 | — | 0.15 | 4.5× / 8 | Briar Volley → Entangle → World Tree's Embrace |
| ReajiMon | 2 | 0.8 | 0 | İnfaz 0.15 | 0 | 6× / 8 | Phantom Cleaver → Grim Execute → Soul Apocalypse |

- `dmg` = birim başına vuruş hasarı; `hız` = vuruş/sn; `krit` = **taban** kritik şansı (§3.6).
- `hedef` = bir vuruşun vurduğu düşman sayısı; `ikincil` = ek hedeflere hasar oranı; `dot` = Burn/Poison oranı.
- `mark` / `shred` / `infaz` / `cc` değerleri §3.8'deki etkilerin büyüklüğüdür.
- **Skill:** `x` = vuruş başı hasar çarpanı, `hedef` = skill'in vurduğu düşman sayısı, `cd` = bekleme süresi (sn).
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
- **Birim fiyatı:** `UnitCost(k) = 8 × 1.2^k × 1.04^(k²)`. `k` = bu run'da o sınıftan **satın alınmış** birim sayısıdır (Evolve ile harcananlar dahil). Recruiter I/II/III Node'ları fiyatı (Evolve ücreti dahil) yüzdeyle düşürür.
- **Ordu sınırı yoktur** (kullanıcı kararı, §18). Fiyattaki `k²` terimi coin katlanarak büyüse de birim sayısını kendiliğinden x20–x40 aralığında tutar; "ordu dolu" durumu oluşmaz.
- **Güç:** temel formun DPS'i `n × dmg × hız × CM × ORT`. `n` = sahnedeki temel birim sayısıdır (§3.7).

Oyuncu bir temel sınıfı ilk kez satın aldığında Majimon sahneye iner (x1). Aynı sınıftan yeni alımlar yapıldıkça sahneye kopya eklenmez; menüden sahnedeki tek Majimon'un içine element renginde bir enerji küresi uçar. Karakter anlık parlar/zıplar, altındaki sayaç (x2, x3...) artar ve belirli eşiklerde saldırı görseli ile gücü doğrudan büyür (FajiMon örneği — tüm sınıflar kendi efektleriyle aynı eşikleri izler):

- **x1 FajiMon:** Tek bir küçük Ember Bolt atar.
- **x3 FajiMon:** Aynı anda 2–3 Ember Bolt saçmaya başlar.
- **x6 FajiMon:** Atışlar büyür, arkasında alev izi bırakır.
- **x10 FajiMon:** Karakterin etrafı altın/alev halkasıyla parlar (**"Evolve Hazır!"** görsel sinyali).
- **x10+ FajiMon:** Görsel animasyon x10 seviyesinde sabit kalır; ancak hasar ve statlar toplam satın alma adediyle orantılı olarak artmaya devam eder. Sayaç x20, x30 ve ötesine gider.
- Eşikler veridedir: `stack_tier_volley` = 3, `stack_tier_trail` = 6; halka Evolve hazır olunca (`gerekli` birim) yanar. Eşikler görseldir; güç her birimle doğrusal artar (`n × dmg …`), böylece sim ile oyun aynı kalır.
- **Focus / Spread:** x3 yaylımı başlayınca sınıf kartında bir anahtar belirir. **Focus** bütün yaylımı tek düşmana (en yakın) yollar; Tank ve Boss'a karşı iyidir. **Spread** parçaları yakındaki farklı düşmanlara dağıtır; Sürü'de boşa giden (öldürmeyi aşan) hasarı azaltır. Seçim sınıf başınadır ve run'lar arasında kalır; ilk değer `volley_focus_default` (1 = Focus). Simülasyon Focus varsayar (§3.1).

### 4.3. Evolve (Tier 2)

- **Koşullar:**
  - O sınıfın Evolve Node'u (1 MC) alınmış olmalı.
  - Temel stok en az `gerekli = max(5, 10 − Merge Mastery seviyesi)` olmalı.
  - Evolve ücreti ödenmeli: o sınıfın **sıradaki birim fiyatı** × 1.
- **Sonuç:** `gerekli` kadar temel birim harcanır ve Evolved forma **+1 ★** eklenir. Twin Evolution ile %25 şansla +2 ★ gelir; ikinci yıldız aynı birim gücünü taşır.
- **Güç (Merge Mastery kararı: "harcanan birimle orantılı"):**
  - Evolved DPS = `harcanan_birim × dmg × hız × 1.5 × CM × ORT × StarRes`.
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

| Element | Sınıf | stat | taban (L=0) | metin (taban değerle) |
|---|---|---|---|---|
| Fire | FajiMon / InfajiMon | `dmg_all_pct` | 0.1 | Mouse ve tüm Majimon hasarı +%10 |
| Water | WajiMon / TsujiMon | `regen_pct` | 0.004 | Ana karakter Health Regen +%0.4 Max HP/sn |
| Earth | EajiMon / QuajiMon | `armor_pts` | 0.02 | Ana karakter Armor +2 puan (hasar azaltma) |
| Air | AajiMon / HurjiMon | `speed_all_pct` | 0.06 | Mouse ve tüm Majimon Attack Speed +%6 |
| Light | LajiMon / RadjiMon | `crit_chance_add` | 0.02 | Mouse ve tüm Majimon Crit Chance +%2 |
| Void | VajiMon / SinjiMon | `mouse_area_pct` | 0.08 | Mouse Attack alanı +%8 |
| Life | LiajiMon / VerjiMon | `hero_hp_pct` | 0.12 | Ana karakter Max HP +%12 |
| Death | DajiMon / ReajiMon | `crit_damage_add` | 0.1 | Mouse ve tüm Majimon Crit Damage +0.1x |

- **Değer:** `pasif = taban × P(L) × (1.5 Evolved/Fusion formu sahnedeyse) × katlama × Π(1+passive_power_pct)`
  - `P(L) = 1 + 0.1 × L`. L = Realm Upgrade menüsündeki "<Sınıf> Pasifi" satırının seviyesi.
  - **Katlama:** `max(1, k × o elementi içeren farklı Fusion türü sayısı)`. `k` = 1, Passive Mastery ile 1.5. Aynı Fusion türünün fazladan yıldızı katlamaz.
- **Kaynak türü:** her pasif ayrı bir **kaynaktır**; aynı stattaki Node ve kart kaynaklarıyla çarpılır.
- **Aktiflik:** pasifin Node'u alınmış ve o sınıfın herhangi bir formu sahnede olmalı. NajiMon/NovajiMon'un pasifi yoktur.

- **Tekil Pasif Kuralı:** Her Majimon sınıfının pasif yeteneği ilgili Node satın alındığında açılır ve Realm Upgrade menüsünden güçlendirilir. Bir sınıftan sahnede 1 adet bulunması pasifin devreye girmesi için yeterlidir; aynı sınıftan temel ve Evolved formun birlikte bulunması (örn. FajiMon + InfajiMon) pasifi ikiye katlamaz. Evolved formların pasif etkisi temel formlardan daha güçlüdür.
- **NajiMon İstisnası:** NajiMon ve NovajiMon'un pasif stat yeteneği yoktur; bunun yerine Fusion sisteminin zorunlu temel birimi ve yüksek kritik odaklı saf güç birimi olarak çalışır.
- **Fusion Pasif Katlaması:** Bir Fusion, içerdiği iki elementin pasifini de taşır (örn. StajiMon hem Fire hem Water pasifine sahiptir). Farklı Fusion türleri pasifi katlar: Sahnede InfajiMon içeren **3 farklı Fusion türü** varsa Fire pasifi **x3** güçlenir (Rebirth Passive Mastery ile her farklı tür +x1 yerine +x1.5 verir). Ancak aynı Fusion türünden birden fazla yıldız (★) bulunması pasifi katlamaz; oyuncuyu farklı kombinasyonlar kurmaya teşvik eder.

### 4.5. Elemental Fusion (Tier 3, Act 2)

- **Açılış:** 1. Rebirth'te zorunlu ilk RC Node'u Elemental Fusion (Root) alınınca Fusion sekmesi, Birleşim Masası ve Koleksiyon açılır.
- **Tarif:** NovajiMon ★1 + iki **farklı** elementin Evolved formu (★1 + ★1). 8 elementten 2'li seçim = **28 tarif**, sıra önemsizdir.
- **Ücret:** `FusionFee(F) = 20 × MonCoinBase(F)`. Bu, o katın **çarpansız** taban Ön Sıra düşümüdür; Rebirth (x10^R) ve Coin Gain çarpanları uygulanmaz. Act 2'de ücret küçük bir coin harcamasıdır; Fusion'ın asıl bedeli harcanan yıldızlar ve birimlerdir. Ücret gerçek düşüme bağlanırsa Endless'ta Upgrade'lerle aynı MonCoin'e rakip olur ve simülasyonda F999 süresini 12.75 saatten 40+ saate çıkarır; bu nedenle kullanılmaz (§18).
- **Harcama:** her malzemeden 1 ★ ve o yıldızın **birim gücü** (o formun birim/yıldız ortalaması) harcanır.
- **Fusion gücü (DPS):**
  - `(u_naji × 10 × 1.2 + u_A × dmg_A × hız_A + u_B × dmg_B × hız_B) × ortalama hız çarpanı × 1.5 × Aktarım × √(CM_A × CM_B) × ORT × StarRes`.
  - **Aktarım:** `1 + Fusion Synergy (5 sv × 0.05) + Fusion Overdrive (0.30)`, en fazla 1.55.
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

| # | Tarif | Fusion | Tema | Skill | id |
|---|---|---|---|---|---|
| 1 | NovajiMon + InfajiMon + TsujiMon | StajiMon | Steam | Scalding Geyser | fire+water |
| 2 | NovajiMon + InfajiMon + QuajiMon | MagjiMon | Magma | Volcanic Fissure | fire+earth |
| 3 | NovajiMon + InfajiMon + HurjiMon | PlajiMon | Plasma | Inferno Cyclone | fire+air |
| 4 | NovajiMon + InfajiMon + RadjiMon | SolajiMon | Solar | Solar Flare | fire+light |
| 5 | NovajiMon + InfajiMon + SinjiMon | NethajiMon | Nether | Abyssal Nova | fire+void |
| 6 | NovajiMon + InfajiMon + VerjiMon | PhojiMon | Phoenix | Ashen Bloom | fire+life |
| 7 | NovajiMon + InfajiMon + ReajiMon | HelajiMon | Hellfire | Cremation | fire+death |
| 8 | NovajiMon + TsujiMon + QuajiMon | SwajiMon | Swamp | Toxic Mire | water+earth |
| 9 | NovajiMon + TsujiMon + HurjiMon | BliajiMon | Blizzard | Raging Blizzard | water+air |
| 10 | NovajiMon + TsujiMon + RadjiMon | PrijiMon | Prism | Prismatic Deluge | water+light |
| 11 | NovajiMon + TsujiMon + SinjiMon | AbajiMon | Abyss | Crushing Trench | water+void |
| 12 | NovajiMon + TsujiMon + VerjiMon | OajiMon | Oasis | Tidal Sanctuary | water+life |
| 13 | NovajiMon + TsujiMon + ReajiMon | StyjiMon | Styx | Undertow Harvest | water+death |
| 14 | NovajiMon + QuajiMon + HurjiMon | SanjiMon | Sandstorm | Venom Sandstorm | earth+air |
| 15 | NovajiMon + QuajiMon + RadjiMon | CryjiMon | Crystal | Radiant Spires | earth+light |
| 16 | NovajiMon + QuajiMon + SinjiMon | ObjiMon | Obsidian | Gravity Quake | earth+void |
| 17 | NovajiMon + QuajiMon + VerjiMon | BriajiMon | Briar | Bramble Prison | earth+life |
| 18 | NovajiMon + QuajiMon + ReajiMon | GrajiMon | Grave | Plague Tomb | earth+death |
| 19 | NovajiMon + HurjiMon + RadjiMon | AurojiMon | Aurora | Luminous Cyclone | air+light |
| 20 | NovajiMon + HurjiMon + SinjiMon | RifjiMon | Rift | Vacuum Rift | air+void |
| 21 | NovajiMon + HurjiMon + VerjiMon | SpojiMon | Spore | Pollen Whirlwind | air+life |
| 22 | NovajiMon + HurjiMon + ReajiMon | WrajiMon | Wraith | Soul Maelstrom | air+death |
| 23 | NovajiMon + RadjiMon + SinjiMon | EclijiMon | Eclipse | Total Eclipse | light+void |
| 24 | NovajiMon + RadjiMon + VerjiMon | BlojiMon | Bloom | Sanctuary Beam | light+life |
| 25 | NovajiMon + RadjiMon + ReajiMon | JudjiMon | Judgment | Final Verdict | light+death |
| 26 | NovajiMon + SinjiMon + VerjiMon | ParajiMon | Parasite | Siphon Singularity | void+life |
| 27 | NovajiMon + SinjiMon + ReajiMon | OblijiMon | Oblivion | Event Horizon | void+death |
| 28 | NovajiMon + VerjiMon + ReajiMon | CycjiMon | Cycle | Circle of Fate | life+death |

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

## 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli

### 5.1. Dört Para Birimi

| Para | Tür (Godot) | Kazanım | Harcama | Ölümde | Rebirth'te |
|---|---|---|---|---|---|
| MonCoin (MC değil, "Mon") | float | Her öldürme: `MonCoinBase(F) × rol_coin × Π(1+moncoin_pct) × 10^R × (Lucky Drop ise ×2)`. Boss: ×10 (Milestone ek ×2). Run 0 MonCoin ile başlar (§2.4). | Realm Upgrade, birim, Evolve ücreti, Fusion ücreti | Silinir | Silinir |
| NodeCoin (NC) | float | Her öldürme: `NodeCoinBase(F) × rol_coin × Π(1+nodecoin_pct) × 3^R × (Lucky Drop ise ×2)`. Boss ×10 (Milestone ek ×2). | Normal Node ağacı (NC Node'ları) | **Korunur** (anında profile yazılır) | Bakiye **sıfırlanır** |
| MutateCoin (MC) | int | Bir Region Boss'u bu Rebirth döngüsünde **ilk kez** kesmek: 1 MC (Mutate Abundance I: 2, II: 3). Mutate Abundance II her Rebirth başında +2 MC. | Unlock ve Evolve Node'ları (her biri 1 MC) | Korunur | Bakiye sıfırlanır; harcananlar Node'larla birlikte sıfırlanır |
| Rebirth Coin (RC) | int | Her Rebirth +1 RC. Endless'ta F200 üstü her yeni 10'luk Boss eşiğinin ilk kesimi +1 RC. | Rebirth ağacı; ağaç bitince Eternal Power | Korunur | **Korunur** (kalıcı) |

- **Taban eğriler:** `MonCoinBase(F) = 1 × 1.24^(F−1)`, `NodeCoinBase(F) = 1 × 1.18^(F−1)` (Node Overflow ile taban 1.19).
- **Rol coin çarpanı:** §3.2 tablosundaki `coin` sütunu (Ön Sıra 1.0, Tank 2.0, Arka Sıra 1.2, Sürü 0.4 × 3 kişi).
- **Yuvarlama yok:** düşümler float olarak toplanır. Ekranda §14.4 sayı biçimiyle gösterilir. v1'deki INT/ROUND farkı (inceleme s.2) böylece ortadan kalkar.
- **Endless:** coin'ler her zaman **gerçek kattan** hesaplanır; Eternal Ascension yalnızca düşman statlarını aşağı çeker (§8).

### 5.2. Realm Upgrade Menüsü (MonCoin, run içi)

| Satır | Taban fiyat (MonCoin) | Etki | Görünürlük | id |
|---|---|---|---|---|
| Mouse Attack | 3 | hasar × M(L) | her zaman | `mouse_attack` |
| Hero Vitality | 4 | Max HP × V(L) | her zaman | `hero_vitality` |
| {class} Gücü | 6 | hasar × M(L) | sınıf sahnedeyken | `class_power` |
| {class} Pasifi | 25 | pasif × P(L) | pasif Node'u alınmış ve sınıf sahnedeyken | `passive` |

- **Fiyat:** `UpgradeCost(satır, L) = taban × 1.25^L`. L = mevcut seviye; ilk alım L=0 fiyatıdır. MonCoin kat başına ×1.24 büyüdüğü için oyuncu kat başına yaklaşık 1 seviye alır.
- **Hasar etkisi:** `M(L) = (1 + 0.1 × L) × 2^(L/10)`. Üs süreklidir; Godot'ta `pow(2.0, L / 10.0)`.
- **Hero Vitality etkisi:** `V(L) = (1 + 0.1 × L) × 2^(L/10)`. Seviye alındığında Max HP artar; mevcut can da aynı miktarda artar (iyileştirme değildir, fark eklenir).
- **Pasif etkisi:** `P(L) = 1 + 0.1 × L` (§4.4).
- **Tavan:** her satırın en yüksek seviyesi `20 + Upgrade Cap I/II`; sırasıyla 20 → 100 → 250. Endless'ta tavan `+1 × (F − 200)` kadar esner.
- **Görünürlük:** "<Sınıf> Gücü" satırı o sınıftan sahnede birim varken, "<Sınıf> Pasifi" satırı pasif Node'u alınmış ve sınıf sahnedeyken görünür.

| L | M(L) hasar | V(L) Max HP | P(L) pasif | fiyat çarpanı 1.25^L |
|---|---|---|---|---|
| 0 | 1 | 1 | 1 | 1 |
| 1 | 1.18 | 1.18 | 1.1 | 1.25 |
| 5 | 2.12 | 2.12 | 1.5 | 3.05 |
| 10 | 4 | 4 | 2 | 9.31 |
| 20 | 12 | 12 | 3 | 86.7 |
| 30 | 32 | 32 | 4 | 808 |
| 50 | 192 | 192 | 6 | 70.1K |
| 100 | 11.3K | 11.3K | 11 | 4.91B |
| 150 | 524K | 524K | 16 | 344T |
| 250 | 872M | 872M | 26 | 1.69Sp |

### 5.3. Birim, Evolve ve Fusion Fiyatları

- **Birim:** `UnitCost(k) = 8 × 1.2^k × 1.04^(k²)` × Recruiter indirimi (her sınıf kendi `k` sayacını tutar, run başında 0). Ordu sınırı yoktur; `k²` terimi doğal frendir.
- **Evolve ücreti:** o sınıfın sıradaki birim fiyatı × 1 (§4.3).
- **Fusion ücreti:** `20 × MonCoinBase(F)` (§4.5).

| k (alınmış birim) | UnitCost(k) | 0..k toplamı |
|---|---|---|
| 0 | 8 | 8 |
| 1 | 9.98 | 18 |
| 5 | 53.1 | 135 |
| 9 | 990 | 1.84K |
| 10 | 2.5K | 4.34K |
| 15 | 838K | 1.16M |
| 20 | 2B | 2.45B |
| 25 | 33.8T | 38.5T |
| 30 | 4.06Qi | 4.43Qi |
| 40 | 21.1No | 21.9No |
| 50 | 2.79e47 | 2.84e47 |

### 5.4. Harcama Önceliği ve Otomasyon

Otomatik harcama (Auto-Upgrade, Auto-Recruit, Auto-Evolve, ve Auto-Fusion) **aynı tek algoritmayı** kullanır. Simülasyon da bu algoritmayla oynar:

1. **Evolve önce:** Evolve Node'u açık ve stoğu `gerekli` sayıya ulaşmış her sınıf için, ücret karşılanıyorsa Evolve yapılır. Döngü başa döner.
2. **En ucuz aday:** açık adaylar şunlardır:
   - Mouse Attack ve Hero Vitality.
   - Her açık sınıf için birim (sınırsız).
   - Sahnedeki her sınıfın Gücü ve aktif Pasifi.

   En ucuz aday alınır. Yetmiyorsa döngü biter.
3. **Fusion en son:** Fusion açıksa, NovajiMon ★ ve iki farklı Evolved ★ varken ücret yetiyorsa birleştirilir. Önce koleksiyonda **olmayan** tarif (pasif katlaması için), sonra yıldız başına en güçlü malzeme çifti seçilir. Auto-Fusion Favorite yalnızca favori tarifleri bu sırayla üretir.

**Oyuncu kontrolleri (karar §18):** oyunu etkileyen anahtarlar Ayarlar ekranında değil, oyun sırasında elin altında olsun diye Realm'dedir.

- **Realm Auto şeridi** (sağ panelin altı, her sekmede görünür; §12.2):
  - **Upgrades** (`ui.auto.upgrades`): Auto-Upgrade Node'u. Mouse, Vitality, Güç ve Pasif adaylarını alır.
  - **Majimon** (`ui.auto.units`): Auto-Recruit Majimon (Rebirth). Birimleri alır; Auto-Evolve alındıysa Evolve de yapar.
  - **Cards** (`ui.auto.cards`): Auto-Pick Cards Node'u (§9.1).
  - Kilitli anahtar soluk ve kilit simgeli görünür; üstüne gelince onu açan Node'u söyler (`ui.auto.locked`). Bir otomasyon ilk kez alındığında anahtarı açık gelir.
- **Fusion sekmesinin altı** (Act 2; Act 1'de Fusion sekmesi gizlidir ve Auto-Recruit henüz yoktur):
  - **Fusion Reserve** (%0–50, `ui.fusion.reserve`): her MonCoin gelirinin bu payı Fusion için ayrılan bir birikime (kumbara) eklenir. Otomatik harcama yalnızca kalan MonCoin'i kullanır. Fusion ücreti önce kumbaradan ödenir. Kumbara MonCoin bakiyesini aşamaz; manuel alımlar kumbarayı yok sayar.
  - **Excluded Classes** (`ui.fusion.exclude`): otomatik harcama bu sınıfların birimlerini almaz ve onları Evolve etmez. Manuel alım serbesttir.
  - Auto-Fusion Favorite anahtarı Favorites alt sekmesindedir.
- Bu seçimler profilde (`automation`) saklanır ve Rebirth'te korunur (§14.3).

Manuel alım her zaman mümkündür. Auto-Upgrade ve Auto-Recruit aynı bütçeyi kullandığı için ayrı kuyruk tutulmaz: tek algoritma her MonCoin değişiminde (öldürme, dalga sonu) bir kez çalışır.

**Run başı:** run F1'den 0 MonCoin ile başlar; hazırlık adımı yoktur. Ordu, kazanılan her MonCoin'le bu algoritmayla canlı kurulur (§2.4). Blitz katları hasar vermediği için Auto-Recruit'i olmayan oyuncu da güvenle başlar.

### 5.5. Matematiksel Omurga (neden bu sayılar)

- **Düşman canı:** kat başına ×1.23. MonCoin ×1.24 ve Upgrade fiyatı ×1.25 olduğundan oyuncu her satırda kat başına yaklaşık 1 seviye alır.
  - Tek seviyenin hasar etkisi `M(L+1)/M(L)`: L=10'da ×1.13, L=30'da ×1.10.
  - Oyuncu Mouse, ordu, Güç ve Pasif satırlarını birlikte büyütür, ama run içi toplam büyüme düşman canının ×1.23'ünün altında kalır.
  - Bu açık her katta birikir ve run'ı bitirir. Bu bir **koşu içi açık** (in-run deficit) tasarımıdır (Pecorella, Math of Idle Games I).
- **Açığı kapatan kalıcı güç:** Node'lar, MC ile açılan sınıflar, Rebirth çarpanları. Node fiyatları her seviyenin hedef katından üretilir (§6.3). Böylece neredeyse her ölümde en az 1 Node seviyesi alınır.
- **NodeCoin ×1.18 < HP ×1.23:** aşağı katta farm yapmak NC/HP oranında verimsizdir (F100'de F1'in ~%1.6'sı). İlerlemenin yolu yeni katlardır.
- **Momentum Climb ekonomisi:** her run F1'den başladığı için oyuncu alt katların coin'ini de toplar. MonCoin ×1.24 büyüdüğü için F1 – B−10 arasının toplamı son katların küçük bir kısmıdır. Trail Memory dalga azaltsa da katın toplam coin'i korunur (§2.4).

## 6. Normal Node Ağacı (79 Node)

### 6.1. Mimari, Satın Alma ve Respec

- **Yapı:** ortada **MajiMon Awakening (Root)** bulunur. Ondan dört ana dal ve bir NajiMon gövdesi çıkar:
  - **Health:** Kuzey.
  - **Attack:** Doğu.
  - **Utility:** Batı.
  - **Chance:** Güney.
  - **NajiMon gövdesi:** Kuzey-Doğu diyagonali.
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
  - NajiMon gövdesi: `(d, −d)`.
  - Health: `(l, −d)`; Attack: `(d, l)`; Utility: `(−d, l)`; Chance: `(l, d)`.
  - Tablolardaki `ızgara` sütunu bu dönüşümün sonucudur.

### 6.2. Prolog ve Root

Oyunun ilk run'ı **senaryolu Prolog**dur (v1 FTUE, dakika 0–2). Realm henüz uyanmamıştır:

1. Oyuncu Mouse ile 2 Ön Sıra düşmanı keser (2 NC).
2. Ardından "Realm Çöküşü" ara sahnesiyle run biter. Bu bir savaş sonucu değildir. Oyuncu 60 sn içinde 2 kesimi tamamlamazsa Prolog yine biter ve en az 1 NC verilir; Root her durumda alınabilir.
3. Node ekranında yalnızca parlayan Root görünür: **MajiMon Awakening (1 NC)**.
4. Root alınınca NajiMon satın alımı ve 4 dal açılır.

Prolog yalnızca profilin ilk run'ında oynanır. Simülasyon da bu kuralla çalışır; 2. run F1'den başlar ve medyanda F30 Boss'una ulaşır.

### 6.3. Fiyat Üretimi (tek formül)

Her NC Node seviyesi için bir **hedef kat** (`tf_L`) vardır. Bu kat, tipik oyuncunun o seviyeyi satın alması beklenen kattır ve `tools/calibrate.py` ile üretilir. Kalibrasyonun kuralı: planlanan seviyeler alınmış bir oyuncunun her kattaki tek hedef DPS / Ön Sıra HP oranı ≈ 3'tür (Milestone bölgelerinde 4.5, F30/F40'ta 3.6). Böylece ağaç gücü kat kat düzgün dağılır.

- **Fiyat:** `Fiyat(L) = yuvarla(10^(C(tf_L) + 0.3))`.
- **C(tf):** dayanak noktaları arasında doğrusal enterpolasyondur. Dayanaklar, o kata kadar giden bir run'ın NodeCoin gelirinin ~%50'sidir: F1 → 10^1.70, F17 → 10^3.00, F30 → 10^3.95, F40 → 10^4.60, F50 → 10^5.35, F60 → 10^6.20, F70 → 10^7.15, F80 → 10^8.10, F90 → 10^9.05, F100 → 10^10.05.
- **F100 sonrası:** kat başına +0.095 (Act 2 Node'ları; efektif kat = kat + 6.64 × Rebirth).
- **Artış koruması:** bir seviye, önceki seviyenin en az ×1.10'u olacak şekilde düzeltilir.
- **Yuvarlama:**
  - 100'ün altı tam sayıya yuvarlanır.
  - 100 ve üstü ilk 2 anlamlı basamağa yuvarlanır (1234 → 1200).
  - Yarım değerler yukarı yuvarlanır (16.5 → 17). Excel `ROUND` ve GDScript `round()` ile aynıdır; Python'un `round()` fonksiyonu (16.5 → 16) kullanılmaz.
  - Her seviye **ayrı** yuvarlanır. Tekli ve toplu alım aynı bedeli verir (inceleme s.3).
- **Yetişme kontrolü:** bir seviye o anda alınamıyorsa bile, oyuncu birkaç kat sonra o kadar NC'yi tek run'da kazanır. Simülasyonda NC'si yetmediği için hiç Node alamadan biten run yoktur.

| Dal | Node | MC Node | NC seviyesi | Tüm NC seviyeleri toplam bedeli |
|---|---|---|---|---|
| Root | 1 | 0 | 1 | 1 |
| NajiMon | 3 | 1 | 10 | 2.93B |
| Health | 16 | 4 | 48 | 1.9Qa |
| Attack | 17 | 4 | 51 | 17.2Qa |
| Utility | 23 | 4 | 74 | 217T |
| Chance | 19 | 4 | 53 | 11Qa |
| **Toplam** | 79 | 17 | 237 | 30.3Qa |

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

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| MajiMon Awakening | `awakening` | — | 1 | NC | 1 | 1 | NajiMon satın almayı açar; 4 ana dalı görünür kılar. | (0,0) |
| NajiMon Mastery I | `naji_mastery_1` | MajiMon Awakening | 5 | NC | 11K / 13K / 15K / 17K / 68K | 27 / 28 / 29 / 29 / 39 | NajiMon/NovajiMon hasarı +%20, saldırı hızı +%5 (seviye başına). | (1,-1) |
| NajiMon Mastery II | `naji_mastery_2` | NajiMon Mastery I | 5 | NC | 68M / 250M / 480M / 930M / 1.2B | 74 / 80 / 83 / 86 / 87 | NajiMon/NovajiMon hasarı +%40, saldırı hızı +%8 (seviye başına). | (2,-2) |
| NovajiMon Evolve | `novaji_evolve` | NajiMon Mastery II | 1 | MC | 1 MC | — | NajiMon → NovajiMon Evolve'unu açar. | (3,-3) |

#### Health (Kuzey) — Water, Life

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Vitality I | `vitality_1` | MajiMon Awakening | 5 | NC | 9.1K / 13K / 14K / 15K / 18K | 26 / 28 / 28 / 29 / 30 | Ana karakter Max HP +%20 (seviye başına). | (0,-1) |
| Regeneration I | `regen_1` | Vitality I | 5 | NC | 18K / 68K / 94K / 100K / 110K | 30 / 39 / 41 / 41 / 42 | Saniyede Max HP'nin %0.4'ü kadar can yenileme (seviye başına; tavan %10/sn). | (-1,-2) |
| Recruiter I | `recruit_1` | Vitality I | 5 | NC | 370 / 560 / 830 / 1.2K / 1.9K | — / — / — / — / — | Majimon birim fiyatı -%3 (seviye başına). | (0,-2) |
| Unlock: WajiMon | `unlock_water` | Vitality I | 1 | MC | 1 MC | — | WajiMon sınıfını açar. | (1,-2) |
| Regeneration II | `regen_2` | Regeneration I | 5 | NC | 4.9M / 6.1M / 6.7M / 7.4M / 8.1M | 62 / 63 / 63 / 63 / 64 | Tüm Health Regen etkisi +%25 (seviye başına; can yenilemeyi çarpar). | (-1,-3) |
| Vitality II | `vitality_2` | Recruiter I | 5 | NC | 1.4M / 1.5M / 4.9M / 5.4M / 5.9M | 56 / 56 / 62 / 62 / 62 | Ana karakter Max HP +%35 (seviye başına). | (0,-3) |
| WajiMon Passive | `water_passive` | Unlock: WajiMon | 1 | NC | 43B | 103 | WajiMon Health Regen pasifini açar (Upgrade menüsünde geliştirilir). | (1,-3) |
| Unlock: LiajiMon | `unlock_life` | Regeneration II | 1 | MC | 1 MC | — | LiajiMon sınıfını açar. | (-1,-4) |
| Recruiter II | `recruit_2` | Vitality II | 5 | NC | 450K / 680K / 1M / 1.5M / 2.3M | — / — / — / — / — | Majimon birim fiyatı -%4 (seviye başına). | (0,-4) |
| Evolve: TsujiMon | `evolve_water` | WajiMon Passive | 1 | MC | 1 MC | — | WajiMon → TsujiMon Evolve'unu açar. | (1,-4) |
| LiajiMon Passive | `life_passive` | Unlock: LiajiMon | 1 | NC | 83B | 106 | LiajiMon Max HP pasifini açar. | (-1,-5) |
| Vitality III | `vitality_3` | Recruiter II | 5 | NC | 3.5B / 5.6B / 6.2B / 6.8B / 7.5B | 92 / 94 / 94 / 94 / 94 | Ana karakter Max HP +%50 (seviye başına). | (0,-5) |
| Evolve: VerjiMon | `evolve_life` | LiajiMon Passive | 1 | MC | 1 MC | — | LiajiMon → VerjiMon Evolve'unu açar. | (-1,-6) |
| Second Wind | `second_wind` | Vitality III | 1 | NC | 5.6B | 94 | Her run'da 1 kez can 0'a inince %30 HP ile hayatta kalır. | (0,-6) |
| Vitality IV | `vitality_4` | Second Wind | 5 | NC | 5.3T / 7.2T / 9.7T / 13T / 18T | — / — / — / — / — | Ana karakter Max HP +%80 (seviye başına). | (0,-7) |
| Recruiter III | `recruit_3` | Second Wind | 5 | NC | 140T / 210T / 320T / 470T / 710T | — / — / — / — / — | Majimon birim fiyatı -%5 (seviye başına). | (1,-7) |

#### Attack (Doğu) — Fire, Air

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Sharp Click I | `sharp_click_1` | MajiMon Awakening | 5 | NC | 4.6K / 11K / 13K / 14K / 15K | 22 / 27 / 28 / 28 / 29 | Mouse Attack hasarı +%25 (seviye başına). | (1,0) |
| Auto-Strike | `auto_strike` | Sharp Click I | 1 | NC | 4.6K | 22 | İmlecin altındaki alana otomatik vurur; tıklama zorunluluğu kalkar. | (2,-1) |
| Swift Strike I | `swift_strike_1` | Sharp Click I | 5 | NC | 15K / 18K / 79K / 94K / 110K | 29 / 30 / 40 / 41 / 42 | Mouse ve tüm Majimon Attack Speed +%10 (seviye başına). | (2,0) |
| Unlock: FajiMon | `unlock_fire` | Sharp Click I | 1 | MC | 1 MC | — | FajiMon sınıfını açar. | (2,1) |
| Sharp Click II | `sharp_click_2` | Auto-Strike | 5 | NC | 1.4M / 1.5M / 4.9M / 5.4M / 5.9M | 56 / 56 / 62 / 62 / 62 | Mouse Attack hasarı +%40 (seviye başına). | (3,-1) |
| Majimon Might I | `majimon_might_1` | Swift Strike I | 5 | NC | 130K / 800K / 980K / 1.2M / 1.3M | 43 / 53 / 54 / 55 / 55 | Tüm Majimon'ların düz vuruş ve skill hasarı +%25 (seviye başına). | (3,0) |
| FajiMon Passive | `fire_passive` | Unlock: FajiMon | 1 | NC | 28B | 101 | FajiMon Attack % pasifini açar. | (3,1) |
| Backline Focus | `backline_focus` | Sharp Click II | 3 | NC | 9.4M / 15M / 18M | 65 / 67 / 68 | Seçilen 1 / 2 / 3 Majimon sınıfı doğrudan arka sıradaki menzilli düşmanlara odaklanır. | (4,-1) |
| Majimon Might II | `majimon_might_2` | Majimon Might I | 5 | NC | 18M / 44M / 200M / 390M / 600M | 68 / 72 / 79 / 82 / 84 | Tüm Majimon hasarı +%45 (seviye başına). | (4,0) |
| Evolve: InfajiMon | `evolve_fire` | FajiMon Passive | 1 | MC | 1 MC | — | FajiMon → InfajiMon Evolve'unu açar. | (4,1) |
| Unlock: AajiMon | `unlock_air` | FajiMon Passive | 1 | MC | 1 MC | — | AajiMon sınıfını açar. | (4,2) |
| Swift Strike II | `swift_strike_2` | Backline Focus | 5 | NC | 1.8B / 2B / 2.8B / 3.1B / 3.5B | 89 / 89 / 91 / 91 / 92 | Mouse ve tüm Majimon Attack Speed +%15 (seviye başına). | (5,-1) |
| Skill Haste I | `skill_haste_1` | Majimon Might II | 5 | NC | 5.6B / 6.2B / 6.8B / 7.5B / 8.3B | 94 / 94 / 94 / 94 / 94 | Majimon skill bekleme süresi -%5 (seviye başına). | (5,0) |
| AajiMon Passive | `air_passive` | Unlock: AajiMon | 1 | NC | 67B | 105 | AajiMon Attack Speed % pasifini açar. | (5,2) |
| Majimon Might III | `majimon_might_3` | Skill Haste I | 5 | NC | 11B / 200B / 310B / 480B / 740B | 97 / 110 / 112 / 114 / 116 | Tüm Majimon hasarı +%75 (seviye başına). | (6,0) |
| Evolve: HurjiMon | `evolve_air` | AajiMon Passive | 1 | MC | 1 MC | — | AajiMon → HurjiMon Evolve'unu açar. | (6,2) |
| Skill Haste II | `skill_haste_2` | Majimon Might III | 5 | NC | 1.3Qa / 2Qa / 2.9Qa / 4.4Qa / 6.6Qa | — / — / — / — / — | Skill bekleme süresi -%6 (seviye başına; toplam tavan -%55). | (7,0) |

#### Utility (Batı) — Earth, Void

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Coin Gain I | `coin_gain_1` | MajiMon Awakening | 5 | NC | 11K / 13K / 15K / 68K / 94K | 27 / 28 / 29 / 39 / 41 | MonCoin kazanımı +%20 (seviye başına). | (-1,0) |
| Armor I | `armor_1` | Coin Gain I | 5 | NC | 13K / 15K / 18K / 68K / 94K | 28 / 29 / 30 / 39 / 41 | Ana karakter Armor +3 puan (= %3 hasar azaltma, seviye başına; tavan %80). | (-2,-1) |
| Wave Density I | `wave_density_1` | Coin Gain I | 5 | NC | 24K / 94K / 110K / 130K / 140K | 32 / 41 / 42 / 43 / 43 | Dalga başına gelen düşman yuvası +1 (seviye başına). | (-2,0) |
| Blast Radius I | `blast_radius_1` | Coin Gain I | 5 | NC | 13K / 15K / 24K / 94K / 100K | 28 / 29 / 32 / 41 / 41 | Mouse Attack alanı +%15 (seviye başına). | (-2,1) |
| Auto-Upgrade | `auto_upgrade` | Armor I | 1 | NC | 15K | 29 | Realm Upgrade menüsünü MonCoin oldukça en ucuzdan başlayarak otomatik alır (aç/kapa). | (-3,-1) |
| Coin Gain II | `coin_gain_2` | Wave Density I | 5 | NC | 1.4M / 1.5M / 1.7M / 4.9M / 5.4M | 56 / 56 / 56 / 62 / 62 | MonCoin kazanımı +%35 (seviye başına). | (-3,0) |
| Unlock: EajiMon | `unlock_earth` | Blast Radius I | 1 | MC | 1 MC | — | EajiMon sınıfını açar. | (-3,1) |
| Upgrade Cap I | `upgrade_cap_1` | Auto-Upgrade | 5 | NC | 24K / 160K / 1.4M / 6.1M / 18M | 32 / 44 / 56 / 63 / 68 | Realm Upgrade maks. seviye sınırı +16 (seviye başına; 20 → 100). | (-4,-1) |
| Node Harvester I | `node_harvester_1` | Coin Gain II | 5 | NC | 4.9M / 5.4M / 5.9M / 6.5M / 7.2M | 62 / 62 / 62 / 63 / 63 | NodeCoin kazanımı +%20 (seviye başına). | (-4,0) |
| EajiMon Passive | `earth_passive` | Unlock: EajiMon | 1 | NC | 54B | 104 | EajiMon Armor pasifini açar. | (-4,1) |
| Blitz Path I | `blitz_path_1` | Upgrade Cap I | 3 | NC | 18K / 27K / 41K | — / — / — | Blitz: Rekor Boss'un 40 / 30 / 20 kat altına kadar katlar tek seferde gelir (Boss yok, hızlı geçiş). | (-5,-1) |
| Continuous Wave | `continuous_wave` | Node Harvester I | 1 | NC | 9.4M | 65 | Dalgalar arası bekleme 2.0 sn → 0.5 sn olur (Realm ekranında aç/kapa). | (-5,0) |
| Evolve: QuajiMon | `evolve_earth` | EajiMon Passive | 1 | MC | 1 MC | — | EajiMon → QuajiMon Evolve'unu açar. | (-5,1) |
| Unlock: VajiMon | `unlock_void` | EajiMon Passive | 1 | MC | 1 MC | — | VajiMon sınıfını açar. | (-5,2) |
| Wave Rush | `wave_rush` | Blitz Path I | 5 | NC | 1.4B / 1.5B / 1.8B / 2.2B / 2.8B | 88 / 88 / 89 / 90 / 91 | Düşman yürüyüş hızı +%12 (seviye başına; hızlı farm için). | (-6,-1) |
| Node Harvester II | `node_harvester_2` | Continuous Wave | 5 | NC | 1.4B / 1.8B / 2.8B / 3.1B / 5.6B | 88 / 89 / 91 / 91 / 94 | NodeCoin kazanımı +%35 (seviye başına). | (-6,0) |
| VajiMon Passive | `void_passive` | Unlock: VajiMon | 1 | NC | 100B | 107 | VajiMon Mouse Attack alanı pasifini açar. | (-6,2) |
| Merge Mastery | `merge_mastery` | Wave Rush | 5 | NC | 5.6B / 6.2B / 6.8B / 7.5B / 8.3B | 94 / 94 / 94 / 94 / 94 | Evolve için gereken birim sayısı -1 (10 → 5). Evolved gücü harcanan birimle orantılıdır. | (-7,-1) |
| Coin Gain III | `coin_gain_3` | Node Harvester II | 5 | NC | 5.6B / 7.1B / 8.9B / 160B / 250B | 94 / 95 / 96 / 109 / 111 | MonCoin kazanımı +%60 (seviye başına). | (-7,0) |
| Evolve: SinjiMon | `evolve_void` | VajiMon Passive | 1 | MC | 1 MC | — | VajiMon → SinjiMon Evolve'unu açar. | (-7,2) |
| Blitz Path II | `blitz_path_2` | Merge Mastery | 2 | NC | 750M / 1.1B | — / — | Blitz, Rekor Boss'un 15 / 10 kat altına kadar uzanır. | (-8,-1) |
| Fusion Synergy (Act 1'de mühürlü) | `fusion_synergy` | Coin Gain III | 5 | NC | 16T / 24T / 36T / 54T / 81T | — / — / — / — / — | Fusion'a aktarılan güç +%5 (seviye başına; %100 → %125). Act 1'de mühürlüdür. | (-8,0) |
| Upgrade Cap II | `upgrade_cap_2` | Blitz Path II | 5 | NC | 5.6B / 6.2B / 380B / 2.2T / 2.8T | 94 / 94 / 113 / 121 / 122 | Realm Upgrade maks. seviye sınırı +30 (seviye başına; 100 → 250). Endless'ta tavan her katta +1 esner. | (-9,-1) |

#### Chance (Güney) — Light, Death

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Crit Chance I | `crit_chance_1` | MajiMon Awakening | 5 | NC | 13K / 14K / 18K / 79K / 94K | 28 / 28 / 30 / 40 / 41 | Mouse ve tüm Majimon Crit Chance +%2 (seviye başına). | (0,1) |
| Crit Power I | `crit_power_1` | Crit Chance I | 5 | NC | 68K / 94K / 100K / 110K / 130K | 39 / 41 / 41 / 42 / 43 | Crit Damage çarpanı +0.15x (seviye başına; x1.50 → x2.25). | (0,2) |
| Card Luck I | `card_luck_1` | Crit Chance I | 5 | NC | 130K / 800K / 1.2M / 1.3M / 1.4M | 43 / 53 / 55 / 55 / 56 | Kart nadirlik ağırlığı: Common -3, Uncommon +1, Rare +2 (seviye başına). | (-1,2) |
| Unlock: LajiMon | `unlock_light` | Crit Chance I | 1 | MC | 1 MC | — | LajiMon sınıfını açar. | (1,2) |
| Lucky Drop I | `lucky_drop_1` | Crit Power I | 5 | NC | 1.4M / 4.9M / 5.4M / 6.1M / 6.7M | 56 / 62 / 62 / 63 / 63 | Düşman ölünce %5 şansla (seviye başına) 2x MonCoin & NodeCoin düşer. | (0,3) |
| Card Reroll | `card_reroll` | Card Luck I | 3 | NC | 6.1M / 6.7M / 7.6M | 63 / 63 / 64 | Her kart seçiminde 1 / 2 / 3 ücretsiz yenileme hakkı. | (-1,3) |
| Auto-Pick Cards | `auto_pick_cards` | Card Luck I | 1 | NC | 6.5K | — | Kart hakkı gelince seçim ekranı açılmadan teklifin en yüksek nadirlikteki kartı alınır (eşitlikte en soldaki; Reroll kullanılmaz). Realm Auto şeridinde aç/kapa. | (-2,3) |
| LajiMon Passive | `light_passive` | Unlock: LajiMon | 1 | NC | 35B | 102 | LajiMon Crit Chance pasifini açar. | (1,3) |
| Crit Chance II | `crit_chance_2` | Lucky Drop I | 5 | NC | 750M / 1.4B / 1.5B / 1.7B / 2.2B | 85 / 88 / 88 / 88 / 90 | Crit Chance +%3 (seviye başına; toplam tavan %100). | (0,4) |
| Trail Memory | `trail_memory` | Card Reroll | 5 | NC | 79K / 120K / 180K / 270K / 400K | — / — / — / — / — | Geçilmiş katlarda (Rekor Boss'a kadar, Blitz dışı) dalga sayısı -%6 (seviye başına; 10 → 7). Katın toplam MonCoin ve NodeCoin'i değişmez. | (-1,4) |
| Evolve: RadjiMon | `evolve_light` | LajiMon Passive | 1 | MC | 1 MC | — | LajiMon → RadjiMon Evolve'unu açar. | (1,4) |
| Unlock: DajiMon | `unlock_death` | LajiMon Passive | 1 | MC | 1 MC | — | DajiMon sınıfını açar. | (2,4) |
| Crit Power II | `crit_power_2` | Crit Chance II | 5 | NC | 2.2B / 2.8B / 3.1B / 4.5B / 5.6B | 90 / 91 / 91 / 93 / 94 | Crit Damage +0.35x (seviye başına). | (0,5) |
| Card Choice +1 | `card_choice` | Trail Memory | 1 | NC | 5.6B | 94 | Kart seçiminde 3 yerine 4 kart sunulur. | (-1,5) |
| DajiMon Passive | `death_passive` | Unlock: DajiMon | 1 | NC | 130B | 108 | DajiMon Crit Damage pasifini açar. | (2,5) |
| Crit Power III | `crit_power_3` | Crit Power II | 5 | NC | 600B / 920B / 1.1T / 1.4T / 1.8T | 115 / 117 / 118 / 119 / 120 | Crit Damage +0.75x (seviye başına). | (0,6) |
| Card Luck II | `card_luck_2` | Card Choice +1 | 5 | NC | 5.6B / 6.2B / 6.8B / 7.5B / 8.3B | 94 / 94 / 94 / 94 / 94 | Kart nadirlik ağırlığı: Common -3, Uncommon -1.6, Rare +0.4, Epic +2.2, Legendary +1.6, Mythic +0.4 (seviye başına). | (-1,6) |
| Evolve: ReajiMon | `evolve_death` | DajiMon Passive | 1 | MC | 1 MC | — | DajiMon → ReajiMon Evolve'unu açar. | (2,6) |
| Double Card | `double_card` | Card Luck II | 1 | NC | 11Qa | — | Boss kesince %20 şansla aynı tekliften 2. bir kart seçme hakkı. | (-1,7) |

## 7. Rebirth (Prestige) ve Act 2

### 7.1. Kapı, Kat Tavanı ve Çarpanlar

- **Kat tavanı:** `MaxFloor(R) = min(200, 100 + 10 × R)`. R = yapılmış Rebirth sayısı. Tavanın üstüne çıkılamaz; tavan katının Boss'u **kapı Boss'udur**.
- **Kapı:** `Gate(R) = 100 + 10 × R` (R0: F100, R1: F110 … R9: F190). Kapı Boss'u kesilince run biter ve **Rebirth ekranı** açılır:
  - "Rebirth Yap" seçeneği önerilendir.
  - "Sonra" seçilirse döngüde kalınır. Rebirth butonu Node ekranında durur, ama tavan nedeniyle yeni kat açılmaz.
- **R10 → F200:** F200 Boss'u (Aurelia Capital) bir kapı değil, finaldir. Kesilince **Aurelia Sovereign Relic** düşer ve Crown of Eternity açılır (§7.4).
- **Çarpanlar (kalıcı, R ile):**
  - MonCoin ×10^R.
  - NodeCoin ×3^R.
  - Her Rebirth +1 RC.

  NodeCoin çarpanı (×3), NodeCoin büyümesi 1.18 tabanında ≈ 6.64 kata eşittir. Act 2 Node fiyatlarının "efektif kat" kavramı buradan gelir (§6.3).

| R | Kat tavanı | Kapı Boss'u | MonCoin çarpanı | NodeCoin çarpanı | Toplam RC (Rebirth'ten) |
|---|---|---|---|---|---|
| 0 | F100 | F100 | ×1 | ×1 | 0 |
| 1 | F110 | F110 | ×10 | ×3 | 1 |
| 2 | F120 | F120 | ×100 | ×9 | 2 |
| 3 | F130 | F130 | ×1K | ×27 | 3 |
| 4 | F140 | F140 | ×10K | ×81 | 4 |
| 5 | F150 | F150 | ×100K | ×243 | 5 |
| 6 | F160 | F160 | ×1M | ×729 | 6 |
| 7 | F170 | F170 | ×10M | ×2.19K | 7 |
| 8 | F180 | F180 | ×100M | ×6.56K | 8 |
| 9 | F190 | F190 | ×1B | ×19.7K | 9 |
| 10 | F200 | F200 (Crown) | ×10B | ×59K | 10 |

### 7.2. Sıfırlanan ve Korunan

| Sıfırlanır | Korunur |
|---|---|
| Normal Node ağacı (Root hariç; Keep Merge Mastery ile Merge Mastery seviyeleri korunur) | Root (MajiMon Awakening) |
| NodeCoin bakiyesi (0) | Rebirth Coin bakiyesi ve Rebirth ağacı |
| MutateCoin bakiyesi (0; Mutate Abundance II ile 2) | Fusion Koleksiyonu (keşfedilen tarifler, favoriler) |
| Rekor Boss (0; Remembered Path ile `Gate − 50`) | Node Template'leri, harcama ayarları |
| Bu döngüde kesilen Boss listesi (MC ilk kesim hakları yenilenir) | Endless rekoru, Eternal Ascension, Eternal Power |
| Run içi her şey (MonCoin, ordu, kartlar) | İstatistikler, başarımlar, ayarlar |

### 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power)

- **Toplam bedel:** 16 RC Node'u = **25 RC**. 10 Rebirth 10 RC verir; kalanı Endless eşiklerinden gelir (F210 … F350 ilk geçişleri).
- **Zorunlu ilk alım:** 1. Rebirth'te alınabilen tek Node **Elemental Fusion (Root)**dur (1 RC). Fusion masası R1'de açılır; ilk Fusion, oyuncu yeni ordusunu kurup NovajiMon ★ + iki farklı Evolved ★ topladığında üretilir (inceleme s.5).
- **Satın alma koşulu:** bir Node için üstü alınmış olmalıdır. RC yalnızca Rebirth ekranında veya Node ekranının Rebirth sekmesinde harcanır.
- **Remembered Path:** Rebirth sonrası `Gate − 50`'ye kadarki Boss'lar (R1: F50, R5: F90, R10: F140) bu döngüde "kesilmiş" sayılır. Rekor Boss oradan başlar, Boss Pass ve Blitz hemen çalışır; MutateCoin'leri Rebirth anında verilir. Node ağacı sıfırlandığı için ilk run'larda Blitz koruması sık devreye girer (§2.4).
- **Swift Return:** Cruise 2 kat kısalır (en az 3 kat kalır) ve Blitz düşmanları ×1.5 hızlı gelir (§2.4).
- **Simülasyonun RC sırası:** Elemental Fusion → Mutate Abundance I → Remembered Path → Auto-Recruit → Swift Return → Auto-Evolve → Star Resonance → Fusion Overdrive → Twin Evolution → Mythic Awakening → Passive Mastery → Node Overflow → Mutate Abundance II → Keep Merge → Auto-Fusion → Auto-Node.

| Node | id | yol | bedel | üst | etki |
|---|---|---|---|---|---|
| Elemental Fusion (Root) | `rb_elemental_fusion` | Kök | 1 RC | — | Fusion menüsünü, 3'lü Birleşim Masası'nı ve Fusion Koleksiyonu'nu açar. 1. Rebirth'te zorunlu ilk adım. |
| Auto-Recruit Majimon | `rb_auto_recruit` | Otomasyon | 1 RC | Elemental Fusion (Root) | MonCoin oldukça açık Majimon'ları otomatik satın alır (harcama önceliği ayarından). |
| Auto-Evolve | `rb_auto_evolve` | Otomasyon | 1 RC | Auto-Recruit Majimon | Gerekli sayıya ulaşan Majimon'ları otomatik Evolve eder. |
| Swift Return | `rb_swift_return` | Otomasyon | 1 RC | Auto-Recruit Majimon | Blitz 2 kat daha ileri uzanır (Cruise en az 3 kat kalır) ve Blitz düşmanları %50 daha hızlı gelir. |
| Auto-Fusion Favorite | `rb_auto_fusion` | Otomasyon | 2 RC | Auto-Evolve | Favori Fusion tarifleri için stok ve MonCoin hazır olunca otomatik birleştirir. |
| Auto-Node Architect | `rb_auto_node` | Otomasyon | 2 RC | Swift Return | Seçili Node Template'ini run sonunda en ucuzdan başlayarak otomatik satın alır. |
| Mutate Abundance I | `rb_mutate_abundance_1` | Ekonomi | 1 RC | Elemental Fusion (Root) | Her Region Boss ilk kesimde 1 yerine 2 MutateCoin düşürür. |
| Remembered Path | `rb_remembered_path` | Ekonomi | 1 RC | Mutate Abundance I | Rebirth sonrası, yeni kesilen kapının 50 kat altına kadar olan Boss'lar kesilmiş sayılır (Rekor Boss R1: F50, R5: F90, R10: F140); Boss Pass ile geçilir ve MutateCoin'leri hemen verilir. |
| Mutate Abundance II | `rb_mutate_abundance_2` | Ekonomi | 2 RC | Mutate Abundance I | Her Region Boss ilk kesimde 3 MutateCoin düşürür ve her Rebirth başında +2 MutateCoin verir. |
| Node Overflow | `rb_node_overflow` | Ekonomi | 2 RC | Remembered Path | NodeCoin kat büyüme tabanı 1.18 → 1.19 olur (F100'de ~x2.3, F200'de ~x5.3 NodeCoin). |
| Keep Merge Mastery | `rb_keep_merge` | Ekonomi | 2 RC | Mutate Abundance II | Normal ağaçtaki Merge Mastery seviyeleri Rebirth'te sıfırlanmaz. |
| Star Resonance | `rb_star_resonance` | Füzyon & Güç | 1 RC | Elemental Fusion (Root) | Her Evolved/Fusion birimi, ağırlıklı yıldız başına +%25 hasar alır (Fusion ★ = 3 yıldız; toplamsal). |
| Twin Evolution | `rb_twin_evolution` | Füzyon & Güç | 2 RC | Star Resonance | Evolve yapıldığında %25 şansla +1 yerine +2 yıldız kazanılır (ikinci yıldız aynı birim gücünü taşır). |
| Fusion Overdrive | `rb_fusion_overdrive` | Füzyon & Güç | 2 RC | Star Resonance | Fusion'lara aktarılan güç +%30 (Synergy ile birlikte en fazla %155). |
| Passive Mastery | `rb_passive_mastery` | Füzyon & Güç | 2 RC | Fusion Overdrive | Farklı Fusion türlerinin pasif katlama katsayısı 1 yerine 1.5 olur. |
| Mythic Awakening | `rb_mythic_awakening` | Füzyon & Güç | 2 RC | Twin Evolution | Mythic kart ağırlığı x2 olur; Sovereign's Decree ve Cataclysmic Convergence kartları havuza girer. |
| Crown of Eternity | `rb_crown_of_eternity` | Gizli | Relic | — | F200 Boss'undan düşen Aurelia Sovereign Relic ile açılır; Endless Mode (F201–F999) başlar. |
| Eternal Power | `rb_eternal_power` | Gizli | 1 RC / alım | Crown of Eternity | Tüm RC Node'ları alındıktan sonra açılır. Her alımda tüm hasar +%10 ve Max HP +%10 (sınırsız, toplamsal). |

### 7.4. Crown of Eternity ve Eternal Power

- **Crown:** F200 Boss'u (yalnızca R10'da erişilir) kesilince Aurelia Sovereign Relic düşer. Relic ile gizli Node **Crown of Eternity** açılır (RC bedeli yok) ve Endless Mode başlar. Bu run "Crown" sonucu ile biter; Endless ilerlemesi bir sonraki run'da başlar.
- **Eternal Power (tekrarlanabilir):** 16 RC Node'unun tamamı alındıktan sonra her 1 RC = +%10 tüm hasar ve +%10 Max HP.
  - Tek bir kaynaktır; seviyeleri **toplanır**: `dmg_all_pct += 0.10 × n`, `hero_hp_pct += 0.10 × n`.
  - Simülasyonda F999'a kadar ~64 seviye alınır.

## 8. Endless Mode (F201–F999)

### 8.1. Kurallar

- **Bölgeler:** F201'den itibaren 20 bölge baştan döngüsel tekrar eder: `bölge = ((F−1) div 10) mod 20 + 1`. F201–F210 Hearthwood Village, F391–F400 Aurelia Capital, F401 tekrar Hearthwood. Boss kitleri bölgeninkidir; görsel olarak "Eternal" renk paleti uygulanır.
- **Düşman eğrileri:**
  - **HP:** aynı eğriyle devam eder: `HP = 10 × 1.23^(F_d − 1)`.
  - **Hasar:** F200'den sonra kat başına ×1.23 büyür: `DMG = DMG(200) × 1.23^(F_d − 200)`.
  - Her ikisinde de `F_d` = düşman katıdır (§8.2).
- **Coin:** her zaman **gerçek kat** `F` ile hesaplanır (×10^10 Rebirth çarpanı dahil).
- **Milestone:** F250, F300 … F950 ve **F999 Final Boss**.
  - F999, 10. katın katı olmadığı halde 10 dalgadan sonra bir Boss'la biter. Bu Boss Milestone kurallarını kullanır (HP ×10 ×1.3, ödül ×20, %50'de Faz 2) ve kiti Aurelia Capital'dir.
  - F999 Boss'u kesilince final sahnesi oynar, "Sonsuzluk Tamamlandı" başarımı verilir ve profil `eternity_complete = true` olur. Oyuncu Endless'ta oynamaya devam edebilir; yeni kat açılmaz.
- **RC:** F200 üstü her yeni 10'luk Boss eşiğinin **ilk** kesimi +1 RC verir (F210, F220 … F990; toplam 79 RC). Profil `endless_rewarded` (ödenmiş en yüksek Endless Boss katı) tutar:
  - `yeni = max(0, (F − endless_rewarded) div 10)`.
  - Kesilen Boss katı `endless_rewarded`'dan büyükse `yeni` kadar RC verilir ve `endless_rewarded = F` yapılır.
  - Tekrar kesim, yeniden yükleme veya respec aynı eşiği yeniden ödüllendirmez (inceleme s.7).
- **Esneyen tavanlar ("tüm tavanlar esner"):**

| Tavan | Act 1–2 | Endless (F>200) |
|---|---|---|
| Realm Upgrade seviyesi | 20 / 100 / 250 | + 1 × (F − 200) |
| Armor (hasar azaltma) | %80 | %85 |
| Health Regen | Max HP %10/sn | Max HP %12/sn |
| Skill Haste | %55 (Chrono Overdrive ile %65) | %65 |
| Kritik şansı | %100 | %100 (esnemez) |

### 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme)

- **Seviye kazanımı:** her Endless run'ında, run başındaki Endless rekorunun en fazla 10 kat altındaki (veya üstündeki) her Endless Boss kesimi **+1 Ascension yükü** verir. Yükler **run sonunda** profile eklenir: `asc += yük`.
- **Etki:** Endless düşmanları `F_d = max(201, F − 4 × asc)` katının statlarıyla hesaplanır. Coin'ler gerçek kattan gelir.
- **Neden dengeli:**
  - Her seviye düşmanı 4 kat geri çeker, ama yük yalnızca rekorun 10 kat bandında kazanılır.
  - Oyuncu rekoru geçemiyorsa band içindeki Boss'ları keserek yavaşça güçlenir. Geçiyorsa band yukarı kayar.
  - 4 < 10 olduğu için kaçak (runaway) güç oluşmaz.
  - Simülasyon: Crown'dan F999 Final Boss'una **12.7 saat**, 34 run (medyan 18.6 dk), Ascension 113, Eternal Power 64.
- **Neden geometrik NC fiyatlı Ascension yok:** simülasyonda iki durumdan birine düştü. Ya tek run'da 191 → 860 kaçağı ya da tamamen duraklama oldu (bıçak sırtı). Boss-bandı kuralı her iki uçtan da güvenlidir (§18).

### 8.3. Başlangıç Katı ve Sayı Hassasiyeti

- **Başlangıç:** Endless'ta da run F1'den başlar (Momentum Climb, §2.4). Act katları ve geçilmiş Endless katları Blitz ile, çoğu ezici güçle anında geçilir. Boss Pass, Ascension bandındaki (rekorun en fazla 10 kat altı) geçilen Boss'lar için Ascension yükünü de verir. Ölçülen tırmanış medyanı ~6.45 dk'dır.
- **Sayı türü:**
  - Tüm HP, hasar ve coin değerleri 64-bit float'tır; en büyük değer ~1.8 × 10^308.
  - F999'da coin ~10^105, Upgrade fiyatları ~10^101, düşman HP'si ~10^51 (Ascension sonrası). Float aralığı yeterlidir.
  - MC, RC, seviyeler, Ascension, kat ve eşik kimlikleri **int**'tir. "+1" farkları float'ta kaybolmaz (inceleme s.8).
- **Karşılaştırma:** satın alma kontrolü `bakiye >= fiyat × (1 − 1e−9)` ile yapılır. Böylece float yuvarlama yüzünden "yetiyor ama alınamıyor" durumu oluşmaz.

## 9. Roguelite Kart Sistemi (42 Kart)

### 9.1. Ne Zaman Kart Gelir

**Karar (§18, 7 Aralık 2026): kart Boss'tan bağımsızdır ve ekrana kendiliğinden gelmez.**

- **Kart Kilometre Taşı:** run'da her **10 kat** temizlenince 1 kart hakkı birikir (F10, F20, F30 …). Katın Boss'unun kesilmesi, Boss Pass ile geçilmesi ya da katın Blitz'te düşmesi fark etmez. F10'a 0 kartla girilir; F100 Boss'una F1'den gelen oyuncunun 9 kart hakkı vardır (inceleme s.4).
- **Select Card butonu:** biriken haklar HUD'da sağ üstte **Select Card** butonunda sayı rozetiyle bekler (`ui.card.select`, `ui.card.waiting`). Seçim ekranı **yalnızca oyuncu butona basınca** açılır; Blitz'te ekran sürekli kart ekranıyla bölünmez. İlk hak doğduğunda bir kez `ui.hint.card_ready` ipucu gösterilir.
- **Auto-Pick Cards (Node, karar §18):** Chance dalında, Card Luck I'in yanında 1 seviyelik Node. Alınınca Realm Auto şeridinde **Cards** anahtarı çıkar (`ui.auto.cards`; ilk alımda açık gelir). Anahtar açıkken hak doğduğu anda teklif üretilir ve **en yüksek nadirlikteki kart** alınır; eşitlikte en soldaki. Reroll kullanılmaz; Double Card tetiklenirse ikinci kart da aynı kuralla alınır. Seçim ekranı açılmaz, oyun durmaz; Select Card butonunun yerinde 2 sn `ui.card.auto_picked` bildirimi görünür. Anahtar açıldığında bekleyen haklar da hemen bu kuralla seçilir. Anahtar kapalıyken Select Card akışı aynen geçerlidir.
- **Seçim ekranı:** açıkken oyun durur. Bekleyen haklar sırayla gösterilir; her teklifin başlığında kazanıldığı kat yazar (`ui.card.milestone`). **Later** (`ui.card.later`) ekranı kapatır, kalan haklar beklemeye devam eder.
- **Teklifin oluşma anı:** teklif, o hak **ilk kez gösterildiğinde** üretilir ve kayda yazılır (§9.3 adım 7). Böylece uygunluk koşulları oyuncunun o anki ordusuna bakar; ekranı kapatıp açmak aynı teklifi getirir.
- **Run sonu:** seçilmemiş haklar run bitince silinir (kartlar zaten run'a özeldir). Özet ekranı kaç hakkın boşa gittiğini gösterir (`ui.summary.cards_unpicked`).
- **Simülasyon politikası:** sim oyuncusu normal oyunda bekleyen kartı hemen, Blitz'te 3 hak birikince seçer (açma 1 sn + kart başına 3 sn). Kartlar Endless'ta Blitz hızının önemli bir parçasıdır: hiç seçim yapmayan bir oyuncu simülasyonda F440 civarında takılır. Auto-Pick Cards alındıktan sonra sim oyuncusu anahtarı hep açık tutar: haklar anında ve süre harcamadan bu kuralla seçilir (sim bu Node'u en iyi kat ~F60 iken alır).
- **Ömür:** kartlar yalnızca o run boyunca geçerlidir; ölüm, Retreat ve Rebirth'te silinir.
- **Yığın:** aynı kart `max_stack`'e kadar tekrar alınabilir. Yığınlar aynı kaynakta **toplanır** (§3.6).

### 9.2. Nadirlik

| Nadirlik | Kart | Renk | Taban ağırlık (=%) | Card Luck I Δ / sv | Card Luck II Δ / sv | Tam şans (I5+II5) | Tam şans + Mythic Awakening |
|---|---|---|---|---|---|---|---|
| Common | 8 | #B8C0C8 | 45 | -3 | -3 | 15.0% | 14.6% |
| Uncommon | 8 | #5BC46A | 28 | 1 | -1.6 | 25.0% | 24.3% |
| Rare | 8 | #4A90E2 | 15 | 2 | 0.4 | 27.0% | 26.2% |
| Epic | 8 | #A55EEA | 7 | 0 | 2.2 | 18.0% | 17.5% |
| Legendary | 6 | #F5A623 | 4 | 0 | 1.6 | 12.0% | 11.7% |
| Mythic | 4 | #FF4D6D | 1 | 0 | 0.4 | 3.0% | 5.8% |

- **Ağırlık:** `w(r) = taban(r) + CardLuckI_delta(r) × L1 + CardLuckII_delta(r) × L2`. Mythic Awakening varsa `w(mythic) × 2`. Negatif ağırlık 0 sayılır.
- **Seviyeler:** Card Luck I ve II 5'er seviyedir. Tam şansla Common 45 → 15'e iner; Epic, Legendary ve Mythic yükselir.

### 9.3. Teklif Algoritması (Godot: `CardOffer.gd`)

1. **Havuz:** yığını dolmamış ve koşulu sağlanan kartlar. Koşullar teklif anında **sahnedeki** formlara bakar:
   - `class:x` → x sınıfının temel, Evolved veya onu içeren Fusion formu sahnede.
   - `classes:a+b` → ikisi de sahnede.
   - `elements>=3` → en az 3 farklı element sahnede.
   - `mythic_awakening+fusions>=N` → Mythic Awakening alınmış ve sahnede en az N Fusion türü var.
2. **Yuva sayısı:** `n = 3 + Card Choice (+1)`.
3. **Her yuva için:**
   - Havuzda bu teklife henüz girmemiş en az bir kartı olan nadirlikler arasından ağırlıkla bir nadirlik çekilir. Boş nadirliklerin ağırlığı kalanlara oranla dağılır.
   - Sonra o nadirliğin uygun kartlarından biri eşit olasılıkla seçilir.
   - **Aynı teklifte kopya yoktur.** Havuz biterse teklif daha az yuvayla gösterilir; havuz boşsa kart verilmez.
4. **Reroll:** Card Reroll seviyesi kadar her teklifte ücretsiz yenileme hakkı vardır. Tüm teklif aynı algoritmayla yeniden üretilir.
5. **Seçim:** oyuncu 1 kart seçer. Auto-Pick Cards açıksa seçim `CardOffer.auto_pick()` ile yapılır: en yüksek nadirlik, eşitlikte en soldaki yuva (`tools/sim.py::pick_card_auto`).
6. **Double Card:** Double Card açıksa, seçimden sonra %20 şansla aynı teklifin kalan kartlarından (hâlâ uygun olanlar) **ikinci bir kart** seçtirilir.
7. **Rastgelelik:** tüm çekilişler run'a ait `card_rng` (64-bit tohum) ile yapılır. Teklif üretilince teklif ve RNG durumu kayda yazılır. Seçim öncesi oyundan çıkıp girmek aynı teklifi geri getirir; ücretsiz reroll veya çift ödül oluşmaz (§14.3).

### 9.4. Kart Etkisinin Hesaba Girişi

- **Stat kartları:** stat sözlüğündeki (§3.6) türüne göre işlenir. Her kart **ayrı bir kaynaktır**: Sharpened Focus ×3 yığın = tek kaynak +%60.
- **Mekanik kartlar:** etkileri §3.8 durum etkileri ve stat sözlüğündeki tanımla uygulanır.
  - Simülasyon bu kartların bir kısmını yaklaşık bir stat değeriyle (`sim_value`) temsil eder; oyun gerçek mekaniği uygular.
  - Bu sapma prototipte ölçülecek (§15.6).
- **Ekonomi kartları:** Node Magnet, Copper Rush ve Golden Crit doğrudan hasar vermez. Hayatta kalma ve ekonomi etkileri ayrı stat olarak işlenir (inceleme s.4).

### 9.5. Kart Havuzu

| Kart | id | nadirlik | koşul | maks yığın | etki | stat (yığın başı) |
|---|---|---|---|---|---|---|
| Sharpened Focus | `sharpened_focus` | Common | — | 5 | Mouse Attack hasarı +%20 | `mouse_dmg_pct` 0.2 |
| Iron Will | `iron_will` | Common | — | 5 | Ana karakter Max HP +%20 | `hero_hp_pct` 0.2 |
| Stone Skin | `stone_skin` | Common | — | 5 | Ana karakter Armor +4 puan (tavana tabi) | `armor_pts` 0.04 |
| Quick Hands | `quick_hands` | Common | — | 5 | Mouse ve Majimon Attack Speed +%12 | `speed_all_pct` 0.12 |
| Keen Eye | `keen_eye` | Common | — | 5 | Mouse ve Majimon Crit Chance +%6 | `crit_chance_add` 0.06 |
| Brutal Impact | `brutal_impact` | Common | — | 5 | Crit Damage çarpanı +0.30x | `crit_damage_add` 0.3 |
| Wide Sweep | `wide_sweep` | Common | — | 5 | Mouse Attack alanı +%18 | `mouse_area_pct` 0.18 |
| Copper Rush | `copper_rush` | Common | — | 5 | Bu run boyunca MonCoin kazanımı +%25 | `moncoin_pct` 0.25 |
| Commander's Banner | `commanders_banner` | Uncommon | — | 4 | Tüm Majimon hasarı +%25 | `majimon_dmg_pct` 0.25 |
| Vital Surge | `vital_surge` | Uncommon | — | 4 | Max HP +%25 ve Health Regen +%15 | `hero_hp_pct` 0.25, `regen_mult_pct` 0.15 |
| Arcane Tempo | `arcane_tempo` | Uncommon | — | 4 | Majimon skill bekleme süresi -%10 (tavana tabi) | `skill_haste` 0.1 |
| Lethal Precision | `lethal_precision` | Uncommon | — | 4 | Crit Chance +%8 ve Crit Damage +0.40x | `crit_chance_add` 0.08, `crit_damage_add` 0.4 |
| Giant Slayer | `giant_slayer` | Uncommon | — | 4 | Region Boss'lara karşı tüm hasar +%35 | `boss_dmg_pct` 0.35 |
| Shockwave Click | `shockwave_click` | Uncommon | — | 4 | Mouse Attack +%25 ve Mouse alanı +%20 | `mouse_dmg_pct` 0.25, `mouse_area_pct` 0.2 |
| Node Magnet | `node_magnet` | Uncommon | — | 3 | Bu run boyunca NodeCoin kazanımı +%20 | `nodecoin_pct` 0.2 |
| Fortified Line | `fortified_line` | Uncommon | — | 4 | Armor +5 puan ve menzilli düşman hasarına -%10 | `armor_pts` 0.05, `ranged_dmg_taken_pct` -0.1 |
| Chain Strike | `chain_strike` | Rare | — | 3 | Her 5. Mouse vuruşu 3 yakın düşmana sıçrayan, Mouse hasarının %100'ü kadar zincir yıldırım vurur | `chain_strike` 1 |
| Chilling Field | `chilling_field` | Rare | — | 3 | Ana karakterin önündeki 120 px alanda düşmanlar %25 yavaşlar (stack başına +%10 alan) | `chill_field` 0.25 |
| Vampiric Harvest | `vampiric_harvest` | Rare | — | 3 | Öldürülen her 10 düşman ana karaktere %2 Max HP yeniler | `heal_per_10_kills` 0.02 |
| Backline Hunter | `backline_hunter` | Rare | — | 3 | Mouse vuruşları menzilli (arka sıra) düşmanlara +%60 hasar verir | `mouse_vs_ranged_pct` 0.6 |
| Executioner's Mark | `executioners_mark` | Rare | — | 3 | Canı %30 altındaki düşmanlara tüm kaynaklardan +%50 hasar | `dmg_vs_low_hp_pct` 0.5 |
| Skill Echo | `skill_echo` | Rare | — | 2 | Majimon skilleri %20 şansla hemen ardından %50 güçte tekrar tetiklenir | `skill_echo` 0.2 |
| Golden Crit | `golden_crit` | Rare | — | 3 | Kritik vuruşla öldürülen düşman +%15 MonCoin düşürür | `crit_coin_bonus` 0.15 |
| Kinetic Burst | `kinetic_burst` | Rare | NajiMon sahnede | 3 | NajiMon/NovajiMon kritik vurunca çevreye %50 hasarlı küçük geri itme dalgası yayar | `naji_crit_shockwave` 0.5 |
| Wildfire Spread | `wildfire_spread` | Epic | FajiMon sahnede | 2 | Burn hasarı +%45; yanan düşman ölünce alev 2 yakın düşmana sıçrar | `class_dmg_pct:fire` 0.45, `burn_spread` 2 |
| Riptide Surge | `riptide_surge` | Epic | WajiMon sahnede | 2 | Soak yavaşlatması +%20; yavaşlayan düşmanlar +%25 fazla hasar alır | `soak_bonus` 0.2, `dmg_vs_slowed_pct` 0.25 |
| Tremor Echo | `tremor_echo` | Epic | EajiMon sahnede | 2 | Poison yükleri 2x hızlı birikir; Stun bitince etrafa zehir dalgası yayılır | `poison_rate_mult` 2, `stun_poison_wave` 1 |
| Tailwind Barrage | `tailwind_barrage` | Epic | AajiMon sahnede | 2 | Delici atışlar her delinen düşmanda +%10 hasar kazanır; Pull çapı +%25 | `pierce_ramp` 0.1, `pull_radius_pct` 0.25 |
| Blinding Radiance | `blinding_radiance` | Epic | LajiMon sahnede | 2 | Mark hasar çarpanı +%25; işaretli düşmanlara Crit Chance +%15 | `mark_bonus` 0.25, `crit_vs_marked` 0.15 |
| Abyssal Fracture | `abyssal_fracture` | Epic | VajiMon sahnede | 2 | Armor Shred 2x hızlı işler; zırhı 0'lanan düşmanlar +%35 gerçek hasar alır | `shred_rate_mult` 2, `true_dmg_at_zero_resist` 0.35 |
| Nature's Ward | `natures_ward` | Epic | LiajiMon sahnede | 2 | Root süresi +%40; sabitlenen düşmanlara tüm Majimon'lar +%30 vurur | `root_duration_pct` 0.4, `dmg_vs_rooted_pct` 0.3 |
| Soul Siphon | `soul_siphon` | Epic | DajiMon sahnede | 2 | İnfaz eşiği +%5; her infaz 3 sn boyunca tüm hasarı +%20 artırır | `execute_threshold_add` 0.05, `execute_frenzy` 0.2 |
| Eternal Fire | `eternal_fire` | Legendary | FajiMon + AajiMon | 1 | Fire ve Air vuruşları delip geçen, sönmeyen mavi aleve dönüşür (Burn sınırsız Pierce kazanır) | `eternal_fire` 1 |
| Permafrost Mire | `permafrost_mire` | Legendary | WajiMon + EajiMon | 1 | Soak + Poison altındaki düşmanlar 2 sn donar ve %100 fazla zehir hasarı alır | `permafrost` 1 |
| Solar Eclipse | `solar_eclipse` | Legendary | LajiMon + VajiMon | 1 | Mark + Armor Shred birleşince kara delik patlamaları garantili kritik vurur | `solar_eclipse` 1 |
| Circle of Rebirth | `circle_of_rebirth` | Legendary | LiajiMon + DajiMon | 1 | Her infaz ana karaktere %3 HP yeniler; fazla iyileşme +%40 hasara dönüşür | `execute_heal` 0.03, `overheal_to_dmg` 0.4 |
| Magma Tempest | `magma_tempest` | Legendary | FajiMon + EajiMon | 1 | Burn + Stun altındaki her düşman saniyede Max HP'sinin %3'ü kadar lav patlaması tetikler (Boss'ta %0.5) | `magma_tempest` 0.03 |
| Astral Storm | `astral_storm` | Legendary | WajiMon + AajiMon | 1 | Pull hortumları içindeki tüm düşmanlara buz sarkıtları yağar (+%80 alan hasarı) | `astral_storm` 0.8 |
| Prismatic Resonance | `prismatic_resonance` | Mythic | ≥3 element sahnede | 1 | Tüm Majimon ve Fusion hasarı x2.0; aktif pasiflerin tümü +%50 güçlenir | `majimon_dmg_pct` 1, `passive_power_pct` 0.5 |
| Chrono Overdrive | `chrono_overdrive` | Mythic | — | 1 | Mouse ve Majimon Attack Speed x1.5; Skill Haste tavanı %55 → %65 | `speed_all_pct` 0.5, `skill_haste_cap_chrono` 1 |
| Sovereign's Decree | `sovereigns_decree` | Mythic | Mythic Awakening + ≥1 Fusion | 1 | Sahnedeki her ağırlıklı yıldız (Evolved ★ = 1, Fusion ★ = 3) tüm orduya +%35 hasar verir (toplamsal) | `decree_per_star` 0.35 |
| Cataclysmic Convergence | `cataclysmic_convergence` | Mythic | Mythic Awakening + ≥2 Fusion | 1 | Her 10. Majimon skilli ekran çapında elementel nova patlatarak tüm efektleri uygular (o skillin 5 katı hasar) | `convergence_nova` 10 |

## 10. Dünya, 20 Bölge ve Bestiary

### 10.1. Element Avantaj Döngüsü

8 elementin ve NajiMon'un tamamı her bölgede anlamlı olsun diye iki temiz döngü uygulanır. Bölge avantajı tek bir sınıfla tüm oyunu geçmeyecek kadar dengeli, ancak element etkileşimini hissettirecek düzeyde ufak bir hasar/verim bonusu sağlar:

- **Doğa Döngüsü:** Fire > Earth (Grass) > Air > Water > Fire
- **Zıt Çiftler:** Life ↔ Death ve Light ↔ Void (birbirlerinin bölgelerinde avantajlı)
- **Nötr Bölgeler (Köy / Şehir / Başkent):** NajiMon ve NovajiMon ufak bonus alır.

**Sayısal kural:** avantajlı element ailesi o bölgede **+%20** hasar alır. Aile şunları kapsar: temel form, Evolved form ve o elementi içeren Fusion'lar. Bonus sınıf çarpanına (`CM`) eklenir. Fusion'da iki element de avantajlı olsa bile **bir kez** uygulanır (§4.5). Nötr bölgelerde avantaj NajiMon/NovajiMon'a gider.

### 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`)

| # | Katlar | Bölge | Tema (oyunda, EN) | Avantajlı | Region Boss | Boss kiti |
|---|---|---|---|---|---|---|
| 1 | F1–F10 | Hearthwood Village | Village (Neutral) | NajiMon | Bramblefang Alpha | heavy_strike, projectile_volley |
| 2 | F11–F20 | Brambledeep Wilds | Earth / Grass | FajiMon | Ironbark Colossus | heavy_strike, armor_stance |
| 3 | F21–F30 | Tidebreak Coast | Water | AajiMon | Tidebreaker Kraken | multi_strike, projectile_volley |
| 4 | F31–F40 | Windspire Ridge | Air | EajiMon | Tempest Roc | heavy_strike, projectile_volley |
| 5 | F41–F50 | Cinderfall Caldera | Fire | WajiMon | Vulcan Wyrm | breath_cone, projectile_volley, milestone_phase |
| 6 | F51–F60 | Elderbloom Canopy | Life | DajiMon | Verdant Stag | heavy_strike, regen |
| 7 | F61–F70 | Ashen Hollow | Death | LiajiMon | Dread Revenant | heavy_strike, projectile_volley |
| 8 | F71–F80 | Sunspire Sanctum | Light | VajiMon | Solar Griffin | armor_stance, wave_blast |
| 9 | F81–F90 | Nullveil Expanse | Void | LajiMon | Astral Leviathan | heavy_strike, laser_rain |
| 10 | F91–F100 | Shattered Hearthwood | Ruined Village (Neutral) | NajiMon | Ruinbringer Beast | heavy_strike, projectile_volley, milestone_phase |
| 11 | F101–F110 | Ironwall Bastion | Border Fortress (Neutral) | NajiMon | Wallbreaker Direbear | multi_strike, projectile_volley |
| 12 | F111–F120 | Stonebloom Keep | Earth / Grass | FajiMon | Bastion Treant | heavy_strike, armor_stance |
| 13 | F121–F130 | Port Maris | Water | AajiMon | Dread Megalodon | heavy_strike, projectile_volley |
| 14 | F131–F140 | Cloudcrest Spire | Air | EajiMon | Skyrend Chimera | multi_strike, projectile_volley |
| 15 | F141–F150 | Pyreforge Foundry | Fire | WajiMon | Molten Behemoth | heavy_strike, laser_rain, milestone_phase |
| 16 | F151–F160 | Sylvanhold Haven | Life | DajiMon | Bramble Sovereign | heavy_strike, regen |
| 17 | F161–F170 | Gloomspire Ward | Death | LiajiMon | Gloomfang Lord | wave_blast, projectile_volley |
| 18 | F171–F180 | Dawncrest Basilica | Light | VajiMon | Radiant Seraphim | armor_stance, projectile_volley |
| 19 | F181–F190 | Riftwatch Outpost | Void | LajiMon | Riftborn Devourer | heavy_strike, laser_rain |
| 20 | F191–F200 | Aurelia Capital | Capital (Neutral) | NajiMon | Grand Chancellor & Royal Beasts | summon_adds, projectile_volley, milestone_phase |

Boss kitleri §3.4'teki yetenek şablonlarından oluşur. Endless'ta bölgeler bu tablodan döngüsel tekrar eder (§8.1).

### 10.3. Harita Yapısı

**Act 1 ve Act 2 Bölge Eşleşmesi**

| # | Act 1 — Vahşi Bölgeler (1–100) | Act 2 — Kuşatma Altındaki Yerleşimler (101–200) | Element / Tema |
|---|---|---|---|
| 1 | Hearthwood Village | Ironwall Bastion | Köy / Sınır Kalesi (Nötr) |
| 2 | Brambledeep Wilds | Stonebloom Keep | Earth / Grass |
| 3 | Tidebreak Coast | Port Maris | Water |
| 4 | Windspire Ridge | Cloudcrest Spire | Air |
| 5 | Cinderfall Caldera | Pyreforge Foundry | Fire |
| 6 | Elderbloom Canopy | Sylvanhold Haven | Life |
| 7 | Ashen Hollow | Gloomspire Ward | Death |
| 8 | Sunspire Sanctum | Dawncrest Basilica | Light |
| 9 | Nullveil Expanse | Riftwatch Outpost | Void |
| 10 | Shattered Hearthwood | Aurelia Capital | Yıkılmış Köy / Başkent (Nötr) |

**Act 1 — Vahşi Bölgeler (Floor 1–100)**

Doğa ortamları; Monster'ların kendi yaşam alanları olduğu için 91–100 (Shattered Hearthwood) hariç yıkım/saldırı görüntüsü yoktur.

| Floor | Bölge Adı (Region) | Harita Yapısı (2D Pixel Top-Down) | Avantajlı Element |
|---|---|---|---|
| 1–10 | Hearthwood Village | Toprak köy yolu, çitler, ev çatıları, sıcak yeşil tonlar | NajiMon |
| 11–20 | Brambledeep Wilds | Sık çimenlik, yosunlu kayalar, taş patika, sarmaşıklar | FajiMon (Fire) |
| 21–30 | Tidebreak Coast | Sığ turkuaz sular, kum adacıkları, köpüklü dalga kenarları | AajiMon (Air) |
| 31–40 | Windspire Ridge | Yüksek uçurum kayalıkları, akan bulut gölgeleri, rüzgar çizgileri | EajiMon (Earth) |
| 41–50 | Cinderfall Caldera | Çatlak bazalt zemin, parlayan lav yarıkları, uçuşan közler | WajiMon (Water) |
| 51–60 | Elderbloom Canopy | Dev ağaç kökleri, parlayan sporlar, zümrüt yaprak zemini | DajiMon (Death) |
| 61–70 | Ashen Hollow | Sisli gri toprak, eski mezar taşları, soluk mor meşaleler | LiajiMon (Life) |
| 71–80 | Sunspire Sanctum | Beyaz mermer döşeme, altın sütunlar, yumuşak ışık hüzmeleri | VajiMon (Void) |
| 81–90 | Nullveil Expanse | Yıldızlı koyu uzay zemini, süzülen kırık taşlar, mor yarıklar | LajiMon (Light) |
| 91–100 | Shattered Hearthwood | İlk bölgenin yanmış, yıkılmış, dumanlı ve kararmış hali | NajiMon |

**Act 2 — Kuşatma Altındaki Şehirler (Floor 101–200)**

Şehirler tamamen yıkık değildir; barikatlar, yanan fenerler ve surlarla saldırı altında oldukları hissedilir. 191–200 (Aurelia Capital) ise tam tersi kusursuz ve barışçıl görünür.

| Floor | Bölge Adı (Region) | Harita Yapısı (2D Pixel Top-Down) | Avantajlı Element |
|---|---|---|---|
| 101–110 | Ironwall Bastion | Taş şehir caddesi, ahşap barikatlar, şehir kapısı surları | NajiMon |
| 111–120 | Stonebloom Keep | Sarmaşıkla kaplı kale sokakları, kırık taş kemerler | FajiMon (Fire) |
| 121–130 | Port Maris | Tahta iskeleler, su kanalları, liman fenerleri ve sandıklar | AajiMon (Air) |
| 131–140 | Cloudcrest Spire | Gökyüzü köprüleri, rüzgar değirmenleri, beyaz taş teraslar | EajiMon (Earth) |
| 141–150 | Pyreforge Foundry | Demirci ocakları, metal ızgara zemin, kızıl fırın parıltısı | WajiMon (Water) |
| 151–160 | Sylvanhold Haven | Ağaç gövdelerine kurulu ahşap şehir, asma köprüler | DajiMon (Death) |
| 161–170 | Gloomspire Ward | Gotik siyah taş sokaklar, yeşil-mor sokak lambaları, sis | LiajiMon (Life) |
| 171–180 | Dawncrest Basilica | Altın kubbeli caddeler, vitray ışık yansımaları, geniş avlu | VajiMon (Void) |
| 181–190 | Riftwatch Outpost | Boyut çatlakları açılmış taş kale, mor kristal direkler | LajiMon (Light) |
| 191–200 | Aurelia Capital | Kusursuz mermer bulvarlar, bayraklar, barışçıl metropol (yıkım yok) | NajiMon |

### 10.4. Act 1 Yaratık Kataloğu (50 Monster)

Her bölgede **Ön Sıra, Tank, Arka Sıra, Sürü ve Boss** olmak üzere 5 farklı düşman rolü bulunur:

**1. Hearthwood Village (Floor 1–10)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Tusker Cub | Kısa dişli, kahverengi tüylü küçük yaban domuzu | Standart hızda yaklaşır, yakın mesafeden tos vurur |
| Tank | Mossback Brute | Sırtı kalın ağaç kabuğuyla kaplı iri orman ayısı | Yavaş ilerler, yüksek HP ve zırhla ön sırayı kapatır |
| Arka Sıra | Pebble Gremlin | Yaprak başlıklı, elinde taş sapanlı küçük yaratık | Uzak mesafede durup düzenli aralıklarla taş fırlatır |
| Sürü | Timber Wolf | Zayıf, hızlı koşan gri orman kurdu | Kalabalık sürü halinde hızla yaklaşır, seri ısırık atar |
| Boss | Bramblefang Alpha | Boynuzları sarmaşıklı dev kurt-ayı melezi | Ağır pençe darbesi + periyodik diken mermisi atar |

**2. Brambledeep Wilds (Floor 11–20)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Thorn Lasher | Dikenli çalı gövdeli, uzun sarmaşık kollu yaratık | Yakın-orta mesafeden kamçı gibi sarmaşık savurur |
| Tank | Granite Tortoise | Sırtında yosunlu dev kaya taşıyan kaplumbağa | Çok yüksek zırhlı ve yavaş; zırh kırmadan zor erir |
| Arka Sıra | Spore Pod | Mor benekli, açık ağızlı yürüyen etçil bitki | Arka sıradan ağır zehirli spor topu tükürür |
| Sürü | Briar Viper | İnce, hızlı kıvrılan yeşil dikenli yılan | Alçak ve hızlı sürü; yüksek saldırı hızıyla ısırır |
| Boss | Ironbark Colossus | Kaya ve kadim ağaç köklerinden oluşan dev yaratık | Ağır zemin darbesi + yüksek zırhlı savunma duruşu |

**3. Tidebreak Coast (Floor 21–30)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Reef Ripper | Turkuaz kabuklu, tek kıskacı dev sahil yengeci | Orta hızda gelir, yakın mesafeden çift kıskaç vurur |
| Tank | Coral Hulk | Omuzları pembe mercan kaplı iri deniz yaratığı | Yüksek HP ve zırh, ağır su yumruğu savurur |
| Arka Sıra | Brine Spitter | Yüzgeçli, yanakları şişen mavi amfibi yaratık | Arka sıradan uzun menzilli basınçlı su oku atar |
| Sürü | Skim Fin | Kanatlı uçan balık görünümlü hızlı deniz sürücüsü | Çok hızlı süzülür, sürü halinde seri küçük vuruşlar |
| Boss | Tidebreaker Kraken | Altın deniz kabuğu taçlı dev mavi ahtapot | Çoklu dokunaç darbesi + arka sıradan su küresi yağdırır |

**4. Windspire Ridge (Floor 31–40)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Talon Harpy | Beyaz-gri fırtına tüylü, keskin pençeli kuş yaratık | Hızlı süzülüp yakın mesafeden seri pençe atar |
| Tank | Cumulus Ram | Yoğun fırtına bulutu yeleli, boynuzlu dev koç | Ağır ve dayanıklı ilerler, rüzgarlı boynuz darbesi |
| Arka Sıra | Gale Hawk | Kanatlarından rüzgar izi çıkan yırtıcı şahin | Çok uzak mesafeden hızlı ve keskin hava bıçağı atar |
| Sürü | Zephyr Wisp | Küçük dönen hortum çekirdeği, parlayan gözler | Oyunun en hızlı sürülerinden; seri hafif hasar vurur |
| Boss | Tempest Roc | Yıldırım kanatlı dev dağ kartalı | Ağır kanat şoku + üçlü fırtına mermisi fırlatır |

**5. Cinderfall Caldera (Floor 41–50)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Magma Jackal | Çatlak siyah derili, ağzı kor damlayan çakal | Hızlı koşar, yüksek hasarlı alev ısırığı atar |
| Tank | Basalt Shell | İçinden lav sızan siyah volkanik zırhlı dev | Yüksek HP + orta zırh, ağır lav yumruğu vurur |
| Arka Sıra | Cinder Salamander | Sırtı alevli, uzun kuyruklu kızıl semender | Arka sıradan yüksek hasarlı kor topu tükürür |
| Sürü | Ember Beetle | Zıplayan parlak turuncu küçük lav böceği | Düşük HP ama çok yüksek hasarlı hızlı sürü |
| Boss | Vulcan Wyrm | Kanatsız, kızıl pullu dev lav ejderhası | Yakın alev nefesi + gökten düşen kor atışları |

**6. Elderbloom Canopy (Floor 51–60)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Sap Mantis | Zümrüt yaprak kanatlı, keskin kollu dev peygamberdevesi | Orta hızda gelir, hızlı çift tırpan vuruşu yapar |
| Tank | Heartwood Bull | Gövdesi kalın köklerden örülü devasa orman boğası | Çok yüksek HP havuzu, ön sırayı uzun süre tutar |
| Arka Sıra | Nectar Moth | Parlayan çiçek desenli dev orman güvesi | Arka sıradan polen ışını fırlatır |
| Sürü | Canopy Hopper | Yeşil parlayan hızlı orman çekirgesi | Sıçrayarak hızla yaklaşır, seri hafif vuruşlar |
| Boss | Verdant Stag | Çiçek açmış dev boynuzlu kadim orman geyiği | Ağır boynuz darbesi + düşük oranlı kendi can yenilemesi |

**7. Ashen Hollow (Floor 61–70)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Marrow Ripper | Kambur, uzun kemik pençeli solgun mezar yaratığı | Yakın mesafeden yüksek hasarlı ağır pençe savurur |
| Tank | Ossuary Hulk | Kırık kemik zırhıyla kaplı dev yürüyen kütle | Yüksek HP ve zırh, yavaş ama çok sert vurur |
| Arka Sıra | Wail Specter | Mor sisli, çığlık atan havada süzülen hayalet | Arka sıradan yüksek hasarlı ruh küresi fırlatır |
| Sürü | Dusk Bat | Kızıl gözlü, kemik kanatlı dev yarasa | Kalabalık sürü halinde hızla dalış saldırısı yapar |
| Boss | Dread Revenant | Kırık taçlı, mor alevli dev kadim ruh lordu | Ağır karanlık darbe + art arda ruh mermileri atar |

**8. Sunspire Sanctum (Floor 71–80)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Sunmane Lion | Altın yeleli, beyaz mermer derili ışık aslanı | Düzenli hızda ilerler, güçlü ışık pençesi vurur |
| Tank | Alabaster Rhino | Beyaz taş gövdeli, altın boynuzlu dev gergedan | Aşırı yüksek zırhlı ön duvar; Armor Shred gerektirir |
| Arka Sıra | Prism Owl | Kristal tüylü, parlayan gözlü ışık baykuşu | Arka sıradan delici altın ışık ışını atar |
| Sürü | Halo Firefly | Altın halka izi bırakan hızlı ışık böceği | Çok hızlı yaklaşır, yüksek tekil hasarlı seri vuruş |
| Boss | Solar Griffin | Altın kanatlı dev ışık grifonu | Yüksek zırh + geniş ışık dalgası ve pençe kombini |

**9. Nullveil Expanse (Floor 81–90)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Rift Panther | Yıldızlı siyah-mor kürkü olan gölge panteri | Çok çevik ilerler, yüksek hasarlı gölge pençesi vurur |
| Tank | Nebula Crab | Kabuğu mor boyut kristallerinden oluşan dev kütle | Yüksek HP + yüksek zırh, ağır enerji kıskacı |
| Arka Sıra | Star Beholder | Çok gözlü, havada süzülen mor boşluk küresi | En arka sıradan aynı anda üçlü mor lazer atar |
| Sürü | Void Leech | Kıvrılan, mor parıltılı küçük uzay solucanı | Çok hızlı ve yoğun sürü halinde seri vuruşlar |
| Boss | Astral Leviathan | Gövdesi yıldızlı dev yüzen boşluk canavarı | Ağır karanlık darbe + arka sıradan yoğun lazer yağmuru |

**10. Shattered Hearthwood (Floor 91–100)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Blight Ravager | Mor damarlı, yanmış kürkü olan mutasyonlu ayı | Hızlı hücum eder, yüksek hasarlı ağır pençe vurur |
| Tank | Ash Juggernaut | Kül ve kara taşla kaplı dev bozulmuş orman devi | Çok yüksek HP + yüksek zırh, ağır zemin darbesi |
| Arka Sıra | Hex Crow | Kara alev saçan, kızıl gözlü dev kuzgun | Arka sıradan seri kara ateş mermisi yağdırır |
| Sürü | Cinder Wolf | Mor-kızıl alevli hızlı mutasyonlu kurt sürüsü | İlk köy kurtlarının çok daha hızlı ve ölümcül hali |
| Boss | Ruinbringer Beast | Dev boynuzlu, kara alev yeleli Act 1 yıkım canavarı | Act 1 finali; ağır yakın darbe + geniş alev mermileri |

### 10.5. Act 2 Yaratık Kataloğu (50 Monster)

101–190 arası tüm düşmanlar yerleşimleri istila eden, zırhlanmış/irileşmiş **Kuşatma Monster**'larıdır. 191–200'de ise Başkent liderinin emrindeki **Kraliyet Monster**'ları yer alır:

**11. Ironwall Bastion (Floor 101–110)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Ironjaw Hound | Kırık demir zincirli, iri çeneli kuşatma kurdu | Hızlı yaklaşır, güçlü zırh delen ısırık atar |
| Tank | Siege Tusker | Başında kırık kale kapısı plakası taşıyan dev domuz | Çok yüksek HP ve zırh, ağır koçbaşı tos darbesi |
| Arka Sıra | Sling Kobold | Hurda zırhlı, ağır taş fırlatan istilacı yaratık | Arka sıradan yüksek hasarlı ağır kaya atar |
| Sürü | Barricade Rat | Kalkan parçaları kemiren iri siyah sürü faresi | Kalabalık sürü halinde hızla ön sıraya sızar |
| Boss | Wallbreaker Direbear | Zincir ve demir plakalı dev kuşatma ayısı | Ağır çift pençe darbesi + fırlatılan taş molozları |

**12. Stonebloom Keep (Floor 111–120)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Crag Creeper | Kale taşı ve dikenli sarmaşıkla kaplı dört ayaklı canavar | Orta mesafeden sert taş-diken kırbacı savurur |
| Tank | Keep Tortoise | Sırtında yıkılmış kale burcu taşıyan dev kaplumbağa | Aşırı yüksek zırh; ön sırayı tamamen kilitler |
| Arka Sıra | Bramble Spitter | Kale sarmaşıklarına bürünmüş iri zehir bitkisi | En arka sıradan yoğun zehirli diken atar |
| Sürü | Cobble Scarab | Kale taşı renginde zırhlı dev böcek sürüsü | Hızlı ve zırhlı sürü; alan hasarına karşı dayanıklı |
| Boss | Bastion Treant | Kale duvarlarını yaran devasa taş-kök canavarı | Ağır kaya darbesi + çok yüksek zırhlı duvar |

**13. Port Maris (Floor 121–130)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Hull Ripper | Batık gemi tahtası zırhlı dev liman yengeci | Hızlı yaklaşır, yüksek hasarlı seri kıskaç vurur |
| Tank | Anchor Troll | Sırtında paslı gemi çapası taşıyan iri deniz canavarı | Yavaş ve yüksek HP'li, ağır çapa çarpması |
| Arka Sıra | Barnacle Eel | Kırık fener ışıklı, uzun mor deniz yılanı | Arka sıradan yüksek hasarlı basınçlı su jeti atar |
| Sürü | Pier Piranha | Liman tahtalarında sıçrayan dev dişli balık sürüsü | Geniş yatay sürü halinde çok hızlı saldırır |
| Boss | Dread Megalodon | Gemi enkazıyla zırhlanmış dev liman canavarı | Ağır kuyruk darbesi + arka sıradan su topu atışı |

**14. Cloudcrest Spire (Floor 131–140)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Storm Wyvern | Şimşek desenli küçük kanatlı gökyüzü ejderi | Çok hızlı süzülür, yüksek hasarlı pençe vurur |
| Tank | Nimbus Ox | Fırtına bulutu ve kırık taş sütunlu dev öküz | Yüksek HP + orta hız, ağır rüzgar çarpması |
| Arka Sıra | Thunder Shrike | Elektrik yüklü mavi-beyaz dev yırtıcı kuş | En arka sıradan hızlı yıldırım oku fırlatır |
| Sürü | Squall Mote | Kule fırtınasından doğan keskin rüzgar ruhu | Çok yüksek hareket hızı, yoğun sürü baskısı |
| Boss | Skyrend Chimera | Fırtına kanatlı, üç başlı dev gökyüzü canavarı | Seri pençe saldırısı + üçlü yıldırım atışı |

**15. Pyreforge Foundry (Floor 141–150)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Slag Hound | Eriyen demir damlatan, kızıl gözlü büyük tazı | Çok yüksek hasarlı hızlı alev ısırığı atar |
| Tank | Crucible Brute | Göğsünde eriyen maden kazanı taşıyan dev ateş yaratığı | Yüksek zırh ve yüksek ateş hasarlı ağır yumruk |
| Arka Sıra | Furnace Drake | Küçük kanatsız, ağzı kor püskürten ateş kertenkelesi | Arka sıradan sürekli erimiş metal küresi atar |
| Sürü | Spark Mite | Ocak kıvılcımından oluşan hızlı ateş böceği | Düşük HP ama çok yüksek hasarlı kalabalık sürü |
| Boss | Molten Behemoth | Kızgın demir zincirli dev volkanik canavar | Çok yüksek tekil darbe + yoğun kor yağmuru |

**16. Sylvanhold Haven (Floor 151–160)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Blight Mantis | Zehirli mor-yeşil yapraklı dev istilacı böcek | Hızlı yaklaşır, ağır çift tırpan vuruşu yapar |
| Tank | Overgrown Mammoth | Gövdesi dev kök ve ağaç ev kalıntılı mamut | Devasa HP havuzu, çok yavaş ve ağır ezme |
| Arka Sıra | Rot Blossom | Devasa uçan etçil çiçek, zehirli nektar kesesi | Arka sıradan ağır asitli polen atar |
| Sürü | Thorn Hornet | Zümrüt iğneli dev orman eşek arısı | Sürü halinde çok hızlı uçar, seri iğne atar |
| Boss | Bramble Sovereign | Taç şeklinde kök boynuzlu dev orman canavarı | Ağır kök darbesi + düşük oranlı can yenilemesi |

**17. Gloomspire Ward (Floor 161–170)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Crypt Stalker | Siyah sisli, uzun tırpan pençeli gölge canavarı | Hızlı yaklaşır, yüksek hasarlı ağır pençe vurur |
| Tank | Gargoyle Fiend | Gotik taş kanatlı, yeşil alevli dev iblis | Yüksek zırh + yüksek HP, ağır taş darbesi |
| Arka Sıra | Lantern Wraith | Kırık sokak feneri sürükleyen mor hayalet | Arka sıradan yüksek hasarlı lanet küresi atar |
| Sürü | Shade Jackal | Siyah duman izi bırakan hızlı gölge çakalı | Kalabalık ve hızlı sürü, yüksek saldırı hızı |
| Boss | Gloomfang Lord | Dev yarasa kanatlı, mor alevli karanlık canavar | Geniş gölge darbesi + arka sıradan ruh salvosu |

**18. Dawncrest Basilica (Floor 171–180)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Glare Panther | Kırık vitray parçaları saplı altın ışık panteri | Hızlı ilerler, yüksek hasarlı ışık pençesi vurur |
| Tank | Basilica Golem | Altın işlemeli mermer kalıntılardan oluşmuş canavar | Aşırı yüksek zırhlı ön duvar; Armor Shred şart |
| Arka Sıra | Sunbeam Moth | Vitray desenli dev parlak ışık güvesi | Arka sıradan yüksek hasarlı ışık ışını atar |
| Sürü | Prism Wasp | Kristal kanatlı hızlı altın yaban arısı | Çok hızlı sürü, seri delici ışık iğnesi |
| Boss | Radiant Seraphim | Altı kanatlı, kontrolsüz ışık saçan dev gök canavarı | Yüksek zırh + art arda geniş ışık mermileri |

**19. Riftwatch Outpost (Floor 181–190)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Warp Prowler | Boyut çatlakları parlayan altı ayaklı mor canavar | Çok hızlı yaklaşır, ağır boyut pençesi vurur |
| Tank | Void Monolith | Mor boyut kristalleriyle zırhlanmış dev yaratık | Çok yüksek HP + direnç, ağır enerji darbesi |
| Arka Sıra | Singularity Eye | Kırık kristal halkalı dev uçan boşluk gözü | En arka sıradan yüksek hasarlı çoklu lazer atar |
| Sürü | Rift Swarm | Mor parlayan küçük boyut akrebi sürüsü | Çok hızlı ve kalabalık sürü baskısı |
| Boss | Riftborn Devourer | Sırtında açık boyut yarığı taşıyan dev canavar | Ağır yakın darbe + yoğun arka sıra lazer yağmuru |

**20. Aurelia Capital (Floor 191–200)**

| Rol | Monster Adı | Görsel Tasarım (2D Pixel) | Vuruş Tarzı & Mekanik |
|---|---|---|---|
| Ön Sıra | Royal Mane | Altın-lacivert kraliyet zırhlı evcil savaş aslanı | Yüksek hız + yüksek hasarlı seri pençe saldırısı |
| Tank | Crowned Mammoth | Altın zırh plakalı beyaz kraliyet mamutu | Oyunun en yüksek HP ve zırhlı normal Monster'ı |
| Arka Sıra | Imperial Phoenix | Lacivert-altın tüylü, liderin emrindeki ateş kuşu | En arka sıradan çoklu yüksek hasarlı enerji atar |
| Sürü | Aurelian Hound | Altın tasmalı, hızlı kraliyet av kurdu sürüsü | Çok hızlı ve yüksek hasarlı elit sürü baskısı |
| Boss | Grand Chancellor & Royal Beasts | Başkent lideri + iki yanında dev altın zırhlı Monster | Act 2 finali; liderden uzak büyü + canavarlardan ağır darbe |

> Bestiary'deki "vuruş tarzı" metinleri görsel ve animasyon yönlendirmesidir. Sayısal davranışı rol tablosu (§3.2) ve Boss kiti (§10.2) belirler. Örneğin "oyunun en yüksek HP'li normal Monster'ı" ifadesi, Tank rolünün ×3 HP'sinin görsel karşılığıdır; ayrı bir çarpan değildir.

## 11. Hikaye, Anlatım ve Karakterler

### 11.1. Dünya ve Ana Çatışma

**Realm**, doğa elementlerinin dengede tuttuğu kadim bir kıtadır. Bu denge bozulduğunda vahşi doğadaki yaratıklar (**Monster**) kontrolden çıkarak köyleri ve sınır kalelerini tehdit etmeye başlar. Oyunun açılışında, kıtanın görkemli başkenti **Aurelia Capital**'den ana karakterin köyü Hearthwood Village'a karanlık bir bildiri ulaşır:

"Canavarlar artık kontrol edilemiyor. Başkent, dış yerleşimleri koruyacak güce sahip değil. Herkes kendi kaderinin sorumluluğunu üstlenmek zorunda."

Ailesini ve köyünü korumaya kararlı olan ana karakter, en sadık dostu **LunaMon** ile birlikte güçlenmek ve canavar tehdidini kaynağında durdurmak üzere yolculuğa çıkar.

### 11.2. Ana Karakter ve Yoldaş: LunaMon

- **Ana Karakter:** Adı oyuncu tarafından belirlenir. Savaş alanında ön safta duran, tüm hasarı üstlenen ve Majimon ordusuna komuta eden liderdir.
- **LunaMon:** NajiMon türüne benzeyen ancak kendine özgü renk paletine sahip özel bir yoldaştır. Doğrudan savaş gücü yoktur; oyun boyunca ana karakterin hemen yanında ilerler ve her bölge geçişindeki hikaye panellerinde maceranın duygusal odağını taşır.

### 11.3. İki Perdelik Hikaye Akışı ve Sürprizler

**Act 1 — Vahşi Bölgeler ve Köyün Düşüşü (Floor 1–100)**

- **Gizli Yapı Kuralı:** Act 1 boyunca oyuncu oyunun 100. Floor'da biteceğini düşünmelidir. **Rebirth**, **Act 2** ve **Fusion** sistemlerine dair hiçbir hikaye ipucu verilmez.
- **Dergi Sayfası Ara Sahneleri:** Her 10 Floor'da bir bölge değiştiğinde, çizgi roman / dergi sayfası düzeninde **3–5 panellik hafif animasyonlu görseller** ekrana gelir. Bu paneller, ana karakter ile LunaMon'un o bölgedeki Monster'ları ve Region Boss'unu alt edişini anlatır.
- **Çevresel Anlatım:** Floor 1–90 arasındaki bölgeler (örn. Tidebreak Coast, Cinderfall Caldera) Monster'ların kendi doğal yaşam alanlarıdır; bu nedenle yıkım veya kuşatma izi taşımaz.
- *91–100 Kırılması (Shattered Hearthwood): Ana karakter güçlenip evine döndüğünde köyünü yanmış, dumanlı ve yıkık halde bulur. 100. Floor'da Ruinbringer Beast alt edildiğinde daha uzun bir ara sahne oynar: Köy kurtarılmıştır, ancak ufuktan yükselen dumanlar tehdidin yalnızca köyle sınırlı olmadığını, kıtadaki tüm şehirlerin kuşatma altında olduğunu gösterir. Karakter tüm dünyayı kurtarmaya karar verir ve Rebirth + Act 2* kapısı açılır.

**Act 2 — Kuşatma Altındaki Şehirler ve Başkentin Sırrı (Floor 101–200)**

- **Şehirleri Kurtarma (Floor 101–190):** Her Rebirth ile yeni bir şehir açılır (Ironwall Bastion → Stonebloom Keep → Port Maris → ... → Riftwatch Outpost). Bu şehirler tamamen harabe değildir; barikatlar, yanan fenerler ve surlarla aktif bir kuşatma altında oldukları hissettirilir.
- *191. Floor Sürprizi (Aurelia Capital):* Başkente girildiğinde oynayan ara sahne tüm beklentiyi tersine çevirir: Aurelia Capital'de hiçbir yıkım veya kuşatma yoktur. Kusursuz mermer bulvarlarda halk ve Monster'lar barış ve düzen içinde iç içe yaşamaktadır.
- *200. Floor Finali (Grand Chancellor & Royal Beasts): Final ara sahnesinde, kıtayı kaosa sürükleyen canavar istilasının arkasındaki asıl gücün Aurelia Capital'in başındaki lider (Grand Chancellor) olduğu ortaya çıkar. Lider ve iki yanındaki altın zırhlı Kraliyet Canavarları yenildiğinde Act 2 hikaye akışı tamamlanır, Aurelia Sovereign Relic düşer ve Endless Mode (201+)* açılır.

### 11.4. v2.0 Anlatım Eklemeleri

| An | Sahne | Oyundaki başlık (EN) | Tetik |
|---|---|---|---|
| Prolog (ilk run) | Karanlık bildiri gelir, Realm henüz uyanmamıştır. 2 Monster kesildikten sonra ekran beyaza döner ve ana karakter Hearthwood meydanında uyanır. LunaMon ilk kez görünür ve Root Node'unu (MajiMon Awakening) işaret eder. | Realm Collapse | Profilin ilk run'ı (§6.2) |
| F100 | Act 1 finali; ardından Rebirth ekranı ilk kez açılır, kilitli Fusion sekmesinin kilidi kırılır. | Hearthwood Stands | F100 Boss'u, R0 |
| Her Rebirth | Kısa "şehir kapısı" paneli (Ironwall Bastion → … → Riftwatch Outpost). | (şehir adı) | Kapı Boss'u + Rebirth |
| F191 | Aurelia Capital sürprizi (barışçıl başkent). | Aurelia Capital | F191'e ilk giriş |
| F200 | Grand Chancellor ifşası; Relic düşer → Crown of Eternity. | The Grand Chancellor | F200 Boss'u |
| F201 | Bölgeler Eternal paletle döner. | Endless Realm | İlk Endless run'ı |
| F999 | Final. | Eternity Complete | F999 Final Boss'u |

**Oyun metni:** yukarıdaki Türkçe anlatım ve §11.1'deki bildiri tasarım açıklamasıdır. Ara sahne altyazıları İngilizcedir ve `story.*` anahtarlarından gelir (§21.2). Örnek: bildiri oyunda şöyle görünür: *"The monsters can no longer be controlled. The Capital cannot protect the outer settlements. Everyone must now take responsibility for their own fate."*

Tekrar eden run'larda ara sahneler "Daha önce izlenenleri atla" ayarıyla otomatik geçilir (§12.3).

## 12. UI / UX, Kontroller ve FTUE

**Dil notu:** bu bölümde ekran, düğme ve ayar adları tasarım dilinde (Türkçe) anlatılır. Oyunda yalnızca İngilizce metinler görünür ve hepsi `ui.*` anahtarlarından gelir (§21.1). Örnek: "Ayarlar" → `ui.menu.settings` = "Settings", "Geç" → `ui.cutscene.skip` = "Skip", "Rebirth Yap / Sonra" → "Rebirth / Later".

### 12.1. Ekran Akış Haritası

| Ekran | Giriş Noktaları | Ana İşlevler ve Çıkışlar |
|---|---|---|
| Ana Menü | Oyun açılışı | Revive (Doğrudan Realm'e girer), Ayarlar, Kayıt Profili / Karakter Adı, Çıkış. (Klasik "Start" butonu yerine "Revive" kullanılır.) |
| Realm (Ana Savaş Ekranı) | Ana Menü, Ölüm Özeti, Node Ağacı | Sol/orta sahnede 2D Top-Down savaş; sağ panelde Upgrade / MajiMon / Fusion sekmeleri; üstte Floor/Wave/Coin HUD; alt/köşede Continuous Wave toggle ve Retreat butonu. |
| Boss Kart Seçim Ekranı | Her 10. Floor Boss ölümü (ve Skip Compensation başlangıcı) | Savaş duraklatılır; 3 (veya 4) nadirlik renkli kart sunulur. Card Reroll hakkı varsa yenileme butonu görünür. Seçim sonrası savaş devam eder. |
| Bölge Geçiş Ara Sahnesi | Boss + Kart seçimi sonrası | 3–5 panellik hafif animasyonlu dergi sayfası anlatımı; "Geç (Skip)" butonu bulunur (tekrarlı run'larda otomatik atlama seçeneği ayarlarda yer alır). |
| Ölüm / Run Özeti Ekranı | Ana karakter HP = 0 veya Retreat | Ulaşılan Floor, kesilen Monster, kazanılan NodeCoin/MutateCoin özeti. İki buton: Upgrade (Node Ağacı) ve Revive (Yeni Run). |
| Node & Rebirth Ağacı Ekranı | Ölüm Özeti veya Realm çıkışı | Pan & Zoom destekli etkileşimli ağaç. Üst barda coin bakiyeleri, 5 Template sekmesi, ücretsiz Respec butonu ve Act 2 sonrası Rebirth Ağacı geçiş sekmesi. |

**v2.0 ekran eklemeleri:**

| Ekran | Giriş | İşlev |
|---|---|---|
| Revive (seçim ekranı yok) | Ana Menü "Revive", Özet "Revive" | Doğrudan Realm'e F1'den girilir (§2.4). Üst şeritte bölge etiketi `BLITZ` / `CRUISE` gösterilir; Rekor Boss'u geçince `New Ground` bandı çıkar. Boss Pass geçişinde kısa bildirim (`ui.climb.boss_pass`). Kart hakları sağ üstteki **Select Card** butonunda sayı rozetiyle birikir; seçim ekranı yalnızca butona basınca açılır (§9.1). |
| Rebirth Ekranı | Kapı Boss'u kesilince (ilk seferde Act 1 final ara sahnesinden sonra); Node ekranındaki Rebirth / Rebirth Tree düğmesi | Solda Rebirth özeti: kazanılacak RC, yeni çarpanlar, sıfırlananlar ve korunanlar; "Rebirth Yap" / "Sonra" butonları. Sağda RC ağacı. "Sonra" Node ekranına döner; Rebirth orada altın düğmeyle bekler. Rebirth'ten sonra kart "Devam" olur ve RC ağaçta harcanır. |
| Realm Auto şeridi | Realm sağ panelinin altı (her sekmede) | Upgrades / Majimon / Cards otomasyon anahtarları (§5.4, §9.1). Oyunu etkileyen anahtarlar Ayarlar'da değil buradadır. |
| Fusion sekmesi → harcama kuralları | Fusion sekmesinin altı | Fusion Reserve kaydırıcısı ve Excluded Classes çipleri (§5.4). |
| Ascension Paneli (Endless) | Node ekranındaki Endless düğmesi; F999 final sahnesinden sonra | Ascension seviyesi ve Endless rekoru; üç kart: düşman kat kaydırması (−4 × seviye), kazanılmış RC eşikleri, Eternal Power. F201 → F999 ilerleme çubuğu (rekor, sıradaki Milestone, Final Boss), rekorun çevresindeki Boss eşikleri ("RC earned" / "Next") ve band ipucu. Revive buradan da yapılır. |

### 12.2. Realm HUD ve Panel Yerleşimi

- **Üst Şerit (Bilgi Barı):** Bölge adı & avantajlı element ikonu, Floor X / Wave Y ilerleme çubuğu, aktif coin sayaçları (MonCoin, NodeCoin, MutateCoin, Act 2'de Rebirth Coin).
- **Sol Alt / Karakter Altı:** Ana karakter Can Barı (HP + anlık Regen/sn göstergesi), aktif Armor yüzdesi ve toplanan Roguelite Kart ikonları (üzerine gelince tooltip).
- **Sağ Panel (3 Sekmeli Satın Alma Alanı):**
- Upgrade Sekmesi: Mouse Attack ve her açık Majimon grubu için katlanabilir/gruplu stat ve pasif geliştirme kartları (x1 / x10 / Max toplu alım butonları).
- MajiMon Sekmesi: Yalnızca açılmış sınıflar görünür. Her sınıf kartında mevcut adet, satın alma maliyeti ve yeterli stoğa ulaşınca parlayan **Evolve** butonu bulunur. x3 yaylımı başlayınca kartta **Focus / Spread** anahtarı görünür (§4.2).
- Fusion Sekmesi: Act 1 boyunca üzerinde kilit simgesi vardır ve içeriği gizlidir. Act 2'de açıldığında üstte **Envanter** (NovajiMon + Evolved ★ stokları), altta **3'lü Birleşim Masası** ve yan sekmede **Template / Collection (Favoriler & Tek Tık Hızlı Satın Alma)** bulunur.
- **Sağ Üst / Köşe Kontrolleri:** Continuous Wave aç/kapa anahtarı (açıldığında), Retreat butonu, Duraklat / Ayarlar ikonu.

**v2.0 notları:**

- **Toplu alım butonları:** x1 / x10 / Max, §5.2 fiyat formülünün kapalı toplamıyla hesaplanır: `taban × 1.25^L × (1.25^n − 1) / 0.25`. Max, alınabilecek en büyük `n`'dir.
- **Fusion sekmesi:** Act 1'de "???" olarak görünür ve içi tamamen gizlidir. Fusion Synergy Node'u da maskelidir (§6.1).
- **Öfke uyarısı:** dalga 20. saniyeyi geçince (Dalga Öfkesi) ve Boss 45. saniyeyi geçince (Boss Öfkesi) üst şeritte kırmızı sayaç görünür.
- **Select Card butonu:** savaş alanının sağ üst köşesinde, sağ panelin solundadır. Bekleyen hak yokken gizlidir. Hak varken altın kenarlı yuvarlak bir buton olarak görünür; sağ üstündeki rozet bekleyen hak sayısını gösterir ve yeni hak gelince bir kez hafifçe zıplar. Ekranı kaplamaz, savaşı durdurmaz.
- **Kart seçim ekranı:** savaşın üstüne açılan yarı saydam bir katmandır; açıkken oyun durur. Başlıkta hakkın kazanıldığı kat ve kalan hak sayısı yazar. Butonlar: Reroll, **Later** (kapatır, haklar bekler).
- **Auto şeridi:** sağ panelin en altında, üç sekmede de aynı yerde duran üç küçük anahtar karosu: "Auto-buy Upgrades", "Auto-buy Majimon", "Auto-pick Cards" (`ui.auto.*`). Karonun tamamı tıklanır; açıkken yeşil anahtar, kapalıyken gri. Kilitliyse kesik kenarlı ve kilit simgeli. Üstüne gelince kısa açıklama (`ui.auto.*_tip`).
- **Auto-pick bildirimi:** Cards açıkken Select Card butonu görünmez; her otomatik seçimde aynı köşede 2 sn "Auto-picked: {card}" bildirimi, kartın nadirlik rengiyle çıkar.
- **Fusion sekmesinin altı:** Fusion Reserve kaydırıcısı (yüzde değeriyle) ve Excluded Classes çipleri (hariç olan kırmızı çerçeveli ve ✕ simgeli; fazlası "+N" çipinde).

### 12.2.1. Arayüz Stili (karar, 7 Aralık 2026)

**Karar (§18):** karakterler, düşmanlar ve dünya **pixel art** kalır; **arayüz modern çizilir** (pixel font ve kare kare çerçeve yok). Amaç, pixel karakterlerin yanında temiz, yumuşak ve okunaklı bir arayüz.

- **Şekil dili:** yuvarlak köşeli kareler (1280×720'de köşe yarıçapı 14–22 px). Yüzeyde yukarıdan aşağı hafif gradyan (üst açık, alt koyu), üst kenarda 1 px iç parlama ve yumuşak alt gölge. Düz, keskin pixel çerçeve kullanılmaz.
- **Seçili / aktif öğe:** 3 px altın kenar (`#F2C94C`) ve sağ üstte küçük onay rozeti. Sayaç rozeti: koyu lacivert daire, beyaz rakam.
- **Sekmeler:** elmas (45° döndürülmüş yuvarlak kare) butonlar. Aktif sekme bir boy büyük ve hafifçe yukarıda durur.
- **Renkler:** zemin lacivert radyal gradyan (`#2A3A6E` → `#141C33` → `#0B1020`); panel `#18223B` → `#10172B`; karo `#26365A` → `#1C2846`; etkin karo `#3E5DA8` → `#2B4380`; ince kenar beyaz %6–12; metin `#EEF2FF`, ikincil metin `#A3B0CF`; vurgu altın `#F2C94C`; birincil buton `#FFD966` → `#F0B429`; açık anahtar `#3FAE96`. Para birimi ve nadirlik renkleri değişmez (`cards.json → rarity_colors`).
- **Yazı tipi:** başlık, buton ve sayılar için **Fredoka** (yuvarlak, kalın); gövde metni için **Nunito**. İkisi de SIL Open Font License'tır. Hasar sayıları Fredoka Bold ile koyu konturlu çizilir.
- **İlerleme çubukları:** yuvarlak uçlu; bölümlü çubuk (ör. 6/10) açık mavi `#8FD3FF` dolgu, koyu boşluk.
- **Hareket:** butona basınca %96'ya küçülüp geri gelir (80 ms); paneller 150 ms kayarak ve solarak açılır. VFX Intensity "Minimal" iken arayüz animasyonları da kısalır.
- **Godot'ta kurulum:** paneller ve butonlar `StyleBoxFlat` (corner_radius, border, shadow) ile, gradyanlı yüzeyler 9-slice dokuyla kurulur; tek bir `Theme` kaynağı (`res://ui/theme/majimon_theme.tres`) tüm ekranlara uygulanır. Arayüz, pixel dünyadan ayrı katmanda tam çözünürlükte çizilir (§13.1).

### 12.3. Kontroller, Kısayollar ve QoL

- **Temel Kontrol:** Sol Tık (Mouse Attack — Auto-Strike açıldıktan sonra yalnızca imleci hedef bölge üzerinde gezdirmek yeterlidir).
- **Önerilen Klavye Kısayolları:** 1 / 2 / 3 (Sağ menü sekmeleri), Space (Duraklat), C (Continuous Wave toggle), R (Özet ekranında hızlı Revive), Esc (Ayarlar).
- **Erişilebilirlik ve Performans Ayarları:**
- Hasar Sayıları: Açık / Sadece Kritik / Kapalı.
- VFX Yoğunluğu: Tam / Dengeli / Minimal (yüksek hız ve 10+ Majimon efektinde göz yorgunluğunu önler).
- Sayı Gösterimi: Kısaltmalı (K, M, B, T, Qa, Qi, Sx, Sp, Oc, No, Dc) veya Bilimsel (1.25e18).
- Ara Sahne Otomatik Geçiş: Daha önce izlenen bölge ara sahnelerini otomatik atlama seçeneği.

**v2.0 kısayolu:** `K` Select Card ekranını açar (bekleyen hak varsa).

**Ayarlar ekranı (karar §18):** yalnızca oyunu etkilemeyen seçenekler bulunur. Otomasyon ve harcama kuralları Realm'dedir (§5.4).

- **Display:** Window Mode (Fullscreen / Windowed), Damage Numbers, VFX Intensity, Number Format, Auto-skip Seen Cutscenes.
- **Audio:** Master Volume, Music, Sound Effects.
- **Controls (tuş atama):** her eylem bir satırdır (`ui.key.*`). Satıra tıklanınca "Press a key…" yazar ve basılan tuş atanır; aynı tuş başka eylemdeyse oradan kaldırılır. "Reset to Default" varsayılanlara döner. Varsayılanlar: 1 / 2 / 3 sekmeler, Space duraklat, C Continuous Wave, R Revive, K Select Card. Esc sabittir ve her zaman Ayarlar'ı açar (`ui.settings.key_fixed`).
- Değişiklikler anında kaydedilir (`ui.settings.saved`); Kaydet butonu yoktur.

**Duraklatma katmanı:** Pause tuşu (varsayılan Space) ya da HUD'daki Pause düğmesi Realm'in üstünde Pause katmanını açar. Katmanda şu seçenekler vardır:

- **Resume** (Pause tuşu).
- **Settings** (Esc).
- **Retreat:** run'ı bitirir.
- **Quit:** Ana Menü'ye döner; run, `Continue` ile katın başından sürer (§14.3).

Esc, run sırasında da oyunu duraklatıp Ayarlar'ı açar; Ayarlar kapanınca Pause katmanı görünür.

**Sayı gösterimi (karar):**

- **1000'in altı:** tam sayı. 1–99 arası değerlerde, kesirliyse 1 ondalık gösterilir.
- **1000 ve üstü:** kısaltmalı biçim, K → M → B → T → Qa → Qi → Sx → Sp → Oc → No → Dc (her biri ×1000), 3 anlamlı basamak (1.25M, 12.5M, 125M).
- **Dc (10^33) üstü:** otomatik bilimsel gösterim (`1.25e36`).
- **Ayar:** "Her zaman bilimsel" seçeneği vardır.

### 12.4. İlk Kullanıcı Deneyimi (FTUE)

1. **Dakika 0–1 — Prolog:**
   - Oyuncu doğrudan Realm'de başlar ve fareyle 2 Monster keser.
   - "Realm Çöküşü" ara sahnesiyle run biter (§6.2). Özet ekranı 2 NC gösterir.
   - Node ekranında ortada tek parlayan Node vardır: MajiMon Awakening (1 NC). Alınınca 4 dal açılır.
2. **Dakika 1–20 — İlk gerçek run:**
   - NajiMon satın alma ve Upgrade menüsü kısa İngilizce ipuçlarıyla tanıtılır (`ui.hint.*`, §21.1).
   - Simülasyonda bu run medyanda F30 Boss'una kadar gider.
   - F10 Boss'unda ilk MutateCoin tanıtılır. F10 temizlenince ilk kart hakkı doğar; `ui.hint.card_ready` ipucu Select Card butonunu gösterir.
3. **Run 2–4 — Otomasyon:**
   - Auto-Strike (~F22) ve Auto-Upgrade (~F29) gelir; ilk otomasyon alınınca Realm Auto şeridi görünür. Auto-Pick Cards ~F60 civarındadır.
   - İlk Boss Pass, `ui.hint.boss_pass` ipucuyla tanıtılır ("Bosses you have beaten step aside. Their rewards are still yours."); ilk Blitz katı `ui.hint.blitz` ile.
4. **İlk Evolve (x10 sinyali):** bir Majimon gerekli sayıya ulaşınca etrafında altın halka yanar ve Evolve butonu vurgulanır.
5. **F100 — İlk Rebirth ve Fusion keşfi:**
   - Act 1 final ara sahnesi oynar ve Rebirth ekranı açılır. Elemental Fusion (Root) zorunlu ilk RC alımıdır.
   - Fusion masasındaki silik NovajiMon silueti oyuncuyu metinsiz biçimde ilk füzyona yönlendirir.
   - Masa, eksik malzemeleri ayrı ayrı gösterir: NovajiMon ★, Evolved ★ A, Evolved ★ B, MonCoin (inceleme s.5).

### 12.5. Demo ve Test Kayıtları

- **Steam demo (F1–30):** Prolog dahil ilk 3 bölgeyi kapsar. Fusion ve Rebirth demoda gizli kalır.
- **Geç oyun test kaydı:** ana kayıttan ayrı, geliştirici seçeneğiyle yüklenen sabit kayıtlar vardır: R1 başlangıcı, R5/F150, Crown/F201. Prototipte bunlar dosya yerine veriden kurulur (Node'lar, o noktaya kadarki bir tırmanışın NodeCoin'iyle en ucuzdan alınır), böylece denge değişince güncel kalır. İlk Fusion ve Endless prototipte bunlarla denenir (inceleme s.8).

## 13. Görsel Sanat Yönü ve Ses Tasarımı

> **Üretim notu: önce basit şekiller, sanat sonra (kullanıcı kararı, 2026-12-07).** Oyun önce **yer tutucu görsellerle** yapılır. Her element bir renktir; her düşman rolü bir şekildir (Ön Sıra kare, Tank büyük kare, Arka Sıra üçgen, Sürü küçük daireler, Boss büyük şekil). Pixel art ve sprite'lar oynanış kesinleşince eklenir.
> - **Yapı buna göre kurulur:** her yaratığın, ana karakterin, merminin ve bölge arka planının görseli **veriden gelen bir yoldan** yüklenir. Dosya yoksa aynı boyutta renkli bir şekil çizilir. Çizimler geldikçe kod değişmeden yerlerine geçer.
> - Çarpışma ve hedefleme boyutları görselden bağımsızdır; sprite değişince oynanış değişmez.
> - **Sıra:** (1) Act 1 basit şekillerle oynanır ve dengelenir. (2) Stil denemesi: ana karakter, 1–2 sınıf, bir bölgenin 5 düşmanı ve 1 Boss çizilir; boyut, palet ve okunabilirlik kilitlenir. (3) Kalan yaratıklar bölge bölge üretilir (5 rol için temel gövde + bölgeye göre renk ve aksesuar farkı). (4) Haritalar ve arka planlar en son yapılır.

### 13.1. 2D Pixel Art Standartları

**Karar:** pixel art yalnızca **dünya katmanı** içindir (karakterler, düşmanlar, mermiler, VFX, arka plan). Arayüz ayrı katmanda tam çözünürlükte ve modern çizilir (§12.2.1, karar 7 Aralık 2026).

- **Dünya katmanı:** dünya, Realm alanının (sağ panelin solundaki 900×720) tamamını doldurur. 640 px genişlik `Visuals.WORLD_SCALE` (varsayılan 900/640 = ×1.40625) ile büyütülür; `SubViewport` 640×512'dir ve savaş şeridi (640×360) dikeyde ortalanır. Ölçek tek ayardır (§18).
  - SubViewport'ta doku filtresi `Nearest`; kamera ve sprite konumları tam piksele yuvarlanır (`snap_2d_transforms_to_pixel = true`).
- **Pencere ve arayüz katmanı:**
  - `display/window/size/viewport_width = 1280`, `viewport_height = 720`.
  - `stretch/mode = "canvas_items"`, `stretch/aspect = "keep"`.
  - Arayüz bu 1280×720 tabanda, `Linear` filtreyle ve MSDF fontlarla çizilir; her çözünürlükte pürüzsüz görünür.
- **Ölçek:** pencere ölçeklendiğinde dünya, arayüzle birlikte büyür. Tam sayı keskinlik istenirse `Visuals.WORLD_SCALE = 2.0` yapılır (dünya 450×360 görünür, düşmanlar ekran dışından girer). Karar sanat aşamasında yeniden değerlendirilir.
- **Yazı tipi:** arayüz Fredoka (başlık, buton, sayı) ve Nunito (gövde) kullanır; pixel font kullanılmaz. Oyun yalnızca İngilizce olduğundan font alt kümesi yalnızca Basic Latin (ASCII 32–126) ve şu sembolleri içerir: ★ × → – — … ·. Türkçe ya da başka dillerin harfleri gerekmez. Yeni bir sembol eklenecekse önce `content.EN_ALLOWED_NON_ASCII`'ye ve font alt kümesine eklenir.
- **v1 metni:** aşağıdaki v1 alıntısındaki pixel arayüz ve pixel font ifadeleri yalnızca dünya katmanı için geçerlidir; arayüz için §12.2.1 geçerlidir.
- **Sahne yerleşimi (dahili piksel):**
  - Ana karakter x = 160'ta durur; ordu formasyonu onun solundadır (x 24–150).
  - Düşmanlar x = 600'de, yani ana karakterden 440 px uzakta doğar (sağ kenardan 40 px içeride, 0.3 sn fade-in ile).
  - Yakın dövüşçüler ana karaktere 30 px, Arka Sıra 200 px kala durur (§3.2).

- **Referans Çözünürlük ve Ölçek:** (Önerilen) 16:9 dahili pixel kanvası (örn. 640×360 veya 480×270), tam sayı ölçekleme (integer scaling) ile 1080p / 1440p / 4K ekranlarda keskin piksel görünümü.
- **Sprite Ölçek Hiyerarşisi:**
- Ana Karakter & Temel Majimon: 32×32 px (sahnede tek büyük sprite kuralı sayesinde net ve detaylı).
- Evolved & Fusion Majimon: 40×40 px – 48×48 px (görsel güç sıçramasını anında hissettirir).
- Standart Monster (Ön Sıra / Arka Sıra / Sürü): 24×24 px – 32×32 px; Tank: 40×40 px; Region Boss: 64×64 px – 96×96 px.
- LunaMon: 24×24 px (karakterin yanında dikkat dağıtmadan parlayan sıcak tonlu yoldaş).
- **3 Katmanlı Harita Yapısı:** Tüm 20 bölge sola akan 3 katmanla üretilir: (1) Tekrarlı zemin tile'ı, (2) Üst/alt yol kenarı dekor şeridi (ağaç, fener, barikat, sütun), (3) Hafif atmosfer partikülü (yaprak, köz, yağmur, yıldız tozu). Bu yapı 20 bölgenin tamamını ayırt edilebilir kılarken çizim üretim yükünü kontrol altında tutar.
- **Okunabilirlik Kuralları:** Zemin paletleri düşük doygunlukta (desaturated), Majimon skilleri ve düşman mermileri yüksek kontrastlı element renklerinde tutulur.

### 13.2. Animasyon ve VFX

- **Ana Karakter:** Yürüyüş döngüsü, Mouse saldırı/komut tepkisi, hasar alma (hit-flash), ölüm, Revive parlama.
- **Majimon (Temel / Evolve / Fusion):** Bekleme/yürüyüş, düz vuruş, skill hazırlığı ve atışı, **Öz Birikimi** (enerji küresi emilimi + zıplama/parlama), x10 hazır halkası, Evolve dönüşüm efekti.
- **Monster & Boss:** Yürüyüş, saldırı, durum efektleri (Burn alevi, Soak mavi ton, Poison yeşil kabarcık, Stun yıldızı, Root sarmaşığı, Mark ışık ikonu, Armor Shred kırık kalkan), ölüm/infaz patlaması.

**Sahne yoğunluğu testi:** "her türden tek büyük sprite" kuralı toplam tür sayısını sınırlamaz. Ordu 9 temel + 9 Evolved + 28 Fusion türüne kadar çıkabilir.

- **Görünür ordu:** en fazla **12 sprite** gösterilir. Fazlası formasyonun arka sırasında "+N" rozetiyle birleştirilir; hasar hesabı tüm türleri kapsar.
- **Formasyon sırası:** Fusion > Evolved > temel; aynı katmanda DPS'e göre.

### 13.3. Müzik ve Ses

- **Müzik Mimarisi:** Her Act için 3–4 farklı ruh halinde döngüsel (loop) chiptune/pixel-orchestral parça (Köy/Huzur, Doğa/Savaş, Karanlık/Void, Kuşatma Şehirleri, Boss Savaşları, Aurelia Capital Finali ve Node Ağacı sakin teması).
- **Öncelikli Ses Efektleri (SFX):**
- Savaş: Mouse tıklama/vuruş, kritik vuruş çınlaması, 8 elementin ayırt edici skill sesleri, Boss uyarı borusu, Execute infaz sesi.
- Ekonomi & UI: MonCoin/NodeCoin toplama sesi, Upgrade satın alma, Öz Birikimi (artan perde / pitch-shift ile tatmin hissi), Evolve dönüşüm akoru, 3'lü Fusion enerji birleşme patlaması, Roguelite kart çevirme (nadirliğe göre yükselen parlaklık).
- **Ses Kirliliği Koruması (Audio Throttling):** Geç oyunda saniyede onlarca vuruş ve yüzlerce ölüm gerçekleşeceği için her ses kanalı için eşzamanlı maksimum çalma limiti (örn. aynı SFX için max 3–4 ses, 40–60 ms bekleme penceresi) ve hafif rastgele perde kaydırması (pitch variance ±%5) uygulanır.

## 14. Teknik Mimari, Kayıt ve Steam

### 14.1. Motor ve Proje Yapısı

- **Motor:** Godot 4.x (4.3+), **GDScript** (karar).
- **Hedef:**
  - Windows, Linux ve Steam Deck; macOS isteğe bağlıdır.
  - Yoğun geç oyunda 1080p'de sabit 60 FPS: ekranda 100+ Monster, 50+ mermi, aktif alan skilleri.
- **Klasör düzeni:**

| Yol | İçerik |
|---|---|
| `res://data/*.json` | Oyun verisi. Elle düzenlenmez; `tools/export_json.py` üretir. |
| `res://autoload/` | Global tekil script'ler (§14.2) |
| `res://scenes/realm/` | Realm (savaş) sahnesi: Hero, ArmySlot, Enemy, Projectile, DamageNumber |
| `res://scenes/ui/` | HUD (Blitz/Cruise/New Ground şeridi dahil), sağ panel, kart seçimi, Node ağacı, Rebirth, özet |
| `res://scripts/combat/` | `CombatSim.gd`, `StatusEffects.gd`, `BossAI.gd` |
| `res://scripts/systems/` | `Formulas.gd` (statik, §14.2), `CardOffer.gd`, `Spending.gd`, `FusionTable.gd`, `NodeTree.gd`, `NumberFormat.gd` |
| `res://tests/` | GUT/GdUnit testleri ve `test_vectors.json` (§15.6) |
| `res://scripts/systems/dev_saves.gd` | Geliştirici test profilleri (R1, R5/F150, Crown/F201); veriden kurulur, F12 geliştirici menüsünden yüklenir (§12.5) |

### 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar

| Autoload | Sorumluluk | Not |
|---|---|---|
| `GameData` | `data/*.json` dosyalarını açılışta bir kez okur; id → sözlük indeksleri kurar (`node_by_id`, `card_by_id`, `class_by_id`). Salt okunurdur. | Şema sürümü `params.version == "2.0"` değilse hata verir. |
| `Formulas` | §3–§8'deki saf fonksiyonlar: `enemy_floor()`, `hp()`, `dmg()`, `moncoin()`, `nodecoin()`, `is_boss_floor()`, `is_milestone_floor()`, `region_index()`, `M(L)`, `V(L)`, `upgrade_cost()`, `upgrade_cost_bulk()`, `unit_cost()`, `floor_coin_units()`, `blitz_last_floor()`, `trail_waves()`, `trail_coin_scale()`, `can_afford()` (§15.2). Node fiyatı hesaplanmaz; `nodes.json` → `costs[]` okunur. | **Autoload değildir:** `class_name Formulas` + yalnızca `static func`; her yerden `Formulas.hp(F)` ile çağrılır. (Godot 4'te aynı adlı autoload ve `class_name` "hides an autoload singleton" hatası verir.) `test_vectors.json` ile birebir doğrulanır. |
| `StatSystem` | Kaynaklardan (Node, kart, pasif, Rebirth, Eternal Power) stat toplar; §3.6 kuralını uygular. `mult(stat)`, `add(stat)`. | Her kaynak değişiminde "kirli" işaretlenir; bir sonraki sorguda yeniden hesaplanır. |
| `Profile` | Kalıcı durum: Node seviyeleri, NC/MC/RC, Rebirth, Rebirth Node'ları, kesilen Boss'lar (Rekor Boss bunlardan hesaplanır), Fusion koleksiyonu, Endless rekoru, Ascension, Eternal Power, otomasyon anahtarları ve harcama kuralları (`automation`), ayarlar, şablonlar. | Tek doğruluk kaynağı; `SaveManager` bunu yazar. |
| `RunManager` | Bir run'ın durum makinesi (§15.5): F1 → Blitz katları → Cruise katları (Boss Pass) → New Ground dalgaları → Boss → … → bitiş. Her 10 katta `pending_cards` 1 artar; kart seçimi oyun durumundan bağımsız bir katmandır (Select Card). MonCoin, ordu, kartlar, `card_rng`. | Run durumu `RunState` nesnesinde tutulur. |
| `SaveManager` | Atomik kayıt, yedek, sürüm göçü (§14.3). | |
| `EventBus` | Sinyaller: `enemy_killed`, `wave_cleared`, `floor_cleared`, `boss_killed`, `run_ended`, `currency_changed`, `card_earned`, `card_offered`, `card_picked`, `rebirth_done`. | UI yalnızca sinyal dinler; oyun mantığı UI'ya bağımlı değildir. |
| `RNG` | `RandomNumberGenerator` örnekleri: `combat_rng` (kritik, Lucky Drop), `card_rng` (teklifler), `twin_rng` (Twin Evolution). Run başında profil tohumundan türetilir. | Durumlar (`state`) kayda yazılır. |

### 14.3. Kayıt Sistemi

- **Dosya:** `user://save_0.json` ve yedeği `user://save_0.bak`. Profil yuvası 3'tür (0–2).
- **Atomik yazma:**
  1. Kayıt `save_0.tmp` dosyasına yazılır ve kapatılır.
  2. Eski `save_0.json` dosyasının adı `save_0.bak` olarak değiştirilir.
  3. `save_0.tmp` dosyasının adı `save_0.json` olarak değiştirilir.
  4. Okumada JSON ayrıştırılamazsa `.bak` yüklenir.
- **Biçim:** JSON, UTF-8. Float'lar `"%.17g"` hassasiyetiyle yazılır (Godot `JSON.stringify(data, "", true, true)`, `full_precision = true`). MC, RC, seviye ve kat değerleri int'tir.
- **Tetikleyiciler:** her kat geçişi, Boss ödülü, kart hakkının doğması, kart teklifinin oluşması ve seçimi, Node/Rebirth alımı, şablon değişimi, run sonu ve oyundan çıkış.
- **Run ortasında çıkış (karar: "kat başından devam"):**
  - Her kat başında `floor_snapshot` alınır. Snapshot şunları içerir: kat, MonCoin, ordu ve formlar, Upgrade seviyeleri, kartlar, can, Second Wind durumu, RNG durumları.
  - O katta kazanılan NodeCoin ve MutateCoin **anında** profile yazılır ve kaybolmaz.
  - Oyuna dönüşte run, `floor_snapshot`'tan, yani o katın 1. dalgasından devam eder. Kısmi kattaki MonCoin snapshot değerine döner; tekrar kazanılır.
  - Kayıtta run varken Ana Menü'deki altın buton `Continue` olur (`ui.menu.continue`, altında kat bilgisi). Yeni run yine yalnızca Revive ile başlar; sürmekte olan run Retreat ile bitirilir.
  - NodeCoin'in kısmi katta ikinci kez kazanılmasını önlemek için snapshot'ta `nc_floor_earned_at_snapshot` tutulur. Aynı kat tekrar oynanırken o katın NC'si yalnızca bu değeri **aşan** kısım kadar eklenir.
- **Bekleyen kart hakları ve teklif:**
  - `pending_cards = [kazanıldığı kat, …]` run kaydında tutulur; floor_snapshot'a da girer. Kat başından devam edildiğinde haklar kaybolmaz ve iki kez verilmez.
  - Teklif, hak ilk kez gösterildiğinde oluşur: `pending_offer = {kat, kartlar, kalan_reroll, double_card_pending}` ve `card_rng` durumu kaydedilir. "Later" ile kapatılıp açılınca aynı teklif gelir.
  - Dönüşte aynı teklif gösterilir. Ödül bir kez verilir; çıkış ücretsiz reroll üretmez (inceleme s.8).
- **Boss ödülü:** MC ve coin'ler Boss öldüğü anda profile/run'a yazılır ve `boss_killed_cycle` işaretlenir. Aynı Boss'un MC'si bu döngüde ikinci kez verilmez.
- **Sürüm göçü:** kayıtta `save_version` vardır. `SaveManager.migrate(data)` sürüm sürüm yükseltir.

**Kayıt şeması (özet):**

```json
{
  "save_version": 1, "game_version": "2.0.0", "profile_seed": 123456789,
  "currencies": {"nc": 0.0, "mc": 0, "rc": 0, "rc_earned": 0},
  "nodes": {"awakening": 1, "sharp_click_1": 3},
  "templates": [{"name": "Crit", "nodes": {"crit_chance_1": 5}}, null, null, null, null],
  "rebirths": 0, "rb_nodes": ["rb_elemental_fusion"], "eternal_power": 0,
  "boss_killed_cycle": [10, 20], "boss_killed_ever": [10, 20],
  "cycle_best": 27, "crown": false, "relic": false,
  "endless": {"record": 200, "rewarded": 200, "ascension": 0, "eternity_complete": false},
  "fusion_collection": ["fire+air"], "fusion_favorites": ["fire+air"],
  "automation": {"upgrades": true, "units": true, "cards": true, "fusion_reserve": 0.0, "exclude": []},
  "settings": {"window_mode": "fullscreen", "numbers": "short", "dmg_numbers": "all", "vfx": "full",
               "skip_seen_cutscenes": true, "audio": {"master": 0.8, "music": 0.6, "sfx": 0.7},
               "keys": {"tab_upgrade": "1", "tab_majimon": "2", "tab_fusion": "3", "pause": "Space",
                        "continuous_wave": "C", "revive": "R", "select_card": "K"}},
  "stats": {"runs": 12, "play_seconds": 10234.5, "kills": 48211, "evolves": 3, "fusions_made": 0,
            "cards_picked": 9, "mythic_cards": 0, "best_boss_kill_seconds": 14.2, "best_run_blitz_floors": 40},
  "achievements": ["first_steps", "awakening", "first_boss"],
  "run": null
}
```

`run` alanı run sürerken `floor_snapshot`, `pending_offer`, `record_boss` (run başındaki Rekor Boss), `blitz_floors`, `pending_cards` (bekleyen kart hakları) ve RNG durumlarını taşır. Run bitince `null` olur.

### 14.4. Sayı Hassasiyeti ve Biçim

- **Tür kuralları:**
  - Para, HP ve hasar: `float` (64-bit).
  - MC, RC, seviye, kat, Ascension, sayaçlar: `int` (64-bit).
- **En büyük değerler:** F999'da coin ~10^105, Upgrade fiyatı ~10^102, düşman HP'si ~10^51. 64-bit float sınırı ~1.8 × 10^308 olduğundan BigNumber sınıfı **gerekmez**.
- **Satın alma karşılaştırması:** `bakiye >= fiyat * (1.0 - 1e-9)`. Satın alımdan sonra `bakiye = max(0.0, bakiye - fiyat)`.
- **Biçimlendirme (`NumberFormat.gd`):** §12.3 kuralları. Örnekler:
  - 999 → "999"
  - 1 234 → "1.23K"
  - 12 345 678 → "12.3M"
  - 1.0e33 → "1.00Dc"
  - 1.25e36 → "1.25e36"
- **Excel uyumu:** Excel 15 anlamlı basamakla hesaplar. Balance dosyasındaki büyük değerler yalnızca inceleme amaçlıdır; oyun JSON'daki parametrelerle kendi hesabını yapar.

### 14.5. Performans

- **Object pooling:** düşmanlar, mermiler, hasar sayıları ve partiküller havuzdan gelir. Varsayılan havuz boyutları: düşman 64, mermi 128, sayı 96, partikül 256.
- **Toplu hasar sayıları:** aynı karede aynı düşmana gelen vuruşlar tek sayıda toplanır. Ayar "Sadece kritik" ise kritik olmayanlar çizilmez.
- **Savaş mantığı ayrıdır:** savaş hesabı `_physics_process` içinde sabit 60 Hz adımla yapılır; görsel ara değerleme `_process` ile yapılır. Hızlandırma (×2/×4) yalnızca adım sayısını artırır.
- **Ses kısıtlama:** aynı SFX için en fazla 4 eşzamanlı ses, 50 ms pencere, ±%5 perde (v1 §11.3).

### 14.6. Steam ve Yerelleştirme

- **Steamworks Entegrasyonu:**
- **Steam Cloud:** Kayıt dosyalarının cihazlar arası otomatik senkronizasyonu.
- **Steam Başarımları (Achievements):** 31 başarım; İngilizce adları ve koşulları §21.6'dadır (ör. Evolution, Elemental Fusion, Master of Elements, Hearthwood Saved, Tenfold, Crown of Eternity, Mythic Draw, Legion).
- **Steam Deck / Çözünürlük Desteği:** 16:9 ve 16:10 (1280×800) uyumlu ölçeklenebilir UI, trackpad/fare tam desteği.
- **Yerelleştirme (Localization):** Tüm metinler anahtar-değer (localization key) tablolarıyla yönetilir; oyun yalnızca **İngilizce** yayınlanır (v2.0 kullanıcı kararı, §0.2). Anahtar tablosu korunur; metin koda gömülmez.

- **GodotSteam:** GDExtension sürümü kullanılır (`addons/godotsteam`). Steam yoksa (geliştirme, itch build) `SteamBridge.gd` sessizce devre dışı kalır.
- **Steam Cloud:** `user://save_*.json` ve `.bak` dosyaları senkronlanır.
- **Dil: yalnızca İngilizce** (kullanıcı kararı, §0.2):
  - `res://i18n/strings.csv` tek dil sütunu taşır: başlık satırı `keys,en`. Godot bunu `TranslationServer`'a "en" çevirisi olarak içe aktarır.
  - Proje ayarları: `internationalization/locale/fallback = "en"`; açılışta `TranslationServer.set_locale("en")`. Oyunda dil seçeneği yoktur.
  - Anahtarlar: `ui.*`, `story.*`, `node.<id>.name/desc`, `rb.<id>.name/desc`, `card.<id>.name/desc`, `class.<id>.*`, `region.<idx>.*`, `fusion.<a+b>.*`, `boss_ability.<id>.name/desc`, `passive.<el>.text`, `upgrade.<id>.name`, `role.<id>.name`, `element.<id>.name`, `rarity.<id>.name`, `ach.<id>.name/desc`.
  - Her `Label`/`Button` metni `tr(anahtar)` ile atanır; değişkenli metinler `tr(anahtar).format({"floor": 12})` ile doldurulur. `.gd` ve `.tscn` içinde oyuncuya görünen sabit metin yoktur (yalnızca geliştirici menüsü hariç).
  - `export_json.py` metinleri `content.py`'den bu CSV'ye yazar; Türkçe tasarım alanları aktarılmaz.
- **Steam:** mağaza sayfası, başarım adları ve açıklamaları İngilizcedir. Başarım API adları `ACH_<ID>` biçimindedir (`achievements.json`, §21.6).

## 15. Godot Uygulama Rehberi

Bu bölüm, oyunu Godot'ta yazarken sırayla izlenecek tariftir. Sayılar her zaman `GameData`'dan okunur; aşağıdaki kodlarda sabit sayı yoktur.

### 15.1. Veri Dosyaları (`res://data/`)

Dosyalar proje klasöründe `godot_data/` altında üretilir ve Godot projesine kopyalanır (yerleşim: `godot_data/README.md`). Metinler JSON'da değil `i18n/strings.csv`'dedir; JSON yalnızca id ve sayı taşır (`name` alanları yalnızca geliştirici kolaylığı içindir).

| Dosya | İçerik | Ana alanlar |
|---|---|---|
| `params.json` | Tüm global parametreler (§0'daki `P:` değerleri) | `version`, `hp_base`, `hp_growth`, … |
| `enemy_roles.json` | 5 rol + dalga deseni + açılış katları | `roles{front:{hp,dmg,interval,speed,stop,resist,coin,ranged}}`, `wave_pattern[10]`, `role_unlock_floor{}` |
| `regions.json` | 20 bölge | `idx, act, name, theme, element, advantage, monsters[{role,name}], boss_kit[]` |
| `boss_abilities.json` | 10 yetenek şablonu | `cd, dmg_mult, hits, duration, resist_add, regen_pct, adds, phase_hp` |
| `classes.json` | 9 sınıf, temel + Evolved statlar | §4.1 tablosundaki tüm alanlar |
| `passives.json` | 8 pasif | `stat, base` |
| `upgrade_lines.json` | 4 Upgrade satırı türü | `base_cost, kind` |
| `nodes.json` | 79 Node | `id, branch, tier, d, l, grid, parent, max_lv, currency, costs[], level_tf[], effects[[stat,value]], unlocks[], sealed_until_rebirth` |
| `rebirth_nodes.json` | 18 kayıt (16 RC + Crown + Eternal Power) | `id, path, cost, parent, special_cost, repeatable` |
| `cards.json` | 42 kart + nadirlik ağırlıkları | `cards[{id,rarity,req,max_stack,effects}]`, `rarity_weights`, `luck1_delta`, `luck2_delta`, `mythic_awakening_mult` |
| `fusions.json` | 28 tarif | `id` (`"fire+air"`, kayıttaki `fusion_collection` anahtarı), `a, b, name, theme, skill` |
| `stats.json` | Stat sözlüğü (StatSystem; açıklamalar GDD §3'te) | `stat: {kind, cap}` |
| `achievements.json` | 31 Steam başarımı | `id, steam_api_name, condition` (metinler `ach.<id>.*`) |
| `i18n/strings.csv` | Oyundaki tüm İngilizce metinler (§21) → `res://i18n/` | `keys,en` |
| `test_vectors.json` | Formül doğrulama girdileri ve beklenen çıktılar (§15.6); `res://tests/` altına konur | `version, tolerance_rel, vectors[{fn, args, expect}]` |

**Godot JSON tuzağı:** `JSON.parse_string()` tüm sayıları **float** döndürür. `GameData` yüklerken int alanlarını (`max_lv`, `cost` (RC), `max_stack`, `idx`, `d`, `l`, `adds`, `hits`) `int()` ile çevirir.

### 15.2. Çekirdek Formüller (`Formulas.gd`)

```gdscript
class_name Formulas
# Tum sayilar GameData.P (params.json) uzerinden gelir.

static func enemy_floor(F: int, asc: int) -> int:
    var P := GameData.P
    if F > int(P.act2_last_floor):
        return max(int(P.act2_last_floor) + 1, F - int(P.endless_asc_floors) * asc)
    return F

static func hp(F: int, asc: int = 0) -> float:
    var P := GameData.P
    return P.hp_base * pow(P.hp_growth, enemy_floor(F, asc) - 1)

static func dmg(F: int, asc: int = 0) -> float:
    var P := GameData.P
    var A := int(P.act2_last_floor)
    if F > A:
        return P.dmg_base * pow(P.dmg_growth, A - 1) * pow(P.endless_dmg_growth, enemy_floor(F, asc) - A)
    return P.dmg_base * pow(P.dmg_growth, F - 1)

static func moncoin(F: int) -> float:          # gercek kat, carpansiz
    return GameData.P.moncoin_base * pow(GameData.P.moncoin_growth, F - 1)

static func nodecoin(F: int, overflow: bool) -> float:
    var g: float = GameData.P.nodecoin_growth_overflow if overflow else GameData.P.nodecoin_growth
    return GameData.P.nodecoin_base * pow(g, F - 1)

static func is_boss_floor(F: int) -> bool:
    return F % int(GameData.P.boss_every) == 0 or F == int(GameData.P.endless_last_floor)

static func is_milestone_floor(F: int) -> bool:
    return F % int(GameData.P.milestone_every) == 0 or F == int(GameData.P.endless_last_floor)

static func region_index(F: int) -> int:        # 1..20, Endless'ta dongusel
    return ((F - 1) / 10) % 20 + 1

static func M(L: int) -> float:                 # Upgrade hasar egrisi (surekli us)
    return (1.0 + GameData.P.upg_dmg_linear * L) * pow(GameData.P.upg_dmg_step, L / 10.0)

static func V(L: int) -> float:                 # Hero Vitality
    return (1.0 + GameData.P.upg_hp_linear * L) * pow(GameData.P.upg_hp_step, L / 10.0)

static func upgrade_cost(base_cost: float, L: int) -> float:
    return base_cost * pow(GameData.P.upgrade_cost_growth, L)

static func upgrade_cost_bulk(base_cost: float, L: int, n: int) -> float:   # x10 / Max
    var g: float = GameData.P.upgrade_cost_growth
    return base_cost * pow(g, L) * (pow(g, n) - 1.0) / (g - 1.0)

static func unit_cost(k: int) -> float:
    return GameData.P.unit_cost_base * pow(GameData.P.unit_cost_growth, k) * pow(GameData.P.unit_cost_accel, k * k)

static func floor_coin_units(density: int, F: int, waves: int = -1) -> float:   # ilk `waves` dalganin Front-esdeger coin birimi
    var tot := 0.0
    var slots := int(GameData.P.wave_base_slots) + density
    var n := int(GameData.P.waves_per_floor) if waves < 0 else waves
    for w in n:
        for i in slots:
            var role: String = GameData.wave_pattern[(w + 3 * i) % 10]
            if F < GameData.role_unlock_floor[role]:
                role = "front"
            var cnt := int(GameData.P.swarm_group_size) if role == "swarm" else 1
            tot += GameData.roles[role].coin * cnt
    return tot

static func blitz_last_floor(record_boss: int, blitz_level: int, swift_return: bool) -> int:   # 0 = Blitz yok
    var tbl: Array = GameData.P.blitz_cruise_floors
    var n := int(tbl[clampi(blitz_level, 0, tbl.size() - 1)])
    if swift_return:
        n = maxi(int(GameData.P.blitz_min_cruise), n - int(GameData.P.swift_return_reach))
    return maxi(0, record_boss - n)

static func trail_waves(trail_thin: float) -> int:   # Cruise katinin dalga sayisi (yarim yukari)
    var thin := clampf(trail_thin, 0.0, GameData.P.trail_thin_cap)
    return maxi(1, int(floor(GameData.P.waves_per_floor * (1.0 - thin) + 0.5 + 1e-9)))

static func trail_coin_scale(density: int, F: int, waves: int) -> float:   # katin toplam coin'i korunur
    if waves >= int(GameData.P.waves_per_floor):
        return 1.0
    return floor_coin_units(density, F) / floor_coin_units(density, F, waves)

static func can_afford(balance: float, price: float) -> bool:
    return balance >= price * (1.0 - 1e-9)
```

**Node fiyatı** JSON'da her seviye için hazırdır (`costs[L-1]`). Oyun fiyat üretmez, yalnızca okur.

### 15.3. StatSystem

```gdscript
# StatSystem.gd (autoload)
var _src := {}      # "pct" statlar: stat -> {kaynak_id: toplam}
var _add := {}      # "add"/"count"/"flag": stat -> toplam

func rebuild(profile, run) -> void:
    _src.clear(); _add.clear()
    for id in profile.nodes:                         # her Node = bir kaynak
        var n = GameData.node_by_id[id]
        for e in n.effects:
            put("node:" + id, e[0], e[1] * profile.nodes[id])
    for id in profile.rb_nodes:                      # Rebirth Node'lari (bayraklar)
        pass                                         # etkileri RunManager/Formulas icinde dogrudan okunur
    if profile.eternal_power > 0:
        put("eternal", "dmg_all_pct", 0.10 * profile.eternal_power)
        put("eternal", "hero_hp_pct", 0.10 * profile.eternal_power)
    if run:
        for id in run.cards:                         # her kart = bir kaynak, yiginlar toplanir
            for e in GameData.card_by_id[id].effects:
                put("card:" + id, e[0], e[1] * run.cards[id])
        for el in run.active_passives():             # §4.4
            put("passive:" + el, GameData.passives[el].stat, run.passive_value(el))

func put(source: String, stat: String, v: float) -> void:
    # "class_dmg_pct:fire+air" -> iki ayri stat
    var parts := stat.split(":")
    if parts.size() == 2 and "+" in parts[1]:
        for c in parts[1].split("+"):
            put(source, parts[0] + ":" + c, v)
        return
    var base := parts[0]
    if GameData.stats[base].kind == "pct":
        if not _src.has(stat): _src[stat] = {}
        _src[stat][source] = _src[stat].get(source, 0.0) + v
    else:
        _add[stat] = _add.get(stat, 0.0) + v

func mult(stat: String) -> float:
    var m := 1.0
    for v in _src.get(stat, {}).values():
        m *= max(0.0, 1.0 + v)
    return m

func add(stat: String) -> float:
    var v: float = _add.get(stat, 0.0)
    var cap = GameData.stats[stat.split(":")[0]].cap
    return v if cap == null else min(v, cap)    # Endless tavanlari ayrica (§8.1)
```

### 15.4. Savaş Döngüsü (sabit 60 Hz)

Her `_physics_process(delta)` adımında `RunManager.combat_step(dt)` şu **sabit sırayla** çalışır:

1. **Doğuş:** zamanı gelen yuvalar doğar. Sahnede canlı düşman yoksa sıradaki yuva hemen doğar (hızlı doğma kuralı, §2.3).
2. **Hareket:** düşmanlar `stop` mesafesine kadar yürür (`speed × Π(1+enemy_speed_pct)`). Durum etkilerinin yavaşlatma ve sabitleme kuralları uygulanır.
3. **Hedef sıralaması:** aktif düşmanlar ana karaktere uzaklığa göre sıralanır (§3.1).
4. **Mouse:** bekleme süresi dolduysa (manuel tık veya Auto-Strike) imleç alanındaki tüm düşmanlara vuruş (§3.7).
5. **Majimon:** her form kendi saldırı zamanlayıcısıyla vurur; skill zamanlayıcıları dolduysa skill kullanılır.
6. **Durum etkileri:** DoT tikleri, Mark/Shred süreleri, Boss yenilenmesi.
7. **Ölümler:** canı ≤ 0 olanlar ölür. Execute kontrolü yapılır. Coin'ler eklenir (`EventBus.enemy_killed`).
8. **Öfke çarpanı:** dalga veya Boss süresine göre hesaplanır (§3.4).
9. **Düşman saldırıları:** zamanlayıcısı dolan ve menzilde olan düşmanlar vurur (§3.5 hasar formülü).
10. **Can:** önce yenilenme (tavanlı), sonra alınan hasar uygulanır. Can ≤ 0 ise Second Wind kontrol edilir, yoksa ölüm.
11. **Dalga sonu:** canlı düşman kalmadıysa `wave_cleared` sinyali verilir, harcama algoritması (§5.4) çalışır ve dalga arası bekleme başlar.

> Simülatör aynı sırayı DPS akışı olarak 0.1 sn adımla yaklaşık hesaplar (`tools/sim.py::fight`). Godot, vuruşları ayrık olaylar olarak uygular. İki modelin ortalama sonucu aynı olmalıdır; sapma §15.6'daki test 7 ile ölçülür.

### 15.5. Run Akışı (`RunManager` durum makinesi)

```
IDLE → START (F1, 0 MonCoin, B = Rekor Boss)
     → [F ≤ blitz_last_floor] BLITZ (10 dalga tek seferde, hasarsız; 8 sn koruması → kalan dalgalar WAVE)
     | [F ≤ B] CRUISE_WAVE (trail_waves dalga, coin × trail_coin_scale)
     | WAVE (w = 0..9)
     → [Boss katı] (F ≤ B ise BOSS_PASS → ödüller | değilse BOSS → BOSS_REWARD → kapı/Crown ise END)
     → [F % 10 == 0] pending_cards += 1 (card_earned sinyali; ekran açılmaz)
     → FLOOR_TRANSITION (Blitz 0.3 / Cruise 1 / normal 4 sn, otomatik kayıt, snapshot) → ...
     → END (ölüm | Retreat → SUMMARY; kapı → [ilk kez: Act 1 ara sahnesi] → REBIRTH_SCREEN; Crown → final ara sahnesi; F999)
     → NODE_SCREEN → IDLE
```

- **Prolog:** `profile.stats.runs == 0` ve Root alınmamışsa START yerine `PROLOGUE` oynar (§6.2).
- **Auto-Pick Cards:** `profile.automation.cards` açık ve Node alınmışsa `RunManager` hak doğduğu anda `CardOffer.generate()` + `CardOffer.auto_pick()` çağırır; `CardPicker` açılmaz, oyun durmaz, `card_offered` ve `card_picked` sinyalleri yine verilir. Anahtar açıldığında bekleyen haklar aynı yoldan sırayla işlenir.
- **Kart seçimi (durum makinesinin dışında):** `CardPicker` bir arayüz katmanıdır. Oyuncu Select Card'a (ya da `K`'ye) basınca `RunManager.card_open = true` olur ve savaş adımları durur (arayüz çalışmaya devam eder). `card_floors[0]` için teklif yoksa üretilir (`card_offered`), seçim yapılınca kart run'a eklenir (`card_picked`) ve sıradaki hak gösterilir. "Later" ya da son hak seçilince oyun devam eder. Run hangi durumda olursa olsun (Blitz, dalga, Boss) açılabilir; END'de kalan haklar `cards_unpicked` olarak özete yazılır.
- **BOSS_PASS sırası:** coin'ler eklenir → Endless ise Ascension yükü → can %100. MC ve RC verilmez (ilk kesimde alınmıştı).
- **BOSS_REWARD sırası:**
  1. Coin'ler eklenir.
  2. MC verilir (döngüde ilk kesimse).
  3. Endless ise RC ve Ascension yükü işlenir.
  4. Can, Max HP'nin %100'üne çıkarılır.
  5. Rekor Boss güncellenir (`boss_killed_cycle`).
  6. Kat temizlendiği için kart hakkı doğar (her 10 katta; Boss'tan bağımsız kural).

### 15.6. Prototip Ölçümleri ve Kabul Testleri

**A. Birim testleri (`tests/test_formulas.gd`):** `test_vectors.json` içindeki her girdi `Formulas` fonksiyonuna verilir ve sonuç beklenen değerle `abs(a−b) ≤ 1e-9 × max(1, |b|)` toleransıyla karşılaştırılır. Vektörler `tools/export_json.py` tarafından simülatörün kendi fonksiyonlarından üretilir. Godot ve simülasyon bu yüzden **aynı sayıyı** vermek zorundadır.

**B. Senaryo testleri (inceleme s.9'dan):**

| # | Senaryo | Geçiş ölçütü |
|---|---|---|
| 1 | Prolog ve Root | Prolog 2 kesimle biter ve 2 NC verir. Root 1 NC'dir. Root sonrası 4 dal görünür. Sıfır kesimde (oyuncu hiç tıklamazsa) Prolog 60 sn sonra yine biter ve en az 1 NC verir. |
| 2 | F10 zafer / yenilgi | Boss'a 0 kartla girilir; zaferde 1 kart hakkı doğar ve seçim ekranı kendiliğinden açılmaz. Yenilgide Boss ödülü ve kart hakkı 0'dır. Aynı döngüde ikinci kesim MC vermez, kart hakkı verir. |
| 3 | Momentum Climb | Rekor Boss F50, Blitz Path 0: F1–F30 Blitz (hasarsız), F31–F50 Cruise, F10–F50 Boss'ları Boss Pass ile geçilir ve 5 kart hakkı Select Card'da birikir (Blitz hiç bölünmez). Trail Memory 5 ile Cruise katı 7 dalgadır ve katın MonCoin toplamı 10 dalgalık katla aynıdır (±1e-9). Blitz katı 8 sn'de bitmezse kalan dalgalar hasar verir. |
| 4 | Node fiyatı | Coin Gain I'in 5 seviyesi tek tek ve toplu alındığında aynı toplamı verir (`costs[]` toplamı). |
| 5 | R1 ve ilk Fusion | Masa açıktır ve malzemeler yeni ordudan gelir. 13 FajiMon ile Evolve sonrası 3 temel + 1 ★ kalır. Fusion, NovajiMon ve iki Evolved'dan birer ★ düşürür. Aynı tarif tekrarlanınca tek Fusion türünün ★'ı artar. |
| 6 | R10 → F200 → Endless RC | F190 kapısı R10'u verir ve F200 açılır. F200 Relic'i, Relic de Crown'u açar. F200→F250 ilk ilerleme +5 RC verir. F250'de kayıt yükleme +0, F210 tekrarı +0, F260'ın ilk kesimi +1 RC verir. |
| 7 | Savaş modeli sapması | Sabit bir orduyla F30, F60 ve F100'de 20'şer dalga, 4 farklı tohumla oynatılır. Sim beklenen değer akışıdır; tek bir rastgele 20 dalgalık örneğin hasar gürültüsü toleransla aynı büyüklüktedir, bu yüzden 4 tohumun ortalaması alınır. Godot'taki ortalama dalga süresi ve alınan hasar, `sim.py::fight` sonucunun ±%15 içinde olmalıdır. Kontrol etkilerinin gerçek etkisi `cc_factor` yaklaşımıyla karşılaştırılır; fark büyükse `ENEMY_ROLES.interval` değil, sınıfların `cc` değerleri güncellenir. |
| 8 | Kart teklifi | Aynı tohumla 10 000 teklif üretilir. Nadirlik frekansları ağırlıkların ±%1 içinde olmalıdır. Kopya teklif ve uygunsuz kart görülmemelidir. |
| 9 | Kayıt | Kart teklifi açıkken ya da "Later" ile kapatılmışken çıkış yapılıp girilir: aynı teklif ve aynı sayıda bekleyen hak gelir. Kat ortasında çıkış yapılıp girilir: kat başından devam edilir ve o katın NC'si iki kez verilmez. |
| 10 | Akış kuralları | Gerçek oyuncu playtest'inde normal Boss başına run sayısı ≤ 3 ve ölümlerin %90'ında ≥ 1 Node alınmalıdır. Tırmanış medyanı ≤ 5 dk olmalıdır. Değilse yalnızca `node_cost_scale` (±0.1) veya `blitz_cruise_floors` ayarlanır. |
| 11 | Dil (yalnızca İngilizce) | `crosscheck.py` geçer: her anahtar dolu, Türkçe harf yok, yalnızca izinli semboller. Godot'ta `grep` ile `.gd`/`.tscn` dosyalarında oyuncuya görünen sabit metin bulunmaz; eksik anahtar çalışma zamanında anahtarın kendisi olarak görünür ve test bunu yakalar. |
| 12 | Auto-Pick Cards | Teklif [Common, Epic, Rare, Epic] iken ilk Epic alınır; seçim ekranı açılmaz, oyun durmaz. Anahtar kapalıyken 2 hak birikir; anahtar açılınca ikisi de hemen seçilir ve Select Card butonu gizlenir. Reroll hakkı harcanmaz. |

**C. Ölçülecek telemetri (playtest):**

- **Run bazında:** run başına başlangıç/bitiş katı, süre, NC, alınan Node sayısı, ölüm nedeni.
- **Kart bazında:** teklif edilen, seçilen ve o run'daki Boss sonucu (Slay the Spire yaklaşımı: teklif / seçilme / kazanma oranları ayrı izlenir).

### 15.7. Önerilen Kodlama Sırası

1. `GameData` + `Formulas` + birim testleri (test_vectors yeşil olmadan ilerleme yok).
2. Realm sahnesi (görseller yer tutucu şekil, §13 üretim notu): Hero, Mouse, tek düşman rolü, dalga ve kat döngüsü, MonCoin, Mouse Attack / Hero Vitality Upgrade'leri.
3. Ölüm → Özet → Node ekranı (Root + 4 dal, fiyatlar JSON'dan) → Revive (F1'den) ve Momentum Climb: Rekor Boss, Boss Pass, Blitz, Cruise.
4. Ordu: NajiMon, sınıf Unlock'ları (MC), Evolve, pasifler, harcama algoritması (§5.4).
5. Boss: kit yetenekleri, öfke, kontrol kuralları; kart teklifi ve 42 kart.
6. Kayıt sistemi (§14.3) ve Prolog / FTUE.
7. Rebirth, Fusion, Rebirth ağacı (Act 2).
8. Endless, Ascension, F999.
9. Steam, yerelleştirme, cila.

## 16. Simülasyon Doğrulaması

### 16.1. Yöntem

`tools/sim.py`, oyunun tüm kurallarını içeren bir oyuncu simülatörüdür:

- dalga ve Boss savaşı (0.1 sn adım);
- harcama algoritması (§5.4);
- kart teklifi (§9.3);
- Node, MC ve RC alım politikası;
- Rebirth, Fusion ve Endless.

`tools/sim_report.py` 6 farklı tohumla (1–6) tam oyunu F200'e kadar oynatır. Ayrıca tohum 1 için Endless'ı F999 Final Boss'una kadar sürdürür. Sonuçlar `tools/sim_results.json` dosyasına yazılır; aşağıdaki tablolar bu dosyadan üretilir.

**Simülasyon oyuncusu** hızlı karar verir ve harcama algoritmasını kusursuz uygular. Gerçek oyuncunun süresi tahminen **×1.3–1.5** olur: menülerde düşünme, ara sahneler, manuel tıklama. Süre hedefleri bu yüzden "simülasyon saati" olarak okunmalıdır.

### 16.2. Kabul Ölçütleri

| Ölçüt | Hedef | Sonuç (6 tohum: min – maks) | Durum |
|---|---|---|---|
| Act 1 (F100 kapısı) süresi | 3.0–4.0 sa | 3.85 – 4.07 (ort. 3.95) sa | ✔ |
| F200 (Crown) süresi | 16.0–20.0 sa | 16.9 – 17.6 (ort. 17.2) sa | ✔ |
| Node alamadan biten ölüm | ≤ %10 | 0 – 0 (ort. 0) % | ✔ |
| Normal Boss başına run (ort.) | 1–3 | 1.34 – 1.39 (ort. 1.36) | ✔ |
| Normal Boss başına run (en kötü) | ≤ 3 | 3 – 3 (ort. 3) | ✔ |
| 3 run'ı aşan normal Boss sayısı | 0 | 0 – 0 (ort. 0) | ✔ |
| Milestone Boss başına run | 1–5 | 1 – 5 (ort. 1.85) | ✔ |
| Endless: Crown → F999 Final Boss | 10.0–16.0 sa | 12.7 sa, 34 run, Final Boss: kesildi | ✔ |
| Run süresi (medyan) | — | 14.1 – 14.7 (ort. 14.4) dk | bilgi |
| Run başına kat (medyan) | — | 76 – 80 (ort. 79.2) | bilgi |
| F200'e kadar toplam run | — | 64 – 66 (ort. 65.2) | bilgi |

**Karar notu (7 Aralık 2026):** kullanıcının akış kuralı (normal Boss başına en fazla 3 run, neredeyse her ölümde Node) saat hedeflerinden **önceliklidir**. Simülasyonda Act 1 ≈ 3.95 saat ve F200 ≈ 17.2 saattir. Gerçek oyuncu için tahmin: Act 1 ≈ 4–5 sa, F200 ≈ 22–26 sa. Süre, akışı bozmadan aşağıdaki "zaman düğmeleri" ile ayarlanabilir.

### 16.3. Boss Başına Run Sayısı

Her Boss için ölçülen değer: o bölgeye bu Rebirth döngüsünde ilk girişten Boss'un kesildiği run'a kadar geçen run sayısıdır. 6 tohum üzerinden ortalama ve en yüksek değer verilir.

| Döngü | Boss | Tür | Run (ort.) | Run (en kötü) | İlk kesim (sa, ort.) |
|---|---|---|---|---|---|
| R0 | F10 | Normal | 2 | 2 | 0.12 |
| R0 | F20 | Normal | 1 | 1 | 0.2 |
| R0 | F30 | Normal | 3 | 3 | 0.63 |
| R0 | F40 | Normal | 3 | 3 | 1.06 |
| R0 | F50 | Milestone | 3 | 3 | 1.46 |
| R0 | F60 | Normal | 1.83 | 2 | 1.76 |
| R0 | F70 | Normal | 2.17 | 3 | 2.17 |
| R0 | F80 | Normal | 2 | 2 | 2.59 |
| R0 | F90 | Normal | 2.67 | 3 | 3.18 |
| R0 | F100 | Milestone | 4.33 | 5 | 3.94 |
| R1 | F50 | Milestone | 2 | 2 | 4.89 |
| R1 | F100 | Milestone | 2.83 | 3 | 6.34 |
| R1 | F110 | Kapı | 1.17 | 2 | 6.45 |
| R2 | F50 | Milestone | 1.5 | 2 | 7.14 |
| R2 | F100 | Milestone | 2.67 | 3 | 8.25 |
| R2 | F110 | Normal | 1 | 1 | 8.29 |
| R2 | F120 | Kapı | 1 | 1 | 8.34 |
| R3 | F50 | Milestone | 2 | 2 | 9.05 |
| R3 | F100 | Milestone | 1.67 | 2 | 9.72 |
| R3 | F120 | Normal | 1.33 | 2 | 9.91 |
| R3 | F130 | Kapı | 1.5 | 2 | 10.1 |
| R4 | F100 | Milestone | 1.17 | 2 | 10.7 |
| R4 | F130 | Normal | 1.5 | 2 | 11 |
| R4 | F140 | Kapı | 1.33 | 2 | 11.1 |
| R5 | F100 | Milestone | 2 | 2 | 11.7 |
| R5 | F140 | Normal | 1 | 1 | 11.8 |
| R5 | F150 | Milestone | 1 | 1 | 11.9 |
| R6 | F150 | Milestone | 1 | 1 | 12.7 |
| R6 | F160 | Kapı | 1 | 1 | 12.8 |
| R7 | F150 | Milestone | 1.33 | 2 | 13.7 |
| R7 | F160 | Normal | 1 | 1 | 13.7 |
| R7 | F170 | Kapı | 1 | 1 | 13.8 |
| R8 | F150 | Milestone | 1 | 1 | 14.3 |
| R8 | F170 | Normal | 1 | 1 | 14.4 |
| R8 | F180 | Kapı | 1 | 1 | 14.5 |
| R9 | F150 | Milestone | 1 | 1 | 15 |
| R9 | F180 | Normal | 1 | 1 | 15.2 |
| R9 | F190 | Kapı | 1 | 1 | 15.5 |
| R10 | F150 | Milestone | 1 | 1 | 15.9 |
| R10 | F190 | Normal | 1 | 1 | 16.4 |
| R10 | F200 | Milestone | 2 | 2 | 17.2 |

Act 2 döngülerinde (R1+) eski bölgelerin normal Boss'ları tabloda gösterilmez; hepsi 1–3 run'dır ve kabul ölçütüne dahildir.

### 16.4. Rebirth Döngüleri

| Döngü | Hedef Boss | Döngü süresi (sa, ort.) | Kümülatif (sa) | Döngüdeki run (ort.) |
|---|---|---|---|---|
| R0 | F100 | 3.95 | 3.95 | 16 |
| R1 | F110 | 2.51 | 6.46 | 9.5 |
| R2 | F120 | 1.88 | 8.35 | 7 |
| R3 | F130 | 1.74 | 10.1 | 5.83 |
| R4 | F140 | 1.02 | 11.1 | 4.83 |
| R5 | F150 | 0.82 | 11.9 | 4 |
| R6 | F160 | 0.85 | 12.8 | 4 |
| R7 | F170 | 0.98 | 13.8 | 4 |
| R8 | F180 | 0.74 | 14.5 | 3 |
| R9 | F190 | 0.99 | 15.5 | 3 |
| R10 | F200 (Crown) | 1.71 | 17.2 | 4 |

Eski rekora dönüş hızlanır: R0 ≈ 3.95 sa sürerken R4–R7 döngüleri ≈ 1 sa sürer. Pecorella'nın prestige ölçütü (prestige sonrası eski rekora dönüş süresi) bu tabloyla izlenir.

### 16.5. Endless İlerlemesi (tohum 1)

| İlk ulaşılan kat | Crown'dan sonra (sa) | Ascension | Toplam kazanılan RC | Eternal Power |
|---|---|---|---|---|
| F210 | 1.62 | 1 | 11 | 0 |
| F250 | 3.05 | 9 | 17 | 0 |
| F300 | 3.34 | 13 | 20 | 0 |
| F350 | 3.95 | 21 | 26 | 1 |
| F400 | 4.28 | 25 | 29 | 4 |
| F500 | 5.5 | 39 | 39 | 14 |
| F600 | 6.78 | 54 | 50 | 25 |
| F700 | 8 | 68 | 60 | 35 |
| F800 | 9.51 | 83 | 70 | 45 |
| F900 | 11.4 | 100 | 81 | 56 |
| F990 | 12.7 | 113 | 89 | 64 |
| F999 (Final Boss) | 12.7 | 113 | 89 | 64 |

### 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı)

| Parametre | Şimdi | Etki |
|---|---|---|
| `wave_gap_s` | 2 sn | Dalga arası bekleme. +1 sn ≈ kat başına +10 sn. Run sayısını değiştirmez. |
| `slot_stagger_s` | 0.6 sn | Yuva doğuş aralığı. Run başına toplam süreyi uzatır. |
| `floor_transition_s` | 4 sn | Kat geçişi yürüme animasyonu |
| `node_cost_scale` | 0.3 | +0.1 → tüm Node'lar %26 pahalı. Run sayısını **artırır**; akış kuralı yeniden doğrulanmalıdır. |

### 16.7. Bilinen Yaklaşımlar

- **Kontrol etkileri:** simülasyonda `cc_factor` ile alınan hasar azaltması olarak temsil edilir (§3.8).
- **Mekanik kartlar:** `sim_value` ile yaklaşık stat değerine çevrilir (§9.4).
- **Mouse alanı:** ek hedeflere tam hasar oranıyla, düşman yoğunluğundan bağımsız modellenir.
- **Boss yetenekleri:** ortalama DPS'i değiştirmez (bütçe kuralı, §3.4). Simülasyon yalnızca normal vuruş DPS'ini kullanır.

Bu yaklaşımların oyundaki gerçek karşılığı §15.6 test 7 ile ölçülür.

## 17. v1.0 İncelemesinin Karşılanması

| # | İnceleme maddesi (sayfa) | v2.0 çözümü | Bölüm |
|---|---|---|---|
| 1 | Run geliri F1 için 25 NC varsayımı; ilk ölümde 1–2 NC (s.2) | Gelir kat × gerçekleşen öldürme × rol coin olarak simülasyonda hesaplanır. İlk ölüm senaryolu Prolog'dur (2 NC). | §5.1, §6.2 |
| 2 | INT ile ROUND farkı, düşüm yuvarlama (s.2) | Düşümler float'tır ve yuvarlanmaz. Yalnızca Node fiyatları tam sayıdır. | §5.1 |
| 3 | Boss ödülü yalnızca zaferde (s.2, s.4) | Boss ödülü ve MC yalnızca Boss öldüğünde verilir. Kart hakkı her 10 kat temizlenince doğar; Boss katında ölen oyuncu o hakkı alamaz. | §2.3, §9.1 |
| 4 | Farklı başlangıç katlarının net gelir ve NC/dk karşılaştırması (s.2) | Her run F1'den başlar (Momentum Climb); geçilmiş katların coin'i korunur, tırmanış süresi Rekor Boss bandına göre ölçülür (§2.4 tablo). | §2.4 |
| 5 | Node satın alınabilirliğini oyuncu üzerinden ölç (s.3) | Her seviyenin hedef katı kalibre edildi. Simülasyonda Node alamadan biten run %0'dır. | §6.3, §16 |
| 6 | Yuvarlama satın alma anına bağlansın; tekli ve toplu alım aynı (s.3) | Her seviyenin fiyatı ayrı yuvarlanmış olarak JSON'dadır. | §6.3 |
| 7 | MC bütçe cümlesi: 9 değil 17 MC (s.3) | Act 1'de 10 MC, tam ağaç 17 MC. Seçim sınıf çeşitliliği ile evrim derinliği arasındadır. | §6.4 |
| 8 | Tier sıçrama aralığı (s.3) | Tier aralığı kavramı kaldırıldı; fiyat hedef kattan gelir. | §6.3 |
| 9 | Kartın kazanılma anı; giriş ve çıkış kart sayısı (s.4) | Kart Kilometre Taşı: her 10 katta 1 hak. F10'a 0 kartla girilir; seçim oyuncu istediğinde yapılır. | §9.1 |
| 10 | Teklif üretimi: uygunluk, boş nadirlik, kopya, reroll, 4. yuva, Double Card (s.4) | 7 adımlı algoritma. | §9.3 |
| 11 | Kart etkisini doğru yere yaz (Node Magnet ile Giant Slayer) (s.4) | Kartlar stat sözlüğüyle işlenir. Ekonomi ve hasar ayrı statlardır. | §9.4, §3.6 |
| 12 | R1'de Mythic Awakening alınamaz (s.4) | RC ağacı sırası ve bedeli belirlendi. Mythic Awakening en erken R6'da alınır (Root → Star Resonance → Twin Evolution → Mythic = 1+1+2+2 RC); simülasyon sırası onu Endless'a bırakır. | §7.3 |
| 13 | İlk Fusion'ın yolu ve en az 5 MC; masada eksik malzemeler (s.5) | R1'de masa açılır. Masa eksik malzemeleri ayrı gösterir. | §4.5, §12.4 |
| 14 | DPS örneği gerçek statlara bağlansın (s.5) | Fusion DPS formülü sınıf statları, birim gücü ve aktarımla tanımlandı. | §4.5 |
| 15 | Merge Mastery kararı (s.5) | Karar: Evolved güç, harcanan birimle orantılıdır. | §4.3 |
| 16 | Sovereign's Decree çarpımsal patlaması, yıldız harcama paradoksu (s.5) | Toplamsal +%35 / ağırlıklı yıldız; Fusion ★ = 3. | §4.5 |
| 17 | NovajiMon darboğazı (s.5) | Run başına en fazla 20 Fusion; koleksiyon birden fazla run'a yayılır. | §4.5 |
| 18 | Boss HP'si, oyuncu DPS'i, zırh ve ritim (s.6) | Boss HP/hasar/aralık/direnç, öfke, yetenek bütçesi ve simülasyon. | §3.4, §16 |
| 19 | Kritik tavanı mı taban mı (s.6) | Sınıf kritiği tabandır; tek ortak tavan %100'dür. | §3.6 |
| 20 | Armor yüzde puan mı (s.6) | Armor toplamsal puandır (0.01 = %1), tavanı %80'dir. Minimum hasar 1'dir. | §3.5 |
| 21 | Boss'ta root, stun, knockback, infaz, Max HP %; Fusion bölge avantajı (s.6) | Stagger kuralı, infaz bağışıklığı, Max HP % /6. Avantaj Fusion'a bir kez uygulanır. | §3.4, §4.5 |
| 22 | 10. Rebirth F190 koşulu, F200 Relic (s.7) | `Gate(R) = 100 + 10R`. F200 = Crown. | §7.1 |
| 23 | Endless RC ödülü (s.7) | Yeni 10'luk eşik başına 1 RC. Tekrar, kayıt veya respec ödül vermez. | §8.1 |
| 24 | Act 2 düşümlerinde Rebirth çarpanları (s.7) | Excel'de taban ve oyuncu düşümü yan yana verilir (Kat_Tablosu). | Excel |
| 25 | Node Overflow 1.18 → 1.22, ~760 kat (s.7) | Karar: 1.18 → 1.19 (F200'de ~×5.3). | §7.3, §18 |
| 26 | Tam ağaç sonrası RC kullanımı (s.7) | Eternal Power: +%10 hasar ve +%10 Max HP / RC. | §7.4 |
| 27 | Floor Skip ve boş ordu; açılmamış Boss'a atlama (s.8) | Floor Skip kaldırıldı. Her run F1'den başlar; ordu ilk katlardan itibaren canlı kurulur ve Blitz düşmanları hasar vermez. Kesilmemiş Boss Boss Pass ile geçilemez. | §2.4 |
| 28 | Telafi kartı ve otomasyon sırası; Auto-Upgrade ile Auto-Recruit aynı MonCoin (s.8) | Telafi kartı yok: kart hakkı Boss'tan bağımsız olarak her 10 katta doğar. Tek harcama algoritması ve Fusion rezervi. | §2.4, §5.4 |
| 29 | Respec run içinde mi (s.8) | Respec yalnızca run'lar arasında yapılır. | §6.1 |
| 30 | Dalga yoğunluğu, 10'lu gruplar, kat süresi (s.8) | 2 temel yuva + Wave Density (en fazla 7). Sürü 3'lüdür. Doğuş ve dalga arası süreleri tanımlıdır. | §2.3 |
| 31 | Kayıt ve ödül sırası; bekleyen kart ve RNG (s.8) | Kat başı snapshot, bekleyen teklif ve RNG durumu kaydedilir. | §14.3 |
| 32 | Act 1 sürprizi: Fusion Synergy adı görünüyor (s.8) | Fusion Synergy ve Fusion sekmesi Act 1'de "???" olarak maskelenir. | §6.1 |
| 33 | Demo Fusion'ı göstermiyor; geç oyun test kaydı (s.8) | `test_saves/` (R1, R5/F150, Crown/F201). | §12.5 |
| 34 | Endless tavanları ve sayı hassasiyeti (s.8) | Tavan tablosu, float/int ayrımı ve satın alma epsilon'u. | §8.1, §14.4 |
| 35 | Sahne: tür sayısı sınırsız (s.8) | En fazla 12 görünür sprite ve "+N" rozeti. | §13.2 |
| 36 | Prototip test senaryoları (s.9) | 10 kabul testi ve test vektörleri. | §15.6 |

## 18. Karar Kaydı

### 18.1. Kullanıcı Kararları (7 Aralık 2026)

| Konu | Karar |
|---|---|
| Akış | Normal Boss başına 3–4 run farm gerektiren sistem olmayacak. Her 50 katta bir Boss biraz daha zor olabilir. Neredeyse her ölümde 1–2 Node alınır. Act 1 ~5 sa / F200 ~20 sa iyi, ama akış önceliklidir. |
| Revive ve tırmanış (Momentum Climb, 7 Aralık 2026; önceki "her Boss checkpoint açar" kararının yerine) | Revive her zaman F1'den, 0 Majimon ve 0 MonCoin ile başlar. Checkpoint seçici, Stipend, Hazırlık ekranı ve telafi kartları yoktur: incremental oyunda ikinci bir taktik ekranı olmaz, taktik Node ağacındadır. Kesilmiş Boss'lar tekrar çıkmaz, ödülleri verilir (Boss Pass). Alt katlar Node'larla hızlanan Blitz ile geçilir; Rekor Boss'a yakın katlar Trail Memory ile seyrelir ama katın coin'i korunur. Kabul: tırmanış medyanı ≤ 5 dk. |
| Ordu sınırı (8 Aralık 2026; önceki "sınıf başına 10/20/40/100 limit" kuralının yerine) | Orduya sınır yoktur; "Army full" durumu olmaz. Sahnede her formdan tek sprite ve yanında xN sayacı; x3, x6 ve x10'da farklı özellik (görsel) alır; sayaç x20–x30'a ve ötesine gider. Army Cap Node'ları Recruiter (birim fiyatı indirimi) oldu; doğal fren fiyattaki `k²` terimidir. |
| Focus / Spread (8 Aralık 2026) | x3'ten itibaren oyuncu her sınıf için yaylımı tek düşmana (Focus) ya da yakındaki farklı düşmanlara (Spread) yollayabilir; anahtar MajiMon kartındadır. |
| Dil | GDScript |
| Run ortası çıkış | Kat başından devam |
| Merge Mastery | Evolved güç harcanan birimle orantılıdır |
| Yıldız kuralı | Toplamsal; Fusion ★ = 3 |
| Endless | Float + F999 tavanı |
| Ana karakter HP'si | Upgrade menüsüne Hero Vitality eklendi |
| Kart zamanlaması (7 Aralık 2026; önceki "Boss kesilince kart" kuralının yerine) | Kart Boss'tan bağımsızdır: run'da her 10 kat temizlenince 1 kart hakkı birikir. Seçim ekranı kendiliğinden açılmaz; HUD'daki **Select Card** butonundan oyuncu istediği an açar. Seçilmeyen haklar run sonunda silinir (§9.1). |
| Auto-Pick Cards (7 Aralık 2026) | Chance dalında 1 seviyelik Node. Realm'de açıkken kart hakkı ekran açılmadan teklifin en yüksek nadirlikteki kartına harcanır (§9.1). |
| Otomasyon anahtarları ve Ayarlar (7 Aralık 2026) | Auto-buy Upgrades, Auto-buy Majimon ve Auto-pick Cards anahtarları Realm sağ panelinin altındaki Auto şeridindedir; oyuncu oynarken anında açıp kapar. Fusion Reserve ve Excluded Classes Fusion sekmesinin altındadır. Ayarlar ekranında yalnızca oyunu etkilemeyen seçenekler vardır: Display, Audio, Controls (tuş atama) (§5.4, §12.3). |
| Arayüz stili (7 Aralık 2026) | Karakterler ve dünya pixel art; arayüz modern: yuvarlak köşeli kareler, yumuşak gradyan, altın seçim kenarı, elmas sekmeler, Fredoka + Nunito yazı tipi. Pixel font ve kare kare UI çerçevesi yok (§12.2.1, §13.1). |
| Oyun dili | Oyun tamamen İngilizce: UI, hikâye, açıklamalar, başarımlar ve Steam sayfası. Tasarım belgesi Türkçe kalır (§0.2, §21). |

### 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı)

| Konu | Karar | Gerekçe |
|---|---|---|
| Kritik hasarı tabanı | ×1.5 (v1: 1.25) | Kritik kartları ve Death pasifi anlamlı olsun; simülasyonla kalibre edildi. |
| Node Overflow | NC tabanı 1.18 → 1.19 (v1 incelemesi: 1.22) | 1.22, F200'de ~×760 NC demektir ve ağacı anında bitirir. 1.19 ise ~×5.3. |
| Floor Skip I/II | Kaldırıldı → Blitz Path I/II | Kat atlamak yerine geçilmiş katlar hızla oynanır (Blitz); coin ve kart akışı kopmaz. |
| Blitz düşmanları | Hasar vermez; 8 sn koruması; ezici güçte kat anında düşer | Yeni run'da 0 orduyla Blitz ölüm getirmemeli; zayıf orduda Blitz normal dalgalara döner; Endless'ta yüzlerce kat dakikalar içinde geçilir. |
| Supply Cache, Skip Compensation, Starting Treasury, City Checkpoints | Blitz Path I/II, Trail Memory, Swift Return, Remembered Path | Stipend ve telafi kartı kalkınca aynı ağaç yuvaları Momentum Climb'ı güçlendirir. |
| Dalga ve Boss Öfkesi | Dalga 20 sn / ×1.5 her 5 sn; Boss 45 sn / ×1.5 her 10 sn | Kilitlenme (stalemate) olmaz; tank build sonsuz run üretemez. |
| Boss kontrol ve infaz | Stagger (×0.25 süre + 8 sn bağışıklık), infaz bağışıklığı, Max HP % /6 | Kontrol ve infaz build'leri Boss'u önemsizleştirmesin. |
| Bölge avantajı | +%20; Fusion'a bir kez | Çift elementli Fusion'ın avantajı ikiye katlamaması için. |
| Respec | Ücretsiz, yalnızca run'lar arasında | Run içi durum belirsizliği oluşmaz. |
| Fusion ücreti | 20 × MonCoinBase(F), çarpansız | Gerçek düşüme bağlanınca Endless F999 süresi 12.75 sa → 40+ sa oldu. Fusion'ın asıl bedeli yıldızlardır. |
| Prolog | İlk run senaryoludur, 2 kesimde biter | v1 FTUE "dakika 0–2" ile uyumlu. Simülasyonda Prolog yokken ilk run 16 dk sürüyor ve yalnızca Mouse ile oynanıyordu. |
| Endless hasar büyümesi | ×1.23/kat (HP ile aynı) | Ana karakter tankı Endless'ta sonsuz run üretmesin; dalga süresi kısa kalsın. |
| Endless ilerlemesi | Eternal Ascension: boss-bandı yükü, düşman −4 kat/seviye | NC fiyatlı geometrik Ascension denendi: ya kaçak ya duraklama. Band kuralı kendi kendini dengeler. |
| Endless tavanları | Upgrade +1/kat; Armor %85; Regen %12; Haste %65 | "Tüm tavanlar esner" ifadesinin sayısal karşılığı. |
| F999 | Final Milestone Boss'u | Endless'ın açık bir sonu olsun. |
| Eternal Power | +%10 hasar ve +%10 Max HP / RC, toplamsal, sınırsız | Ağaç bittikten sonra RC anlamlı kalsın. |
| Görünür ordu | En fazla 12 sprite ve "+N" rozeti | Okunabilirlik ve performans. |
| Auto-Pick eşitliği | En yüksek nadirlikte eşitlikte en soldaki kart; Reroll kullanılmaz | Kural oyuncuya tek cümleyle anlatılabilsin ve teklif sırası (RNG) dışında gizli bir puanlama olmasın. |
| Otomasyon anahtarlarının ilk hali | İlk alımda açık | Oyuncu Node'u kullanmak için alır; kapatmak tek tıktır. |
| Dahili çözünürlük | Dünya, Realm alanının tamamını (900×720) doldurur: 640 px genişlik ×1.40625 (640×512 SubViewport, Nearest); ölçek tek ayardır (`Visuals.WORLD_SCALE`), ör. 2.0 = tam sayı ölçek. Arayüz 1280×720 tabanda `canvas_items` | Kullanıcı kararı (2026-12-08): dünya büyük, tam ekran gibi görünsün; beğenilmezse tek ayardan değiştirilebilsin. Tam sayı olmayan ölçekte pixel kenarları hafif düzensiz olabilir; sanat gelince yeniden bakılır. |
| Arayüz görsel dili | `Majimon UI UX Referans Tasarımları.html` (16 ekran + UI Kit) örnek alınır: koyu lacivert yuvarlak kartlar, altın ana buton, Fredoka (başlık, buton, sayı) + Nunito (gövde), OFL | Kullanıcı kararı (2026-12-08). Tuvaldeki metinler kullanıldıkça `content.py` §11'e anahtar olarak eklenir. |
| Oyun adı | Majimon (`ui.menu.title`) | Kullanıcı kararı (2026-12-08). |
| Sayı türü | 64-bit float + int; BigNumber yok | F999'da en büyük değer ~10^105 < 10^308. |
| Görsel üretim sırası | Önce basit şekiller (yer tutucu); pixel art oynanış kesinleşince eklenir (§13) | 100'den fazla yaratık; oynanış değişirse çizimler boşa gitmesin. |
| Fusion Reserve | Gelirin payı kumbaraya ayrılır; otomatik alım kalanı harcar; Fusion ücreti önce kumbaradan ödenir (uygulama, 8 Aralık 2026) | "MonCoin'in %X'ini ayır" ifadesi bakiyeye uygulanınca her alımda yeniden hesaplanıp birikmeyi engeller; gelir payı ise Fusion ücretine doğru düzenli birikir. |
| Auto-Fusion Favorite ve sim | Oyunda Auto-Fusion yalnızca favori tarifleri üretir; sim (ve test `force` kipi) tüm tarifleri §5.4 sırasıyla üretir | Sim oyuncusu koleksiyonu kendisi tamamlar; oyuncu favori seçerek hangi tariflerin otomatik yapılacağını belirler. |
| Node şablonu seçimi | Node ekranında seçilen şablon yuvası profile yazılır; Auto-Node Architect her run sonunda o yuvayı (respec olmadan) en ucuzdan doldurur | Architect'in hangi şablonu kullanacağı tek tıkla, ayrı bir ayar olmadan belirlenir. |
| F999 sonrası akış | Final sahnesi → Ascension Paneli (uygulama, 8 Aralık 2026) | Oyuncu Endless'ın tamamlandığını ve ilerlemesini aynı yerde görür; oradan Revive ile Endless'ta oynamaya devam eder. |
| Endless görsel paleti | Bölge renkleri Endless'ta "Eternal" morunu (%45) karışık alır (uygulama) | Sanat gelene kadar Endless bölgeleri Act bölgelerinden ayırt edilsin (§8.1). |
| Başarım sayaçları | `classes_evolved` = şimdiye dek en az bir kez Evolve edilen farklı sınıf sayısı (kalıcı); `run_class_units` = bir run'da tek sınıftan satın alınan birim (Evolve'da harcananlar dahil); `floor_reached` ve `best_run_blitz_floors` canlı run'ı da okur (uygulama, 8 Aralık 2026) | Evolve birimleri tükettiği için "sahadaki birim" 100'e nadiren ulaşır; satın alınan birim oyuncunun emeğini ölçer. Kat başarımı run bitmeden açılır. |
| Başarım denetimi | Oyun olaylarından sonra karede bir kez; Steam yoksa başarımlar yalnızca profilde tutulur ve Steam geldiğinde hepsi yeniden gönderilir | Steam'siz (itch, geliştirme) sürümde de başarımlar kaybolmaz. |
| Geliştirici menüsü | F12, yalnızca debug sürümde; düğme metinleri sabit İngilizce (§14.6 istisnası) | Yayın sürümünde hiç görünmez; oyun metni değildir. |

## 19. Üretim Yol Haritası ve Sürüm Geçmişi

### 19.1. Üretim Aşamaları

| Faz | Kapsam ve Teslimatlar | Başarı Kriteri (Çıkış Kapısı) |
|---|---|---|
| Faz 1: Çekirdek Prototip | 2D Top-Down sahne, Mouse Attack, 1 Bölge, 5 Monster, NajiMon + 2 Element, MonCoin/NodeCoin, temel Node Ağacı ve Revive döngüsü. | İlk 15 dakikalık oynanış döngüsünün akıcı ve tatmin edici olması; Runs-to-Afford testinin 1–3 run aralığında oturması. |
| Faz 2: Vertical Slice / Demo | İlk 3 Bölge (F1–30), 4 Element + Evolve mekaniği, Öz Birikimi (x1→x10), ilk 20 Roguelite Kartı, temel VFX/SFX, Steam Next Fest Demo paketi. | Dış test oyuncularından ortalama 45+ dk demo oynama süresi ve anlaşılır FTUE geri bildirimi. |
| Faz 3: Act 1 Tamamlanması | Tüm 10 Act 1 Bölgesi (F1–100), 50 Monster, 9 Temel Majimon + 9 Evolve, 78 Normal Node, 42 Kart havuzu, Act 1 dergi sayfası ara sahneleri. | F1'den F100 Boss'una kadar kesintisiz, Respec/Build stratejisi gerektiren dengeli Act 1 deneyimi. |
| Faz 4: Act 2, Fusion ve Rebirth | 10 Act 2 Şehri (F101–200), 50 Monster, 28 Fusion + 3'lü Birleşim Masası + Collection/Favori, 17 Rebirth Node, F200 Finali ve Endless Mode (201+). | 1.–10. Rebirth temposunun Excel modeliyle doğrulanması, otomasyon Node'larının geç-oyun yorgunluğunu sıfırlaması. |
| Faz 5: Polish & Steam Çıkışı | Tüm pixel art & ses cilası, performans/pooling stres testi (F200+), İngilizce metin redaksiyonu (oyun yalnızca İngilizce, §0.2), Steam Cloud & Başarımlar, kapalı beta denge turu. | 60 FPS hedefi, sıfır kritik kayıt/denge hatası ve Steam mağaza yayınına hazır sürüm. |

**v2.0 eki:** her aşamanın çıkış kapısına §15.6'daki ilgili kabul testleri eklenir:

- **Faz 1:** testler 1–4 ve 10.
- **Faz 2:** testler 7–9.
- **Faz 4:** testler 5–6.

"Runs-to-Afford 1–3" ölçütünün yerini §1.4'teki akış kuralları alır. Faz 4'teki "17 Rebirth Node" = 16 RC Node + Crown of Eternity; ağaç bitince tekrarlanabilir Eternal Power açılır (§7.3–§7.4).

### 19.2. Çıkış Sonrası Genişletme

Veri odaklı mimari sayesinde çıkış sonrası şu içerikler ana sistemi bozmadan eklenebilir:

- **Tier 2 ve Tier 3 Evolve Katmanları:** Her element sınıfı için ileri evrim basamakları.
- **Yeni Element Sınıfları:** 8'li temel element setine ek yeni sınıflar ve buna bağlı genişleyen Fusion tarifleri.
- **Zorluk / Ascension Katmanları:** Endless Mode oyuncuları için ek kurallar ve prestij ödülleri sunan isteğe bağlı zorluk basamakları.

### 19.3. Belge Sürüm Geçmişi

| Sürüm | Tarih | Değişiklik Özeti |
|---|---|---|
| 0.1 | Aralık 2026 | İlk planlama (RTF taslağı): temel mekanikler, 8 element, 20 bölge, 100 yaratık, 28 Fusion, Node ağacı iskeleti. |
| 0.2 | Aralık 2026 | 42 kartlık havuz ve Majimon_Sayisal_Denge_Modeli.xlsx. |
| 1.0 | Aralık 2026 | 13 bölümlük GDD formatı; UI/UX, FTUE, Sanat/Ses, Teknik, Yol Haritası. |
| 2.0 (Final) | 7 Aralık 2026 | Tek veri kaynağı (content.py) → GDD, Excel ve Godot JSON. Oyuncu güç eğrisi, simülatörle kalibre edilmiş Node fiyatları ve akış kuralları. v1 incelemesinin 36 maddesi çözüldü. Momentum Climb (Revive her zaman F1'den; Rekor Boss, Boss Pass, Blitz, Trail Memory), Prolog, kart teklif algoritması, Boss kuralları, Rebirth/Endless (Eternal Ascension, F999), kayıt şeması ve Godot uygulama rehberi eklendi. Oyun dili İngilizce olarak sabitlendi: İngilizce metin kataloğu (§21), terim sözlüğü (§0.2) ve 31 başarım eklendi. |

## 20. Kaynaklar

| Konu | Kaynak | Bu belgede kullanıldığı yer |
|---|---|---|
| Idle oyun matematiği (üretici/maliyet eğrileri) | Anthony Pecorella, "The Math of Idle Games, Part I" — https://www.gamedeveloper.com/design/the-math-of-idle-games-part-i | Geometrik fiyat ve gelir, koşu içi açık (§5.5) |
| Idle oyun matematiği (türevler, büyüme oranları) | Pecorella, Part II — https://www.gamedeveloper.com/disciplines/the-math-of-idle-games-part-ii | Upgrade eğrisi seçimi (§5.2) |
| Prestige matematiği | Pecorella, Part III — https://www.gamedeveloper.com/design/the-math-of-idle-games-part-iii | Rebirth çarpanları, eski rekora dönüş süresi (§7, §16.4) |
| Idle ilerleme konuşması | "Quest for Progress: The Math and Design of Idle Games", GDC Europe 2016 — https://www.gdcvault.com/play/1023863 | Prestige döngüsü temposu |
| Roguelite kart teklifi ve metrikler | Slay the Spire wiki, Mechanics — https://slaythespire.wiki.gg/wiki/Mechanics ; Anthony Giovannetti, "Slay the Spire: Metrics Driven Design and Balance" (GDC 2019) | Teklif, seçim ve kazanma oranlarının ayrı izlenmesi (§9.3, §15.6) |
| Durum etkileri | Slay the Spire wiki, Status — https://slaythespire.wiki.gg/wiki/Status | Etki süresi ve yığın kuralları (§3.8) |
| Godot kayıt sistemi | GDQuest, "Save game in Godot 4" — https://www.gdquest.com/library/save_game_godot4 ; GDQuest kayıt sistemleri özeti — https://www.gdquest.com/library/cheatsheet_save_systems/ | JSON kayıt, atomik yazma, sürüm göçü (§14.3) |
| Godot pixel art kurulumu | GDQuest, "Pixel art setup in Godot 4" — https://www.gdquest.com/library/pixel_art_setup_godot4/ | 640×360 dünya katmanı, Nearest filtre (§13.1) |
| Godot çoklu çözünürlük | Godot Docs, "Multiple resolutions" — https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html | `canvas_items` stretch ile pürüzsüz arayüz, SubViewport'ta pixel dünya (§13.1) |
| Arayüz yazı tipleri | Fredoka — https://fonts.google.com/specimen/Fredoka ; Nunito — https://fonts.google.com/specimen/Nunito (ikisi de SIL OFL) | Modern arayüz stili (§12.2.1) |
| Godot object pooling | https://uhiyama-lab.com/en/notes/godot/godot-object-pooling-basics/ | Havuz boyutları (§14.5) |
| Steam entegrasyonu | GodotSteam (GDExtension) — https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/ | Steam Cloud ve başarımlar (§14.6) |
| Sayısal hassasiyet | Microsoft, Excel'de kayan nokta hassasiyeti (15 anlamlı basamak); IEEE 754 double (~1.8 × 10^308) | Float/int kuralı (§14.4) |
| Proje içi kaynaklar | Majimon GDD v1.0 (docx), Majimon_Sayisal_Denge_Modeli.xlsx, "GDD ve sayısal denge incelemesi" (7 Aralık 2026, 9 s.) | v1 metinleri ve §17 |

## 21. Ek: Oyun İçi İngilizce Metin Kataloğu

Oyunda görünen metinlerin tamamı İngilizcedir ve `godot_data/i18n/strings.csv` dosyasından okunur (§0.2, §14.6). Bu bölüm o dosyanın okunabilir özetidir ve aynı kaynaktan (`content.py`) üretilir. `{ad}` biçimindeki parçalar çalışma zamanında doldurulur. Sınıf, Fusion, bölge ve canavar adları zaten İngilizcedir; ilgili tablolarda (§4, §10) oldukları gibi kullanılır.

### 21.1. Arayüz Metinleri (`ui.*`, 262 anahtar)

| Anahtar | Oyundaki metin (EN) |
|---|---|
| `ui.menu.title` | Majimon |
| `ui.menu.subtitle` | Elemental Fusion Roguelite |
| `ui.menu.revive` | Revive |
| `ui.menu.settings` | Settings |
| `ui.menu.profile` | Profile |
| `ui.menu.hero_name` | Hero Name |
| `ui.menu.quit` | Quit |
| `ui.menu.best_floor` | Best Floor |
| `ui.menu.record_boss` | Record Boss |
| `ui.menu.rebirth` | Rebirth |
| `ui.menu.achievements` | Achievements |
| `ui.menu.hint` | Enter = Revive |
| `ui.menu.continue` | Continue |
| `ui.menu.continue_floor` | Floor {floor} resumes from its first wave |
| `ui.menu.hint_continue` | Enter = Continue |
| `ui.menu.choose_profile` | Choose a Profile |
| `ui.menu.slot` | Profile {n} |
| `ui.menu.slot_empty` | Empty — a new journey |
| `ui.menu.slot_info` | Best Floor {floor} · Runs {runs} |
| `ui.menu.slot_in_run` | Run in progress |
| `ui.menu.slot_active` | Active |
| `ui.currency.moncoin` | MonCoin |
| `ui.currency.nodecoin` | NodeCoin |
| `ui.currency.mutatecoin` | MutateCoin |
| `ui.currency.rebirthcoin` | Rebirth Coin |
| `ui.hud.floor` | Floor {floor} |
| `ui.hud.wave` | Wave {wave}/{waves} |
| `ui.hud.hp` | HP {hp}/{max_hp} |
| `ui.hud.regen` | +{value}/s |
| `ui.hud.armor` | Armor {value}% |
| `ui.hud.wave_rage` | WAVE RAGE |
| `ui.hud.boss_rage` | BOSS RAGE |
| `ui.hud.boss_phase` | Phase 2! The Boss attacks faster. |
| `ui.hud.continuous_wave` | Continuous Wave |
| `ui.hud.retreat` | Retreat |
| `ui.hud.paused` | Paused |
| `ui.pause.resume` | Resume |
| `ui.pause.retreat_note` | ends the run |
| `ui.pause.quit_note` | Quitting mid-run resumes from the start of this floor. |
| `ui.tab.upgrade` | Upgrade |
| `ui.tab.majimon` | MajiMon |
| `ui.tab.fusion` | Fusion |
| `ui.tab.locked` | ??? |
| `ui.buy.x1` | x1 |
| `ui.buy.x10` | x10 |
| `ui.buy.max` | Max |
| `ui.buy.cost` | Cost: {cost} |
| `ui.buy.level` | Lv {level} |
| `ui.buy.detail_dmg` | Lv {level} · dmg ×{mult} |
| `ui.buy.detail_hp` | Lv {level} · HP ×{mult} |
| `ui.buy.capped` | Max Level |
| `ui.majimon.owned` | Owned: {count} |
| `ui.majimon.evolve` | Evolve |
| `ui.majimon.evolve_ready` | Evolve ready! |
| `ui.majimon.army` | Army {count} |
| `ui.majimon.only_unlocked` | Only unlocked classes |
| `ui.majimon.buy` | Buy · {cost} |
| `ui.majimon.evolve_progress` | Evolve {have}/{req} |
| `ui.majimon.evolve_cost` | Evolve · {cost} |
| `ui.majimon.on_field` | {form} ★{stars} on the field |
| `ui.majimon.evolved` | {form} evolved! ★{stars} |
| `ui.majimon.focus` | Focus |
| `ui.majimon.spread` | Spread |
| `ui.majimon.target_tip` | Focus: the whole volley hits one enemy. Spread: the bolts split across nearby enemies. Click to switch. |
| `ui.upgrade.power` | Majimon Power |
| `ui.upgrade.passives` | Passives |
| `ui.buy.detail_passive` | Lv {level} · power ×{mult} |
| `ui.fusion.inventory` | Inventory |
| `ui.fusion.table` | Fusion Table |
| `ui.fusion.collection` | Collection |
| `ui.fusion.favorites` | Favorites |
| `ui.fusion.fuse` | Fuse |
| `ui.fusion.missing` | Missing: {items} |
| `ui.fusion.fee` | Fee: {cost} MonCoin |
| `ui.fusion.reserve` | Fusion Reserve |
| `ui.fusion.reserve_tip` | Auto-buy keeps {pct}% of MonCoin for Fusion fees. |
| `ui.fusion.exclude` | Excluded Classes |
| `ui.fusion.exclude_tip` | Auto-buy never buys or evolves these classes. |
| `ui.fusion.ready` | Ready |
| `ui.fusion.unknown` | ??? |
| `ui.fusion.undiscovered` | Undiscovered recipe |
| `ui.fusion.pick` | Pick NovajiMon and two Evolved Majimon. |
| `ui.fusion.discovered` | Discovered {count}/{total} |
| `ui.fusion.favorite_tip` | Click a discovered recipe to add it to Favorites. |
| `ui.fusion.no_favorites` | No favourites yet. Add them in the Collection. |
| `ui.fusion.auto` | Auto-Fusion Favorite |
| `ui.fusion.auto_tip` | Fuses favourites when stars and MonCoin are ready. |
| `ui.fusion.more` | +{count} |
| `ui.fusion.made` | {name} ★{stars} |
| `ui.card.title` | Choose a Card |
| `ui.card.reroll` | Reroll ({count}) |
| `ui.card.double` | Double Card! Choose one more. |
| `ui.card.select` | Select Card |
| `ui.card.waiting` | {count} waiting |
| `ui.card.milestone` | Floor {floor} reward |
| `ui.card.later` | Later |
| `ui.card.max_stack` | Stack {stack}/{max} |
| `ui.card.auto_picked` | Auto-picked: {card} |
| `ui.card.paused` | game paused |
| `ui.card.waiting_list` | {count} waiting: {floors} |
| `ui.card.floor` | Floor {floor} |
| `ui.card.key` | Key {n} |
| `ui.card.later_hint` | Later keeps your cards waiting in Select Card. |
| `ui.card.empty` | No card can be offered right now. |
| `ui.auto.buy` | Auto-buy |
| `ui.auto.pick` | Auto-pick |
| `ui.auto.upgrades` | Upgrades |
| `ui.auto.units` | Majimon |
| `ui.auto.cards` | Cards |
| `ui.auto.upgrades_tip` | Buys Realm Upgrades, cheapest first. |
| `ui.auto.units_tip` | Buys and evolves Majimon. Skips Excluded Classes. |
| `ui.auto.cards_tip` | Takes the highest-rarity card for you. |
| `ui.auto.locked` | Unlock: {node} |
| `ui.cutscene.skip` | Skip |
| `ui.cutscene.prologue` | Prologue |
| `ui.cutscene.act1` | Act 1 Complete |
| `ui.cutscene.finale` | Finale |
| `ui.cutscene.eternity` | Eternity |
| `ui.cutscene.next` | Click or Space = next |
| `ui.summary.title` | Run Summary |
| `ui.summary.floor_reached` | Floor Reached |
| `ui.summary.kills` | Monsters Defeated |
| `ui.summary.nodecoin` | NodeCoin Earned |
| `ui.summary.mutatecoin` | MutateCoin Earned |
| `ui.summary.rebirthcoin` | Rebirth Coin Earned |
| `ui.summary.ascension` | Ascension Earned |
| `ui.summary.time` | Run Time |
| `ui.summary.cause` | Cause: {cause} |
| `ui.summary.cause_death` | The Hero fell |
| `ui.summary.cause_retreat` | Retreated |
| `ui.summary.cards_unpicked` | Cards left unpicked: {count} |
| `ui.summary.affordable` | You can afford {count} new Nodes. |
| `ui.summary.upgrade` | Upgrade |
| `ui.summary.revive` | Revive |
| `ui.nodes.title` | Node Tree |
| `ui.nodes.respec` | Respec (Free) |
| `ui.nodes.respec_confirm` | Refund all Nodes except the Root? |
| `ui.nodes.template` | Template {n} |
| `ui.nodes.template_save` | Save Template |
| `ui.nodes.template_load` | Load Template |
| `ui.nodes.rebirth_tree` | Rebirth Tree |
| `ui.nodes.endless` | Endless |
| `ui.nodes.template_auto` | Auto-Node Architect buys Template {n} after each run. |
| `ui.nodes.sealed` | Sealed |
| `ui.nodes.level` | Lv {level}/{max} |
| `ui.nodes.cost` | Cost: {cost} |
| `ui.nodes.locked` | Requires {node} |
| `ui.nodes.buy` | Buy · {cost} |
| `ui.nodes.next` | Next: Lv {level} |
| `ui.nodes.then` | Then: Lv {level} |
| `ui.nodes.maxed` | Max level |
| `ui.nodes.hint` | Drag to pan · wheel to zoom |
| `ui.nodes.legend_owned` | Owned |
| `ui.nodes.legend_affordable` | Affordable |
| `ui.nodes.legend_locked` | Locked |
| `ui.nodes.branch.root` | Root |
| `ui.nodes.branch.naji` | NajiMon trunk |
| `ui.nodes.branch.health` | Health branch |
| `ui.nodes.branch.attack` | Attack branch |
| `ui.nodes.branch.utility` | Utility branch |
| `ui.nodes.branch.chance` | Chance branch |
| `ui.climb.blitz` | BLITZ |
| `ui.climb.cruise` | CRUISE |
| `ui.climb.frontier` | New Ground |
| `ui.climb.record_boss` | Record Boss: Floor {floor} |
| `ui.climb.boss_pass` | Boss Pass: Floor {floor} cleared |
| `ui.climb.blitz_ended` | Blitz ended: the army needs to catch up |
| `ui.climb.blitz_progress` | Floor {floor} → {to} |
| `ui.rebirth.title` | Rebirth |
| `ui.rebirth.gain` | Gain {rc} Rebirth Coin |
| `ui.rebirth.multipliers` | MonCoin x{mc} · NodeCoin x{nc} |
| `ui.rebirth.resets` | Resets |
| `ui.rebirth.resets_list` | Node Tree, NodeCoin, MutateCoin, Record Boss |
| `ui.rebirth.keeps` | Keeps |
| `ui.rebirth.keeps_list` | Rebirth Tree, Rebirth Coin, Fusion Collection |
| `ui.rebirth.confirm` | Rebirth |
| `ui.rebirth.later` | Later |
| `ui.rebirth.gate_defeated` | Floor {floor} Gate Boss defeated |
| `ui.rebirth.done` | Rebirth {count} complete |
| `ui.rebirth.current` | Rebirth {count} |
| `ui.rebirth.next_gate` | Next gate: Floor {floor} |
| `ui.rebirth.balance` | {rc} Rebirth Coin |
| `ui.rebirth.spend_hint` | Spend Rebirth Coin in the Rebirth Tree. |
| `ui.rebirth.continue` | Continue |
| `ui.rebirth.first_required` | The first buy is required |
| `ui.rebirth.tree_note` | 16 RC Nodes + Crown of Eternity + Eternal Power |
| `ui.rebirth.path.automation` | Automation |
| `ui.rebirth.path.economy` | Economy |
| `ui.rebirth.path.power` | Fusion & Power |
| `ui.rebirth.buy` | Buy · {cost} RC |
| `ui.rebirth.owned` | Owned |
| `ui.rebirth.needs_relic` | Opens with the Aurelia Sovereign Relic. |
| `ui.rebirth.needs_tree` | Opens when every RC Node is owned. |
| `ui.rebirth.select` | Select a Node to see what it does. |
| `ui.endless.ascension` | Eternal Ascension {level} |
| `ui.endless.shift` | Enemies are {floors} floors weaker |
| `ui.endless.record` | Record: Floor {floor} |
| `ui.endless.eternal_power` | Eternal Power {level} |
| `ui.endless.shift_title` | Enemy shift |
| `ui.endless.thresholds` | {count} thresholds earned |
| `ui.endless.eternal_bonus` | +{dmg}% damage · +{hp}% Max HP |
| `ui.endless.eternal_none` | Opens when every RC Node is owned |
| `ui.endless.progress` | Progress F{from} → F{to} |
| `ui.endless.record_short` | Record F{floor} |
| `ui.endless.boss` | F{floor} Boss |
| `ui.endless.milestone` | F{floor} Milestone |
| `ui.endless.final` | F{floor} Final Boss |
| `ui.endless.rc_earned` | RC earned |
| `ui.endless.next` | Next |
| `ui.endless.band` | Bosses from Floor {floor} up add Ascension; it grows when the run ends. |
| `ui.endless.complete` | Eternity Complete |
| `ui.achievement.unlocked` | Achievement Unlocked |
| `ui.settings.title` | Settings |
| `ui.settings.display` | Display |
| `ui.settings.audio` | Audio |
| `ui.settings.controls` | Controls |
| `ui.settings.window_mode` | Window Mode |
| `ui.settings.saved` | Changes save automatically |
| `ui.settings.rebind` | Press a key… |
| `ui.settings.reset_keys` | Reset to Default |
| `ui.settings.key_fixed` | Esc always opens Settings. |
| `ui.settings.dmg_numbers` | Damage Numbers |
| `ui.settings.vfx` | VFX Intensity |
| `ui.settings.numbers` | Number Format |
| `ui.settings.skip_seen` | Auto-skip Seen Cutscenes |
| `ui.settings.audio_master` | Master Volume |
| `ui.settings.audio_music` | Music |
| `ui.settings.audio_sfx` | Sound Effects |
| `ui.opt.all` | All |
| `ui.opt.crits_only` | Crits Only |
| `ui.opt.off` | Off |
| `ui.opt.on` | On |
| `ui.opt.full` | Full |
| `ui.opt.balanced` | Balanced |
| `ui.opt.minimal` | Minimal |
| `ui.opt.short` | Short (1.25M) |
| `ui.opt.scientific` | Scientific (1.25e6) |
| `ui.opt.fullscreen` | Fullscreen |
| `ui.opt.windowed` | Windowed |
| `ui.key.tab_upgrade` | Upgrade Tab |
| `ui.key.tab_majimon` | MajiMon Tab |
| `ui.key.tab_fusion` | Fusion Tab |
| `ui.key.pause` | Pause |
| `ui.key.continuous_wave` | Continuous Wave |
| `ui.key.revive` | Revive |
| `ui.key.select_card` | Select Card |
| `ui.key.settings` | Settings |
| `ui.hint.click` | Click monsters to attack! |
| `ui.hint.awakening` | Spend NodeCoin to awaken your first MajiMon. |
| `ui.hint.buy_majimon` | Buy NajiMon. They fight at your side. |
| `ui.hint.upgrades` | Upgrades make you stronger for this run. |
| `ui.hint.card_ready` | A card is ready! Open Select Card whenever you like. |
| `ui.hint.mutatecoin` | Region Bosses drop MutateCoin. Use it on special Nodes. |
| `ui.hint.boss_pass` | Bosses you have beaten step aside. Their rewards are still yours. |
| `ui.hint.blitz` | Blitz! Cleared floors rush in all at once. |
| `ui.hint.evolve` | Your Majimon is ready to Evolve! |
| `ui.hint.fusion` | Combine NovajiMon with two Evolved Majimon. |
| `ui.common.confirm` | Confirm |
| `ui.common.cancel` | Cancel |
| `ui.common.back` | Back |
| `ui.common.close` | Close |
| `ui.common.saving` | Saving... |

### 21.2. Hikâye Altyazıları (`story.*`, 18 anahtar)

| Anahtar | Oyundaki metin (EN) |
|---|---|
| `story.prologue.title` | Realm Collapse |
| `story.prologue.proclamation` | The monsters can no longer be controlled. The Capital cannot protect the outer settlements. Everyone must now take responsibility for their own fate. |
| `story.prologue.wake` | You wake in Hearthwood Square. A small light hovers at your side: LunaMon. |
| `story.prologue.awakening` | LunaMon points to the glowing Node. Awaken your first MajiMon. |
| `story.region.enter` | {region} |
| `story.act1_end.title` | Hearthwood Stands |
| `story.act1_end.line1` | The village is saved, but smoke rises on every horizon. |
| `story.act1_end.line2` | Every city of the Realm is under siege. The journey is not over. |
| `story.city_gate.line` | The gates of {city} open. Its people are still fighting. |
| `story.capital.title` | Aurelia Capital |
| `story.capital.line` | No ruins. No siege. People and monsters walk the marble avenues in perfect peace. |
| `story.finale.title` | The Grand Chancellor |
| `story.finale.line` | The power behind the invasion was the Capital's own ruler all along. |
| `story.finale.relic` | The Aurelia Sovereign Relic falls. A Crown awaits. |
| `story.endless.title` | Endless Realm |
| `story.endless.line` | The regions return, touched by an eternal light. |
| `story.eternity.title` | Eternity Complete |
| `story.eternity.line` | Floor 999 falls silent. The Realm is at peace, for now. |

### 21.3. Node Açıklamaları (`node.<id>.desc`)

| Node | Açıklama (EN) |
|---|---|
| MajiMon Awakening | Unlocks NajiMon; reveals the 4 main branches. |
| NajiMon Mastery I | NajiMon/NovajiMon damage +20%, attack speed +5% per level. |
| NajiMon Mastery II | NajiMon/NovajiMon damage +40%, attack speed +8% per level. |
| NovajiMon Evolve | Unlocks NajiMon → NovajiMon evolution. |
| Vitality I | Hero Max HP +20% per level. |
| Regeneration I | Regenerate 0.4% Max HP/s per level (cap 10%/s). |
| Recruiter I | Majimon unit price -3% per level. |
| Unlock: WajiMon | Unlocks the WajiMon class. |
| Regeneration II | All Health Regen +25% per level (multiplicative). |
| Vitality II | Hero Max HP +35% per level. |
| WajiMon Passive | Activates the WajiMon Health Regen passive. |
| Unlock: LiajiMon | Unlocks the LiajiMon class. |
| Recruiter II | Majimon unit price -4% per level. |
| Evolve: TsujiMon | Unlocks WajiMon → TsujiMon evolution. |
| LiajiMon Passive | Activates the LiajiMon Max HP passive. |
| Vitality III | Hero Max HP +50% per level. |
| Evolve: VerjiMon | Unlocks LiajiMon → VerjiMon evolution. |
| Second Wind | Once per run, survive lethal damage at 30% HP. |
| Vitality IV | Hero Max HP +80% per level. |
| Recruiter III | Majimon unit price -5% per level. |
| Sharp Click I | Mouse Attack damage +25% per level. |
| Auto-Strike | Automatically strikes under the cursor; no clicking needed. |
| Swift Strike I | Mouse and all Majimon Attack Speed +10% per level. |
| Unlock: FajiMon | Unlocks the FajiMon class. |
| Sharp Click II | Mouse Attack damage +40% per level. |
| Majimon Might I | All Majimon basic and skill damage +25% per level. |
| FajiMon Passive | Activates the FajiMon Attack % passive. |
| Backline Focus | 1 / 2 / 3 chosen Majimon classes may target ranged back-row enemies directly. |
| Majimon Might II | All Majimon damage +45% per level. |
| Evolve: InfajiMon | Unlocks FajiMon → InfajiMon evolution. |
| Unlock: AajiMon | Unlocks the AajiMon class. |
| Swift Strike II | Mouse and all Majimon Attack Speed +15% per level. |
| Skill Haste I | Majimon skill cooldown -5% per level. |
| AajiMon Passive | Activates the AajiMon Attack Speed % passive. |
| Majimon Might III | All Majimon damage +75% per level. |
| Evolve: HurjiMon | Unlocks AajiMon → HurjiMon evolution. |
| Skill Haste II | Skill cooldown -6% per level (total cap -55%). |
| Coin Gain I | MonCoin gain +20% per level. |
| Armor I | Hero Armor +3 points (3% damage reduction) per level (cap 80%). |
| Wave Density I | Enemy slots per wave +1 per level. |
| Blast Radius I | Mouse Attack area +15% per level. |
| Auto-Upgrade | Automatically buys Realm Upgrades cheapest-first while MonCoin allows (toggle). |
| Coin Gain II | MonCoin gain +35% per level. |
| Unlock: EajiMon | Unlocks the EajiMon class. |
| Upgrade Cap I | Realm Upgrade max level +16 per level (20 → 100). |
| Node Harvester I | NodeCoin gain +20% per level. |
| EajiMon Passive | Activates the EajiMon Armor passive. |
| Blitz Path I | Blitz: floors up to 40 / 30 / 20 below your Record Boss arrive all at once (no Boss, fast transitions). |
| Continuous Wave | Wave gap 2.0 s → 0.5 s (toggle in Realm). |
| Evolve: QuajiMon | Unlocks EajiMon → QuajiMon evolution. |
| Unlock: VajiMon | Unlocks the VajiMon class. |
| Wave Rush | Enemy walk speed +12% per level (faster farming). |
| Node Harvester II | NodeCoin gain +35% per level. |
| VajiMon Passive | Activates the VajiMon Mouse Attack Area passive. |
| Merge Mastery | Units needed to Evolve -1 per level (10 → 5). Evolved power scales with units spent. |
| Coin Gain III | MonCoin gain +60% per level. |
| Evolve: SinjiMon | Unlocks VajiMon → SinjiMon evolution. |
| Blitz Path II | Blitz reaches 15 / 10 floors below your Record Boss. |
| Fusion Synergy | Power transferred into Fusions +5% per level (100% → 125%). Sealed during Act 1. |
| Upgrade Cap II | Realm Upgrade max level +30 per level (100 → 250). In Endless the cap stretches +1 per floor. |
| Crit Chance I | Mouse and all Majimon Crit Chance +2% per level. |
| Crit Power I | Crit Damage multiplier +0.15x per level (x1.50 → x2.25 at max level). |
| Card Luck I | Card rarity weights: Common -3, Uncommon +1, Rare +2 per level. |
| Unlock: LajiMon | Unlocks the LajiMon class. |
| Lucky Drop I | 5% chance per level for a kill to drop 2x MonCoin & NodeCoin. |
| Card Reroll | 1 / 2 / 3 free rerolls per card offer. |
| Auto-Pick Cards | When a card right arrives, the highest-rarity card in the offer is taken without opening the picker (ties: leftmost; no rerolls). Toggle it in the Realm Auto bar. |
| LajiMon Passive | Activates the LajiMon Crit Chance passive. |
| Crit Chance II | Crit Chance +3% per level (total cap 100%). |
| Trail Memory | Cleared floors (up to your Record Boss, outside Blitz) have 6% fewer waves per level (10 → 7). Floor MonCoin and NodeCoin totals stay the same. |
| Evolve: RadjiMon | Unlocks LajiMon → RadjiMon evolution. |
| Unlock: DajiMon | Unlocks the DajiMon class. |
| Crit Power II | Crit Damage +0.35x per level. |
| Card Choice +1 | Card offers show 4 cards instead of 3. |
| DajiMon Passive | Activates the DajiMon Crit Damage passive. |
| Crit Power III | Crit Damage +0.75x per level. |
| Card Luck II | Card rarity weights: Common -3, Uncommon -1.6, Rare +0.4, Epic +2.2, Legendary +1.6, Mythic +0.4 per level. |
| Evolve: ReajiMon | Unlocks DajiMon → ReajiMon evolution. |
| Double Card | 20% chance to pick a 2nd card from the same offer after a boss. |

### 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`)

| Rebirth Node | Açıklama (EN) |
|---|---|
| Elemental Fusion (Root) | Unlocks the Fusion tab, the 3-slot Fusion Table and the Fusion Collection. Mandatory first pick. |
| Auto-Recruit Majimon | Automatically buys unlocked Majimon while MonCoin allows (follows spend priority). |
| Auto-Evolve | Automatically evolves Majimon that reach the required count. |
| Swift Return | Blitz reaches 2 floors further (at least 3 Cruise floors remain) and Blitz enemies arrive 50% faster. |
| Auto-Fusion Favorite | Auto-fuses favourite recipes when stars and MonCoin are ready. |
| Auto-Node Architect | At run end, auto-buys the selected Node Template cheapest-first. |
| Mutate Abundance I | Each Region Boss first kill drops 2 MutateCoin instead of 1. |
| Remembered Path | After Rebirth, Bosses up to 50 floors below the gate you just cleared count as defeated (Record Boss R1: F50, R5: F90, R10: F140); Boss Pass skips them and their MutateCoin is granted at once. |
| Mutate Abundance II | Each Region Boss first kill drops 3 MutateCoin; +2 MutateCoin at the start of each Rebirth. |
| Node Overflow | NodeCoin floor growth base 1.18 → 1.19 (~x2.3 at F100, ~x5.3 at F200). |
| Keep Merge Mastery | Merge Mastery levels are kept through Rebirth. |
| Star Resonance | Each Evolved/Fusion unit gains +25% damage per weighted star (a Fusion star counts as 3; additive). |
| Twin Evolution | 25% chance to gain +2 stars instead of +1 when evolving (bonus star carries the same unit power). |
| Fusion Overdrive | Fusion power transfer +30% (up to 155% with Synergy). |
| Passive Mastery | Passive stacking coefficient per distinct Fusion type becomes 1.5 instead of 1. |
| Mythic Awakening | Mythic card weight x2; adds Sovereign's Decree and Cataclysmic Convergence to the pool. |
| Crown of Eternity | Unlocked with the Aurelia Sovereign Relic from the F200 boss; starts Endless Mode (F201–F999). |
| Eternal Power | Opens after all RC nodes are owned. Each purchase: all damage +10% and Max HP +10% (unlimited, additive). |

### 21.5. Kart Açıklamaları (`card.<id>.desc`)

| Kart | Nadirlik | Açıklama (EN) |
|---|---|---|
| Sharpened Focus | Common | Mouse Attack damage +20% |
| Iron Will | Common | Hero Max HP +20% |
| Stone Skin | Common | Hero Armor +4 points (capped) |
| Quick Hands | Common | Mouse & Majimon Attack Speed +12% |
| Keen Eye | Common | Mouse & Majimon Crit Chance +6% |
| Brutal Impact | Common | Crit Damage +0.30x |
| Wide Sweep | Common | Mouse Attack area +18% |
| Copper Rush | Common | MonCoin gain +25% this run |
| Commander's Banner | Uncommon | All Majimon damage +25% |
| Vital Surge | Uncommon | Max HP +25% and Health Regen +15% |
| Arcane Tempo | Uncommon | Majimon skill cooldown -10% (capped) |
| Lethal Precision | Uncommon | Crit Chance +8% and Crit Damage +0.40x |
| Giant Slayer | Uncommon | All damage vs Region Bosses +35% |
| Shockwave Click | Uncommon | Mouse Attack +25% and Mouse area +20% |
| Node Magnet | Uncommon | NodeCoin gain +20% this run |
| Fortified Line | Uncommon | Armor +5 points and -10% damage from ranged enemies |
| Chain Strike | Rare | Every 5th Mouse strike chains to 3 nearby enemies for 100% Mouse damage |
| Chilling Field | Rare | Enemies within 120 px in front of the hero are slowed 25% (+10% area per stack) |
| Vampiric Harvest | Rare | Every 10 kills heals 2% Max HP |
| Backline Hunter | Rare | Mouse deals +60% damage to ranged back-row enemies |
| Executioner's Mark | Rare | +50% damage from all sources to enemies below 30% HP |
| Skill Echo | Rare | Majimon skills have 20% chance to recast at 50% power |
| Golden Crit | Rare | Kills by critical hits drop +15% MonCoin |
| Kinetic Burst | Rare | NajiMon/NovajiMon crits release a 50%-damage knockback ripple |
| Wildfire Spread | Epic | Burn damage +45%; burning enemies spread fire to 2 nearby on death |
| Riptide Surge | Epic | Soak slow +20%; slowed enemies take +25% damage |
| Tremor Echo | Epic | Poison stacks build 2x faster; stuns end with a poison wave |
| Tailwind Barrage | Epic | Pierce shots gain +10% per enemy pierced; Pull radius +25% |
| Blinding Radiance | Epic | Mark multiplier +25%; +15% Crit Chance vs marked enemies |
| Abyssal Fracture | Epic | Armor Shred works 2x faster; zero-resist enemies take +35% true damage |
| Nature's Ward | Epic | Root duration +40%; all Majimon deal +30% to rooted enemies |
| Soul Siphon | Epic | Execute threshold +5%; each execute grants +20% damage for 3 s |
| Eternal Fire | Legendary | Fire & Air hits become piercing undying blue flame |
| Permafrost Mire | Legendary | Soaked + poisoned enemies freeze 2 s and take +100% poison damage |
| Solar Eclipse | Legendary | Mark + Shred makes black-hole blasts guaranteed crits |
| Circle of Rebirth | Legendary | Each execute heals 3% HP; overheal converts to up to +40% damage |
| Magma Tempest | Legendary | Burning + stunned enemies erupt for 3% Max HP/s (0.5% on bosses) |
| Astral Storm | Legendary | Icicles rain on enemies inside Pull vortexes (+80% area damage) |
| Prismatic Resonance | Mythic | All Majimon & Fusion damage x2.0; all active passives +50% |
| Chrono Overdrive | Mythic | Mouse & Majimon Attack Speed x1.5; Skill Haste cap 55% → 65% |
| Sovereign's Decree | Mythic | Each weighted star on the field (Evolved ★ = 1, Fusion ★ = 3) gives the army +35% damage (additive) |
| Cataclysmic Convergence | Mythic | Every 10th Majimon skill triggers a screen-wide elemental nova (5x that skill's damage) |

### 21.6. Steam Başarımları (31)

Koşullar kayıt dosyasındaki alanlarla değerlendirilir (§14.3): `boss:<kat>` = o Boss en az bir kez kesildi; `node:<id>` = Node alındı; `flag:<ad>` = olay gerçekleşti; diğerleri sayaç karşılaştırmasıdır. Steam API adı `ACH_<ID>` (büyük harf) biçimindedir.

| # | id | Ad (EN) | Açıklama (EN) | Koşul |
|---|---|---|---|---|
| 1 | `first_steps` | First Steps | Complete the Prologue. | `flag:prologue_done` |
| 2 | `awakening` | Awakening | Buy MajiMon Awakening. | `node:awakening` |
| 3 | `first_boss` | Region Cleared | Defeat your first Region Boss. | `boss:10` |
| 4 | `first_evolve` | Evolution | Evolve a Majimon for the first time. | `evolves >= 1` |
| 5 | `hands_free` | Hands Free | Unlock Auto-Strike. | `node:auto_strike` |
| 6 | `blitz` | Blitz | Blitz through 50 floors in a single run. | `best_run_blitz_floors >= 50` |
| 7 | `halfway_wild` | Halfway Wild | Defeat the Floor 50 Milestone Boss. | `boss:50` |
| 8 | `full_roster` | Full Roster | Unlock all 9 Majimon classes. | `classes_unlocked >= 9` |
| 9 | `hearthwood_saved` | Hearthwood Saved | Defeat the Floor 100 Boss. | `boss:100` |
| 10 | `reborn` | Reborn | Rebirth for the first time. | `rebirths >= 1` |
| 11 | `first_fusion` | Elemental Fusion | Perform your first Fusion. | `fusions_made >= 1` |
| 12 | `fully_evolved` | Fully Evolved | Evolve all 9 classes. | `classes_evolved >= 9` |
| 13 | `deep_roots` | Deep Roots | Own 100 Node levels. | `node_levels >= 100` |
| 14 | `mythic_draw` | Mythic Draw | Pick a Mythic card. | `mythic_cards >= 1` |
| 15 | `legion` | Legion | Own 100 units of a single class in one run. | `run_class_units >= 100` |
| 16 | `card_collector` | Card Collector | Pick 100 cards. | `cards_picked >= 100` |
| 17 | `swift_justice` | Swift Justice | Defeat a Region Boss within 10 seconds. | `boss_kill_seconds <= 10` |
| 18 | `master_of_elements` | Master of Elements | Discover all 28 Fusions. | `fusion_collection >= 28` |
| 19 | `tenfold` | Tenfold | Reach Rebirth 10. | `rebirths >= 10` |
| 20 | `rebirth_architect` | Rebirth Architect | Buy every Rebirth Coin Node. | `flag:rb_tree_complete` |
| 21 | `the_capital` | The Capital | Reach Aurelia Capital (Floor 191). | `floor_reached >= 191` |
| 22 | `chancellor_falls` | The Chancellor Falls | Defeat the Floor 200 Boss. | `boss:200` |
| 23 | `crown_of_eternity` | Crown of Eternity | Unlock Endless Mode. | `flag:crown` |
| 24 | `tree_of_life` | Tree of Life | Max out every Node in the Node Tree. | `flag:node_tree_complete` |
| 25 | `beyond_the_crown` | Beyond the Crown | Reach Floor 300. | `floor_reached >= 300` |
| 26 | `half_a_thousand` | Half a Thousand | Reach Floor 500. | `floor_reached >= 500` |
| 27 | `ascendant` | Ascendant | Reach Eternal Ascension 50. | `ascension >= 50` |
| 28 | `eternal_power` | Eternal Power | Buy Eternal Power 10 times. | `eternal_power >= 10` |
| 29 | `monster_hunter` | Monster Hunter | Defeat 100,000 monsters. | `kills >= 100000` |
| 30 | `three_quarters` | Three Quarters | Reach Floor 750. | `floor_reached >= 750` |
| 31 | `eternity_complete` | Eternity Complete | Defeat the Floor 999 Final Boss. | `boss:999` |

### 21.7. Diğer Oyun Metinleri

| Anahtar | Oyundaki metin (EN) |
|---|---|
| `passive.fire.text` | Mouse and all Majimon damage +10% |
| `passive.water.text` | Hero Health Regen +0.4% of Max HP/s |
| `passive.earth.text` | Hero Armor +2 points (damage reduction) |
| `passive.air.text` | Mouse and all Majimon Attack Speed +6% |
| `passive.light.text` | Mouse and all Majimon Crit Chance +2% |
| `passive.void.text` | Mouse Attack area +8% |
| `passive.life.text` | Hero Max HP +12% |
| `passive.death.text` | Mouse and all Majimon Crit Damage +0.1x |
| `boss_ability.heavy_strike` | Heavy Strike: A 1.0 s warning ring, then a melee blow for 2.5x normal damage. |
| `boss_ability.multi_strike` | Multi-Strike: 3 hits 0.25 s apart, each for 0.8x normal damage. |
| `boss_ability.projectile_volley` | Projectile Volley: 3 projectiles, each for 0.6x normal damage. Shoot them down with the Mouse (projectile HP = 0.5% of Boss HP). |
| `boss_ability.armor_stance` | Armor Stance: +30% resistance for 4 s. Armor Shred breaks it too. |
| `boss_ability.regen` | Regeneration: Heals 1% of Max HP per second. Stops while the Boss is Marked or Poisoned. |
| `boss_ability.breath_cone` | Flame Breath: Deals 0.5x normal damage per second for 2 s. |
| `boss_ability.wave_blast` | Wave Blast: A screen-wide hit for 1.8x normal damage. Delays front-row Majimon skills by 1 s. |
| `boss_ability.laser_rain` | Laser Rain: 5 hits, each for 0.5x normal damage. |
| `boss_ability.summon_adds` | Royal Summons: Calls 2 Tank-role Royal Beasts, each with 5% of the Boss's HP. |
| `boss_ability.milestone_phase` | Milestone Phase: At 50% HP the Boss enters Phase 2: +25% attack speed and -20% ability cooldowns. |
| `role.front.name` | Front Line |
| `role.tank.name` | Tank |
| `role.back.name` | Backline |
| `role.swarm.name` | Swarm (group of 3) |
| `role.boss.name` | Region Boss |
| `class.naji.hit_type` | Single / Ricochet |
| `class.fire.hit_type` | Area (AoE) |
| `class.water.hit_type` | Single / Wave |
| `class.earth.hit_type` | Area (AoE) |
| `class.air.hit_type` | Pierce |
| `class.light.hit_type` | Single / Pillar |
| `class.void.hit_type` | Contact / Black Hole |
| `class.life.hit_type` | Multi-Shot / Area |
| `class.death.hit_type` | Scythe / Execute |
| `region.1.theme` | Village (Neutral) |
| `region.2.theme` | Earth / Grass |
| `region.3.theme` | Water |
| `region.4.theme` | Air |
| `region.5.theme` | Fire |
| `region.6.theme` | Life |
| `region.7.theme` | Death |
| `region.8.theme` | Light |
| `region.9.theme` | Void |
| `region.10.theme` | Ruined Village (Neutral) |
| `region.11.theme` | Border Fortress (Neutral) |
| `region.12.theme` | Earth / Grass |
| `region.13.theme` | Water |
| `region.14.theme` | Air |
| `region.15.theme` | Fire |
| `region.16.theme` | Life |
| `region.17.theme` | Death |
| `region.18.theme` | Light |
| `region.19.theme` | Void |
| `region.20.theme` | Capital (Neutral) |
| `element.normal.name` | Normal |
| `element.neutral.name` | Neutral |
| `element.fire.name` | Fire |
| `element.water.name` | Water |
| `element.earth.name` | Earth |
| `element.air.name` | Air |
| `element.light.name` | Light |
| `element.void.name` | Void |
| `element.life.name` | Life |
| `element.death.name` | Death |
| `rarity.common.name` | Common |
| `rarity.uncommon.name` | Uncommon |
| `rarity.rare.name` | Rare |
| `rarity.epic.name` | Epic |
| `rarity.legendary.name` | Legendary |
| `rarity.mythic.name` | Mythic |

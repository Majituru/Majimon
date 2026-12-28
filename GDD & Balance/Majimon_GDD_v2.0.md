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
| Harita kapasitesi | Map capacity |
| Bölge | Region |
| Ana karakter | Hero |
| Ordu | Army |
| Ön Sıra | Front Line |
| Arka Sıra | Backline |
| Sürü | Swarm |
| Tank | Tank |
| Region Boss / Bölge Boss'u | Region Boss |
| Milestone Boss | Milestone Boss |
| Kat Öfkesi | Floor Rage |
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
| Atlanan katlar (bitmiş bölgeler) | Skipped floors |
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
| Fusion Gücü | Fusion Power |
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
- Tüm para ve hasar değerleri **64-bit float** olarak tutulur, ama oyuncunun gördüğü her vuruş, can, Stamina, düşüm ve küçük fiyat **tam sayıdır** (Tam Sayı Kuralı, §3.9). Node fiyatları tam sayıdır (§6.3). MutateCoin, Rebirth Coin, seviyeler ve sayaçlar **int**'tir.

### 0.4. v1.0 → v2.0 özeti

- Oyuncu güç eğrisi eksiksiz tanımlandı. Mouse, Realm Upgrade, ordu, Evolve, Fusion, kart ve Node etkileri tek bir formül zinciriyle hesaplanıyor (§3–§5).
- Node fiyatları sabit tier aralıklarından değil, **her seviyenin hedef katından** üretiliyor. Bu hedef katlar, 6 farklı tohumla çalışan denge simülatörüyle kalibre edildi (§6.3, §16).
- Kullanıcının akış kuralları kabul ölçütü olarak tanımlandı ve simülatörle doğrulandı:
  - **Kısa run, sık Node (Denge v3):** ilk run ~62.4 sn sürer; neredeyse her run sonunda en az 1 Node alınıyor.
  - **Stamina:** her run'ın bir Stamina bütçesi var; derin katlar Stamina Node'ları ve doğru build ister (§2.6).
  - **Denge v3.1 (oyuncu tipi testi, §16.8):** Upgrade tavanı yumuşaktır (alım hiç durmaz, §5.2); Max Stamina Act 2'de Rebirth sayısıyla değil kesilen Boss'la büyür (§2.6); Endless girişi yumuşatıldı (§8.2). Run içinde en uzun alımsız süre 98.5 sn, en uzun run 10.4 dk.
  - **Tam sayılar:** vuruşlar, can ve düşümler tam sayıdır (§3.9).
  - **Momentum Climb:** her run seçilen başlangıç katından (bitirilmiş bir bölgenin ilk katı) başlar; kesilmiş Boss'lar tekrar çıkmaz, ordunun erittiği katlar anında düşer.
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
| İçerik | 2 Act (F1–F200) + Endless (F201–F999), 20 bölge, 100 Monster, 9 temel + 9 Evolved Majimon, 28 Fusion, 42 kart, 128 Normal Node, 16 Rebirth Node + Crown of Eternity + Eternal Power |
| Oynanış süresi (simülasyon) | Act 1 ≈ 2.68 sa · F200 ≈ 4.75 sa · Endless (F201–F999) ≈ 6.61 sa; gerçek oyuncu ≈ ×1.3–1.5 |
| Denge kaynağı | tools/content.py → Majimon_Balance_v2.0.xlsx ve godot_data/*.json (tek kaynak) |
| Oyun dili | Yalnızca İngilizce: oyunda görünen her metin İngilizcedir (§0.2, §21). Bu tasarım belgesi Türkçedir. |

### 1.3. Hedef Kitle ve Oyuncu Fantezisi

- **Hedef Kitle:** Nodebuster, Vampire Survivors, Brotato, Loop Hero, Digimon/Pokémon evrim mekanikleri ve derin Incremental / Prestige ağaçlarını seven PC/Steam oyuncuları.
- **Oyuncu Fantezisi:** Tek bir tıklama ve tek bir sade yaratıkla başlayan savunmasız bir maceracıdan, arkasında element fırtınaları estiren, kara delikler ve süpernovalar patlatan seçkin bir Majimon ordusunun komutanına dönüşmek; her yeni denemede (Run) ve her **Rebirth** sonrasında hissedilir bir güç sıçraması yaşamak.

### 1.4. Tasarım Sütunları

1. **Kesintisiz Gelişim Hissi (kabul ölçütü).** Bu sütun, simülasyonla doğrulanmış sayısal kurallarla tanımlanır:
   - Oyuncu neredeyse her run sonunda en az 1 Node seviyesi alır. Simülasyonda, alınacak Node varken NodeCoin'i yetmediği için hiç Node alamadan biten run oranı %0'dır.
   - **Run'lar kısadır:** ilk run ~62.4 sn, Act 1 run medyanı ~4.58 dk. Run'ı Stamina (§2.6) ya da can bitirir.
   - **Oyun başı zorlar, build ödüllendirir (Denge v3, §18):** ilk Boss (F10) ~15 dakikada, ~5. run'da kesilir. Act 1'de normal bir Region Boss ortalama ~3.56 run ister; Stamina dalını ve ordu build'ini ihmal eden oyuncu ilerleyemez.
   - Milestone Boss'ları (her 50 katta bir) daha zorludur.
   - Her run oyuncunun seçtiği başlangıç katından başlar; geçilmiş katlar Momentum Climb ile kısalır: kesilmiş Boss'lar tekrar çıkmaz (Boss Pass), bitirilmiş bölgelerin altındaki katlar oynanmaz (Head Start Node'u bir başlangıç parası verir), ordunun bir anda erittiği katlar anında düşer (Overrun). Oyuncu ordusunu Revive durağında kurar ve Start Floor ile savaşa girer (§2.4).
2. **Temiz Sahne, Görkemli Etki.** Her Majimon sınıfından (ve her Fusion'dan) sahnede tek büyük sprite bulunur; Evolved formu olan sınıf o formuyla görünür (§13.2). Güç artışı kopya yerine Öz Birikimi (xN), Evolve / Fusion formu ve büyüyen efektlerle gösterilir (§4.2).
3. **Esnek Build Özgürlüğü.** Act 1'de 10 Boss 10 MutateCoin verir. Oysa tüm sınıflar ve evrimler için 17 MC gerekir. Bu yüzden oyuncu sınıf çeşitliliği ile evrim derinliği arasında seçim yapar. Respec run'lar arasında ücretsizdir ve 5 Node Template bulunur.
4. **Sürtünmesiz Otomasyon, ama oyuncu hep oynar.** Tekrar eden işler, sıkıcılık eşiğinden önce Node ve Rebirth ağaçlarıyla otomatikleşir; otomatik alım açılınca MonCoin yettikçe en ucuzdan alır (sınırsız; karar 10 Aralık 2026 (6)), Evolve (Auto-Evolve'a dek) / Boss'un yüklü saldırısı / sandıklar / tüccar elle oynanır (§3.10, §5.4, Denge v4):
   - **Tıklama:** Auto-Strike, ~F6.
   - **Upgrade:** Auto-Upgrade, ~F30.
   - **Kart seçimi:** Auto-Pick Cards, ~F45 (en yüksek nadirliği seçer; Realm'de aç/kapa).
   - **Birim alma yoktur** (sınıf başına tek MajiMon, karar 17 Aralık 2026); Veteran Squad (R1–R2) MajiMon'lara run başında Power seviyesi verir.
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
| Mikro (savaş) | Sağdan gelen canavar akışına Mouse ve Majimon ordusuyla saldır. MonCoin ve NodeCoin topla. Sağ panelden Upgrade, Majimon, Evolve ve (Act 2'de) Fusion al. | Saniyeler |
| Mezo (run ve Node) | 1 kat = tek canavar akışı (hepsi kesilince kat geçilir); her 10. katta Region Boss. Boss kesilince MutateCoin (döngüde ilk kesimde) gelir ve Boss Rekor Boss olur. Her 10 katta bir kart hakkı birikir; oyuncu kartını HUD'daki **Select Card** butonuyla istediği an seçer (§9.1). Can ya da Stamina 0 olunca run biter (§2.6). Node ağacında kalıcı güçlenme alınır; Revive kendiliğinden son bitirilen bölgenin ilk katından girer (Node ağacında daha alçak bir kat seçilebilir); alttaki katlar atlanır ve coin vermez (Momentum Climb, §2.4). | Run medyanı ~4.32 dk / ~14.3 kat |
| Makro (Rebirth, Act 2, Endless) | F100 Boss'unu kes (Act 1 biter), Rebirth yap ve Act 2'ye gir. Act 2'de kat sınırı yoktur: F110, F120 … F190 Boss'ları birer Rebirth hakkı biriktirir, run durmaz. Rebirth biriken hakları birden kullanır: basamak başına x10 MonCoin, x3 NodeCoin, +1 RC. F200 = Crown → Endless F201–F999. | Act 1 ~2.68 sa · F200 ~4.75 sa · Endless ~6.61 sa |

### 2.2. Realm ve "Revive" Felsefesi

Oyunun geçtiği dünyaya şimdilik **Realm** adı verilir; ana karakterin adını oyuncu belirler. Oyunda klasik "Start" veya "Play" butonu yoktur. Oyuncu ister ana menüden, ister ölüm özet ekranından, ister Node ekranından oyuna girerken her zaman **Revive** butonuna basar. Bu tercih, ölümün bir yenilgi değil, kalıcı güçlenme döngüsünün doğal bir parçası olduğunu vurgular. Revive'dan sonra harcanacak MonCoin ya da bekleyen kart varsa run **Start Floor** durağında bekler (§2.4; kullanıcı kararı 10 Aralık 2026 (3)).

### 2.3. Kat, Harita ve Boss Akışı

**Dalga yoktur (kullanıcı kararı 10 Aralık 2026 (5)).** Bir kat, sağdan gelen **tek bir canavar akışıdır**; akıştaki canavarların hepsi kesilince kat geçilir ve **kat geçişi** gelir: 2 sn koşu (Swift March Node'u ile 0.5 sn). Bu sırada coin'ler toplanır ve otomatik kayıt alınır. Dalga arası bekleme ve dalga arasında can yenileme yoktur: ordu akışı durduramazsa canavarlar birikir ve ana karaktere ulaşır. Böylece normal canavarlar da run'ı bitirebilir; build'in ve yaratık kesmenin bir anlamı olur.

**Yuvalar:** katın canavar **yuvası** = 20 + 10 × Crowd Density seviyesi (en fazla 5 seviye). Yuvaların hangi düşman rolüyle dolacağı sabit bir desenle belirlenir:

- **Rol formülü:** yuva `i` için `rol = WAVE_PATTERN[3·i mod 10]`; her 10 yuvada desenin hepsi bir kez gelir. **Sıra rastgeledir (karar 17 Aralık 2026, Round 49):** oyunda katın rolleri `combat_rng` ile karıştırılır; rol sayıları, katın canı, coin'i ve Overrun kontrolü aynı kalır (`CombatSim.add_floor`).
- **Rol kilitleri:** bir rolün açılış katından önce o yuvaya Ön Sıra gelir (§3.2).
- **Sürü:** "Sürü" yuvası tek düşman değil, 3 kişilik bir gruptur. Üyeler **ayrı noktalardan** gelir (kullanıcı kararı, §18): her biri kendi şeridinde yürür ve aralarında bir gövde boyu mesafe vardır; tek vuruş grubun tamamını düşüremez.
- **Kat başına düzgün zorluk (kullanıcı kararı 13 Aralık 2026 (4), "Difficulty must grow per floor, not in steps at region borders"):** canavar sayısı, can, hasar ve Stamina tüketimi her katta biraz artar; bölge sınırında basamak yoktur. Ölçü **bölge sayacıdır**: `Formulas.region_pos(F)` = (F − 1 − 4,5) / 10 (F200'ün üstünde bölge 20'nin ortasında kalır). Sayaç bölgenin ortasında tam sayıdır (F5,5 = 0, F15,5 = 1 …), böylece eski bölge basamağının değeri bölgenin ortasına oturur: bölge başı biraz kolay, sonu biraz zordur, bölgenin ortalaması değişmez. Bölgenin görselleri, canavar türleri ve Boss'u bölgeye bağlı kalır. Act 2 basamağı da kat başınadır: `Formulas.act2_steps(F)` = (F − 100) / 10 (F110 = 1, F200 = 10; Boss katlarında eskisiyle aynı). Kullanıcı neden: oyuncu bir bölge sınırında takılıp sonraki bölgeye atlayınca geri düşüyordu ("stuck, jump, drop back").
- **Tehdit rampası (Round 56 C, karar 28 Aralık 2026; kullanıcı: "Oyun hâlâ boss rush gibi hissettiriyor; boss dışında oyuncuyu zorlayan bir yapı eksik"):** kat akışının canavarları (Boss ve çağırdıkları değil) F5'e kadar ×1, sonra 20 kat boyunca doğrusal artarak can ×2.1, hasar ×1.3 olur ve öyle kalır (`Formulas.threat_hp` / `threat_dmg`; can `pack_hp_mult`'in içindedir). Katın coin'i değişmez. Saldıran sınırı aynı kalır (ani patlama olmasın); Arka Sıra'nın vuruşu Ön Sıra'nınkinin 0.6 katıdır (önce 0,3: ön hattın arkasından gelen sürekli küçük hasar).
- **Sürü paketleri (horde; kullanıcı kararı 10 Aralık 2026 (3), 13 Aralık 2026 (4) ile kat başına):** her yuva tek canavar değil, bir pakettir. Ortalama üye sayısı `Formulas.horde_members(F)` = 1 + 1 × bölge sayacı (en az 1, en çok 20); yuva `i`'nin paket boyu `Formulas.horde_size(F, i)` bunun kesrini yuvalara dağıtır (yuva `i`, ((37 i) mod 100) / 100 kaydırmasıyla yukarı yuvarlanır), böylece katın canavar sayısı her katta biraz artar (bir katta yüzlerce gövde). Paketin canı bir havuzdur: tek canavarın canı × `Formulas.pack_hp_mult(F)` = max(1, ortalama üye × 0.3) × 1.15^Act 2 basamağı. Can azaldıkça üyeler önden başlayarak tek tek düşer ve her biri paketin coin'inden payını öder: **katın toplam coin'i değişmez, yaratık başına coin azalır.** Paket, son üyesi düşene dek tek bir canavar gibi vurur; Boss tek gövdedir: sürü çarpanının yalnızca ^0.9 üssüyle büyür (`Formulas.boss_hp`; karar 13 Aralık 2026 (13), önce tam çarpan). Üyeler paketin arkasına sıra sıra dizilir; can çubuğu paket başına birdir, vuruş efekti paket başına en çok bir tanedir.

**Harita (kullanıcı kararı 10 Aralık 2026 (5)):** her bölgenin haritası bir büyüklüktür. İlk haritalar küçüktür: canavar yakından gelir. Bölge ilerledikçe harita büyür: canavarlar daha uzaktan, daha kalabalık ve daha güçlü gelir. Canavar her haritayı **aynı sürede** geçer: büyük haritada daha hızlı yürür (karar 10 Aralık 2026 (7)).

- **Doğuş mesafesi:** `Formulas.map_spawn_distance(F)` = 300 + 30 × (bölge − 1) px, en çok 600 px (bölge = 1…20, F200'ün üstünde 20).
- **Hız çarpanı:** `Formulas.map_speed_mult(F)` = doğuş mesafesi / 300; normal canavarların rol hızı bununla çarpılır (Boss ve çağırdıkları hariç).
- **Harita kapasitesi:** `Formulas.map_cap(F)` = round(8 + 2 × bölge sayacı), en az 8, en çok 24 (kat başına; 13 Aralık 2026 (4)). Sahnede aynı anda en çok bu kadar gövde (paket ya da Sürü üyesi) bulunur; fazlası **kapıda bekler** ve sahnede yer açılınca girer. Boss savaşında sınır yoktur.
- **Şeritler:** haritanın şerit sayısı max(3, bölge)'dir, en çok 11 (`CombatSim.lanes_for`; yalnızca görüntü, kamera buna göre ayarlanır). Sahneye giren gövde en boş şeridi alır (eşitlikte ana karakterin hizasına en yakını); şeritler doluysa öndekinin arkasında sıraya girer (en çok 3 sıra). Dış şeritlerdeki düşmanlar biraz geride durur; kalabalık, ana karakterin önünde bir yay oluşturur.

| Bölge | Harita | Doğuş mesafesi (px) | Hız | Kapasite (gövde) | Şerit | Paket üyesi |
|---|---|---|---|---|---|---|
| 1 (F1–F10) | Hearthwood Village | 300 | ×1 | 8 | 3 | 1 |
| 2 (F11–F20) | Brambledeep Wilds | 330 | ×1.1 | 9 | 3 | 1 |
| 3 (F21–F30) | Tidebreak Coast | 360 | ×1.2 | 11 | 3 | 2 |
| 4 (F31–F40) | Windspire Ridge | 390 | ×1.3 | 13 | 4 | 3 |
| 5 (F41–F50) | Cinderfall Caldera | 420 | ×1.4 | 15 | 5 | 4 |
| 6 (F51–F60) | Elderbloom Canopy | 450 | ×1.5 | 17 | 6 | 5 |
| 7 (F61–F70) | Ashen Hollow | 480 | ×1.6 | 19 | 7 | 6 |
| 8 (F71–F80) | Sunspire Sanctum | 510 | ×1.7 | 21 | 8 | 7 |
| 9 (F81–F90) | Nullveil Expanse | 540 | ×1.8 | 23 | 9 | 8 |
| 10 (F91–F100) | Shattered Hearthwood | 570 | ×1.9 | 24 | 10 | 9 |
| 11 (F101–F110) | Ironwall Bastion | 600 | ×2 | 24 | 11 | 10 |
| 12 (F111–F120) | Stonebloom Keep | 600 | ×2 | 24 | 11 | 11 |
| 13 (F121–F130) | Port Maris | 600 | ×2 | 24 | 11 | 12 |
| 14 (F131–F140) | Cloudcrest Spire | 600 | ×2 | 24 | 11 | 13 |
| 15 (F141–F150) | Pyreforge Foundry | 600 | ×2 | 24 | 11 | 14 |
| 16 (F151–F160) | Sylvanhold Haven | 600 | ×2 | 24 | 11 | 15 |
| 17 (F161–F170) | Gloomspire Ward | 600 | ×2 | 24 | 11 | 16 |
| 18 (F171–F180) | Dawncrest Basilica | 600 | ×2 | 24 | 11 | 17 |
| 19 (F181–F190) | Riftwatch Outpost | 600 | ×2 | 24 | 11 | 18 |
| 20 (F191–F200) | Aurelia Capital | 600 | ×2 | 24 | 11 | 19 |

F200'ün üstünde (Endless) harita bölge 20'ninkidir. Kamera uzaklığı bölge boyunca sabittir (§13.1). Grup boyu katın yuvasına bağlıdır: ⌈yuva / 3⌉ (Crowd Density 0'da 3, 5'te 9 yuva), F1'de en çok 2.

**Doğuş zamanlaması: kalabalık akış (kullanıcı kararı 10 Aralık 2026 (7)).** Canavarlar tek tek değil, **gruplar hâlinde** gelir. Gruplar saate bağlıdır, ordunun öldürme hızını beklemez: ordu yetişemezse grup ana karakterin önünde birikir ve ona vurur. Ordu güçlüyse grup yolda erir. Öne koşanlar ilk vurulur, arkadakiler daha uzun yaşar.

- **Grup boyu:** `Formulas.group_size(F, yuva)` = ⌈yuva / grup sayısı⌉; grup sayısı `Formulas.floor_groups(F)` F1'de 3, kat başına eşit artarak bölge 3'ün ilk katında 8 (karar 12 Aralık 2026 (6), "From region 3 on, make floors denser so a fought floor takes ~25–30 s"; 13 Aralık 2026 (4) ile basamak yerine kat başına); ilk katlarda grup küçük başlar: en çok 2 + (F − 1) yuva (F1'de 2). Neden grup: sahne boşalınca sıradaki grup hemen gelir ve canavar haritayı hep aynı sürede geçer, kat süresini grup sayısı × geçiş süresi belirler; katın canını artırmak denendi, kat yalnızca ~%10 uzadı. Katın coin'i grup sayısından bağımsızdır. Yoğun katlar F200'e kadardır; Endless 3 grupta kalır (karar 12 Aralık 2026 (7)).
- **Doğuş zamanı (rastgele doğuş, karar 17 Aralık 2026):** `Formulas.slot_spawn_s(i, F, yuva)` yuvanın ortalama zamanıdır: grup `k = i // grup boyu` penceresi kat başlangıcından `k × 7` sn sonra açılır ve yuvalar bu pencereye eşit aralıkla yayılır (`Formulas.slot_spacing_s`). Oyun her gövdeyi bu ortalamanın çevresinde aralığın 0.6 payı kadar rastgele kaydırır, Sürü yuvasının gövdeleri de yuvanın aralığına yayılır; gövde en boş şeritlerden rastgele birine girer. Canavarlar ikişerli ya da grup hâlinde gelmez; paket üyeleri de birer gövde aralıkla durur (`CombatSim.member_offset`). Sim ortalamayı kullanır.
- **Hızlı doğma kuralı:** sahnede canlı düşman kalmadıysa bekleyen akışın hepsi öne çekilir, sıradaki grup **beklemeden** gelir (grubun iç aralıkları korunur). Böylece güçlü oyuncu boş ekranda beklemez ve canavarlar yine grup hâlinde görünür.

**Region Boss:** her 10. katın (10) canavar akışı bittikten sonra gelir. Boss kesilince sırasıyla şunlar olur:

1. Ödüller verilir: 10x Ön Sıra coin'i (Milestone'da 20x) ve döngüde ilk kesimse MutateCoin.
2. Ana karakter Max HP'nin %25'üne iyileşir. **Stamina dolmaz** (karar 12 Aralık 2026 (3), §2.6); yeni bir Rekor Boss Max Stamina'yı büyütürse çubuk büyüdüğü kadar dolar.
3. Kat temizlendiği için Kart Kilometre Taşı dolar: bekleyen kart sayısı 1 artar (§9.1). Seçim ekranı kendiliğinden **açılmaz**.
4. Boss bu döngüde ilk kez kesildiyse **Rekor Boss** güncellenir (§2.4).
5. Bölge değişir.

**Milestone Boss:** her 50 katta bir (F50, F100, F150, F200 ve Endless'ta F250, F300 … F999) gelir. Canı ek x1.3, ödülü ek x2'dir ve %50 HP'de Faz 2'ye geçer (§3.4).

### 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve başlangıç katı

**Karar (§18; 10 Aralık 2026 (3), (4) ve 12 Aralık 2026 (3) ile güncellendi):** Revive **0 Majimon ve 0 MonCoin** ile **başlangıç katından** başlar: kendiliğinden bu döngüde oynanarak aşılan en yüksek Boss'un **ardındaki bölgenin ilk katı** (F10 kesilince F11; F100 kesilince Rebirth'e dek F91); oyuncu Node ağacında Revive'ın yanındaki seçiciden daha alçak bir kat seçebilir (kullanıcı: "Atlansın, para verilmesin"). Başlangıç katı her zaman bir bölgenin ilk katıdır ve ondan önceki bölge bitmiş olmalıdır: F91'den başlamak için F90 Boss'unu kesmiş olmak gerekir, F91'e ulaşmak yetmez (10 Aralık 2026 (4): "Region bitince o Region'dan başlama özelliği açılır"; 12 Aralık 2026 (3) ile bitirilen bölge yeniden oynatılmaz, raporun önerisi 5). Seçenekler F1'den ilk bitmemiş bölgeye kadar her bölgenin ilk katıdır (`RunManager.start_floors`); en yüksek olanı varsayılandır (`RunManager.max_start_floor` = `Formulas.top_start_floor(Profile.cycle_cleared)`, `Profile.start_floor` = 0). `Profile.cycle_cleared`, bu döngüde bir run'ın kesip ya da Boss Pass ile geçip **oynayarak** aştığı en yüksek Boss katıdır; Remembered Path'in Rebirth'te kesilmiş saydığı Boss'lar başlangıç açmaz (Node'ları sıfırlanmış oyuncu oynamadığı bir bölgeden başlayıp ilk vuruşta ölüyordu). Bitirilmiş bölgeden başlamak Node istemez (12 Aralık 2026 (3); önceden Head Start isterdi ve test oyuncusu bitirdiği bölgeleri yeniden oynamak zorunda kalıyordu); **Başlangıç kesesi yoktur (karar 17 Aralık 2026, Round 47 E; 13 Aralık 2026 (4)'ün kendini ayarlayan kesesinin yerine):** Head Start Node'u olmayan run 0 MonCoin ile başlar (kullanıcı: "Oyuncu Node almadan oyuna para ile başlamamalı"); başlangıç parası yalnızca Head Start I–III'ten gelir: seviye başına başlangıç katının sırasıyla 3 / 8 / 20 katlık MonCoin geliri (`Formulas.head_start_moncoin`; eski kesenin parası bu seviyelere taşındı).

**Bölge başı rampası (karar 13 Aralık 2026):** F1'in üstünde bir bölgenin ilk katından başlayan run'ın ilk 3 katı hafif gelir (`Formulas.start_ramp`): ilk katta canavar canı ve hasarı ×(1 − 0.3), Stamina tüketimi ×(1 − 0); sonraki katlarda eşit adımla tam değere çıkar. Round 56 C (28 Aralık 2026): can / hasar indirimi 0,5'ten 0.3'e indi, Stamina tüketiminde rampa kalktı (0): bölge başı artık bedava değildir. Hedef: her run en az 3–5 kat ilerlesin (sim: dengeli build'de bölge başından başlayan run'ların hiçbiri 3 kattan az ilerlemiyor). Atlanan katlar yine coin vermez; **Head Start** keseye ek başlangıç parası verir. **Parasız başlangıç (Round 58, 28 Aralık 2026):** run F21'e kadarki bir bölge başından (F11, F21) 0 MonCoin ile (Head Start'sız) başlıyorsa rampanın ilk katında canavar canı ve hasarı ×(1 − 0.85) olur (`RunState.empty_start`, `RunManager.floor_ramp`); Head Start'lı başlangıç değişmez. Gerekçe: gerçek motorda ölçüm (aynı profil, 100–200 farklı tohum): F11'den parasız başlangıçların %89'u, F21'den %98'i 60 sn'den önce ölüyordu ve Node alınamıyordu; yeni değerle %0–0,5. F31 ve sonrasında kural işlemez: orada parasız başlangıç bu indirimle de hemen ölür (%89), eğri değişmez; o oyuncu Head Start alır ya da seçiciden alçak bir bölge seçer.

- **Atlanan katlar:** başlangıç katının altındaki katlar **oynanmaz ve coin vermez** (ne MonCoin ne NodeCoin; kullanıcı: "91. kata kadar kazanacağı parayı vermek yerine node ağacından belirli bir coin ile başlamayı açsın"). Kart hakları (her 10 kat) ve Boss Pass sayacı / Ascension yükü Revive anında gelir (`RunManager._skip_floor`).
- **Başlangıç parası (Head Start):** run, başlangıç katının **N katlık MonCoin geliriyle** başlar (`Formulas.head_start_moncoin` × MonCoin çarpanları × Rebirth çarpanı); N Head Start I–III ve Swift Return'den gelir:

| Node | Seviye | Seviye başına (kat geliri) | Toplam (hepsi alınınca) | Fiyat (NC) |
|---|---|---|---|---|
| Head Start I | 5 | 3 | 15 | 65 / 440 / 4.5K / 18K / 72K |
| Head Start II | 3 | 8 | 39 | 1.8M / 7.2M / 29M |
| Head Start III | 2 | 20 | 79 | 9.4B / 150B |
| Swift Return (RC) | 1 | 10 | 89 | 1 RC |

  Miktar simülasyonla ayarlandı: Head Start I'in ilk seviyesi bitmiş bölgenin ilk katını geçmeye yeter; seviyeler arttıkça oyuncu başlangıç bölgesini Overrun ile hızla geçip sınıra varır. Act 1 süresi eski toplu ödeme düzenindeki gibi kalır (§16).
- **Revive durağı** (`RunManager.State.PREP`): düşman doğmaz, Stamina azalmaz; oyuncu Head Start parasını harcar, kartını seçer ve HUD'daki **Start Floor** düğmesine basar. Start Floor'un altındaki Auto-distribute düğmesi 17 Aralık 2026'da (Round 47 A) kalktı; Auto-Upgrade açıksa durak parayı en ucuzdan sırayla kendisi harcar. Sağ panelin **Max**'ı da artık tek tıklamada bir satıra MonCoin'in en çok 0.5'ini harcar (en az 1 seviye). Harcanacak coin ve kart yoksa (ör. ilk run'ların F1'i) durak atlanır. **Auto Floor Start** Node'u (Auto şeridinde **Start** anahtarı) durağı (Auto-Upgrade açıksa o harcadıktan sonra) kendiliğinden bitirir. Checkpoint seçici, Stipend ve telafi kartları yoktur.
- **Rekor Boss (B):** bu Rebirth döngüsünde kesilen en yüksek Boss katı. Rebirth'te sıfırlanır; Remembered Path Rebirth Node'u ile bir kısmı korunur (§7.2; Boss Pass verir ama başlangıç açmaz). Run iki bölgeye ayrılır:

| Bölge | Katlar | Kural |
|---|---|---|
| **Cruise** | başlangıç katı … B | Normal savaş, ama kat geçişi 1 sn. Trail Memory ile daha az canavar. Boss yok (Boss Pass). |
| **New Ground** | B + 1 ve üstü | Normal oyun: katın bütün canavarları, Boss savaşı, tam kat geçişi. |

- **Neden oynanmaz (kullanıcı kararları, 9 Aralık 2026 (7), 10 Aralık 2026 (3) ve (4)):** geçilmiş katları her run yeniden izlemek oyuncuya yapacak iş bırakmıyordu; ardından gelen savaşsız koşu sahnesi de "karakter boş sahnede koşuyor" görüntüsü verdi. Atlanan katların toplu ödemesi de kaldırıldı: başlangıç parası artık açıkça bir Node'dan gelir.
- **Ezici güç (Overrun):** başlangıç katından **Rekor Boss'a kadar** (Round 56 C, karar 28 Aralık 2026: Rekor Boss'un üstündeki New Ground katları hep savaşılır; önce her katta geçerliydi ve bölge başındaki katlar 0 saniyede, Stamina harcamadan düşüyordu) ordunun toplam DPS'i (tek hedef + AoE) katın toplam canını 1.5 sn içinde eritiyorsa kat anında düşer (0.3 sn; düşmanlar doğar doğmaz patlar, ödül tam, **Stamina azalmaz**, kat geçişi beklenmez). Boss katında Boss yine savaşılır. Böylece "her şey anında ölüyor, ben izliyorum" durumu oluşmaz: oyuncu saniyeler içinde gücünün yettiği son kata gelir ve run saati (Stamina) yalnızca gerçek savaşta işler. Rebirth sonrası ilk katlar da bu kuralla saniyeler içinde geçilir. **Pencere (karar 12 Aralık 2026 (6), "Reduce Overrun after a Boss Streak stack so the next region's first floors are not cleared instantly"):** 1.5 sn (önce 5): 5 sn'lik pencere sonraki Boss'u ~15 sn'de kesebilen her güce bölgenin ilk katlarını da erittiriyordu; yeni bölge artık savaşılır, yalnızca ezici fark (bölgenin altında kalan katlar, Rebirth gücü) anında düşer. Endless'ta (F200 üstü) pencere 5 sn kalır (`Formulas.overrun_window`; karar 12 Aralık 2026 (7): dar pencere ve yoğun katlar Endless'ı 2.1 → 8.2 sa yapıyordu).
- **Boss Streak kaldırıldı (karar 13 Aralık 2026 (3)):** 12 Aralık 2026 (5)–(7)'de run'da kesilen her yeni Region Boss run sonuna dek hasarı çarpan bir yük veriyordu (en çok 3 yük, her biri ×4). Kullanıcı isteğiyle kaldırıldı: ilerleme şansa bağlı kalıyordu (yükün tuttuğu run büyük sıçrama yapıyor, tutmayan run yerinde sayıyordu). Bir run yine birkaç Boss geçebilir, ama yalnızca Node'ların, run içi alımların ve kartların gücüyle; run'ı Stamina ve Geç Yorgunluk bitirir.
- **Resolve (kullanıcı kararı, 9 Aralık 2026 (7)):** yeni bir Region Boss kesilmeden biten her run (ölüm, yorulma, Boss yenilgisi) 1 Resolve yükü verir (`Formulas.resolve_after_run`; en çok 30). Yük başına tüm hasar, Max HP ve Max Stamina +%15 (tek kaynak, toplanır); 2. yükten sonraki her yük +0.5 verir (`Formulas.resolve_bonus`; 14 Aralık 2026 (3), MC Round 29: Boss başına en çok 3 run kuralı, 4. deneme 3.'den belirgin güçlü). Yeni bir Region Boss kesilince yarıya iner (aşağı yuvarlanır; kullanıcı kararı 13 Aralık 2026 (14), önce sıfırlanırdı), Rebirth'te sıfırlanır; Retreat yük vermez; yük run başında sabitlenir. Amaç: oyun hiçbir yerde kilitlenmez (yanlış Node seçen oyuncu da yavaş yavaş ilerler); HUD'da küçük bir rozet olarak görünür.
- **Boss Pass:** bu döngüde kesilmiş bir Boss tekrar karşına çıkmaz; **ödülleri yine verilir**: 10x coin (Milestone 20x), %25 iyileşme ve (Endless'ta) Ascension yükü; Stamina dolmaz (12 Aralık 2026 (3)). MutateCoin döngüde yalnızca ilk kesimde verildiği için tekrar gelmez. Kart Boss'a bağlı değildir: her 10 katta bir kart hakkı birikir; atlanan katların hakları Revive anında gelir ve **Select Card** butonunda bekler (§9.1). Rekor Boss'un iyileşmesi sayesinde oyuncu New Ground'a tam canla girer.
- **Trail Memory (seyreltme):** Cruise katlarının canavar yuvası `Formulas.trail_count(yuva, azaltma)` = `round_half_up(yuva × (1 − azaltma))`'dır; azaltma Trail Memory ile seviye başına 0.06 artar, tavanı 0.3'dur (20 → 14 yuva). **Katın toplam MonCoin ve NodeCoin'i değişmez:** öldürme başına düşüm `floor_coin_units(tüm yuvalar) / floor_coin_units(n yuva)` ile çarpılır (`Formulas.trail_coin_scale`). Böylece daha az düşman, daha az hasar ve daha hızlı geçiş demektir; daha az coin demek değildir.
- **Ekonomi:** Cruise katı normal katla aynı MonCoin ve NodeCoin'i verir. Daha düşük bir başlangıç katı seçmek coin'i azaltmaz, artırır: aradaki katlar savaşılarak (Cruise) coin verir, yalnızca daha uzun sürer. `moncoin_growth` 1.24 olduğu için atlanan katların toplam coin'i başlangıç katının ~4–5 katlık geliri kadardı; Head Start bunun yerini alır.
- **Respec güvenliği:** ordu her run güncel Node ağacıyla sıfırdan kurulur. Eski run'dan taşınan ordu ya da iade kuralı yoktur.
- **Ölçülen tırmanış (simülasyon, 6 tohum):** Rekor Boss'un üstüne çıkış medyanı ~0.25 dk (Act 1–2); Endless'ta ~0 dk. Kabul ölçütü: en kötü tohumda medyan ≤ 5 dk.

| Rekor Boss | Run | Tırmanış (dk, medyan) | Tırmanış (dk, en çok) | Atlanan kat (medyan) | Overrun kat (medyan) | Boss Pass (medyan) | Rekoru aşan run |
|---|---|---|---|---|---|---|---|
| F1–F50 | 135 | 0 | 0 | 30 | 0 | 3 | %100 |
| F51–F100 | 68 | 0 | 0 | 75 | 0 | 7.5 | %100 |
| F101–F150 | 29 | 0.1 | 0.7 | 10 | 10 | 11 | %44.8 |
| F151–F200 | 1 | 0 | 0 | 160 | 0 | 16 | %100 |

### 2.5. Ölüm, Özet Ekranı ve Retreat

- **Ölüm:** run, ana karakterin canı ya da Stamina'sı 0 olunca biter; Majimon'lar hasar almaz. Özet ekranında şunlar gösterilir: ulaşılan kat, kesilen düşman, kazanılan NodeCoin ve MutateCoin, alınan kartlar, seçilmeden kalan kart hakları (`ui.summary.cards_unpicked`) ve bitiş nedeni (dalga / Boss / Öfke / Stamina bitti: `ui.summary.cause_exhausted`).
- **Bitiş anı (karar 9 Aralık 2026):** run bitince Özet hemen açılmaz. Önce kısa bir es verilir (`P.run_end_pause_s`): ana karakter o bitişe özel animasyonunu oynar, ekranı koyu bir şerit keser ve üstünde tek kelime ile ulaşılan kat yazar; kelimenin yanında aynı animasyon büyük hâliyle yeniden oynar. Bitişler: can bitti **DEFEATED** (yere düşer), Stamina bitti **EXHAUSTED** (tek dizinin üstüne çöker, soluklanır), Retreat **RETREAT** (büyü girdabıyla çekilir), F100 kapısı / Crown / F999 **VICTORY** (alevi havaya kaldırır). Oyunun son katına yeniden varılırsa (Rebirth yapmadan F100, ya da finali kesilmiş F999) run **COMPLETE** yazısıyla biter. Yazı en az `P.run_end_skip_after_s` sn ekranda kalır; bu sürede tıklama ve tuşlar yok sayılır. Sonra tıklama ya da herhangi bir tuş onu kapatır; dokunulmazsa `P.run_end_pause_s` sn'de kendiliğinden kapanır (tasarımcı isteği 13 Aralık 2026). Es bitince Özet ya da ara sahne açılır.
- **Revive anı:** Revive'dan sonra run `P.revive_pause_s` kadar bekler (sonra varsa Revive durağı gelir, §2.4); ana karakter bu sırada doğuş animasyonunu oynar (önceki run ölümle bittiyse yerden kalkar, öteki durumlarda çömelip alevini parlatır). Bu es yalnızca görüntüdür: run saati işlemez, Stamina harcanmaz.
- **Özet ekranı butonları:** **Upgrade** (Node ağacına gider) ve **Revive** (seçili başlangıç katından yeni run başlatır; başlangıç katı Node ağacında seçilir).
- **Retreat:** Realm'de her zaman bulunan bir butondur. Run'ı güvenle bitirir; o ana kadar kazanılan NodeCoin ve MutateCoin korunur. Kilitlenme ayrıca Kat ve Boss Öfkesi ile de engellenir (§3.4).
- **Kalıcılık:** NodeCoin anında profile yazılır, ama yalnızca Node ekranında harcanır. MonCoin ve kartlar run'a özeldir; run bitince silinir.

### 2.6. Stamina: Run Saati

**Karar (§18, 8 Aralık 2026):** her run'ın bir **Stamina** bütçesi vardır. Ana karakter ilerledikçe Stamina saniyede sabit bir hızla azalır; 0 olunca run biter (Özet ekranında "Out of Stamina") ve oyuncu kazandığı NodeCoin ile Node ağacına gider. Güçlü bir ordu tek başına derine götürmez: derin katlar Stamina Node'ları ister. Benzer oyunlardaki "run saati" mekaniklerinin (sürekli can kaybı, pil, yakıt) Majimon karşılığıdır (§18).

- **Max Stamina:** `round((20 + Σstamina_add) × Π(1 + stamina_pct) × 1.4^basamak)`.
  - **Basamak (Rekor Boss):** `basamak = clamp((Rekor Boss − 100) div 10 + 1, 0, 10)`. Act 1'de 0'dır (yalnızca Node'lar). F100'den itibaren bu döngüde kesilen (ya da Remembered Path ile kesilmiş sayılan) her Region Boss Max Stamina'yı ×1.4 yapar; bu, sıradaki bölgenin tüketim artışından (×2.2) bilerek küçüktür (Denge v5): Rebirth sonrası güçlü bir run Boss üstüne Boss keserek sonsuza dek süremez, en uzun run Act 2'de de ~36 dk'yı aşmaz. Boss kesilince Max Stamina hemen büyür ama mevcut Stamina artmaz (Round 47 D: kesim doldurmaz; `RunManager.refresh_max_stamina`); run içinde Max Stamina veren bir kart ya da Node da yalnızca Max'ı büyütür, çubuk run içinde hiç artmaz (karar 17 Aralık 2026, Round 52; Revive durağından çıkışta run dolu başlar). Tüccarın Trail Ration'ı bu yüzden run boyu Stamina tüketimini −%15 yapar.
  - **Rebirth çarpanı yoktur (Denge v3.1, §18.2).** Rebirth Stamina Node'larını sıfırlar; oyuncu her döngüde Stamina dalını yeniden kurar. Böylece Stamina Act 2 ve Endless'ta da run saatidir: sınırdaki bölgenin bütçesi her zaman Act 1'in son bölgesindeki kadardır.
- **Tüketim (Stamina/sn; karar 13 Aralık 2026 (4) ile kat başına):** `Formulas.stamina_drain(F)` = max(doğrusal, üstel) × `Formulas.stamina_late_mult(F)`. **Geç Act 1 çarpanı (Round 56 C):** F50'den Act 1'in son katına kadar tüketim ayrıca ×1.5^((F − 50) / 10) (F100'de ×7.59), sonra 35 katta 1'e döner; Endurance Node'ları aynı kalır (ölçüm: Max Stamina bölge başına ~×3,4, tüketim ~×2 büyüyordu, F41'den sonra bir bölge çubuğun %1–9'unu harcıyordu; hedef %16–45). Doğrusal kısım 0.27 + 0.015 × (F − 1); üstel kısım 0.45 × 2.2^(bölge sayacı − 1), bölge 2'nin ortasından itibaren (bölge 2'nin ortasında 0.45, sonra her bölgede ×2.2). Kullanıcının örneği salt doğrusaldı (1 + 0,25 × (F − 1)); ölçüldü: bölge 2'deki run'lar 1,6 dk sürüyordu (hedef 3–5 dk) ve salt doğrusal tüketim geç bölgelerde Endurance Node'larının ekonomisini bozuyordu (Node fiyatları bu turda değişmez). F200'ün üstünde artmaz; Endless katları F195,5'in tüketimini kullanır. Node'lar tüketimi `max(0.4, Π(1 + stamina_drain_pct))` ile çarpar.
- **Ne zaman azalır:** kat savaşında, **Boss savaşında** (karar 12 Aralık 2026 (3): "Kesince dolmasın"; 13 Aralık 2026 (6), MC Round 3: Region Boss savaşında yarı hızla, ×0.5; 14 Aralık 2026 (3), MC Round 29: Boss savaşında Stamina 1'in altına inmez, Boss'a yenilgi yalnızca ölümle olur, kesimden sonraki kat kalan Stamina'yı harcar) ve kat geçişinde (Cruise ve New Ground). **Revive durağı ve Overrun katları Stamina harcamaz**; HUD bu sırada tüketim yazmaz.
- **Dolum yok (karar 12 Aralık 2026 (3), 13 Aralık 2026 (4), 17 Aralık 2026 Round 47 D):** kat kesimi, Boss kesimi ve Boss Pass Stamina'yı doldurmaz; Stamina run içinde yalnızca azalır; can da artık tam dolmaz: Max HP'nin 0.25'i kadar iyileşir, en çok Max HP'ye (`RunManager._boss_heal`; kullanıcı: "A boss kill should not fully refill HP (e.g. restore 25%)"). Run'ın tamamı tek Stamina çubuğudur: Boss'a giren oyuncu savaşı Stamina'sı bitmeden bitirmelidir; Stamina'ya yatırım yapmayan oyuncu bölgeleri geçse de yorulur, can ve Armor'a yatırım yapmayan Boss'ta ya da ileri katlarda ölür (test raporu, tasarımcı hedefi 1).
- **Ritim:** ilk run Node'suz ~62.4 sn sürer. Endurance I–II alındıkça bölge 1 rahatlar ve F10 Boss'u can ile dövüşülür; tüketim kat kat artar ve bölge 2'nin ortasında 0.45/sn olur. Her bölgenin kendi Endurance Node'u vardır (§6).
- **Kat iadesi kalktı (karar 17 Aralık 2026, Round 47 D):** savaşılan katın Stamina'sının bir payını geri veren iade (13 Aralık 2026) yoktur (kullanıcı: "Floor yada boss atlandığında stamina dolmayı kaldıralım"). Run uzunluğu korunsun diye tüketim ~×0,3'e indi (0.27 / 0.015 / 0.45); yeni denge sim'le ayarlanır.
- **Run Yorgunluğu (karar 12 Aralık 2026 (5), (6)):** run içinde girilen her yeni bölgede Stamina tüketimi ayrıca ×1 (`Formulas.run_fatigue_mult`; bölgenin kendi ×2.2 artışının üstüne). (6) ile çarpan 1'e indi (etkisiz): uzun katlarda dengeli build ikinci bölgesinde Stamina'sız kalıyordu; run'ı azalan iade ve Geç Yorgunluk sınırlar. Kural yerinde kalır, ayar olarak durur.
- **Geç Yorgunluk (karar 12 Aralık 2026 (5), (6), "even the best build should end by ~15 min"):** run 540 sn'yi geçince tüketim her 30 sn'de iki katına çıkar (`Formulas.late_fatigue_mult`, run saati `run.time`; ilk kez olduğunda ipucu). Neden: Max Stamina'sı çok büyük, katları yavaş geçen can odaklı build'lerde kat iadesi tüketimi karşılıyor ve bölge tabanlı yorgunluk run'ı durduramıyordu (ölçüldü: Geç Yorgunluk olmadan en uzun run 16 dk). **HUD (karar (6), "show it clearly on the HUD so the run end does not feel arbitrary"):** Stamina satırında başlamadan önceki son dakikada turuncu geri sayım rozeti ("Tired in 20s"), başlayınca kırmızı tüketim çarpanı ("Tired ×2"); üstüne gelince kural yazar (`hud.gd::_update_fatigue`).
- **Node'lar (Stamina dalı):** Endurance I–XI (Max Stamina), Steady Pace ve Deep Breath (tüketim azaltma).
- **Simülasyon:** run'ların ~%58.2'i Stamina bitince, kalanı ölümle sona erer.

| Bölge | Katlar | Ad | Tüketim (Stamina/sn) | Element avantajı |
|---|---|---|---|---|
| 1 | F1–F10 | Hearthwood Village | 0.27 | 25 |
| 2 | F11–F20 | Brambledeep Wilds | 0.42 | 25 |
| 3 | F21–F30 | Tidebreak Coast | 0.69 | 25 |
| 4 | F31–F40 | Windspire Ridge | 1.53 | 28 |
| 5 | F41–F50 | Cinderfall Caldera | 3.36 | 33 |
| 6 | F51–F60 | Elderbloom Canopy | 7.7 | 38 |
| 7 | F61–F70 | Ashen Hollow | 25.4 | 43 |
| 8 | F71–F80 | Sunspire Sanctum | 83.8 | 48 |
| 9 | F81–F90 | Nullveil Expanse | 277 | 53 |
| 10 | F91–F100 | Shattered Hearthwood | 913 | 58 |
| 11 | F101–F110 | Ironwall Bastion | 2.73K | 63 |
| 12 | F111–F120 | Stonebloom Keep | 3.37K | 68 |
| 13 | F121–F130 | Port Maris | 4.15K | 73 |
| 14 | F131–F140 | Cloudcrest Spire | 5.11K | 78 |
| 15 | F141–F150 | Pyreforge Foundry | 8.93K | 83 |
| 16 | F151–F160 | Sylvanhold Haven | 19.6K | 88 |
| 17 | F161–F170 | Gloomspire Ward | 43.2K | 93 |
| 18 | F171–F180 | Dawncrest Basilica | 95K | 98 |
| 19 | F181–F190 | Riftwatch Outpost | 209K | 100 |
| 20 | F191–F200 | Aurelia Capital | 460K | 100 |

Node'suz Max Stamina (Rekor Boss basamağı):

| Rekor Boss | Basamak | Node'suz Max Stamina |
|---|---|---|
| F90 ve altı | 0 | 20 |
| F100 | 1 | 28 |
| F110 | 2 | 39 |
| F120 | 3 | 55 |
| F130 | 4 | 77 |
| F140 | 5 | 108 |
| F150 | 6 | 151 |
| F160 | 7 | 211 |
| F170 | 8 | 295 |
| F180 | 9 | 413 |
| F190 ve üstü (Endless dahil) | 10 | 579 |

### 2.7. Oyun Modları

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
- **Düşman Girişi ve Menzil:** Monster'lar ekranın sağından, haritanın doğuş noktasından gelir (§2.3) ve ana karakterin dibine kadar yapışmak yerine rollerine göre belirli bir saldırı mesafesinde durur. Yakın dövüşçüler (Ön Sıra / Tank / Sürü) önde dururken menzilli yaratıklar (Arka Sıra) geride kalır.
- **Hedefleme Kuralları:**
- Standart Majimon'lar ön sıradakileri temizlemeden arka sıraya vuramaz.
- Attack ağacındaki Backline Focus Node'u ile seçilen 1 / 2 / 3 Majimon sınıfı doğrudan arka sıradaki menzilli Monster'lara odaklanabilir.
- **Mouse Attack** (manuel tıklama veya Auto-Strike) ekranın herhangi bir noktasındaki düşmanlara — arka sıra dahil — doğrudan hasar verebilir.
- **Element Kalkanı (Elemental Ward; Denge v5, kullanıcı kararı 10 Aralık 2026 (3)):** Act 2 canavarları Fusion olmayan Majimon'un hasarını F100'ün üstündeki her bölge için %10 azaltır (en çok %90; `Formulas.act2_ward`). **Fusion'lar ve Mouse tam vurur.** Böylece Fusion yapmayan, element kurmayan oyuncu Act 2'nin sonuna gidemez (sim: Fusion'sız oyuncu 25 saatte F190'da takılır, Fusion'lı oyuncu F200'e ~4.75 sa'te varır). Element Affinity Node'ları (§6) Fusion'ı iki elementin bonusuyla çarparak bu duvarın anahtarı olur.

**Kesinleşen hedefleme kuralları:**

- **Birincil hedef:** ana karaktere en yakın, sahnede **aktif** (doğmuş) düşmandır.
- **Ek hedefler:** bir saldırının vurduğu diğer düşmanlar (`targets` > 1), birincil hedefe en yakın düşmanlardır.
- **Focus / Spread (yaylım, §4.2):** baştan itibaren (karar 17 Aralık 2026, Round 49) her MajiMon'un saldırısı 3 parçalı yaylımdır. **Focus**'ta parçaların hepsi birincil hedefe gider. **Spread**'de birincil hasar parçalara eşit bölünür ve parçalar sırayla en yakın düşmanlara dağıtılır. Tek düşman varsa (ör. Boss) bütün yaylım ona gider. Toplam hasar iki modda da aynıdır; kontrol şansı parça başına `cc × pay` olur. Ek hedefler (`targets`) ve skill bölünmez.
- **Arka sıra:** Arka Sıra (menzilli) düşmanlara Majimon'lar ancak önlerinde Ön Sıra / Tank / Sürü kalmadığında vurabilir. İstisnalar:
  - Backline Focus ile seçilen sınıflar arka sıraya doğrudan vurabilir.
  - Mouse her yere vurur.
- **Düşmanın durma mesafesi:** düşmanlar `stop` mesafesine kadar yürür ve orada saldırır (§3.2).

### 3.2. Düşman Rolleri

| Rol | hp | dmg | interval (sn) | hız (px/sn) | durma (px) | resist | coin | menzilli | açılış |
|---|---|---|---|---|---|---|---|---|---|
| Ön Sıra | ×1 | ×1 | 1 | 100 | 30 | 0 | ×1 | hayır | F1 |
| Tank | ×2.5 | ×1.3 | 1.6 | 60 | 30 | 0.2 | ×2 | hayır | F6 |
| Arka Sıra | ×0.7 | ×0.6 | 1.8 | 90 | 200 | 0 | ×1.2 | evet | F4 |
| Sürü (x3 grup) | ×0.6 | ×0.21 | 0.7 | 150 | 30 | 0 | ×0.4 | hayır | F2 |
| Region Boss | §3.4 | §3.4 | 1.5 | 60 | 50 | 0.25 | §2.3 | hayır | her 10. kat |

- `hp` ve `dmg` çarpanları o katın temel eğrisine uygulanır (§3.3). `interval` = iki saldırı arası saniye; `resist` = aldığı hasarı azaltan direnç; `coin` = Ön Sıra'ya göre coin düşümü.
- **Rol açılış katları** (bu kattan önce o rolün yuvasına Ön Sıra gelir): Ön Sıra F1, Sürü F2, Arka Sıra F4, Tank F6.
- **Kat deseni** (`WAVE_PATTERN`; yuva i → `WAVE_PATTERN[3i mod 10]`; oyunda kat içindeki sıra rastgele karışır, Round 49):

| Yuva | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 | +8 | +9 |
|---|---|---|---|---|---|---|---|---|---|---|
| 0–9 | Ön | Ön | Sürü | Ön | Sürü | Ön | Arka | Ön | Arka | Tank |
| 10–19 | Ön | Ön | Sürü | Ön | Sürü | Ön | Arka | Ön | Arka | Tank |
| 20–29 | Ön | Ön | Sürü | Ön | Sürü | Ön | Arka | Ön | Arka | Tank |

İlk 20 yuva temeldir; Crowd Density her seviyede 10 yuva ekler. Rol, açılış katından önce Ön Sıra'dır.

### 3.3. Düşman Eğrileri

| Değer | Formül (F ≤ 200) | Endless (F > 200) |
|---|---|---|
| Ön Sıra HP | `HP(F) = 15 × 1.23^(Fe − 1)`; düşmanın canı `round(HP(F) × rol.hp)` (tam sayı, en az 1) | aynı formül, `Fe = max(186, F − 2 × Ascension)` (F > 186 için; Crown'dan sonra Act 2'nin son katları da geri çekilir, §8.2) |
| Ön Sıra hasarı (vuruş başı) | `DMG(F) = 1.2 × 1.14^(F − 1)` | Fe > 200 ise `DMG(200) × 1.2^(Fe − 200)`, değilse Act formülü Fe ile |
| MonCoin düşümü (Ön Sıra) | `1 × 1.24^(F − 1)` | aynı (gerçek kat F) |
| NodeCoin düşümü (Ön Sıra) | `1.2 × 1.18^(F − 1)` (Node Overflow ile 1.19) | aynı (gerçek kat F) |

- **Fe (düşman katı):** F ≤ 200 için `Fe = F`. Endless'ta Eternal Ascension düşmanları aşağı çeker; coin'ler her zaman gerçek kattan hesaplanır.
- **Gerçek düşüm:** `düşüm = temel × rol.coin × Π(1+moncoin_pct veya nodecoin_pct) × Rebirth çarpanı`. Lucky Drop tetiklenirse x2, Golden Crit varsa kritik öldürmede +%.
- **Rebirth çarpanı:** MonCoin için `10^R`, NodeCoin için `3^R`.
- **Tam sayı:** her düşüm Tam Sayı Kuralı ile tam sayıya çevrilir (§3.9). Arayüz kısaltılmış biçimde gösterir (§14.4).
- **Oyun başı ölçeği:** F1'de Ön Sıra 15 can ve vuruş başı 1.2 hasar; Mouse tabanı 2 hasardır. İlk Node'lar düz (+1 hasar, +5 can, +10 Stamina) verir; yüzde çarpanları sonradan gelir.

**Örnek katlar** (çarpansız temel değerler; tam F1–F200 tablosu Excel "Kat_Tablosu" sayfasındadır):

| Kat | Ön Sıra HP | Ön Sıra hasar | Boss HP | MonCoin (Ön) | NodeCoin (Ön) | NodeCoin (Overflow) | Bölge |
|---|---|---|---|---|---|---|---|
| F1 | 15 | 1.2 | — | 1 | 1.2 | 1.2 | Hearthwood Village |
| F2 | 18.4 | 1.37 | — | 1.24 | 1.42 | 1.43 | Hearthwood Village |
| F5 | 34.3 | 2.03 | — | 2.36 | 2.33 | 2.41 | Hearthwood Village |
| F10 | 96.7 | 3.9 | 19.3K | 6.93 | 5.32 | 5.74 | Hearthwood Village |
| F20 | 766 | 14.5 | 110K | 59.6 | 27.9 | 32.7 | Brambledeep Wilds |
| F30 | 6.07K | 53.6 | 777K | 512 | 146 | 186 | Tidebreak Coast |
| F40 | 48.1K | 199 | 10.6M | 4.4K | 763 | 1.06K | Windspire Ridge |
| F50 | 381K | 737 | 142M | 37.8K | 3.99K | 6.04K | Cinderfall Caldera |
| F60 | 3.02M | 2.73K | 1.42B | 325K | 20.9K | 34.4K | Elderbloom Canopy |
| F70 | 24M | 10.1K | 16.3B | 2.79M | 109K | 196K | Ashen Hollow |
| F80 | 190M | 37.6K | 149B | 24M | 573K | 1.12M | Sunspire Sanctum |
| F90 | 1.51B | 139K | 1.08T | 206M | 3M | 6.35M | Nullveil Expanse |
| F100 | 11.9B | 516K | 14.7T | 1.77B | 15.7M | 36.2M | Shattered Hearthwood |
| F110 | 94.6B | 1.91M | 68.9T | 15.2B | 82.1M | 206M | Ironwall Bastion |
| F120 | 750B | 7.09M | 707T | 131B | 430M | 1.17B | Stonebloom Keep |
| F150 | 373T | 361M | 960Qa | 83.1T | 61.6B | 217B | Pyreforge Foundry |
| F190 | 1.47Qi | 68.3B | 7.43Sx | 454Qa | 46.2T | 228T | Riftwatch Outpost |
| F200 | 11.7Qi | 253B | 94.3Sx | 3.9Qi | 242T | 1.3Qa | Aurelia Capital |
| F250 | 365Sx | 2.3Qa | 2.95Oc | 183Sx | 950Qa | 7.77Qi | Cinderfall Caldera |
| F300 | 11.4Oc | 21Qi | 92.2No | 8.57Oc | 3.73Sx | 46.5Sx | Shattered Hearthwood |
| F500 | 1.09e46 | 144Dc | 8.83e49 | 4.14e46 | 888Dc | 5.99e37 | Shattered Hearthwood |
| F750 | 3.27e68 | 8.97e54 | 2.64e72 | 9.39e69 | 8.29e53 | 4.61e56 | Pyreforge Foundry |
| F999 | 7.97e90 | 4.67e74 | 6.43e94 | 1.72e93 | 6.57e71 | 2.99e75 | Aurelia Capital |

Endless satırları Ascension 0 içindir; Ascension L'de düşman değerleri `F − 4L` katından okunur.

### 3.4. Boss, Öfke ve Kontrol Kuralları

| Kural | Değer |
|---|---|
| Boss HP | `HP(F) × 200 × sürü çarpanı^0.9` (Milestone: ek x1.3) × Act 1 bölge çarpanı `Formulas.boss_hp_region(F)` (Round 56 C; F10…F100: ×1 / ×0.72 / ×0.62 / ×0.85 / ×0.92 / ×1.3 / ×1.65 / ×1.7 / ×1.4 / ×1.7; Act 2 ve Endless'ta 1) |
| Boss normal vuruşu | `DMG(F) × 2` (karar 13 Aralık 2026 (9): 3 → 2, bölge istisnaları kaldırıldı), 1.5 sn arayla, direnç 0.25, hız 60 px/sn, durma 50 px |
| Boss Öfkesi | **İki adım, oyuncu için tek ad (Round 56 B, karar 28 Aralık 2026).** 1) Sakin açılış: savaşın ilk `Formulas.boss_calm_s(F)` saniyesinde (25 sn; bölge 5'ten sonra bölge başına −2 sn, en az 15 sn) Boss yalnızca düz vurur; süre dolunca görünür şekilde Öfke'ye girer (HUD'da `BOSS RAGE`, Boss'un çevresinde kısa bir patlama): yetenek sayaçları ve yüklü saldırı o an başlar. 2) Savaş 60 sn'yi geçerse Boss hasarı `x1.5^(1 + ⌊(t − 60) / 10⌋)` (aynı rozet çarpanı da yazar) |
| Kat Öfkesi | Bir katın canavar akışı 45 sn'de temizlenmezse (kalabalık duraklamasının tuttuğu süre sayılmaz, karar 13 Aralık 2026 (11)) tüm düşman hasarı `x1.5^(1 + ⌊(t − 45) / 5⌋)`. Ekranda kırmızı uyarı (`FLOOR RAGE`) gösterilir. |
| Yetenek hasar bütçesi | Bir Boss yeteneği kullanıldığında Boss, yeteneğin toplam hasar çarpanı kadar normal vuruşu atlar. Örnek: Heavy Strike 2.5x → sonraki normal vuruş 2.5 × aralık sonra gelir. Böylece yetenekler ortalama Boss DPS'ini değiştirmez, yalnızca ritim ve uyarı verir. |
| Milestone Faz 2 | %50 HP'de saldırı hızı +%25, yetenek bekleme süreleri −%20 (bütçe kuralı yine geçerli) |
| Boss yenilenmesi | "regen" kitine sahip Boss'lar saniyede Max HP'nin %1'ini yeniler. Mark veya Poison altında yenilenme durur. |
| Kontrol (Stun, Root, Freeze, Knockback, Pull) | Boss'ta süre x0.25 ("Stagger"), ardından 8 sn bağışıklık |
| İnfaz (Execute) | Boss'lar infaza bağışıktır. Execute, Boss'a yalnızca kart bonuslarını (Soul Siphon vb.) tetikler. |
| Max HP yüzdesi hasarı | Boss'ta /6 (Magma Tempest: %3 → %0.5) |
| Boss mermileri | Projectile Volley mermileri Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i) |
| Yüklü saldırı | Her Boss düzenli aralıkla bir saldırı yükler; oyuncu zayıf noktaya tıklayıp kesmezse Max HP'nin bir payı kadar can yakar (§3.10) |

**Boss yetenek şablonları:**

| id | oyundaki ad (EN) | bekleme (sn) | etki |
|---|---|---|---|
| heavy_strike | Heavy Strike | 6 | Ağır yakın darbe: 1.0 sn uyarı halkası, ardından normal hasarın 2.5 katı. |
| multi_strike | Multi-Strike | 7 | Çoklu darbe: 0.8 sn uyarı halkasından sonra 0.4 sn arayla 3 vuruş, her biri normal hasarın 0.8 katı. |
| projectile_volley | Projectile Volley | 8 | Mermi salvosu: 0.8 sn uyarı halkasından sonra 3 mermi, her biri normal hasarın 0.6 katı; mermiler Mouse ile vurulup yok edilebilir (mermi HP = Boss HP'nin %0.5'i). |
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
| Max HP | `round((20 + Σhero_hp_add) × V(L_vitality) × Π(1 + hero_hp_pct))`, `V(L) = (1 + 0.1·L) × 2^(L/10)`; run içinde Max HP büyüyünce (Vitality, kart, mal, sahneye giren sınıfın pasifi) mevcut can da o kadar artar (14 Aralık 2026 (3), MC Round 32) |
| Can yenileme / sn | `min(tavan, Σregen_pct × Π(1+regen_mult_pct)) × MaxHP`. Tavan 0.03 (Endless 0.04). LiajiMon/VerjiMon skill iyileşmesi (%3 / %6 Max HP) ayrıca eklenir ve tavana tabi değildir. |
| Armor | **Düşman hasarına göre azaltma (karar 12 Aralık 2026 (3), test raporu):** vuruşların kesilen payı `A / (A + 60 × katın vuruşu / Max HP)`, en az `0.5 × A` (karar 13 Aralık 2026 (7)), en çok 0.75 (Endless 0.8); A = Σarmor_pts (0.01 = +1 puan, toplamsal), katın vuruşu = Ön Sıra taban hasarı × Rebirth düşman çarpanı (`RunManager.floor_hit`). Her vuruşun en az %25'i (Endless %20) hep geçer. Bölgeler sertleştikçe aynı Armor daha az keser, can yatırımı onu yeniden güçlendirir: ilk Armor seviyesi erken bir vuruşun ~%2'sini keser, Act 1'de tam Armor I ~%20. Pay kat boyunca her vuruşa (Boss dahil) aynıdır; HUD bu payı gösterir (`Formulas.armor_reduction`). Vuruş başına bir eğri de denendi: Boss vuruşları (canın %5–25'i) Armor'u neredeyse sıfırladı ve F200 Milestone'u 15 run'a çıktı. Guard Armor'dan sonra çarpılır. |
| Saldıran sınırı | **Karar 13 Aralık 2026 (15), test oyuncusu MC Round 18:** kahramana aynı anda n canavar vuruyorsa ilk 4 tam, fazlası vuruşunun 0.3 payını verir; her vuruş `(cap + pay × (n − cap)) / n` ile ölçeklenir (`Formulas.crowd_hit_mult`). Kalabalık duraklaması (8) kalır; amaç 5–8 gövdelik yığılmanın kahramanı birkaç saniyede eritmemesi, katın temizlenme hızı değişmez. |
| Alınan vuruş hasarı | `max(1, düşman_hasarı × (1 − DR) × Öfke × [menzilli ise Π(1+ranged_dmg_taken_pct)] × [run'da henüz kesim yoksa 0.5])` (ilk kesime dek yumuşak vuruş: yavaş tıklayan yeni oyuncu da ilk NodeCoin'ini alır; 12 Aralık 2026 (3), `RunManager.first_kill_soft`) |
| Second Wind | Run başına 1 kez: can ≤ 0 olacağı an %30 Max HP ile kalır |
| Boss kesimi | Max HP'nin %25'i kadar iyileşir, en çok Max HP'ye (13 Aralık 2026 (4): tam dolum yok); Stamina dolmaz (12 Aralık 2026 (3), §2.6) |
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

| stat | tür | tavan | açıklama |
|---|---|---|---|
| `mouse_dmg_pct` | pct | — | Mouse Attack hasarı çarpanı |
| `mouse_dmg_add` | add | — | Mouse Attack taban hasarına düz eklenir (taban 3; Sharp Click I) |
| `majimon_dmg_pct` | pct | — | Tüm Majimon (temel/evolved/fusion) hasar çarpanı |
| `element_dmg_pct` | pct | — | element_dmg_pct:<element> — o elementin sınıfı (temel ve Evolved) ve onu içeren her Fusion; Fusion iki elementin çarpanını da alır |
| `class_dmg_pct` | pct | — | class_dmg_pct:<sınıf> — o sınıfın tüm formlarının (ve onu içeren Fusion'ların) hasarı |
| `class_speed_pct` | pct | — | class_speed_pct:<sınıf> — o sınıfın saldırı hızı |
| `speed_all_pct` | pct | — | Mouse + tüm Majimon saldırı hızı |
| `dmg_all_pct` | pct | — | Mouse + tüm Majimon hasarı (Fire pasifi, Eternal Power, Executioner's Mark sim değeri) |
| `boss_dmg_pct` | pct | — | Region Boss'lara karşı tüm hasar |
| `skill_dmg_pct` | pct | — | Majimon skill hasarı |
| `crit_chance_add` | add | 1 | Kritik şansı (mutlak, +0.02 = +%2). Sınıfın TABAN şansına eklenir; ortak tavan %100 |
| `crit_damage_add` | add | — | Kritik hasar çarpanına eklenir (taban x1.5) |
| `skill_haste` | add | 0.55 | Skill bekleme süresi azaltma (tavan 0.55; Chrono Overdrive veya Endless'ta 0.65) |
| `mouse_area_pct` | pct | — | Mouse Attack yarıçap çarpanı (taban 28 px × harita ölçeği) |
| `hero_hp_pct` | pct | — | Ana karakter Max HP çarpanı |
| `hero_hp_add` | add | — | Ana karakter taban Max HP'sine düz eklenir (taban 20; Vitality I) |
| `stamina_add` | add | — | Taban Max Stamina'ya düz eklenir (taban 20) |
| `stamina_pct` | pct | — | Max Stamina çarpanı |
| `stamina_drain_pct` | pct | — | Stamina tüketimi çarpanı (negatif = azalma; toplam çarpan en az 0.4) |
| `regen_pct` | add | 0.1 | Saniyede Max HP oranı kadar yenilenme (tavan 0.10; Endless 0.12) |
| `regen_mult_pct` | pct | — | Tüm yenilenme çarpanı (regen_pct'ye uygulanır, tavan sonrası değil önce) |
| `armor_pts` | add | — | Armor puanı (0.01 = +1): vuruşların kesilen payı A / (A + armor_k × katın vuruşu / Max HP), en çok armor_cap |
| `second_wind` | flag | — | Run başına 1 kez ölümcül hasarda %30 HP ile kalır |
| `ranged_dmg_taken_pct` | pct | — | Menzilli (Arka Sıra) düşmanlardan alınan hasar çarpanı (negatif = azalma) |
| `enemy_dps_taken_pct` | pct | — | SADECE SİMÜLASYON: kontrol kartlarının alınan hasara yaklaşık etkisi |
| `moncoin_pct` | pct | — | MonCoin kazanımı |
| `nodecoin_pct` | pct | — | NodeCoin kazanımı |
| `lucky_drop` | add | 1 | Öldürmede 2x MonCoin+NodeCoin düşme şansı |
| `crit_coin_bonus` | add | — | Kritik vuruşla öldürülen düşmandan +MonCoin oranı |
| `power_cost_pct` | pct | — | MajiMon Power satırlarının fiyat çarpanı (Trainer Node'ları, negatif; Round 47 A'da birim fiyatının yerine) |
| `upgrade_cap` | count | — | Realm Upgrade sert tavan eklentisi (taban 20; tavandaki satır alınmaz, Round 47 F) |
| `evolve_cost_pct` | pct | — | Evolve'un MonCoin fiyat çarpanı (Merge Mastery, negatif) |
| `fusion_transfer` | add | — | Fusion güç aktarım oranına eklenir (taban 1.00) |
| `wave_density` | count | — | Crowd Density: katın ek yuva grubu (seviye başına +density_slots yuva; taban floor_slots) |
| `enemy_speed_pct` | pct | — | Düşman yürüme hızı (Enemy Rush) |
| `trail_thin` | add | 0.3 | Geçilmiş katlarda canavar azaltma oranı (Trail Memory; tavan 0.30) |
| `auto_strike` | count | — | Auto-Strike seviyesi: imlecin altına otomatik Mouse vuruşu (hız `Formulas.auto_strike_rate`) |
| `auto_upgrade` | flag | — | Realm Upgrade otomatik alım (aç/kapa) |
| `head_start` | add | — | Run başı MonCoin: başlangıç katının bu kadar katlık geliri (Formulas.head_start_moncoin); >0 iken bitmiş bölgelerden başlanır |
| `auto_wave_start` | flag | — | Revive durağında kat kendiliğinden başlar (aç/kapa) |
| `swift_march` | flag | — | Kat geçişi floor_transition_s → swift_march_transition_s (Swift March) |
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
| `decree_per_weight` | add | — | Ordu hasarı x (1 + değer x form ağırlığı); Evolved form = 1, Fusion = 3 |
| `convergence_nova` | count | — | Her N. Majimon skill'i ekran çapı nova (o skill'in 5 katı) |

### 3.7. Hasar Hattı

**Mouse Attack**

- **Vuruş hasarı:** `(2 + Σmouse_dmg_add) × M(L_mouse) × Π(1+mouse_dmg_pct) × Π(1+dmg_all_pct) × [Boss ise Π(1+boss_dmg_pct)]`
- **Hız (kullanıcı kararı 10 Aralık 2026 (2), §18):**
  - **Elle:** oyuncu **tıkladığı kadar vurur**; her tıklama anında bir vuruştur, tıklamalar arasında bekleme ya da zamanlama yoktur (imlecin yanındaki bekleme halkası kaldırıldı). Tek sınır otomatik tıklayıcılara karşıdır: saniyede 10 vuruştan hızlı gelen tıklamalar yok sayılır. Attack Speed elle vuruşu etkilemez.
  - **Auto-Strike (Node, 5 seviye):** ana karakter **kendisi nişan alıp** vurur (kullanıcı kararı 13 Aralık 2026 (6), MC Round 3; imlecin yeri önemsizdir): hedef sim'in Mouse hedefidir (ön sıra varken en yakın Arka Sıra canavarı, yoksa en yakın canavar; `RunManager._sim_mouse_target`). Hızı `Formulas.auto_strike_rate` = 0.5 × (1 + seviye) × Π(1+speed_all_pct): 1. seviyede saniyede 1 vuruşla **yavaş başlar**, 5. seviyede "normal oyuncu" hızına (3 tık/sn) gelir, Attack Speed ile en çok bunun 2 katına çıkar. Elle tıklama Auto-Strike'ın **üstüne eklenir**. Savaş alanında **sağ tık** (ya da Realm Auto şeridindeki Strike anahtarı) Auto-Strike'ı açar / kapatır.
  - **Sim varsayımı:** `Formulas.mouse_rate` = max(normal oyuncu hızı × 0.75 isabet, Auto-Strike hızı). Oyuncu elle tıklar; Auto-Strike onu geçince o sayılır. Taban hasar bu hıza göre ayarlandı (2): oyun başı DPS'i önceki dengeyle aynıdır, hızlı tıklayan oyuncu daha çok vurur.
- **Büyü:** vuruş, ana karakterin elinden çıkan bir büyüdür. Büyü hedefe 0.12 sn'de uçar; yolu her atışta rastgele yukarıdan ya da aşağıdan kavis çizer. Hasar büyü **varınca** işlenir.
- **Hedef (kullanıcı kararı, §18):**
  - **Tek hedef (başlangıç):** hiç `mouse_area_pct` bonusu yokken vuruş yalnızca imlecin altındaki düşmana işler (birkaç düşman üst üsteyse merkezi imlece en yakın olan). Büyü o düşmanı izler. İmlecin altında düşman yoksa vuruş boşa gider.
  - **Alan:** ilk alan bonusuyla (Blast Radius, Wide Sweep, Void pasifi…) **ya da yerleşik alanla** vuruş alana döner: 28 px × Π(1+mouse_area_pct) × (1 + `Formulas.mouse_floor_area(F)`) yarıçapındaki **tüm** düşmanlar tam hasar alır. **Yerleşik alan (kullanıcı kararı 13 Aralık 2026 (6)):** bölge sayacı 1'i geçince bölge başına +0.2, en çok +1.5; Mouse Act 1 boyunca node'suz da alana vurur (geç oyunda tıklama değerini korur). İmleçteki halka bu yarıçapı gösterir.
  - **İsabet ölçüsü:** düşmanın isabet yarıçapı sprite yüksekliğinin yarısıdır (`Visuals.SPRITE_H`, role göre sabit; görsel dosyasına bağlı değildir). Sprite'ın görünen her yerine tıklamak isabet sayılır.
- **Kritik:** şans `0.05 + Σcrit_chance_add`, hasar `1.5 + Σcrit_damage_add`.

**Majimon (sınıf c, form f)**

- **Sınıf çarpanı:** `CM(c) = M(L_cp(c)) × Π(1+class_dmg_pct:c) × (1 + Adv(F) bölge avantajıysa)`. `Adv(F) = 0.25 + 0.25 × clamp((bölge sayacı − (5 − 1) / 2) / 5, 0, 3)` (§10.1; kat başına sürekli, karar 13 Aralık 2026 (4); bölge sayacı §2.3): ilerledikçe doğru elementle gelmek daha çok şey değiştirir.
- **Ortak çarpan:** `ORT = Π(1+majimon_dmg_pct) × Π(1+dmg_all_pct) × [Boss: Π(1+boss_dmg_pct)] × Decree`. `Decree = 1 + 0.35 × form ağırlığı` (Evolved form 1, Fusion 3; Round 56 E); yalnızca Sovereign's Decree kartı varken uygulanır.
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

### 3.9. Tam Sayı Kuralı

**Karar (§18, 8 Aralık 2026):** oyuncu hiçbir zaman kesirli bir vuruş, can ya da düşüm görmez ("4.2 değil, ya 4 ya 5").

- **Havuzlar:** düşman canı, ana karakterin Max HP'si ve Max Stamina en yakın tam sayıya yuvarlanır (en az 1).
- **Vuruşlar ve düşümler (ağırlıklı yuvarlama):** verilen ve alınan her vuruş ile her MonCoin / NodeCoin düşümü `roll_int(x)` ile tam sayıya çevrilir: `⌊x⌋`, kesir kısmı olasılığıyla `+1`; `x > 0` ise en az 1. Örnek: 5.4 hasar %60 olasılıkla 5, %40 olasılıkla 6 vurur. Beklenen değer korunduğu için denge formülleri değişmez.
- **Sürekli etkiler:** DoT, can yenileme, iyileşmeler ve Boss yenilenmesi kesirli olarak birikir ve tam puanlar hâlinde uygulanır.
- **Fiyatlar:** 1000 altındaki Upgrade, birim, Evolve ve Fusion fiyatları en yakın tam sayıya yuvarlanır (en az 1). Node fiyatları zaten tam sayıdır.
- **Büyük sayılar:** 10⁶ ve üstündeki vuruşlar yuvarlanmaz; arayüz zaten kısaltılmış gösterir (§14.4).
- **Rastgelelik:** ağırlıklı yuvarlama `RNG.combat_rng` kullanır (§14).

### 3.10. Oyuncunun Elleri: Yüklü Saldırı ve Sandık

**Karar (§18, 9 Aralık 2026 (7), Denge v4 adım 3):** oyun kendi kendine oynamaz; savaşın her dakikasında oyuncunun elle yaptığı bir iş vardır. Hiçbiri refleks istemez: pencereler geniştir, doğru anı seçmek yeter. Bu bölümdeki hiçbir şey otomatikleşmez (Auto-Strike zayıf noktayı kesmez, sandığı açmaz).

**Ana karakterin yetenekleri kaldırıldı (karar 17 Aralık 2026, Round 47 C):** Nova, Rally ve Guard (Q / W / E), düğmeleri, tuşları, kılavuzları ve başarımları oyundan çıktı. Ana karakterin elinde Mouse vuruşu ve Auto-Strike kalır; Majimon'ların kendi yetenekleri (§4) aynen sürer.

**Boss'un yüklü saldırısı** (her Region Boss; "Boss'lar can yakmalı"):

- Sakin açılış evresi bittikten 6 sn sonra (Round 56 B; F10–F50'de savaşın 31. saniyesi), sonra her 14 saniyede bir Boss bir saldırı **yükler**: 4 sn sürer; HUD uyarır (`ui.hud.boss_charge`) ve Boss'un yanında parlayan bir **zayıf nokta** belirir (daralan kırmızı halka kalan süreyi gösterir).
- Zayıf nokta hiçbir HUD kartının altına düşmez (alanın kartsız bölgesine çekilir, `world_view.gd::WEAK_SAFE`); yüklü saldırı sırasında üst çubuk Boss'un kalan canını can renginde gösterir; Özet açılınca düğmeler 0.6 sn tıklanmaz (MC Round 34).
- Boss kesiminden sonra hiç canavar kesilmeden Stamina biterse Özet sebebi "Boss defeated, Stamina spent" yazar (`ui.summary.cause_boss_spent`, `RunState.kills_at_boss_win`); Rebirth'ten sonra Node ağacı yeniden Root'ta açılır (MC Round 42).
- Oyuncu zayıf noktaya **elle tıklarsa** (yarıçap 30 px) saldırı kesilir: Boss 4 sn sersemler (saldırmaz) ve bu sürede +%50 hasar alır.
- Kesilmezse ana karakter Max HP'sinin %35'i kadar hasar alır (zırh işlemez) ve sonraki yüklü saldırı ×1.5 güçlenir (%35 → %52 → %79 → %118: dördüncü kesilmeyen saldırı öldürür).
- Hızlı ölen Boss (sakin evre + 6 sn'den kısa savaş) hiç yüklemez. Boss Pass'te ve atlanan katlarda Boss savaşı yoktur.

**Sandık:**

- Savaşılan (atlanmayan ve Overrun olmayan) her katın son canavarı düşünce %30 olasılıkla sahneye bir sandık düşer ve 12 sn bekler (son 3 saniyede yanıp söner).
- Elle tıklanınca katın toplam MonCoin + NodeCoin'inin %50'ini verir (`floor_coin_units × chest_floor_share`, düştüğü katın değerleriyle). Tıklanmazsa kaybolur.

**Simülasyon:** sim oyuncusu yüklü saldırıların %75'ini keser, sandıkların %80'ini toplar (`sim.with_hands`, `sim.chest_bonus`; ortalama etki olarak). Elle oynamayan oyuncu bu güçten yoksun kalır: elle oynamak belirgin biçimde kârlıdır.

## 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion

### 4.1. Temel Sınıflar ve Taban Statlar

| Temel form | dmg | hız | krit | hedef | ikincil | dot | özel | cc | skill x / hedef / cd | vuruş tipi |
|---|---|---|---|---|---|---|---|---|---|---|
| NajiMon (Normal) | 1.0 | 1.2 | 30% | 1 | 0 | 0 | — | 0.03 | 4× / 4 / 8s | Tekli / Ricochet |
| FajiMon (Fire) | 1.6 | 0.75 | 15% | 3 | 0.5 | 0.33 | — | 0 | 5× / 5 / 10s | Alan (AoE) |
| WajiMon (Water) | 1.1 | 1.1 | 15% | 2 | 0.4 | 0 | — | 0.08 | 4× / 5 / 9s | Tekli / Dalga |
| EajiMon (Earth) | 1.5 | 0.7 | 10% | 3 | 0.5 | 0.24 | — | 0.08 | 3.5× / 5 / 11s | Alan (AoE) |
| AajiMon (Air) | 0.9 | 1.5 | 20% | 3 | 0.6 | 0 | — | 0.05 | 3× / 6 / 10s | Delici (Pierce) |
| LajiMon (Light) | 1.2 | 1.05 | 30% | 1 | 0 | 0 | Mark 0.15 | 0 | 5× / 3 / 9s | Tekli / Sütun |
| VajiMon (Void) | 1.4 | 0.85 | 15% | 2 | 0.5 | 0 | Shred 0.3 | 0.04 | 6× / 5 / 12s | Temas / Kara Delik |
| LiajiMon (Life) | 1.0 | 1.15 | 10% | 2 | 0.5 | 0 | — | 0.08 | 3× / 5 / 10s | Çoklu Ok / Alan |
| DajiMon (Death) | 1.3 | 1 | 25% | 1 | 0 | 0 | İnfaz 0.08 | 0 | 4× / 5 / 10s | Tırpan / İnfaz |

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
- **Skill alanı (karar 12 Aralık 2026 (3), test raporu):** her sınıfın skill'i kendi alanına vurur; birincil hedef (Ana karaktere en yakın ön sıra canavarı) hep vurulur, ek hedefler yalnızca alanın içinden seçilir (`Army.area_targets`). Alan kısa bir süre yerde sınıfın renginde görünür (`P.skill_area_flash_s`). Boyutlar bölge 1 haritası için `content.SKILL_SHAPES`'tedir; Evolved alanı ×1.25 büyüktür, Fusion iki Evolved alanın birleşimine vurur. **Alan haritayla büyür** (`CombatSim.area_scale` = doğuş mesafesi / 300 px; koninin açısı değil menzili büyür): kamera haritayla uzaklaştığı için alan ekranda her bölgede aynı boyda görünür ve aynı payı kaplar.
  - **NajiMon (Sekme):** vurulan canavardan yakınındaki vurulmamış canavara seker.
  - **FajiMon (Koni):** Ana karakterden birincil hedefe açılan koni; menzil birincil hedefin 80 px ardına kadar.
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
- **Güç yalnızca Upgrade sekmesinden** (MajiMon Power, Skill Mastery, Pasif) ve Node / kart / mal çarpanlarından gelir. Eski ordunun birim sayısının yerini **birim eşdeğeri** alır: `n = 1 + 2.6 × L^0.67` (`Formulas.class_units`; L = sınıfın MajiMon Power seviyesi). Bu eğri eski sim oyuncusunun sınıf başına birim sayısına (F12 ~14, F50 ~37, F100 ~58) oturtuldu; böylece tek MajiMon eski ordunun yükünü taşır.
- **Güç:** temel formun DPS'i `n × dmg × hız × CM × ORT` (§3.7). Sınıfın fiyat çarpanı (`classes.json` `price`, `price_step`) artık MajiMon Power satırının fiyatını belirler (Trainer I–III Node'ları bu satırların fiyatını düşürür).

| Sınıf | Taban çarpan | Power büyümesi | Power L1 | Power L6 | Power L11 | Power L21 | Evolve (F25) |
|---|---|---|---|---|---|---|---|
| NajiMon | ×1.00 | ×1.2500 | 12 | 37 | 112 | 1.04K | 8.24K |
| FajiMon | ×1.50 | ×1.2485 | 18 | 55 | 166 | 1.52K | 12.4K |
| WajiMon | ×1.10 | ×1.2515 | 13 | 41 | 124 | 1.17K | 9.07K |
| EajiMon | ×1.40 | ×1.2485 | 17 | 51 | 155 | 1.42K | 11.5K |
| AajiMon | ×0.80 | ×1.2544 | 10 | 30 | 93 | 894 | 6.59K |
| LajiMon | ×1.25 | ×1.2500 | 15 | 46 | 140 | 1.3K | 10.3K |
| VajiMon | ×1.60 | ×1.2470 | 19 | 58 | 175 | 1.59K | 13.2K |
| LiajiMon | ×0.90 | ×1.2530 | 11 | 33 | 103 | 982 | 7.42K |
| DajiMon | ×1.75 | ×1.2454 | 21 | 63 | 189 | 1.69K | 14.4K |

Sahnede her sınıftan tek gövde vardır; altındaki **xN sayacı gücü** gösterir (birim eşdeğeri, yuvarlanır) ve eşiklerde saldırı görseli büyür (FajiMon örneği — tüm sınıflar kendi efektleriyle aynı eşikleri izler):

- **x1 FajiMon:** Saldırısı tek parçadır; vuruş efekti canavarın üstünde oynar (temel saldırıda uçan ışın çizilmez, §13.2).
- **x3 FajiMon:** (yaylım ve Focus / Spread anahtarı Round 49'dan beri baştan vardır, §3.1).
- **x6 FajiMon:** Gövdenin çevresinde element rengiyle hale yanar.
- Evolve alınabilecek durumdayken (Node alınmış, MonCoin yetiyor) gövdenin etrafında altın halka yanar.
- Eşikler veridedir: `stack_tier_volley` = 3, `stack_tier_trail` = 6 (birim eşdeğeri). Eşikler görseldir; güç birim eşdeğeriyle doğrusal artar, böylece sim ile oyun aynı kalır.
- **Focus / Spread:** her sınıf kartında baştan bir anahtar vardır (karar 17 Aralık 2026, Round 49). Sahnede temel formun altında sayaç (xN / Lv) yazmaz; Evolved ve Fusion da sayaç taşımaz (Round 56 E: yıldız yok). **Focus** bütün yaylımı tek düşmana (en yakın) yollar; Tank ve Boss'a karşı iyidir. **Spread** parçaları yakındaki farklı düşmanlara dağıtır; Sürü'de boşa giden (öldürmeyi aşan) hasarı azaltır. Seçim sınıf başınadır ve run'lar arasında kalır; ilk değer `volley_focus_default` (1 = Focus). Simülasyon Focus varsayar (§3.1).
- **MajiMon sekmesi** yalnızca sınıf kartlarını gösterir: ad, vuruş türü, Focus / Spread ve Evolve alanı (§4.3).

### 4.3. Evolve (Tier 2; karar 17 Aralık 2026, Round 47 B; tek alım: karar 28 Aralık 2026, Round 56 E)

- **Evolve Node'u alınmadan:** sınıf kartının Evolve alanında yalnızca **"?"** görünür (çubuk, Evolved adı, fiyat yok).
- **Node alındıktan sonra:** 10 parçalı çubuk (elindeki MonCoin'in Evolve fiyatına oranı) ve **Evolve** düğmesi; MonCoin yetince düğme açılır. Ödenince MajiMon o run boyunca Evolved forma geçer (yeni sprite, ad ve vuruş; temel form sahneden çıkar).
- **Fiyat:** `Formulas.evolve_cost(F, yoğunluk, price, çarpan)` = run'ın **başlangıç katının** 2 katlık MonCoin geliri × sınıfın `price`'ı × Merge Mastery × Rebirth MonCoin çarpanı; fiyat run boyu sabittir, 10 parçalı çubuk yalnızca dolar (karar 17 Aralık 2026, Round 49). Evolve Node'u alınmadan kartta yalnızca ipucusuz "?" görünür. **Evolve tek alımdır (karar 28 Aralık 2026, Round 56 E):** ★ aşaması yoktur; alınınca kart "Evolved" yazar, çubuk kalkar.
- **Tek satır:** sınıfın MajiMon Power satırı Evolve'dan sonra yerinde **"<Evolved ad> Power"** olur; temel seviyeler geçerli kalır ve ayrı satır olarak görünmez. Satır "Lv 0/40 · +30 base" biçiminde yazar (Evolve'dan sonra alınan seviye / kalan tavan · Evolve anındaki temel seviye; `RunState.evo_base`). Evolved satırın tavanı Upgrade Cap + 20'dir (`Spending.line_cap`).
- **Yoldan bağımsız:** güç ve fiyat yalnızca satırın **toplam** seviyesi L'nin fonksiyonudur; Lv 0'da, Lv 50'de ya da tavanda Evolve etmek aynı güce ve aynı toplam maliyete varır (test `R56 E3`).
- **Güç:** Evolved DPS = `Formulas.evolved_units(L) × dmg × hız × CM × ORT × StarRes`; `evolved_units(L)` = `class_units(L)` × 2 × 1.05^(L / 10) (`Formulas.evolve_row_mult`: Evolved form toplam seviyenin her 10'unda ×1.05 ek güç alır).
- **Twin Evolution** (Rebirth): Evolve anında %25 şansla satır +5 bedava seviye kazanır (tavanı aşabilir).
- **Evolved statlar:** kritik `taban krit + evo_crit_bonus + Σcrit_chance_add`. Hedef, ikincil, dot, skill ve kontrol değerleri Evolved satırından gelir.
- **Her run temel formda başlar.** **Evolved Start** Node'ları (sınıf başına bir tane, Evolve / Affinity Node'undan sonra, geç ve pahalı) o sınıfı run'a Evolved başlatır.
- **Harcama algoritmasında** Evolve bir adaydır; fiyatı 0.2 ile tartılır, en ucuz görünürse ona biriktirilir (§5.4). Otomasyon Evolve'u yalnızca Auto-Evolve (Rebirth) alınmışsa ve Auto-Upgrade açıkken yapar.
- **Star Resonance** (Rebirth): Evolved form hasarı `x(1 + 1)`, Fusion `x(1 + 1 × 3)` (yıldız sayılmaz; ad kaldı).

Her temel Majimon sınıfının kendi Node ağacındaki **Evolve Node**'u (1 MutateCoin) açıldığında MonCoin'le **Evolve** yapılabilir. Evolve edildiğinde sprite görseli, saldırı animasyonu ve skill mekaniği güçlenir; anında **×2 DPS sıçraması** sağlanır.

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
  - **Katlama:** `max(1, k × o elementi içeren farklı Fusion türü sayısı)`. `k` = 1, Passive Mastery ile 1.5. Bir tarif run'da bir kez alınır.
- **Kaynak türü:** her pasif ayrı bir **kaynaktır**; aynı stattaki Node ve kart kaynaklarıyla çarpılır.
- **Aktiflik:** pasifin Node'u alınmış ve o sınıfın herhangi bir formu sahnede olmalı. NajiMon/NovajiMon'un pasifi yoktur.

- **Tekil Pasif Kuralı:** Her Majimon sınıfının pasif yeteneği ilgili Node satın alındığında açılır ve Realm Upgrade menüsünden güçlendirilir. Bir sınıftan sahnede 1 adet bulunması pasifin devreye girmesi için yeterlidir; aynı sınıftan temel ve Evolved formun birlikte bulunması (örn. FajiMon + InfajiMon) pasifi ikiye katlamaz. Evolved formların pasif etkisi temel formlardan daha güçlüdür.
- **NajiMon İstisnası:** NajiMon ve NovajiMon'un pasif stat yeteneği yoktur; bunun yerine Fusion sisteminin zorunlu temel birimi ve yüksek kritik odaklı saf güç birimi olarak çalışır.
- **Fusion Pasif Katlaması:** Bir Fusion, içerdiği iki elementin pasifini de taşır (örn. StajiMon hem Fire hem Water pasifine sahiptir). Farklı Fusion türleri pasifi katlar: Sahnede InfajiMon içeren **3 farklı Fusion türü** varsa Fire pasifi **x3** güçlenir (Rebirth Passive Mastery ile her farklı tür +x1 yerine +x1.5 verir). Ancak aynı Fusion türünden birden fazla yıldız (★) bulunması pasifi katlamaz; oyuncuyu farklı kombinasyonlar kurmaya teşvik eder.

### 4.5. Elemental Fusion (Tier 3, Act 2)

- **Açılış:** 1. Rebirth'te zorunlu ilk RC Node'u Elemental Fusion (Root) alınınca Fusion sekmesi, Birleşim Masası ve Koleksiyon açılır.
- **Tarif:** NovajiMon + iki **farklı** elementin Evolved formu. 8 elementten 2'li seçim = **28 tarif**, sıra önemsizdir.
- **Tek alım (karar 28 Aralık 2026, Round 56 E):** bir tarif run'da **bir kez** alınır; fiyatı `Formulas.fusion_cost` = run'ın başlangıç katının 6 katlık MonCoin geliri × Rebirth MonCoin çarpanı (run boyu sabit; üç parçanın Evolve fiyatı kadar). Eski "çarpansız küçük ücret + yıldız harcama" kuralı kalktı.
- **Parçalar harcanmaz:** NovajiMon ve iki Evolved form Evolved kalır ve Fusion'ın yanında savaşmaya devam eder.
- **Fusion Power satırı (`fp:<tarif>`):** alınan her tarif Upgrade sekmesinde kendi satırını açar. Tavanı yoktur; fiyatı `Formulas.fusion_power_cost` = başlangıç katının 3 katlık geliri × 1.6^L; çarpanı `Formulas.fusion_units(L)` = 1 + 1 × L^1. Act 2'de MonCoin'in gittiği yer burasıdır (eski sınırsız ★ aşamalarının yerine).
- **Fusion gücü (DPS):**
  - `fusion_units(Fusion Power) × (u_naji × dmg_naji × hız_naji + u_A × dmg_A × hız_A + u_B × dmg_B × hız_B) × ortalama hız çarpanı × Aktarım × √(CM_A × CM_B) × ORT × StarRes`; `u` = parçanın **o anki** Evolved birim eşdeğeri (`Formulas.evolved_units`, §4.3), yani Fusion parçalarının Power satırlarıyla büyümeye devam eder.
  - **Aktarım:** `1 + Fusion Synergy (5 sv × 0.05) + Fusion Overdrive (0.30)`, en fazla 1.55.
  - **Bölge avantajı:** Fusion'a **bir kez** uygulanır, iki elementi de avantajlı olsa bile.
  - **StarRes:** Star Resonance ile `1 + 1 × 3`.
- **Fusion statları:**
  - Hız: iki elementin ortalaması.
  - Kritik: ikisinin büyüğü + 0.05.
  - Hedef: büyük Evolved hedef sayısı + 1.
  - İkincil hasar oranı: büyük olan.
  - DoT: toplam.
  - Skill çarpanı: Evolved ortalaması × 1.3; skill hedefi: büyük + 2; bekleme süresi: ortalama.
  - Mark, Shred ve İnfaz: büyük olan.
- **Yıldız yok (Round 56 E):** aynı tarif ikinci kez alınamaz; Fusion'ı güçlendiren şey parçalarının Power satırları ve kendi Fusion Power satırıdır.
- **Form ağırlığı:** Evolved form = 1, Fusion = 3 (`RunState.form_weight`). Sovereign's Decree (+%35 / ağırlık, toplamsal) bu ağırlığı kullanır.
- **Koleksiyonun hızı:** bir run'da alınabilen tarif sayısını MonCoin belirler (her tarif 6 katlık gelir); 28 tariflik koleksiyon birkaç run'a yayılır. Sim'de geç Act 2 run'ı 28 tarifin hepsini alır.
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
| MutateCoin (MC) | int | Bir Region Boss'u bu Rebirth döngüsünde **ilk kez** kesmek: 1 MC (Mutate Abundance I: 2, II: 3). Mutate Abundance II her Rebirth başında +2 MC. | Unlock ve Evolve Node'ları (her biri 1 MC; Unlock ayrıca sırasına göre NodeCoin ister, §6.1) | Korunur | Bakiye sıfırlanır; harcananlar Node'larla birlikte sıfırlanır |
| Rebirth Coin (RC) | int | Her Rebirth +1 RC. Endless'ta F200 üstü her yeni 10'luk Boss eşiğinin ilk kesimi +1 RC. | Rebirth ağacı; ağaç bitince Eternal Power | Korunur | **Korunur** (kalıcı) |

- **Taban eğriler:** `MonCoinBase(F) = 1 × 1.24^(F−1)`, `NodeCoinBase(F) = 1.2 × 1.18^(F−1)` (Node Overflow ile taban 1.19).
- **Rol coin çarpanı:** §3.2 tablosundaki `coin` sütunu (Ön Sıra 1.0, Tank 2.0, Arka Sıra 1.2, Sürü 0.4 × 3 kişi).
- **Tam sayı:** her düşüm Tam Sayı Kuralı ile tam sayıya çevrilir (§3.9); bakiyeler float tutulur ama küçük sayılarda hep tamdır. Ekranda §14.4 sayı biçimiyle gösterilir.
- **İlk run:** NodeCoin yalnızca canavar kesimiyle gelir; hiç kesim yapmayan run NodeCoin vermez, ilk run da dahil (kullanıcı kararı 12 Aralık 2026, §18). Root 1 NC'dir; ilk kesimde gelir (§6.2).
- **Endless:** coin'ler her zaman **gerçek kattan** hesaplanır; Eternal Ascension yalnızca düşman statlarını aşağı çeker (§8).

### 5.2. Realm Upgrade Menüsü (MonCoin, run içi)

| Satır | Taban fiyat (MonCoin) | Etki | Görünürlük | id |
|---|---|---|---|---|
| Mouse Attack | 4 | hasar × M(L) | her zaman | `mouse_attack` |
| Hero Vitality | 5 | Max HP × V(L) | her zaman | `hero_vitality` |
| {class} Gücü | 12 | hasar × M(L) | sınıf sahnedeyken | `class_power` |
| {class} Pasifi | 50 | pasif × P(L) | pasif Node'u alınmış ve sınıf sahnedeyken | `passive` |
| {class} Skill Ustalığı | 2K | skill hasarı × (1 + 0.1·L); fiyat ×4 / seviye | sınıf sahnedeyken (tavansız) | `skill_mastery` |

- **Fiyat:** `UpgradeCost(satır, L) = round_coin(taban × 1.25^L)` (1000 altında tam sayı, §3.9). L = mevcut seviye; ilk alım L=0 fiyatıdır. MonCoin kat başına ×1.24 büyüdüğü için oyuncu kat başına yaklaşık 1 seviye alır.
- **Hasar etkisi:** `M(L) = (1 + 0.1 × L) × 2^(L/10)`. Üs süreklidir; Godot'ta `pow(2.0, L / 10.0)`.
- **Hero Vitality etkisi:** `V(L) = (1 + 0.1 × L) × 2^(L/10)`. Seviye alındığında Max HP artar; mevcut can da aynı miktarda artar (iyileştirme değildir, fark eklenir).
- **Pasif etkisi:** `P(L) = 1 + 0.1 × L` (§4.4).
- **Sert tavan (karar 17 Aralık 2026, Round 47 F; Denge v3.1'in yumuşak tavanının yerine):** her satırın (Skill Mastery dahil) tavanı `20 + Upgrade Cap I/II`'dir: Upgrade Cap I seviye başına +20 (5 seviye: 40 / 60 / 80 / 100 / 120), Upgrade Cap II +30 (5 seviye: 270; üst Node'u Upgrade Cap I; Round 56 D, karar 28 Aralık 2026: F30'dan F100'e hiçbir satır tavanda beklemesin). Endless'ta tavan `+1 × (F − 200)` kadar esner. **Tavandaki satır alınmaz** (x1 / x10 / Max durur, otomatik alım geçer; `Spending.at_cap`); fiyat tavandan etkilenmez (`UpgradeCost(satır, L) = round_coin(taban × 1.25^L)`).
  - **Neden:** kullanıcı: "Önce Cap koyalım sonra oyuncu bu Upgrade cap alınca 20+ yapabilsin". MonCoin'in tavanda kalan kullanımı Evolve (tek alım; Evolved satırın tavanı +20), Act 2'de Fusion tarifleri ve tavansız Fusion Power satırlarıdır (Round 56 E).
  - Arayüzde satır `Lv n/20` yazar; tavanda ayrıntı satırı altın olur ve kısa "Lv 20/20 · At cap" der (uzun "Raise with Upgrade Cap node" ipucu satırın ve düğmenin üstüne gelince çıkar; ayrıntı metni satırı asla genişletmez, fiyat düğmeleri hep ekranda kalır: Round 54), düğme MAX olur; ilk kez tavana gelen satır kılavuzu açar (Upgrade Cap Node'unu gösterir).
- **Sınıfın kendi fiyatı (kullanıcı hata listesi #4, 13 Aralık 2026 (16)):** "<Sınıf> Gücü" satırının tabanı sınıfın birim fiyat çarpanıyla (`classes.json` `price`) çarpılır, büyümesi `upgrade_cost_growth × price_step^0.3`'dir (`sim.py::class_power_cost`, `Spending.base_cost` / `Spending.growth`): sınıflar aynı seviyede aynı fiyatta durmaz.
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

### 5.3. Birim Eşdeğeri, Evolve ve Fusion Fiyatları

- **Birim alımı yoktur (karar 17 Aralık 2026, Round 47 A):** sınıf başına tek MajiMon; gücünün birim eşdeğeri MajiMon Power seviyesinden gelir (§4.2). Trainer I–III Node'ları MajiMon Power satırlarının fiyatını düşürür.
- **Evolve:** run'ın başlangıç katının 2 katlık MonCoin geliri × sınıfın `price`'ı × Merge Mastery × Rebirth MonCoin çarpanı (§4.3).
- **Fusion tarifi:** run'ın başlangıç katının 6 katlık MonCoin geliri × Rebirth MonCoin çarpanı, tarif başına tek alım (§4.5). **Fusion Power** satırı: 3 katlık gelir × 1.6^L, tavansız.

| MajiMon Power seviyesi | Birim eşdeğeri |
|---|---|
| 0 | 1 |
| 1 | 3.6 |
| 3 | 6.43 |
| 5 | 8.64 |
| 10 | 13.2 |
| 20 | 20.3 |
| 40 | 31.8 |
| 60 | 41.4 |
| 100 | 57.9 |

| Başlangıç katı | Evolve | Fusion tarifi | Fusion Power L1 | L6 | L11 |
|---|---|---|---|---|---|
| 5 | 102 | 306 | 153 | 1.61K | 16.8K |
| 12 | 503 | 1.51K | 755 | 7.91K | 83K |
| 25 | 8.24K | 24.7K | 12.4K | 130K | 1.36M |
| 50 | 1.78M | 5.35M | 2.68M | 28.1M | 294M |
| 75 | 386M | 1.16B | 580M | 6.08B | 63.7B |
| 100 | 83.7B | 251B | 126B | 1.32T | 13.8T |
| 150 | 3.92Qa | 11.8Qa | 5.89Qa | 61.7Qa | 647Qa |

| Toplam Power seviyesi | Temel form | Evolved form | Evolved / temel |
|---|---|---|---|
| 0 | 1 | 2 | ×2 |
| 10 | 13.2 | 27.6 | ×2.1 |
| 20 | 20.3 | 44.9 | ×2.21 |
| 40 | 31.8 | 77.3 | ×2.43 |
| 60 | 41.4 | 111 | ×2.68 |
| 100 | 57.9 | 189 | ×3.26 |
| 140 | 72.3 | 286 | ×3.96 |

### 5.4. Harcama Önceliği ve Otomasyon

Otomatik harcama (Auto-Upgrade, Auto-Evolve ve Auto-Fusion) **aynı tek algoritmayı** kullanır. Simülasyon da bu algoritmayla oynar:

1. **Evolve öncelikli:** Evolve Node'u açık her sınıfın Evolve'u (tek alım) bir adaydır; Fusion açıksa sıradaki **yeni Fusion tarifi** de aynı ağırlıkla bir adaydır (Round 56 E); fiyatı 0.2 ile tartılarak karşılaştırılır (en ucuz görünürse ona biriktirilir).
2. **En ucuz aday:** açık adaylar şunlardır:
   - Mouse Attack ve Hero Vitality.
   - Sahnedeki her sınıfın Gücü, Skill Mastery'si ve aktif Pasifi.
   - Evolve aşamaları (1. adım).

   En ucuz (tartılmış) aday alınır. Yetmiyorsa döngü biter.
3. **Fusion (Round 56 E; "Fusion en son" kuralının yerine):** yeni tarif adım 1'deki ağırlıklı adaydır (NovajiMon ve iki farklı element Evolved iken; henüz alınmamış, parçalarının Power seviyesi en yüksek çift önce; `FusionTable.auto_choice`, sim `next_fusion`). Alınmış tariflerin Fusion Power satırları sıradan Upgrade satırlarıdır. Otomasyon yeni tarifi yalnızca Auto-Fusion Favorite açıkken ve favorilerden alır; Fusion Reserve tariflere ayrılır.

**Oyuncu kontrolleri (karar §18):** oyunu etkileyen anahtarlar Ayarlar ekranında değil, oyun sırasında elin altında olsun diye Realm'dedir.

- **Realm Auto şeridi** (sağ panelin altı, her sekmede görünür; §12.2):
  - **Upgrades** (`ui.auto.upgrades`): Auto-Upgrade Node'u. Mouse, Vitality, Güç ve Pasif adaylarını alır.
  - Auto Majimon anahtarı yoktur (Round 47 A). Auto-Evolve (Rebirth) alındıysa Upgrades anahtarı açıkken Evolve aşamaları da alınır.
  - **Cards** (`ui.auto.cards`): Auto-Pick Cards Node'u (§9.1).
  - Kilitli anahtar soluk ve kilit simgeli görünür; üstüne gelince onu açan Node'u söyler (`ui.auto.locked`). Bir otomasyon ilk kez alındığında anahtarı açık gelir.
- **Fusion sekmesinin altı** (Act 2; Act 1'de Fusion sekmesi gizlidir):
  - **Fusion Reserve** (%0–50, `ui.fusion.reserve`): her MonCoin gelirinin bu payı Fusion için ayrılan bir birikime (kumbara) eklenir. Otomatik harcama yalnızca kalan MonCoin'i kullanır. Fusion ücreti önce kumbaradan ödenir. Kumbara MonCoin bakiyesini aşamaz; manuel alımlar kumbarayı yok sayar.
  - **Excluded Classes** (`ui.fusion.exclude`): otomatik harcama bu sınıfları Evolve etmez. Manuel alım serbesttir.
  - Auto-Fusion Favorite anahtarı Favorites alt sekmesindedir.
- Bu seçimler profilde (`automation`) saklanır ve Rebirth'te korunur (§14.3).

**Otomatik alım en ucuzdan alır, sınırı yoktur (karar §18, 10 Aralık 2026 (6); "rekorun payına kadar" kuralının (10 Aralık 2026 (4)) yerine):** Auto-Upgrade açıkken her katta, MonCoin yettikçe **alınabilir en ucuz** satırı alır (Auto-Evolve ile Evolve de aday; Fusion Power satırları sıradan satır, yeni tarif Auto-Fusion Favorite ile; yukarıdaki harcama algoritması). Önceki alımlara, rekora ya da katın yeni olup olmamasına bakmaz; anahtar açıldığı an harcamaya başlar. Muscle Memory Node'ları, "By hand" durumu ve kılavuzu kaldırıldı. Kullanıcı: "Otomatik satın alma açınca alınabilir en ucuzdan satın almaya başlasın. Önceki satın alımlara dikkat etmesin." Oyuncunun elinde kalan işler: Evolve (Auto-Evolve'a dek), Boss'un yüklü saldırısı, sandıklar, tüccar, Node ağacı ve otomasyonu açılmamış alımlar (§3.10).

Manuel alım her zaman mümkündür. Otomatik alımlar aynı bütçeyi kullandığı için ayrı kuyruk tutulmaz: tek algoritma her MonCoin değişiminde (öldürme, kat sonu) bir kez çalışır.

**Run başı:** run seçilen başlangıç katından, açık her sınıfın tek MajiMon'u (temel formda) ve 0 MonCoin ile başlar; Head Start'ın başlangıç parası Revive durağında elle (ya da Auto-Upgrade açıkken bu algoritmayla) harcanır (§2.4).

### 5.4.1. MonCoin'e Anlamlı Harcama: Tüccar ve Skill Mastery

**Karar (§18, 9 Aralık 2026 (7), Denge v4 adım 5):** MonCoin yalnızca "en ucuz satırı al" değildir; oyuncu arada **neye yatıracağını seçer**.

**Tüccar (Merchant):**

- Savaşılan (atlanmayan ve Overrun olmayan) katlardan numarası `5` ile bitenlerin (F5, F15, F25, …) son canavarından sonra gelir. Kart hakları 10'lu katlarda geldiği için oyuncu **her 5 katta bir** seçim yapar.
- 3 mal sunar; **yalnızca biri** alınır. Teklif, alınana ya da bir sonraki Tüccar gelene kadar bekler (HUD'daki Merchant düğmesi; ekran oyunu durdurur). Oyuncu parası yetene kadar biriktirebilir.
- Fiyat = `ware_price` = mal çarpanı × 3 × `Formulas.shop_price_scale(F)` (karar 13 Aralık 2026 (6): kat sayısı bölge sayacı başına 0.7 azalır, en az 1; geç katlarda ~1 katın geliri) × teklifin geldiği katın toplam MonCoin geliri (oyuncunun o anki çarpanlarıyla) × 1.5^(o maldan bu run'da alınan). Fiyat teklif anında sabitlenir: ilerledikçe gelir büyür, mal ucuzlar; erken almak pahalıdır. Run'ın **ilk tüccarı** ×0.4 fiyatla satar (12 Aralık 2026 (3), test raporunun önerisi 6: F5'te mallar 153–192 MonCoin, oyuncunun elinde 26).
- Mallar run boyu sürer; aynı mal üst üste alınırsa bonusları **toplanır** (tek kaynak `shop`).
- Otomasyon Tüccar'dan alım yapmaz.

| Mal | id | Etki (run boyu; üst üste alınırsa toplanır) | Fiyat çarpanı |
|---|---|---|---|
| Whetstone | `whetstone` | Bu run'da Majimon hasarı +%10. | 1 |
| Focus Lens | `focus_lens` | Bu run'da Mouse hasarı +%15. | 0.8 |
| Heart Tonic | `heart_tonic` | Bu run'da Max HP +%15. | 0.8 |
| Trail Ration | `trail_ration` | Bu run'da Stamina tüketimi -%15. | 0.8 |
| Coin Purse | `coin_purse` | Bu run'da MonCoin kazancı +%10. | 1.2 |
| Node Ledger | `node_ledger` | Bu run'da NodeCoin kazancı +%6. | 1.5 |

**Skill Mastery (`sk:<sınıf>`):** MajiMon sekmesinde, sahnedeki her sınıf için üçüncü satır. Seviye başına o sınıfın **skill hasarı** +%10 (Evolved formu ve içinde olduğu Fusion'lar dahil; Fusion iki sınıfın ortalamasını alır). Fiyatı diğer satırlardan çok daha dik büyür (seviye başına ×4) ve seviye tavanı yoktur: geç oyunda biriken MonCoin'in pahalı, sınıfa özel hedefidir.

**Simülasyon:** sim oyuncusu Tüccar teklifi açıkken gelirinin %30'unu mal için biriktirir ve sıradaki tercihini (`sim_rank`) parası yetince alır; Skill Mastery "en ucuz aday" kuralına girer.

### 5.5. Matematiksel Omurga (neden bu sayılar)

- **Düşman canı:** kat başına ×1.23. MonCoin ×1.24 ve Upgrade fiyatı ×1.25 olduğundan oyuncu her satırda kat başına yaklaşık 1 seviye alır.
  - Tek seviyenin hasar etkisi `M(L+1)/M(L)`: L=10'da ×1.13, L=30'da ×1.10.
  - Oyuncu Mouse, ordu, Güç ve Pasif satırlarını birlikte büyütür, ama run içi toplam büyüme düşman canının ×1.23'ünün altında kalır.
  - Bu açık her katta birikir ve run'ı bitirir. Bu bir **koşu içi açık** (in-run deficit) tasarımıdır (Pecorella, Math of Idle Games I).
- **İkinci fren, Stamina:** savaş açığına ek olarak her bölge bir Stamina bütçesi ister (§2.6). Tüketim bölge başına ×2.2 artar; yalnızca hasara yatırım yapan oyuncu güçlü olsa da derine inemez.
- **Düşük sayılı oyun başı:** ilk Node'lar 1–2 NodeCoin'dir ve düz bonus verir (+1 Mouse hasarı, +5 can, +10 Stamina); fiyatlar ilerledikçe üstel büyür (§6.3). Benzer oyunların (Nodebuster vb.) "küçük tam sayılarla başla" yaklaşımıdır (§18).
- **Açığı kapatan kalıcı güç:** Node'lar, MC ile açılan sınıflar, Rebirth çarpanları. Node fiyatları her seviyenin hedef katından üretilir (§6.3). Böylece neredeyse her ölümde en az 1 Node seviyesi alınır.
- **NodeCoin ×1.18 < HP ×1.23:** aşağı katta farm yapmak NC/HP oranında verimsizdir (F100'de F1'in ~%1.6'sı). İlerlemenin yolu yeni katlardır.
- **Momentum Climb ekonomisi:** her run F1'den başladığı için oyuncu alt katların coin'ini de toplar. MonCoin ×1.24 büyüdüğü için F1 – B−10 arasının toplamı son katların küçük bir kısmıdır. Trail Memory dalga azaltsa da katın toplam coin'i korunur (§2.4).

## 6. Normal Node Ağacı (128 Node)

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
  - **Unlock:** 1 MutateCoin + NodeCoin ücreti, açılış sırasıyla 0 / 2K / 13K / 80K / 500K / 3M / 20M / 120M.
  - **Passive:** 1.5K / 97K / 1.8M / 20M / 150M / 2.1B / 24B / 510B.
  - **Affinity:** ilk sınıfta 8.5K / 180K / 2.7M / 69M / 5.4B, sekizincide 2.1T / 23T / 410T / 12Qa / 870Qa (seviye 1–5).
  - **Evolved Start:** 210M / 2.1B / 11B / 50B / 400B / 2.7T / 18T / 200T (NovajiMon'unki yuva dışıdır, kendi fiyatındadır).
  - Karo gerçek fiyatını gösterir; henüz açılmamış sınıfın Node'ları sıradaki yuvanın fiyatını gösterir ve ayrıntı panelinde "her yeni MajiMon daha pahalıdır" satırı vardır (`ui.nodes.slot_note`).
  - Profil sırayı ve her Node'a **gerçekten ödeneni** saklar (`Profile.node_paid`): respec tam olarak onu geri verir ve sırayı siler; şablon kendi sırasını yeniden oynar (`Profile.fill_template`); Rebirth sırayı siler. Eski kayıt (sürüm 1): sıra = ağaç sırası, yeniden ücret alınmaz, respec eski fiyatları geri verir (`SaveManager._to_v2`, `content.LEGACY_NODE_COSTS`).
- **Üst Node'lar (Round 56 D):** `evolve_<sınıf>`'ın üst Node'u `unlock_<sınıf>`'tır (Passive değil: Evolve için Passive almak gerekmez; çizgi aradaki Passive karosunun çevresinden dolanır, `node_tree_screen.gd::link_points`); Air / Void / Death'in Unlock'u Fire / Earth / Light'ın Unlock'una bağlıdır. **NovajiMon Evolve** 20K NodeCoin'dir, MutateCoin istemez.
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
2. İlk run **sıradan bir run'dır**: F1'den başlar, LunaMon ana karakterin yanındadır ve oyuncu Mouse ile savaşır. Run, can ya da Stamina bitince sona erer; Node'suz ~62.4 sn sürer (§2.6).
3. Özet ekranından sonra Node ekranında yalnızca parlayan Root görünür: **MajiMon Awakening (1 NC)**. NodeCoin yalnızca kesimle gelir: hiç kesim yapamayan oyuncu Root'u bir sonraki run'da alır (kullanıcı kararı 12 Aralık 2026).
4. Root alınınca NajiMon satın alımı, 4 dal ve Stamina gövdesi açılır.

Ara sahne yalnızca profilin ilk run'ından önce oynanır. Simülasyon da ilk run'ı bu kuralla oynar.

### 6.3. Fiyat Üretimi (tek formül)

Her NC Node seviyesi için bir **hedef kat** (`tf_L`) vardır. Bu kat, tipik oyuncunun o seviyeyi satın alması beklenen kattır ve `tools/calibrate.py` ile üretilir. Kalibrasyonun kuralı: planlanan seviyeler alınmış bir oyuncunun her kattaki savaş fazlası hedef değeri tutturur; hedef oyun başında düşüktür ve katla birlikte artar, Boss katlarında Boss'un kesilebilir olması da aranır (`calibrate.py`: `S_EARLY`, `S_TARGET`, `MILESTONE_S`). Böylece oyun başı zorlar ve ağaç gücü kat kat düzgün dağılır.

- **Fiyat:** `Fiyat(L) = yuvarla(10^(C(tf_L) + 0))`.
- **C(tf):** dayanak noktaları arasında doğrusal enterpolasyondur. Dayanaklar, o katta biten bir run'ın beklenen NodeCoin gelirinin sabit bir payıdır (`calibrate.py --fit`, `COST_FRACTION`); böylece her run birkaç Node seviyesi aldırır: F1 → 10^0.00, F2 → 10^0.58, F3 → 10^0.87, F4 → 10^1.07, F5 → 10^1.23, F6 → 10^1.37, F8 → 10^1.61, F10 → 10^1.81, F12 → 10^2.02, F14 → 10^2.18, F17 → 10^2.41, F20 → 10^2.64, F25 → 10^3.02, F30 → 10^3.55, F35 → 10^4.04, F40 → 10^4.63, F50 → 10^5.47, F60 → 10^6.47, F70 → 10^7.19, F80 → 10^8.35, F90 → 10^9.07, F100 → 10^9.79.
- **F100 sonrası:** kat başına +0.095 (Act 2 Node'ları; efektif kat = kat + 6.64 × Rebirth).
- **Seviye merdiveni (kullanıcı kararı 12 Aralık 2026 (2), §18):** bir seviye, önceki seviyenin en az ×g'si ve en az 1 fazlasıdır; hedef kattan gelen fiyat daha yüksekse o kalır. g = max(1.6, 4 − 0.4 × log10(L1 fiyatı)): ilk seviyesi 1 NC olan Node'da ×4 (1 → 4 → 16 → 64 → 260), pahalı Node'larda en az ×1.6. Böylece bir Node'un seviyeleri tek run'da değil birkaç run'a yayılarak alınır; ilk run (~10 NC) Endurance I'in 4. seviyesine (64 NC) ve Endurance II'ye (130 NC) yetmez (`content.apply_ladders`).
- **Basamak kuralı (kullanıcı kararı 10 Aralık 2026 (2), §18):** aynı ailenin bir üst basamağı doğrudan alt basamağa bağlıysa (Endurance I → II → … → XI, Majimon Might I → II), üst basamağın **ilk seviyesinin fiyatı, alt basamağın son iki seviyesinin fiyatları arasındadır** (5 seviyeli Node'da 4. ile 5. seviye arası). Böylece alt basamağı dört seviye alan oyuncu "biraz daha verip üst basamağı açayım mı" seçimini yapar; alt basamak neredeyse dolmadan üst basamağa para yetmez. Hesap (12 Aralık 2026 (2)): alt basamağın merdiveni önce kurulur; üst basamağın hedef kattan gelen ilk fiyatı alt basamağın sondan bir önceki seviyesini geçmiyorsa ikisinin geometrik ortasına çekilir; ham fiyat alt basamağın son seviyesini bir merdiven adımından az aşıyorsa da araya çekilir (12 Aralık 2026 (3): fiyat eğrisi gerilince Endurance VI–IX kuralın dışına taşıyordu; `content.apply_ladders`). Çok daha yüksekse (NajiMon Mastery II gibi 2. kademe duvarları, Critical Power III) o kalır.
- **2. kademe duvarları (12 Aralık 2026 (3), test raporunun önerisi 3):** Sharp Click II, Vitality II, Regeneration II ve NajiMon Mastery II'nin seviye hedef katları F37–43'e indi (`content.NODE_LEVEL_TF_FIX`); bir önceki anlamlı alımın ~×10–30'u kadardır (önce ×100'ün üstü, oyuncu ~2 saat anlamlı bir şey alamıyordu). Fiyat eğrisinin F10 sonrası gerilmesi 0.8, tf 10–35 arasında yükselip sonra sabit kalan kaldırması +0.6 (log10) olur (14 Aralık 2026 (2), MC Round 28: önce tf 10–20; F30 duvarı); ilk Node'lar (tf ≤ 10) değişmez. Bitirilen bölgeler atlanınca Act 1 2.1 saate inmişti; yalnızca gerilmeyle yapılınca F90 duvarı 14 run'a çıktı. Resolve yük başına 0.15 (önce 0.05). Steady Pace seviye başına −%10'dur (önce −%5).
- **Endurance III istisnası (kullanıcı kararı 12 Aralık 2026 (4)):** basamak kuralı korunur, yalnızca Endurance III'ün ilk seviyesi Endurance II'nin **son** seviyesinin ×2 katıdır (`content.CHAIN_ABOVE`; 4.1K → 8.2K) ve etkisi seviye başına +%50'dir (önce +%100): Endurance II dolmadan III'e para yetmez ve tek bir Node oyunu kırmaz. Endurance IV ve sonrası kurala göre III'ün son iki seviyesinin arasındadır.
- **Seviye sayısı (kullanıcı kararı 12 Aralık 2026 (2), §18):** Node'lar 1, 2, 3, 4 ya da 5 seviyelidir (1 seviyeli 48, 2 seviyeli 7, 3 seviyeli 20, 4 seviyeli 12, 5 seviyeli 41); oyuncu her Node'da 5 seviye almaz. Seviye sayısı değişen Node'larda toplam etki korunur, seviye başına değer büyür (örn. Endurance V: 2 × %100, Crit Chance I: 2 × %5; `content.RELEVEL`).
- **Oyun başı (karar §18):** ilk Node'lar 1–2 NodeCoin'dir (Endurance I ve Sharp Click I'in ilk seviyeleri 1 NC); fiyatlar hedef katla birlikte üstel büyür.
- **Yuvarlama:**
  - 100'ün altı tam sayıya yuvarlanır.
  - 100 ve üstü ilk 2 anlamlı basamağa yuvarlanır (1234 → 1200).
  - Yarım değerler yukarı yuvarlanır (16.5 → 17). Excel `ROUND` ve GDScript `round()` ile aynıdır; Python'un `round()` fonksiyonu (16.5 → 16) kullanılmaz.
  - Her seviye **ayrı** yuvarlanır. Tekli ve toplu alım aynı bedeli verir (inceleme s.3).
- **Yetişme kontrolü:** bir seviye o anda alınamıyorsa bile, oyuncu birkaç kat sonra o kadar NC'yi tek run'da kazanır. Simülasyonda NC'si yetmediği için hiç Node alamadan biten run yoktur.

| Dal | Node | MC Node | NC seviyesi | Tüm NC seviyeleri toplam bedeli |
|---|---|---|---|---|
| Root | 1 | 0 | 1 | 1 |
| NajiMon | 4 | 0 | 11 | 14.4M |
| Stamina | 13 | 0 | 53 | 1.38T |
| Health | 20 | 4 | 50 | 34.9Qa |
| Attack | 21 | 4 | 55 | 123Qa |
| Utility | 29 | 4 | 82 | 5.41Qa |
| Chance | 23 | 4 | 54 | 260Qa |
| Pact | 11 | 0 | 23 | 203B |
| Echo | 6 | 0 | 30 | 84.8Qa |
| **Toplam** | 128 | 16 | 359 | 508Qa |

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

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| MajiMon Awakening | `awakening` | — | 1 | NC | 1 | 1 | NajiMon satın almayı açar; ağacın dallarını görünür kılar. | (0,0) |
| NajiMon Mastery I | `naji_mastery_1` | MajiMon Awakening | 5 | NC | 65 / 210 / 930 / 3K / 9.8K | 10 / 10 / 20 / 20 / 20 | NajiMon/NovajiMon hasarı +%20, saldırı hızı +%5 (seviye başına). | (1,-1) |
| NajiMon Mastery II | `naji_mastery_2` | NajiMon Mastery I | 4 | NC | 540K / 1.1M / 2.7M / 7.3M | 42.5 / 46 / 50 / 54 | NajiMon/NovajiMon hasarı +%50, saldırı hızı +%10 (seviye başına). | (2,-2) |
| NovajiMon Evolve | `novaji_evolve` | NajiMon Mastery II | 1 | NC | 20K | — | NajiMon → NovajiMon Evolve'unu açar. | (3,-3) |
| Evolved Start: NovajiMon | `evo_start_naji` | NovajiMon Evolve | 1 | NC | 2.7M | — | Her run NajiMon, Evolved formu NovajiMon olarak başlar. | (4,-3) |

#### Stamina Gövdesi (Kuzey-Batı)

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Endurance I | `endurance_1` | MajiMon Awakening | 5 | NC | 1 / 4 / 16 / 64 / 260 | 1 / 2 / 2 / 2 / 3 | Max Stamina +10 (seviye başına). | (-1,-1) |
| Endurance II | `endurance_2` | Endurance I | 4 | NC | 130 / 410 / 1.3K / 4.1K | 3 / 5 / 8 / 9 | Max Stamina +45 (seviye başına). | (-2,-2) |
| Endurance III | `endurance_3` | Endurance II | 4 | NC | 8.2K / 20K / 49K / 120K | 13 / 14 / 17 / 19 | Max Stamina +%50 (seviye başına). | (-3,-3) |
| Endurance IV | `endurance_4` | Endurance III | 4 | NC | 77K / 160K / 330K / 670K | 24 / 25 / 28 / 29 | Max Stamina +%50 (seviye başına). | (-4,-4) |
| Endurance V | `endurance_5` | Endurance IV | 2 | NC | 470K / 810K | 35 / 44 | Max Stamina +%100 (seviye başına). | (-5,-5) |
| Endurance VI | `endurance_6` | Endurance V | 5 | NC | 620K / 1.1M / 1.9M / 3.2M / 7.3M | 45 / 46 / 48 / 50 / 54 | Max Stamina +%40 (seviye başına). | (-6,-6) |
| Endurance VII | `endurance_7` | Endurance VI | 4 | NC | 4.8M / 12M / 33M / 69M | 55 / 56 / 60 / 64 | Max Stamina +%50 (seviye başına). | (-7,-7) |
| Endurance VIII | `endurance_8` | Endurance VII | 2 | NC | 48M / 890M | 66 / 75 | Max Stamina +%100 (seviye başına). | (-8,-6) |
| Endurance IX | `endurance_9` | Endurance VIII | 5 | NC | 210M / 840M / 3.4B / 9.4B / 15B | 76 / 78 / 80 / 85 / 85 | Max Stamina +%40 (seviye başına). | (-7,-5) |
| Endurance X | `endurance_10` | Endurance IX | 4 | NC | 11B / 18B / 61B / 98B | 86 / 88 / 95 / 95 | Max Stamina +%50 (seviye başına). | (-6,-4) |
| Endurance XI | `endurance_11` | Endurance X | 5 | NC | 73B / 120B / 190B / 300B / 480B | 96 / 98 / 100 / 101 / 102 | Max Stamina +%40 (seviye başına). | (-5,-3) |
| Steady Pace | `steady_pace` | Endurance III | 4 | NC | 54K / 110K / 230K / 480K | 34 / 34 / 34 / 34 | Stamina tüketimi -%10 (seviye başına). | (-2,-4) |
| Deep Breath | `deep_breath` | Endurance V | 5 | NC | 83M / 130M / 210M / 340M / 540M | 65 / 65 / 65 / 65 / 66 | Stamina tüketimi -%5 (seviye başına). | (-4,-6) |

#### Health (Kuzey) — Water, Life

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Vitality I | `vitality_1` | MajiMon Awakening | 5 | NC | 23 / 79 / 270 / 930 / 3.2K | 6 / 9 / 10 / 10 / 20 | Ana karakter Max HP +5 (seviye başına). | (0,-1) |
| Regeneration I | `regen_1` | Vitality I | 4 | NC | 16K / 37K / 130K / 300K | 30 / 30 / 37 / 38 | Saniyede Max HP'nin %0.5'i kadar can yenileme (seviye başına; tavan %3/sn). | (-1,-2) |
| Trainer I | `recruit_1` | Vitality I | 3 | NC | 16K / 64K / 260K | 30 / 37 / 40 | MajiMon Power satırlarının fiyatı -%5 (seviye başına). | (0,-2) |
| Unlock: WajiMon | `unlock_water` | Vitality I | 1 | MC | 1 MC | — | WajiMon sınıfını açar. | (1,-2) |
| Regeneration II | `regen_2` | Regeneration I | 5 | NC | 200K / 490K / 920K / 1.7M / 3.2M | 40 / 42 / 44 / 46 / 48 | Tüm Health Regen etkisi +%25 (seviye başına; can yenilemeyi çarpar). | (-1,-3) |
| Vitality II | `vitality_2` | Trainer I | 5 | NC | 130K / 250K / 490K / 960K / 1.9M | 37 / 39 / 41 / 43 / 46 | Ana karakter Max HP +%35 (seviye başına). | (0,-3) |
| WajiMon Passive | `water_passive` | Unlock: WajiMon | 1 | NC | 1.5K | 22 | WajiMon Health Regen pasifini açar (Upgrade menüsünde geliştirilir). | (1,-3) |
| Unlock: LiajiMon | `unlock_life` | Regeneration II | 1 | MC | 1 MC | — | LiajiMon sınıfını açar. | (-1,-4) |
| Trainer II | `recruit_2` | Vitality II | 2 | NC | 5.7M / 9.1M | 53 / 53 | MajiMon Power satırlarının fiyatı -%10 (seviye başına). | (0,-4) |
| Evolve: TsujiMon | `evolve_water` | Unlock: WajiMon | 1 | MC | 1 MC | — | WajiMon → TsujiMon Evolve'unu açar. | (1,-4) |
| LiajiMon Passive | `life_passive` | Unlock: LiajiMon | 1 | NC | 1.5K | 22 | LiajiMon Max HP pasifini açar. | (-1,-5) |
| Vitality III | `vitality_3` | Trainer II | 2 | NC | 2.8B / 5.4B | 79 / 82 | Ana karakter Max HP +%125 (seviye başına). | (0,-5) |
| Evolve: VerjiMon | `evolve_life` | Unlock: LiajiMon | 1 | MC | 1 MC | — | LiajiMon → VerjiMon Evolve'unu açar. | (-1,-6) |
| Second Wind | `second_wind` | Vitality III | 1 | NC | 5.4B | 82 | Her run'da 1 kez can 0'a inince %30 HP ile hayatta kalır. | (0,-6) |
| Vitality IV | `vitality_4` | Second Wind | 4 | NC | 61T / 98T / 160T / 260T | — / — / — / — | Ana karakter Max HP +%100 (seviye başına). | (0,-7) |
| Trainer III | `recruit_3` | Second Wind | 5 | NC | 2.2Qa / 3.5Qa / 5.6Qa / 9Qa / 14Qa | — / — / — / — / — | MajiMon Power satırlarının fiyatı -%5 (seviye başına). | (1,-7) |
| Water Affinity | `water_affinity` | Evolve: TsujiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Su elementinin hasarı +%40 (seviye başına): WajiMon, Evolved formu ve Su içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (1,-5) |
| Life Affinity | `life_affinity` | Evolve: VerjiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Yaşam elementinin hasarı +%40 (seviye başına): LiajiMon, Evolved formu ve Yaşam içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (-1,-7) |
| Evolved Start: TsujiMon | `evo_start_water` | Water Affinity | 1 | NC | 210M | 70 | Her run WajiMon, Evolved formu TsujiMon olarak başlar. | (1,-6) |
| Evolved Start: VerjiMon | `evo_start_life` | Life Affinity | 1 | NC | 210M | 70 | Her run LiajiMon, Evolved formu VerjiMon olarak başlar. | (-1,-8) |

#### Attack (Doğu) — Fire, Air

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Sharp Click I | `sharp_click_1` | MajiMon Awakening | 5 | NC | 1 / 4 / 16 / 64 / 260 | 1 / 1 / 3 / 5 / 5 | Mouse Attack hasarı +1 (seviye başına). | (1,0) |
| Auto-Strike | `auto_strike` | Sharp Click I | 5 | NC | 23 / 79 / 270 / 930 / 3.2K | 6 / — / — / — / — | İmlecin altına kendiliğinden vurur: 1. seviyede saniyede 1 vuruş, her seviye +0,5 (Attack Speed ile hızlanır). Elle tıklamak her zaman ek vuruştur. | (2,-1) |
| Swift Strike I | `swift_strike_1` | Sharp Click I | 2 | NC | 8.5K / 130K | 28 / 37 | Mouse ve tüm Majimon Attack Speed +%25 (seviye başına). | (2,0) |
| Unlock: FajiMon | `unlock_fire` | Sharp Click I | 1 | MC | 1 MC | — | FajiMon sınıfını açar. | (2,1) |
| Sharp Click II | `sharp_click_2` | Auto-Strike | 4 | NC | 180K / 340K / 650K / 1.2M | 38 / 40 / 42 / 45 | Mouse Attack hasarı +%50 (seviye başına). | (3,-1) |
| Majimon Might I | `majimon_might_1` | Swift Strike I | 5 | NC | 320K / 580K / 1M / 1.8M / 3.2M | 40 / 40 / 43 / 45 / 46 | Tüm Majimon'ların düz vuruş ve skill hasarı +%25 (seviye başına). | (3,0) |
| FajiMon Passive | `fire_passive` | Unlock: FajiMon | 1 | NC | 1.5K | 22 | FajiMon Attack % pasifini açar. | (3,1) |
| Backline Focus | `backline_focus` | Sharp Click II | 3 | NC | 5.7M / 9.1M / 15M | 53 / 53 / 53 | Seçilen 1 / 2 / 3 Majimon sınıfı doğrudan arka sıradaki menzilli düşmanlara odaklanır. | (4,-1) |
| Majimon Might II | `majimon_might_2` | Majimon Might I | 3 | NC | 5.7M / 48M / 150M | 53 / 62 / 68 | Tüm Majimon hasarı +%75 (seviye başına). | (4,0) |
| Evolve: InfajiMon | `evolve_fire` | Unlock: FajiMon | 1 | MC | 1 MC | — | FajiMon → InfajiMon Evolve'unu açar. | (4,1) |
| Unlock: AajiMon | `unlock_air` | Unlock: FajiMon | 1 | MC | 1 MC | — | AajiMon sınıfını açar. | (4,2) |
| Swift Strike II | `swift_strike_2` | Backline Focus | 3 | NC | 370M / 890M / 2.1B | 72 / 75 / 78 | Mouse ve tüm Majimon Attack Speed +%25 (seviye başına). | (5,-1) |
| Skill Haste I | `skill_haste_1` | Majimon Might II | 5 | NC | 5.4B / 8.6B / 14B / 22B / 35B | 82 / 82 / 82 / 82 / 82 | Majimon skill bekleme süresi -%5 (seviye başına). | (5,0) |
| AajiMon Passive | `air_passive` | Unlock: AajiMon | 1 | NC | 1.5K | 22 | AajiMon Attack Speed % pasifini açar. | (5,2) |
| Majimon Might III | `majimon_might_3` | Skill Haste I | 3 | NC | 9.4B / 50B / 110B | 85 / 94 / 98 | Tüm Majimon hasarı +%125 (seviye başına). | (6,0) |
| Evolve: HurjiMon | `evolve_air` | Unlock: AajiMon | 1 | MC | 1 MC | — | AajiMon → HurjiMon Evolve'unu açar. | (6,2) |
| Skill Haste II | `skill_haste_2` | Majimon Might III | 3 | NC | 24Qa / 38Qa / 61Qa | — / — / — | Skill bekleme süresi -%10 (seviye başına; toplam tavan -%55). | (7,0) |
| Fire Affinity | `fire_affinity` | Evolve: InfajiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Ateş elementinin hasarı +%40 (seviye başına): FajiMon, Evolved formu ve Ateş içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (5,1) |
| Air Affinity | `air_affinity` | Evolve: HurjiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Hava elementinin hasarı +%40 (seviye başına): AajiMon, Evolved formu ve Hava içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (7,2) |
| Evolved Start: InfajiMon | `evo_start_fire` | Fire Affinity | 1 | NC | 210M | 70 | Her run FajiMon, Evolved formu InfajiMon olarak başlar. | (6,1) |
| Evolved Start: HurjiMon | `evo_start_air` | Air Affinity | 1 | NC | 210M | 70 | Her run AajiMon, Evolved formu HurjiMon olarak başlar. | (8,2) |

#### Utility (Batı) — Earth, Void

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Coin Gain I | `coin_gain_1` | MajiMon Awakening | 4 | NC | 51 / 170 / 930 / 8.5K | 9 / 10 / 20 / 28 | MonCoin kazanımı +%25 (seviye başına). | (-1,0) |
| Armor I | `armor_1` | Coin Gain I | 3 | NC | 930 / 8.5K / 24K | 20 / 28 / 30 | Ana karakter Armor +5 puan (seviye başına). Armor her vuruşu keser; katın vuruşu canına göre büyüdükçe daha az keser (en çok %75). | (-2,-1) |
| Crowd Density I | `wave_density_1` | Coin Gain I | 5 | NC | 16K / 64K / 150K / 350K / 810K | 30 / 35 / 37 / 39 / 40 | Her katta 10 canavar yuvası daha gelir (seviye başına); katın MonCoin ve NodeCoin'i de o oranda artar. Katlar uzar: Kat Öfkesi'ne daha çabuk varırsın. | (-2,0) |
| Blast Radius I | `blast_radius_1` | Coin Gain I | 3 | NC | 930 / 16K / 64K | 20 / 30 / 35 | Mouse vuruşun (yalnızca Mouse, Majimon'ların değil) tek hedef yerine bir çemberdeki her düşmana vurur; çember vurduğu yerde parlar. Yarıçap +%25 (seviye başına). | (-2,1) |
| Head Start I | `head_start` | Armor I | 5 | NC | 65 / 440 / 4.5K / 18K / 72K | 10 / 17 / 26 / 34 / 42 | Run, başlangıç katının 3 katlık MonCoin geliriyle başlar (seviye başına). Revive kendiliğinden son bitirdiğin bölgenin ilk katından başlar ve atlanan katlar coin vermez; bu Node olmadan run 0 MonCoin ile başlar. Revive'dan sonra parayı harcayıp Start Floor'a basarsın. | (-3,-1) |
| Auto-Upgrade | `auto_upgrade` | Head Start I | 1 | NC | 16K | 30 | Realm Upgrade menüsünü MonCoin oldukça en ucuzdan başlayarak otomatik alır (Auto şeridinden aç/kapa). | (-4,-2) |
| Auto Floor Start | `auto_wave_start` | Auto-Upgrade | 1 | NC | 29K | — | Revive'dan sonra, otomatik alım harcayınca kat kendiliğinden başlar (Auto şeridinden aç/kapa). | (-5,-2) |
| Coin Gain II | `coin_gain_2` | Crowd Density I | 5 | NC | 1.4M / 2.2M / 3.5M / 5.6M / 9M | 47 / 48 / 49 / 50 / 50 | MonCoin kazanımı +%35 (seviye başına). | (-3,0) |
| Unlock: EajiMon | `unlock_earth` | Blast Radius I | 1 | MC | 1 MC | — | EajiMon sınıfını açar. | (-3,1) |
| Upgrade Cap I | `upgrade_cap_1` | Armor I | 5 | NC | 340 / 3.3K / 13K / 52K / 69M | 16 / 25 / 31 / 37 / 64 | Realm Upgrade tavanı +20 (seviye başına; 20 → 40 → 60 → 80 → 100 → 120). Tavandaki satır bu Node olmadan yükselmez. | (-3,-2) |
| Node Harvester I | `node_harvester_1` | Coin Gain II | 4 | NC | 2.7M / 5.7M / 9.1M / 15M | 50 / 53 / 53 / 53 | NodeCoin kazanımı +%25 (seviye başına). | (-4,0) |
| EajiMon Passive | `earth_passive` | Unlock: EajiMon | 1 | NC | 1.5K | 22 | EajiMon Armor pasifini açar. | (-4,1) |
| Head Start II | `head_start_2` | Head Start I | 3 | NC | 1.8M / 7.2M / 29M | 48 / 56 / 64 | Run, başlangıç katının 8 katlık MonCoin geliriyle daha başlar (seviye başına). | (-4,-1) |
| Swift March | `swift_march` | Node Harvester I | 1 | NC | 5.7M | 53 | Kat geçişi 2 sn → 0,5 sn olur. | (-5,0) |
| Evolve: QuajiMon | `evolve_earth` | Unlock: EajiMon | 1 | MC | 1 MC | — | EajiMon → QuajiMon Evolve'unu açar. | (-5,1) |
| Unlock: VajiMon | `unlock_void` | Unlock: EajiMon | 1 | MC | 1 MC | — | VajiMon sınıfını açar. | (-5,2) |
| Enemy Rush | `wave_rush` | Head Start II | 3 | NC | 370M / 670M / 1.6B | 72 / 74 / 77 | Düşman yürüyüş hızı +%20 (seviye başına; hızlı farm için). | (-6,-1) |
| Node Harvester II | `node_harvester_2` | Swift March | 5 | NC | 370M / 590M / 1.2B / 1.9B / 3B | 72 / 73 / 76 / 77 / 79 | NodeCoin kazanımı +%35 (seviye başına). | (-6,0) |
| VajiMon Passive | `void_passive` | Unlock: VajiMon | 1 | NC | 1.5K | 22 | VajiMon Mouse Attack alanı pasifini açar. | (-6,2) |
| Merge Mastery | `merge_mastery` | Enemy Rush | 5 | NC | 5.4B / 8.6B / 14B / 22B / 35B | 82 / 82 / 82 / 82 / 82 | Evolve'un MonCoin fiyatı -%8 (seviye başına). | (-7,-1) |
| Coin Gain III | `coin_gain_3` | Node Harvester II | 3 | NC | 5.4B / 8.6B / 42B | 82 / 84 / 93 | MonCoin kazanımı +%100 (seviye başına). | (-7,0) |
| Evolve: SinjiMon | `evolve_void` | Unlock: VajiMon | 1 | MC | 1 MC | — | VajiMon → SinjiMon Evolve'unu açar. | (-7,2) |
| Head Start III | `head_start_3` | Merge Mastery | 2 | NC | 9.4B / 150B | 85 / 100 | Run, başlangıç katının 20 katlık MonCoin geliriyle daha başlar (seviye başına). | (-8,-1) |
| Fusion Synergy (Act 1'de mühürlü) | `fusion_synergy` | Coin Gain III | 5 | NC | 200T / 320T / 510T / 820T / 1.3Qa | — / — / — / — / — | Fusion'a aktarılan güç +%5 (seviye başına; %100 → %125). Act 1'de mühürlüdür. | (-8,0) |
| Upgrade Cap II | `upgrade_cap_2` | Upgrade Cap I | 5 | NC | 17B / 150B / 2.7T / 61T / 2.2Qa | 88 / 100 / 112 / 125 / 140 | Realm Upgrade tavanı +30 (seviye başına; 120 → 270). Endless'ta tavan her katta +1 esner. | (-4,-3) |
| Earth Affinity | `earth_affinity` | Evolve: QuajiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Toprak elementinin hasarı +%40 (seviye başına): EajiMon, Evolved formu ve Toprak içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (-6,1) |
| Void Affinity | `void_affinity` | Evolve: SinjiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Boşluk elementinin hasarı +%40 (seviye başına): VajiMon, Evolved formu ve Boşluk içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (-8,2) |
| Evolved Start: QuajiMon | `evo_start_earth` | Earth Affinity | 1 | NC | 210M | 70 | Her run EajiMon, Evolved formu QuajiMon olarak başlar. | (-7,1) |
| Evolved Start: SinjiMon | `evo_start_void` | Void Affinity | 1 | NC | 210M | 70 | Her run VajiMon, Evolved formu SinjiMon olarak başlar. | (-9,2) |

#### Chance (Güney) — Light, Death

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Crit Chance I | `crit_chance_1` | MajiMon Awakening | 2 | NC | 930 / 16K | 20 / 30 | Mouse ve tüm Majimon Crit Chance +%5 (seviye başına). | (0,1) |
| Crit Power I | `crit_power_1` | Crit Chance I | 3 | NC | 16K / 64K / 260K | 30 / 38 / 40 | Crit Damage çarpanı +0.25x (seviye başına; x1.50 → x2.25). | (0,2) |
| Card Luck I | `card_luck_1` | Crit Chance I | 5 | NC | 320K / 580K / 1M / 1.8M / 3.2M | 40 / 40 / 45 / 46 / 47 | Kart nadirlik ağırlığı: Common -3, Uncommon +1, Rare +2 (seviye başına). | (-1,2) |
| Unlock: LajiMon | `unlock_light` | Crit Chance I | 1 | MC | 1 MC | — | LajiMon sınıfını açar. | (1,2) |
| Lucky Drop I | `lucky_drop_1` | Crit Power I | 5 | NC | 2.7M / 4.3M / 6.9M / 11M / 18M | 50 / 50 / 53 / 53 / 53 | Düşman ölünce %5 şansla (seviye başına) 2x MonCoin & NodeCoin düşer. | (0,3) |
| Card Reroll | `card_reroll` | Card Luck I | 3 | NC | 5.7M / 9.1M / 15M | 53 / 53 / 53 | Her kart seçiminde 1 / 2 / 3 ücretsiz yenileme hakkı. | (-1,3) |
| Auto-Pick Cards | `auto_pick_cards` | Card Luck I | 1 | NC | 920K | 45 | Kart hakkı gelince seçim ekranı açılmadan teklifin en yüksek nadirlikteki kartı alınır (eşitlikte en soldaki; Reroll kullanılmaz). Realm Auto şeridinde aç/kapa. | (-2,3) |
| LajiMon Passive | `light_passive` | Unlock: LajiMon | 1 | NC | 1.5K | 22 | LajiMon Crit Chance pasifini açar. | (1,3) |
| Crit Chance II | `crit_chance_2` | Lucky Drop I | 3 | NC | 150M / 370M / 890M | 68 / 72 / 75 | Crit Chance +%5 (seviye başına; toplam tavan %100). | (0,4) |
| Trail Memory | `trail_memory` | Card Reroll | 3 | NC | 5.7M / 9.1M / 15M | 53 / 53 / 53 | Geçilmiş katlarda (Rekor Boss'a kadar) canavar sayısı -%10 (seviye başına; 20 → 14). Katın toplam MonCoin ve NodeCoin'i değişmez. | (-1,4) |
| Evolve: RadjiMon | `evolve_light` | Unlock: LajiMon | 1 | MC | 1 MC | — | LajiMon → RadjiMon Evolve'unu açar. | (1,4) |
| Unlock: DajiMon | `unlock_death` | Unlock: LajiMon | 1 | MC | 1 MC | — | DajiMon sınıfını açar. | (2,4) |
| Crit Power II | `crit_power_2` | Crit Chance II | 5 | NC | 670M / 1.2B / 1.9B / 3B / 4.8B | 74 / 76 / 77 / 79 / 79 | Crit Damage +0.35x (seviye başına). | (0,5) |
| Card Choice +1 | `card_choice` | Trail Memory | 1 | NC | 5.4B | 82 | Kart seçiminde 3 yerine 4 kart sunulur. | (-1,5) |
| DajiMon Passive | `death_passive` | Unlock: DajiMon | 1 | NC | 1.5K | 22 | DajiMon Crit Damage pasifini açar. | (2,5) |
| Crit Power III | `crit_power_3` | Crit Power II | 3 | NC | 110B / 1.3T / 2.1T | 98 / 109 / 111 | Crit Damage +1.25x (seviye başına). | (0,6) |
| Card Luck II | `card_luck_2` | Card Choice +1 | 5 | NC | 5.4B / 8.6B / 14B / 22B / 35B | 82 / 82 / 82 / 82 / 82 | Kart nadirlik ağırlığı: Common -3, Uncommon -1.6, Rare +0.4, Epic +2.2, Legendary +1.6, Mythic +0.4 (seviye başına). | (-1,6) |
| Evolve: ReajiMon | `evolve_death` | Unlock: DajiMon | 1 | MC | 1 MC | — | DajiMon → ReajiMon Evolve'unu açar. | (2,6) |
| Light Affinity | `light_affinity` | Evolve: RadjiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Işık elementinin hasarı +%40 (seviye başına): LajiMon, Evolved formu ve Işık içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (1,5) |
| Death Affinity | `death_affinity` | Evolve: ReajiMon | 5 | NC | 8.5K / 180K / 2.7M / 69M / 5.4B | 28 / 38 / 50 / 64 / 82 | Ölüm elementinin hasarı +%40 (seviye başına): DajiMon, Evolved formu ve Ölüm içeren her Fusion. Fusion iki elementinin bonusunu da çarparak alır. | (2,7) |
| Double Card | `double_card` | Card Luck II | 1 | NC | 260Qa | — | Boss kesince %20 şansla aynı tekliften 2. bir kart seçme hakkı. | (-1,7) |
| Evolved Start: RadjiMon | `evo_start_light` | Light Affinity | 1 | NC | 210M | 70 | Her run LajiMon, Evolved formu RadjiMon olarak başlar. | (1,6) |
| Evolved Start: ReajiMon | `evo_start_death` | Death Affinity | 1 | NC | 210M | 70 | Her run DajiMon, Evolved formu ReajiMon olarak başlar. | (2,8) |

#### Pact (Güney-Doğu) — sınıf bağları ve ödünleşimli yollar

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Kinship | `kinship` | MajiMon Awakening | 5 | NC | 8.5K / 34K / 140K / 560K / 2.2M | 28 / 34 / 40 / 46 / 52 | Sahnedeki her FARKLI Majimon sınıfı için Majimon hasarı +%2 (seviye başına). | (1,1) |
| Radiant Bond | `bond_radiant` | Kinship | 3 | NC | 490K / 1.4M / 4.4M | 42 / 47 / 52 | FajiMon ve LajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına). | (2,2) |
| Glass Cannon (dışlar: Iron Hide) | `glass_cannon` | Radiant Bond | 1 | NC | 2.7M | — | Tüm hasar +%35, Max HP −%30. Iron Hide ile birlikte alınamaz. | (3,2) |
| Iron Hide (dışlar: Glass Cannon) | `iron_hide` | Radiant Bond | 1 | NC | 2.7M | — | Max HP +%50, tüm hasar −%15. Glass Cannon ile birlikte alınamaz. | (2,3) |
| Wraith Bond | `bond_wraith` | Radiant Bond | 3 | NC | 20M / 57M / 150M | 58 / 63 / 68 | DajiMon ve AajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına). | (3,3) |
| Spellblade (dışlar: Beastmaster) | `spellblade` | Wraith Bond | 1 | NC | 69M | — | Mouse hasarı +%100, Majimon hasarı −%25. Beastmaster ile birlikte alınamaz. | (4,3) |
| Beastmaster (dışlar: Spellblade) | `beastmaster` | Wraith Bond | 1 | NC | 69M | — | Majimon hasarı +%30, Mouse hasarı −%50. Spellblade ile birlikte alınamaz. | (3,4) |
| Mire Bond | `bond_mire` | Wraith Bond | 3 | NC | 670M / 2.7B / 7.8B | 74 / 79 / 84 | WajiMon ve EajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına). | (4,4) |
| Marathoner (dışlar: Plunderer) | `marathoner` | Mire Bond | 1 | NC | 3.7B | — | Max Stamina +%30, MonCoin kazancı −%15. Plunderer ile birlikte alınamaz. | (5,4) |
| Plunderer (dışlar: Marathoner) | `plunderer` | Mire Bond | 1 | NC | 3.7B | — | MonCoin kazancı +%30, Max Stamina −%15. Marathoner ile birlikte alınamaz. | (4,5) |
| Cycle Bond | `bond_cycle` | Mire Bond | 3 | NC | 24B / 50B / 110B | 90 / 94 / 98 | VajiMon ve LiajiMon sınıfları birlikte sahnedeyken ikisinin hasarı +%20 (seviye başına). | (5,5) |

#### Echo (Güney-Batı) — Rebirth dalı

| Node | id | üst | sv | para | fiyatlar (L1…) | hedef kat | etki | ızgara |
|---|---|---|---|---|---|---|---|---|
| Echo of Might (R1) | `echo_might` | MajiMon Awakening | 5 | NC | 210M / 840M / 3.4B / 14B / 50B | 70 / 76 / 82 / 88 / 94 | Tüm hasar +%8 (seviye başına). 1. Rebirth'te açılır. | (-1,1) |
| Echo of Vigor (R2) | `echo_vigor` | Echo of Might | 5 | NC | 3.7B / 11B / 35B / 110B / 400B | 80 / 86 / 92 / 98 / 104 | Max HP +%10 (seviye başına). 2. Rebirth'te açılır. | (-2,2) |
| Echo of Fortune (R3) | `echo_fortune` | Echo of Vigor | 5 | NC | 24B / 73B / 250B / 1T / 4.4T | 90 / 96 / 102 / 108 / 114 | MonCoin kazancı +%8 (seviye başına). 3. Rebirth'te açılır. | (-3,3) |
| Echo of Tempo (R4) | `echo_tempo` | Echo of Fortune | 5 | NC | 150B / 640B / 2.7T / 11T / 48T | 100 / 106 / 112 / 118 / 124 | Tüm saldırı hızı +%3 (seviye başına). 4. Rebirth'te açılır. | (-4,4) |
| Echo of Endurance (R6) | `echo_endurance` | Echo of Tempo | 5 | NC | 5.6T / 23T / 98T / 410T / 1.7Qa | 115 / 121 / 127 / 133 / 139 | Max Stamina +%6 (seviye başına). 6. Rebirth'te açılır. | (-5,5) |
| Echo of Legacy (R8) | `echo_legacy` | Echo of Endurance | 5 | NC | 200T / 840T / 3.5Qa / 15Qa / 63Qa | 130 / 136 / 142 / 148 / 154 | NodeCoin kazancı +%8 (seviye başına). 8. Rebirth'te açılır. | (-6,6) |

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
- **Head Start ve Auto Floor Start (kullanıcı kararı 10 Aralık 2026 (3)):** Auto Floor Start anahtarı Node alınınca **kapalı** başlar; oyuncu Auto şeridinden açar (MC Round 25, `Profile.DEFAULT_AUTOMATION`). Utility dalında Auto-Upgrade'in yanında. **Head Start** (5 seviye) her run'a başlangıç katının seviye başına 3 katlık MonCoin gelirini verir (Head Start II / III: 8 / 20; Head Start II, Head Start I'e bağlıdır). **Upgrade Cap I** Head Start'a bağlı değildir: Head Start I ile aynı ebeveyne (Armor I) bağlanır (karar 17 Aralık 2026, Round 52) (`head_start`, `Formulas.head_start_moncoin`); oyuncu ordusunu Revive durağında kurar, sonra Start Floor'a basar (§2.4). **Auto Floor Start** (1 seviye, `auto_wave_start`) durağı otomatik alım harcadıktan hemen sonra kendiliğinden bitirir; Auto şeridindeki **Start** anahtarıyla açılıp kapanır.
- **Kat akışı Node'ları (kullanıcı kararı 10 Aralık 2026 (5)):** dalga kalktığı için **Wave Density** → **Crowd Density** oldu (seviye başına katın 10 yuva daha; katın coin'i o oranda artar), **Continuous Wave** → **Swift March** oldu (kat geçişi 2 sn → 0.5 sn), **Wave Rush** → **Enemy Rush** (etkisi aynı: düşman yürüme hızı).
- **Fiyat:** yeni Node'ların seviye hedef katları `content.NODE_LEVEL_TF`'tedir (kalibrasyon dosyasında kaydı olmayan Node'lar).
- **Fiyat gerilmesi (son ayar):** Node fiyat eğrisine tf 10'dan sonra `node_cost_stretch` (0.8 log10 / 90 kat) eklenir. İlk Node'lar 1–2 NC kalır; ileri Node'lar pahalanır. Neden: yetenekler, Tüccar, Skill Mastery ve yeni Node'lar oyuncuyu güçlendirdi; güç artışı bedavaya gelmesin diye ilerleme hızı NodeCoin tarafında dengelendi (§16).

## 7. Rebirth (Prestige) ve Act 2

### 7.1. Rebirth Basamakları, Haklar ve Çarpanlar

**Karar (§18, 9 Aralık 2026):** Act 2'de Rebirth başına kat sınırı yoktur. Oyuncu yalnızca iki yerde durur: **F100** (Act 1 biter) ve **F200** (Act 2 biter). Arada çıkabildiği kadar çıkar.

- **Çıkılabilen son kat:** ilk Rebirth'e kadar F100, ilk Rebirth'ten sonra F200, Crown ile F999 (`MaxFloor`).
- **Rebirth basamağı:** `Gate(R) = 100 + 10 × R` (F100, F110 … F190; R = yapılmış Rebirth sayısı). Bu katların Boss'u **kapı Boss'u**dur; döngüde ilk kez kesilince **1 Rebirth hakkı** kazandırır.
- **F100 (Act 1 sonu):** kapı Boss'u kesilince run biter ve **Rebirth ekranı** açılır. "Rebirth Yap" önerilendir; "Sonra" seçilirse döngüde kalınır, Rebirth düğmesi Node ekranında bekler, ama Act 2 ilk Rebirth'e kadar açılmaz.
- **Act 2 (F110 … F190):** kapı Boss'u kesilince run **durmaz**; hak birikir (HUD bildirimi, Özet'te ve Node ekranında gösterilir). Aynı run'da birden çok kapı Boss'u kesilebilir.
- **Biriken haklar:** `haklar = min(10, (Rekor Boss − 100) / 10 + 1) − R` (Rekor Boss ≥ F100 ise). Oyuncu istediği zaman Node ekranından Rebirth yapar; Rebirth **biriken hakların hepsini birden** kullanır: R o kadar artar, hak başına +1 RC gelir, sıfırlama bir kez yapılır (§7.2). Örnek: R1'de F130'a çıkan oyuncunun 3 hakkı vardır; Rebirth yapınca R4 olur ve 3 RC alır.
- **F200 (Act 2 sonu):** F200 Boss'u (Aurelia Capital) finaldir. Kesilince run biter, **Aurelia Sovereign Relic** düşer ve Crown of Eternity açılır (§7.4). O anda bekleyen Rebirth hakları **sıfırlama olmadan** işlenir; Crown'a her zaman R10 ile girilir.
- **Çarpanlar (kalıcı, R ile):**
  - MonCoin ×8^R.
  - NodeCoin ×3^R.
  - Her Rebirth +1 RC.
- **Düşmanlar da güçlenir (kullanıcı kararı, 9 Aralık 2026 (7)):**
  - **Düşman hasarı ×1.5^R** (`Formulas.rebirth_enemy_dmg_mult`; canları değişmez). MonCoin çarpanı Hero Vitality'yi büyüttüğü için düşman hasarı sabit kalırsa Act 2'de hiçbir düşman can yakamaz.
  - **Act 2 Boss canı:** F100'ün üstündeki her bölge için ×1.2 (`Formulas.boss_act2_mult`; F110 bir basamak, F200 10 basamak, Endless'ta F200 değerinde kalır). Dalga paketleri aynı basamaklarla ×1.15 büyür (`Formulas.pack_hp_mult`, Denge v5).
  - **Element Kalkanı (Denge v5):** Act 2 canavarları Fusion olmayan Majimon'a karşı bölge bölge dirençlidir (§3.1, `Formulas.act2_ward`); Act 2 Fusion'sız bitirilemez.
  - **Rebirth sonrası ilk katlar izlenmez:** ordunun bir anda erittiği katlar Overrun ile anında geçilir (§2.4); oyuncu saniyeler içinde gücünün yettiği kata gelir.
  - MonCoin çarpanı 10'dan 8'e indi. Daha düşük değerler (2–3) denendi: Act 2'nin sonu (F190–F200) bu coin'e göre kurulu olduğu için oyun kilitleniyor; asıl sorun (izleme) başlangıç katı ve Overrun ile çözüldü.

  NodeCoin çarpanı (×3), NodeCoin büyümesi 1.18 tabanında ≈ 6.64 kata eşittir. Act 2 Node fiyatlarının "efektif kat" kavramı buradan gelir (§6.3).

| R | Çıkılabilen son kat | Sıradaki hakkı veren Boss | MonCoin çarpanı | NodeCoin çarpanı | Toplam RC (Rebirth'ten) |
|---|---|---|---|---|---|
| 0 | F100 | F100 | ×1 | ×1 | 0 |
| 1 | F200 | F110 | ×8 | ×3 | 1 |
| 2 | F200 | F120 | ×64 | ×9 | 2 |
| 3 | F200 | F130 | ×512 | ×27 | 3 |
| 4 | F200 | F140 | ×4.1K | ×81 | 4 |
| 5 | F200 | F150 | ×32.8K | ×243 | 5 |
| 6 | F200 | F160 | ×262K | ×729 | 6 |
| 7 | F200 | F170 | ×2.1M | ×2.19K | 7 |
| 8 | F200 | F180 | ×16.8M | ×6.56K | 8 |
| 9 | F200 | F190 | ×134M | ×19.7K | 9 |
| 10 | F200 | — (F200 = Crown) | ×1.07B | ×59K | 10 |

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
- **Zorunlu ilk alım:** 1. Rebirth'te alınabilen tek Node **Elemental Fusion (Root)**dur (1 RC). Fusion masası R1'de açılır; ilk Fusion, oyuncu yeni ordusunu kurup NovajiMon'u ve iki farklı elementi Evolve ettiğinde alınır (inceleme s.5).
- **Satın alma koşulu:** bir Node için üstü alınmış olmalıdır. RC yalnızca Rebirth ekranında veya Node ekranının Rebirth sekmesinde harcanır.
- **Remembered Path:** Rebirth sonrası, kesilen en yüksek kapı Boss'unun 50 kat altına kadarki Boss'lar (R1: F50, R5: F90, R10: F140) bu döngüde "kesilmiş" sayılır. Rekor Boss oradan başlar ve Boss Pass hemen çalışır; MutateCoin'leri Rebirth anında verilir. Bu Boss'lar **başlangıç katı açmaz** (§2.4): Node ağacı sıfırlandığı için oyuncu F1'den başlar, ordusunu Overrun ve Boss Pass ile hızla yeniden kurar; bir bölgeyi oynayarak geçince oradan başlayabilir.
- **Swift Return:** her run, başlangıç katının 10 katlık MonCoin geliriyle daha başlar (Head Start'a eklenir, §2.4).
- **Simülasyonun RC sırası:** Elemental Fusion → Mutate Abundance I → Remembered Path → Veteran Squad → Swift Return → Auto-Evolve → Star Resonance → Fusion Overdrive → Twin Evolution → Mythic Awakening → Passive Mastery → Node Overflow → Mutate Abundance II → Keep Merge → Auto-Fusion → Auto-Node.

| Node | id | yol | bedel | üst | etki |
|---|---|---|---|---|---|
| Elemental Fusion (Root) | `rb_elemental_fusion` | Kök | 1 RC | — | Fusion menüsünü, 3'lü Birleşim Masası'nı ve Fusion Koleksiyonu'nu açar. 1. Rebirth'te zorunlu ilk adım. |
| Veteran Squad | `rb_auto_recruit` | Otomasyon | 1 RC | Elemental Fusion (Root) | Her run, her MajiMon'un MajiMon Power satırı 3 seviyeyle başlar. |
| Auto-Evolve | `rb_auto_evolve` | Otomasyon | 1 RC | Veteran Squad | Auto-Upgrade açıkken Evolve da otomatik alınır (sınıf başına bir kez; fiyatına yaklaşınca ona biriktirir). |
| Swift Return | `rb_swift_return` | Otomasyon | 1 RC | Veteran Squad | Her run, başlangıç katının 10 katlık MonCoin geliriyle daha başlar (Head Start'a eklenir). |
| Auto-Fusion Favorite | `rb_auto_fusion` | Otomasyon | 2 RC | Auto-Evolve | Favori Fusion tariflerini, parçaları Evolved olup MonCoin yetince otomatik alır. |
| Auto-Node Architect | `rb_auto_node` | Otomasyon | 2 RC | Swift Return | Seçili Node Template'ini run sonunda en ucuzdan başlayarak otomatik satın alır. |
| Mutate Abundance I | `rb_mutate_abundance_1` | Ekonomi | 1 RC | Elemental Fusion (Root) | Her Region Boss ilk kesimde 1 yerine 2 MutateCoin düşürür. |
| Remembered Path | `rb_remembered_path` | Ekonomi | 1 RC | Mutate Abundance I | Rebirth sonrası, kesilen en yüksek Rebirth basamağının 50 kat altına kadar olan Boss'lar kesilmiş sayılır (Rekor Boss R1: F50, R5: F90, R10: F140); Boss Pass ile geçilir ve MutateCoin'leri hemen verilir. |
| Mutate Abundance II | `rb_mutate_abundance_2` | Ekonomi | 2 RC | Mutate Abundance I | Her Region Boss ilk kesimde 3 MutateCoin düşürür ve her Rebirth başında +2 MutateCoin verir. |
| Node Overflow | `rb_node_overflow` | Ekonomi | 2 RC | Remembered Path | NodeCoin kat büyüme tabanı 1.18 → 1.19 olur (F100'de ~x2.3, F200'de ~x5.3 NodeCoin). |
| Keep Merge Mastery | `rb_keep_merge` | Ekonomi | 2 RC | Mutate Abundance II | Normal ağaçtaki Merge Mastery seviyeleri Rebirth'te sıfırlanmaz. |
| Star Resonance | `rb_star_resonance` | Füzyon & Güç | 1 RC | Elemental Fusion (Root) | Evolved MajiMon'lar +%100, Fusion'lar +%300 hasar verir. |
| Twin Evolution | `rb_twin_evolution` | Füzyon & Güç | 2 RC | Star Resonance | Evolve yapıldığında %25 şansla o MajiMon'un Power satırı +5 bedava seviye kazanır. |
| Fusion Overdrive | `rb_fusion_overdrive` | Füzyon & Güç | 2 RC | Star Resonance | Fusion'lara aktarılan güç +%30 (Synergy ile birlikte en fazla %155). |
| Passive Mastery | `rb_passive_mastery` | Füzyon & Güç | 2 RC | Fusion Overdrive | Farklı Fusion türlerinin pasif katlama katsayısı 1 yerine 1.5 olur. |
| Mythic Awakening | `rb_mythic_awakening` | Füzyon & Güç | 2 RC | Twin Evolution | Mythic kart ağırlığı x2 olur; Sovereign's Decree ve Cataclysmic Convergence kartları havuza girer. |
| Crown of Eternity | `rb_crown_of_eternity` | Gizli | Relic | — | F200 Boss'undan düşen Aurelia Sovereign Relic ile açılır; Endless Mode (F201–F999) başlar. |
| Eternal Power | `rb_eternal_power` | Gizli | 1 RC / alım | Crown of Eternity | Tüm RC Node'ları alındıktan sonra açılır. Her alımda tüm hasar +%10 ve Max HP +%10 (sınırsız, toplamsal). |

### 7.4. Crown of Eternity ve Eternal Power

- **Crown:** F200 Boss'u (ilk Rebirth'ten sonra erişilebilir) kesilince Aurelia Sovereign Relic düşer. Relic ile gizli Node **Crown of Eternity** açılır (RC bedeli yok) ve Endless Mode başlar. Bu run "Crown" sonucu ile biter; Endless ilerlemesi bir sonraki run'da başlar.
- **Eternal Power (tekrarlanabilir):** 16 RC Node'unun tamamı alındıktan sonra her 1 RC = +%10 tüm hasar ve +%10 Max HP.
  - Tek bir kaynaktır; seviyeleri **toplanır**: `dmg_all_pct += 0.10 × n`, `hero_hp_pct += 0.10 × n`.
  - Simülasyonda F999'a kadar ~64 seviye alınır.

## 8. Endless Mode (F201–F999)

### 8.1. Kurallar

- **Bölgeler:** F201'den itibaren 20 bölge baştan döngüsel tekrar eder: `bölge = ((F−1) div 10) mod 20 + 1`. F201–F210 Hearthwood Village, F391–F400 Aurelia Capital, F401 tekrar Hearthwood. Boss kitleri bölgeninkidir; görsel olarak "Eternal" renk paleti uygulanır.
- **Düşman eğrileri:**
  - **HP:** aynı eğriyle devam eder: `HP = 15 × 1.23^(F_d − 1)`.
  - **Hasar:** F200'den sonra kat başına ×1.2 büyür: `DMG = DMG(200) × 1.2^(F_d − 200)`.
  - Her ikisinde de `F_d` = düşman katıdır (§8.2).
- **Coin:** her zaman **gerçek kat** `F` ile hesaplanır (×10^10 Rebirth çarpanı dahil).
- **Milestone:** F250, F300 … F950 ve **F999 Final Boss**.
  - F999, 10. katın katı olmadığı halde canavar akışından sonra bir Boss'la biter. Bu Boss Milestone kurallarını kullanır (HP ×10 ×1.3, ödül ×20, %50'de Faz 2) ve kiti Aurelia Capital'dir.
  - F999 Boss'u kesilince final sahnesi oynar, "Sonsuzluk Tamamlandı" başarımı verilir ve profil `eternity_complete = true` olur. Oyuncu Endless'ta oynamaya devam edebilir; yeni kat açılmaz.
- **RC:** F200 üstü her yeni 10'luk Boss eşiğinin **ilk** kesimi +1 RC verir (F210, F220 … F990; toplam 79 RC). Profil `endless_rewarded` (ödenmiş en yüksek Endless Boss katı) tutar:
  - `yeni = max(0, (F − endless_rewarded) div 10)`.
  - Kesilen Boss katı `endless_rewarded`'dan büyükse `yeni` kadar RC verilir ve `endless_rewarded = F` yapılır.
  - Tekrar kesim, yeniden yükleme veya respec aynı eşiği yeniden ödüllendirmez (inceleme s.7).
- **Esneyen tavanlar ("tüm tavanlar esner"):**

| Tavan | Act 1–2 | Endless (F>200) |
|---|---|---|
| Realm Upgrade sert tavanı (§5.2) | 20 / 100 / 250 | + 1 × (F − 200) |
| Armor (hasar azaltma) | %75 | %80 |
| Health Regen | Max HP %3/sn | Max HP %4/sn |
| Skill Haste | %55 (Chrono Overdrive ile %65) | %65 |
| Kritik şansı | %100 | %100 (esnemez) |

### 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme)

- **Crown başlangıcı:** Crown of Eternity alınınca profil 5 Ascension seviyesiyle başlar. Ascension, F186'nın üstündeki her katı geri çeker (Act 2'nin son katları dahil), ama düşmanı F186 statlarının altına indirmez. Böylece Endless'ın ilk katları Crown'ı yeni almış oyuncu için rahattır ve ilk Boss (F210) duvar olmaz. Stamina bütçesi Endless'ta sabittir (10 basamak, §2.6); ilk Endless run'ı ölçümde ~10.7 dk sürer (önceki dengede 2 saatti).
- **Seviye kazanımı:** her Endless run'ında, run başındaki Endless rekorunun en fazla 10 kat altındaki (veya üstündeki) her Endless Boss kesimi **+1 Ascension yükü** verir. Yükler **run sonunda** profile eklenir: `asc += yük`.
- **Etki:** F186'nın üstündeki katlarda düşman `F_d = max(186, F − 2 × asc)` katının statlarıyla hesaplanır (Crown öncesinde asc = 0 olduğu için F_d = F). Coin'ler gerçek kattan gelir.
- **Neden dengeli:**
  - Her seviye düşmanı 2 kat geri çeker, ama yük yalnızca rekorun 10 kat bandında kazanılır.
  - Oyuncu rekoru geçemiyorsa band içindeki Boss'ları keserek yavaşça güçlenir. Geçiyorsa band yukarı kayar.
  - 2 < 10 olduğu için kaçak (runaway) güç oluşmaz.
  - Simülasyon: Crown'dan F999 Final Boss'una **6.61 saat**, 114 run (medyan 2 dk), Ascension 198, Eternal Power 64.
- **Neden geometrik NC fiyatlı Ascension yok:** simülasyonda iki durumdan birine düştü. Ya tek run'da 191 → 860 kaçağı ya da tamamen duraklama oldu (bıçak sırtı). Boss-bandı kuralı her iki uçtan da güvenlidir (§18).

### 8.3. Başlangıç Katı ve Sayı Hassasiyeti

- **Başlangıç:** Endless'ta da run F1'den başlar (Momentum Climb, §2.4). Bitirilmiş bölgelerin altı atlanır (Head Start ile), kalan geçilmiş katların çoğu ezici güçle anında düşer. Boss Pass, Ascension bandındaki (rekorun en fazla 10 kat altı) geçilen Boss'lar için Ascension yükünü de verir. Ölçülen tırmanış medyanı ~0 dk'dır.
- **Sayı türü:**
  - Tüm HP, hasar ve coin değerleri 64-bit float'tır; en büyük değer ~1.8 × 10^308.
  - F999'da coin ~10^105, Upgrade fiyatları ~10^101, düşman HP'si ~10^51 (Ascension sonrası). Float aralığı yeterlidir.
  - MC, RC, seviyeler, Ascension, kat ve eşik kimlikleri **int**'tir. "+1" farkları float'ta kaybolmaz (inceleme s.8).
- **Karşılaştırma:** satın alma kontrolü `bakiye >= fiyat × (1 − 1e−9)` ile yapılır. Böylece float yuvarlama yüzünden "yetiyor ama alınamıyor" durumu oluşmaz.

## 9. Roguelite Kart Sistemi (42 Kart)

### 9.1. Ne Zaman Kart Gelir

**Karar (§18, 7 Aralık 2026): kart Boss'tan bağımsızdır ve ekrana kendiliğinden gelmez.**

- **Kart Kilometre Taşı:** run'da her **10 kat** temizlenince 1 kart hakkı birikir (F10, F20, F30 …). Katın Boss'unun kesilmesi, Boss Pass ile geçilmesi ya da katın başlangıç katının altında atlanması fark etmez. F10'a 0 kartla girilir; F100 Boss'una F1'den gelen oyuncunun 9 kart hakkı vardır (inceleme s.4).
- **Select Card butonu:** biriken haklar HUD'da sağ üstte **Select Card** butonunda sayı rozetiyle bekler (`ui.card.select`, `ui.card.waiting`). Seçim ekranı **yalnızca oyuncu butona basınca** açılır; Overrun katlarında ekran sürekli kart ekranıyla bölünmez. İlk hak doğduğunda oyun durur ve kart kılavuzu Select Card butonunu gösterir (§12.4, `ui.guide.card_ready`).
- **Auto-Pick Cards (Node, karar §18):** Chance dalında, Card Luck I'in yanında 1 seviyelik Node. Alınınca Realm Auto şeridinde **Cards** anahtarı çıkar (`ui.auto.cards`; ilk alımda açık gelir). Anahtar açıkken hak doğduğu anda teklif üretilir ve **en yüksek nadirlikteki kart** alınır; eşitlikte en soldaki. Reroll kullanılmaz; Double Card tetiklenirse ikinci kart da aynı kuralla alınır. Seçim ekranı açılmaz, oyun durmaz; Select Card butonunun yerinde 2 sn `ui.card.auto_picked` bildirimi görünür. Anahtar açıldığında bekleyen haklar da hemen bu kuralla seçilir. Anahtar kapalıyken Select Card akışı aynen geçerlidir.
- **Seçim ekranı:** açıkken oyun durur. Bekleyen haklar sırayla gösterilir; her teklifin başlığında kazanıldığı kat yazar (`ui.card.milestone`). **Later** (`ui.card.later`) ekranı kapatır, kalan haklar beklemeye devam eder.
- **Teklifin oluşma anı:** teklif, o hak **ilk kez gösterildiğinde** üretilir ve kayda yazılır (§9.3 adım 7). Böylece uygunluk koşulları oyuncunun o anki ordusuna bakar; ekranı kapatıp açmak aynı teklifi getirir.
- **Run sonu:** seçilmemiş haklar run bitince silinir (kartlar zaten run'a özeldir). Özet ekranı kaç hakkın boşa gittiğini gösterir (`ui.summary.cards_unpicked`).
- **Simülasyon politikası:** sim oyuncusu bekleyen kartı hemen seçer; atlanan katların hakları Revive durağında seçilir (açma 1 sn + kart başına 3 sn). Kartlar Endless'ta tırmanış hızının önemli bir parçasıdır: hiç seçim yapmayan bir oyuncu simülasyonda F440 civarında takılır. Auto-Pick Cards alındıktan sonra sim oyuncusu anahtarı hep açık tutar: haklar anında ve süre harcamadan bu kuralla seçilir (sim bu Node'u en iyi kat ~F60 iken alır).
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
| Stone Skin | `stone_skin` | Common | — | 5 | Ana karakter Armor +4 puan | `armor_pts` 0.04 |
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
| Sovereign's Decree | `sovereigns_decree` | Mythic | Mythic Awakening + ≥1 Fusion | 1 | Sahnedeki her Evolved form tüm orduya +%35 hasar verir; bir Fusion 3 sayılır (toplamsal) | `decree_per_weight` 0.35 |
| Cataclysmic Convergence | `cataclysmic_convergence` | Mythic | Mythic Awakening + ≥2 Fusion | 1 | Her 10. Majimon skilli ekran çapında elementel nova patlatarak tüm efektleri uygular (o skillin 5 katı hasar) | `convergence_nova` 10 |

## 10. Dünya, 20 Bölge ve Bestiary

### 10.1. Element Avantaj Döngüsü

8 elementin ve NajiMon'un tamamı her bölgede anlamlı olsun diye iki temiz döngü uygulanır. Bölge avantajı tek bir sınıfla tüm oyunu geçmeyecek kadar dengeli, ancak element etkileşimini hissettirecek düzeyde ufak bir hasar/verim bonusu sağlar:

- **Doğa Döngüsü:** Fire > Earth (Grass) > Air > Water > Fire
- **Zıt Çiftler:** Life ↔ Death ve Light ↔ Void (birbirlerinin bölgelerinde avantajlı)
- **Nötr Bölgeler (Köy / Şehir / Başkent):** NajiMon ve NovajiMon ufak bonus alır.

**Sayısal kural:** avantajlı element ailesi o bölgede **+%25** hasar alır; bonus her 5 bölgede +%25 büyür (§3.7, tablo §2.6). İlerleyen bölgelerde doğru elementi getirmeyen build geride kalır. Aile şunları kapsar: temel form, Evolved form ve o elementi içeren Fusion'lar. Bonus sınıf çarpanına (`CM`) eklenir. Fusion'da iki element de avantajlı olsa bile **bir kez** uygulanır (§4.5). Nötr bölgelerde avantaj NajiMon/NovajiMon'a gider.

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
| Prolog (ilk run'dan önce) | Karanlık bildiri gelir. Ana karakter Hearthwood meydanında uyanır; LunaMon yanındadır. Canavarlar meydana akar ve ilk run başlar; LunaMon run boyunca ana karakterin yanında kalır. | Realm Collapse | Yeni profilde ilk Revive (§6.2) |
| F100 | Act 1 finali; ardından Rebirth ekranı ilk kez açılır, kilitli Fusion sekmesinin kilidi kırılır. | Hearthwood Stands | F100 Boss'u, R0 |
| Her Rebirth | Kısa "şehir kapısı" paneli (Ironwall Bastion → … → Riftwatch Outpost). | (şehir adı) | Rebirth (birden çok basamak atlandıysa varılan şehrin paneli) |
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
| Ana Menü | Oyun açılışı | Revive / Continue (yeni profilde doğrudan Realm'e girer; oynanmış profilde Node Tree'yi ya da bekleyen run'ı açar), Achievements, Ayarlar, Kayıt Profili / Karakter Adı (dolu yuvanın yanında iki tıklamalı **kayıt silme** düğmesi, §14.3), Çıkış. (Klasik "Start" butonu yerine "Revive" kullanılır.) |
| Realm (Ana Savaş Ekranı) | Ana Menü, Ölüm Özeti, Node Ağacı | Sol/orta sahnede 2D Top-Down savaş; sağ panelde Upgrade / MajiMon / Fusion sekmeleri; üstte Floor / kalan canavar / Coin HUD; köşede Retreat ve Duraklat butonları. |
| Boss Kart Seçim Ekranı | Her 10. Floor Boss ölümü (ve Skip Compensation başlangıcı) | Savaş duraklatılır; 3 (veya 4) nadirlik renkli kart sunulur. Card Reroll hakkı varsa yenileme butonu görünür. Seçim sonrası savaş devam eder. |
| Bölge Geçiş Ara Sahnesi | Boss + Kart seçimi sonrası | 3–5 panellik hafif animasyonlu dergi sayfası anlatımı; "Geç (Skip)" butonu bulunur (tekrarlı run'larda otomatik atlama seçeneği ayarlarda yer alır). |
| Ölüm / Run Özeti Ekranı | Ana karakter HP = 0 veya Retreat | Ulaşılan Floor, kesilen Monster, kazanılan NodeCoin/MutateCoin özeti. İki buton: Upgrade (Node Ağacı) ve Revive (Yeni Run). |
| Node & Rebirth Ağacı Ekranı | Ölüm Özeti veya Realm çıkışı | Pan & Zoom destekli etkileşimli ağaç. Üst barda coin bakiyeleri, 5 Template sekmesi, ücretsiz Respec butonu, Act 2 sonrası Rebirth Ağacı geçiş sekmesi, **başlangıç katı seçicisi** (Revive'ın solunda; F1, bölge başları ve en yüksek başlangıç; karar 10 Aralık 2026 (3)) ve Revive. |

**v2.0 ekran eklemeleri:**

| Ekran | Giriş | İşlev |
|---|---|---|
| Revive (seçim ekranı yok) | Ana Menü "Revive", Özet "Revive", Node Tree "Revive" | Realm'e Node Tree'de seçilen başlangıç katından girilir (§2.4). Harcanacak coin ya da kart varsa run **Revive durağında** bekler: alanın ortasında "Spend your MonCoin, then start the floor." satırı ve büyük altın **Start Floor** düğmesi (`hud.gd::_build_start_floor`); ilk kez bir kılavuz düğmeyi gösterir. Üst şeritte bölge etiketi `CRUISE` gösterilir; Rekor Boss'u geçince `New Ground` badge'i, ordunun erittiği katta `OVERRUN`. Boss Pass geçişinde kısa bildirim (`ui.climb.boss_pass`). Kart hakları sağ üstteki **Select Card** butonunda sayı rozetiyle birikir; seçim ekranı yalnızca butona basınca açılır (§9.1). |
| Rebirth Ekranı | F100 kapı Boss'u kesilince (Act 1 final ara sahnesinden sonra); Act 2'de hak biriktikçe Node ekranındaki Rebirth / Rebirth Tree düğmesi | Solda Rebirth özeti: bekleyen hak sayısı, kazanılacak RC, yeni çarpanlar, sıfırlananlar ve korunanlar; "Rebirth Yap" / "Sonra" butonları. Sağda RC ağacı. "Sonra" Node ekranına döner; Rebirth orada altın düğmeyle bekler. Rebirth'ten sonra kart "Devam" olur ve RC ağaçta harcanır. |
| Stamina çubuğu | Realm, sol alttaki durum kartı (HP çubuğunun üstü) | `Stamina x/y` ve azalırken saniyelik tüketim (`ui.hud.stamina_drain`); Revive durağında ve Overrun katlarında tüketim yazısı gizlenir (12 Aralık 2026 (3): eski "No Stamina cost" etiketi kaldırıldı). %25'in altında turuncuya döner ve bir kez `ui.hud.stamina_low` bildirimi çıkar (§2.6). |
| Realm Auto şeridi | Realm sağ panelinin altı (her sekmede) | Upgrades / Majimon / Cards otomasyon anahtarları (§5.4, §9.1). Oyunu etkileyen anahtarlar Ayarlar'da değil buradadır. |
| Fusion sekmesi → harcama kuralları | Fusion sekmesinin altı | Fusion Reserve kaydırıcısı ve Excluded Classes çipleri (§5.4). |
| Ascension Paneli (Endless) | Node ekranındaki Endless düğmesi; F999 final sahnesinden sonra | Ascension seviyesi ve Endless rekoru; üç kart: düşman kat kaydırması (−2 × seviye), kazanılmış RC eşikleri, Eternal Power. F201 → F999 ilerleme çubuğu (rekor, sıradaki Milestone, Final Boss), rekorun çevresindeki Boss eşikleri ("RC earned" / "Next") ve band ipucu. Revive buradan da yapılır. |

### 12.2. Realm HUD ve Panel Yerleşimi

- **Üst Şerit (Bilgi Barı):** Bölge adı & avantajlı element ikonu, Floor X, kalan canavar sayısı (`Enemies 37/60`; Boss savaşında `Region Boss`) ve katın ilerleme çubuğu, aktif coin sayaçları (MonCoin, NodeCoin, MutateCoin, Act 2'de Rebirth Coin).
- **Sol Alt / Karakter Altı:** Ana karakter Can Barı (HP + anlık Regen/sn göstergesi), aktif Armor yüzdesi ve toplanan Roguelite Kart ikonları (üzerine gelince tooltip).
- **Sağ Panel (3 Sekmeli Satın Alma Alanı):**
- Upgrade Sekmesi: Mouse Attack ve her açık Majimon grubu için katlanabilir/gruplu stat ve pasif geliştirme kartları (x1 / x10 / Max toplu alım butonları).
- MajiMon Sekmesi (karar 17 Aralık 2026, Round 47): yalnızca açılmış sınıflar görünür; alım arayüzü yoktur (sınıf başına tek MajiMon). Her sınıf kartında Evolve alanı bulunur: Evolve Node'u alınmadan yalnızca **"?"**, alındıktan sonra MonCoin'in Evolve fiyatına oranını gösteren **10 parçalı çubuk** ve **Evolve** düğmesi (MonCoin yetince parlar; alınınca "Evolved" yazar ve çubuk kalkar, Round 56 E). Evolve'dan sonra Upgrade sekmesinde sınıfın satırı yerinde "<Evolved ad> Power" olur ("Lv 0/40 · +30 base"). x3 yaylımı başlayınca kartta **Focus / Spread** anahtarı görünür (§4.2–4.3).
- Fusion Sekmesi: Act 1 boyunca üzerinde kilit simgesi vardır ve içeriği gizlidir. Act 2'de açıldığında üstte **Envanter** (NovajiMon + Evolved formlar), altta **3'lü Birleşim Masası** ve yan sekmede **Template / Collection (Favoriler & Tek Tık Hızlı Satın Alma)** bulunur.
- **Sağ Üst / Köşe Kontrolleri:** Retreat butonu, Duraklat / Ayarlar ikonu.
- **DPS metre (karar 9 Aralık 2026):** savaş alanının solunda, kat kartının altında küçük bir düğme vardır; tıklanınca altında bir liste açılır, yeniden tıklanınca kapanır (durum ayarlarda saklanır). Liste bu run'da kimin ne kadar hasar verdiğini gösterir: Mouse, her Majimon formu (temel ve Evolved ayrı), her Fusion ve kart etkileri. Satırlar en çok hasar verenden başlar; her satırda son 10 saniyelik savaşın hasar/sn değeri ve run içindeki payı (%) yazar. Öldürme fazlası hasar sayılmaz; zamanla işleyen hasar onu uygulayan forma yazılır. Liste ana karakteri kapatmaz ve tıklamaları engellemez.

**v2.0 notları:**

- **Tavan etiketi:** Upgrade satırı tavana yaklaşınca `cap N` yazar; tavan aşılınca etiket `over cap` olur (tavan yumuşaktır, alım durmaz; fiyat ipucu açıklar, §5.2).

- **Toplu alım butonları:** x1 / x10 / Max, §5.2 fiyat formülünün kapalı toplamıyla hesaplanır: `taban × 1.25^L × (1.25^n − 1) / 0.25`. Max, alınabilecek en büyük `n`'dir.
- **Fusion sekmesi:** Act 1'de "???" olarak görünür ve içi tamamen gizlidir. Fusion Synergy Node'u da maskelidir (§6.1).
- **Öfke uyarısı:** kat 45. saniyeyi geçince (Kat Öfkesi) ve Boss'un sakin açılış evresi bitince (Boss Öfkesi; Round 56 B: önce çarpansız `BOSS RAGE`, 60. saniyeden sonra çarpanıyla) üst şeritte kırmızı uyarı görünür; uyarı o anki hasar çarpanını da yazar (`FLOOR RAGE ×3.4`; MC Round 18c).
- **Select Card butonu:** savaş alanının sağ üst köşesinde, sağ panelin solundadır. Bekleyen hak yokken gizlidir. Hak varken altın kenarlı yuvarlak bir buton olarak görünür; sağ üstündeki rozet bekleyen hak sayısını gösterir ve yeni hak gelince bir kez hafifçe zıplar. Ekranı kaplamaz, savaşı durdurmaz.
- **Kart seçim ekranı:** savaşın üstüne açılan yarı saydam bir katmandır; açıkken oyun durur. Başlıkta hakkın kazanıldığı kat ve kalan hak sayısı yazar. Butonlar: Reroll, **Later** (kapatır, haklar bekler).
- **Merchant butonu ve ekranı (Denge v4 adım 5, §5.4.1):** bekleyen bir teklif varken Select Card butonunun altında altın bir **Merchant** butonu görünür; ilk gelişinde oyun durur ve tüccar kılavuzu butonu gösterir (§12.4, `ui.guide.shop`). Buton, savaşın üstüne açılan yarı saydam ekranı açar; açıkken oyun durur. Ekranda teklifin üç malı yan yana durur: ad, etkisi, bu run'da kaç tane alındığı ve fiyatı yazan Buy butonu (coin yetmiyorsa soluk). Tuşlar: 1–3 alır, Esc ya da **Later** kapatır (teklif bekler). Alımda köşede kısa bildirim çıkar.
- **Skill Mastery satırları (adım 5):** Upgrade sekmesinde, Güç satırlarının altında "Skill Mastery" başlığıyla sahnedeki her sınıf için bir satır (`Lv N · skill ×M`); tavan etiketi yazmaz.
- **Node ağacında Pact ve Echo (adım 6, §6.6):** Pact dalı pembe, Echo dalı mor çizilir. Dışlanan Node kilitli görünür ve altında "Barred by {node}" yazar. Echo Node'ları Act 1'de hiç görünmez; sonra, sırası gelmemiş olanlar kilitli görünür ve "Rebirth N" yazar.
- **Auto şeridi:** sağ panelin en altında, üç sekmede de aynı yerde duran beş küçük anahtar karosu: Strike, Upgrades, Majimon, Cards ve Start (Auto Floor Start; `ui.auto.*`). Karonun tamamı tıklanır; açıkken yeşil anahtar, kapalıyken gri. Kilitliyse kesik kenarlı ve kilit simgeli. Üstüne gelince kısa açıklama (`ui.auto.*_tip`).
- **Auto-pick bildirimi:** Cards açıkken Select Card butonu görünmez; her otomatik seçimde aynı köşede 2 sn "Auto-picked: {card}" bildirimi, kartın nadirlik rengiyle çıkar.
- **Fusion sekmesinin altı:** Fusion Reserve kaydırıcısı (yüzde değeriyle) ve Excluded Classes çipleri (hariç olan kırmızı çerçeveli ve ✕ simgeli; fazlası "+N" çipinde).

### 12.2.1. Arayüz Stili (karar, 7 Aralık 2026)

**Karar (§18):** karakterler, düşmanlar ve dünya **pixel art** kalır; **arayüz modern çizilir** (pixel font ve kare kare çerçeve yok). Amaç, pixel karakterlerin yanında temiz, yumuşak ve okunaklı bir arayüz.

- **Şekil dili:** yuvarlak köşeli kareler (1280×720'de köşe yarıçapı 14–22 px). Yüzeyde yukarıdan aşağı hafif gradyan (üst açık, alt koyu), üst kenarda 1 px iç parlama ve yumuşak alt gölge. Düz, keskin pixel çerçeve kullanılmaz.
- **Seçili / aktif öğe:** 3 px altın kenar (`#F2C94C`) ve sağ üstte küçük onay rozeti. Sayaç rozeti: koyu lacivert daire, beyaz rakam.
- **Sekmeler (karar 9 Aralık 2026):** sağ panelin üstünde tek bir şerit içinde üç geniş bölme: simge + ad (Upgrade, MajiMon, Fusion). Bölmenin tamamı tıklanır ve sekme tuşa basıldığı anda değişir (bırakmayı beklemez); üstüne gelince parlar. Aktif sekme dolgulu ve altı altın çizgilidir. Sekme adında tuş numarası yazmaz; tuş, ipucunda görünür ("MajiMon (2)"). Kilitli sekme kilit simgesi ve "???" gösterir. **Bekleyen alım noktası:** açık olmayan bir sekmede alınabilecek bir şey varsa (Upgrade: alınabilir bir seviye; MajiMon: alınabilir birim ya da hazır Evolve; Fusion: yapılabilir Fusion) sekmenin köşesinde altın nokta yanar; alımı otomasyona bağlı sekmede nokta yanmaz.
- **Alım geri bildirimi:** oyuncunun kendi tıklamasıyla alınan satır ya da kart bir an parlar (otomatik alımlarda parlamaz).
- **Renkler:** zemin lacivert radyal gradyan (`#2A3A6E` → `#141C33` → `#0B1020`); panel `#18223B` → `#10172B`; karo `#26365A` → `#1C2846`; etkin karo `#3E5DA8` → `#2B4380`; ince kenar beyaz %6–12; metin `#EEF2FF`, ikincil metin `#A3B0CF`; vurgu altın `#F2C94C`; birincil buton `#FFD966` → `#F0B429`; açık anahtar `#3FAE96`. Para birimi ve nadirlik renkleri değişmez (`cards.json → rarity_colors`).
- **Yazı tipi:** başlık, buton ve sayılar için **Fredoka** (yuvarlak, kalın); gövde metni için **Nunito**. İkisi de SIL Open Font License'tır. Hasar sayıları Fredoka Bold ile koyu konturlu çizilir.
- **İlerleme çubukları:** yuvarlak uçlu; bölümlü çubuk (ör. 6/10) açık mavi `#8FD3FF` dolgu, koyu boşluk.
- **Hareket:** butona basınca %96'ya küçülüp geri gelir (80 ms); paneller 150 ms kayarak ve solarak açılır. VFX Intensity "Minimal" iken arayüz animasyonları da kısalır.
- **Godot'ta kurulum:** paneller ve butonlar `StyleBoxFlat` (corner_radius, border, shadow) ile, gradyanlı yüzeyler 9-slice dokuyla kurulur; tek bir `Theme` kaynağı (`res://ui/theme/majimon_theme.tres`) tüm ekranlara uygulanır. Arayüz, pixel dünyadan ayrı katmanda tam çözünürlükte çizilir (§13.1).

### 12.3. Kontroller, Kısayollar ve QoL

- **Temel Kontrol:** Sol Tık = Mouse Attack (oyuncu tıkladığı kadar vurur); **Sağ Tık = Auto-Strike aç / kapat** (Node alındıktan sonra; Realm Auto şeridindeki Strike anahtarıyla aynı). Auto-Strike açıkken imleci savaş alanında tutmak yeter. İmleçte bekleme halkası, alan çemberi ve canavarın üstünde "seçili" işareti **yoktur** (karar 10 Aralık 2026 (2): halka zamanlama varmış gibi, işaret otomatik nişan varmış gibi gösteriyordu; sürekli duran alan çemberi göz yoruyordu). Vuruşun yeri büyünün patlamasından anlaşılır. Tıklama kuralları §3.7'dedir.
- **Node ağacında çift tıklama (kullanıcı kararı, §18):** bir Node'a tek tıklama onu seçer ve ayrıntı panelini açar; **çift tıklama bir seviye satın alır** (Buy butonuyla aynı alım; alınamıyorsa yalnızca seçer). Sürükleme ağacı kaydırır, tekerlek yakınlaştırır.
- **Node durumları (karar 9 Aralık 2026):** bir Node'un durumu tek bakışta anlaşılır; her durumun kendi çerçevesi, dolgusu ve işareti vardır.

| Durum | Karo | İşaret | Altındaki yazı |
|---|---|---|---|
| **Alınabilir** | parlak mavi çerçeve (MutateCoin Node'unda mor), nabız gibi atan parıltı, renkli simge | sol üstte ok balonu | fiyat, çerçeveyle aynı renkte |
| **Coin yetmiyor** | gri çerçeve, koyu dolgu, soluk simge | yok | fiyat kırmızı |
| **Fullenmiş** | altın dolgu, koyu simge | sol üstte onay balonu, rozet "MAX" | fiyat yok, ad altın |
| **Kilitli** | soluk karo, kilit simgesi, kesik çizgili bağlantı | yok | "Requires …" |
| **Seçili** | karonun çevresinde beyaz halka, karo biraz büyür (durumu ne olursa olsun) | — | — |

Sahip olunan ama fullenmemiş Node'un içinde altın **seviye çubuğu** (seviye başına bir bölme) ve "2/5" rozeti görünür; çerçevesi alınabilirse mavi, coin yetmiyorsa soluk altındır. Sağ paneldeki açıklama kutusu altı durumu da gösterir (Can buy / Not enough coin / Maxed / Locked / Selected / MutateCoin).
- **İmleç (kullanıcı kararı, §18):** oyunun kendi imleci vardır: PixelLab ile üretilen, mavi-mor kristalden altın kenarlı bir ok (`art/ui/cursor.png`). Ucu tıklama noktasıdır; pencere büyüdükçe tam sayı katla büyür. Savaş alanında imlecin yanında şunlar görünür: tek hedef modunda vurulacak düşmanın çevresinde köşe işaretleri, alan modunda vuruş çemberi, vuruş beklemesi sürerken dolan küçük bir halka.
- **Önerilen Klavye Kısayolları:** 1 / 2 / 3 (Sağ menü sekmeleri), Space (Duraklat), R (Özet ekranında hızlı Revive), Esc (oyun menüsü).
- **Erişilebilirlik ve Performans Ayarları:**
- Hasar Sayıları: Açık / Sadece Kritik / Kapalı.
- VFX Yoğunluğu: Tam / Dengeli / Minimal (yüksek hız ve 10+ Majimon efektinde göz yorgunluğunu önler).
- Sayı Gösterimi: Kısaltmalı (K, M, B, T, Qa, Qi, Sx, Sp, Oc, No, Dc) veya Bilimsel (1.25e18).
- Ara Sahne Otomatik Geçiş: Daha önce izlenen bölge ara sahnelerini otomatik atlama seçeneği.

**v2.0 kısayolu:** `K` Select Card ekranını açar (bekleyen hak varsa).

**Denge v4 kısayolları:** ana karakterin `Q` / `W` / `E` yetenekleri 17 Aralık 2026'da kalktı (§3.10). Boss saldırı yüklerken HUD uyarır ve zayıf nokta sahnede parlar; sandık sahnede bekler ve tıklanınca açılır.

**Ayarlar ekranı (karar §18):** yalnızca oyunu etkilemeyen seçenekler bulunur. Otomasyon ve harcama kuralları Realm'dedir (§5.4).

- **Display:** Window Mode (Fullscreen / Windowed), Damage Numbers, VFX Intensity, Number Format, Auto-skip Seen Cutscenes.
- **Audio:** Master Volume, Music, Sound Effects.
- **Controls (tuş atama):** her eylem bir satırdır (`ui.key.*`). Satıra tıklanınca "Press a key…" yazar ve basılan tuş atanır; aynı tuş başka eylemdeyse oradan kaldırılır. "Reset to Default" varsayılanlara döner. Varsayılanlar: 1 / 2 / 3 sekmeler, Space duraklat, R Revive, K Select Card. Esc sabittir: oyun menüsünü açar ve kapatır (`ui.settings.key_fixed`).
- Değişiklikler anında kaydedilir (`ui.settings.saved`); Kaydet butonu yoktur.

**Oyun menüsü (karar 9 Aralık 2026):** Esc her ekranda aynı kartı açar ve kapatır; Ayarlar'a ve Ana Menü'ye buradan gidilir.

- **Run sırasında (Pause katmanı):** Esc, Pause tuşu (varsayılan Space) ya da HUD'daki Pause düğmesi oyunu duraklatır ve kartı açar: **Back to Realm**, **Settings**, **Retreat** (run'ı bitirir), **Main Menu** (run, `Continue` ile katın başından sürer; §14.3).
- **Run dışında (Node Tree, Özet, Rebirth, Ascension):** Esc ya da ekrandaki **menü düğmesi** (üç çizgi; dişli değil, çünkü Ayarlar'ı değil bu menüyü açar) aynı kartı run satırları olmadan açar: **Back to <ekran adı>** (Back to Node Tree, Back to Summary…), **Settings**, **Main Menu**. İlk satır her zaman dönülecek ekranın adını söyler (karar 10 Aralık 2026 (2): yalnızca "Back" Ana Menü'ye dönüş sanılıyordu). Node Tree'de menü düğmesi üst çubuğun sağ ucundadır; öteki ekranlarda sağ üst köşededir.
- **Ayarlar açıkken** Esc önce Ayarlar'ı kapatır; kart altında bekler.
- **Ana Menü'de** Esc doğrudan Ayarlar'ı açar (orada oyun menüsü yoktur). Hikâye sahnelerinde ve run bitiş yazısında menü açılmaz.

**Ana Menü → Node Tree (karar 10 Aralık 2026 (2)):** Ana Menü'de ayrı bir Node Tree düğmesi **yoktur**. En az bir run bitirmiş ve bekleyen run'ı olmayan profilde ana düğme **Continue** olur ve Node Tree'yi açar (yeni run oradaki Revive ile başlar); bekleyen run varsa Continue o run'a döner; yeni profilde düğme Revive'dır.

**Achievements ekranı (karar 10 Aralık 2026 (2)):** Ana Menü'deki **Achievements** düğmesi başarım listesini açar: 31 Steam başarımı + 33 yalnızca oyun içi başarım (§21.6). Her satırda simge, ad, açıklama, sayaç koşullarında ilerleme çubuğu ve Steam başarımıysa "Steam" etiketi bulunur; üstte toplam sayı ve All / Unlocked / Locked süzgeci vardır. Rebirth, Fusion ve Endless ile ilgili başarımlar oyuncu oraya varana kadar `???` olarak gizlenir (Act 1'de spoiler yok, §1). Açılan başarım oyun içinde bildirimle duyurulur.

**Retreat düğmesi (HUD):** run'ı bitirdiği ve Pause düğmesinin yanında durduğu için iki tıklama ister: ilk tıklama düğmeyi kurar ve "Click again to Retreat" bildirimini gösterir, birkaç saniye içindeki ikinci tıklama run'ı bitirir. Pause kartındaki Retreat satırı tek tıklamadır (zaten bilinçli açılmış bir menüdedir).

**Node Tree görünümü:** kaydırma ve yakınlaştırma oturum boyunca hatırlanır; ekrana her dönüşte ağaç bırakıldığı yerde açılır. Oturumun ilk açılışı varsayılan yakınlıktadır: otomatik sığdırma ve ekran kenarındaki oklar yoktur. Tekerlek, bütün ağaç tek ekranda görünene kadar uzaklaşır; sürükleme ağacı özgün yönünde kaydırır (tasarımcı isteği 13 Aralık 2026).

**Sayı gösterimi (karar):**

- **1000'in altı:** tam sayı. 1–99 arası değerlerde, kesirliyse 1 ondalık gösterilir.
- **1000 ve üstü:** kısaltmalı biçim, K → M → B → T → Qa → Qi → Sx → Sp → Oc → No → Dc (her biri ×1000), 3 anlamlı basamak (1.25M, 12.5M, 125M).
- **Dc (10^33) üstü:** otomatik bilimsel gösterim (`1.25e36`).
- **Ayar:** "Her zaman bilimsel" seçeneği vardır.

### 12.4. İlk Kullanıcı Deneyimi (FTUE)

1. **Dakika 0–1 — Prolog ve ilk run:**
   - İlk Revive'da önce "Realm Collapse" ara sahnesi oynar, sonra ilk run başlar (§6.2). LunaMon baştan itibaren ana karakterin yanındadır.
   - `ui.hint.click` ve ardından `ui.hint.stamina` ipuçları gösterilir. Run ~62.4 sn sonra Stamina bitince sona erer; Özet ekranı "Out of Stamina" nedenini gösterir.
   - Node ekranında ortada tek parlayan Node vardır: MajiMon Awakening (1 NC). Alınınca dallar açılır; ilk alımlar 1–2 NC'dir (Endurance I, Sharp Click I).
2. **Dakika 1–15 — Kısa run'lar:**
   - NajiMon satın alma ve Upgrade menüsü kılavuzlarla tanıtılır (aşağıda).
   - Her run birkaç Node aldırır; ilk Boss (F10) simülasyonda ~5. run'da kesilir. F11'de `ui.hint.stamina_region` tüketimin arttığını söyler.
   - **İpuçlarının yeri:** ipucu balonları ve bildirimler savaş alanının dışında, sol altta Stamina/HP kartının hemen üstünde ve sol üstte coin şeridinin altında durur; düşmanların geldiği sağ yarıyı kapatmaz (karar §18).
   - **Bildirimler tıklayınca kapanır (karar 9 Aralık 2026):** başarım kutusu, Boss Pass / Evolve / Boss uyarısı bildirimi ve Auto-pick bildirimi kısa süre görünür ve kendiliğinden kaybolur; üstlerine sol tıklamak hemen kapatır (sırada başka başarım varsa o gelir). Bu tıklama Mouse vuruşu sayılmaz.
   - F10 Boss'unda ilk MutateCoin tanıtılır. F10 temizlenince ilk kart hakkı doğar; kart kılavuzu Select Card butonunu gösterir.
3. **Run 2–4 — Otomasyon:**
   - Auto-Strike (~F6) ve Auto-Upgrade (~F30) gelir; ilk otomasyon alınınca Realm Auto şeridi görünür. Auto-Pick Cards ~F45 civarındadır.
   - İlk Boss Pass, `ui.hint.boss_pass` ipucuyla tanıtılır ("Bosses you have beaten step aside. Their rewards are still yours."); ilk atlanan katlar `ui.hint.blitz` ile.
   - **Alımsız süre ipucu (karar 12 Aralık 2026 (7), "Add a hint after ~90 s without a purchase that suggests Retreat and checking the Node Tree"):** savaşta 90 sn hiçbir alım olmazsa ve hiçbir şeye para yetmiyorsa run'da bir kez `ui.hint.no_buy` balonu Retreat'i ve Node ağacını önerir (alım = MonCoin'in düşmesi; `hud.gd::_watch_purchases`, `Spending.cheapest_price`). Zayıf build duvarında 120–160 sn alımsız kalabiliyor.
**Kılavuzlar (kullanıcı kararı 10 Aralık 2026 (2), §18):** oyuncu bir özelliği **ilk kez kullanabildiği an** oyun durur, ekran kararır, yalnızca kullanılacak yer (düğme, satır, sandık, zayıf nokta) altın çerçeveyle aydınlık kalır ve yanında kısa bir balon ne yapılacağını söyler. Karartma tıklamaları yutmaz (MC Round 3, 13 Aralık 2026 (6)): oyun durduğu için oyuncu kılavuz açıkken de sağ panelden alım yapabilir. Oyuncu o işi yapınca (alır, tıklar, seçer) kılavuz kapanır ve oyun sürer; yalnızca bilgi veren kılavuzlar **Got it** ile kapanır; her kılavuzda **Skip** vardır. Her kılavuz **bilgisayar (hesap) başına bir kez** çıkar (kullanıcı isteği 13 Aralık 2026 (17), MC Round 22: bir profilde görülen kılavuz yeni ya da silinip açılan profilde yeniden çıkmaz; `user://account.json`, `SaveManager.guides_seen`); iki kılavuz arasında kısa bir es vardır; Ayarlar'daki **Guides** anahtarı hepsini kapatır, **Show guides again** düğmesi hepsini yeniden gösterir (`Guide.reset_seen`). Her Node için değil, yalnızca oyuncunun eliyle yapacağı yeni işler için vardır (`Guide.STEPS`): ilk Upgrade parası (Mouse Attack satırı), ilk NajiMon parası, ilk Evolve, ilk kart hakkı (Select Card), ilk Revive durağı (Start Floor; düğmeye basınca kapanır), ilk tüccar, ilk hazır yetenek (tuşuyla), sonra açılan Rally ve Guard'ın ilk hazır anı (bilgi: adı ve tuşu; MC Round 12), ilk sandık, Boss'un ilk yüklü saldırısı (zayıf nokta), ilk Fusion imkânı (bilgi) Auto-Strike alındıktan sonraki ilk run (bilgi: sağ tık / Strike anahtarı) ve bir Mouse / Vitality / MajiMon Power satırının ilk kez tavanı aşması (bilgi: Node ağacında Upgrade Cap, Utility dalı; MC Round 9b). Eski ipucu balonları (tıkla, Stamina, bölge, atlanan katlar, Overrun, Resolve, Boss Pass) kısa ve oyunu durdurmayan bilgiler olarak kalır.
4. **İlk Evolve (x10 sinyali):** bir Majimon gerekli sayıya ulaşınca etrafında altın halka yanar ve Evolve butonu vurgulanır.
5. **F100 — İlk Rebirth ve Fusion keşfi:**
   - Act 1 final ara sahnesi oynar ve Rebirth ekranı açılır. Elemental Fusion (Root) zorunlu ilk RC alımıdır.
   - Fusion masasındaki silik NovajiMon silueti oyuncuyu metinsiz biçimde ilk füzyona yönlendirir.
   - Masa, eksik malzemeleri ayrı ayrı gösterir: NovajiMon, Evolved A, Evolved B, MonCoin (inceleme s.5); alınmış tarif "On the field" yazar. Alınan tarifin **Fusion Power** satırı Upgrade sekmesinde ayrı bölümde çıkar.

### 12.5. Demo ve Test Kayıtları

- **Steam demo (F1–30):** Prolog ara sahnesi dahil ilk 3 bölgeyi kapsar. Fusion ve Rebirth demoda gizli kalır.
- **Geç oyun test kaydı:** ana kayıttan ayrı, geliştirici seçeneğiyle yüklenen sabit kayıtlar vardır: Act 1 ortası (Rebirth 0, Rekor Boss F50), Act 1 sonu (Rebirth 0, Rekor Boss F90: F100 kapısının önü), Rebirth 1 başlangıcı, **Act 2 sınırı** (Rekor Boss'un Act 2'de F150'yi ilk geçtiği run'ın sonu, Rebirth'ten hemen önce) ve Crown / F201. Menüdeki "R" kısaltması Rebirth sayısıdır; düğmeler açık adla yazılır. **Hepsi simülasyon oyuncusunun o andaki gerçek hâlidir** (Node'lar, coin'ler, Rebirth ağacı; `sim_report.py::dev_profiles` → `dev_profiles.json`; 10 Aralık 2026 (3)), böylece denge değişince güncel kalır. Önceki "Rebirth 5 / F150" profili bütçeyle her Node'u en üst seviyeye alıyordu ve gerçek bir oyuncudan çok güçlüydü (F150–F164'te canavarlar 0,25 sn'de ölüyordu; gerçekçi profilde ~1,4 sn); sim oyuncusu Act 2'de hakları biriktirip R1 → R4 → R8 → R10 diye atladığı için "Rebirth 5" diye bir an da yoktur. İlk Fusion ve Endless prototipte bunlarla denenir (inceleme s.8). Geliştirici menüsünden (F12) yüklenen test profili **hiçbir zaman kaydedilmez**: yüklendiği an otomatik kayıt kapanır, oyun yeniden açılınca oyuncunun kendi kaydı döner (karar §18.2).

## 13. Görsel Sanat Yönü ve Ses Tasarımı

> **Üretim notu: konsept → PixelLab pixel art → oyun (kullanıcı kararı, 2026-12-09).** Kullanıcının `Majimon Character & Maps/` klasörüne koyduğu PNG'lerin hepsi **konsept görseldir**; oyuna doğrudan girmez. Her görsel önce **PixelLab** ile gerçek pixel art'a çevrilir, sonra oyuna alınır.
> - **Tek araç:** `tools/art_import.py` (ayrıntı TECHNICAL §4.12). Konsepti PixelLab'e yükler, `unzoom_image` ile konseptin kendi piksel ızgarasına indirir (görsel başına 0.1 üretim hakkı), zemini keser, kırpar, yönü düzeltir ve `game/art/` altına yazar.
> - **Dış çizgi düzeltmesi (kullanıcı kararı, 9 Aralık 2026):** PixelLab çıktılarının çevresinde açık renkli noktalar kalıyordu. Bu yüzden her karakter görseli (ana karakter, Majimon, LunaMon, canavar, Fusion: duran sprite, 8 yön görseli ve bütün animasyon kareleri) şu kuraldan geçer; kural hem oyuna giren dosyalara hem PixelLab hesabındaki kayıtlara uygulanır:
>   - *Kenar pikseli:* saydam alana yukarı, aşağı, sola ya da sağa değen görünür piksel (çapraz sayılmaz; figürün içindeki kapalı boşlukların kenarı da dahildir). *Koyu:* parlaklık (0,299R + 0,587G + 0,114B) 45'in altında. *İç komşu:* bir kenar pikselinin, kendisi kenar olmayan görünür komşusu.
>   - (a) Yarı saydam pikseller silinir. (b) Tek tur: açık renkli, en az bir iç komşusu olan ve iç komşularının hepsi koyu olan kenar pikseli silinir (koyu çizginin dışına yapışmış pikseller; sivri uçlar ve ince parçalar korunur). (c) Kalan kenar pikselleri yerinde dış çizgi rengine boyanır; yeni piksel eklenmez, çizgi kalınlaşmaz.
>   - *Dış çizgi rengi:* karakterin 8 yön görselindeki koyu kenar pikselleri arasında en sık görülen renk; karakterin bütün görsellerinde bu tek renk kullanılır.
>   - *Kontrol:* her görselde kenardaki farklı renk sayısı tam 1, yarı saydam piksel sayısı 0 olmalıdır.
>   - Kartlar, harita katmanları, atmosfer partikülleri ve vuruş / skill efektleri bu kuralın dışındadır (dış çizgileri yoktur).
>   - **Yeni karakter akışı:** referans görsel hiç değiştirilmeden yüklenir, `create_character` (mode v3, 8 yön, "low top-down" görünüm, boyut referanstan) ile üretilir, sonra bu düzeltme 8 yöne uygulanır. PixelLab'in görsel araçları (renk azaltma, pixel art'a çevirme vb.) bu akışta kullanılmaz (sonucu Creator galerisine kaydederler); görsel işlemleri yerelde yapılır. Hiçbir karakter kullanıcıya sorulmadan silinmez.
> - **PixelLab kütüphanesi:** oyuna giren her görsel PixelLab hesabında da durur (ileride başka yerde kullanmak ve sprite animasyonlarını PixelLab ile üretmek için). Karakter ve yaratıklar **Objects** bölümünde tek yönlü nesnedir (`animate_object` ile canlandırılır); bölgeler **Maps** bölümünde harita, katmanları ve kartlar **Creator galerisinde**dir. Hepsi `Majimon 1–7` klasörlerine dosyalanır.
> - **Yön kuralı:** her sprite **koştuğu ve saldırdığı yöne** bakar. Ana karakter, LunaMon ve bütün Majimon'lar (temel, Evolved, Fusion) **sağa**; bütün düşmanlar ve Boss'lar **sola** bakar. Konseptte ters bakanlar araçta çevrilir (`tools/art_flip.json`); her parti gözle denetlenir.
> - **Şimdilik tek yön, animasyon yok:** yalnızca oyunda görünen yön üretilir; koşu ve saldırı sprite'ları sonraki aşamadır (üretim hakkı sınırlı).
> - **Majimon ve LunaMon animasyonları (9 Aralık 2026):** 9 temel ve 9 Evolved formun beşer animasyonu vardır: durma, yürüme, koşma, saldırı ve özel yetenek; LunaMon savaşmadığı için üç animasyonu vardır (durma, yürüme, koşma). Air ve Void formları yürümez, süzülür. Majimon'lar hasar almadığı için hasar ve ölüm animasyonu yoktur. Hepsi yalnızca oyundaki bakış yönündedir ve PixelLab'in Characters bölümünde durur. **Oyunda:** ordu ana karakterle aynı tempoyu tutar (savaşta durur, dalga arasında yürür, kat geçişinde koşar); bir form ateş edince saldırı, yeteneğini kullanınca özel yetenek animasyonu oynar. Formlar aynı anda nefes almaz (her biri kendi anından başlar). Fusion Majimon animasyonları daha sonra yapılır.
> - **Act 1 canavar animasyonları (9 Aralık 2026):** Act 1'in 50 canavarı canlandırıldı. Normal canavarların üç animasyonu vardır: yürüme (yaklaşırken), saldırı ve ölüm (yere yıkılır, parçacıklara dağılıp kaybolur). Region Boss'ların beş animasyonu vardır: durma, yürüme, saldırı (yakın darbe), özel yetenek (kitin ikinci yeteneği) ve ölüm. Hepsi yalnızca sola bakış yönündedir ve PixelLab'in Characters bölümünde, "Majimon 3" klasöründe durur. **Oyunda:** canavar yaklaşırken yürür (adımları katettiği yola bağlıdır: yavaşlayınca yavaş yürür, kök salınca ya da sersemleyince durur); menzile girince saldırı animasyonu, vuruşun işlendiği an klibin ortasına gelecek şekilde oynar; hızlı vuranlar klibi hızlı oynar. Boss vuruşlar arasında durma animasyonunu, bir yetenek kullanınca özel yetenek animasyonunu oynar. Ölen canavarın ölüm animasyonu düştüğü yerde oynar ve zeminle birlikte geride kalır. Act 2 canavarları daha sonra yapılır; animasyonu olmayan her gövde tek kareyle çizilir.
> - **Düz ölüm (kullanıcı kararı, 9 Aralık 2026):** canavarın ölüm animasyonunda vuruş, kesik ya da çarpma efekti olmaz. Canavarı hangi skill'in öldürdüğü belli değildir (alev de olabilir buz da); bu yüzden nasıl öleceği sprite'a bağlanmaz: canavar durur, yere yıkılır ve parçacıklara dağılır. Öldüren darbenin efekti oyundaki vuruş / skill efektidir (§13.2). Üretilmiş kliplerin vuruş izi taşıyan ilk kareleri hem oyundan hem PixelLab'teki animasyondan atıldı (`art_anims.json` `death_from`); gelecekteki ölüm tarifleri vuruşsuz yazılır.
> - **Ana karakterin gözleri (kullanıcı kararı, 9 Aralık 2026):** gözün **etrafı beyaz, içi yeşil, göz bebeği siyahtır**; iki göz ve bütün kareler aynı görünür. PixelLab'in ürettiği karelerde göz gri / kahverengi / mor piksellerden oluşur ve bazılarında içi boştur; renkleri tahminle boyamak bir gözü yeşil, ötekini kahverengi bırakabildiği için göz **her karede baştan çizilir**: her karenin göz açıklığı bir tabloda tutulur (`tools/art_hero_eyes.json`, kare kare gözle denetlendi), açıklık beyaza boyanır, üstüne yeşil iris ve siyah göz bebeği çizilir (`tools/art_hero.py`). Kural bütün ana karakter görsellerine uygulanır: duran sprite, gözü görünen yön görselleri ve 11 animasyonun gözü açık bütün kareleri. Kapalı göz çizilen karelere dokunulmaz.
> - **Ana karakter animasyonları (9 Aralık 2026):** ana karakterin 11 animasyonu vardır ve oyuna bağlıdır: durma (savaşırken), yürüme (koşuya hızlanırken ve yavaşlarken), koşma (kat geçişinde ve ordunun erittiği Overrun katlarında), büyü atma (her Mouse vuruşunda), hasar alma (kırmızı parlama her vuruşta, yüz buruşturma seyrek), dört bitiş (ölüm, tek dize çöküş, büyüyle çekilme, zafer) ve iki doğuş (alevi parlatma, yerden kalkma). Ana karakter sahnede hiç dönmediği için kareler yalnızca oyundaki bakış yönündedir. Karakter PixelLab'in **Characters** bölümünde "Hero" adıyla durur. Öteki karakterler şimdilik durağandır.
> - **Harita ana karakterin temposuyla akar:** ana karakter savaşırken durur ve zemin de durur; kat geçişinde koşar ve harita o hızla sola akar (ayaklar zeminde kaymaz).
> - **Üretim sırası:** ana karakter, LunaMon, temel ve Evolved Majimon → Act 1 haritaları → Act 1 yaratıkları → kartlar → Fusion Majimon → Act 2 yaratıkları → Act 2 haritaları.
> - **Yer tutucu kuralı sürer:** her görsel **veriden gelen bir yoldan** yüklenir (`res://art/<tür>/<id>.png`). Dosya yoksa aynı yerde renkli şekil çizilir (renk = element, şekil = rol: Ön Sıra kare, Tank büyük kare, Arka Sıra üçgen, Sürü küçük daire, Boss büyük şekil).
> - Çarpışma ve hedefleme boyutları görselden bağımsızdır; sprite değişince oynanış değişmez.

### 13.1. 2D Pixel Art Standartları

**Karar:** pixel art yalnızca **dünya katmanı** içindir (karakterler, düşmanlar, mermiler, VFX, arka plan). Arayüz ayrı katmanda tam çözünürlükte ve modern çizilir (§12.2.1, karar 7 Aralık 2026).

- **Dünya katmanı:** dünya, Realm alanının (sağ panelin solundaki 900×720) tamamını doldurur. 640 px genişlik `Visuals.WORLD_SCALE` (varsayılan 900/640 = ×1.40625) ile büyütülür; `SubViewport` 640×512'dir ve savaş şeridi (640×360) dikeyde ortalanır. Ölçek tek ayardır (§18).
  - **Ayrıntılı sprite için yüksek çözünürlük (karar 9 Aralık 2026):** `SubViewport` dünyayı `Visuals.RENDER_SCALE` katı pikselle çizer ve küçültülerek gösterilir; dünya koordinatları (640×512) değişmez. Sprite'lar kendi boyutundan küçük çizildiği için `Linear + mipmap` filtreyle, harita katmanları tam sayı katla ve `Nearest` filtreyle çizilir.
- **Kamera (kullanıcı kararı 10 Aralık 2026 (5); §18):** kamera uzaklığı **haritaya göre sabittir**: bir bölgenin bütün katlarında ve Boss'unda aynı kalır, kalabalığı izleyip yakınlaşıp uzaklaşmaz (kullanıcı: "sürekli zoom-in zoom-out yapıyor ve göz yoruyor"). Büyük grupların geldiği haritalarda görüş baştan uzaktır. Bölge değişince görüş bir kez, kat geçişi sırasında yumuşakça yeni haritanın uzaklığına geçer. Hiçbir düşman ekran dışında ya da HUD'un altında kalmaz.
  - Haritanın uzaklığı (`world_view.gd::map_zoom`) iki şeyden büyük olanı sığdırır: haritanın bütün şeritleri (max(3, bölge), en çok 11; 7 şeride kadar, her yanda 3, görüş normaldir; 10 Aralık 2026 (7)'den beri kapasiteden ayrı) ve doğuş noktası (sağ kenarda). En uzak görüş her yanda 5 şerittir (yaklaşık ×0.67). Sonuç: F1–F50 normal görüş (×1), F51–F70 doğuş noktası sığsın diye çok az uzak (×0.98 / ×0.94), F71–F90 ×0.8, F91'den itibaren (Act 2 ve Endless dahil) en uzak görüş (×0.67).
  - Görüş, ana karakter hizasının sol ucu çevresinde ölçeklenir: ordu solda kalır, alan sağa, yukarı ve aşağı açılır. Üst manzara şeridi görüşün üst kenarında, alt şerit alt kenarında kalır; arada daha çok zemin görünür.
  - Düşmanlar her yakınlıkta görüşün sağ kenarından girer: yaklaşma yolu ekranda uzatılarak çizilir (ana karakterin yanında gerçek ölçek, uzakta daha uzun). Simülasyondaki mesafe, hız ve süre **değişmez**; kamera yalnızca görüntüdür. Fare isabeti ekranda görünen konuma göre hesaplanır.
  - Hasar sayıları ekranda aynı boyda kalır.
- **Pencere ve arayüz katmanı:**
  - `display/window/size/viewport_width = 1280`, `viewport_height = 720`.
  - `stretch/mode = "canvas_items"`, `stretch/aspect = "keep"`.
  - Arayüz bu 1280×720 tabanda, `Linear` filtreyle ve MSDF fontlarla çizilir; her çözünürlükte pürüzsüz görünür.
- **Ölçek:** pencere ölçeklendiğinde dünya, arayüzle birlikte büyür. Tam sayı keskinlik istenirse `Visuals.WORLD_SCALE = 2.0` yapılır (dünya 450×360 görünür, düşmanlar ekran dışından girer). Karar sanat aşamasında yeniden değerlendirilir.
- **Yazı tipi:** arayüz Fredoka (başlık, buton, sayı) ve Nunito (gövde) kullanır; pixel font kullanılmaz. Oyun yalnızca İngilizce olduğundan font alt kümesi yalnızca Basic Latin (ASCII 32–126) ve şu sembolleri içerir: ★ × → – — … ·. Türkçe ya da başka dillerin harfleri gerekmez. Yeni bir sembol eklenecekse önce `content.EN_ALLOWED_NON_ASCII`'ye ve font alt kümesine eklenir.
- **v1 metni:** aşağıdaki v1 alıntısındaki pixel arayüz ve pixel font ifadeleri yalnızca dünya katmanı için geçerlidir; arayüz için §12.2.1 geçerlidir.
- **Sahne yerleşimi (dahili piksel):**
  - Ana karakter x = 160'ta durur; ordu formasyonu onun solundadır: 3 sütun × 4 satır (x 22–106), alt satırlar öndedir; gövdelerin altında sayaç ya da ★ etiketi yoktur (Round 49, Round 56 E). Her sınıf (ve her Fusion) tek gövdedir ve geldiği yuvada kalır (§13.2).
  - Düşmanlar görüşün sağ kenarından 40 px içeride, ana karakterden haritanın doğuş mesafesi kadar uzakta (`Formulas.map_spawn_distance`, 300–600 px; §2.3) doğar (0.3 sn fade-in ile).
  - Yakın dövüşçüler ana karaktere 30 px, Arka Sıra 200 px kala durur (§3.2).

- **Referans Çözünürlük ve Ölçek:** (Önerilen) 16:9 dahili pixel kanvası (örn. 640×360 veya 480×270), tam sayı ölçekleme (integer scaling) ile 1080p / 1440p / 4K ekranlarda keskin piksel görünümü.
- **Sprite ayrıntısı ve boyutu (karar 9 Aralık 2026: "Detaylı"):** sprite'lar konseptin kendi piksel ızgarasında tutulur (çoğu 100–260 px, en büyükleri ~320 px); oyunda türüne göre sabit bir **yüksekliğe** küçültülerek çizilir (`Visuals.SPRITE_H`, dünya pikseli). Genişlik `Visuals.SPRITE_MAX_ASPECT` ile sınırlanır.
  - Ana karakter 70; LunaMon 30 (karakterin ayağının dibinde durur).
  - Temel Majimon 44; Evolved 54; Fusion 62 (görsel güç sıçraması boyutla da okunur).
  - Ön Sıra ve Arka Sıra 48; Sürü 34; Tank 68; Region Boss 124.
  - Düşman görseli bölgeden gelir: `regions.json` içindeki 5 yaratığın rolü, kattaki role eşlenir (dosya adı yaratık adının küçük harfli hâlidir, `Visuals.slug`).
- **3 Katmanlı Harita Yapısı (karar 9 Aralık 2026):** 20 bölgenin her biri üç ayrı görselden oluşur ve üçü de **aynı hızla sola akar**, yatayda kesintisiz tekrarlanır:
  1. **Zemin karosu** (`rNN_ground.png`): yatay ve dikey kesintisiz; savaş alanını doldurur.
  2. **Üst manzara şeridi** (`rNN_top.png`): evler, ağaçlar, kayalar; alt satırları zemine kesintisiz bağlanır.
  3. **Alt ön plan şeridi** (`rNN_front.png`): çit, çalı, taş; zemin kısmı saydamdır ve sprite'ların **üstüne** çizilir. Ordunun en alt sırasının hemen altında başlar (`Visuals.MAP_FRONT_TOP`), böylece hiçbir sprite'ı örtmez.
  - Üç katman tek konseptten üretilir: konsept PixelLab ile gerçek piksele indirilir, `tools/art_maps.py` onu en az farklı dikiş boyunca kesintisiz hâle getirir ve katmanlara böler. Bir harita pikseli `Visuals.MAP_SCALE` dünya pikselidir.
  - **Atmosfer partikülü (dördüncü adım, 9 Aralık 2026'da eklendi):** her bölgenin kendi partikül takımı vardır ve ekranda yavaşça süzülür: köyde yaprak ve polen, Earth bölgelerinde yaprak (yeşil, kuru, sonbahar) ve tohum, kıyıda su damlası ve serpinti, rüzgârlı bölgelerde tüy, rüzgâr izi ve bulut parçası, ateş bölgelerinde kül ve köz, Life bölgelerinde çiçek yaprağı ve polen, Death bölgelerinde kül ve kuru yaprak, Light bölgelerinde altın ışık zerresi, Void bölgelerinde yıldız tozu, yıkık köyde kül, köz ve duman, kalede toz, limanda yağmur, dökümhanede kıvılcım, kül ve duman, başkentte çiçek yaprağı. **Kural (kullanıcı, 9 Aralık 2026):** yalnızca o ortamda gerçekten havada uçuşabilecek şeyler kullanılır (kemik, ruh alevi, konfeti gibi mantıksız parçacıklar yoktur). Partiküller iki katmandır: uzak olanlar gövdelerin arkasında (küçük, soluk), yakın olanlar önünde çizilir. Zemin kayınca onlar da kayar. Görseller PixelLab'te üretilir (`game/art/fx/`, PixelLab klasörü "Majimon 9 - FX"). Sayı VFX ayarına bağlıdır: Full tamamı, Balanced daha azı, Minimal hiç. Partikül yalnızca görüntüdür.
- **Yer gölgesi (karar 9 Aralık 2026):** ana karakterin, LunaMon'un, her Majimon'un ve her düşmanın ayağının altında hafif, yassı bir gölge vardır; gövdeyi zemine bağlar ("havada duruyor" hissini giderir). Gölge gövdeden dardır, iki katmanlıdır (soluk kenar, koyu çekirdek) ve bütün gövdelerden önce çizilir, yani hiçbir sprite'ı örtmez.
- **Kartlar (karar 9 Aralık 2026):** kart görseli çerçeve + resimdir; **üzerindeki bütün yazılar oyundan yazılır** (ad, açıklama, nadirlik; `tr()`). Yazısız konsept kullanılır; konseptteki nadirlik kelimesi plakadan silinir. Üç yazı kutusunun yeri `game/art/cards/layout.json` dosyasındadır (`tools/art_cards.py` bulur).
- **Mouse büyüsü (kullanıcı kararı, §18):** her Mouse vuruşu, ana karakterin elindeki alevden çıkan mavi-mor bir büyüdür: parlak çekirdek ve arkasında incelen iz. Yolu her atışta rastgele bir yana (yukarı ya da aşağı) ve rastgele miktarda kavis çizer; hedefe varınca halka ve kıvılcım bırakır. Tek hedef modunda büyü, hedef yürüse de onu izler (§3.7).
- **Arayüz görselleri:** konsepti olmayan arayüz görselleri (imleç, tüccar, sandık, zayıf nokta, tüccarın malları) doğrudan PixelLab'te üretilir, adaylar arasından seçilir ve PixelLab'teki `Majimon 8 - UI` klasöründe saklanır.
- **Simgeler (karar 10 Aralık 2026):** Node ağacındaki her karo, Node'un **verdiği özelliği** anlatan bir simge taşır (can → kalp, yenilenme → yeşil artı, Stamina → yeşil şimşek, MonCoin → altın yığını, kritik → nişangâh, kart → kart türevleri, takaslar ve sınıf bağları kendi simgeleri…); dal yalnızca çerçeve ve çizgi rengini belirler. Aynı özelliği veren Node'lar aynı simgeyi kullanabilir, üst basamaklar ayrı bir çeşitleme alır. Unlock Node'u o Majimon'un kendi görselini, Evolve Node'u Evolved görselini, Passive Node'u sınıfın element amblemini gösterir. Kilitli karo kilit simgesiyle kalır. Yetenek düğmeleri (Nova, Rally, Guard) de aynı takımdandır. Simgeler 32 px pixel art'tır, PixelLab'te üretilir (`Majimon 10 - Icons` klasörü) ve tam katlarla büyütülür.
- **Okunabilirlik Kuralları:** Zemin paletleri düşük doygunlukta (desaturated), Majimon skilleri ve düşman mermileri yüksek kontrastlı element renklerinde tutulur.

### 13.2. Animasyon ve VFX

- **Ana Karakter:** Yürüyüş döngüsü, Mouse saldırı/komut tepkisi, hasar alma (hit-flash), ölüm, Revive parlama.
- **Majimon (Temel / Evolve / Fusion):** Bekleme/yürüyüş, düz vuruş, skill hazırlığı ve atışı, **Öz Birikimi** (enerji küresi emilimi + zıplama/parlama), x10 hazır halkası, Evolve dönüşüm efekti.
- **Monster & Boss:** Yürüyüş, saldırı, durum efektleri (Burn alevi, Soak mavi ton, Poison yeşil kabarcık, Stun yıldızı, Root sarmaşığı, Mark ışık ikonu, Armor Shred kırık kalkan), ölüm/infaz patlaması.

- **Vuruş ve skill efektleri (karar 9 Aralık 2026):** her sınıfın iki efekti vardır; ikisi de elementine uyar ve canavarın üstünde ya da vurulan alanda oynar.
  - **Vuruş efekti:** temel saldırı canavara değdiği anda canavarın üstünde oynar ve canavar yürürken onu izler. İkincil hedeflerde de oynar.
  - **Okunabilirlik (karar 9 Aralık 2026):** canavarın tasarımı her zaman görünmelidir. Bir canavarın üstünde aynı anda **tek** vuruş efekti oynar; efekt bitince kısa bir süre yenisi başlamaz. Vuruş efektleri yarı saydam çizilir. Aynı anda en çok üç skill efekti oynar ve aynı skill efekti üst üste binmez.
  - **Skill efekti:** skill'in ana hedefinin olduğu alanda oynar (yerinde kalır); skill'in öteki hedeflerinde vuruş efekti görünür. Fusion formu iki elementinin skill efektini art arda oynatır.
  - **Boyut:** Evolved ve Fusion formlarının efektleri bir boy büyüktür; Boss'un üstündeki vuruş efekti de bir boy büyüktür.
  - **VFX ayarı:** Minimal yalnızca skill efektlerini, Balanced ikincil hedeflerdeki vuruşlar hariç hepsini, Full hepsini gösterir.

| Sınıf | Vuruş efekti | Skill efekti |
|---|---|---|
| NajiMon | beyaz yıldız kıvılcımı | yerde yayılan şok halkası (Kinetic Shockwave) |
| Fire | soğuyan kor kıvılcımları | çatlayan zemin ve alev patlaması (Magma Eruption) |
| Water | su sıçraması ve halkalar | büyük su sütunu, damlalar ve dalga halkası (Tidal Bomb) |
| Earth | taş parçaları ve zehir damlaları | yerden fırlayan kaya dikenleri, toz ve yeşil çatlaklar (Tectonic Rupture) |
| Air | rüzgâr hilali | dönen rüzgâr girdabı (Tempest Vortex) |
| Light | altın parıltı | gökten inen ışık sütunu (Solar Pillar) |
| Void | mor duman pofu | dönen boşluk kapısı ve içe çöken parlama (Singularity) |
| Life | yaprak ve diken saçılması | yerden çıkan dikenler ve sarmaşıklar (Overgrowth) |
| Death | soluk tırpan hilali ve ruh dumanı | tırpan savruluşu, yükselen kafatasları ve ruh dumanı (Reaper's Harvest) |

Efektler PixelLab'in VFX aracıyla kurulur ve hesaptaki **My effects** listesine "Majimon Hit - …" / "Majimon Skill - …" adlarıyla kaydedilir (üretim hakkı harcamaz); tarif `tools/art_vfx.json`'dadır. Efekt görseli yoksa eski çizim (halka) kullanılır.

**Sahne yoğunluğu testi:** "her türden tek büyük sprite" kuralı toplam tür sayısını sınırlamaz. Ordu 9 temel + 9 Evolved + 28 Fusion türüne kadar çıkabilir.

- **Görünür ordu (karar 9 Aralık 2026):** oyuncunun sahip olduğu **her sınıf sahnede görünür**. Bir sınıf tek gövdedir: Evolved formu varsa o çizilir, yoksa temel form (etiket yok). Her Fusion ayrı bir gövdedir ve parçaları Evolved olarak yanında kalır (Round 56 E). Böylece 9 sınıf ve Fusion'lar 12 yuvaya sığar; daha fazlası olursa en zayıf gövdenin yerini daha güçlü gelen alır, kalanlar "+N" rozetinde toplanır. Hasar hesabı bütün formları kapsar.
- **Sabit yer:** bir gövde sahneye geldiği yuvada kalır; yeni bir sınıf ya da form gelince kimse yer değiştirmez (yuvalar geliş sırasıyla, ana karaktere en yakın sütundan dolar). Boşalan yuva sıradaki yeni gelene verilir.
- **Temel saldırıda ışın / mermi yok (karar 9 Aralık 2026):** Majimon'ların temel saldırısında hedefe uçan ışın çizilmez; saldırıyı Majimon'un saldırı klibi ve canavarın üstündeki vuruş efekti gösterir.
- **Yetenek büyü gibi atılır (14 Aralık 2026 (2), kullanıcı isteği, MC Round 27):** Majimon yeteneğini kahramanın büyüsü gibi atar: sınıf renginde parlayan bir büyü kavisli yoldan 0.35 sn'de hedefe uçar, hasar, alan ve skill efekti büyü varınca gelir (`Army.casting`, `world_view.gd::_draw_casts`; sim yeteneği anında sayar).
- **Canavar sprite'ında gömülü efekt yok (14 Aralık 2026 (2), kullanıcı isteği):** saldırı / yetenek klibinde ateş, su, ışın, kesik izi çizilmez: efektli kareler yerelde temizlenir, yerine bir önceki temiz poz kahramana doğru hafif bir hamleyle geçer (`tools/art_import.py::scrub_effects`; PixelLab'in yeniden ürettiği klipler de efekt çizdiği için kullanılmaz; 14 Aralık 2026 (3), MC Round 30: Majimon formlarının saldırı / yetenek klipleri de aynı yoldan temizlenir, hamle sağa); canavarın vuruşunu Godot çizer: Arka Sıra'nın atışı kahramana uçan kısa bir ok, yakın dövüşçünün darbesi kahramanın önünde küçük bir patlama, ikisi de bölgenin element renginde (`EventBus.enemy_struck`, `world_view.gd::_draw_strikes`).

### 13.3. Ses Tasarımı ve Müzik (kullanıcı isteği 10 Aralık 2026 (3))

Kullanıcı: "Oyuna sesleri ekle. Sesler nasıl olmalı, detaylı bir inceleme ve dokümantasyon yap, sonra ona göre sesleri oluştur. Bölümlere göre örnek müzikler de koy. Seslerin çok üst üste binmediğinden ve karmaşık olmadığından emin ol."

#### 13.3.1. İnceleme: bu tür oyun sese ne ister

Majimon'un sesi iki zor koşulu birlikte karşılamalı: **saatlerce süren tekrar** (incremental) ve **kalabalık savaş** (sürüler; F160'ta bir katta yüzlerce canavar, 18 Majimon formu, saniyede onlarca vuruş). İncelenen kaynaklardan çıkan dersler:

| Konu | Kaynaktaki bulgu | Majimon'daki karşılığı |
|---|---|---|
| Ses sayısını sınırlama | Ses motorları aynı sesin ve ses gruplarının aynı anda kaç kopya çalacağını sınırlar; sınır dolunca öncelik düşük olan ya da en eski ses susturulur (Wwise sesli ses yönetimi, Unreal Sound Concurrency, CRI ADX2 kategori sınırı). Topluluk deneyimi: aynı anda çok sayıda aynı ses çalınınca hacim toplanır, ya kopya sayısı sınırlanır ya da her kopya kısılır. | Ses başına kopya sınırı, ses başına bekleme süresi, savaş dokusu için ortak 7 ses tavanı, toplam 14 ses; tavan dolunca daha önemli ses, en eski önemsiz sesi keser. Aynı sesin her ek kopyası −2,5 dB. |
| Bekleme (cooldown) | Kopya sınırı "kaç ses çalıyor"u, bekleme ise "ne sıklıkla tetikleniyor"u denetler; ikisi ayrı araçtır (Audiokinetic soru-cevap). | Her sesin kendi bekleme süresi vardır (50 ms – 2 sn); büyük sürüde ölüm sesi saniyede en çok 10 kez çalar. Ölçüm (F50 otomatik oyun, 45 sn): ortalama saniyede ~8, en yoğun saniyede 11 ses. |
| Tekrar yorgunluğu | Dinleme yorgunluğu tekrardan, sıkılma tekdüzelikten gelir; küçük perde, ses ve zaman oynamaları tekrarı yumuşatır. Arayüz ve geri bildirim sesleri ise sabit kalmalıdır, yoksa oyuncu ne olduğunu anlayamaz. | Savaş dokusunda perde ±%5–10 oynar; arayüz, alım ve önemli an seslerinin perdesi sabittir. |
| Kalabalık oyunlar | Kalabalık "bullet heaven" oyunlarında yorumcular ileri seviyelerdeki patlama ve pırıltı kakofonisinin yorduğunu, seslerin ise oyuncuya hangi silahın çalıştığını anlattığını yazıyor. | Majimon'un temel saldırısı **sessizdir** (ordu bir duvar sese dönüşürdü); yalnızca element yeteneği, Mouse büyüsü ve ölümler duyulur. Her ses bir bilgi taşır. |
| Önemli anlar | Oyunlarda müziği ve efektleri, önemli bir ses duyulurken kısmak ("ducking") yaygın bir karıştırma tekniğidir; Godot bunu kompresörün sidechain'i ile de yapabilir. | Boss girişi, yüklü saldırı, Boss ölümü, Evolve, Fusion, Rebirth ve run sonu müziği 3–10 dB kısar; bu sırada savaş dokusu −4 dB. |
| Uyarlanır müzik | Bölümler arası en basit geçiş iki parça arasında çapraz geçiştir (crossfade); Boss müziği yoğunluğu artırmak için ayrı bir bölüm olarak gelir. 2–4 sn'lik geçişler sert kesimi önler. | Bölge parçası ↔ Boss parçası ↔ ekran teması 1,6 sn çapraz geçişle değişir; 90 sn içinde geri dönülen parça kaldığı yerden sürer. |
| Yükseklik | Konsol oyunları için önerilen ortalama yükseklik −24 LUFS (±2), tepe −1 dBTP; taşınabilir cihazlarda −16…−18 LUFS. Masaüstü PC için ayrı bir standart yok. | Efektler aynı algı düzeyine normalize edilir (en yüksek 100 ms'nin RMS'i −14 dBFS, tepe −1 dBFS), müzik ortalama −20 dBFS RMS; karışım düzeyleri aşağıdaki tablodadır. Master bus'ta −1 dB sınırlayıcı, SFX bus'ta yumuşak kompresör vardır. |

Kaynaklar: [Audiokinetic — How to get a hold on your voices](https://www.audiokinetic.com/en/how-to-get-a-hold-on-your-voices-optimizing-for-cpu-part-1), [Audiokinetic soru-cevap: event and voice cooldown](https://www.audiokinetic.com/qa/8231/event-and-voice-cooldown-feature-request?show=12282), [Unreal Engine Sound Concurrency](https://dev.epicgames.com/documentation/unreal-engine/sound-concurrency-reference-guide), [CRI Atom Craft voice limiting](https://blog.criware.com/index.php/2021/01/19/voice-limiting-in-atom-craft/), [Unity: audio overlapping solution](https://discussions.unity.com/t/audio-overlapping-solution/654352), [Disruptive Audio (UX Collective)](https://uxdesign.cc/disruptive-audio-when-sound-works-against-the-game-design-goals-e134a9b2a117), [GameSpot: Creating a Soundscape](https://gamespot.com/articles/the-state-of-the-mmo-creating-a-soundscape-part-2/1100-6405824/), [Vampire Survivors incelemesi (NME)](https://nme.com/reviews/game-reviews/vampire-survivors-review-3332668), [Godot AudioEffectCompressor](https://docs.godotengine.org/en/latest/classes/class_audioeffectcompressor.html), [Godot audio buses](https://docs.godotengine.org/en/3.5/tutorials/audio/audio_buses.html), [Mastering a game with Wwise](https://audiokinetic.com/en/mastering-a-game-with-wwise-part1), [Horizontal resequencing (Game Developer)](https://www.gamedeveloper.com/audio/horizontal-resequencing-and-dynamic-transitions-for-game-music-composers), [Adaptive music (Splice)](https://splice.com/blog/adaptive-music-video-games/).

#### 13.3.2. İlkeler

1. **Her ses bir bilgi taşır.** Bilgi taşımayan tekrar eden ses yoktur: Majimon'un temel saldırısı (kritikleri dahil), otomatik alımlar ve otomatik kart seçimi sessizdir; Auto-Strike'ın büyüsü sessiz çıkar ve 6 dB kısık iner; oyuncunun kendi tıklaması tam duyulur. Bir büyü inişinde tek ses çalar (kritikte vuruşun yerine kritik).
2. **Üç katman, öncelik sırasıyla:** (3) önemli an: Boss girişi, yüklü saldırı ve kırılması, Boss ölümü, Evolve, Fusion, Revive, Rebirth, run sonu; (2) oyuncunun eli ve geri bildirim: tıklama, alım, yetenek, sandık, kart, tüccar, kat; (1) savaş dokusu: Mouse büyüsü ve vuruşu, canavar ölümü, element yetenekleri.
3. **Kalabalık tek katmandır:** aynı sesin kopya sınırı ve beklemesi, her ek kopyada −2,5 dB, savaş dokusu en çok 7 ses, toplam en çok 14 ses. Savaş dokusu sınıra takılırsa düşer (bir sonraki gelir); geri bildirim ve önemli anlar kendi en eski kopyasını ya da daha önemsiz bir sesi keser.
4. **Önemli an öne çıkar:** müzik 3–10 dB kısılır (80 ms'de iner, 0,9 sn'de döner), savaş dokusu o ses bitene dek −4 dB.
5. **Tekrar yorgunluğu:** savaş dokusunda perde ±%5–10 oynar; arayüz ve önemli anlar sabit perdededir.
6. **Duraklatınca** müzik 9 dB kısılır; arayüz sesleri çalışır.
7. **Sesler kısa ve temizdir:** baştaki sessizlik kırpılır, sonu yumuşak kesilir; savaş sesleri 0,35–0,7 sn.

#### 13.3.3. Ses Efektleri

Seviye: normalize edilmiş dosyaya göre karışım düzeyi. Kopya: aynı sesin aynı anda en çok kaç kopyası. Bekleme: aynı sesin iki çalınışı arasındaki en kısa süre. Değerlerin kaynağı `tools/audio.json`'dur.

| Ses | Ne zaman | Katman | Seviye | Kopya | Bekleme | Perde | Müziği kısar |
|---|---|---|---|---|---|---|---|
| `boss_appear` | Boss savaşı başlar | 3 önemli an | -6 dB | 1 | 2000 ms | — | −7 dB |
| `boss_charge` | Boss yüklü saldırıya başlar | 3 önemli an | -8 dB | 1 | 1000 ms | — | −4 dB |
| `boss_die` | Boss ölür | 3 önemli an | -5 dB | 1 | 1000 ms | — | −7 dB |
| `boss_slam` | Yüklü saldırı kırılmadan iner | 3 önemli an | -7 dB | 1 | 500 ms | ±3% | −5 dB |
| `boss_stagger` | Oyuncu zayıf noktayı vurur, yükleme kırılır | 3 önemli an | -7 dB | 1 | 500 ms | ±3% | −4 dB |
| `defeat` | Run ölüm, yorulma ya da Boss yenilgisiyle biter | 3 önemli an | -7 dB | 1 | 1000 ms | — | −9 dB |
| `evolve` | Bir sınıf Evolve olur | 3 önemli an | -7 dB | 1 | 800 ms | — | −4 dB |
| `fusion` | Fusion yapılır | 3 önemli an | -6 dB | 1 | 800 ms | — | −5 dB |
| `rebirth` | Rebirth yapılır | 3 önemli an | -5 dB | 1 | 2000 ms | — | −10 dB |
| `revive` | Revive / yerden kalkma | 3 önemli an | -8 dB | 1 | 1000 ms | — | −3 dB |
| `victory` | F100 kapısı ya da Crown | 3 önemli an | -6 dB | 1 | 1000 ms | — | −9 dB |
| `achievement` | Başarım açılır | 2 geri bildirim | -10 dB | 1 | 1000 ms | — | −2 dB |
| `boss_skill` | Boss bir yeteneğini kullanır | 2 geri bildirim | -10 dB | 1 | 800 ms | ±4% | — |
| `buy` | Oyuncunun kendi alımı (Upgrade, birim, Evolve, mal; otomatik alım sessiz) | 2 geri bildirim | -12 dB | 2 | 60 ms | ±4% | — |
| `card_flip` | Kart ekranı açılır | 2 geri bildirim | -10 dB | 1 | 300 ms | — | — |
| `card_pick` | Oyuncu kart seçer (otomatik seçim sessiz) | 2 geri bildirim | -9 dB | 1 | 300 ms | — | — |
| `chest_drop` | Sandık düşer | 2 geri bildirim | -9 dB | 1 | 300 ms | ±3% | — |
| `chest_open` | Sandık açılır | 2 geri bildirim | -7 dB | 1 | 300 ms | — | −3 dB |
| `coin_lump` | Revive'da atlanan katların coin'i gelir | 2 geri bildirim | -9 dB | 1 | 1000 ms | — | −2 dB |
| `crit` | Mouse büyüsü kritik vurur (vuruş sesinin yerine; ordunun kritikleri sessiz) | 2 geri bildirim | -12 dB | 2 | 120 ms | ±5% | — |
| `deny` | Alınamayan Node'a tıklama | 2 geri bildirim | -14 dB | 1 | 200 ms | — | — |
| `floor_clear` | Kat temizlenir | 2 geri bildirim | -13 dB | 1 | 1500 ms | — | — |
| `hero_hurt` | Ana karakter hasar alır | 2 geri bildirim | -13 dB | 1 | 350 ms | ±6% | — |
| `merchant` | Tüccar gelir | 2 geri bildirim | -10 dB | 1 | 2000 ms | — | — |
| `node_buy` | Node alınır | 2 geri bildirim | -9 dB | 2 | 80 ms | ±3% | — |
| `notify` | Kart hakkı ya da Rebirth hakkı gelir | 2 geri bildirim | -11 dB | 1 | 600 ms | — | — |
| `ui_click` | Herhangi bir düğme (daha anlamlı bir ses çalmadıysa) | 2 geri bildirim | -14 dB | 2 | 50 ms | ±3% | — |
| `wave_start` | Revive durağında Start Floor | 2 geri bildirim | -8 dB | 1 | 1000 ms | — | −3 dB |
| `cast` | Oyuncunun tıklamasıyla Mouse büyüsü ana karakterden çıkar (Auto-Strike'ınki sessiz) | 1 savaş dokusu | -15 dB | 3 | 60 ms | ±7% | — |
| `enemy_die` | Bir canavar (ya da paket üyesi) düşer | 1 savaş dokusu | -16 dB | 3 | 100 ms | ±10% | — |
| `hit` | Büyü hedefe değer (Auto-Strike'ınki 6 dB kısık) | 1 savaş dokusu | -14 dB | 3 | 70 ms | ±8% | — |
| `skill_air` | Air Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_death` | Death Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_earth` | Earth Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_fire` | Fire Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_life` | Life Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_light` | Light Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_normal` | NajiMon yeteneği ana hedefe değer | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_void` | Void Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |
| `skill_water` | Water Majimon yeteneği | 1 savaş dokusu | -15 dB | 2 | 250 ms | ±5% | — |

#### 13.3.4. Müzik: bölgelere göre örnek parçalar

Her element bölgesinin kendi parçası vardır; Act 2'de aynı elementin bölgesi aynı parçayı çalar, nötr bölgeler (köy, yıkık köy, sınır kalesi, başkent) kendi temalarını alır. Ana Menü ve ara sahneler başlık temasını, Node ağacı, Özet ve Rebirth ekranları sakin temayı, Boss savaşları Boss temasını çalar. Endless'ta bölgeler döngüsel olduğu için parçalar da döner.

| Parça | Nerede | BPM | Tarif (PixelLab) |
|---|---|---|---|
| `menu` | Ana Menü, ara sahneler, Achievements | 92 | Title theme: a hopeful memorable melody on a soft square-wave lead doubled by warm strings, gentle harp arpeggios and a slow heartbeat drum, wonder at the start of an adventure, ending on a held chord. |
| `nodes` | Node ağacı, Özet, Rebirth | 80 | Calm upgrade-screen theme: a reflective music-box melody over soft warm pads and a sparse plucked bass, no drums, quiet and thoughtful, ending on a held chord. |
| `village` | Hearthwood Village | 104 | Cozy village battle theme: a plucked lute melody with a soft wooden flute answering it, light hand drums and a bouncy bass, hopeful and warm. |
| `earth` | Brambledeep Wilds, Stonebloom Keep | 112 | Wild forest battle theme: a wooden marimba melody over low tom drums and a round acoustic bass, earthy and steady like a march through thick brambles. |
| `water` | Tidebreak Coast, Port Maris | 100 | Coastal battle theme: flowing harp arpeggios and a bell-like chiptune lead over a gently swaying bass, light shaker percussion, breezy sea spray mood. |
| `air` | Windspire Ridge, Cloudcrest Spire | 126 | Mountain wind battle theme: a pan flute melody over quick airy square-wave arpeggios, light snare and a running bass, high and breezy. |
| `fire` | Cinderfall Caldera, Pyreforge Foundry | 134 | Volcano battle theme: driving taiko drums and short brass stabs under a bold square-wave melody, a pulsing low bass, hot and energetic but controlled. |
| `life` | Elderbloom Canopy, Sylvanhold Haven | 108 | Blooming canopy battle theme: bright woodwinds and a kalimba melody over warm strings, soft bongos and a gentle bass, lush and lively. |
| `death` | Ashen Hollow, Gloomspire Ward | 96 | Haunted hollow battle theme: a harpsichord melody with a music box echo over a low wordless choir pad and a slow steady drum, eerie but playful. |
| `light` | Sunspire Sanctum, Dawncrest Basilica | 116 | Sacred sanctum battle theme: chiming bells and a soft organ pad under a triumphant brass melody, a steady marching snare, radiant and noble. |
| `void` | Nullveil Expanse, Riftwatch Outpost | 120 | Cosmic void battle theme: detuned synth pads and glassy square-wave arpeggios over a pulsing low bass and soft electronic drums, mysterious and floating. |
| `ruins` | Shattered Hearthwood | 92 | Ruined village battle theme: the cozy lute melody turned minor and slow over sad strings and a low steady drum, wistful and determined. |
| `fortress` | Ironwall Bastion, Aurelia Capital | 124 | Border fortress battle theme: martial snare rolls and a heroic brass melody over full strings and a marching bass, determined and grand. |
| `boss` | Boss savaşları | 150 | Boss battle theme: fast driving drums, urgent string ostinato and a bold square-wave lead answered by brass, intense but clear, a big rhythmic climax. |

- **Döngü:** her parça PixelLab'in döngü üretimiyle (make_music_loop) bir giriş + kesintisiz dönen bir gövde olarak yapılır; dosya döngü sonunda örnek hassasiyetinde kesilir, oyun döngü başına atlar (giriş bir kez çalar).
- **Geçiş:** 1,6 sn çapraz geçiş; 90 sn içinde dönülen parça kaldığı yerden sürer (Boss'tan bölgeye dönüş). Run bitince çalan parça Özet ekranına kadar sürer.
- **Yükseklik:** parçalar ortalama RMS'e göre eşitlenir, sonra tablodaki düzey eklenir (savaş parçaları −3…−4 dB).

#### 13.3.5. Üretim ve seçim

- Sesler ve müzikler **PixelLab** ile üretilir (ses efekti, müzik, döngü; hesabın kütüphanesine kaydedilir). Tarifler `tools/audio.json`, hat `tools/audio_import.py` (make → fetch → pick → process), ham dosyalar `tools/audio_raw/`, oyundaki dosyalar `game/audio/` (üretilir, elle düzenlenmez).
- İşleme yerelde yapılır: mono, baş kırpma, yumuşak son, yükseklik eşitleme (efektler), döngü kesimi ve yükseklik ölçümü (müzik).
- **Seçim ölçümle yapılır:** müzikte iki denemeden süresi hedefe yakın, sessiz boşluğu olmayan ve yüksekliği dengeli olan; döngüde iki denemeden dikişi (döngü sonu ile başının yükseklik ve tını farkı) en pürüzsüz olan seçilir. Beğenilmeyen ses `audio_import.py redo <ad>` ile yeniden üretilir.
- **Ayarlar:** Master, Music ve Sound Effects kaydırıcıları (§12.3) bus düzeylerini değiştirir.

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
| `res://scenes/ui/` | HUD (Cruise/New Ground şeridi dahil), sağ panel, kart seçimi, Node ağacı, Rebirth, özet |
| `res://scripts/combat/` | `CombatSim.gd`, `StatusEffects.gd`, `BossAI.gd` |
| `res://scripts/systems/` | `Formulas.gd` (statik, §14.2), `CardOffer.gd`, `Spending.gd`, `FusionTable.gd`, `NodeTree.gd`, `NumberFormat.gd` |
| `res://tests/` | GUT/GdUnit testleri ve `test_vectors.json` (§15.6) |
| `res://scripts/systems/dev_saves.gd` | Geliştirici test profilleri (R1, R5/F150, Crown/F201); veriden kurulur, F12 geliştirici menüsünden yüklenir (§12.5) |

### 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar

| Autoload | Sorumluluk | Not |
|---|---|---|
| `GameData` | `data/*.json` dosyalarını açılışta bir kez okur; id → sözlük indeksleri kurar (`node_by_id`, `card_by_id`, `class_by_id`). Salt okunurdur. | Şema sürümü `params.version == "2.0"` değilse hata verir. |
| `Formulas` | §3–§8'deki saf fonksiyonlar: `enemy_floor()`, `hp()`, `dmg()`, `moncoin()`, `nodecoin()`, `is_boss_floor()`, `is_milestone_floor()`, `region_index()`, `M(L)`, `V(L)`, `upgrade_cost()`, `upgrade_cost_bulk()`, `class_units()`, `evolved_units()`, `evolve_cost()`, `fusion_cost()`, `fusion_power_cost()`, `fusion_units()`, `floor_coin_units()`, `top_start_floor()`, `trail_waves()`, `trail_coin_scale()`, `can_afford()` (§15.2). Node fiyatı hesaplanmaz; `nodes.json` → `costs[]` okunur. | **Autoload değildir:** `class_name Formulas` + yalnızca `static func`; her yerden `Formulas.hp(F)` ile çağrılır. (Godot 4'te aynı adlı autoload ve `class_name` "hides an autoload singleton" hatası verir.) `test_vectors.json` ile birebir doğrulanır. |
| `StatSystem` | Kaynaklardan (Node, kart, pasif, Rebirth, Eternal Power) stat toplar; §3.6 kuralını uygular. `mult(stat)`, `add(stat)`. | Her kaynak değişiminde "kirli" işaretlenir; bir sonraki sorguda yeniden hesaplanır. |
| `Profile` | Kalıcı durum: Node seviyeleri, NC/MC/RC, Rebirth, Rebirth Node'ları, kesilen Boss'lar (Rekor Boss bunlardan hesaplanır), Fusion koleksiyonu, Endless rekoru, Ascension, Eternal Power, otomasyon anahtarları ve harcama kuralları (`automation`), ayarlar, şablonlar. | Tek doğruluk kaynağı; `SaveManager` bunu yazar. |
| `RunManager` | Bir run'ın durum makinesi (§15.5): başlangıç katı (altı atlanır) → Cruise katları (Boss Pass) → New Ground katları (tek canavar akışı) → Boss → … → bitiş. Her 10 katta `pending_cards` 1 artar; kart seçimi oyun durumundan bağımsız bir katmandır (Select Card). MonCoin, ordu, kartlar, `card_rng`. | Run durumu `RunState` nesnesinde tutulur. |
| `SaveManager` | Atomik kayıt, yedek, sürüm göçü (§14.3). | |
| `EventBus` | Sinyaller: `enemy_killed`, `fight_cleared`, `floor_cleared`, `boss_killed`, `run_ended`, `currency_changed`, `card_earned`, `card_offered`, `card_picked`, `rebirth_done`. | UI yalnızca sinyal dinler; oyun mantığı UI'ya bağımlı değildir. |
| `RNG` | `RandomNumberGenerator` örnekleri: `combat_rng` (kritik, Lucky Drop), `card_rng` (teklifler), `twin_rng` (Twin Evolution). Run başında profil tohumundan türetilir. | Durumlar (`state`) kayda yazılır. |

### 14.3. Kayıt Sistemi

- **Dosya:** `user://save_0.json` ve yedeği `user://save_0.bak`. Profil yuvası 3'tür (0–2).
- **Kayıt silme (kullanıcı kararı 12 Aralık 2026):** Ana Menü'deki profil seçicide dolu her yuvanın yanında çöp kutusu düğmesi vardır (`ui.menu.delete_save`). İlk tıklama düğmeyi kırmızı yapar ve "Click again to delete — this cannot be undone" yazar; 3 sn içindeki ikinci tıklama yuvanın `.json`, `.bak` ve `.tmp` dosyalarını siler (`SaveManager.delete_slot`). Etkin yuva silinirse yeni bir profil olarak yeniden başlar (bekleyen run da gider). Ayarlar ve Steam başarımları yuvaya bağlı değildir, kalır.
- **Denge günlüğü (test telemetrisi, kullanıcı isteği 12 Aralık 2026):** `Telemetry` autoload'u her oyun açılışında `user://telemetry/balance_log_<YYYYMMDD_HHMMSS>.csv` dosyasını açar (eski dosyalar ezilmez), run, kat, bölge, Boss, ölüm nedeni, 5 sn'lik coin özeti ve Node alım / açılma satırlarını yazar ve her satırdan sonra diske boşaltır; her run sonunda `run_summary_<YYYYMMDD_HHMMSS>.csv` yazar. Her dosyanın aynı adlı, aynı içerikli kopyası `~/Documents/Majimon_Telemetry/` klasörüne de yazılır (klasör yoksa açılır). F9 günlüğün tam yolunu ekranda gösterir. Günlük yalnızca dinler: oyun mantığını, dengeyi ve davranışı değiştirmez. Test sahnesi günlük yazmaz.
- **Test tıklayıcısı (yalnızca test, kullanıcı isteği 12 Aralık 2026):** `TestClicker` autoload'u yalnızca debug sürümünde çalışır, açılışta kapalıdır. F10 açar / kapatır; `[` hızı düşürür, `]` yükseltir (4 / 6 / 8 tık / sn, varsayılan 4; macOS F11'i aldığı için, kullanıcı isteği 12 Aralık 2026 (2)); F11 de hızı döndürür; açıkken "TEST CLICKER: N CPS" etiketi görünür. Run sürerken kahramana en yakın canavara, gerçek fare tıklamasının dünya görünümüne giren yolundan tıklar (aynı isabet, aynı hasar, aynı tıklama tavanı, ek bonus yok). Node almaz, kart seçmez, Revive'a basmaz, menüye dokunmaz; duraklamada, Card Pick'te ve kılavuz açıkken bekler. Denge günlüğüne `test_clicker_on` / `test_clicker_off` (ayrıntı = hız) yazar. Oyun kuralı ve denge değişmez (TECHNICAL §4.24).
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
  - Oyuna dönüşte run, `floor_snapshot`'tan, yani o katın başından (akışın ilk canavarından) devam eder. Kısmi kattaki MonCoin snapshot değerine döner; tekrar kazanılır.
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
  "boss_killed_cycle": [10, 20], "boss_killed_ever": [10, 20], "cycle_cleared": 20,
  "cycle_best": 27, "crown": false, "relic": false,
  "endless": {"record": 200, "rewarded": 200, "ascension": 0, "eternity_complete": false},
  "fusion_collection": ["fire+air"], "fusion_favorites": ["fire+air"],
  "automation": {"upgrades": true, "units": true, "cards": true, "fusion_reserve": 0.0, "exclude": []},
  "settings": {"window_mode": "fullscreen", "numbers": "short", "dmg_numbers": "all", "vfx": "full",
               "skip_seen_cutscenes": true, "audio": {"master": 0.8, "music": 0.6, "sfx": 0.7},
               "keys": {"tab_upgrade": "1", "tab_majimon": "2", "tab_fusion": "3", "pause": "Space",
                        "revive": "R", "select_card": "K"}},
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
- **Ses kısıtlama:** ses başına kopya sınırı ve bekleme, savaş dokusu en çok 7, toplam en çok 14 ses, öncelikle çalma, savaş dokusunda ±%5–10 perde (§13.3; `Audio`).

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
| `enemy_roles.json` | 5 rol + kat deseni + açılış katları | `roles{front:{hp,dmg,interval,speed,stop,resist,coin,ranged}}`, `wave_pattern[10]`, `role_unlock_floor{}` |
| `regions.json` | 20 bölge | `idx, act, name, theme, element, advantage, monsters[{role,name}], boss_kit[]` |
| `boss_abilities.json` | 10 yetenek şablonu | `cd, dmg_mult, hits, duration, resist_add, regen_pct, adds, phase_hp` |
| `classes.json` | 9 sınıf, temel + Evolved statlar | §4.1 tablosundaki tüm alanlar |
| `passives.json` | 8 pasif | `stat, base` |
| `upgrade_lines.json` | 4 Upgrade satırı türü | `base_cost, kind` |
| `nodes.json` | 128 Node | `id, branch, tier, d, l, grid, parent, max_lv, currency, costs[], level_tf[], effects[[stat,value]], unlocks[], sealed_until_rebirth` |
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

static func class_units(L: int) -> float:   # Round 47 A: tek MajiMon'un birim esdegeri (Power seviyesinden)
    return 1.0 + GameData.P.cp_unit_coef * pow(float(L), GameData.P.cp_unit_exp)

static func floor_slots(density: int) -> int:   # katin canavar yuvasi (dalga yok: kat tek akistir)
    return int(GameData.P.floor_slots) + int(GameData.P.density_slots) * density

static func floor_coin_units(density: int, F: int, count: int = -1) -> float:   # ilk `count` yuvanin Front-esdeger coin birimi
    var tot := 0.0
    var n := floor_slots(density) if count < 0 else mini(count, floor_slots(density))
    for i in n:
        var role: String = GameData.wave_pattern[(3 * i) % 10]
        if F < GameData.role_unlock_floor[role]:
            role = "front"
        var cnt := int(GameData.P.swarm_group_size) if role == "swarm" else 1
        tot += GameData.roles[role].coin * cnt
    return tot

static func map_spawn_distance(F: int) -> float:   # haritanin dogus mesafesi, bolge basina buyur
    return minf(GameData.P.map_spawn_max_px, GameData.P.map_spawn_base_px + GameData.P.map_spawn_step_px * (region_number(F) - 1))

static func map_cap(F: int) -> int:   # sahnede ayni anda en cok bu kadar govde; fazlasi kapida bekler
    return int(minf(GameData.P.map_cap_max, GameData.P.map_cap_base + GameData.P.map_cap_step * (region_number(F) - 1)))

static func map_speed_mult(F: int) -> float:   # canavar her haritayi ayni surede gecer
    return map_spawn_distance(F) / GameData.P.map_spawn_base_px

static func group_size(F: int, n_slots: int) -> int:   # kalabalik akis: ceil(yuva / floor_groups), ilk katlarda kucuk
    return maxi(1, mini((n_slots + GameData.P.floor_groups - 1) / GameData.P.floor_groups, GameData.P.group_first + F - 1))

static func slot_spawn_s(i: int, F: int, n_slots: int) -> float:   # ortalama: grup penceresine esit aralikla yayilir
    var g := group_size(F, n_slots)
    var t0 := float(i / g) * GameData.P.group_every_s
    return t0 + (float(i % g) + 0.5) * GameData.P.group_every_s / g

static func top_start_floor(record_boss: int) -> int:   # en yuksek baslangic: bitmis en yuksek bolgenin ilk kati
    var every := int(GameData.P.boss_every)
    return maxi(1, (record_boss / every - 1) * every + 1)

static func trail_count(slots: int, trail_thin: float) -> int:   # Cruise katinin canavar yuvasi (yarim yukari)
    var thin := clampf(trail_thin, 0.0, GameData.P.trail_thin_cap)
    return maxi(1, int(floor(slots * (1.0 - thin) + 0.5 + 1e-9)))

static func trail_coin_scale(density: int, F: int, count: int) -> float:   # katin toplam coin'i korunur
    if count >= floor_slots(density):
        return 1.0
    return floor_coin_units(density, F) / floor_coin_units(density, F, count)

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

1. **Doğuş:** zamanı gelen yuvalar doğar (`Formulas.slot_spawn_s`: gruplar hâlinde). Sahnede canlı düşman yoksa bekleyen akışın hepsi öne çekilir, sıradaki grup hemen gelir (hızlı doğma kuralı). Sahnedeki gövde sayısı harita kapasitesini (`Formulas.map_cap`) aşarsa en yeni gövdeler kapıda bekler; sahneye giren gövde en boş şeridi alır (§2.3).
2. **Hareket:** düşmanlar `stop` mesafesine kadar yürür (`speed × Π(1+enemy_speed_pct)`). Durum etkilerinin yavaşlatma ve sabitleme kuralları uygulanır.
3. **Hedef sıralaması:** aktif düşmanlar ana karaktere uzaklığa göre sıralanır (§3.1).
4. **Mouse:** bekleme süresi dolduysa (manuel tık veya Auto-Strike) imleç alanındaki tüm düşmanlara vuruş (§3.7).
5. **Majimon:** her form kendi saldırı zamanlayıcısıyla vurur; skill zamanlayıcıları dolduysa skill kullanılır.
6. **Durum etkileri:** DoT tikleri, Mark/Shred süreleri, Boss yenilenmesi.
7. **Ölümler:** canı ≤ 0 olanlar ölür. Execute kontrolü yapılır. Coin'ler eklenir (`EventBus.enemy_killed`).
8. **Öfke çarpanı:** kat veya Boss süresine göre hesaplanır (§3.4).
9. **Düşman saldırıları:** zamanlayıcısı dolan ve menzilde olan düşmanlar vurur (§3.5 hasar formülü).
10. **Can:** önce yenilenme (tavanlı), sonra alınan hasar uygulanır. Can ≤ 0 ise Second Wind kontrol edilir, yoksa ölüm.
11. **Kat sonu:** akışın bütün canavarları kesildiyse `fight_cleared` sinyali verilir; sandık ve tüccar gelir, sonra Boss, Boss Pass ya da kat geçişi başlar.

> Simülatör aynı sırayı 0.1 sn adımla yaklaşık hesaplar (`tools/sim.py::fight`): temel saldırılar DPS akışıdır, Majimon yetenekleri oyundaki sayaçla patlama olarak atılır (§16.7). Godot, vuruşları ayrık olaylar olarak uygular. Aynı mesafedeki canavarlar akış sırasıyla hedeflenir (sim'in kararlı sıralaması, `CombatSim.active`). Şeritteki sıra farkı ve Sürü aralığı yalnızca görüntüdür. İki modelin ortalama sonucu aynı olmalıdır; sapma §15.6'daki test 7 ile ölçülür.

### 15.5. Run Akışı (`RunManager` durum makinesi)

```
IDLE → START (başlangıç katı S ≤ top_start_floor(cycle_cleared); F1 … S−1 atlanır: coin yok, kart hakları ve Boss Pass sayacı;
              Head Start MonCoin'i) → [harcanacak coin / kart varsa] PREP (Revive durağı, Start Floor)
     → FIGHT (katin tek canavar akisi; [F ≤ B] Cruise: trail_count yuva, coin × trail_coin_scale)
     → [Boss katı] (F ≤ B ise BOSS_PASS → ödüller | değilse BOSS → BOSS_REWARD → F100 kapısı (R0) / Crown ise END; Act 2 kapı Boss'u hak biriktirir, run sürer)
     → [F % 10 == 0] pending_cards += 1 (card_earned sinyali; ekran açılmaz)
     → FLOOR_TRANSITION (Cruise 1 / normal 2 sn, Swift March 0.5 sn; Overrun katında yok; otomatik kayıt, snapshot) → ...
     → END (ölüm | Stamina 0 ("exhausted") | Retreat → SUMMARY; kapı → [ilk kez: Act 1 ara sahnesi] → REBIRTH_SCREEN; Crown → final ara sahnesi; F999)
     → NODE_SCREEN → IDLE
```

- **Prolog:** ayrı bir durum değildir. `profile.prologue_done` yanlışken ilk Revive önce ara sahneyi oynatır, sonra sıradan bir run başlatır (§6.2). NodeCoin yalnızca kesimle gelir (ilk run'ın Root garantisi 12 Aralık 2026'da kalktı).
- **Stamina:** her savaş adımının başında `RunManager._stamina_tick` çalışır: FIGHT, BOSS ve FLOOR_TRANSITION durumlarında `Formulas.stamina_drain(F) × stamina_drain_mult` kadar azaltır; PREP'te ve Overrun katında azaltmaz. 0'da run `exhausted` nedeniyle biter. Boss kesimi ve Boss Pass Stamina'yı doldurmaz (12 Aralık 2026 (3), §2.6). Max Stamina `Formulas.stamina_steps(Profile.record_boss())` basamağını kullanır; `refresh_max_stamina` Max Stamina büyüdüğünde mevcut Stamina'ya farkı ekler (Boss kesimi, tüccar malı, Node).
- **Tam sayılar:** vuruş, düşüm ve alınan hasar `CombatSim.whole` (`Formulas.roll_int`, `RNG.combat_rng`) ile tam sayıya çevrilir; DoT, yenilenme ve iyileşme birikimli uygulanır (§3.9).
- **Auto-Pick Cards:** `profile.automation.cards` açık ve Node alınmışsa `RunManager` hak doğduğu anda `CardOffer.generate()` + `CardOffer.auto_pick()` çağırır; `CardPicker` açılmaz, oyun durmaz, `card_offered` ve `card_picked` sinyalleri yine verilir. Anahtar açıldığında bekleyen haklar aynı yoldan sırayla işlenir.
- **Kart seçimi (durum makinesinin dışında):** `CardPicker` bir arayüz katmanıdır. Oyuncu Select Card'a (ya da `K`'ye) basınca `RunManager.card_open = true` olur ve savaş adımları durur (arayüz çalışmaya devam eder). `card_floors[0]` için teklif yoksa üretilir (`card_offered`), seçim yapılınca kart run'a eklenir (`card_picked`) ve sıradaki hak gösterilir. "Later" ya da son hak seçilince oyun devam eder. Run hangi durumda olursa olsun (Revive durağı, kat savaşı, Boss) açılabilir; END'de kalan haklar `cards_unpicked` olarak özete yazılır.
- **BOSS_PASS sırası:** coin'ler eklenir → Endless ise Ascension yükü → can + Max HP'nin 0.25'i (en çok Max HP; 13 Aralık 2026 (4)). MC ve RC verilmez (ilk kesimde alınmıştı).
- **BOSS_REWARD sırası:**
  1. Coin'ler eklenir.
  2. MC verilir (döngüde ilk kesimse).
  3. Endless ise RC ve Ascension yükü işlenir.
  4. Can, Max HP'nin 0.25'i kadar artar, en çok Max HP (13 Aralık 2026 (4); önceden %100).
  5. Rekor Boss güncellenir (`boss_killed_cycle`).
  6. Kat temizlendiği için kart hakkı doğar (her 10 katta; Boss'tan bağımsız kural).

### 15.6. Prototip Ölçümleri ve Kabul Testleri

**A. Birim testleri (`tests/test_formulas.gd`):** `test_vectors.json` içindeki her girdi `Formulas` fonksiyonuna verilir ve sonuç beklenen değerle `abs(a−b) ≤ 1e-9 × max(1, |b|)` toleransıyla karşılaştırılır. Vektörler `tools/export_json.py` tarafından simülatörün kendi fonksiyonlarından üretilir. Godot ve simülasyon bu yüzden **aynı sayıyı** vermek zorundadır.

**B. Senaryo testleri (inceleme s.9'dan):**

| # | Senaryo | Geçiş ölçütü |
|---|---|---|
| 1 | İlk run ve Root | Yeni profilde ilk run F1'den sıradan bir run olarak başlar ve Node'suz Stamina ile ~20 sn'de biter ("exhausted"). Root 1 NC'dir; sıfır kesimli run NodeCoin vermez. Endurance II, Endurance I'in 1 seviyesiyle açılır ama fiyatı ilk run'ın NodeCoin'inin çok üstünde ve Endurance I'in 4. seviyesinden pahalıdır (kilit yok, fiyat sıralar). Root sonrası dallar görünür. |
| 1b | Stamina | Tüketim kat savaşında, Boss savaşında ve kat geçişinde işler; Revive durağında ve Overrun katında durur. Boss kesimi ve Boss Pass Stamina'yı doldurmaz; Max Stamina büyüyünce Stamina farkı kadar artar. Bölge 2'de tüketim bölge 1'in 0.45 katıdır. |
| 1c | Tam sayılar | Bir run boyunca ana karakterin canı, alınan vuruşlar, MonCoin ve NodeCoin tam sayı kalır; 1000 altındaki fiyatlar tam sayıdır (§3.9). |
| 2 | F10 zafer / yenilgi | Boss'a 0 kartla girilir; zaferde 1 kart hakkı doğar ve seçim ekranı kendiliğinden açılmaz. Yenilgide Boss ödülü ve kart hakkı 0'dır. Aynı döngüde ikinci kesim MC vermez, kart hakkı verir. |
| 3 | Momentum Climb | Rekor Boss F50 ile Revive F41'de başlar ve Revive durağında bekler (düşman yok, Stamina azalmaz); seçenekler F1, F11, F21, F31, F41; F1 … F40 oynanmaz ve coin vermez (NodeCoin değişmez), 4 Boss Pass ve 4 kart hakkı gelir, MonCoin yalnızca Head Start'tan gelir; Remembered Path'in Boss'ları başlangıç açmaz; durak kaydedilip yeniden açılınca hiçbir şey iki kez ödenmez; Start Floor F41'i (Cruise) başlatır; seçilen başlangıç F11 yalnızca F1–10'u atlar; bölge ortası (F45) sunulmaz; Head Start'sız run da bitirilmiş bölgeden başlar (yalnızca parası yoktur); Head Start 2 iki katlık F1 MonCoin'i verir; Auto Floor Start durağı kendiliğinden bitirir. Trail Memory 5 ile Cruise katı 20 yerine 14 yuvadır ve katın MonCoin toplamı tam katla aynıdır (±1e-9). Ordunun 1.5 sn'de erittiği kat Overrun ile anında düşer ve Stamina harcamaz. |
| 4 | Node fiyatı | Coin Gain I'in bütün seviyeleri tek tek ve toplu alındığında aynı toplamı verir (`costs[]` toplamı). |
| 5 | R1 ve ilk Fusion | Masa açıktır ve parçalar yeni ordudan gelir: NovajiMon ve iki farklı element Evolve edilir, tarif bir kez alınır, parçalar Evolved kalır, Fusion Power satırı açılır; aynı tarif ikinci kez alınamaz (Round 56 E). |
| 6 | R10 → F200 → Endless RC | F190 kapı Boss'u son Rebirth hakkını verir (run durmaz); F200 ilk Rebirth'ten beri açıktır. F200 Relic'i, Relic de Crown'u açar. F200→F250 ilk ilerleme +5 RC verir. F250'de kayıt yükleme +0, F210 tekrarı +0, F260'ın ilk kesimi +1 RC verir. |
| 7 | Savaş modeli sapması | Sabit bir orduyla F30, F60 ve F100'de dörder tam kat (tek canavar akışı) oynatılır. Yetenek patlamaları kat sonuçlarını zamanlamaya duyarlı yapar; bu yüzden sim'de 4 katın, Godot'ta 8 tohum × 4 katın ortalaması alınır. Godot'taki ortalama kat süresi `sim.py::fight` sonucunun ±%15 içinde olmalıdır. Alınan hasar ±%30 içinde olmalıdır; F100'de bilinen model farkı yüzünden ±%70 (§16.7). Tam sayı vuruşları ve gerçek kontrol süreleri hasar gürültüsünü büyütür; katlar arası Majimon yeniden doldurma süresi senaryoda 2 sn sabittir ve iki tarafta da yetenek sayaçlarını doldurur. Kontrol etkilerinin gerçek etkisi `cc_factor` yaklaşımıyla karşılaştırılır; fark büyükse `ENEMY_ROLES.interval` değil, sınıfların `cc` değerleri güncellenir. |
| 8 | Kart teklifi | Aynı tohumla 10 000 teklif üretilir. Nadirlik frekansları ağırlıkların ±%1 içinde olmalıdır. Kopya teklif ve uygunsuz kart görülmemelidir. |
| 9 | Kayıt | Kart teklifi açıkken ya da "Later" ile kapatılmışken çıkış yapılıp girilir: aynı teklif ve aynı sayıda bekleyen hak gelir. Kat ortasında çıkış yapılıp girilir: kat başından devam edilir ve o katın NC'si iki kez verilmez. |
| 10 | Akış kuralları | Gerçek oyuncu playtest'inde ilk run ~20 sn sürmeli, run'ların %90'ında ≥ 1 Node alınmalı ve tırmanış medyanı ≤ 5 dk olmalıdır. Değilse yalnızca `node_cost_scale` (±0.1), Stamina parametreleri veya Head Start kat sayıları ayarlanır. |
| 11 | Dil (yalnızca İngilizce) | `crosscheck.py` geçer: her anahtar dolu, Türkçe harf yok, yalnızca izinli semboller. Godot'ta `grep` ile `.gd`/`.tscn` dosyalarında oyuncuya görünen sabit metin bulunmaz; eksik anahtar çalışma zamanında anahtarın kendisi olarak görünür ve test bunu yakalar. |
| 12 | Auto-Pick Cards | Teklif [Common, Epic, Rare, Epic] iken ilk Epic alınır; seçim ekranı açılmaz, oyun durmaz. Anahtar kapalıyken 2 hak birikir; anahtar açılınca ikisi de hemen seçilir ve Select Card butonu gizlenir. Reroll hakkı harcanmaz. |

**C. Ölçülecek telemetri (playtest):**

- **Run bazında:** run başına başlangıç/bitiş katı, süre, NC, alınan Node sayısı, ölüm nedeni.
- **Kart bazında:** teklif edilen, seçilen ve o run'daki Boss sonucu (Slay the Spire yaklaşımı: teklif / seçilme / kazanma oranları ayrı izlenir).

### 15.7. Önerilen Kodlama Sırası

1. `GameData` + `Formulas` + birim testleri (test_vectors yeşil olmadan ilerleme yok).
2. Realm sahnesi (görseller yer tutucu şekil, §13 üretim notu): Hero, Mouse, tek düşman rolü, dalga ve kat döngüsü, MonCoin, Mouse Attack / Hero Vitality Upgrade'leri.
3. Ölüm → Özet → Node ekranı (Root + 4 dal, fiyatlar JSON'dan) → Revive (seçilen başlangıç katından) ve Momentum Climb: Rekor Boss, Boss Pass, başlangıç katı, Cruise.
4. Ordu: NajiMon, sınıf Unlock'ları (MC), Evolve, pasifler, harcama algoritması (§5.4).
5. Boss: kit yetenekleri, öfke, kontrol kuralları; kart teklifi ve 42 kart.
6. Kayıt sistemi (§14.3) ve Prolog / FTUE.
7. Rebirth, Fusion, Rebirth ağacı (Act 2).
8. Endless, Ascension, F999.
9. Steam, yerelleştirme, cila.

## 16. Simülasyon Doğrulaması

### 16.1. Yöntem

`tools/sim.py`, oyunun tüm kurallarını içeren bir oyuncu simülatörüdür:

- kat (tek canavar akışı, harita kapasitesi) ve Boss savaşı (0.1 sn adım);
- harcama algoritması (§5.4);
- kart teklifi (§9.3);
- Node, MC ve RC alım politikası;
- Rebirth, Fusion ve Endless.

`tools/sim_report.py` 6 farklı tohumla (1–6) tam oyunu F200'e kadar oynatır. Ayrıca tohum 1 için Endless'ı F999 Final Boss'una kadar sürdürür. Sonuçlar `tools/sim_results.json` dosyasına yazılır; aşağıdaki tablolar bu dosyadan üretilir.

**Simülasyon oyuncusu** hızlı karar verir ve harcama algoritmasını kusursuz uygular. Gerçek oyuncunun süresi tahminen **×1.3–1.5** olur: menülerde düşünme, ara sahneler, manuel tıklama. Süre hedefleri bu yüzden "simülasyon saati" olarak okunmalıdır. **Run arası süre (Round 56 E, 28 Aralık 2026):** sim her run'ın sonuna bitiş esi + Özet + Node ağacı için 45 sn + alınan Node seviyesi başına 2 sn ekler (en çok 90 sn; `sim.OVERHEAD_*`). Eski değer 10–40 sn idi; denge günlüğündeki gerçek oyunda (12–17 Aralık 2026, 191 ardışık run çifti) bu ara medyan 91 sn (çeyrekler 71–113) ölçüldü, sim hâlâ yaklaşık yarısını sayar.

### 16.2. Kabul Ölçütleri

| Ölçüt | Hedef | Sonuç (6 tohum: min – maks) | Durum |
|---|---|---|---|
| Act 1 (F100 kapısı) süresi | 2.5–7.5 sa | 2.55 – 2.77 (ort. 2.68) sa | ✔ |
| F200 (Crown) süresi | 3.5–16.0 sa | 4.5 – 5 (ort. 4.75) sa | ✔ |
| İlk run süresi | 40.0–90.0 sn | 62.4 – 62.4 (ort. 62.4) sn | ✔ |
| İlk Boss (F10) kesimi | 12.0–35.0 dk | 15 – 15.1 (ort. 15) dk, 5. run | ✔ |
| Node alamadan biten run (alınacak Node varken) | ≤ %10 | 0 – 0 (ort. 0) % | ✔ |
| Normal Boss başına run, Act 1 (ort.) | — | 3.38 – 3.75 (ort. 3.56) | bilgi |
| Normal Boss başına run, tüm oyun (ort.) | — | 1.67 – 1.79 (ort. 1.74) | bilgi |
| Normal Boss başına run (en kötü) | ≤ 12 | 5 – 5 (ort. 5) | ✔ |
| Milestone Boss başına run | ≤ 14 | 0 – 5 (ort. 1.76) | ✔ |
| Rekor Boss'a yeniden tırmanış (medyan) | ≤ 5 dk | 0.1 – 0.6 (ort. 0.25) dk | ✔ |
| Run içinde en uzun alımsız süre | ≤ 120 sn | 77.4 – 98.5 (ort. 89.2) sn | ✔ |
| En uzun run (Act 1 / Act 2 / Endless) | ≤ 15 / 15 / 15 dk | 10.4 dk / 10.4 dk / 10.7 dk | ✔ |
| Stamina bitince sona eren run | — | 55.1 – 61.7 (ort. 58.2) % | bilgi |
| Act 1 run sayısı | — | 25 – 28 (ort. 26.5) | bilgi |
| Endless: Crown → F999 Final Boss | 1.5–14.0 sa | 6.61 sa, 114 run, Final Boss: kesildi | ✔ |
| Run süresi (medyan) | — | 4.2 – 4.5 (ort. 4.32) dk | bilgi |
| Run başına kat (medyan) | — | 12 – 15 (ort. 14.3) | bilgi |
| F200'e kadar toplam run | — | 47 – 49 (ort. 47.8) | bilgi |

**Karar notu (8 Aralık 2026, Denge v3):** denge baştan kuruldu (§18): Stamina run saati, tam sayılar, düşük sayılı oyun başı, 1–2 NC'lik ilk Node'lar. Run'lar kısadır (Act 1 medyanı ~4.58 dk) ve Act 1 ~26.5 run sürer; normal bir Boss Act 1'de ortalama ~3.56 run ister. Önceki "normal Boss ≤ 3 run" ölçütü bu sürümde **geçerli değildir**; yerine "ilk run ~20 sn", "neredeyse her run sonunda Node" ve "tırmanış ≤ 5 dk" ölçütleri kullanılır. Simülasyonda Act 1 ≈ 2.68 saat ve F200 ≈ 4.75 saattir; gerçek oyuncu ×1.3–1.5 sürer.

### 16.3. Boss Başına Run Sayısı

Her Boss için ölçülen değer: o bölgeye bu Rebirth döngüsünde ilk girişten Boss'un kesildiği run'a kadar geçen run sayısıdır. 6 tohum üzerinden ortalama ve en yüksek değer verilir.

| Döngü | Boss | Tür | Run (ort.) | Run (en kötü) | İlk kesim (sa, ort.) |
|---|---|---|---|---|---|
| R0 | F10 | Normal | 5 | 5 | 0.25 |
| R0 | F20 | Normal | 3 | 3 | 0.46 |
| R0 | F30 | Normal | 4 | 4 | 0.71 |
| R0 | F40 | Normal | 4.83 | 5 | 1.04 |
| R0 | F50 | Milestone | 4.17 | 5 | 1.45 |
| R0 | F60 | Normal | 3 | 3 | 1.79 |
| R0 | F70 | Normal | 3.17 | 4 | 2.12 |
| R0 | F80 | Normal | 2.83 | 3 | 2.32 |
| R0 | F90 | Normal | 2.67 | 3 | 2.48 |
| R0 | F100 | Milestone | 2.83 | 3 | 2.66 |
| R1 | F50 | Milestone | 3 | 3 | 3.29 |
| R1 | F100 | Milestone | 1.33 | 2 | 3.63 |
| R1 | F110 | Kapı | 1.67 | 2 | 3.67 |
| R1 | F120 | Normal | 1 | 1 | 3.69 |
| R1 | F130 | Normal | 1 | 1 | 3.75 |
| R1 | F140 | Normal | 1 | 1 | 3.78 |
| R1 | F150 | Milestone | 1 | 1 | 3.8 |
| R1 | F160 | Normal | 1 | 1 | 3.82 |
| R3 | F50 | Milestone | 2 | 2 | 3.89 |
| R3 | F100 | Milestone | 1 | 1 | 4.08 |
| R3 | F120 | Normal | 1 | 1 | 4.13 |
| R3 | F130 | Kapı | 1 | 1 | 4.16 |
| R3 | F140 | Normal | 1 | 1 | 4.17 |
| R3 | F150 | Milestone | 1 | 1 | 4.2 |
| R3 | F160 | Normal | 1 | 1 | 4.21 |
| R4 | F50 | Milestone | 1 | 1 | 3.98 |
| R4 | F100 | Milestone | 1 | 1 | 4.14 |
| R4 | F130 | Normal | 1.5 | 2 | 4.23 |
| R4 | F140 | Kapı | 1 | 1 | 4.25 |
| R4 | F150 | Milestone | 1 | 1 | 4.27 |
| R4 | F160 | Normal | 1 | 1 | 4.29 |
| R4 | F170 | Normal | 1 | 1 | 4.31 |
| R4 | F180 | Normal | 1 | 1 | 4.41 |
| R7 | F50 | Milestone | 2 | 2 | 4.04 |
| R7 | F100 | Milestone | 1 | 1 | 4.13 |
| R7 | F150 | Milestone | 1 | 1 | 4.35 |
| R7 | F160 | Normal | 1 | 1 | 4.38 |
| R7 | F170 | Kapı | 0.75 | 1 | 4.42 |
| R7 | F180 | Normal | 0 | 0 | 4.53 |
| R7 | F190 | Normal | 0 | 0 | 4.55 |
| R7 | F200 | Milestone | 0 | 0 | 4.57 |
| R8 | F150 | Milestone | 1 | 1 | 4.53 |
| R8 | F170 | Normal | 1 | 1 | 4.57 |
| R8 | F180 | Kapı | 1 | 1 | 4.59 |
| R8 | F190 | Normal | 1 | 1 | 4.61 |
| R9 | F150 | Milestone | 0 | 0 | 4.59 |
| R9 | F180 | Normal | 0 | 0 | 4.65 |
| R9 | F190 | Kapı | 0 | 0 | 4.67 |
| R9 | F200 | Milestone | 0 | 0 | 4.69 |
| R10 | F150 | Milestone | 1.33 | 2 | 4.76 |
| R10 | F190 | Normal | 1 | 1 | 4.84 |
| R10 | F200 | Milestone | 1 | 1 | 4.86 |

Act 2 döngülerinde (R1+) eski bölgelerin normal Boss'ları tabloda gösterilmez; kabul ölçütüne dahildir.

### 16.4. Rebirth Döngüleri

| Döngü | Bu döngüyü oynayan tohum | Döngü süresi (sa, ort.) | Döngüdeki run (ort.) |
|---|---|---|---|
| R0 | 6 / 6 | 2.67 | 26.5 |
| R1 | 6 / 6 | 1.09 | 11.5 |
| R2 | 0 / 6 | — | — |
| R3 | 2 / 6 | 0.59 | 6 |
| R4 | 2 / 6 | 0.58 | 5 |
| R5 | 0 / 6 | — | — |
| R6 | 0 / 6 | — | — |
| R7 | 4 / 6 | 0.37 | 3.5 |
| R8 | 3 / 6 | 0.3 | 3 |
| R9 | 1 / 6 | 0.09 | 2 |
| R10 | 6 / 6 | 0.18 | 2 |

Act 2'de kat sınırı olmadığı için bir run birden çok Rebirth basamağı Boss'unu kesebilir; Rebirth o hakların hepsini birden kullanır ve aradaki R değerleri atlanır (ör. R1 → R3). Bu yüzden her tohum yalnızca bazı döngüleri oynar. R0 ≈ 2.67 sa sürer; Act 2 döngüleri çok daha kısadır. Pecorella'nın prestige ölçütü (prestige sonrası eski rekora dönüş süresi) bu tabloyla izlenir.

### 16.5. Endless İlerlemesi (tohum 1)

| İlk ulaşılan kat | Crown'dan sonra (sa) | Ascension | Toplam kazanılan RC | Eternal Power |
|---|---|---|---|---|
| F210 | 0.19 | 13 | 18 | 0 |
| F250 | 0.19 | 13 | 18 | 0 |
| F300 | 0.38 | 22 | 26 | 1 |
| F350 | 0.38 | 22 | 26 | 1 |
| F400 | 0.54 | 29 | 32 | 7 |
| F500 | 1 | 44 | 39 | 14 |
| F600 | 2.03 | 74 | 49 | 24 |
| F700 | 3.08 | 103 | 59 | 34 |
| F800 | 4.21 | 133 | 69 | 44 |
| F900 | 5.38 | 164 | 79 | 54 |
| F990 | 6.42 | 192 | 88 | 63 |
| F999 (Final Boss) | 6.61 | 198 | 89 | 64 |

### 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı)

| Parametre | Şimdi | Etki |
|---|---|---|
| `floor_groups`, `group_every_s` | 3 grup; 7 sn | Kalabalık akış (§2.3): katın kaç grupta geldiği ve grupların aralığı. Az grup = büyük grup, canavar daha uzun yaşar ve daha çok ulaşır; kısa aralık zayıf orduda grupları üst üste bindirir (baskı). |
| `spawn_jitter`, `group_first` | 0.6; 2 | Gövdenin doğuş zamanının rastgele kayması (yuva aralığının payı; yalnızca oyun) ve ilk katlarda grup penceresinin sınırı (F1'de 2, kat başına +1; ilk run'ı korur). |
| `map_cap_*`, `map_spawn_*` | 8 + 2/bölge (en çok 24); 300 + 30 px/bölge (en çok 600) | Harita kapasitesi ve doğuş mesafesi (§2.3). Kapasite artınca aynı anda saldıran canavar artar (baskı). Hız haritayla büyüdüğü için (`map_speed_mult`) yürüme süresi her haritada aynıdır. |
| `floor_transition_s` | 2 sn | Kat geçişi yürüme animasyonu |
| `upgrade_cap_base` | 20 | Sert Upgrade tavanı (Round 47 F): tavandaki satır alınmaz; Upgrade Cap Node'ları yükseltir. Büyütmek run içi alımı uzatır, küçültmek MonCoin'i Evolve aşamalarına iter. |
| `stamina_step_mult`, `stamina_step_max` | ×1.4, 10 | Act 2 / Endless'ta sınır bölgesinin Stamina bütçesi. Tüketim artışından (2.2) büyük seçilirse Act 2 run'ları uzar. |
| `stamina_base`, `stamina_drain_*` | 20; 0.27 / 0.45 / ×2.2 | Run uzunluğunu ve bölge başına gereken Endurance yatırımını belirler (§2.6). |
| `node_cost_scale` | 0 | +0.1 → tüm Node'lar %26 pahalı. Run sayısını **artırır**; akış kuralı yeniden doğrulanmalıdır. |

### 16.7. Bilinen Yaklaşımlar

- **Kontrol etkileri:** simülasyonda `cc_factor` ile alınan hasar azaltması olarak temsil edilir (§3.8).
- **Mekanik kartlar:** `sim_value` ile yaklaşık stat değerine çevrilir (§9.4).
- **Mouse alanı:** ek hedeflere tam hasar oranıyla, düşman yoğunluğundan bağımsız modellenir.
- **Boss yetenekleri:** ortalama DPS'i değiştirmez (bütçe kuralı, §3.4). Simülasyon yalnızca normal vuruş DPS'ini kullanır.
- **Majimon yetenekleri patlamadır (10 Aralık 2026 (7)):** ordunun hasarının yarıdan fazlası yeteneklerden gelir. Simülasyon onları oyundaki gibi atar: her formun sayacı savaşta işler, bekleme dolunca ilk hedeflerine birden vurur (öldürmeyi aşan pay sıradakine geçer, §3.7) ve sıfırlanır. Sahne boşken ve kat geçişinde sayaç dolu bekler; sayaçlar run boyunca kalır. Güç tablosu (`compute_power`, Godot `Army.expected`) yeteneği ortalama DPS olarak gösterir; savaş ise temel saldırıyı (toplam − yetenek payı) sürekli, yeteneği patlama olarak uygular. Kalabalık akışta canavarlar iki yetenek arasında ana karaktere ulaşır. Yetenekler sürekli sayılsaydı ana karakterin aldığı hasar yarı yarıya eksik görünürdü.

Bu yaklaşımların oyundaki gerçek karşılığı §15.6 test 7 ile ölçülür. Büyük Evolved ordusu ve geniş harita (F100, 10 şerit) Godot'ta sim'den yaklaşık %50–60 fazla hasar alır. Bu bilinen bir model farkıdır, test toleransı orada %70'tir.

### 16.8. Oyuncu Tipi Testi (Denge v3.1)

`tools/playtest.py` aynı oyunu farklı Node alım alışkanlıklarıyla oynatır (3 tohum, 40 saat sınırı) ve şunları ölçer: ilk Boss, Act 1 ve Crown süresi; en uzun tıkanma (rekor kat ilerlemeden geçen run ve süre); Node alınamayan run oranı; run içinde alımsız geçen süreler. Sonuçlar `sim_report.py` ile `sim_results.json`'a yazılır.

| Oyuncu tipi | Node alışkanlığı | İlk Boss | Act 1 | Crown (F200) | En uzun tıkanma | Node'suz run |
|---|---|---|---|---|---|---|
| Planlı | fiyat / değer sırasıyla alır (sim oyuncusu) | 15 dk | 2.66 sa, 26 run | 4.87 sa | 2 run / 0.1 sa (R0 F100) | 0 % |
| En ucuzu alan | her zaman en ucuz seviyeyi alır | 12.4 dk | 2.96 sa, 28.3 run | 4.9 sa | 3 run / 0.2 sa (R0 F100) | 0 % |
| Rastgele | alabildiklerinden rastgele alır; MutateCoin'i de rastgele harcar | 12.4 dk | 3.98 sa, 33 run | 6.97 sa | 3 run / 0.5 sa (R0 F50) | 0 % |
| En pahalıyı alan | alabildiğinin en pahalısını alır | 16.3 dk | 2.78 sa, 46.7 run | 6.92 sa | 6 run / 0.4 sa (R0 F40) | 2.85 % |
| Saldırıya yüklenen | önce Attack + NajiMon dalları, artanla diğerleri | 15.3 dk | 2.44 sa, 30.7 run | 5.06 sa | 2 run / 0.2 sa (R0 F20) | 0 % |
| Cana yüklenen | önce Health dalı, artanla diğerleri | 16.1 dk | 3.02 sa, 30.3 run | 5.32 sa | 2 run / 0.2 sa (R0 F100) | 0 % |
| Stamina'ya yüklenen | Stamina ×2, can / zırh ×0.25 ağırlık (Boss'ta ölmeli) | 16 dk | 3.06 sa, 30 run | 5.49 sa | 4 run / 0.4 sa (R0 F50) | 0 % |
| Cana / zırha yüklenen | can / zırh ×2, Stamina ×0.25 ağırlık (Stamina'sı bitmeli) | 15.1 dk | 2.63 sa, 28.3 run | 4.72 sa | 2 run / 0.1 sa (R0 F30) | 0 % |
| Stamina almayan | Stamina gövdesine hiç dokunmaz | 11.6 dk | — | ulaşamadı (R0 F49) | 1181 run / 36.3 sa (R0 F49) | 91.1 % |
| Build yapmayan | MutateCoin harcamaz: element sınıfı ve Evolve açmaz | 15 dk | 8.27 sa, 53.3 run | ulaşamadı (R6 F158) | 15 run / 3.8 sa (R5 F150) | 29.6 % |

**Okuma:**

- **Sıra önemsiz, ihmal önemli.** Planlı, en ucuzu alan ve rastgele alan oyuncu birbirine yakın sürede bitirir: her run'da bir şey alan oyuncu cezalandırılmaz. Tek dala yüklenen ya da yalnızca pahalı Node'u bekleyen oyuncu yavaşlar ama bitirir.
- **Stamina almayan oyuncu Act 1'i bitiremez** (kullanıcı kararı: Stamina Node'u almadan derine gidilemez; Round 56 C'den beri F49'da kalır: tehdit rampası + bölge başında tam tüketim + geç Act 1 tüketim çarpanı. "Her oyuncu tipi Act 1'i bitirir" beklentisi bu tip için geçerli değildir; Endurance her an alınabildiği için çıkmaz değildir, MC kararı 28 Aralık 2026). Özet ekranı bitiş nedenine göre ne alınacağını söyler (`ui.summary.tip_exhausted`, `ui.summary.tip_death`), ipuçları Stamina dalını gösterir.
- **Build yapmayan oyuncu Act 2'yi geçemez** (kullanıcı kararı): element sınıfı ve Evolve açmayan oyuncu ilk Rebirth'lerden sonra duvara toslar.
- **Alımsız süre:** hiçbir oyuncu tipinde run içinde 120 sn'den uzun alımsız dönem kalmadı (yumuşak Upgrade tavanı, §5.2). Planlı oyuncuda en uzun değer 98.5 sn, en uzun run 10.4 dk'dır (Endless 10.7 dk).
- **En uzun run:** hedef Act 1 ve Endless'ta 15 dk, Act 2'de 15 dk'dır (karar 9 Aralık 2026). Act 2'de kat sınırı olmadığı için tek run'da 60–80 kat çıkılan büyük tırmanışlar uzar; oyuncu tiplerinde en uzun run 12.5 dk'dır ve bu sürede alımsız dönem yoktur.

**Gerçek motorda karşılaştırma:** aynı test Godot'ta bot ile de oynatılır (`game/tests/run_tests.gd`, `-- --only=playtest --until=crown`): bot yeni profilden başlar, Auto-Strike gibi vurur, harcama algoritmasıyla (§5.4) alır, kartları Auto-Pick kuralıyla seçer, Node'ları politikasına göre alır ve her Rebirth'ü yapar. İlk Boss, Act 1, Crown süreleri ve en uzun alımsız süre simülasyonla karşılaştırılır; fark büyükse önce simülasyon düzeltilir (§15.6).

**Bu testle bulunan ve düzeltilenler (8 Aralık 2026):** sert Upgrade tavanı (Act 2'de 5–40 dk alımsız süre) → yumuşak tavan; Act 2'de etkisiz Stamina (10 katta 23 dakikalık sürünme, 70 dakikalık run) → Rekor Boss basamağı; Endless'ın 2 saatlik ilk run'ı → Ascension tabanı F186 ve 5 başlangıç seviyesi; simülasyonda MutateCoin'in bir run gecikmeyle harcanması ve Sovereign's Decree'nin çift sayılması.

## 17. v1.0 İncelemesinin Karşılanması

| # | İnceleme maddesi (sayfa) | v2.0 çözümü | Bölüm |
|---|---|---|---|
| 1 | Run geliri F1 için 25 NC varsayımı; ilk ölümde 1–2 NC (s.2) | Gelir kat × gerçekleşen öldürme × rol coin olarak simülasyonda hesaplanır. İlk run ~20 sn sürer ve ~5 NC verir (Denge v3, §2.6); ilk Node'lar 1–2 NC'dir. | §5.1, §6.2 |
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
| 16 | Sovereign's Decree çarpımsal patlaması, yıldız harcama paradoksu (s.5) | Toplamsal +%35 / form ağırlığı; Fusion = 3 (Round 56 E: yıldız kalktı, parçalar harcanmaz). | §4.5 |
| 17 | NovajiMon darboğazı (s.5) | Run başına en fazla 20 Fusion; koleksiyon birden fazla run'a yayılır. | §4.5 |
| 18 | Boss HP'si, oyuncu DPS'i, zırh ve ritim (s.6) | Boss HP/hasar/aralık/direnç, öfke, yetenek bütçesi ve simülasyon. | §3.4, §16 |
| 19 | Kritik tavanı mı taban mı (s.6) | Sınıf kritiği tabandır; tek ortak tavan %100'dür. | §3.6 |
| 20 | Armor yüzde puan mı (s.6) | Armor toplamsal puandır (0.01 = %1), tavanı %80'dir. Minimum hasar 1'dir. | §3.5 |
| 21 | Boss'ta root, stun, knockback, infaz, Max HP %; Fusion bölge avantajı (s.6) | Stagger kuralı, infaz bağışıklığı, Max HP % /6. Avantaj Fusion'a bir kez uygulanır. | §3.4, §4.5 |
| 22 | 10. Rebirth F190 koşulu, F200 Relic (s.7) | `Gate(R) = 100 + 10R` Rebirth hakkı veren Boss'tur (9 Aralık 2026: Act 2'de run'ı durdurmaz). F200 = Crown. | §7.1 |
| 23 | Endless RC ödülü (s.7) | Yeni 10'luk eşik başına 1 RC. Tekrar, kayıt veya respec ödül vermez. | §8.1 |
| 24 | Act 2 düşümlerinde Rebirth çarpanları (s.7) | Excel'de taban ve oyuncu düşümü yan yana verilir (Kat_Tablosu). | Excel |
| 25 | Node Overflow 1.18 → 1.22, ~760 kat (s.7) | Karar: 1.18 → 1.19 (F200'de ~×5.3). | §7.3, §18 |
| 26 | Tam ağaç sonrası RC kullanımı (s.7) | Eternal Power: +%10 hasar ve +%10 Max HP / RC. | §7.4 |
| 27 | Floor Skip ve boş ordu; açılmamış Boss'a atlama (s.8) | Floor Skip kaldırıldı. Her run F1'den başlar; ordu ilk katlardan itibaren canlı kurulur ve Blitz düşmanları hasar vermez. Kesilmemiş Boss Boss Pass ile geçilemez. | §2.4 |
| 28 | Telafi kartı ve otomasyon sırası; Auto-Upgrade ile Auto-Recruit aynı MonCoin (s.8) | Telafi kartı yok: kart hakkı Boss'tan bağımsız olarak her 10 katta doğar. Tek harcama algoritması ve Fusion rezervi. | §2.4, §5.4 |
| 29 | Respec run içinde mi (s.8) | Respec yalnızca run'lar arasında yapılır. | §6.1 |
| 30 | Dalga yoğunluğu, 10'lu gruplar, kat süresi (s.8) | Dalga kalktı (10 Aralık 2026 (5)): kat tek akıştır, 20 yuva + Crowd Density. Sürü 3'lüdür. Doğuş aralığı ve harita kapasitesi tanımlıdır. | §2.3 |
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
| Akış | Neredeyse her ölümde 1–2 Node alınır. Her 50 katta bir Boss biraz daha zor olabilir. Act 1 ~5 sa / F200 ~20 sa iyi. (7 Aralık'taki "normal Boss başına 3–4 run farm olmayacak" maddesi, 8 Aralık'taki Denge v3 kararlarıyla yeniden yorumlandı: run'lar çok kısaldı; bkz. aşağıdaki satırlar ve §18.2 "Boss başına run".) |
| Denge v3: oyun başı ve build (8 Aralık 2026) | Oyun başı zorlamalı; ilk run'da her şey tek vuruşta ölmemeli. Sonraki saatlerde kombolar ve doğru build önem kazanmalı; build yapmayan oyuncu ileride geçememeli. Denge, benzer oyunlar incelenerek sıfırdan kuruldu (§18.3). |
| İlk Node fiyatları (8 Aralık 2026) | İlk alınacak Node'lar 1–2 NodeCoin'dir; fiyatlar sonradan yükselir (§6.3). |
| Tam sayılar (8 Aralık 2026) | Verilen ve alınan vuruşlar kesirli olmaz ("ya 2 vursun ya 3; biz de ya 5 vuralım ya 6"): Tam Sayı Kuralı (§3.9). |
| Stamina (8 Aralık 2026) | Run'ın bir Stamina bütçesi vardır: 20 ile başlar, saniyede 1 azalır, ilk run ~20 sn'de biter. İlk 10 katta 1/sn, F11'den itibaren 5/sn. F10'a gelindiğinde Stamina neredeyse sınırsız gibidir ve Boss can ile dövüşülür; F11'de Stamina baskısı geri döner. Derine gitmek için Stamina Node'ları gerekir (§2.6). |
| Prolog sırası (8 Aralık 2026) | Önce hikâye, sonra yaratıklar. Ölmeden Node ekranına geçilmez (§6.2). |
| LunaMon (8 Aralık 2026) | LunaMon, hiç Majimon satın alınmadan da oyun başından itibaren ana karakterin yanındadır (savaş dışı yoldaş; §3.1). |
| Uyarı ve ipucu metinleri (8 Aralık 2026) | İpuçları yaratıkların üstünde durmaz; savaş alanının dışına, sol alt ve sol üst köşeye alındı (§12.4). |
| Revive ve tırmanış (Momentum Climb, 7 Aralık 2026; önceki "her Boss checkpoint açar" kararının yerine; başlangıç katı 10 Aralık 2026 (3) ile değişti, aşağıda) | Revive 0 Majimon ve 0 MonCoin ile başlar (önceden her zaman F1'den). Checkpoint seçici, Stipend, Hazırlık ekranı ve telafi kartları yoktur: incremental oyunda ikinci bir taktik ekranı olmaz, taktik Node ağacındadır. Kesilmiş Boss'lar tekrar çıkmaz, ödülleri verilir (Boss Pass). Alt katlar Node'larla hızlanan Blitz ile geçilir; Rekor Boss'a yakın katlar Trail Memory ile seyrelir ama katın coin'i korunur. Kabul: tırmanış medyanı ≤ 5 dk. |
| Ordu sınırı (8 Aralık 2026; önceki "sınıf başına 10/20/40/100 limit" kuralının yerine) | Orduya sınır yoktur; "Army full" durumu olmaz. Sahnede her formdan tek sprite ve yanında xN sayacı; x3, x6 ve x10'da farklı özellik (görsel) alır; sayaç x20–x30'a ve ötesine gider. Army Cap Node'ları Recruiter (birim fiyatı indirimi) oldu; doğal fren fiyattaki `k²` terimidir. |
| Focus / Spread (8 Aralık 2026; Round 49 ile baştan) | x3'ten itibaren (17 Aralık 2026, Round 49: baştan, her sınıf) oyuncu her sınıf için yaylımı tek düşmana (Focus) ya da yakındaki farklı düşmanlara (Spread) yollayabilir; anahtar MajiMon kartındadır. |
| Dil | GDScript |
| Run ortası çıkış | Kat başından devam |
| Merge Mastery | Evolved güç harcanan birimle orantılıdır |
| Yıldız kuralı | Yıldız Round 56 E ile kalktı (28 Aralık 2026); yerine form ağırlığı: toplamsal, Evolved 1, Fusion 3 |
| Endless | Float + F999 tavanı |
| Ana karakter HP'si | Upgrade menüsüne Hero Vitality eklendi |
| Kart zamanlaması (7 Aralık 2026; önceki "Boss kesilince kart" kuralının yerine) | Kart Boss'tan bağımsızdır: run'da her 10 kat temizlenince 1 kart hakkı birikir. Seçim ekranı kendiliğinden açılmaz; HUD'daki **Select Card** butonundan oyuncu istediği an açar. Seçilmeyen haklar run sonunda silinir (§9.1). |
| Auto-Pick Cards (7 Aralık 2026) | Chance dalında 1 seviyelik Node. Realm'de açıkken kart hakkı ekran açılmadan teklifin en yüksek nadirlikteki kartına harcanır (§9.1). |
| Otomasyon anahtarları ve Ayarlar (7 Aralık 2026) | Auto-buy Upgrades, Auto-buy Majimon ve Auto-pick Cards anahtarları Realm sağ panelinin altındaki Auto şeridindedir; oyuncu oynarken anında açıp kapar. Fusion Reserve ve Excluded Classes Fusion sekmesinin altındadır. Ayarlar ekranında yalnızca oyunu etkilemeyen seçenekler vardır: Display, Audio, Controls (tuş atama) (§5.4, §12.3). |
| Arayüz stili (7 Aralık 2026) | Karakterler ve dünya pixel art; arayüz modern: yuvarlak köşeli kareler, yumuşak gradyan, altın seçim kenarı, elmas sekmeler, Fredoka + Nunito yazı tipi. Pixel font ve kare kare UI çerçevesi yok (§12.2.1, §13.1). |
| Sürekli alım (8 Aralık 2026) | Oyuncu oyunun her anında bir şeyler yapmalıdır: 2–3 dakika boyunca hiçbir şey satın almadan ya da Upgrade yapmadan kalmamalıdır. Ölçüt `idle_seconds_max`; `tools/playtest.py` ve `sim_report.py` ölçer (§16.2, §16.8). |
| Oyuncu tipi testi (8 Aralık 2026) | Denge, yalnızca en iyi oynayan sim oyuncusuyla değil, bilmeden / mantıksız Node alan oyuncu tipleriyle de sınanır; mantıksız çıkan sonuç düzeltilir (§16.8). |
| Görsel üretimi (9 Aralık 2026) | Kullanıcının yüklediği PNG'lerin hepsi konsept görseldir. Oyuna giren her görsel önce PixelLab ile pixel art'a çevrilir, sonra oyuna alınır (§13). `-Q` dosyaları yalnızca stil örneğidir; temel Majimon'lar da yeniden üretilir. |
| Üretim sırası ve sınırı (9 Aralık 2026) | Üretim hakkı sınırlı olduğu için sıra: ana karakter, LunaMon, temel ve Evolved Majimon → Act 1 haritaları → Act 1 yaratıkları → kartlar → Fusion Majimon → Act 2 yaratıkları → Act 2 haritaları. Şimdilik yalnızca oyunda görünen yön üretilir; koşu ve saldırı animasyonları sonra yapılır. |
| Sprite ayrıntısı (9 Aralık 2026) | "Detaylı" seçildi: sprite'lar eski 32–96 px ölçüleri yerine ayrıntılı (100 px ve üstü) üretilir; boyut tablosu §13.1'de. |
| Harita katmanları (9 Aralık 2026) | Her bölge üç ayrı görseldir: yatayda kesintisiz zemin, üst manzara şeridi, saydam alt ön plan şeridi; hepsi sola akar. Atmosfer partikülleri sonra eklenir (§13.1). |
| Kart yazıları (9 Aralık 2026) | Kartlarda yazısız tasarım kullanılır; kart adı ve içeriği Godot'tan yazılır. Yazılı tasarımlar yalnızca hangi görselin hangi karta ait olduğunu göstermek içindir (§13.1). |
| PixelLab kütüphanesi (9 Aralık 2026) | Üretilen bütün karakterler, haritalar ve kartlar PixelLab sitesinde de görünmelidir: ileride başka yerde kullanmak ve sprite'ları PixelLab'te üretmek için (§13). |
| Bakış yönü (9 Aralık 2026) | Konseptlerde kimi sağa kimi sola bakar; oyunda herkes koştuğu ya da saldırdığı yöne bakar. Her sprite kullanılmadan önce yönü denetlenir (§13). |
| Mouse: önce tek hedef, sonra alan (9 Aralık 2026) | Oyun başında Mouse yalnızca imlecin altındaki düşmana vurur. İlk Mouse alanı bonusuyla (Blast Radius, Wide Sweep…) vuruş alana döner (§3.7). |
| Mouse büyüsü (9 Aralık 2026) | Her Mouse vuruşunda ana karakterden vurulan noktaya hızlı bir büyü gider; dümdüz değil, rastgele yukarıdan ya da aşağıdan kavisli (§3.7, §13.1). |
| Mouse tıklamaları (9 Aralık 2026) | Hızlı çift tıklamada ikinci tıklama sonradan kendiliğinden vurmamalı; vuruş, sprite'ın göründüğü yere tam isabet etmeli (§3.7). |
| Sürü ayrı noktalardan gelir (9 Aralık 2026) | Sürü üyeleri dip dibe gelmez; her biri ayrı noktadan gelir, tek vuruş hepsini düşürmez (§2.3). |
| Genişleyen görüş (9 Aralık 2026; 10 Aralık 2026 (5) ile haritaya göre sabit oldu) | Düşman ordusu büyüdükçe harita genişler ve kamera uzaklaşır; ordu hiçbir zaman ekran dışına ya da kenarlara taşmaz. Artık uzaklık kalabalığı izlemez, haritaya göre sabittir (§13.1). |
| Node'da çift tıklama (9 Aralık 2026) | Node ağacında bir Node'a çift tıklamak onu satın alır (§12.3). |
| Oyuna özel imleç (9 Aralık 2026) | Oyunun kendi imleci olur; PixelLab ile üretilir (§12.3). |
| Act 2'de kat sınırı yok (9 Aralık 2026) | Oyuncu yalnızca F100'de (Act 1 biter) ve F200'de (Act 2 biter) durur; arada ve F200'den sonra kat sınırı konmaz, çıkabildiği kadar çıkar. Eski "her Rebirth +10 kat" tavanı kalktı (§7.1). |
| Majimon ve LunaMon animasyonları (9 Aralık 2026) | 9 temel + 9 Evolved form için Idle, Walk, Run, Attack, Skill; LunaMon için Idle, Walk, Run (kullanıcı listeyi onayladı). Yalnızca bakış yönü; PixelLab Characters bölümünde (§13). |
| Yer gölgesi ve atmosfer partikülü (9 Aralık 2026) | Karakterler havada duruyor gibiydi: her gövdenin altına hafif, küçük bir gölge eklendi. Ortamı yansıtmak için bölgeye özel atmosfer partikülleri eklendi (§13.1). |
| Bildirimler tıklayınca kapanır (9 Aralık 2026) | Başarım ve bildirim kutuları yerinde kalır (üst şeridi kısa süre kapatmaları sorun değil), ama tıklanınca hemen kapanır (§12). |
| Esc oyun menüsünü açar (9 Aralık 2026) | Esc doğrudan Ayarlar'ı değil, Pause benzeri bir menüyü açar; oradan Ayarlar'a ya da Ana Menü'ye gidilir. Node Tree'de Ana Menü'ye dönüş ve ayarlara götüren bir simge vardır (§12). |
| Sekmelerde tuş numarası yazmaz (9 Aralık 2026) | "Upgrade 1, MajiMon 2" yerine yalnızca ad; sekmeler kolay tıklanır olmalı (§12.2). |
| Arayüz türe göre düzenlenir (9 Aralık 2026) | Referans tasarım birebir izlenmek zorunda değildir; arayüz, bu türdeki oyunlarda beklenen düzene göre kurulur (§12). |
| Act 1 canavar animasyonları (9 Aralık 2026) | Act 1'in 50 canavarı (40 normal + 10 Region Boss) canlandırılır; yalnızca bakış yönü (§13). |
| Düz ölüm (9 Aralık 2026) | Canavarların ölüm animasyonunda vuruş efekti olmaz; nasıl öldükleri sprite'a bağlanmaz (onu alev de öldürebilir buz da), yalnızca düz ölürler (§13). |
| Ana karakterin gözleri yeşil (9 Aralık 2026) | Ana karakterin gözleri yeşildir; gözün içi boş görünen kareler düzeltilir (§13). **Ek (9 Aralık 2026 (6)):** gözün etrafı beyaz, içi yeşil, göz bebeği siyah olmalı; bütün sprite'lar tek tek denetlenir (bazı karelerde bir göz kahverengi, öteki yeşil kalmıştı). |
| Dış çizgi düzeltmesi (9 Aralık 2026) | PixelLab'te üretilen her karakter görselinin çevresindeki açık renkli noktalar temizlenir: yarı saydam pikseller silinir, koyu çizginin dışına yapışmış açık pikseller silinir, kenar tek bir dış çizgi rengine boyanır (kural ve kontrol §13). Yeni karakter: referans değiştirilmeden yüklenir, v3 + 8 yön + low top-down; PixelLab'in görsel araçları kullanılmaz; hiçbir karakter sorulmadan silinmez. |
| Vuruş ve skill efektleri (9 Aralık 2026) | Majimon'lar vurduğunda canavarın üstünde ya da vurulan alanda, her skill'e uygun bir efekt çıkar (§13.2). |
| Node durumları ayırt edilir (9 Aralık 2026) | Node ağacında coin yetmeyen, alınabilir, fullenmiş ve seçili Node birbirinden açıkça farklı görünür (§12.2). |
| Partiküller mantıklı olmalı (9 Aralık 2026) | Havada uçuşan kemik gibi şeyler olmaz. Earth'te yaprak, Water'da su, Fire'da kül; öteki bölgelerde de o ortamda gerçekten uçuşabilecek parçacıklar (§13.1). |
| Act 2'de en uzun run hedefi (9 Aralık 2026) | Kat sınırı kalkınca Act 2'nin büyük tırmanış run'ları uzadı. Kullanıcı öneriyi kabul etti: en uzun run hedefi Act 2'de 36 dk (`run_minutes_max_act2`), Act 1 ve Endless'ta 30 dk kalır. Boss'un Stamina dolumu kısılmaz ("çıkabildiği kadar çıksın"). |
| Biriken Rebirth hakları (9 Aralık 2026) | Act 2'de F110 … F190 Boss'ları ilk kesimde birer Rebirth hakkı kazandırır, run durmaz. Oyuncu istediği zaman Rebirth yapar ve biriken hakların hepsini birden alır (ör. F130'a çıktıysa 3 RC ve 3 basamak çarpan). Güçlü oynayan Act 2'yi daha az döngüyle bitirir (§7.1). |
| F999 finali kalır (9 Aralık 2026) | Endless F201'den F999'a sınırsızdır; F999 Boss'u oyunun finalidir. |
| Run bitişinde kısa es ve yazı (9 Aralık 2026) | Ana karakter ölünce ya da yorulunca Özet hemen gelmez; oyuncu ne olduğunu görsün diye kısa bir es verilir, ekrana bitişi söyleyen kısa bir yazı çıkar ve yanında karakterin o bitişe ait animasyonu oynar (§2.5). Revive'da da animasyon görünsün diye kısa bir es vardır. |
| Farklı bitişe farklı animasyon (9 Aralık 2026) | Her bitiş kendi animasyonunu alır: Stamina bittiyse karakter tek dizinin üstüne çöker; ölüm, Retreat ve zafer ayrıdır (§2.5, §13). |
| Animasyonlar oyuna bağlandı (9 Aralık 2026) | Ana karakterin animasyonları oyunda oynar (§13). |
| Ana karakter animasyonları (9 Aralık 2026) | Önce yalnızca ana karakterin animasyon kareleri üretilir (durma, yürüme, koşma, vuruş, hasar alma ve gereken ötekiler). Karakter tek yöne koştuğu için yukarı, aşağı ve sola bakan kareler yapılmaz. Üretim PixelLab'te yapılır ve karakter PixelLab'in Characters bölümünde görünür (§13). |
| Oyun dili | Oyun tamamen İngilizce: UI, hikâye, açıklamalar, başarımlar ve Steam sayfası. Tasarım belgesi Türkçe kalır (§0.2, §21). |
| Savaş alanı okunabilirliği (9 Aralık 2026 (6)) | Majimon'lardan çıkan ışınlar kaldırıldı. Canavarın tasarımı her zaman görünmeli: bir canavarın üstünde aynı anda tek vuruş efekti, aynı anda en çok üç skill efekti oynar (§13.2). |
| DPS metre (9 Aralık 2026 (6)) | Solda açılıp kapanan bir liste, kimin ne kadar hasar verdiğini gösterir (§12.2). |
| Ordunun tamamı sahnede (9 Aralık 2026 (6)) | Kullanıcı: "sahip olduğum bütün Majimon'lar çıkmıyor, bazen anlık değişiyorlar." Çözüm: sınıf başına tek gövde (Evolved varsa o, temel birimler aynı etikette), her gövde geldiği yuvada kalır (§13.2). "Her formdan tek sprite" kuralının yerini alır. |
| **Denge v4, adım 1: geçilmiş katlar izlenmez** (9 Aralık 2026 (7)) | Kullanıcı: "F150'den sonra oyun kendi kendine oynuyor; incremental oyunda her an bir şey yapman gerekir." Karar: Blitz artık savaş değildir; geçilmiş katlar tek kısa sahnede geçilir, ödülleri toplu verilir (§2.4). Ordunun bir anda erittiği her kat (Cruise ya da yeni kat) **Overrun** ile anında düşer ve Stamina harcamaz. "Revive her zaman F1'den" kararı geçerlidir (sayaç F1'den başlar), ama oyuncu saniyeler içinde gerçek savaşa girer. Eski Blitz savaşı, Blitz koruması ve Swift Return'ün hız bonusu kalktı. |
| **Denge v4, adım 2: Rebirth dengesi** (9 Aralık 2026 (7)) | Rebirth'in MonCoin çarpanı 10'dan 8'e indi; düşman hasarı Rebirth başına ×1.5, Act 2 Boss canı bölge başına ×1.2 büyür (§7.1). Daha sert değerler (coin ×2–3, düşman canı ×2^R) simülasyonda Act 2'nin sonunu kilitledi; izleme sorununu asıl çözen Blitz sahnesi ve Overrun'dır. Boss'ların "can yakması" adım 3'te oyuncunun kesebildiği Boss saldırılarıyla tamamlanır. |
| **Resolve** (9 Aralık 2026 (7)) | Oyun hiçbir yerde kilitlenmemeli: yeni bir Region Boss kesilmeden biten her run 1 Resolve yükü verir (+%15 hasar, Max HP ve Max Stamina; en çok 30 yük); yeni Region Boss'ta ve Rebirth'te sıfırlanır (§2.4). |
| **Denge v4, adım 3: oyuncuya el ver** (9 Aralık 2026 (7)) | Elle basılan üç yetenek (Nova, Rally, Guard; F10 / F30 / F50 Boss'larıyla kalıcı açılır), her Boss'un kesilebilen yüklü saldırısı (kesilmezse Max HP'nin %35'i, her seferinde daha sert) ve savaşılan katlarda tıklanınca açılan sandık (§3.10). Hiçbiri otomatikleşmez; refleks istemez, dikkat ister. "Elit zayıf noktası" bu adımda yapılmadı (Boss'un zayıf noktası ve sandık yapıldı). |
| **Denge v4, adım 4: otomasyon yalnızca geçilmiş katlarda** (9 Aralık 2026 (7); 10 Aralık 2026 (4) ile "rekorun payına kadar" kuralı, 10 Aralık 2026 (6) ile sınırsız en ucuzdan alım yerine geçti) | Otomatik alım (Upgrade, Majimon, Evolve, Fusion) Blitz ve Cruise'da çalışır, New Ground'da durur; yeni katlarda oyuncu alır (§5.4). "Sürtünmesiz otomasyon" sütunu bu sınırla güncellendi (§1.4). Auto-Pick Cards değişmedi. |
| **Denge v4, adım 5: MonCoin'e anlamlı harcama** (9 Aralık 2026 (7)) | **Tüccar:** savaşılan F5, F15, … katlarında üç maldan biri (run boyu bonus; fiyat katın gelirine bağlı). **Skill Mastery:** sınıfa özel, pahalı skill hasarı satırı (§5.4.1). |
| **Denge v4, adım 6: derin Node ağacı** (9 Aralık 2026 (7)) | 17 yeni Node (128 toplam): Kinship ve dört Bond (sınıf sinerjisi), üç **birbirini dışlayan** ödünleşimli çift (Glass Cannon / Iron Hide, Spellblade / Beastmaster, Marathoner / Plunderer), her Rebirth'le açılan altı Echo Node'u (§6.6). İlerleme hızı `node_cost_stretch` ile dengelendi. |
| **Oyun süresi: şimdilik kısa kalır** (10 Aralık 2026) | Denge v4 ile izleme süresi kalktı ve oyun kısaldı (sim saati: Act 1 ~2.68 sa, F200 ~4.75 sa, Endless ~6.61 sa). Kullanıcıya soruldu; kararı: "Şimdilik kısa kalsın." Süre hedeflerinin indirilmiş alt sınırları (`content.TARGETS`) geçerlidir; oyunu uzatmak (özellikle Act 2) ileride ayrıca ele alınır. |
| **Node simgeleri özelliğe göre** (10 Aralık 2026) | Her Node'un simgesi bulunduğu dala göre değil **verdiği özelliğe** göre seçilir ("Health dalında diye hepsi can simgesi olmasın"); aynı özelliği veren Node'lar aynı simgeyi kullanabilir. Simgeler PixelLab'te üretilir. Unlock Node'u o Majimon'un kendi görselini, Evolve Node'u Evolved görselini, Passive Node'u element amblemini gösterir (§13.1). |
| **Adım 3 ve 5 görselleri PixelLab'te** (10 Aralık 2026) | Yetenek simgeleri, Boss'un zayıf noktası, sandık (kapalı / açık), tüccar ve altı malı PixelLab'te üretildi ("gerekli görselleri pixellab'da yap"). Haleler ve sersemleme yıldızları çizim olarak kalır. |
| **Serbest tıklama** (10 Aralık 2026 (2)) | Oyuncu tıkladığı kadar vurur: elle vuruşta bekleme ve zamanlama yoktur (bekleme halkası kalktı); otomatik tıklayıcıya karşı tavan saniyede 10 vuruş. Taban hasar 2'ye indi, oyun başı DPS'i aynı kaldı (§3.7). | "Mouse vuruşunda oyuncu tıkladığı kadar vurabilsin… Tabi hile yapacak kişiler için buna bir minimum limit koyalım." |
| **Auto-Strike yavaş başlar** (10 Aralık 2026 (2)) | Auto-Strike 5 seviyeli Node'dur: 1. seviyede saniyede 1 vuruş, 5. seviyede normal oyuncu hızı (3/sn), Attack Speed ile en çok bunun 2 katı. Elle tıklama üstüne eklenir. **Sağ tık** (ya da Auto şeridindeki Strike anahtarı) açar / kapatır; alındıktan sonraki ilk run'da kılavuz anlatır. | "Otomatik vuruşlar başta yavaş başlasın… Maks hız normal bir oyuncunun iki katı… Sağ tıklamak bir işe yaramıyorsa onu otomatik vuruşu açma kapama yapabiliriz." |
| **İmleçte işaret yok** (10 Aralık 2026 (2)) | Bekleme halkası, sürekli duran alan çemberi ve canavarın üstündeki "seçili" köşeleri kalktı; vuruş yeri büyünün patlamasından anlaşılır. | Halka zamanlama varmış, köşeler otomatik nişan varmış gibi gösteriyordu; çember göz yoruyordu. |
| **Kılavuzlar** (10 Aralık 2026 (2)) | Oyuncu yeni bir işi ilk kez yapabildiği an oyun durur ve yeri gösterilerek anlatılır; oyuncu yapınca oyun sürer (§12.4). | "Mesela oyuncu Majimon Node'unu açtı ve artık NajiMon satın alabiliyorsa ilk parasını biriktirebildiği anda oyun bir dursun… Burada güzel bir guide yapmamız lazım." |
| **Basamak fiyatı** (10 Aralık 2026 (2)) | Bir Node'un üst basamağının ilk seviyesi, alt basamağın son iki seviyesinin fiyatları arasındadır (§6.5). | "Endurance II'nin ilk seviyesi Endurance I'in 2. seviyesiyle neredeyse aynı paraya satılıyor… 4. seviyesi ile 5. seviyesi arasında bir paraya sahip olsun." |
| **Sınıfa göre birim fiyatı** (10 Aralık 2026 (2)) | Her Majimon sınıfının kendi taban fiyat çarpanı ve birim başına artış adımı vardır (§4.2). | "Majimonların hepsinin birebir aynı fiyat olması çok saçma ve tek düze." |
| **Menü** (10 Aralık 2026 (2)) | Ana Menü'de ayrı Node Tree düğmesi yok (oynanmış profilde Continue Node Tree'yi açar); Esc menüsünün ilk satırı dönülecek ekranı söyler (Back to Realm / Node Tree / Summary…); Node Tree'deki menü düğmesi üç çizgidir; Ana Menü'de Achievements ekranı (Steam başarımlarından fazlası oyun içi); otomatik alımın yeni katlardaki durumu "By hand" yazar (10 Aralık 2026 (6) ile kaldırıldı). | "Esc basınca sadece Back yazıyor… hangi sayfadaysa oranın ismi yazsın." · "Ana menüde Achievements ekranı olması gerekiyor." · "Auto-buy üstünde resting yazıyor, o ne anlama geliyor anlamadım." |
| **Sandık animasyonu** (10 Aralık 2026 (2)) | Sandık yukarıdan düşer, ezilip zıplar, ışık halesinde bekler, ara sıra sıçrar; açılınca kapak fırlar, ışık sütunu yükselir, coin ve mücevherler saçılır. | "Chest çıktı ama çıkış animasyonu, açılış animasyonu yoktu; o yüzden çok yavan durdu." |
| **Test profilleri** (10 Aralık 2026 (2)) | F12 menüsüne Act 1 F50 ve F100 kapısı (Rekor Boss F90) profilleri eklendi; "R" yerine "Rebirth" yazılır. | "F12 ile açtığımız developer testlerine F50 ve F100'den başlamayı da koy. R ne?" |
| **Başlangıç katı seçimi** (10 Aralık 2026 (3); toplu ödeme ve Blitz bölgesi 10 Aralık 2026 (4) ile değişti) | Kullanıcı: "150. floordan başlayacağı zaman karakter hiç bişeye saldırmadan bomboş ileri koşuyor … oyuncuya node tree'de revive buttonun yanında başlamak istediği floor'u seçme verelim." Savaşsız Blitz koşu sahnesi kalktı. Node ağacında Revive'ın yanındaki seçici F1'i, en yüksek başlangıcın altındaki her bölgenin ilk katını ve en yüksek başlangıcı (Blitz'ten sonraki ilk kat; varsayılan) sunar. Başlangıç katının altındaki katların coin'i, Boss Pass ödülleri ve kart hakları Revive anında toplu gelir. "Revive her zaman F1'den" kararının yerine geçer. |
| **Start Wave durağı** (10 Aralık 2026 (3)) | Kullanıcı: "Revive dedikten sonrada start wave gibi bişey ekleyelim ki kişi parasını harcayıp ekibini kursun." Revive'dan sonra harcanacak coin ya da kart varsa run durakta bekler (düşman yok, Stamina azalmaz), HUD'da Start Wave düğmesi ve ilk kez bir kılavuz çıkar. "Start/Play butonu yok" kararı yerinde: oyuna giriş yine Revive'dır, Start Wave run'ın içindeki ilk dalgayı başlatır. |
| **Head Start ve Auto Wave Start Node'ları** (10 Aralık 2026 (3); Head Start miktarı 10 Aralık 2026 (4) ile değişti) | Kullanıcı: "Node'lara minimum bir başlama goldu node'u koyalım … Otomatik wave start node da koyalım." Head Start (5 seviye) her run'a başlangıç katının seviye başına 1 katlık MonCoin gelirini verir; Auto Wave Start (Auto şeridinde Wave anahtarı) durağı otomatik alımdan sonra kendiliğinden bitirir. |
| **Element Affinity Node'ları** (10 Aralık 2026 (3)) | Kullanıcı: "node'lara farklı farklı elemental damage arttıran nodelar koymalıyız. böylelikle fusion yapmanın mantığı olur." Sekiz Node, her biri kendi Evolve Node'unun yanında, seviye başına +%40 element hasarı; Fusion iki elementinin bonusunu çarparak alır. Node sayısı 128. |
| **Fusion'sız Act 2 bitmez: Element Kalkanı** (10 Aralık 2026 (3)) | Kullanıcı: "floor 150den başlıyorum fusion yapmadan oyunu oynayabiliyorum … Oyuncu Fusion yapıp build yapmadan bu kadar ileri levellere gidememeli." Ölçüm: Fusion'sız sim oyuncusu F200'e Fusion'lı oyuncuyla aynı sürede varıyordu. Act 2 canavarları Fusion olmayan Majimon'un hasarını F100'ün üstündeki her bölge için %10 azaltır (en çok %90); Fusion ve Mouse tam vurur. Sonuç (sim, 3 tohum): Fusion'lı oyuncu F200 ~4.75 sa; Fusion'sız oyuncu 25 saatte F190'da takılı kalır. |
| **Sürü: yüzlerce canavar, aynı coin** (10 Aralık 2026 (3)) | Kullanıcı: "oyun ilerledikle gelen yaratıkların sayıları yüzlerce olmalı … bir floorda kazanılan coin değişmez ama yaratık başına verdiği coin azaltılarak denge tutturulur." Her yuva bölge başına büyüyen bir pakettir (F160'ta 16 üye); üyeler kendi canını taşır (paket canı × max(1, üye × 0.3)); coin üyelere bölünür, katın coin'i aynı kalır. Ölçüm: önceden sınır katlarında bir dalga ~0,6 sn'de eriyordu ve canavarlar doğdukları yerde ölüyordu; şimdi sınırda dalga erime medyanı ~1,5 sn, p90 ~3,5 sn, Boss savaşı ~13 sn. |
| **Denge v5** (10 Aralık 2026 (3)) | Stamina tüketimi bölge başına ×2.2 (önce ×3), Rekor Boss basamağı ×1.4 (önce ×3); Act 2 Boss ve kat canavarlarının canı bölge başına büyür (Boss ×1.2; 10 Aralık 2026 (5) ile arttı). Neden: run'ların %93'ü Stamina bitince bitiyordu, savaş hiç zorlamıyordu; şimdi run'lar daha çok Boss duvarında biter ve Rebirth sonrası tek run 36 dk'yı aşmaz. Süre hedefleri korunur (Act 1 ~2.68 sa, F200 ~4.75 sa). |
| **Sesler ve bölge müzikleri** (10 Aralık 2026 (3)) | Kullanıcı: "Oyuna sesleri ekle … bölümlere göre örnek müzikler de koy. Seslerin çok üst üste binmediğinden ve karmaşık olmadığından emin ol. Bana sormadan oyuna ekle." Ses tasarımı §13.3'te: 43 efekt, 14 parça (8 element bölgesi, köy, yıkık köy, kale, Boss, Ana Menü, Node ağacı), PixelLab ile üretildi; kopya sınırı, bekleme, öncelik, müzik kısma ve çapraz geçişle `Audio` autoload'u çalar. |
| **Başlangıç yalnızca bitirilmiş bölgeden** (10 Aralık 2026 (4)) | Kullanıcı: "bir oyuncu 91. flooru açtığında 91den başlayamaz. 100. floor bossunu kesince 91. den başlayabilir. Yani Region bitince o Region'dan başlama özelliği açılır." Başlangıç seçenekleri F1 ve bu döngüde **oynanarak** bitirilmiş her bölgenin ilk katıdır (`Formulas.top_start_floor(Profile.cycle_cleared)`); Remembered Path'in kesilmiş saydığı Boss'lar başlangıç açmaz (Node'ları sıfırlanmış oyuncu oynamadığı bölgeden başlayıp ilk vuruşta ölüyordu). F1'in üstünden başlamak Head Start ister. Blitz / Cruise uzunluğu tablosu ve Blitz Path Node'ları kalktı. |
| **Atlanan katlar coin vermez; başlangıç parası Node'dan** (10 Aralık 2026 (4)) | Kullanıcı: "91. kata kadar kazanacağı parayı vermek yerine node ağacından belirli bir coin ile başlamayı açsın … 91. flooru geçebileceği kadar bir para birimi olmalı … oyunu çok basitleştirmemeli ama oyuncu alt regionlarda tıkanıp kalmamalı." Atlanan katlar MonCoin ve NodeCoin vermez; kart hakları ve Boss Pass sayacı gelir. Head Start I (5 sv.), II (3 sv., eski Blitz Path I) ve III (2 sv., eski Blitz Path II) run'ı başlangıç katının seviye başına 3 / 8 / 20 katlık MonCoin geliriyle başlatır; Swift Return +10 kat. Miktar simülasyonla seçildi: Act 1 süresi eski toplu ödemeli düzenle aynı kalır (6.3–6.6 sa), hiçbir run başlangıç katında takılmaz. |
| **Otomatik alım rekorun payına kadar** (10 Aralık 2026 (4); 10 Aralık 2026 (6) ile kaldırıldı) | Kullanıcı: "Otomatik satın almanın durması mekaniğini beğenmedim … Yeni bir Node ağacı ile otomatik satın almayı yapılmış maks satın almanın belli bir yüzdesine getirme olsun. Örneğin ilk node maks satın almanın %50'sine kadar getirsin sonra yavaş yavaş %100'üne kadar gelsin." Seçenek "Rekora kadar" seçildi. Otomatik alım her katta çalışır; her Upgrade satırını ve sınıfın birim sayısını oyuncunun en yüksek seviyesinin %50'sine kadar alır; Muscle Memory I (3 sv.) ve II (2 sv.) seviye başına +%10 ekler, tavan %100. Payın üstünü oyuncu alır. "Otomasyon yalnızca geçilmiş katlarda" kararının (9 Aralık 2026 (7), adım 4) yerine geçer. |
| **Otomatik alım en ucuzdan, sınırsız** (10 Aralık 2026 (6)) | Kullanıcı: "Otomatik satın alma olayı biraz yanlış işliyor. Basitleştirelim. Otomatik satın alma açınca alınabilir en ucuzdan satın almaya başlasın. Önceki satın alımlara dikkat etmesin." Auto-Upgrade / Auto-Recruit açıkken MonCoin yettikçe alınabilir en ucuz satırı / birimi alır (Evolve önce, Fusion en son); rekor payı, Muscle Memory I–II Node'ları (Node sayısı 121 → 119), "By hand" durumu ve kılavuzu kaldırıldı. Simülasyon değişmez (sim oyuncusu zaten her alımı yapıyordu). "Otomatik alım rekorun payına kadar" kararının (10 Aralık 2026 (4)) yerine geçer. |
| **Dalga yok: kat tek canavar akışıdır** (10 Aralık 2026 (5)) | Kullanıcı: "10 wave = 1 floor … Wave mantığını silip sadece Floor mantığı ile ilerlesek … 1 Floor geçmek için belirli sayıda yaratık gelir ve kesilince floor geçilir. Çünkü şuan normal yaratıkların hiç bir anlamı yok … bazen normal yaratıklardada zorlanıp floor atlayamamaları falan lazım." Bir kat 20 yuvalı tek akıştır (Crowd Density seviye başına +10); yuvalar 0,7 sn arayla tek tek gelirdi (10 Aralık 2026 (7) ile gruplar hâlinde gelir), dalga arası bekleme ve dalga arasında can yenileme yoktur; Kat Öfkesi 45 sn'de başlar. Wave Density → Crowd Density, Continuous Wave → Swift March (kat geçişi 0.5 sn), Wave Rush → Enemy Rush, Start Wave → Start Floor; katın coin'i aynı kaldı. Ölçüm (sim): Stamina bitince biten run oranı %61'den %37'ye indi (6 tohum ortalaması); planlı oyuncunun Act 1 run'larının %45'i normal canavarlarda, %20'si Boss'ta ölümle biter (tohum 1). | §2.3, §3.4, §6 |
| **Harita büyür: yakın başlar, uzaklaşır** (10 Aralık 2026 (5)) | Kullanıcı: "oyun başında yaratıklar daha yakında canlanıp … oyun ilerledikçe haritanın büyüdüğü ve daha uzaktan daha güçlü yaratıkların geldiği bir sistem olabilir." Her bölgenin haritası bir doğuş mesafesi (300 px'ten bölge başına +30, en çok 600) ve bir kapasitesi vardır (8 gövdeden bölge başına +2, en çok 24); fazlası kapıda bekler. İlk haritada canavar yakından gelir (ilk değerler kapasite 1 + 1/bölge idi; 10 Aralık 2026 (7) ile canavarlar gruplar hâlinde gelir, kapasite büyüdü ve hız haritayla büyür). Mesafe ve kapasite simülasyonda da gerçektir. | §2.3 |
| **Kamera haritaya göre sabit** (10 Aralık 2026 (5)) | Kullanıcı: "kamera uzaklığı haritalara göre sabit olsun. Çünkü oyunda bazen sürekli zoom-in zoom-out yapıyor kamera ve göz yoruyor. Büyük bir yaratık grubu geleceğini bildiğimiz haritalarda zoom-out sabit kalsın." Uzaklık bölgenin şeritlerinden (10 Aralık 2026 (7)'den beri kapasiteden ayrı: max(3, bölge)) ve doğuş mesafesinden hesaplanır, bölge boyunca değişmez, bölge değişince bir kez yumuşakça geçer (§13.1). 9 Aralık 2026'daki "Genişleyen görüş" kararının yerine geçer. | §13.1 |
| **Kesimsiz NodeCoin yok; basamak kilidi** (12 Aralık 2026; kilit 12 Aralık 2026 (2) ile kaldırıldı) | Kullanıcı: "Oyuna başlar başlamaz 1 adet Nodecoin veriyoruz ve her revive'a hiç yaratık kesmese bile 1 node coin alıyor bu saçma olmuş … yaratık kesmeden node coin vermeyelim … 20 stamina var ve yaklaşık 20 sn canlı kalıyoruz. 10 tane falan yaratık kesebiliyoruz ve bu 10 node coin ile Endurance II'yi alabiliyoruz. ikinci seviye bir Node oyuna başladığımız ilk andan itibaren alınıyor olması mantıksız … Oyuncu 2. seviyelere geçmek için azda olsa uğraşmalı." (1) İlk run'ın Root garantisi kalktı: NodeCoin yalnızca canavar kesimiyle gelir. (2) Basamak kilidi: bir ailenin üst basamağı (Endurance II …) alt basamak tam dolmadan açılmaz (§6.1). Zincir fiyat kuralı (10 Aralık 2026 (2)) üst basamağın fiyatını alt basamağın son iki seviyesi arasına koyuyordu, ama alt basamakta 1 seviye yettiği için oyuncu onu atlayabiliyordu. Sim (planlı oyuncu): 1. run 8 NC (Root + Endurance I ×2 + Sharp Click I), 2. run Endurance I'i bitirir, Endurance II ilk kez 3. run'da (~1 dk) alınır. | §5.1, §6.1, §6.2 |
| **Kilit yerine Node fiyat merdiveni ve seviye çeşitliliği** (12 Aralık 2026 (2)) | Kullanıcı: "İkinci seviye Node ilk seviye full olmadan alınmıyor gibi birşey olmamalı. Balance öyle bir ayarlanmalıki 1. seviye node 4 olmadan 5. alınacak paraya sahip olmamalı, 2. seviye node 4 olmadan 3. seviye alınacak paraya sahip olmamalı … Daha ilk Runda 2. seviye alacak coine sahip olmamalıyız. Yani ilk run yaklaşık 10 coin veriyorsa 2. seviye bir node min 100 coin falan istemeli. 1. seviye node'ın 4. seviyeside 70 coin falan istemeliki oyuncu hemen bütün node'ları alıp oyunu bitirmesin. Bazı node'lar 5 seviye bazısı 1 bazısı 2-3 yada 4 olmalı …" (1) Basamak kilidi kalktı: üst basamak alt basamağın 1 seviyesiyle açılır. (2) **Seviye merdiveni:** her seviye öncekinin en az ×g'si (L1'i 1 NC olan Node'da ×4, pahalılarda en az ×1.6); Endurance I 1 → 4 → 16 → 64 → 260, Endurance II 130'dan başlar. (3) Basamak kuralı ileri yönde: üst basamağın ilk fiyatı alt basamağın son iki seviyesinin arasına itilir. (4) Seviye sayısı 1–5 arası dağıtıldı (1 seviyeli 48, 2 seviyeli 7, 3 seviyeli 20, 4 seviyeli 12, 5 seviyeli 41), toplam etki korundu. (5) İlk Boss 12 run sınırında kalsın diye Endurance I seviye başına +8'den +10 Stamina'ya çıktı. Sim (planlı oyuncu, tohum 1): 1. run 8 NC; Endurance I'in 4. seviyesi 6. run'da (~5 dk), Endurance II 10. run'da (~10 dk); ilk Boss 11. run'da (~15 dk). | §6.1, §6.3 |
| **Test raporu: iki sınır, Armor, yetenek alanları, bölge atlama** (12 Aralık 2026 (3)) | Kullanıcı: "klasöre Majimon denge ve bug test raporu adında bir rapor koydum onu incele ve içindekileri yap." Yanıtlar: Boss kesimi için "Kesince dolmasın"; bitirilen bölgeler için "Atlansın, para verilmesin"; orta oyun run'ı için "Biraz uzasın, 4–8 dk" (12 Aralık 2026 (4) ile 8–15 dk); ödül eşikleri için "Ödüller dediği önemli ve farklı node geliştirmeleri örneğin yeni Majimon açmak gibi yada büyük bir geliştirme yada 3. seviye node lar 4. seviye nodeların açılması gibi düşündüm". Uygulanan: (1) Stamina Boss savaşında da azalır; Boss kesimi ve Boss Pass doldurmaz; Max Stamina büyüyünce yalnızca kazanç eklenir; tüketim 1 → 0.45 → ×2.2/bölge. (2) Revive kendiliğinden aşılan en yüksek Boss'un ardındaki bölgeden başlar (Node gerekmez); atlanan katlar coin vermez; F1 üstü başlangıç 10 katlık başlangıç kesesiyle gelir (kesesiz F11 run'ı 12 sn'de 0 NodeCoin ile bitiyordu), Head Start buna ekler. (3) Armor payı = A / (A + 60 × katın vuruşu / Max HP), en çok 0.75; vuruş başına oran denendi, Boss'ta zırh ~0'a iniyordu. (4) Her Majimon'un yeteneği kendi alanına vurur; toplam hasar korunur. (5) İlk kesime dek canavar vuruşu ×0.5; run'ın ilk tüccarı ×0.4; Steady Pace −%10/seviye; 2. kademe Node'lar ~F37–43'e indi; fiyat eğrisi gerilmesi 0.8 + F10 sonrası kaldırma 0.6 (ilk Node'lar aynı; Act 1 ≥ 2.5 sa kalsın); Resolve 0.15/yük (F90 duvarı ≤ 12 run); Eternal Ascension seviye başına 2 kat (Endless ≥ 1.5 sa). Ödül eşikleri: F10 / F20 Boss'larının MutateCoin'i yeni Majimon açar, 2. kademe Node'lar öne geldi. Endurance II / III sırası (rapor önerisi 1) 12 Aralık 2026 (4) ile fiyatla düzeltildi. Run'lar bitirilen bölge atlandığı için kısaldı (Bölge 2 ~1 dk, Bölge 4–10 ~2–3 dk); 4–8 dk hedefi henüz tutmuyor. | §2.4, §2.6, §3.5, §4, §5.4.1, §6 |
| **Run 8–15 dk; kat iadesi; Endurance III fiyatla sıralanır** (12 Aralık 2026 (4)) | Kullanıcı: "Run length target is 8–15 min (not 4–8). Do NOT add floors to regions. Instead: a) Raise the starting purse for runs that start above F1 from 3 floors' income to about 8–10 floors' income, so the player can build an army in the first minute of a new region. b) Add a stamina refund on floor clear: +10–15% of max Stamina per floor cleared (tune it). Run length should come from playing well, while a stamina-only build still dies to monsters. Report run lengths per region after the change." ve "Keep the step rule. Fix the Endurance order by price instead: set Endurance III Lv1 above Endurance II's last level (e.g. 8K) and reduce its effect from +100% to about +50% per level, so no single node breaks the game. Keep Endurance II as it is." Uygulanan: başlangıç kesesi 10 kat; savaşılan kat başına Max Stamina'nın bir payı geri gelir (13 Aralık 2026'ya dek %25; o gün katta harcanan Stamina'nın payı oldu) (Boss kesimi, Boss Pass ve Overrun vermez; "Kesince dolmasın" korunur); Endurance III L1 = Endurance II L4 × 2, +%50/seviye. Pacing için fiyat eğrisi gerilmesi 0.8, kaldırma 0.6. Ölçüm (6 tohum): Act 1 Bölge 2+ run medyanı 1.6 → 2.0 dk, bölge başına medyan 1–3.5 dk; Bölge 5'ten sonra run'ların %75–100'ü ölümle biter (Stamina bağlamaz, iade az etki eder). Kat başına ~20 sn ile 8–15 dk'lık run 25–45 kat (3–4 bölge) demektir; bugünkü bölge başına ~7 run ile Act 1 10 saati aşar, MonCoin'i hızlandırmak (deneme 1.24 → 1.26) run sayısını azaltır ama run'ı uzatmaz. Hedef kullanıcıya soruldu. | §2.4, §2.6, §6 |
| **Bir run birkaç Boss geçebilir: Boss Streak, Run Yorgunluğu, azalan kat iadesi** (12 Aralık 2026 (5); Boss Streak 13 Aralık 2026 (3) ile kaldırıldı, sayılar son değerleridir) | Kullanıcı: "Go with option 2: a run can pass several bosses, so run length comes from the build. Targets and guardrails: Weak/unbalanced builds: 2–4 min runs, die at the first region boss. Good balanced builds: pass 2–3 bosses, 8–15 min runs. Hard cap: even the best build should end by ~15 min. Keep the \"two limits\" rule: Every region boss is an HP/armor check: a stamina-only build dies there. The floor-clear stamina refund decays per region inside a run (e.g. 15% in the first region of the run, then -3% per region), so an HP/armor-only build still runs out of stamina. Keep Act 1 within your 2.5–7.5 h bounds by retuning node prices/region difficulty, not by adding floors." Uygulanan (sayılar bugünkü değerdir; 12 Aralık 2026 (6) ile değişti): (1) **Boss Streak:** run'da kesilen her yeni Region Boss (F200'e kadar) run sonuna dek hasar ×(1+3), Max HP ×(1+0), en çok 3 yük. Neden: run içi upgrade gücü kat başına ~×1.10 büyür, düşman canı ×1.23; yük olmadan Boss'u geçen run bile sonraki bölgenin 3–5 katında ölüyordu (ölçüldü: sonsuz Stamina ile de). Büyük Boss MonCoin'i (50 katlık gelir bile) ve yükseltme tavanını kaldırmak işe yaramadı. (2) **Kat iadesi** Max Stamina'nın payı, run'ın her yeni bölgesinde azalır (13 Aralık 2026'da katta harcanan Stamina'nın payı oldu). (3) **Run Yorgunluğu:** run'ın her yeni bölgesinde tüketim ×1 (iade azalması tek başına Max Stamina'sı büyük build'leri durdurmuyordu); **Geç Yorgunluk:** 540 sn'den sonra tüketim her 30 sn'de ×2 (kesin ~15 dk tavanı; can odaklı build Act 2'de 20 dk sürüyordu). (4) Run tavanı hedefi 30/36 → 15 dk. (5) Act 1 için Node fiyatı kaldırması 0.6, Resolve 0.15. Sim'e iki build tipi: `stamina_heavy`, `hp_heavy`. Ölçüm ve açık noktalar kullanıcı raporunda: Act 1 ≥ 2.5 sa ile run başına 2–3 Boss birlikte olunca run'ların çoğu ilk Boss'ta biten hazırlık run'larıdır. | §2.4, §2.6, §16 |
| **Uzun katlar (bölge 3+), Boss Streak yalnız hasar, Geç Yorgunluk HUD'da** (12 Aralık 2026 (6)) | Kullanıcı: "Do NOT relax the boss criteria (keep ≤12 runs normal, ≤14 milestone). A 20-run wall is 40–60 min stuck, which is worse than before. Go with longer floors instead, without adding new systems: From region 3 on, make floors denser so a fought floor takes ~25–30 s. Reduce Overrun after a Boss Streak stack so the next region's first floors are not cleared instantly. Tune the streak multipliers rather than adding mechanics. Target: balanced build passing 2–3 bosses = 8–12 min runs. Also fix: Stamina-only must never finish Act 1 fastest. Its rare lucky runs should not pass 3 bosses; make the region boss HP/armor check stricter for low-HP builds. HP/armor-only should end by stamina in the majority of runs (>60%). Constraint: no new systems this round, only retune the existing ones (Boss Streak, refund decay, Run Fatigue, Late Fatigue). If Late Fatigue is still needed, show it clearly on the HUD so the run end does not feel arbitrary." Uygulanan: (1) bölge 3'ten itibaren kat 8 grupta gelir (önce 3); savaşılan kat medyanı ~19 sn → ~26 sn. Katın canını ×2 yapmak denendi: kat yalnızca ~%10 uzadı (sahne boşalınca sıradaki grup hemen gelir, kat süresini grup sayısı × harita geçişi belirler). (2) Boss Streak hasar ×(1+3), Max HP ×(1+0): yük can vermez, sonraki bölge düşük canlı build için can / zırh kontrolü olur; daha küçük hasar yükü sonraki bölgenin ilk katlarını Overrun'dan çıkarır. Boss'un vuruşunu ×2–3 artırmak yalnız Stamina build'ini ayırmadı (Boss'u %90+ canla geçiyordu, asıl eleme bölgenin kendi katlarıydı). (3) Kat iadesi Max Stamina'nın 0.25'i, bölge başına −0.07 (13 Aralık 2026'da katta harcanan Stamina'nın payı oldu); Run Yorgunluğu ×1 (etkisiz; uzun katlarda dengeli build ikinci bölgede Stamina'sız kalıyordu). (4) Geç Yorgunluk 540 sn'den sonra her 30 sn'de ×2 kalır (olmadan en uzun run 16 dk); HUD'da son dakikada geri sayım, sonra çarpan rozeti. (5) Node fiyatı kaldırması 0.6 (katlar uzayınca Act 1 de uzadı). (6) **Overrun penceresi** 5 → 1.5 sn (listelenen dört ayarın dışında; kullanıcıya raporlandı): build'in ilk Boss'u kestiği run F1'den başlar ve yük çarpanıyla F1–F40'ın ~30 katını Overrun'la düşürüyordu (yalnız Stamina build'i bu run'da 4 Boss geçiyordu). Ölçüm: yük 0 → Overrun 0 ama run 1 Boss; yük ×2 → 8–15 Overrun katı. Sonraki Boss'a taşıyan her yük, 5 sn pencerede bölgenin ilk katlarını da eritiyordu; pencere 1.5 sn ile ilk Boss run'ında Overrun 0–8 kat, yalnız Stamina en çok 3 Boss. Boss ölçütleri (≤12 / ≤14 run) değişmedi. | §2.3, §2.4, §2.6, §16 |
| **Öncelik kalır; Boss Streak dengeye göre; Endless eski hızında; alımsız süre ipucu** (12 Aralık 2026 (7)) | Kullanıcı: "Keep the current priority: stamina-only never fastest, max 3 bosses per run. Accept the current run lengths (early regions 1–3 min, later 4–7 min median, max ~11 min). Keep the Overrun 1.5 s change. Optional, only if it needs no new system: scale the Boss Streak reward by the weaker of the two stats (stamina vs HP/armor investment), so balanced builds pass 2–3 bosses a bit more often (~10–15%) while one-sided builds don't gain. Questions / small fixes: 1. Endless went from 2.1 h to 8.2 h. Was that intended? If it's a side effect of denser floors, bring it back to ~2–3 h. 2. Weak builds can go 120–161 s without a purchase. Add a hint after ~90 s without a purchase that suggests Retreat and checking the Node Tree. Then commit this version and tell me when it's ready for a manual playtest." Uygulanan: (1) Boss Streak yük başına hasarı 3 + 0 × denge (Stamina ve can / zırh Node'larına harcanan NodeCoin'in küçüğü / büyüğü); ölçüm: dengeli build'in denge medyanı ~0.5, yalnız Stamina ~0.02, can / zırh ~0.2; bonus 2 ile Boss kesen dengeli run'ların 2–3 Boss geçen payı %4 → %12, yalnız Stamina değişmedi, **ama** can / zırh build'i ilk Boss run'ında (85 / 102 NC, denge 0.83) 3–4 Boss geçti; "one-sided builds don't gain" ve "max 3 bosses" bozulduğu için bonus 0 (kapalı), kural ve kod yerinde (kullanıcıya raporlandı). (2) Endless'ın uzaması kasıtlı değildi: yoğun katlar 8.2 → 3.6 sa, dar Overrun penceresi 3.6 → 2.1 sa etkiliyordu; ikisi de Act 1–2 içindi, Endless 3 grup ve 5 sn pencereye döndü. (3) Savaşta 90 sn alım yoksa ve hiçbir şeye para yetmiyorsa run'da bir kez Retreat + Node ağacı ipucu. | §2.3, §2.4, §12.4 |
| **Node ağacı görünümü, uzun bitiş yazısı, test etiketi** (13 Aralık 2026, tasarımcı isteği) | Kullanıcı (tasarımcının isteği): "UI/UX changes. Do NOT change any balance values." (1) Node ağacı: 12 Aralık 2026 (3)'ün iki değişikliği geri alındı: sürükleme yönü özgün hâline döndü, açılışta sığdırma ve ekran kenarındaki oklar kalktı; tekerlek bütün ağaç görünene kadar uzaklaşır. (2) Run bitiş yazıları anında kapanmaz: en az 1.6 sn ekranda kalır (bu sürede tıklama yok sayılır), sonra tıklama ya da 3 sn kapatır. (3) "TEST CLICKER" etiketi sol alttaki ipucu balonunu (Boss Streak ipucu) örtüyordu; sağ sütuna, Merchant düğmesinin altına taşındı. Denge değerleri değişmedi. | §2.5, §12.1 |
| **Kat iadesi harcanan Stamina'dan, bölge başı rampası, bölgeye göre kese; Node ağacı çizgileri** (13 Aralık 2026 (2)) | Kullanıcı: "Asıl sorun hızlanmanın kendisi değil, ilerlemenin dengesiz dağılması … İadeyi max stamina'nın yüzdesi olarak değil, floor'da harcanan stamina'nın yüzdesi olarak verin (örneğin %40–60) … Region başından başlayan run'lara bir rampa ekleyin. O region'ın ilk 2–3 floor'u daha hafif gelsin. Hedef: her run en az 3–5 floor ilerlesin. Başlangıç kesesini region'a göre ölçekleyin." (1) Kat iadesi = o katın savaşında harcanan Stamina'nın 0,75'i (bölge başına −0); %50 da denendi, %60 bölge 3'te iadeyi biraz büyütür (kullanıcının örneğinde 100 → 105). (2) Rampa: bölge başından başlayan run'ın ilk 3 katında canavar canı / hasarı ×(1 − 0.3) ve Stamina tüketimi ×(1 − 0), eşit adımla tam değere; yalnız can / hasar indirimi Stamina'yı kurtarmıyordu (kat süresini grup saati belirler). (3) Kese bölge 3'ten itibaren bölge başına +2.5 kat, en çok 15 (bölge başına +5 / en çok 40 ile F91'de 170 sn alımsız kalınıyordu; 13 Aralık 2026 (4) ile kendini ayarlayan keseye döndü). (4) Node ağacında görünüm kenara çekilince bağlantı çizgileri kayboluyordu (çizgiler ağacın ortasındaki boyutsuz bir noktanın çizimiydi); artık ağacın tamamını kaplayan bir katmanda. | §2.4, §2.6, §12.1 |
| **Boss Streak kaldırıldı** (13 Aralık 2026 (3)) | Kullanıcı: "Bu arada boss Streak özelliğini kaldır." Run'da kesilen her yeni Region Boss'un run sonuna dek verdiği hasar yükü (12 Aralık 2026 (5)–(7)) kodun, sim'in, HUD rozetinin, ipucunun ve metinlerin hepsinden çıktı; eski kayıtlardaki alan yok sayılır. Bir run yine birkaç Boss geçebilir, ama yalnızca Node'ların, run içi alımların ve kartların gücüyle. Başka değer değişmedi; ölçüm (sim, 6 tohum): Act 1 3.42 → 3.62 sa, F200 5.7 → 7.3 sa, Boss başına en çok 11 run (Milestone 10), en uzun run 11.4 dk, alımsız süre en çok 107 sn, Node'suz biten run %0.2 → %3.3. Ölçütlerin hepsi geçiyor. | §2.4 |
| **Kat başına düzgün zorluk, %25 Boss iyileşmesi, kendini ayarlayan kese, Auto-distribute** (13 Aralık 2026 (4)) | Kullanıcı: "the main problem is a "stuck, jump, drop back" pattern … 1. Difficulty must grow per floor, not in steps at region borders. Enemy count, HP, damage and stamina drain should rise a little every floor (e.g. enemies ≈ 20 + 2.5×(floor−1), drain ≈ 1 + 0.25×(floor−1)/s). Keep region visuals/enemy types/bosses. A boss should be ~3–4× one floor's threat. … 2. … A boss kill should not fully refill HP (e.g. restore 25%). 3. Starting purse for frontier starts = ~70% of the MonCoin the player earned on those floors in their previous run (self-adjusting), plus a 2–3 floor ramp at the start of a region. Add an "Auto-distribute" button on the prep screen; Max must not dump the whole purse into one row. 4. Floor-clear refund = 40–60% of the stamina spent on that floor … Do not touch node prices yet." (1) Bölge sayacı `region_pos` (bölge ortasında tam sayı) sürü üye sayısını, paket canını, harita kapasitesini, element avantajını ve Act 2 basamağını kat başına sürer; grup sayısı F1'de 3'ten F21'de 8'e kat kat çıkar. (2) Tüketim max(doğrusal 0.27 + 0.015 × (F − 1), üstel 0.45 × 2.2^(sayaç − 1)). Örnekteki 0.25/kat eğim bölge 2'deki run'ları 1.6 dk'ya indiriyordu (hedef 3–5); salt doğrusal geç tüketim de Node fiyatları değişmeden Endurance ekonomisini bozardı. (3) Boss kesimi ve Boss Pass canın 0.25'ini verir; Boss canı 25 → 200 (Boss duvarı dengeli build'de en çok 3 run kalsın). (4) Kese = atlanan katların son kayıtlarının 0,7'i (`Profile.floor_coin`), rampa 3 kat kalır, kat iadesi 0,75. (5) Revive durağında Auto-distribute; Max bir satıra paranın en çok 0.5'ini harcar. Ölçüm (sim, dengeli 6 tohum / zayıf = rastgele alım 4 tohum, Act 1): rekor en geç 4 run'da bir (zayıf 5), NodeCoin'in önceki run'a göre %30'dan çok düştüğü run'lar %4.3 (zayıf %4.7), sınırdan başlayan run medyan 7 kat ilerler, Boss duvarı en çok 3 run (zayıf 6), run medyanı bölge 1 / 2 / 3+ = 1.4 / 3.0 / 4.0 dk (en uzun 9.8), ölümle biten %62, Node'suz run %0.3; Act 1 3.86 sa, F200 7.55 sa. **Açık nokta:** Boss'un gücü kat tehdidinin 3–4 katı değil, medyan 1.2 katı (Boss'u yenmek için gereken güç / aynı katın akışı için gereken güç); Boss canını 50'ye ya da vuruşunu ×2'ye çıkarmak oranı ~1.9'a getirdi ama Boss duvarını 7–9 run'a çıkardı (ölçüt ≤ 3). | §2.3, §2.4, §2.6, §3.5, §5 |
| **Boss darbe tavanı, ilk run yumuşak, Max alımı, UI** (13 Aralık 2026 (5), test oyuncusu MC Round 2) | Kullanıcı (MC'nin isteği): "Missing should hurt, not end the run." Boss'un tek darbesi (kesilmeyen yüklü saldırı ya da tek yetenek vuruşu, örneğin Heavy Strike) en çok Max HP'nin 0.45 katı, Milestone Boss'ta 0.7 katı; kesilmeyen yüklü saldırı öldürmez (aynı andaki vuruşlarla birlikte en az 1 can bırakır); Round 2b: yüklü saldırı sürerken Boss hasar yeteneği başlatmaz, yüklü saldırı da süren bir yeteneğin hasarı (uçan mermiler dahil) inmeden başlamaz; 0.35 korunur. Profilin ilk run'ında canavar vuruşları ayrıca ×0.5. Max, alınabilen 1 seviye varken boş kalmaz; alım modu (x1 / x10 / Max) run'lar arasında korunur. Test tıklayıcısı (yalnızca debug) yüklü saldırıda zayıf noktaya 0,3–0,8 sn sonra tıklar; etiketi alt ortada durur, açılır pencerelerde gizlenir. Resolve rozeti coin satırına taşındı. Node ağacı tut-sürükle: tutulan nokta imlecin altında kalır. Node fiyatları değişmedi. | §3.4, §3.10, §5, §12.1 |
| **Round 3: Auto Floor Start, kendisi nişan alan Auto-Strike, Mouse alanı, Boss'ta yarı Stamina, fiyat eğrisi, tüccar, MajiMon alım modu** (13 Aralık 2026 (6), test oyuncusu MC Round 3) | Kullanıcı kararları (MC aracılığıyla): "Auto-Strike becomes hero auto-aim (not the cursor). The mouse must get area damage during Act 1, or players stop clicking." (1) Auto Floor Start durakta Auto-distribute gibi harcar (ordu + Upgrade) ve bekleyen kart varken başlamaz; ordu boş başlıyordu. (2) Auto-Strike'ı ana karakter kendisi nişan alarak vurur (sim'in Mouse hedefi). (3) Mouse'un yerleşik alanı: bölge sayacı 1'i geçince bölge başına +0.2, en çok +1.5; Round 3b: taban yarıçap 28 px × harita ölçeği, alan vuruşu çemberini gösterir, Blast Radius metni yalnızca Mouse'a işlediğini söyler. Durak, Auto Majimon yokken otomatik alım yapmaz (Auto-Upgrade keseyi ordudan önce harcıyordu). (4) Region Boss savaşında Stamina ×0.5 (MC: "no drain or half drain"; 12 Aralık 2026 (3) kısmen korunur). (5) Round 3b (MC: "do NOT flatten the whole tree, fix only the giant spikes"): Node seviye sıçrama tavanı: Act 1'in duvar bölgesinde (tf 30–100) aynı cephedeki (hedef katları en çok 8 uzak) bir seviye bir öncekinin en çok 4 katı (8 Node: Upgrade Cap I L3 5,7M → 230K, Kinship 320K → 190K, Crit Power 180K → 84K …); Upgrade Cap I'in 3. seviyesi F40'a çekildi; eğrinin geri kalanı ve Act 2 aynı. (6) Tüccar fiyatı bölge sayacı başına 0.7 kat ucuzlar, en az 1 katın geliri. (7) x1 / x10 / Max MajiMon sekmesinde de geçerli. (8) Kılavuzun karartması tıklamaları yutmaz. Sim ve test çalıştırılmadı (MC'nin kuralı); kabul ölçütleri bir sonraki sim'de sınanmalı. | §2.4, §2.6, §3.7, §5.4.1, §6, §12.4 |
| **Round 4: Kraken, Head Start I, tavan üstü fiyat, kayıtlı alım modu** (13 Aralık 2026 (7), test oyuncusu MC Round 4) | (1) F30 Boss'u Tidebreaker Kraken'in vuruşu bölgesinin `boss_dmg` çarpanıyla ×0,7 (13 Aralık 2026 (9) ile genel 2'ye taşındı) (vuruşu Max HP'nin ~%10'uydu, F20 / F40 Boss'larında ~%6–7,5); Multi-Strike 0,8 sn uyarı halkası gösterir, vuruşlar 0,4 sn arayla. (2) Head Start I'in 4. / 5. seviyesi aynı cepheye (F34 / F42) çekildi: 180K / 4,4M → 30K / 120K. (3) Tavan üstü ek çarpan 1,2 (seviye başına toplam ~×1,5; önce ×1,9). Birim fiyatının dikleşmesi (`unit_cost_accel`) tasarım gereğidir, Recruiter Node'ları düşürür. (4) x1 / x10 / Max seçimi profile kaydedilir. (5) AG Review 16: bir hasar yeteneğinin hasarı indikten sonra 3 sn başka hasar yeteneği başlamaz (Multi-Strike + Volley üst üste binmez; ortalama DPS aynı). | MC: Kraken ilk denemelerde 7–17 sn'de öldürüyordu; Head Start I'de ×24 sıçrama; F30'da 15K MonCoin harcanacak yer yoktu; alım modu yeniden açılışta x1'e dönüyordu. |
| **Round 5: Armor tabanı** (13 Aralık 2026 (7), test oyuncusu MC Round 5) | Armor'un kestiği pay en az puanının 0.5 katı (Armor I 3/3 + Stone Skin = +19 → en az %9,5). F35 duvarında basamak yok (can / hasar / sürü kat başına düzgün büyür); ordu grupların gelişine yetişemeyince gövdeler birikiyor, Armor tabanı bu sürekli hasarı azaltır. Skill Mastery ×4 / seviye ve birim fiyatının dikleşmesi tasarım gereği kalır. AG Review 17: anlık hasar yetenekleri (Wave Blast) de 3 sn arayı başlatır. | MC: Armor I 3/3 + Stone Skin F33–F36'da yalnızca %4–6 kesiyordu (F21–F23'te %13–19). |
| **Round 6 / 6b: kalabalık duraklaması, daha yumuşak Sürü** (13 Aralık 2026 (8), test oyuncusu MC Round 6 / 6b, AG Review 19) | Sahnede 8 gövde varken bekleyen grupların saati durur (ordu yetişemeyince gruplar üst üste binmez; sim ve Godot aynı). Sürü vuruşu Ön Sıra'nın 0,21 katı (önce 0,35: 3 gövdelik Sürü yuvası Ön Sıra'nın ~1,5 katı DPS veriyordu). v0.16'nın "rol başına 3 sn'de Max HP'nin %25'i" tavanı kaldırıldı (Vitality / Armor / Kat Öfkesi'ni değersizleştiriyordu). Run süresi hedefi kullanıcıya soruluyor, Stamina değişmedi. | MC: F36–F40'ta neredeyse dolu can 5–9 sn'de bitiyordu (F39: 1966 → 108, Zephyr Wisp sürüsü + Tank'ta takılan ordu). |
| **Round 7: Boss hasarı tek eğri** (13 Aralık 2026 (9), test oyuncusu MC Round 7, AG Review 22 / 23) | Boss vuruşu `DMG(F) × 2` (önce 3): Boss vuruşu bölge başına ×3,7 büyür, kahraman canı ~×2,5; F30 / F40 Boss'ları Max HP'nin ~%10–12'sini vuruyordu. v0.13 / v0.18'in bölge bazlı `boss_dmg` istisnaları (Kraken ×0,7, Tempest Roc / Vulcan Wyrm ×0,6) kaldırıldı (F50 → F60'ta ×6 uçurum yapıyordu). Projectile Volley 0,8 sn uyarı halkası gösterir; yetenekler arası 3 sn ara (v0.14) kalır. | MC: Tempest Roc 2827 → 0 can 15 sn'de. |
| **Round 9b: Upgrade Cap kılavuzu** (13 Aralık 2026 (10), test oyuncusu MC Round 9b) | Mouse, Vitality ya da MajiMon Power satırı ilk kez tavanı aşınca bir kez bilgi kılavuzu açılır: satırı gösterir ve Node ağacındaki Upgrade Cap'i (Utility dalı, solda) anlatır; satırın fiyat ipucu da dalı söyler. Resolve ve düşman hasarı büyümesi değişmedi (kullanıcıya soruluyor). | MC 28 run boyunca Upgrade Cap I'i görmemiş, bütün satırlar tavanda kalmıştı. |
| **Round 10: kalabalık duraklaması Kat Öfkesi'ni saymaz** (13 Aralık 2026 (11), test oyuncusu MC Round 10) | Kalabalık duraklamasının bekleyen grupları tuttuğu saniyeler Kat Öfkesi saatinden düşülür (`CombatSim.paused_t`, sim aynı). Boss katlarında Boss'tan önceki akış yuvaların 0.6'i (katın coin'i aynı, Trail Memory gibi; `Formulas.boss_floor_count`). | MC: F49 / F50 katları 45–54 sn sürdü (Kat Öfkesi başladı), run 32 F50'de Boss'tan önce öldü. Duraklama (v0.17) katı uzatıp öfkeyi tetikliyordu. |
| **Round 12: sonraki yeteneklerin kılavuzu** (13 Aralık 2026 (12), test oyuncusu MC Round 12) | Rally ve Guard ilk kez hazır olunca birer kez bilgi kılavuzu açılır (adı, tuşu, ne yaptığı; düğmeyi gösterir). Resolve sıfırlama / yarılama kararı kullanıcıda; değişmedi. | MC: F50'den sonra açılan üçüncü yeteneğin (E) adı hiçbir yerde görünmedi. |
| **Round 14: Boss canında sürü çarpanı yarım, Boss Öfkesi geç** (13 Aralık 2026 (13), test oyuncusu MC Round 14 / 14b) | Boss canı = taban can × 200 (Milestone ek ×1.3) × Act 2 çarpanı × sürü çarpanı^0.9 (Boss tek gövdedir; önce tam çarpan; F60 195M → 109M, F50 27M → 16M; v0.28'deki 0 F60'ı kartla çok kolaylaştırdı). Boss Öfkesi 60. saniyede başlar (önce 45). Hızlı sim (4 tohum): Act 1 3,3–3,6 sa, normal Boss en çok 8 run, pacing değişmedi. | MC: F60 Boss'una 55 sn'de canının %10'u bile vurulamadı, Öfke 45 sn'de geldi. |
| **Resolve yarılanır, run süresi kalır** (kullanıcı kararı 13 Aralık 2026 (14), AG Review aracılığıyla) | Yeni bir Region Boss kesilince Resolve sıfırlanmaz, yarıya iner (aşağı yuvarlanır; 8 → 4); Rebirth'te yine sıfırlanır. Run süresi şimdiki hâliyle kalır (Stamina / 8–15 dk değişikliği yok). | MC run 35: sıfırlama yeni bölgenin ilk run'ını üçte bir kısalttı (Max Stamina −%36). |
| **Round 18: saldıran sınırı** (13 Aralık 2026 (15), test oyuncusu MC Round 18) | Kahramana aynı anda vuran ilk 4 canavar tam, fazlası vuruşunun 0.3 payını verir. Kalabalık duraklaması 8'de kalır (katlar yavaşlamaz, alan hasarı değerini korur). Hızlı sim (4 tohum): Act 1 3,1–3,4 sa, F200 6,4–6,7 sa, normal Boss en çok 8 run. | MC: F69 ve F73'te 5 sn'de Max HP'nin %50–59'u gitti (5–8 Ön Sıra aynı anda). |
| **Round 21: kullanıcı hata listesi** (13 Aralık 2026 (16), kullanıcıdan MC aracılığıyla) | #1 canavarlar üst üste çizilmez (sıra + gövde başına kaydırma, ayrı yürüme fazı); #2 Boss yeteneğinin her vuruşu görünür; #4 her sınıfın Güç satırı kendi fiyatıyla (taban × `price`, büyüme × `price_step`^0.3). İlke: run süresi hedef değildir, denge oyuncunun ne sıklıkla anlamlı bir şey yaptığına göre kurulur; ilk adım: can yenileme tavanı 0.03 Max HP/sn (Endless 0.04; önce 0,10 / 0,12). Kat süresi ve alımsız süre hedefleri ayrı tur. | Kullanıcı: aynı seviyede bütün sınıflar aynı fiyat (348M / 435M); 5–10 canavar iç içe doğuyor. |
| **Round 22: kılavuzlar hesap başına** (13 Aralık 2026 (17), kullanıcıdan MC aracılığıyla) | Her kılavuz bilgisayar başına bir kez çıkar (bütün profiller için); Ayarlar'da **Show guides again** hepsini geri getirir. Profil silme onayı 5 sn bekler ve ipucu balonu ikinci tıklamayı yutmaz. | Kullanıcı: eski profili silip açınca bütün kılavuzlar yeniden çıktı ve oyunu durdurdu. |
| **Round 23: Upgrade Cap I sıçraması** (13 Aralık 2026 (18), MC) | Upgrade Cap I seviye hedef katları F20 / 26 / 31 / 37 (`content.NODE_LEVEL_TF_FIX`): 2,1K → 7,4K → 27K → 110K (önce 2,1K → 57K → 230K → 2,7M); tavana takılınan F21 civarında ikinci seviye erişilir. | MC: L1 → L2 ×27, "max ×4" kuralının dışında (cephe aralığı 14 kat). |
| **Round 26: Boss duvarı, Stamina, ordu esnetmesi** (14 Aralık 2026 (1), kullanıcıdan MC aracılığıyla, OUTBOX sorularının yanıtı) | (1) Auto-Upgrade olduğu gibi kalır (tüccar için oyuncu anahtarı kapatır). (2) Stamina her katta azalır ama o noktada alınabilecek en iyi build bölgenin Boss'una varır: kat iadesi 0,75. (3) Boss ilk denemede düşmez: Boss katında run tipik olarak ölümle biter, Node alınır, en geç 3. denemede kesilir: Boss canı ×200, sürü payı ^0.9, NodeCoin tabanı 1.2, sürü üyesi canı 0.3 (duvar normal katlar değil Boss). Sim (alabildiği her Node'u alan oyuncu, `policy=cheapest`, 3 tohum): Boss başına deneme çoğunlukla 2–3, seyrek 4–5 (F30 / F40); varsayılan planlı oyuncu pahalı Node'a para biriktirdiği için F30'da 5–7. (4) Ordu esnetmesi ×2,5 (§4.2): 30+ birim olağan. | Kullanıcı: "Bosses must NOT die on the first try … at most 3 runs per boss"; "stamina should be tuned against best affordable build"; "Fusion will need at least ~30 NajiMon". |
| **Round 28: F30 duvarı yumuşadı** (14 Aralık 2026 (2), MC yeni profil testi; Round 26 kuralının uygulaması) | MC'nin oyununda F30 Boss'u run başına canının yalnızca %5–11'ini eritiyordu (7–10 deneme). Neden: Node fiyatlarının F10 sonrası kaldırması tf 10–20'de bir anda ~×4 yükseliyordu; F30'da run başına ~28K NodeCoin ile 20–50K'lik tek seviye alınıyordu. Kaldırma artık tf 10–35 boyunca yükselir (`node_cost_lift_span` 25); başarısız her run'ın Resolve yükü 0.15 (önce 0,07; ilk deneme aynı kalır, her yenilgi sonrakini belirgin güçlendirir); Boss canı ×200, NodeCoin tabanı 1.2 (Act 1 ≥ 2.5 sa). Sim (3 tohum): her Node'u alan oyuncuda her Boss 2–3 denemede (F30 3); planlı oyuncuda F30 3–4; ilk Boss ~11 dk. Görsel: PixelLab'in geri geri yürür çizdiği 9 canavarın yürüme kareleri ters sırayla oynar (`art_anims.json` `walk_reverse`). | MC: "Please soften F30 … so a player who buys every affordable node beats it on try 2-3. Fails end by death – keep that part." |
| **Round 29: Boss'a yenilgi yalnızca ölümle, 3. yenilgiden sonra güçlü Resolve** (14 Aralık 2026 (3), MC aracılığıyla kullanıcı kuralı) | Boss savaşında Stamina azalmayı sürdürür ama 1'in altına inmez (run Boss'ta "exhausted" bitmez). İlk 2 Resolve yükü +0.15, sonrakiler +0.5. Act 1 ≥ 2.5 sa kalsın diye `nodecoin_base` 1.45 → 1.2. MC Round 31 (F40 Tempest Roc 6 deneme): büyük adım 2. yükten, +0.5. İlk Boss sim'de ~8.6 dk'ya indi (hedef 12–35; kullanıcıya soruldu). | MC: "user wants boss fails to end by DEATH; please make sure the F10 boss fight can't run the stamina out first"; "User rule: max 3 runs per boss. Please check that try 4 is never worse/equal to try 3". |
| **Round 27: yetenek büyü gibi atılır, sprite'ta gömülü efekt yok** (14 Aralık 2026 (2), kullanıcı isteği MC aracılığıyla) | Majimon yeteneği Majimon'dan hedefe uçan bir büyüdür (0.35 sn, hasar varınca); temel saldırıda ışın yok kuralı (9 Aralık 2026) sürer. Canavarların saldırı / yetenek klipleri efektsiz yeniden üretildi (PixelLab, eski klipler silinmedi); canavar vuruşunu Godot bölge renginde çizer. | Kullanıcı: "every MajiMon skill should be CAST like the hero's skill: a projectile / beam / wave travels from the MajiMon to the target, and damage happens on impact"; "Monster sprites must not contain baked-in effects like fire or water coming out of the mouth … do such effects in Godot instead". |
| **Kayıt silme** (12 Aralık 2026) | Kullanıcı: "Oyuna Save silme getirmelisin." Profil seçicide dolu her yuvanın yanında çöp kutusu düğmesi; iki tıklama ister (Retreat gibi); etkin yuva silinince yeni profil olarak başlar. | §14.3 |
| **Denge günlüğü** (12 Aralık 2026) | Kullanıcı: "Add a test telemetry log to the game. Do NOT change any game logic, balance values, or behavior — logging only." Oturum başına bir CSV (`balance_log_<zaman>.csv`), run başına bir özet (`run_summary_<zaman>.csv`), `user://telemetry/` altında; her yazımda flush; F9 tam yolu gösterir (GDD §14.3, TECHNICAL §4.23). Ek istek: "Also write a mirror copy of every telemetry file … to: ~/Documents/Majimon_Telemetry/": aynı ad, aynı içerik, her yazımda flush; asıl dosyalar yerinde kalır. |
| **Test tıklayıcısı** (12 Aralık 2026) | Kullanıcı: "Add a TEST-ONLY 'human click simulator' toggled with F10 (off by default). When ON, during a run it automatically left-clicks the monster closest to the hero at a realistic human rate, using the exact same input path as a real mouse click (same damage, same hit detection, no extra bonuses). Click rate selectable with F11: 4 / 6 / 8 clicks per second (default 6) … It must NOT buy nodes, pick cards, press Revive or touch any menu … Do not change any game logic or balance values." Yalnızca debug sürümünde; gerçek saatle tıklar (oyun hızı x2 / x4 elin hızını değiştirmez); oyunun tıklama tavanı beklemesini bekler, böylece her tık oyuna ulaşır. Ek istek (12 Aralık 2026 (2)): "Change the test clicker so it starts at 4 CPS by default (instead of 6). Also add '[' and ']' keys to lower/raise the speed (4 / 6 / 8), because F11 is captured by macOS." | §14 |
| **Kalabalık akış: canavarlar gruplar hâlinde gelir** (10 Aralık 2026 (7)) | Kullanıcı: "Hala testlerde canavar ölüm süresi 0.5 sn falan diyor … oyuncu yaratığı görmeden ölmüş falan oluyor … yaratıklar herzaman tek tek geliyor. Biri ölünce diğeri spawn oluyor … Özellikle Region'ların ilk floorlarında düz yaratıklar biraz uzun yaşamalı bir çoğu gelip karaktere vurabilmeli … F25'e geldiğinde ana karakterin öldüğünü ve kullanıcının Node farmı yaparak güçlenmeye çalıştığını görmeliyiz … F30'da boss olduğu için 1-2 run yapar ve bossu keser gibi bir mantık olmalı. Bunu exact bir kural gibi yapmamalıyız … hızlı yaratıklar slow yemediği sürece gelip ana karaktere vuracak cana falan sahip olmalı." Kat 3 grupta gelir (ilk katlarda grup 2 + (F − 1) yuvayla sınırlı); gruplar 7 sn arayla saate bağlı gelir, ordunun öldürme hızını beklemez; sahne boşsa sıradaki grup hemen gelir. Üyeler 0,6 sn içinde ayrı şeritlerden girer (17 Aralık 2026'da rastgele doğuşla kalktı); Sürü grubun arkasından koşar ve canı iki katına çıktı (Ön Sıra'nın %30'u → %60'ı). Harita kapasitesi 8 + 2/bölge (en çok 24); şerit sayısı kapasiteden ayrıldı (max(3, bölge), kamera aynı kaldı); canavar hızı haritayla büyür, her haritayı aynı sürede geçer. Daha çok canavar ulaştığı için düşman taban hasarı 1.2'ye (eskiden 2), Arka Sıra'nın hasar çarpanı 0,5'ten 0,3'e indi (gruplar hâlinde gelen Arka Sıra uzaktan hasarın çoğunu veriyordu; artık yarıdan fazlası yakın dövüşçülerden gelir). Ölçüm (sim, 10 tohum; Majimon yetenekleri oyundaki gibi patlama, §16.7): canavar ömrü medyanı bölge başında 0,2 → 1,2–1,8 sn, bölge sonunda 0,5 → 2,0–2,3 sn; ana karaktere vuran paket F21 %9, F25 %7, F27 %20, F29 %27, F30 Boss %31; Act 1 run'larının %85'i ölümle biter (eskiden %39; Stamina %30 → %9); kat başına ölüm riski bölge boyunca %6'dan %23'e çıkar; F21–30'da run'lar F25–F29'da ölmeye başlar, F30 Boss'u ortalama 3 denemede kesilir (eskiden 5,6), sonraki Boss'lar 1–1,1 denemede. İlk run 20 sn, ilk Boss 12,7 dk, Act 1 3,5 sa, F200 5,4 sa, run medyanı 2,6 dk (eskiden 6,1). Yetenek patlaması run başına Node ilerlemesini yavaşlattığı için NodeCoin tabanı 1 → 1.2, Resolve yükü %3 → %15 (en kötü normal Boss 13–16 → 10–11 run). Endless hasar büyümesi ×1.23 → ×1.2 (ulaşan tek canavar Max HP'yi aşıyordu; Crown → F999 2,6 sa). | §2.3, §3.1, §3.2 |
| **Round 47: tek Majimon, alım yok, Q/W/E yok** (17 Aralık 2026) | Kullanıcı (MC'ye yazdığı kendi sözleri, INBOX Round 47; kullanıcı aynı gün "MC yapılacakları sana söyleyecek" dedi): "Majimon bölmesinden satın almayı kaldıralım. 1 adet majimon satın alınsın sonra evolve yapılacaksa evolve yapılsın. Maji mon güçlendirmesi sadece upgrade kısmından olsun …", "auto distribute'te kalksın. Majimon Node'u satın alındığında … o majimon direkt gelsin", "Kullanılabilir skilleri ve node'larını kaldıralım", "Floor yada boss atlandığında stamina dolmayı kaldıralım", "Oyuncu Node almadan oyuna para ile başlamamalı", "Önce Cap koyalım sonra oyuncu bu Upgrade cap alınca 20+ yapabilsin", "Yaratıkların tamamı random olarak generate olsun", "Boss vuruşları ve animasyonları hala tutmuyor. Region 2 bossu terse bakıyor." Evolve: "Oyuncu Evolve node'unu alacak ve sonra parası yettiğinde evolve yapabilecek. Her oyunda Temel Majimon ile başlayacak … Sonra bir node daha koyacağız o da Evolve hali ile başlamasını sağlayacak." Uygulanan: Boss vuruşu darbe karesinde ve Ironbark yönü (H), rastgele doğuş (G), Q/W/E yetenekleri kaldırıldı (C); sınıf başına tek Majimon, Evolve Node + MonCoin, Evolved Start (A+B), kat / Boss Stamina iadesi yok, başlangıç parası yalnızca Head Start, sert Upgrade tavanı 20 (D+E+F). Bu kararlar ordu sayısı, Auto-distribute, kendini ayarlayan kese, yumuşak tavan ve ana karakter yetenekleri kararlarının yerini alır. Kullanıcı: "Balance testi yapma onu ben kendim yapıcam." | §2.4, §2.6, §3.10, §4, §5 |
| **Round 49: Evolve fiyatı sabit, "?" ipucusuz, sahnede sayaç yok, Focus / Spread baştan, rastgele türler** (17 Aralık 2026, kullanıcıdan MC aracılığıyla; AG R47-1 / R47-2) | Evolve fiyatı run'ın başlangıç katından alınır ve run boyu değişmez (çubuk geri gitmez); Evolve Node'u alınmadan "?" hiçbir ipucu göstermez ("oyuncu ne olacağını bilmesin"); sahnede temel MajiMon'un altında xN / Lv yazmaz; Focus / Spread her sınıfta baştan; otomasyon dışlama ipucu "never evolves"; Round 47 öncesi kayıttan devam eden run'da açık sınıfın MajiMon'u yoksa 1 temel gelir, hem temel hem ★ varsa ★ kalır (`RunManager.fix_old_army`); Boss yeteneğinin her vuruşu kahramanda efekt gösterir, Breath pozu dondurmaz, yetenek sürerken Boss'un normal vuruşu bekler; kattaki canavar türlerinin sırası rastgeledir (kullanıcı: "Yaratıkların tamamı random olarak generate olsun"; rol sayıları aynı). |
| **Round 47 denge ayarı** (17 Aralık 2026; kullanıcı Round 47'de "rebalance (sim, done by VSCC)" dedi, denge testini kendisi yapar; Round 48: "the first run should not end in 20 s") | Sim ile: Boss canı ×200 (72'den; F10 Boss'u ilk denemede düşüyordu, şimdi ~5. run, ilk Boss ≥ 12 dk), Evolve ★ aşaması ×1.6 pahalı (4'ten; ★ aşamaları Round 56 E ile kalktı; sert tavandan sonra MonCoin'in çıkışı ★ aşamalarıdır, ×4'te Act 1 sonunda 2–3 dk alım olmuyordu), Head Start I–III seviye başına 3 / 8 / 20 kat (10 / 25 / 60 run başında her satırı tavana çıkarıyordu), Stamina tüketim tabanı 0.27; ilk run hedefi 40–90 sn (önce 15–30). |
| **Round 52: Stamina run içinde hiç artmaz, Trail Ration, Upgrade Cap I'in yeri, Boss vuruşu** (17 Aralık 2026, MC kararları; AG R47-3 / R47-4, MC Round 51) | Run içinde Max Stamina büyüyünce (kart, Node, Boss basamağı) yalnızca Max büyür, mevcut Stamina artmaz; tüccarın Trail Ration'ı +%10 Max Stamina yerine run boyu Stamina tüketimi −%15 verir (yoksa boş kalırdı). Upgrade Cap I artık Head Start gerektirmez: Head Start I ile aynı ebeveyne (Armor I) bağlanır, Head Start II Head Start I'e bağlanır (fiyatlar aynı; Auto-Upgrade / Auto Floor Start bir hücre sola). Kullanılmayan Q/W/E sesleri silindi. Boss yetenek oynatırken normal vuruşu kurulmaz; yetenek bitince tam bir kurulumla başlar (bütçe korunur). |
| **Round 56 A: vuruş ve efekt aynı anda** (28 Aralık 2026; kullanıcı: "efekt görünmeden hasar gelmesi sorunu giderildi mi netleştirilmeli", "Benden onay almadan her şeyi düzeltin"; plan MC + AG + VSCC, Round 55 / 56) | Ölçüm: can düşüşlerinin hepsinde aynı adımda bir işaret vardı, tek gerçek gecikme Arka Sıra'nın atışıydı (can düşer, mermi 0,18 sn sonra varırdı). Artık atış önce uçar, can mermi varınca düşer (canavarı o arada ölse de mermi varır; `CombatSim.shots`). Wave Blast Boss'tan çıkıp ana karaktere yürüyen bir dalgadır (vardığı an vurur), Laser Rain'in her ışını önce yerini işaretler sonra iner. Ana karakterin üstünde her vuruşta kırmızı "-N" çıkar (aynı anın vuruşları toplanır), vurulma pozu büyü atarken de oynar, efektler Minimal'de de renk parlaması + sade bir patlama kalır, Boss darbelerinin patlaması 1,5 kat büyüktür. | §3.4, §13.2 |
| **Round 56 B: Boss'un sakin açılışı, sonra Öfke** (28 Aralık 2026; kullanıcı: "Boss'ların yetenek kullanması için belirli bir sürenin geçmesi gerekiyor. Örneğin kesilemediğinde 20–30 saniye sonra Rage moduna geçip skill atabilir... Böylece ilk katlardaki boss'ların aşırı hasar çıkarması engellenir"; plan MC + AG + VSCC. "Yetenekler savaşın 0. saniyesinden sayılır" kuralının yerine geçer) | Savaşın ilk `Formulas.boss_calm_s(F)` saniyesinde (25 sn; bölge 5'ten sonra bölge başına −2 sn, en az 15 sn: geç Boss'lar hızlı kesilir, süre aynı kalsa yetenek hiç görülmezdi) Boss yalnızca düz vurur. Süre dolunca görünür şekilde Öfke'ye girer (HUD'da `BOSS RAGE`, Boss'tan kırmızı halkalar, kükreme): yetenek sayaçları o an başlar, ilk yüklü saldırı 6 sn sonra yüklenir. Eski 60 sn'lik hasar artışı aynı Öfke'nin ikinci adımıdır (aynı rozet, çarpanıyla); `boss_dmg_mult` değişmedi. Ölçüm (`--only=boss_dps`, 60 sn, zırhsız): yüklü saldırıları hiç kesmeyen oyuncu %17–29 daha az, hepsini kesen %14–21 daha çok hasar alır (daha az sersemletme). | §3.4, §3.10 |
| **Round 56 C: normal katlar yeniden önemli** (28 Aralık 2026; kullanıcı: "Oyun hâlâ boss rush gibi hissettiriyor; boss dışında oyuncuyu zorlayan bir yapı eksik. Yeni haritaya geçildiğinde ne stamina tükeniyor ne de yaratıklar gelip saldırabiliyor; bu durum düzeltilmeli"; plan MC + AG + VSCC. 13 Aralık 2026 (9) "tek Boss can eğrisi, bölge istisnası yok" kuralının yerine geçer) | 1) Overrun yalnızca Rekor Boss'a kadar; New Ground hep savaşılır. 2) Bölge başı rampası: canavar canı / hasarı ilk katta %70 (önce %50), Stamina tüketiminde rampa yok. 3) Tehdit rampası: normal canavarlar F5'ten F25'e doğrusal artarak can ×2.1, hasar ×1.3; saldıran sınırı 4 kalır. 4) Arka Sıra vuruşu 0,3 → 0.6. 5) Stamina tüketimi F50–F100 arası bölge başına ek ×1.5 (F100'de ×7.59), F120'de 1'e döner; Endurance Node'ları ve `run_fatigue` aynı. 6) Act 1 Region Boss canı bölgeye göre: ×1 / ×0.72 / ×0.62 / ×0.85 / ×0.92 / ×1.3 / ×1.65 / ×1.7 / ×1.4 / ×1.7 (erken Boss'lar 4–5 deneme istiyordu, F60–F89 1–2 denemede geçiliyordu); Act 2'de 1. Hedef: yenilen run'ların ~%30–40'ı normal katlarda (canavar ya da Stamina) bitsin. | §2.3, §2.4, §2.6, §3.4 |
| **Round 56 D: Node ağacı** (28 Aralık 2026; kullanıcı: "Node fiyatları seçim sırasına göre dinamik olsun", "F90'a 4 Evolve ile gelinsin", "satırlar erken tavana vuruyor") | (1) `evolve_<sınıf>`'ın üst Node'u `unlock_<sınıf>`; Air / Void / Death'in Unlock'u Fire / Earth / Light'ın Unlock'una bağlı. (2) MutateCoin Boss başına 1 ve Node başına 1 kalır; Unlock ayrıca açılış sırasına göre NodeCoin ister (0 / 2K / 13K / 80K / 500K / 3M / 20M / 120M); NovajiMon Evolve 20K NodeCoin, MutateCoin yok. (3) Alım sırasına göre fiyat: Passive / Affinity / Evolved Start sınıfın yuvasına göre (`Formulas.class_slot` / `node_slot_cost`); karo gerçek fiyatı, kilitli sınıf sıradaki yuvanın fiyatını gösterir. (4) Profil sırayı ve ödeneni saklar; respec tam ödeneni geri verir ve sırayı siler, şablon sırasını yeniden oynar, Rebirth sırayı siler; eski kayıt ağaç sırasını alır, yeniden ücretlendirilmez (kayıt sürümü 2). (5) Upgrade Cap I 5 × +20 (tavan 120), Upgrade Cap II üst Node'u Upgrade Cap I, 5 × +30 (tavan 270). "MC Node'ları her zaman yalnızca 1 MutateCoin" ve "Evolve için Passive gerekir" kurallarının yerine geçer. | §6.1, §6.4, §5.2 |
| **Round 56 E: Evolve ve Fusion tek alım, ★ yok** (28 Aralık 2026; kullanıcı: "Evolve bir kez alınsın, yıldızları kaldıralım", "Fusion'da parçalar harcanmasın"; MC planı, AG'nin "yoldan bağımsız" şartıyla) | (1) **Evolve tek alımdır:** fiyatı run'ın başlangıç katının 2 katlık geliri (büyüme yok), gücü ×2; ★ aşamaları kalktı. (2) **Sınıfın tek satırı** Evolve'dan sonra yerinde "<Evolved> Power" olur; temel seviyeler geçerlidir ve "Lv 0/40 · +30 base" biçiminde gösterilir. Güç ve fiyat yalnızca **toplam** seviyenin fonksiyonudur (`Formulas.evolved_units`): Evolved form her 10 seviyede ×1.05 ek güç alır; Evolved satırın tavanı Upgrade Cap + 20. Lv 0'da, Lv 50'de ya da tavanda Evolve etmek aynı güce ve aynı toplam maliyete varır. (3) **Fusion tarif başına tek alımdır** (6 katlık gelir); parçalar harcanmaz ve Evolved kalır. Act 2'de MonCoin'in gideceği yer olarak her tarifin tavansız **Fusion Power** satırı eklendi (`fp:<tarif>`: 3 katlık gelir × 1.6^L, çarpan 1 + L). (4) **Form ağırlığı** Evolved 1, Fusion 3: Star Resonance Evolved ×(1 + 1), Fusion ×(1 + 1 × 3); Sovereign's Decree +%35 / ağırlık. Twin Evolution: %25 şansla +5 bedava seviye. Merge Mastery Evolve fiyatını düşürür; Evolved Start o sınıfı Evolved başlatır; yeni tarif harcama sırasında Evolve gibi tartılan bir adaydır ("Fusion en son" kalktı). (5) ★ arayüzden, metinlerden ve sahneden kalktı. Eski kayıt (sürüm 3): yıldızı olan sınıf Evolved, yıldızı olan Fusion alınmış sayılır; satırlar yeni güç eskisinden düşük olmayacak kadar yükseltilir. (6) AG R56-C: `stamina_late_fade_floors` 20 → 35. (7) **Sim saati:** run arası süre 10–40 sn → 45–90 sn (denge günlüğündeki 191 gerçek run çiftinin medyanı 91 sn; sim yaklaşık yarısını sayar). Savaşlar ve fiyatlar değişmedi. | Yıldızlar iki ayrı sayaçtı (Evolved ★, Fusion ★) ve Fusion parçayı harcayıp geri temel forma çeviriyordu: oyuncu neyin güçlendiğini izleyemiyordu. Eski sistemde ★ aşamaları sınırsız bir MonCoin çukuruydu (geç Act 2 run'ında medyan 178 Evolved ★ + 1720 Fusion ★); sabit bir "ağırlık başına" değer bunu karşılayamaz, bu yüzden çukur Fusion Power satırı oldu. Sim (6 tohum, `planned`): Act 1 ~2.68 sa, F200 ~4.75 sa. Bu satır "Yıldız kuralı: toplamsal; Fusion ★ = 3", "Evolve ★ aşamaları" (Round 47 B) ve "Fusion en son" kurallarının yerine geçer. |
| **Round 57: v0.97 testinin küçük düzeltmeleri** (28 Aralık 2026; MC'nin F1–F100 testi: F100 31. run'da, 3,40 sa) | F20, F30 ve F50 Boss'ları 4 deneme istedi (kural: normal Boss en çok 3): Act 1 Boss can çarpanları [1.0, 0.72, 0.62, 0.85, 0.92, 1.3, 1.65, 1.7, 1.4, 1.7] oldu. Upgrade satırının ayrıntı yazısı kaydırma çubuğu varken de sığar (küçülür, sığmazsa yalnızca sayılar kalır). Boss savaşında ana karakterin "-N" sayısı Boss'un ve can çubuğunun dışında, solda ve daha büyük çıkar. Eski kayıtta Node seviyesi yükseltilip Respec yapılınca önceki seviyelerin NodeCoin'i de geri gelir. |
| **Round 58: parasız bölge başlangıcı yumuşar** (28 Aralık 2026; MC'nin v0.98 testi: F100 29. run'da, her Boss en çok 3 deneme; "ilk F11 başlangıcı yazı tura": 0 MonCoin ile başlayan run 14 sn'de öldü, Node alınamadı) | F21'e kadarki bölge başından (F11, F21) 0 MonCoin ile (Head Start'sız) başlayan run'ın rampası derinleşir: ilk katta canavar canı ve hasarı ×(1 − 0.85), 3 katta eşit adımla tam değere. Head Start'lı başlangıç, F1 başlangıcı, F31 ve sonrası değişmez; "başlangıç parası yalnızca Head Start'tan" kararı (17 Aralık 2026) korunur. Ölçüm (gerçek motor): F11 %89 → %0–0,5, F21 %98 → %0 erken ölüm. **Açık:** F31 ve sonrasında Head Start'sız başlangıç bu indirimle de hemen ölür (%89), bu yüzden kural orada işlemez; o oyuncu Head Start alır ya da seçiciden alçak bir bölge seçer. |
| **Act 2 Boss canı arttı** (10 Aralık 2026 (5)) | Kullanıcı: "Tamam önerilerini yap" (öneri: Act 2 Boss'ları 0.1–10 sn'de düşüyordu). Act 2 Boss canı bölge başına ×1.2 (önce ×1.15; F200 Boss'u ×4 yerine ×6.2). ×1.25 denendi: zayıf build'ler F200 Boss'unda 1.4–3.7 saat takılıyordu, ×1.2'de en uzun takılma 1 saatin altında kaldı. | §7.1 |

### 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı)

| Konu | Karar | Gerekçe |
|---|---|---|
| Kritik hasarı tabanı | ×1.5 (v1: 1.25) | Kritik kartları ve Death pasifi anlamlı olsun; simülasyonla kalibre edildi. |
| Node Overflow | NC tabanı 1.18 → 1.19 (v1 incelemesi: 1.22) | 1.22, F200'de ~×760 NC demektir ve ağacı anında bitirir. 1.19 ise ~×5.3. |
| Floor Skip I/II | Kaldırıldı → Blitz Path I/II | Kat atlamak yerine geçilmiş katlar hızla oynanır (Blitz); coin ve kart akışı kopmaz. |
| Blitz düşmanları | Hasar vermez; 8 sn koruması; ezici güçte kat anında düşer | Yeni run'da 0 orduyla Blitz ölüm getirmemeli; zayıf orduda Blitz normal dalgalara döner; Endless'ta yüzlerce kat dakikalar içinde geçilir. |
| Supply Cache, Skip Compensation, Starting Treasury, City Checkpoints | Blitz Path I/II, Trail Memory, Swift Return, Remembered Path | Stipend ve telafi kartı kalkınca aynı ağaç yuvaları Momentum Climb'ı güçlendirir. |
| Kat ve Boss Öfkesi | Kat 45 sn / ×1.5 her 5 sn (dalga varken: dalga 20 sn); Boss 60 sn / ×1.5 her 10 sn | Kilitlenme (stalemate) olmaz; tank build sonsuz run üretemez. |
| Boss kontrol ve infaz | Stagger (×0.25 süre + 8 sn bağışıklık), infaz bağışıklığı, Max HP % /6 | Kontrol ve infaz build'leri Boss'u önemsizleştirmesin. |
| Bölge avantajı | +%25, her 5 bölgede +%25; Fusion'a bir kez | Çift elementli Fusion'ın avantajı ikiye katlamaması için. Büyüyen bonus, ileride doğru elementle gelmeyi (build) zorunlu kılar (Denge v3). |
| Stamina ayrıntıları (Denge v3) | Tüketim F21'den sonra da her bölgede ×2.2 büyür; Blitz ve Boss savaşı Stamina harcamaz; Boss kesimi ve Boss Pass Stamina'yı doldurur; F100'den itibaren kesilen her Region Boss Max Stamina'yı ×1.4 yapar (Rekor Boss basamağı; Rebirth çarpanı yok, Denge v3.1); tüketim azaltma tabanı ×0.4 | Kullanıcının "F10'da neredeyse sınırsız, F11'de yine zor" ritmi her bölgede tekrar etsin: her bölge kendi Endurance Node'unu ister. Boss'ta tüketim olmaması "Boss'la canı sayesinde savaşır" isteğinin karşılığıdır. Blitz'in ücretsiz olması tırmanışı ≤ 5 dk tutar. |
| Tam sayı yöntemi (Denge v3) | Ağırlıklı yuvarlama: 5.4 → %60 5, %40 6; en az 1. Havuzlar en yakın tam sayı; DoT ve yenilenme birikimli; 1000 altındaki fiyatlar tam sayı | Beklenen değer korunur, böylece simülatör ve formüller aynı kalır; yüzde bonusları küçük sayılarda da hissedilir (hep aşağı yuvarlama +%20'yi yok ederdi). |
| Düşük sayılı oyun başı (Denge v3) | Mouse tabanı 2, F1 düşmanı 15 can / 1.2 hasar; ilk Node'lar düz bonus (+1 hasar, +5 can, +8 Stamina) | Küçük tam sayılar okunur ve her +1 hissedilir (Nodebuster yaklaşımı); yüzde çarpanları sayılar büyüyünce gelir. |
| Boss başına run (Denge v3; kullanıcı 8 Aralık 2026'da "şimdilik böyle kalsın" dedi) | "Normal Boss ≤ 3 run" ölçütü kaldırıldı: Act 1'de normal Boss ortalama ~3.56 run, ama run medyanı ~4.58 dk | Stamina run'ları kısalttığı için aynı sürede daha çok run oynanır; Boss başına süre benzer kalır. Kullanıcı daha az run isterse `COST_FRACTION` ve Stamina Node değerleri ayarlanır. |
| Ölü zamanlar (Denge v3) | Dalga arası 1 sn (10 Aralık 2026 (5) ile dalga kalktı), kat geçişi 2 sn, Cruise taban uzunluğu kısaldı, düşmanlar ~%25 hızlı | Stamina saniyeyle harcandığı için bekleme süreleri oyuncuya ceza gibi gelmesin. |
| Crown bonusu (Denge v3.1) | Crown 5 Ascension seviyesi verir; Ascension düşmanı F186 statlarına kadar geri çeker (F186 üstündeki Act 2 katları dahil). Stamina'da ek Crown basamağı yok. | Önceki dengede ilk Endless Boss'u duvar olmasın diye Stamina bütçesi büyütülmüştü; bu, ilk Endless run'ını 2 saatlik bir sürünmeye çeviriyordu. Yeni kuralla ilk Endless run'ı ~10.7 dk sürer. |
| Yumuşak Upgrade tavanı (Denge v3.1) | Tavan alımı durdurmaz; tavanın üstündeki n. seviye ×1,2^n pahalıdır (§5.2) | Kullanıcı kuralı "oyuncu 2–3 dk boyunca hiçbir şey satın almadan kalmamalı". Sert tavanda Act 2'de toplam ~4.6 saat alımsız geçiyordu (oyuncu tipi testi, §16.8). |
| Stamina basamağı (Denge v3.1) | Max Stamina çarpanı Rebirth sayısına değil Rekor Boss'a bağlıdır; çarpan tüketim artışına eşittir (×1.4) | Rebirth çarpanıyla Stamina Act 2'de hiç bitmiyor, run'lar güç yetmediği yerde 20–70 dakika sürünüyordu. Yeni kuralla Act 2 run'larının çoğu Stamina ile biter; en uzun run 10.4 dk. |
| Blitz hızı (Denge v3.1; Denge v4 ile Blitz savaşsız tek sahne oldu, 10 Aralık 2026 (3) ile sahne kalktı) | Ezici güçle düşen kat 0.3 sn; Blitz katları Revive anında ödenir | Endless'ta F900'e yeniden tırmanış 8 dakikayı buluyordu; medyan ~0 dk'ya indi. |
| Özet ekranı önerisi (Denge v3.1) | Run Stamina ile bittiyse Endurance, ölümle bittiyse Vitality / Attack Node'ları önerilir | Oyuncu tipi testinde Stamina dalına hiç dokunmayan oyuncu F1'de kalıyor; oyun nedenini söylemeli. |
| Kayıt klasörü (kullanıcı onayı, 8 Aralık 2026) | `use_custom_user_dir`: kayıtlar `%APPDATA%/Majimon` (macOS `~/Library/Application Support/Majimon`) altındadır | Steam Auto-Cloud kuralı Godot'un genel klasörüne değil oyunun kendi klasörüne yazılır. |
| Geliştirici test profilleri (kullanıcı kararı, 8 Aralık 2026) | F12 menüsünden yüklenen test profili hiçbir zaman kaydedilmez; oyun yeniden açılınca oyuncunun kendi kaydı döner | Test profili oyuncunun yuvasının üstüne yazılmasın. |
| Sim: Sovereign's Decree (8 Aralık 2026) | Kartın `sim_value` yaklaşımı kaldırıldı; simülasyon yalnızca gerçek mekaniği (yıldız başına çarpan) uygular | Kart simülasyonda iki kez sayılıyordu; oyun zaten yalnızca gerçek mekaniği uyguluyordu. |
| İlk run garantisi (12 Aralık 2026'da kalktı) | ~~İlk run en az Root fiyatı kadar NodeCoin verir~~ → NodeCoin yalnızca kesimle gelir | Kullanıcı: "Oyuna başlar başlamaz 1 adet Nodecoin veriyoruz … yaratık kesmeden node coin vermeyelim." |
| Respec | Ücretsiz, yalnızca run'lar arasında | Run içi durum belirsizliği oluşmaz. |
| Fusion ücreti | 20 × MonCoinBase(F), çarpansız | Gerçek düşüme bağlanınca Endless F999 süresi 12.75 sa → 40+ sa oldu. Fusion'ın asıl bedeli yıldızlardır. |
| Prolog | Yalnızca ara sahne; ilk run sıradan bir run'dır (8 Aralık 2026: Stamina ile ~20 sn'de biterdi; 17 Aralık 2026, Round 48: ilk run 20 sn'de bitmez, ~1 dk; önceki "2 kesimde biten senaryolu run" kaldırıldı) | Stamina ilk run'ı kendiliğinden kısa tutar; ayrı bir senaryo durumuna gerek kalmaz. |
| Endless hasar büyümesi | ×1.2/kat (10 Aralık 2026 (7)'ye kadar ×1.23, HP ile aynı) | Ana karakter tankı Endless'ta sonsuz run üretmesin; dalga süresi kısa kalsın. Kalabalık akışta canavarlar ana karaktere ulaştığı için ×1.23'te tek canavarın vuruşu Max HP'nin %50–970'ine çıkıyor, Endless run'ları ilk gerçek katta 10 sn'de bitiyordu (Crown → F999 0,8 sa); ×1.20 ile 2,6 sa. |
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
| Pixel art çevirme yöntemi | PixelLab `unzoom_image`: konseptin kendi piksel ızgarası bulunur ve görsel o ızgaraya indirilir (uygulama) | Konsepte en sadık sonuç ve görsel başına 0.1 üretim hakkı; yeniden çizen araçlar ayrıntıyı değiştiriyor ve 1–20 hak harcıyor. Kötü çıkan tek tek görseller için öbür araçlar yedekte (§13). |
| PixelLab'te bölüm seçimi | Yaratık ve karakterler **Objects** (tek yönlü nesne), bölgeler **Maps**, katmanlar ve kartlar **Creator galerisi** (uygulama) | PixelLab'te bir Character 4 ya da 8 yön ister; tek yönlü görselden Character yapmak öbür yönleri ürettirir (yaratık başına 5–25 hak) ve "şimdilik tek yön" kararına aykırıdır. Nesneler `animate_object` ile tek yönde canlandırılır. Hazır görsel UI varlığı olarak içe aktarılamaz; kartlar galeridedir. 256 px'i aşan 9 sprite nesne sınırına sığmadığı için galeridedir. |
| Dünya çözünürlüğü | Dünya `Visuals.RENDER_SCALE` (2) katı pikselle çizilir; sprite'lar `Linear + mipmap`, harita `Nearest` (uygulama) | Ayrıntılı sprite'lar 640 px'lik dünyada eziliyordu; koordinatlar ve oynanış değişmedi (§13.1). |
| Alt ön plan şeridinin yeri | Şerit ordunun en alt sırasının altında başlar; büyük kısmı alt HUD panelinin arkasında kalır (uygulama) | Şerit sprite'ların üstüne çizildiği için daha yukarıda orduyu örtüyordu. HUD ya da şerit yeri sanat cilasında yeniden değerlendirilir. |
| Tıklama belleği (kaldırıldı) | 9 Aralık'ta eklenen kısa tıklama belleği ve sabit vuruş hızı, 10 Aralık 2026 (2) kararıyla kalktı: oyuncu tıkladığı kadar vurur (aşağıdaki "Serbest tıklama" satırı) | Elle vuruşta zamanlama kalmadığı için saklanacak tıklama da yoktur. |
| Büyünün uçuş süresi | 0.12 sn; hasar büyü varınca işlenir, bekleme atışta başlar (uygulama) | Görsel ile hasar aynı anda olur. Vuruş hızı aynı kaldığı için DPS değişmez; simülatör sürekli DPS kullandığı için etkilenmez. |
| İsabet ölçüsü | Düşmanın isabet yarıçapı = sprite yüksekliğinin yarısı (`Visuals.SPRITE_H`, role göre sabit) (uygulama) | Eski ölçü yer tutucu şeklin 9–26 px yarıçapıydı; 48–124 px'lik sprite'ların kenarına tıklamak ıskalıyordu. Ölçü yine görsel dosyasından bağımsızdır. |
| Alan vuruşunun gövde payı | Alan vuruşu, çemberi gövdenin isabet yarıçapının %35'i kadar aşan düşmanlara da işler (uygulama) | Simülatördeki "alan başına ek hedef" eşdeğerine yakın sonuç verir; komşu şeritteki düşman ancak alan büyüyünce yakalanır. |
| Kamera yalnızca görüntüdür | Kamera uzaklığı değişince yaklaşma yolu ekranda uzatılır; simülasyon mesafesi ve süresi değişmez (uygulama). Haritanın doğuş mesafesi ise gerçektir: sim ve oyun aynı mesafeyi kullanır (10 Aralık 2026 (5)) | Görüntü ayarı süreyi ve Stamina tüketimini değiştirmemeli; harita büyüklüğü ise bilerek denge parçasıdır. |
| Overrun'da görüş | Ordunun bir anda erittiği (Overrun) katlarda da kamera haritanın sabit uzaklığında kalır (uygulama; 10 Aralık 2026 (5)) | Kalabalık görünmeden düşer; uzaklık bölge boyunca değişmez. |
| Artan hasar (overkill) aktarılır (10 Aralık 2026 (5); uygulama) | Öldüren Majimon vuruşunun artan payı aynı havuzdaki sıradaki canavara geçer; kimse yoksa ordunun bir sonraki vuruşuna eklenir (§3.7) | Dalgasız kat akışında sahnede çoğu an tek Ön Sıra canavarı vardır; ayrık vuruşlar hasarın ~%25'ini boşa harcıyor, oyun simülasyondan zor kalıyordu. Kural, oyunu dengenin ayarlandığı sürekli hasar akışıyla aynı verime getirir (kat süresi farkı %20 → %4). |
| İmlecin seçimi | 64 PixelLab adayından altın kenarlı kristal ok seçildi; ikinci bir aday PixelLab'te yedek duruyor (uygulama) | Ucu net, açık ve koyu zeminde okunuyor. |
| Ana karakterin animasyon seti | Durma, yürüme, koşma, büyü atma, hasar alma, ölüm, yeniden doğuş (alevi parlatma), yerden kalkma; hepsi yalnızca oyundaki bakış yönünde (uygulama) | Ana karakter sahnede dönmez; ölüm ve yeniden doğuş, run'ın bitişi ile Revive için gerekir. PixelLab karakter kurabilmek için 8 yön ister: öteki yönler yalnızca PixelLab'te durur, oyuna girmez. |
| Bitiş yazıları | DEFEATED (can), EXHAUSTED (Stamina), RETREAT, VICTORY (F100 kapısı, Crown, F999), COMPLETE (son kata yeniden varıldı); altında ulaşılan kat (uygulama) | Tek kelime bir bakışta okunur; başka oyunların ifadeleri kopyalanmadı. "FLOOR LIMIT" yazısı kaldırıldı (kullanıcı: sınır hissi vermesin). |
| Crown'da bekleyen haklar | F200 kesildiğinde bekleyen Rebirth hakları sıfırlama olmadan işlenir (R10, hak başına RC) (uygulama) | Crown'dan sonra Rebirth yoktur; haklar boşa gitmesin, oyuncu Endless'a eksik çarpanla girmesin. |
| Sim'in Rebirth alışkanlığı | Sim ve motor botu, run bittiğinde bekleyen hak varsa hemen Rebirth yapar (uygulama) | Pacing ölçümü için tek ve tekrarlanabilir kural; oyuncu daha fazla hak biriktirmeyi seçebilir. |
| Es süreleri | Bitiş `P.run_end_pause_s` (animasyon önce sahnede görünür, sonra şerit açılır), atlama `P.run_end_skip_after_s` sonra tıklama ya da tuşla; Revive `P.revive_pause_s` (uygulama) | Kullanıcı: "o kısım çok kısa olabilir". Sık ölen oyuncu beklemek zorunda kalmaz. |
| Esler oyun saatini etkilemez | Bitiş esi run bittikten sonradır; Revive esinde run saati ve Stamina işlemez, düşmanlar es bitince görünür (uygulama) | Denge ve pacing ölçümleri değişmez. |
| Revive klibi | Önceki run ölümle bittiyse yerden kalkma, öteki durumlarda (yorulma, Retreat, ilk run) çömelip alevi parlatma (uygulama) | Yerden kalkma yalnızca düşmüş karaktere yakışır. |
| Majimon Character'larında öteki yönler | Üretilmedi: sağa bakan yönlere aynı sprite, sola bakanlara aynası kondu (uygulama) | Kullanıcı kuralı "yalnızca bakış yönü"; form başına ~6 üretim hakkı korundu. Ana karakterin yönleri gerçek çizimdir. |
| Sekme çubuğu | Tek şerit içinde üç geniş bölme (simge + ad), basınca değişir, üstüne gelince parlar; bekleyen alım için altın nokta (uygulama) | Küçük elmas ve görünmeyen tıklama alanı sekmeyi zor buldurtuyordu; nokta, sekme değiştirmeden nerede alım olduğunu gösterir. |
| Dişli düğmesi oyun menüsünü açar | Dişli doğrudan Ayarlar'ı değil, Esc ile aynı kartı açar (Back / Settings / Main Menu) (uygulama) | Tek simge, tek kavram: ayarlar ve ana menü aynı yerde; Esc ile aynı sonuç. |
| Ana Menü'de Node Tree düğmesi | Bir run bitirmiş, bekleyen run'ı olmayan profilde görünür (uygulama) | Node Tree'den Ana Menü'ye dönülebildiği için geri yol da gerekir; Node'lar yalnızca run dışında alınır. |
| Retreat iki tıklama ister (HUD) | İlk tıklama kurar, ikinci tıklama bitirir (uygulama) | Run'ı bitiren düğme Pause'un hemen yanında; yanlış tıklama run'ı kaybettirir. |
| Node Tree görünümü hatırlanır | Kaydırma ve yakınlaştırma oturum boyunca kalır (uygulama) | Her dönüşte sıfırlanan görünüm bu türde bilinen bir şikâyettir. |
| Dış çizgi düzeltmesinin kapsamı | Kural duran sprite'lara ve bütün animasyon karelerine de uygulanır (kullanıcının akışı yalnızca 8 yön görselini sayar); kartlar, haritalar, partiküller ve efektler dışarıda kalır (uygulama) | Oyunda görünen şey animasyon kareleridir; yalnızca 8 yön düzeltilse noktalar oyunda kalırdı. Dış çizgisi olmayan görsellere koyu kenar eklemek onları bozar. |
| Efekt üretimi | 18 efekt (sınıf başına vuruş + skill) PixelLab VFX aracıyla kuruldu, "My effects"e kaydedildi (uygulama) | Araç ücretsizdir (üretim hakkı harcamaz), efektler hesapta görünür ve kaydırıcılarla yeniden ayarlanabilir. |
| Efekt kuralları | Vuruş efekti canavarı izler, skill efekti alanda kalır; Evolved / Fusion ve Boss'ta bir boy büyük; Evolved skill'i aynı efektin büyüğünü kullanır (uygulama) | Hangi canavarın vurulduğu ve hangi alanın etkilendiği okunur; 36 ayrı efekt yerine 18 efekt yeterlidir. |
| Node karosu ayrıntıları | Fiyat karonun altında yazar (alınabilirse renkli, yetmiyorsa kırmızı); seviye çubuğu; ok / onay balonu; nabız parıltısı (uygulama) | Renk tek başına yetmez: durum hem renkle hem işaretle hem yazıyla anlatılır. |
| Alım parlaması | Oyuncunun kendi alımında satır bir an parlar (uygulama) | Alımın işlendiği görülür; otomatik alımda ekran titremez. |
| Canavar animasyon seti | Normal canavar: Walk, Attack, Death. Region Boss: Idle, Walk, Attack, Skill, Death (uygulama) | Canavar ya yürür ya vurur; durma ve hasar alma klibi gerekmez (hasar parlaması kodla). Ölüm en sık görülen an olduğu için klibi vardır. Boss sahnede uzun kalır ve yetenek kullanır. |
| Canavar ölümü | Yere yıkılır, parçacıklara dağılıp kaybolur; vuruş efekti çizilmez (uygulama) | Klip bitince gövde kendiliğinden kaybolur, ayrı silme efekti gerekmez. |
| Ölüm kliplerinden vuruş kareleri atılır | Yeniden üretmek yerine vuruş izi taşıyan ilk kareler atıldı: çoğu klipte ilk üç kare, sekiz klipte dört (`art_anims.json` `death_from`); PixelLab'teki klip = duran poz + yıkılma ve dağılma (uygulama) | Yeniden üretim 50 animasyonluk hak harcardı ve model vuruşu yine çizebilirdi; kalan kareler zaten düz bir ölümdür (dur, yıkıl, dağıl). |
| Göz düzeltmesinin yöntemi | Göz her karede baştan çizilir: göz açıklığı kare kare denetlenmiş bir tablodan gelir (`art_hero_eyes.json`), açıklık beyaz, iris yeşil, göz bebeği siyah boyanır. Önceki yöntem (gri iris → yeşil tonları, renk tahminiyle) bırakıldı: kareden kareye tutmuyordu (uygulama) | Yeniden üretim hak harcar ve karakteri değiştirebilirdi; kural her karede aynı sonucu verir ve yinelenebilir. |
| Canavar adımı yola, saldırısı vuruş sayacına bağlı | Yürüme karesi katedilen mesafeden, saldırı karesi vuruş sayacından okunur; canavar için ayrı animasyon durumu tutulmaz (uygulama) | Ayak zeminde kaymaz; yavaşlatma, kök ve sersemletme kendiliğinden görünür; hasar tam vuruş karesinde işlenir. |
| Ordu ana karakterin temposunu izler | Majimon'lar ve LunaMon ana karakterle birlikte durur, yürür, koşar; saldırı klibi atışla başlar (uygulama) | Ordu ana karakterin yanında yürüyen tek bir gruptur; ayrı tempo tutarsız görünür. |
| Animasyon sayfaları arka planda yüklenir | Sayfa hazır olana dek tek kare çizilir; geride kalan bölgenin canavar sayfaları bellekten atılır (uygulama) | Yeni bölgeye girerken takılma olmaz; 263 sayfanın hepsi bellekte tutulmaz. |
| Majimon koşusu | Koşu klibi duran poza dönmez, döngüde kalır; öteki klipler duran pozda biter (uygulama) | Duran poza dönen koşu, her turda duraklıyor gibi görünüyordu. |
| Atmosfer partikül takımları | 20 bölgeye 14 takım (leaves, forest, spray, wind, embers, petals, ash, motes, stardust, smoke, dust, rain, forge, blossoms); 56 sprite tek PixelLab üretimiyle (32 px, 64 aday, 10 hak) yapıldı (uygulama) | Bölgenin elementini bir bakışta okutur; tek üretim hakları korur. Sayılar az tutuldu, savaşı örtmesin. |
| Gölge biçimi | Yassı elips, gövde genişliğinin ~%78'i, iki katman, açıklık %24 (uygulama) | Pixel art top-down oyunlarda alışılmış "blob" gölge; zemini karartmadan gövdeyi yere bağlar. |
| Harita akışı ve tempo | Savaşta zemin durur ve karakter durur; kat geçişi ve eritilen (Overrun) kat koşu; harita bu tempoyla akar (uygulama) | Eski sürekli yavaş akışta duran karakterin ayakları kayıyordu. Tek sabitle (`PACE_*`) geri alınabilir. |
| Hasar geri bildirimi | Her vuruşta sprite kısa kırmızı parlar; yüz buruşturma klibi en çok ~1,4 sn'de bir oynar ve büyü atmayı kesmez (uygulama) | Sürekli hasar alan karakter sürekli aynı klibi oynamasın. |
| Sessiz temel saldırı | Majimon'ların temel saldırısı ses çıkarmaz; yalnızca element yetenekleri duyulur (uygulama, §13.3) | 18 form saniyede onlarca vuruş yapar; her biri ses çıkarsa ordu tek bir gürültü duvarına döner ve yetenekler duyulmaz. |
| Otomasyon sessiz | Otomatik alım ve otomatik kart seçimi ses çıkarmaz; yalnızca oyuncunun kendi tıklaması "buy" / "card_pick" çalar (uygulama) | Geçilmiş katlarda otomasyon saniyede birkaç alım yapar; sesi oyuncunun kendi eline bağlamak geri bildirimi anlamlı tutar. |
| Seslerin seçimi ölçümle | Müzikte iki denemeden süresi hedefe yakın, sessiz boşluğu olmayan, yüksekliği dengeli olan; döngüde dikişi en pürüzsüz olan seçilir (uygulama) | Sesler bu oturumda dinlenemedi; ölçüm, açıkça kötü olanları eler. Kullanıcı dinleyip beğenmediğini söyler, `audio_import.py redo` ile yeniden üretilir. |
| Bölge başına parça | 20 bölgeye 11 bölge parçası: aynı elementin Act 1 ve Act 2 bölgesi aynı parçayı paylaşır; nötr bölgeler kendi temasını alır (uygulama) | "Örnek müzik" isteği; her element ayrı bir ruh hali taşır, parça sayısı makul kalır. |
| Kartlardaki nadirlik yazısı | Konseptteki nadirlik kelimesi silinir, oyundan yazılır (uygulama) | Düşük çözünürlüklü kartlarda gömülü yazı okunmuyordu; oyun metni tek kaynaktan (`tr()`) gelir. |

### 18.3. Denge v3'ün Araştırma Dayanağı (8 Aralık 2026)

Kullanıcının isteğiyle benzer oyunların run uzunluğunu ve oyun başı sayılarını nasıl kurduğu incelendi:

| Oyun / kaynak | Mekanik | Majimon'daki karşılığı |
|---|---|---|
| Nodebuster | Can sürekli azalır; run saniyelerle başlar, Node'larla uzar. Yükseltmeler küçük düz tam sayılardır (+1 hasar). Oyun 3–5 saat sürer. | Stamina run saati; ilk Node'lar düz +1 / +5 / +8; ilk fiyatlar 1–2 NC. |
| A Game About Digging A Hole | Pil (batarya) run'ı sınırlar; derine inmek için pil yükseltmesi gerekir. | Endurance Node'ları: her bölge kendi Stamina yatırımını ister. |
| To The Core | Yakıt biter, üs'e dönülür, kalıcı yükseltme alınır. | Stamina 0 → Özet → Node ağacı → Revive. |
| The Math of Idle Games (Pecorella) | Üstel fiyat, koşu içi açık, kalıcı güçle kapanan fark. | Node fiyatı = run gelirinin sabit payı; kat başına büyüme oranları (§5.5). |
| Enerji / stamina tasarımı yazıları | Bütçe oyuncuyu karar vermeye iter; bedelsiz anlar (ödül, dolum) ritim verir. | Boss'ta, Revive durağında ve Overrun katlarında tüketim yok; Boss kesimi Stamina'yı doldurur. |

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

### 21.1. Arayüz Metinleri (`ui.*`, 390 anahtar)

| Anahtar | Oyundaki metin (EN) |
|---|---|
| `ui.menu.title` | Majimon |
| `ui.menu.subtitle` | Elemental Fusion Roguelite |
| `ui.menu.revive` | Revive |
| `ui.menu.settings` | Settings |
| `ui.menu.profile` | Profile |
| `ui.menu.hero_name` | Hero Name |
| `ui.menu.quit` | Quit |
| `ui.menu.main_menu` | Main Menu |
| `ui.menu.menu` | Menu |
| `ui.menu.back_to` | Back to {screen} |
| `ui.screen.realm` | Realm |
| `ui.screen.node_tree_screen` | Node Tree |
| `ui.screen.summary` | Summary |
| `ui.screen.rebirth_screen` | Rebirth |
| `ui.screen.ascension_screen` | Ascension |
| `ui.screen.main_menu` | Main Menu |
| `ui.menu.continue_nodes` | Your Node Tree is waiting |
| `ui.ach.title` | Achievements |
| `ui.ach.count` | {done} / {total} unlocked |
| `ui.ach.steam` | Steam |
| `ui.ach.hidden_name` | ??? |
| `ui.ach.hidden_desc` | Keep playing to reveal this one. |
| `ui.ach.progress` | {have} / {need} |
| `ui.ach.done` | Unlocked |
| `ui.ach.filter_all` | All |
| `ui.ach.filter_done` | Unlocked |
| `ui.ach.filter_todo` | Locked |
| `ui.menu.saved_note` | Your progress is saved automatically. |
| `ui.menu.tip` | Menu · hotkey {key} |
| `ui.menu.best_floor` | Best Floor |
| `ui.menu.record_boss` | Record Boss |
| `ui.menu.rebirth` | Rebirth |
| `ui.menu.achievements` | Achievements |
| `ui.menu.hint` | Enter = Revive |
| `ui.menu.continue` | Continue |
| `ui.menu.continue_floor` | Floor {floor} starts over |
| `ui.menu.hint_continue` | Enter = Continue |
| `ui.menu.choose_profile` | Choose a Profile |
| `ui.menu.slot` | Profile {n} |
| `ui.menu.slot_empty` | Empty — a new journey |
| `ui.menu.slot_info` | Best Floor {floor} · Runs {runs} |
| `ui.menu.slot_in_run` | Run in progress |
| `ui.menu.slot_active` | Active |
| `ui.menu.delete_save` | Delete this profile |
| `ui.menu.delete_confirm` | Click again to delete — this cannot be undone |
| `ui.menu.deleted` | Profile deleted |
| `ui.telemetry.path` | Balance log: {path} |
| `ui.telemetry.mirror` | Copy: {path} |
| `ui.telemetry.off` | Balance log is off in this session |
| `ui.test_clicker.label` | TEST CLICKER: {cps} CPS |
| `ui.currency.moncoin` | MonCoin |
| `ui.currency.nodecoin` | NodeCoin |
| `ui.currency.mutatecoin` | MutateCoin |
| `ui.currency.rebirthcoin` | Rebirth Coin |
| `ui.hud.floor` | Floor {floor} |
| `ui.hud.wave` | Enemies {left}/{total} |
| `ui.hud.wave_boss` | Region Boss |
| `ui.hud.hp` | HP {hp}/{max_hp} |
| `ui.hud.regen` | +{value}/s |
| `ui.hud.stamina` | Stamina {stamina}/{max_stamina} |
| `ui.hud.stamina_drain` | -{value}/s |
| `ui.hud.stamina_low` | Stamina is running out! |
| `ui.hud.fatigue_soon` | Tired in {s}s |
| `ui.hud.fatigue` | Tired ×{mult} |
| `ui.hud.fatigue_tip` | Late Fatigue: after {min} minutes in a run, Stamina drains twice as fast every {double} seconds. Every run ends by about 15 minutes. |
| `ui.hud.armor` | Armor {value}% |
| `ui.hud.wave_rage` | FLOOR RAGE |
| `ui.hud.boss_rage` | BOSS RAGE |
| `ui.hud.rage_mult` | {name} ×{mult} |
| `ui.hud.boss_charge` | CHARGING: click the weak point! |
| `ui.hud.boss_broken` | Charge broken! The Boss is staggered |
| `ui.hud.boss_charge_hit` | The charged attack hit! |
| `ui.hud.chest` | Chest: +{moncoin} MonCoin · +{nodecoin} NodeCoin |
| `ui.hud.boss_phase` | Phase 2! The Boss attacks faster. |
| `ui.hud.retreat` | Retreat |
| `ui.hud.retreat_confirm` | Click again to Retreat |
| `ui.hud.retreat_tip` | Retreat: ends the run safely (click twice) |
| `ui.hud.paused` | Paused |
| `ui.dps.tip` | Damage meter: who deals the damage in this run |
| `ui.dps.title` | Damage |
| `ui.dps.col_rate` | DPS |
| `ui.dps.col_share` | Run |
| `ui.dps.mouse` | Mouse |
| `ui.dps.cards` | Card effects |
| `ui.dps.execute` | Execute |
| `ui.dps.empty` | No damage yet |
| `ui.pause.retreat_note` | ends the run |
| `ui.pause.quit_note` | A run you leave resumes from the start of this floor. |
| `ui.tab.upgrade` | Upgrade |
| `ui.tab.majimon` | MajiMon |
| `ui.tab.fusion` | Fusion |
| `ui.tab.locked` | ??? |
| `ui.tab.tip` | {name} · hotkey {key} |
| `ui.tab.locked_tip` | Unlocks later |
| `ui.buy.x1` | x1 |
| `ui.buy.x10` | x10 |
| `ui.buy.max` | Max |
| `ui.buy.cost` | Cost: {cost} |
| `ui.buy.level` | Lv {level}/{cap} |
| `ui.buy.detail_dmg` | Lv {level}/{cap} · dmg ×{mult} |
| `ui.buy.detail_hp` | Lv {level}/{cap} · HP ×{mult} |
| `ui.buy.at_cap` | Lv {cap}/{cap}: this row is at its cap. Raise with Upgrade Cap node (Node Tree, Utility branch, left). |
| `ui.buy.detail_at_cap` | Lv {cap}/{cap} · At cap |
| `ui.majimon.evolve` | Evolve |
| `ui.majimon.only_unlocked` | Only unlocked classes |
| `ui.majimon.evolve_cost` | Evolve · {cost} |
| `ui.majimon.evolved_done` | Evolved |
| `ui.majimon.evolve_unknown` | ? |
| `ui.majimon.evolve_tip` | Pay MonCoin to evolve this MajiMon for the rest of the run. The bar fills as your MonCoin nears the price. |
| `ui.majimon.on_field` | {form} on the field |
| `ui.majimon.evolved` | {form} evolved! |
| `ui.majimon.evolved_twin` | {form} evolved! Twin Evolution: +{levels} Power levels |
| `ui.majimon.focus` | Focus |
| `ui.majimon.spread` | Spread |
| `ui.majimon.target_tip` | Focus: the whole volley hits one enemy. Spread: the bolts split across nearby enemies. Click to switch. |
| `ui.upgrade.power` | Majimon Power |
| `ui.upgrade.passives` | Passives |
| `ui.buy.detail_passive` | Lv {level}/{cap} · power ×{mult} |
| `ui.buy.detail_skill` | Lv {level}/{cap} · skill ×{mult} |
| `ui.buy.detail_evolved` | Lv {level}/{cap} · +{base} base |
| `ui.buy.detail_short` | Lv {level}/{cap} · ×{mult} |
| `ui.buy.detail_fusion` | Lv {level} · power ×{mult} |
| `ui.upgrade.fusion` | Fusion Power |
| `ui.upgrade.fusion_row` | {name} Power |
| `ui.upgrade.skills` | Skill Mastery |
| `ui.fusion.inventory` | Inventory |
| `ui.fusion.table` | Fusion Table |
| `ui.fusion.collection` | Collection |
| `ui.fusion.favorites` | Favorites |
| `ui.fusion.fuse` | Fuse |
| `ui.fusion.missing` | Missing: {items} |
| `ui.fusion.fee` | Price: {cost} MonCoin |
| `ui.fusion.owned` | On the field |
| `ui.fusion.reserve` | Fusion Reserve |
| `ui.fusion.reserve_tip` | Auto-buy keeps {pct}% of MonCoin for Fusion recipes. |
| `ui.fusion.exclude` | Excluded Classes |
| `ui.fusion.exclude_tip` | Auto-buy never evolves these classes. |
| `ui.fusion.ready` | Ready |
| `ui.fusion.unknown` | ??? |
| `ui.fusion.undiscovered` | Undiscovered recipe |
| `ui.fusion.pick` | Pick two Evolved MajiMon; NovajiMon joins them. You buy a recipe once per run and its parts stay on the field. |
| `ui.fusion.discovered` | Discovered {count}/{total} |
| `ui.fusion.favorite_tip` | Click a discovered recipe to add it to Favorites. |
| `ui.fusion.no_favorites` | No favourites yet. Add them in the Collection. |
| `ui.fusion.auto` | Auto-Fusion Favorite |
| `ui.fusion.auto_tip` | Buys favourites once their parts are Evolved and the MonCoin is there. |
| `ui.fusion.more` | +{count} |
| `ui.fusion.made` | {name} joined the field |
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
| `ui.auto.auto` | Auto |
| `ui.auto.strike` | Strike |
| `ui.auto.strike_tip` | The hero aims and strikes by itself, {rate} times a second. Your own clicks add more. Right-click the battlefield to turn it on or off. |
| `ui.hud.auto_strike_on` | Auto-Strike on |
| `ui.hud.auto_strike_off` | Auto-Strike off |
| `ui.auto.upgrades` | Upgrades |
| `ui.auto.cards` | Cards |
| `ui.auto.upgrades_tip` | Buys Realm Upgrades, cheapest first, while you have MonCoin. |
| `ui.auto.cards_tip` | Takes the highest-rarity card for you. |
| `ui.auto.wave` | Start |
| `ui.auto.wave_tip` | After Revive, starts the floor by itself (Auto-Upgrade spends your MonCoin first when it is on). Waits while a card is waiting. |
| `ui.auto.locked` | Unlock: {node} |
| `ui.auto.locked_later` | Not in the Node Tree: this switch unlocks later in your journey. |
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
| `ui.summary.cause_exhausted` | Out of Stamina |
| `ui.summary.cause_boss_spent` | Boss defeated, Stamina spent |
| `ui.summary.cause_cap` | Last floor reached |
| `ui.summary.rebirth_rights` | Rebirth rights ready: {count} |
| `ui.runend.death` | DEFEATED |
| `ui.runend.exhausted` | EXHAUSTED |
| `ui.runend.retreat` | RETREAT |
| `ui.runend.cap` | COMPLETE |
| `ui.runend.victory` | VICTORY |
| `ui.runend.floor` | Floor {floor} |
| `ui.summary.tip_exhausted` | Endurance Nodes give you more Stamina, so every run lasts longer. |
| `ui.summary.tip_death` | Vitality and Attack Nodes keep the Hero standing deeper into the Realm. |
| `ui.summary.cards_unpicked` | Cards left unpicked: {count} |
| `ui.summary.affordable` | You can afford {count} new Nodes. |
| `ui.summary.affordable_one` | You can afford 1 new Node. |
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
| `ui.nodes.slot_note` | The order you unlock MajiMon sets this price: each next MajiMon costs more. |
| `ui.nodes.locked` | Requires {node} |
| `ui.nodes.buy` | Buy · {cost} |
| `ui.nodes.next` | Next: Lv {level} |
| `ui.nodes.then` | Then: Lv {level} |
| `ui.nodes.maxed` | Max level |
| `ui.nodes.hint` | Drag to pan · wheel to zoom · double-click to buy |
| `ui.nodes.legend_buy` | Can buy |
| `ui.nodes.legend_short` | Not enough coin |
| `ui.nodes.legend_maxed` | Maxed |
| `ui.nodes.legend_selected` | Selected |
| `ui.nodes.max` | MAX |
| `ui.nodes.legend_locked` | Locked |
| `ui.nodes.branch.root` | Root |
| `ui.nodes.branch.naji` | NajiMon trunk |
| `ui.nodes.branch.health` | Health & Army branch |
| `ui.nodes.branch.attack` | Attack branch |
| `ui.nodes.branch.utility` | Utility branch |
| `ui.nodes.branch.chance` | Chance branch |
| `ui.nodes.branch.stamina` | Stamina branch |
| `ui.nodes.branch.pact` | Pact branch |
| `ui.nodes.branch.echo` | Echo branch |
| `ui.nodes.barred` | Barred by {node} |
| `ui.nodes.needs_rebirth` | Rebirth {count} |
| `ui.climb.cruise` | CRUISE |
| `ui.climb.frontier` | New Ground |
| `ui.climb.record_boss` | Record Boss: Floor {floor} |
| `ui.climb.boss_pass` | Boss Pass: Floor {floor} cleared |
| `ui.climb.overrun` | OVERRUN |
| `ui.climb.blitz_reward` | Floors 1–{to} skipped · Head Start: +{moncoin} MonCoin |
| `ui.climb.prep` | Spend your MonCoin, then start the floor. |
| `ui.hud.start_wave` | Start Floor |
| `ui.nodes.start_floor` | Start: Floor {floor} |
| `ui.nodes.start_floor_tip` | The floor your next run starts on. A Revive starts right after the last boss you beat; pick a lower one to play a finished region again. Skipped floors pay no coins (their cards still come); Head Start Nodes give the run its starting MonCoin. |
| `ui.climb.resolve` | Resolve x{count} |
| `ui.climb.resolve_tip` | Resolve x{count}: +{pct}% damage, Max HP and Max Stamina. Each run that ends without a new Region Boss adds one. A new Region Boss halves it. |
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
| `ui.rebirth.rights` | Rebirth rights ready: {count} |
| `ui.rebirth.right_earned` | Rebirth right earned ({count} ready) |
| `ui.rebirth.done` | Rebirth {count} complete |
| `ui.rebirth.current` | Rebirth {count} |
| `ui.rebirth.next_gate` | Next Rebirth right: Floor {floor} Gate Boss |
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
| `ui.settings.key_fixed` | Esc opens the menu and closes it again. |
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
| `ui.key.revive` | Revive |
| `ui.key.select_card` | Select Card |
| `ui.key.settings` | Menu |
| `ui.hint.click` | Click monsters to attack! |
| `ui.hint.stamina` | Stamina drains while you fight and never refills in a run. At 0 the run ends and you keep your NodeCoin. |
| `ui.hint.stamina_region` | A new region drains Stamina faster. Endurance Nodes take you deeper. |
| `ui.hint.no_buy` | Nothing to buy for a while: your build has hit a wall here. Retreat ends the run safely and keeps your NodeCoin. Spend it in the Node Tree, then come back stronger. |
| `ui.hint.late_fatigue` | A long run tires you out: from now on Stamina drains faster and faster. Make these floors count! |
| `ui.hint.awakening` | Spend NodeCoin to awaken your first MajiMon. |
| `ui.guide.ok` | Got it |
| `ui.guide.skip` | Skip |
| `ui.guide.upgrades.title` | Spend your MonCoin |
| `ui.guide.upgrades` | You have enough MonCoin for an Upgrade. Click the price button of Mouse Attack: every level makes your strikes hit harder for this run. |
| `ui.guide.card_ready.title` | A card is waiting |
| `ui.guide.card_ready` | Every few floors you earn a card. Click Select Card and pick one: it lasts until the run ends. The game waits while you choose. |
| `ui.guide.evolve.title` | Ready to Evolve |
| `ui.guide.evolve` | You can afford to Evolve this MajiMon. Click Evolve: it becomes its stronger Evolved form for the rest of this run. |
| `ui.guide.fusion.title` | Fusion is possible |
| `ui.guide.fusion` | NovajiMon and two Evolved MajiMon can make a Fusion. Open the Fusion tab and choose a recipe: you buy it once, its parts stay, and it gets its own Power row. |
| `ui.guide.chest.title` | A chest dropped! |
| `ui.guide.chest` | Click the chest before it fades. It holds extra MonCoin and NodeCoin of this floor. Nothing opens it for you. |
| `ui.guide.charge.title` | The Boss is charging! |
| `ui.guide.charge` | Click the glowing weak point before the ring closes. The attack breaks and the Boss is stunned. If you miss, it hits very hard. |
| `ui.guide.shop.title` | The Merchant is here |
| `ui.guide.shop` | Click Merchant to see three wares and buy one for this run. The offer waits for you until the next Merchant. |
| `ui.guide.over_cap.title` | At the cap |
| `ui.guide.over_cap` | This upgrade reached its cap (Lv 20): it can't go higher in this run. Raise the cap in the Node Tree: Upgrade Cap, in the Utility branch (left). |
| `ui.guide.auto_strike.title` | Auto-Strike |
| `ui.guide.auto_strike` | The hero now aims and strikes by itself: no need to keep the cursor anywhere. It starts slow: your own clicks always add more. Right-click the battlefield, or use this switch, to turn it on or off. |
| `ui.guide.start_wave.title` | Ready when you are |
| `ui.guide.start_wave` | Nothing attacks while you prepare. Spend your MonCoin on Upgrades (and Evolve), then click Start Floor to begin. |
| `ui.settings.guides` | Guides |
| `ui.settings.guides_tip` | Pause the game and show how a new feature works the first time you can use it. Each guide shows once on this computer, for every profile. |
| `ui.settings.guides_reset` | Show guides again |
| `ui.settings.guides_reset_tip` | Every guide shows once more, on every profile. |
| `ui.settings.guides_reset_done` | Guides will show again |
| `ui.hint.mutatecoin` | Region Bosses drop MutateCoin. Use it on special Nodes. |
| `ui.hint.boss_pass` | Bosses you have beaten step aside. Their rewards are still yours. |
| `ui.hint.blitz` | The regions below your start floor are finished: you skip them. Their cards are yours and Head Start gave you MonCoin. Spend it, then press Start Floor. |
| `ui.hint.overrun` | Overrun! Floors your army melts at once are crossed in a flash. |
| `ui.shop.button` | Merchant |
| `ui.shop.title` | Merchant |
| `ui.shop.subtitle` | Buy one ware. It lasts for this run. |
| `ui.shop.buy` | Buy · {cost} |
| `ui.shop.owned` | Owned x{count} |
| `ui.shop.leave` | Later |
| `ui.shop.bought` | Bought: {ware} |
| `ui.hint.resolve` | Resolve grows when a run ends without a new Region Boss. It makes you stronger; beating one halves it. |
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
| `story.prologue.stand` | Monsters flood the square. Strike them down while your Stamina lasts. Every fall makes you stronger. |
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
| MajiMon Awakening | Unlocks NajiMon; reveals the branches of the tree. |
| NajiMon Mastery I | NajiMon/NovajiMon damage +20%, attack speed +5% per level. |
| NajiMon Mastery II | NajiMon/NovajiMon damage +50%, attack speed +10% per level. |
| NovajiMon Evolve | Unlocks NajiMon → NovajiMon evolution. |
| Endurance I | Max Stamina +10 per level. |
| Endurance II | Max Stamina +45 per level. |
| Endurance III | Max Stamina +50% per level. |
| Endurance IV | Max Stamina +50% per level. |
| Endurance V | Max Stamina +100% per level. |
| Endurance VI | Max Stamina +40% per level. |
| Endurance VII | Max Stamina +50% per level. |
| Endurance VIII | Max Stamina +100% per level. |
| Endurance IX | Max Stamina +40% per level. |
| Endurance X | Max Stamina +50% per level. |
| Endurance XI | Max Stamina +40% per level. |
| Steady Pace | Stamina drain -10% per level. |
| Deep Breath | Stamina drain -5% per level. |
| Vitality I | Hero Max HP +5 per level. |
| Regeneration I | Regenerate 0.5% Max HP/s per level (cap 3%/s). |
| Trainer I | MajiMon Power upgrade price -5% per level. |
| Unlock: WajiMon | Unlocks the WajiMon class. |
| Regeneration II | All Health Regen +25% per level (multiplicative). |
| Vitality II | Hero Max HP +35% per level. |
| WajiMon Passive | Activates the WajiMon Health Regen passive. |
| Unlock: LiajiMon | Unlocks the LiajiMon class. |
| Trainer II | MajiMon Power upgrade price -10% per level. |
| Evolve: TsujiMon | Unlocks WajiMon → TsujiMon evolution. |
| LiajiMon Passive | Activates the LiajiMon Max HP passive. |
| Vitality III | Hero Max HP +125% per level. |
| Evolve: VerjiMon | Unlocks LiajiMon → VerjiMon evolution. |
| Second Wind | Once per run, survive lethal damage at 30% HP. |
| Vitality IV | Hero Max HP +100% per level. |
| Trainer III | MajiMon Power upgrade price -5% per level. |
| Sharp Click I | Mouse Attack damage +1 per level. |
| Auto-Strike | The hero aims and strikes by itself (the nearest enemy, or the back row behind a front row): 1 strike per second at level 1, +0.5 per level (Attack Speed makes it faster). Your own clicks always add more. |
| Swift Strike I | Mouse and all Majimon Attack Speed +25% per level. |
| Unlock: FajiMon | Unlocks the FajiMon class. |
| Sharp Click II | Mouse Attack damage +50% per level. |
| Majimon Might I | All Majimon basic and skill damage +25% per level. |
| FajiMon Passive | Activates the FajiMon Attack % passive. |
| Backline Focus | 1 / 2 / 3 chosen Majimon classes may target ranged back-row enemies directly. |
| Majimon Might II | All Majimon damage +75% per level. |
| Evolve: InfajiMon | Unlocks FajiMon → InfajiMon evolution. |
| Unlock: AajiMon | Unlocks the AajiMon class. |
| Swift Strike II | Mouse and all Majimon Attack Speed +25% per level. |
| Skill Haste I | Majimon skill cooldown -5% per level. |
| AajiMon Passive | Activates the AajiMon Attack Speed % passive. |
| Majimon Might III | All Majimon damage +125% per level. |
| Evolve: HurjiMon | Unlocks AajiMon → HurjiMon evolution. |
| Skill Haste II | Skill cooldown -10% per level (total cap -55%). |
| Coin Gain I | MonCoin gain +25% per level. |
| Armor I | Hero Armor +5 points per level. Armor cuts every hit; the harder a floor hits next to your Max HP, the less it cuts (at most 75%). |
| Crowd Density I | Each floor brings 10 more enemy slots per level; the floor pays that much more MonCoin and NodeCoin. Floors last longer, so Floor Rage comes sooner. |
| Blast Radius I | Your Mouse strike (only the Mouse, not your Majimon) hits every enemy in a circle instead of one target; the circle flashes where it lands. Radius +25% per level. |
| Head Start I | Each run starts with 3 floors' MonCoin income of its start floor per level. A Revive starts on the first floor of the last region you finished and skipped floors pay nothing; without this Node a run starts with 0 MonCoin. After Revive, spend it, then press Start Floor. |
| Auto-Upgrade | Buys Realm Upgrades cheapest-first while MonCoin allows (switch on the Auto strip). |
| Auto Floor Start | After Revive the floor starts by itself once auto-buy has spent (switch on the Auto strip). |
| Coin Gain II | MonCoin gain +35% per level. |
| Unlock: EajiMon | Unlocks the EajiMon class. |
| Upgrade Cap I | Realm Upgrade cap +20 per level (20 → 40 → 60 → 80 → 100 → 120). A row at its cap goes no higher without it. |
| Node Harvester I | NodeCoin gain +25% per level. |
| EajiMon Passive | Activates the EajiMon Armor passive. |
| Head Start II | Each run starts with 8 more floors' MonCoin income of its start floor per level. |
| Swift March | Floor transition 2 s → 0.5 s. |
| Evolve: QuajiMon | Unlocks EajiMon → QuajiMon evolution. |
| Unlock: VajiMon | Unlocks the VajiMon class. |
| Enemy Rush | Enemy walk speed +20% per level (faster farming). |
| Node Harvester II | NodeCoin gain +35% per level. |
| VajiMon Passive | Activates the VajiMon Mouse Attack Area passive. |
| Merge Mastery | Evolve costs -8% MonCoin per level. |
| Coin Gain III | MonCoin gain +100% per level. |
| Evolve: SinjiMon | Unlocks VajiMon → SinjiMon evolution. |
| Head Start III | Each run starts with 20 more floors' MonCoin income of its start floor per level. |
| Fusion Synergy | Power transferred into Fusions +5% per level (100% → 125%). Sealed during Act 1. |
| Upgrade Cap II | Realm Upgrade cap +30 per level (120 → 270). In Endless the cap stretches +1 per floor. |
| Crit Chance I | Mouse and all Majimon Crit Chance +5% per level. |
| Crit Power I | Crit Damage multiplier +0.25x per level (x1.50 → x2.25 at max level). |
| Card Luck I | Card rarity weights: Common -3, Uncommon +1, Rare +2 per level. |
| Unlock: LajiMon | Unlocks the LajiMon class. |
| Lucky Drop I | 5% chance per level for a kill to drop 2x MonCoin & NodeCoin. |
| Card Reroll | 1 / 2 / 3 free rerolls per card offer. |
| Auto-Pick Cards | When a card right arrives, the highest-rarity card in the offer is taken without opening the picker (ties: leftmost; no rerolls). Toggle it in the Realm Auto bar. |
| LajiMon Passive | Activates the LajiMon Crit Chance passive. |
| Crit Chance II | Crit Chance +5% per level (total cap 100%). |
| Trail Memory | Cleared floors (up to your Record Boss) bring 10% fewer enemies per level (20 → 14). Floor MonCoin and NodeCoin totals stay the same. |
| Evolve: RadjiMon | Unlocks LajiMon → RadjiMon evolution. |
| Unlock: DajiMon | Unlocks the DajiMon class. |
| Crit Power II | Crit Damage +0.35x per level. |
| Card Choice +1 | Card offers show 4 cards instead of 3. |
| DajiMon Passive | Activates the DajiMon Crit Damage passive. |
| Crit Power III | Crit Damage +1.25x per level. |
| Card Luck II | Card rarity weights: Common -3, Uncommon -1.6, Rare +0.4, Epic +2.2, Legendary +1.6, Mythic +0.4 per level. |
| Evolve: ReajiMon | Unlocks DajiMon → ReajiMon evolution. |
| Fire Affinity | Fire damage +40% per level: FajiMon, its Evolved form and every Fusion with Fire. A Fusion multiplies the bonuses of both its elements. |
| Air Affinity | Air damage +40% per level: AajiMon, its Evolved form and every Fusion with Air. A Fusion multiplies the bonuses of both its elements. |
| Water Affinity | Water damage +40% per level: WajiMon, its Evolved form and every Fusion with Water. A Fusion multiplies the bonuses of both its elements. |
| Life Affinity | Life damage +40% per level: LiajiMon, its Evolved form and every Fusion with Life. A Fusion multiplies the bonuses of both its elements. |
| Earth Affinity | Earth damage +40% per level: EajiMon, its Evolved form and every Fusion with Earth. A Fusion multiplies the bonuses of both its elements. |
| Void Affinity | Void damage +40% per level: VajiMon, its Evolved form and every Fusion with Void. A Fusion multiplies the bonuses of both its elements. |
| Light Affinity | Light damage +40% per level: LajiMon, its Evolved form and every Fusion with Light. A Fusion multiplies the bonuses of both its elements. |
| Death Affinity | Death damage +40% per level: DajiMon, its Evolved form and every Fusion with Death. A Fusion multiplies the bonuses of both its elements. |
| Double Card | 20% chance to pick a 2nd card from the same offer after a boss. |
| Evolved Start: NovajiMon | Every run starts with NajiMon already evolved into NovajiMon. |
| Evolved Start: TsujiMon | Every run starts with WajiMon already evolved into TsujiMon. |
| Evolved Start: VerjiMon | Every run starts with LiajiMon already evolved into VerjiMon. |
| Evolved Start: InfajiMon | Every run starts with FajiMon already evolved into InfajiMon. |
| Evolved Start: HurjiMon | Every run starts with AajiMon already evolved into HurjiMon. |
| Evolved Start: QuajiMon | Every run starts with EajiMon already evolved into QuajiMon. |
| Evolved Start: SinjiMon | Every run starts with VajiMon already evolved into SinjiMon. |
| Evolved Start: RadjiMon | Every run starts with LajiMon already evolved into RadjiMon. |
| Evolved Start: ReajiMon | Every run starts with DajiMon already evolved into ReajiMon. |
| Kinship | Majimon damage +2% per level for every different Majimon class on the field. |
| Radiant Bond | While the FajiMon and LajiMon classes are both on the field, both deal +20% damage per level. |
| Glass Cannon | All damage +35%, Max HP -30%. Cannot be taken with Iron Hide. |
| Iron Hide | Max HP +50%, all damage -15%. Cannot be taken with Glass Cannon. |
| Wraith Bond | While the DajiMon and AajiMon classes are both on the field, both deal +20% damage per level. |
| Spellblade | Mouse damage +100%, Majimon damage -25%. Cannot be taken with Beastmaster. |
| Beastmaster | Majimon damage +30%, Mouse damage -50%. Cannot be taken with Spellblade. |
| Mire Bond | While the WajiMon and EajiMon classes are both on the field, both deal +20% damage per level. |
| Marathoner | Max Stamina +30%, MonCoin gain -15%. Cannot be taken with Plunderer. |
| Plunderer | MonCoin gain +30%, Max Stamina -15%. Cannot be taken with Marathoner. |
| Cycle Bond | While the VajiMon and LiajiMon classes are both on the field, both deal +20% damage per level. |
| Echo of Might | All damage +8% per level. Opens with Rebirth 1. |
| Echo of Vigor | Max HP +10% per level. Opens with Rebirth 2. |
| Echo of Fortune | MonCoin gain +8% per level. Opens with Rebirth 3. |
| Echo of Tempo | All attack speed +3% per level. Opens with Rebirth 4. |
| Echo of Endurance | Max Stamina +6% per level. Opens with Rebirth 6. |
| Echo of Legacy | NodeCoin gain +8% per level. Opens with Rebirth 8. |

### 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`)

| Rebirth Node | Açıklama (EN) |
|---|---|
| Elemental Fusion (Root) | Unlocks the Fusion tab, the 3-slot Fusion Table and the Fusion Collection. Mandatory first pick. |
| Veteran Squad | Every run, each MajiMon's Power row starts at level 3. |
| Auto-Evolve | While Auto-Upgrade is on, Evolve is bought too (once per MajiMon; it saves up when the price is near). |
| Swift Return | Every run starts with 10 more floors' MonCoin income of its start floor (adds to Head Start). |
| Auto-Fusion Favorite | Buys favourite Fusion recipes on its own once their parts are Evolved and the MonCoin is there. |
| Auto-Node Architect | At run end, auto-buys the selected Node Template cheapest-first. |
| Mutate Abundance I | Each Region Boss first kill drops 2 MutateCoin instead of 1. |
| Remembered Path | After Rebirth, Bosses up to 50 floors below the highest Gate Boss you cleared count as defeated (Record Boss R1: F50, R5: F90, R10: F140); Boss Pass skips them and their MutateCoin is granted at once. |
| Mutate Abundance II | Each Region Boss first kill drops 3 MutateCoin; +2 MutateCoin at the start of each Rebirth. |
| Node Overflow | NodeCoin floor growth base 1.18 → 1.19 (~x2.3 at F100, ~x5.3 at F200). |
| Keep Merge Mastery | Merge Mastery levels are kept through Rebirth. |
| Star Resonance | Evolved MajiMon deal +100% damage and Fusions +300%. |
| Twin Evolution | 25% chance that an Evolve also gives that MajiMon's Power row +5 free levels. |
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
| Stone Skin | Common | Hero Armor +4 points |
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
| Sovereign's Decree | Mythic | Each Evolved form on the field gives the army +35% damage; a Fusion counts as 3 (additive) |
| Cataclysmic Convergence | Mythic | Every 10th Majimon skill triggers a screen-wide elemental nova (5x that skill's damage) |

### 21.6. Steam Başarımları (31)

Koşullar kayıt dosyasındaki alanlarla değerlendirilir (§14.3): `boss:<kat>` = o Boss en az bir kez kesildi; `node:<id>` = Node alındı; `flag:<ad>` = olay gerçekleşti; diğerleri sayaç karşılaştırmasıdır. Steam API adı `ACH_<ID>` (büyük harf) biçimindedir.

| # | id | Ad (EN) | Açıklama (EN) | Koşul |
|---|---|---|---|---|
| 1 | `first_steps` | First Steps | Finish your first run. | `flag:prologue_done` |
| 2 | `awakening` | Awakening | Buy MajiMon Awakening. | `node:awakening` |
| 3 | `first_boss` | Region Cleared | Defeat your first Region Boss. | `boss:10` |
| 4 | `first_evolve` | Evolution | Evolve a Majimon for the first time. | `evolves >= 1` |
| 5 | `hands_free` | Hands Free | Unlock Auto-Strike. | `node:auto_strike` |
| 6 | `blitz` | Blitz | Skip 50 finished floors with a single Revive. | `best_run_blitz_floors >= 50` |
| 7 | `halfway_wild` | Halfway Wild | Defeat the Floor 50 Milestone Boss. | `boss:50` |
| 8 | `full_roster` | Full Roster | Unlock all 9 Majimon classes. | `classes_unlocked >= 9` |
| 9 | `hearthwood_saved` | Hearthwood Saved | Defeat the Floor 100 Boss. | `boss:100` |
| 10 | `reborn` | Reborn | Rebirth for the first time. | `rebirths >= 1` |
| 11 | `first_fusion` | Elemental Fusion | Perform your first Fusion. | `fusions_made >= 1` |
| 12 | `fully_evolved` | Fully Evolved | Evolve all 9 classes. | `classes_evolved >= 9` |
| 13 | `deep_roots` | Deep Roots | Own 100 Node levels. | `node_levels >= 100` |
| 14 | `mythic_draw` | Mythic Draw | Pick a Mythic card. | `mythic_cards >= 1` |
| 15 | `legion` | Legion | Raise one MajiMon Power row to level 100 in one run. | `run_class_power >= 100` |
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

**Oyun içi başarımlar (33; karar 10 Aralık 2026 (2)):** Steam'e gönderilmez, yalnızca Ana Menü → Achievements ekranında görünür (§12). Steam başarımları belli başlı dönüm noktalarıdır; oyun içi liste daha sıktır ve küçük adımları da ödüllendirir.

| # | id | Ad (EN) | Açıklama (EN) | Koşul |
|---|---|---|---|---|
| 1 | `first_blood` | First Blood | Defeat 100 monsters. | `kills >= 100` |
| 2 | `slayer` | Slayer | Defeat 10,000 monsters. | `kills >= 10000` |
| 3 | `ten_runs` | Getting Started | Finish 10 runs. | `runs >= 10` |
| 4 | `hundred_runs` | Never Give Up | Finish 100 runs. | `runs >= 100` |
| 5 | `play_1h` | One More Run | Play for 1 hour. | `play_seconds >= 3600` |
| 6 | `play_10h` | Devoted | Play for 10 hours. | `play_seconds >= 36000` |
| 7 | `second_region` | Second Region | Defeat the Floor 20 Boss. | `boss:20` |
| 8 | `deep_delver` | Deep Delver | Defeat the Floor 30 Boss. | `boss:30` |
| 9 | `seven_down` | Seven Down | Defeat the Floor 70 Boss. | `boss:70` |
| 10 | `act2_veteran` | Act 2 Veteran | Defeat the Floor 150 Boss. | `boss:150` |
| 11 | `boss_hunter` | Boss Hunter | Defeat 25 different Bosses. | `bosses_killed >= 25` |
| 12 | `fast_hands` | Fast Hands | Defeat a Region Boss within 30 seconds. | `boss_kill_seconds <= 30` |
| 13 | `first_pick` | First Pick | Pick your first card. | `cards_picked >= 1` |
| 14 | `card_shark` | Card Shark | Pick 500 cards. | `cards_picked >= 500` |
| 15 | `treasure` | Treasure! | Open a chest. | `chests_opened >= 1` |
| 16 | `treasure_hunter` | Treasure Hunter | Open 25 chests. | `chests_opened >= 25` |
| 17 | `hoarder` | Hoarder | Open 200 chests. | `chests_opened >= 200` |
| 18 | `breaker` | Breaker | Break a Boss's charged attack. | `charges_broken >= 1` |
| 19 | `unbreakable` | Unbreakable | Break 50 charged attacks. | `charges_broken >= 50` |
| 20 | `good_customer` | Good Customer | Buy a ware from the Merchant. | `wares_bought >= 1` |
| 21 | `best_customer` | Best Customer | Buy 50 wares from the Merchant. | `wares_bought >= 50` |
| 22 | `small_squad` | Small Squad | Unlock 3 Majimon classes. | `classes_unlocked >= 3` |
| 23 | `big_family` | Big Family | Unlock 6 Majimon classes. | `classes_unlocked >= 6` |
| 24 | `platoon` | Platoon | Raise one MajiMon Power row to level 20 in one run. | `run_class_power >= 20` |
| 25 | `evolution_expert` | Evolution Expert | Evolve Majimon 25 times. | `evolves >= 25` |
| 26 | `sprouting` | Sprouting | Own 25 Node levels. | `node_levels >= 25` |
| 27 | `great_canopy` | Great Canopy | Own 250 Node levels. | `node_levels >= 250` |
| 28 | `quick_feet` | Quick Feet | Skip 10 finished floors with a single Revive. | `best_run_blitz_floors >= 10` |
| 29 | `third_life` | Third Life | Reach Rebirth 3. | `rebirths >= 3` |
| 30 | `fifth_life` | Fifth Life | Reach Rebirth 5. | `rebirths >= 5` |
| 31 | `alchemist` | Alchemist | Discover 5 Fusions. | `fusion_collection >= 5` |
| 32 | `half_the_table` | Half the Table | Discover 14 Fusions. | `fusion_collection >= 14` |
| 33 | `rising` | Rising | Reach Eternal Ascension 10. | `ascension >= 10` |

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
| `boss_ability.multi_strike` | Multi-Strike: After a 0.8 s warning ring, 3 hits 0.4 s apart, each for 0.8x normal damage. |
| `boss_ability.projectile_volley` | Projectile Volley: After a 0.8 s warning ring, 3 projectiles, each for 0.6x normal damage. Shoot them down with the Mouse (projectile HP = 0.5% of Boss HP). |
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

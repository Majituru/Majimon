## 1. Yönetici Özeti ve Oyun Vizyonu

### 1.1. Tek Cümlelik Özet

**Majimon**, oyuncuların düşman sürülerine karşı önce tıklama ve ardından otomatik saldırılarla direnerek kendi **Majimon** ordularını kurduğu, aynı sınıfları birleştirerek **Evolve** ettiği, farklı elementleri üçlü füzyonla bir araya getirdiği ve her ölüm sonrası kalıcı **Node Ağacı** ile **Rebirth** sistemleri üzerinden güçlenerek iki perdelik bir dünyayı kurtardığı **2D Pixel Top-Down Elemental-Fusion Roguelite Node-Base Incremental** oyunudur.

### 1.2. Oyun Kimlik Kartı

{{T:identity}}

### 1.3. Hedef Kitle ve Oyuncu Fantezisi

- **Hedef Kitle:** Nodebuster, Vampire Survivors, Brotato, Loop Hero, Digimon/Pokémon evrim mekanikleri ve derin Incremental / Prestige ağaçlarını seven PC/Steam oyuncuları.
- **Oyuncu Fantezisi:** Tek bir tıklama ve tek bir sade yaratıkla başlayan savunmasız bir maceracıdan, arkasında element fırtınaları estiren, kara delikler ve süpernovalar patlatan seçkin bir Majimon ordusunun komutanına dönüşmek; her yeni denemede (Run) ve her **Rebirth** sonrasında hissedilir bir güç sıçraması yaşamak.

### 1.4. Tasarım Sütunları

1. **Kesintisiz Gelişim Hissi (kabul ölçütü).** Bu sütun, simülasyonla doğrulanmış sayısal kurallarla tanımlanır:
   - Oyuncu neredeyse her run sonunda en az 1 Node seviyesi alır. Simülasyonda, alınacak Node varken NodeCoin'i yetmediği için hiç Node alamadan biten run oranı %0'dır.
   - **Run'lar kısadır:** ilk run ~{{X:first_run_s}} sn, Act 1 run medyanı ~{{X:act1_run_len}} dk. Run'ı Stamina (§2.6) ya da can bitirir.
   - **Oyun başı zorlar, build ödüllendirir (Denge v3, §18):** ilk Boss (F10) ~{{X:first_boss_min}} dakikada, ~{{X:first_boss_run}}. run'da kesilir. Act 1'de normal bir Region Boss ortalama ~{{X:act1_boss_runs}} run ister; Stamina dalını ve ordu build'ini ihmal eden oyuncu ilerleyemez.
   - Milestone Boss'ları (her 50 katta bir) daha zorludur.
   - Her run oyuncunun seçtiği başlangıç katından başlar; geçilmiş katlar Momentum Climb ile kısalır: kesilmiş Boss'lar tekrar çıkmaz (Boss Pass), bitirilmiş bölgelerin altındaki katlar oynanmaz (Head Start Node'u bir başlangıç parası verir), ordunun bir anda erittiği katlar anında düşer (Overrun). Oyuncu ordusunu Revive durağında kurar ve Start Floor ile savaşa girer (§2.4).
2. **Temiz Sahne, Görkemli Etki.** Her Majimon sınıfından (ve her Fusion'dan) sahnede tek büyük sprite bulunur; Evolved formu olan sınıf o formuyla görünür (§13.2). Güç artışı kopya yerine Öz Birikimi (xN), Evolve / Fusion formu ve büyüyen efektlerle gösterilir (§4.2).
3. **Esnek Build Özgürlüğü.** Act 1'de 10 Boss 10 MutateCoin verir. Oysa tüm sınıflar ve evrimler için 17 MC gerekir. Bu yüzden oyuncu sınıf çeşitliliği ile evrim derinliği arasında seçim yapar. Respec run'lar arasında ücretsizdir ve 5 Node Template bulunur.
4. **Sürtünmesiz Otomasyon, ama oyuncu hep oynar.** Tekrar eden işler, sıkıcılık eşiğinden önce Node ve Rebirth ağaçlarıyla otomatikleşir; otomatik alım açılınca MonCoin yettikçe en ucuzdan alır (sınırsız; karar 10 Aralık 2026 (6)), Evolve (Auto-Evolve'a dek) / Boss'un yüklü saldırısı / sandıklar / tüccar elle oynanır (§3.10, §5.4, Denge v4):
   - **Tıklama:** Auto-Strike, ~F{{X:tf_auto_strike}}.
   - **Upgrade:** Auto-Upgrade, ~F{{X:tf_auto_upgrade}}.
   - **Kart seçimi:** Auto-Pick Cards, ~F{{X:tf_auto_pick}} (en yüksek nadirliği seçer; Realm'de aç/kapa).
   - **Birim alma yoktur** (sınıf başına tek MajiMon, karar 17 Aralık 2026); Veteran Squad (R1–R2) MajiMon'lara run başında Power seviyesi verir.
   - **Evolve:** Auto-Evolve.
   - **Fusion:** Auto-Fusion.
   - **Node yerleşimi:** Auto-Node.

### 1.5. Kapsam Dışı Kurallar (Non-Goals)

- **Offline Kazanç Yoktur:** Oyun kapalıyken kaynak birikmez; tüm ilerleme aktif oynanış ve stratejik run optimizasyonuna dayanır.
- **Refleks / Kaçınma (Dodge / Parry) Yoktur:** Savaş tamamen **DPS Check**, zırh (Armor), can yenileme (Regen), hedef önceliği ve element sinerjisi üzerine kuruludur.
- **Kopya Sprite Kalabalığı Yoktur:** Sahnede aynı Majimon sınıfının birden fazla kopyası yan yana dizilmez.
- **Erken Spoiler Yoktur:** **Rebirth** ve **Act 2** mekanikleri 100. Floor'daki Act 1 Final Boss'u kesilene kadar oyuncuya açıklanmaz; Fusion sekmesi kilitli ve gizemli tutulur.

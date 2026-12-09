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
> - **Act 1 canavar animasyonları (9 Aralık 2026):** Act 1'in 50 canavarı canlandırıldı. Normal canavarların üç animasyonu vardır: yürüme (yaklaşırken), saldırı ve ölüm (yere yıkılır, parçacıklara dağılıp kaybolur). Region Boss'ların beş animasyonu vardır: durma, yürüme, saldırı (yakın darbe), özel yetenek (kitin ikinci yeteneği) ve ölüm. Hepsi yalnızca sola bakış yönündedir ve PixelLab'in Characters bölümünde, "Majimon 3" klasöründe durur. **Oyunda:** canavar yaklaşırken yürür (adımları katettiği yola bağlıdır: yavaşlayınca yavaş yürür, kök salınca ya da sersemleyince durur); menzile girince saldırı animasyonu, vuruşun işlendiği an klibin ortasına gelecek şekilde oynar; hızlı vuranlar klibi hızlı oynar. Boss vuruşlar arasında durma animasyonunu, bir yetenek kullanınca özel yetenek animasyonunu oynar. Ölen canavarın ölüm animasyonu düştüğü yerde oynar ve zeminle birlikte geride kalır. Blitz'in hasarsız canavarları saldırmaz. Act 2 canavarları daha sonra yapılır; animasyonu olmayan her gövde tek kareyle çizilir.
> - **Düz ölüm (kullanıcı kararı, 9 Aralık 2026):** canavarın ölüm animasyonunda vuruş, kesik ya da çarpma efekti olmaz. Canavarı hangi skill'in öldürdüğü belli değildir (alev de olabilir buz da); bu yüzden nasıl öleceği sprite'a bağlanmaz: canavar durur, yere yıkılır ve parçacıklara dağılır. Öldüren darbenin efekti oyundaki vuruş / skill efektidir (§13.2). Üretilmiş kliplerin vuruş izi taşıyan ilk kareleri hem oyundan hem PixelLab'teki animasyondan atıldı (`art_anims.json` `death_from`); gelecekteki ölüm tarifleri vuruşsuz yazılır.
> - **Ana karakterin gözleri (kullanıcı kararı, 9 Aralık 2026):** ana karakterin gözleri **yeşildir**. Bazı karelerde gözün akı boş (saydam) kalıyordu; bu boşluklar doldurulur. Düzeltme bütün ana karakter görsellerine (duran sprite, yön görselleri, 11 animasyonun bütün kareleri) uygulanır: `tools/art_hero.py`.
> - **Ana karakter animasyonları (9 Aralık 2026):** ana karakterin 11 animasyonu vardır ve oyuna bağlıdır: durma (savaşırken), yürüme (dalga arasında), koşma (kat geçişinde ve ordunun erittiği Blitz katlarında), büyü atma (her Mouse vuruşunda), hasar alma (kırmızı parlama her vuruşta, yüz buruşturma seyrek), dört bitiş (ölüm, tek dize çöküş, büyüyle çekilme, zafer) ve iki doğuş (alevi parlatma, yerden kalkma). Ana karakter sahnede hiç dönmediği için kareler yalnızca oyundaki bakış yönündedir. Karakter PixelLab'in **Characters** bölümünde "Hero" adıyla durur. Öteki karakterler şimdilik durağandır.
> - **Harita ana karakterin temposuyla akar:** ana karakter savaşırken durur ve zemin de durur; dalga arasında yürür, kat geçişinde koşar ve harita o hızla sola akar (ayaklar zeminde kaymaz).
> - **Üretim sırası:** ana karakter, LunaMon, temel ve Evolved Majimon → Act 1 haritaları → Act 1 yaratıkları → kartlar → Fusion Majimon → Act 2 yaratıkları → Act 2 haritaları.
> - **Yer tutucu kuralı sürer:** her görsel **veriden gelen bir yoldan** yüklenir (`res://art/<tür>/<id>.png`). Dosya yoksa aynı yerde renkli şekil çizilir (renk = element, şekil = rol: Ön Sıra kare, Tank büyük kare, Arka Sıra üçgen, Sürü küçük daire, Boss büyük şekil).
> - Çarpışma ve hedefleme boyutları görselden bağımsızdır; sprite değişince oynanış değişmez.

### 13.1. 2D Pixel Art Standartları

**Karar:** pixel art yalnızca **dünya katmanı** içindir (karakterler, düşmanlar, mermiler, VFX, arka plan). Arayüz ayrı katmanda tam çözünürlükte ve modern çizilir (§12.2.1, karar 7 Aralık 2026).

- **Dünya katmanı:** dünya, Realm alanının (sağ panelin solundaki 900×720) tamamını doldurur. 640 px genişlik `Visuals.WORLD_SCALE` (varsayılan 900/640 = ×1.40625) ile büyütülür; `SubViewport` 640×512'dir ve savaş şeridi (640×360) dikeyde ortalanır. Ölçek tek ayardır (§18).
  - **Ayrıntılı sprite için yüksek çözünürlük (karar 9 Aralık 2026):** `SubViewport` dünyayı `Visuals.RENDER_SCALE` katı pikselle çizer ve küçültülerek gösterilir; dünya koordinatları (640×512) değişmez. Sprite'lar kendi boyutundan küçük çizildiği için `Linear + mipmap` filtreyle, harita katmanları tam sayı katla ve `Nearest` filtreyle çizilir.
- **Kamera (kullanıcı kararı, §18):** düşman ordusu büyüdükçe kamera geri çekilir, harita genişler; hiçbir düşman ekran dışında ya da HUD'un altında kalmaz.
  - Kamera, kullanılan şerit sayısına bakar (§2.3). 7 şeride kadar (her yanda 3) görüş normaldir. Daha fazla şerit kullanılınca görüş, en dıştaki şerit ve bir gövde payı sığacak kadar uzaklaşır; en uzak görüş her yanda 5 şerittir (yaklaşık ×0.67).
  - Görüş, ana karakter hizasının sol ucu çevresinde ölçeklenir: ordu solda kalır, alan sağa, yukarı ve aşağı açılır. Üst manzara şeridi görüşün üst kenarında, alt şerit alt kenarında kalır; arada daha çok zemin görünür.
  - Düşmanlar her yakınlıkta görüşün sağ kenarından girer: yaklaşma yolu ekranda uzatılarak çizilir (ana karakterin yanında gerçek ölçek, uzakta daha uzun). Simülasyondaki mesafe, hız ve süre **değişmez**; kamera yalnızca görüntüdür. Fare isabeti ekranda görünen konuma göre hesaplanır.
  - Uzaklaşma hızlı, yakınlaşma yavaştır; en geniş görüş birkaç saniye tutulur (dalga aralarında kamera gidip gelmez). Hasar sayıları ekranda aynı boyda kalır.
- **Pencere ve arayüz katmanı:**
  - `display/window/size/viewport_width = 1280`, `viewport_height = 720`.
  - `stretch/mode = "canvas_items"`, `stretch/aspect = "keep"`.
  - Arayüz bu 1280×720 tabanda, `Linear` filtreyle ve MSDF fontlarla çizilir; her çözünürlükte pürüzsüz görünür.
- **Ölçek:** pencere ölçeklendiğinde dünya, arayüzle birlikte büyür. Tam sayı keskinlik istenirse `Visuals.WORLD_SCALE = 2.0` yapılır (dünya 450×360 görünür, düşmanlar ekran dışından girer). Karar sanat aşamasında yeniden değerlendirilir.
- **Yazı tipi:** arayüz Fredoka (başlık, buton, sayı) ve Nunito (gövde) kullanır; pixel font kullanılmaz. Oyun yalnızca İngilizce olduğundan font alt kümesi yalnızca Basic Latin (ASCII 32–126) ve şu sembolleri içerir: {{X:en_glyphs}}. Türkçe ya da başka dillerin harfleri gerekmez. Yeni bir sembol eklenecekse önce `content.EN_ALLOWED_NON_ASCII`'ye ve font alt kümesine eklenir.
- **v1 metni:** aşağıdaki v1 alıntısındaki pixel arayüz ve pixel font ifadeleri yalnızca dünya katmanı için geçerlidir; arayüz için §12.2.1 geçerlidir.
- **Sahne yerleşimi (dahili piksel):**
  - Ana karakter x = 160'ta durur; ordu formasyonu onun solundadır: 3 sütun × 4 satır (x 22–106), alt satırlar öndedir ve xN / ★ etiketleri her zaman en üstte çizilir.
  - Düşmanlar x = 600'de, yani ana karakterden {{P:spawn_distance_px}} px uzakta doğar (sağ kenardan 40 px içeride, 0.3 sn fade-in ile).
  - Yakın dövüşçüler ana karaktere 30 px, Arka Sıra 200 px kala durur (§3.2).

- **Referans Çözünürlük ve Ölçek:** (Önerilen) 16:9 dahili pixel kanvası (örn. 640×360 veya 480×270), tam sayı ölçekleme (integer scaling) ile 1080p / 1440p / 4K ekranlarda keskin piksel görünümü.
- **Sprite ayrıntısı ve boyutu (karar 9 Aralık 2026: "Detaylı"):** sprite'lar konseptin kendi piksel ızgarasında tutulur (çoğu 100–260 px, en büyükleri ~320 px); oyunda türüne göre sabit bir **yüksekliğe** küçültülerek çizilir (`Visuals.SPRITE_H`, dünya pikseli). Genişlik `Visuals.SPRITE_MAX_ASPECT` ile sınırlanır.
  - Ana karakter 70; LunaMon 30 (karakterin ayağının dibinde durur).
  - Temel Majimon 44; Evolved 54; Fusion 62 (görsel güç sıçraması boyutla da okunur).
  - Ön Sıra ve Arka Sıra 48; Sürü 34; Tank 68; Region Boss 124.
  - Düşman görseli bölgeden gelir: `regions.json` içindeki 5 yaratığın rolü, dalgadaki role eşlenir (dosya adı yaratık adının küçük harfli hâlidir, `Visuals.slug`).
- **3 Katmanlı Harita Yapısı (karar 9 Aralık 2026):** 20 bölgenin her biri üç ayrı görselden oluşur ve üçü de **aynı hızla sola akar**, yatayda kesintisiz tekrarlanır:
  1. **Zemin karosu** (`rNN_ground.png`): yatay ve dikey kesintisiz; savaş alanını doldurur.
  2. **Üst manzara şeridi** (`rNN_top.png`): evler, ağaçlar, kayalar; alt satırları zemine kesintisiz bağlanır.
  3. **Alt ön plan şeridi** (`rNN_front.png`): çit, çalı, taş; zemin kısmı saydamdır ve sprite'ların **üstüne** çizilir. Ordunun en alt sırasının hemen altında başlar (`Visuals.MAP_FRONT_TOP`), böylece hiçbir sprite'ı örtmez.
  - Üç katman tek konseptten üretilir: konsept PixelLab ile gerçek piksele indirilir, `tools/art_maps.py` onu en az farklı dikiş boyunca kesintisiz hâle getirir ve katmanlara böler. Bir harita pikseli `Visuals.MAP_SCALE` dünya pikselidir.
  - **Atmosfer partikülü (dördüncü adım, 9 Aralık 2026'da eklendi):** her bölgenin kendi partikül takımı vardır ve ekranda yavaşça süzülür: köyde yaprak ve polen, Earth bölgelerinde yaprak (yeşil, kuru, sonbahar) ve tohum, kıyıda su damlası ve serpinti, rüzgârlı bölgelerde tüy, rüzgâr izi ve bulut parçası, ateş bölgelerinde kül ve köz, Life bölgelerinde çiçek yaprağı ve polen, Death bölgelerinde kül ve kuru yaprak, Light bölgelerinde altın ışık zerresi, Void bölgelerinde yıldız tozu, yıkık köyde kül, köz ve duman, kalede toz, limanda yağmur, dökümhanede kıvılcım, kül ve duman, başkentte çiçek yaprağı. **Kural (kullanıcı, 9 Aralık 2026):** yalnızca o ortamda gerçekten havada uçuşabilecek şeyler kullanılır (kemik, ruh alevi, konfeti gibi mantıksız parçacıklar yoktur). Partiküller iki katmandır: uzak olanlar gövdelerin arkasında (küçük, soluk), yakın olanlar önünde çizilir. Zemin kayınca onlar da kayar. Görseller PixelLab'te üretilir (`game/art/fx/`, PixelLab klasörü "Majimon 9 - FX"). Sayı VFX ayarına bağlıdır: Full tamamı, Balanced daha azı, Minimal hiç. Partikül yalnızca görüntüdür.
- **Yer gölgesi (karar 9 Aralık 2026):** ana karakterin, LunaMon'un, her Majimon'un ve her düşmanın ayağının altında hafif, yassı bir gölge vardır; gövdeyi zemine bağlar ("havada duruyor" hissini giderir). Gölge gövdeden dardır, iki katmanlıdır (soluk kenar, koyu çekirdek) ve bütün gövdelerden önce çizilir, yani hiçbir sprite'ı örtmez.
- **Kartlar (karar 9 Aralık 2026):** kart görseli çerçeve + resimdir; **üzerindeki bütün yazılar oyundan yazılır** (ad, açıklama, nadirlik; `tr()`). Yazısız konsept kullanılır; konseptteki nadirlik kelimesi plakadan silinir. Üç yazı kutusunun yeri `game/art/cards/layout.json` dosyasındadır (`tools/art_cards.py` bulur).
- **Mouse büyüsü (kullanıcı kararı, §18):** her Mouse vuruşu, ana karakterin elindeki alevden çıkan mavi-mor bir büyüdür: parlak çekirdek ve arkasında incelen iz. Yolu her atışta rastgele bir yana (yukarı ya da aşağı) ve rastgele miktarda kavis çizer; hedefe varınca halka ve kıvılcım bırakır. Tek hedef modunda büyü, hedef yürüse de onu izler (§3.7).
- **Arayüz görselleri:** konsepti olmayan arayüz görselleri (imleç) doğrudan PixelLab'te üretilir, adaylar arasından seçilir ve PixelLab'teki `Majimon 8 - UI` klasöründe saklanır.
- **Okunabilirlik Kuralları:** Zemin paletleri düşük doygunlukta (desaturated), Majimon skilleri ve düşman mermileri yüksek kontrastlı element renklerinde tutulur.

### 13.2. Animasyon ve VFX

- **Ana Karakter:** Yürüyüş döngüsü, Mouse saldırı/komut tepkisi, hasar alma (hit-flash), ölüm, Revive parlama.
- **Majimon (Temel / Evolve / Fusion):** Bekleme/yürüyüş, düz vuruş, skill hazırlığı ve atışı, **Öz Birikimi** (enerji küresi emilimi + zıplama/parlama), x10 hazır halkası, Evolve dönüşüm efekti.
- **Monster & Boss:** Yürüyüş, saldırı, durum efektleri (Burn alevi, Soak mavi ton, Poison yeşil kabarcık, Stun yıldızı, Root sarmaşığı, Mark ışık ikonu, Armor Shred kırık kalkan), ölüm/infaz patlaması.

- **Vuruş ve skill efektleri (karar 9 Aralık 2026):** her sınıfın iki efekti vardır; ikisi de elementine uyar ve canavarın üstünde ya da vurulan alanda oynar.
  - **Vuruş efekti:** temel saldırı canavara değdiği anda (mermi varınca) canavarın üstünde oynar ve canavar yürürken onu izler. İkincil hedeflerde de oynar.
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

- **Görünür ordu:** en fazla **{{P:visible_army_max}} sprite** gösterilir. Fazlası formasyonun arka sırasında "+N" rozetiyle birleştirilir; hasar hesabı tüm türleri kapsar.
- **Formasyon sırası:** Fusion > Evolved > temel; aynı katmanda DPS'e göre.

### 13.3. Müzik ve Ses

- **Müzik Mimarisi:** Her Act için 3–4 farklı ruh halinde döngüsel (loop) chiptune/pixel-orchestral parça (Köy/Huzur, Doğa/Savaş, Karanlık/Void, Kuşatma Şehirleri, Boss Savaşları, Aurelia Capital Finali ve Node Ağacı sakin teması).
- **Öncelikli Ses Efektleri (SFX):**
- Savaş: Mouse tıklama/vuruş, kritik vuruş çınlaması, 8 elementin ayırt edici skill sesleri, Boss uyarı borusu, Execute infaz sesi.
- Ekonomi & UI: MonCoin/NodeCoin toplama sesi, Upgrade satın alma, Öz Birikimi (artan perde / pitch-shift ile tatmin hissi), Evolve dönüşüm akoru, 3'lü Fusion enerji birleşme patlaması, Roguelite kart çevirme (nadirliğe göre yükselen parlaklık).
- **Ses Kirliliği Koruması (Audio Throttling):** Geç oyunda saniyede onlarca vuruş ve yüzlerce ölüm gerçekleşeceği için her ses kanalı için eşzamanlı maksimum çalma limiti (örn. aynı SFX için max 3–4 ses, 40–60 ms bekleme penceresi) ve hafif rastgele perde kaydırması (pitch variance ±%5) uygulanır.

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
  - Haritanın uzaklığı (`world_view.gd::map_zoom`) iki şeyden büyük olanı sığdırır: haritanın bütün şeritleri (max({{P:map_lanes_min}}, bölge), en çok 11; 7 şeride kadar, her yanda 3, görüş normaldir; 10 Aralık 2026 (7)'den beri kapasiteden ayrı) ve doğuş noktası (sağ kenarda). En uzak görüş her yanda 5 şerittir (yaklaşık ×0.67). Sonuç: F1–F50 normal görüş (×1), F51–F70 doğuş noktası sığsın diye çok az uzak (×0.98 / ×0.94), F71–F90 ×0.8, F91'den itibaren (Act 2 ve Endless dahil) en uzak görüş (×0.67).
  - Görüş, ana karakter hizasının sol ucu çevresinde ölçeklenir: ordu solda kalır, alan sağa, yukarı ve aşağı açılır. Üst manzara şeridi görüşün üst kenarında, alt şerit alt kenarında kalır; arada daha çok zemin görünür.
  - Düşmanlar her yakınlıkta görüşün sağ kenarından girer: yaklaşma yolu ekranda uzatılarak çizilir (ana karakterin yanında gerçek ölçek, uzakta daha uzun). Simülasyondaki mesafe, hız ve süre **değişmez**; kamera yalnızca görüntüdür. Fare isabeti ekranda görünen konuma göre hesaplanır.
  - Hasar sayıları ekranda aynı boyda kalır.
- **Pencere ve arayüz katmanı:**
  - `display/window/size/viewport_width = 1280`, `viewport_height = 720`.
  - `stretch/mode = "canvas_items"`, `stretch/aspect = "keep"`.
  - Arayüz bu 1280×720 tabanda, `Linear` filtreyle ve MSDF fontlarla çizilir; her çözünürlükte pürüzsüz görünür.
- **Ölçek:** pencere ölçeklendiğinde dünya, arayüzle birlikte büyür. Tam sayı keskinlik istenirse `Visuals.WORLD_SCALE = 2.0` yapılır (dünya 450×360 görünür, düşmanlar ekran dışından girer). Karar sanat aşamasında yeniden değerlendirilir.
- **Yazı tipi:** arayüz Fredoka (başlık, buton, sayı) ve Nunito (gövde) kullanır; pixel font kullanılmaz. Oyun yalnızca İngilizce olduğundan font alt kümesi yalnızca Basic Latin (ASCII 32–126) ve şu sembolleri içerir: {{X:en_glyphs}}. Türkçe ya da başka dillerin harfleri gerekmez. Yeni bir sembol eklenecekse önce `content.EN_ALLOWED_NON_ASCII`'ye ve font alt kümesine eklenir.
- **v1 metni:** aşağıdaki v1 alıntısındaki pixel arayüz ve pixel font ifadeleri yalnızca dünya katmanı için geçerlidir; arayüz için §12.2.1 geçerlidir.
- **Sahne yerleşimi (dahili piksel):**
  - Ana karakter x = 160'ta durur; ordu formasyonu onun solundadır: 3 sütun × 4 satır (x 22–106), alt satırlar öndedir; gövdelerin altında sayaç ya da ★ etiketi yoktur (Round 49, Round 56 E). Her sınıf (ve her Fusion) tek gövdedir ve geldiği yuvada kalır (§13.2).
  - Düşmanlar görüşün sağ kenarından 40 px içeride, ana karakterden haritanın doğuş mesafesi kadar uzakta (`Formulas.map_spawn_distance`, {{P:map_spawn_base_px}}–{{P:map_spawn_max_px}} px; §2.3) doğar (0.3 sn fade-in ile).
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

- **Görünür ordu (karar 9 Aralık 2026):** oyuncunun sahip olduğu **her sınıf sahnede görünür**. Bir sınıf tek gövdedir: Evolved formu varsa o çizilir, yoksa temel form (etiket yok). Her Fusion ayrı bir gövdedir ve parçaları Evolved olarak yanında kalır (Round 56 E). Böylece 9 sınıf ve Fusion'lar {{P:visible_army_max}} yuvaya sığar; daha fazlası olursa en zayıf gövdenin yerini daha güçlü gelen alır, kalanlar "+N" rozetinde toplanır. Hasar hesabı bütün formları kapsar.
- **Sabit yer:** bir gövde sahneye geldiği yuvada kalır; yeni bir sınıf ya da form gelince kimse yer değiştirmez (yuvalar geliş sırasıyla, ana karaktere en yakın sütundan dolar). Boşalan yuva sıradaki yeni gelene verilir.
- **Temel saldırıda ışın / mermi yok (karar 9 Aralık 2026):** Majimon'ların temel saldırısında hedefe uçan ışın çizilmez; saldırıyı Majimon'un saldırı klibi ve canavarın üstündeki vuruş efekti gösterir.
- **Yetenek büyü gibi atılır (14 Aralık 2026 (2), kullanıcı isteği, MC Round 27):** Majimon yeteneğini kahramanın büyüsü gibi atar: sınıf renginde parlayan bir büyü kavisli yoldan {{P:skill_cast_s}} sn'de hedefe uçar, hasar, alan ve skill efekti büyü varınca gelir (`Army.casting`, `world_view.gd::_draw_casts`; sim yeteneği anında sayar).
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

{{T:sfx}}

#### 13.3.4. Müzik: bölgelere göre örnek parçalar

Her element bölgesinin kendi parçası vardır; Act 2'de aynı elementin bölgesi aynı parçayı çalar, nötr bölgeler (köy, yıkık köy, sınır kalesi, başkent) kendi temalarını alır. Ana Menü ve ara sahneler başlık temasını, Node ağacı, Özet ve Rebirth ekranları sakin temayı, Boss savaşları Boss temasını çalar. Endless'ta bölgeler döngüsel olduğu için parçalar da döner.

{{T:music}}

- **Döngü:** her parça PixelLab'in döngü üretimiyle (make_music_loop) bir giriş + kesintisiz dönen bir gövde olarak yapılır; dosya döngü sonunda örnek hassasiyetinde kesilir, oyun döngü başına atlar (giriş bir kez çalar).
- **Geçiş:** 1,6 sn çapraz geçiş; 90 sn içinde dönülen parça kaldığı yerden sürer (Boss'tan bölgeye dönüş). Run bitince çalan parça Özet ekranına kadar sürer.
- **Yükseklik:** parçalar ortalama RMS'e göre eşitlenir, sonra tablodaki düzey eklenir (savaş parçaları −3…−4 dB).

#### 13.3.5. Üretim ve seçim

- Sesler ve müzikler **PixelLab** ile üretilir (ses efekti, müzik, döngü; hesabın kütüphanesine kaydedilir). Tarifler `tools/audio.json`, hat `tools/audio_import.py` (make → fetch → pick → process), ham dosyalar `tools/audio_raw/`, oyundaki dosyalar `game/audio/` (üretilir, elle düzenlenmez).
- İşleme yerelde yapılır: mono, baş kırpma, yumuşak son, yükseklik eşitleme (efektler), döngü kesimi ve yükseklik ölçümü (müzik).
- **Seçim ölçümle yapılır:** müzikte iki denemeden süresi hedefe yakın, sessiz boşluğu olmayan ve yüksekliği dengeli olan; döngüde iki denemeden dikişi (döngü sonu ile başının yükseklik ve tını farkı) en pürüzsüz olan seçilir. Beğenilmeyen ses `audio_import.py redo <ad>` ile yeniden üretilir.
- **Ayarlar:** Master, Music ve Sound Effects kaydırıcıları (§12.3) bus düzeylerini değiştirir.

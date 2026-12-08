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
- **Yazı tipi:** arayüz Fredoka (başlık, buton, sayı) ve Nunito (gövde) kullanır; pixel font kullanılmaz. Oyun yalnızca İngilizce olduğundan font alt kümesi yalnızca Basic Latin (ASCII 32–126) ve şu sembolleri içerir: {{X:en_glyphs}}. Türkçe ya da başka dillerin harfleri gerekmez. Yeni bir sembol eklenecekse önce `content.EN_ALLOWED_NON_ASCII`'ye ve font alt kümesine eklenir.
- **v1 metni:** aşağıdaki v1 alıntısındaki pixel arayüz ve pixel font ifadeleri yalnızca dünya katmanı için geçerlidir; arayüz için §12.2.1 geçerlidir.
- **Sahne yerleşimi (dahili piksel):**
  - Ana karakter x = 160'ta durur; ordu formasyonu onun solundadır (x 24–150).
  - Düşmanlar x = 600'de, yani ana karakterden {{P:spawn_distance_px}} px uzakta doğar (sağ kenardan 40 px içeride, 0.3 sn fade-in ile).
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

- **Görünür ordu:** en fazla **{{P:visible_army_max}} sprite** gösterilir. Fazlası formasyonun arka sırasında "+N" rozetiyle birleştirilir; hasar hesabı tüm türleri kapsar.
- **Formasyon sırası:** Fusion > Evolved > temel; aynı katmanda DPS'e göre.

### 13.3. Müzik ve Ses

- **Müzik Mimarisi:** Her Act için 3–4 farklı ruh halinde döngüsel (loop) chiptune/pixel-orchestral parça (Köy/Huzur, Doğa/Savaş, Karanlık/Void, Kuşatma Şehirleri, Boss Savaşları, Aurelia Capital Finali ve Node Ağacı sakin teması).
- **Öncelikli Ses Efektleri (SFX):**
- Savaş: Mouse tıklama/vuruş, kritik vuruş çınlaması, 8 elementin ayırt edici skill sesleri, Boss uyarı borusu, Execute infaz sesi.
- Ekonomi & UI: MonCoin/NodeCoin toplama sesi, Upgrade satın alma, Öz Birikimi (artan perde / pitch-shift ile tatmin hissi), Evolve dönüşüm akoru, 3'lü Fusion enerji birleşme patlaması, Roguelite kart çevirme (nadirliğe göre yükselen parlaklık).
- **Ses Kirliliği Koruması (Audio Throttling):** Geç oyunda saniyede onlarca vuruş ve yüzlerce ölüm gerçekleşeceği için her ses kanalı için eşzamanlı maksimum çalma limiti (örn. aynı SFX için max 3–4 ses, 40–60 ms bekleme penceresi) ve hafif rastgele perde kaydırması (pitch variance ±%5) uygulanır.

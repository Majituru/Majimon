## 13. Görsel Sanat Yönü ve Ses Tasarımı

> **Üretim notu: önce basit şekiller, sanat sonra (kullanıcı kararı, 2026-12-07).** Oyun önce **yer tutucu görsellerle** yapılır. Her element bir renktir; her düşman rolü bir şekildir (Ön Sıra kare, Tank büyük kare, Arka Sıra üçgen, Sürü küçük daireler, Boss büyük şekil). Pixel art ve sprite'lar oynanış kesinleşince eklenir.
> - **Yapı buna göre kurulur:** her yaratığın, ana karakterin, merminin ve bölge arka planının görseli **veriden gelen bir yoldan** yüklenir. Dosya yoksa aynı boyutta renkli bir şekil çizilir. Çizimler geldikçe kod değişmeden yerlerine geçer.
> - Çarpışma ve hedefleme boyutları görselden bağımsızdır; sprite değişince oynanış değişmez.
> - **Sıra:** (1) Act 1 basit şekillerle oynanır ve dengelenir. (2) Stil denemesi: ana karakter, 1–2 sınıf, bir bölgenin 5 düşmanı ve 1 Boss çizilir; boyut, palet ve okunabilirlik kilitlenir. (3) Kalan yaratıklar bölge bölge üretilir (5 rol için temel gövde + bölgeye göre renk ve aksesuar farkı). (4) Haritalar ve arka planlar en son yapılır.

### 13.1. 2D Pixel Art Standartları

**Karar:** pixel art yalnızca **dünya katmanı** içindir (karakterler, düşmanlar, mermiler, VFX, arka plan). Arayüz ayrı katmanda tam çözünürlükte ve modern çizilir (§12.2.1, karar 7 Aralık 2026).

- **Dünya katmanı:** dahili kanvas **640×360**. Bir `SubViewport` (640×360) içinde çizilir ve `SubViewportContainer` ile ×2 büyütülür (`stretch = true`, `stretch_shrink = 2`).
  - SubViewport'ta doku filtresi `Nearest`; kamera ve sprite konumları tam piksele yuvarlanır (`snap_2d_transforms_to_pixel = true`).
- **Pencere ve arayüz katmanı:**
  - `display/window/size/viewport_width = 1280`, `viewport_height = 720`.
  - `stretch/mode = "canvas_items"`, `stretch/aspect = "keep"`.
  - Arayüz bu 1280×720 tabanda, `Linear` filtreyle ve MSDF fontlarla çizilir; her çözünürlükte pürüzsüz görünür.
- **Ölçek:** 1280×720'de dünya ×2, 1920×1080'de ×3, 2560×1440'ta ×4, 3840×2160'ta ×6 olur; standart ekranlarda pixel art keskin kalır. Steam Deck'te (1280×800) ×2 ölçeklenir ve üst/alt 40 px bant kalır.
- **Yazı tipi:** arayüz Fredoka (başlık, buton, sayı) ve Nunito (gövde) kullanır; pixel font kullanılmaz. Oyun yalnızca İngilizce olduğundan font alt kümesi yalnızca Basic Latin (ASCII 32–126) ve şu sembolleri içerir: {{X:en_glyphs}}. Türkçe ya da başka dillerin harfleri gerekmez. Yeni bir sembol eklenecekse önce `content.EN_ALLOWED_NON_ASCII`'ye ve font alt kümesine eklenir.
- **v1 metni:** aşağıdaki v1 alıntısındaki pixel arayüz ve pixel font ifadeleri yalnızca dünya katmanı için geçerlidir; arayüz için §12.2.1 geçerlidir.
- **Sahne yerleşimi (dahili piksel):**
  - Ana karakter x = 160'ta durur; ordu formasyonu onun solundadır (x 24–150).
  - Düşmanlar x = 600'de, yani ana karakterden {{P:spawn_distance_px}} px uzakta doğar (sağ kenardan 40 px içeride, 0.3 sn fade-in ile).
  - Yakın dövüşçüler ana karaktere 30 px, Arka Sıra 200 px kala durur (§3.2).

{{V1:11.1. 2D Pixel Art Standartları|11.2. Animasyon Durum Listesi ve VFX Hiyerarşisi}}

### 13.2. Animasyon ve VFX

{{V1:11.2. Animasyon Durum Listesi ve VFX Hiyerarşisi|11.3. Müzik ve Ses Tasarımı (Audio Direction)}}

**Sahne yoğunluğu testi:** "her türden tek büyük sprite" kuralı toplam tür sayısını sınırlamaz. Ordu 9 temel + 9 Evolved + 28 Fusion türüne kadar çıkabilir.

- **Görünür ordu:** en fazla **12 sprite** gösterilir. Fazlası formasyonun arka sırasında "+N" rozetiyle birleştirilir; hasar hesabı tüm türleri kapsar.
- **Formasyon sırası:** Fusion > Evolved > temel; aynı katmanda DPS'e göre.

### 13.3. Müzik ve Ses

{{V1:11.3. Müzik ve Ses Tasarımı (Audio Direction)|12. Teknik Mimari, Kayıt (Save) Sistemi ve Steam Entegrasyonu}}

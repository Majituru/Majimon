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

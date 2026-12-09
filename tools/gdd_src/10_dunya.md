## 10. Dünya, 20 Bölge ve Bestiary

### 10.1. Element Avantaj Döngüsü

8 elementin ve NajiMon'un tamamı her bölgede anlamlı olsun diye iki temiz döngü uygulanır. Bölge avantajı tek bir sınıfla tüm oyunu geçmeyecek kadar dengeli, ancak element etkileşimini hissettirecek düzeyde ufak bir hasar/verim bonusu sağlar:

- **Doğa Döngüsü:** Fire > Earth (Grass) > Air > Water > Fire
- **Zıt Çiftler:** Life ↔ Death ve Light ↔ Void (birbirlerinin bölgelerinde avantajlı)
- **Nötr Bölgeler (Köy / Şehir / Başkent):** NajiMon ve NovajiMon ufak bonus alır.

**Sayısal kural:** avantajlı element ailesi o bölgede **+%{{X:region_adv_pct}}** hasar alır; bonus her {{P:region_advantage_tier}} bölgede +%{{X:region_adv_step_pct}} büyür (§3.7, tablo §2.6). İlerleyen bölgelerde doğru elementi getirmeyen build geride kalır. Aile şunları kapsar: temel form, Evolved form ve o elementi içeren Fusion'lar. Bonus sınıf çarpanına (`CM`) eklenir. Fusion'da iki element de avantajlı olsa bile **bir kez** uygulanır (§4.5). Nötr bölgelerde avantaj NajiMon/NovajiMon'a gider.

### 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`)

{{T:regions}}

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

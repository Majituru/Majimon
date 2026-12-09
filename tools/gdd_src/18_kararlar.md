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
| Sürekli alım (8 Aralık 2026) | Oyuncu oyunun her anında bir şeyler yapmalıdır: 2–3 dakika boyunca hiçbir şey satın almadan ya da Upgrade yapmadan kalmamalıdır. Ölçüt `idle_seconds_max`; `tools/playtest.py` ve `sim_report.py` ölçer (§16.2, §16.8). |
| Oyuncu tipi testi (8 Aralık 2026) | Denge, yalnızca en iyi oynayan sim oyuncusuyla değil, bilmeden / mantıksız Node alan oyuncu tipleriyle de sınanır; mantıksız çıkan sonuç düzeltilir (§16.8). |
| Görsel üretimi (9 Aralık 2026) | Kullanıcının yüklediği PNG'lerin hepsi konsept görseldir. Oyuna giren her görsel önce PixelLab ile pixel art'a çevrilir, sonra oyuna alınır (§13). `-Q` dosyaları yalnızca stil örneğidir; temel Majimon'lar da yeniden üretilir. |
| Üretim sırası ve sınırı (9 Aralık 2026) | Üretim hakkı sınırlı olduğu için sıra: ana karakter, LunaMon, temel ve Evolved Majimon → Act 1 haritaları → Act 1 yaratıkları → kartlar → Fusion Majimon → Act 2 yaratıkları → Act 2 haritaları. Şimdilik yalnızca oyunda görünen yön üretilir; koşu ve saldırı animasyonları sonra yapılır. |
| Sprite ayrıntısı (9 Aralık 2026) | "Detaylı" seçildi: sprite'lar eski 32–96 px ölçüleri yerine ayrıntılı (100 px ve üstü) üretilir; boyut tablosu §13.1'de. |
| Harita katmanları (9 Aralık 2026) | Her bölge üç ayrı görseldir: yatayda kesintisiz zemin, üst manzara şeridi, saydam alt ön plan şeridi; hepsi sola akar. Atmosfer partikülleri sonra eklenir (§13.1). |
| Kart yazıları (9 Aralık 2026) | Kartlarda yazısız tasarım kullanılır; kart adı ve içeriği Godot'tan yazılır. Yazılı tasarımlar yalnızca hangi görselin hangi karta ait olduğunu göstermek içindir (§13.1). |
| PixelLab kütüphanesi (9 Aralık 2026) | Üretilen bütün karakterler, haritalar ve kartlar PixelLab sitesinde de görünmelidir: ileride başka yerde kullanmak ve sprite'ları PixelLab'te üretmek için (§13). |
| Bakış yönü (9 Aralık 2026) | Konseptlerde kimi sağa kimi sola bakar; oyunda herkes koştuğu ya da saldırdığı yöne bakar. Her sprite kullanılmadan önce yönü denetlenir (§13). |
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
| Bölge avantajı | +%{{X:region_adv_pct}}, her {{P:region_advantage_tier}} bölgede +%{{X:region_adv_step_pct}}; Fusion'a bir kez | Çift elementli Fusion'ın avantajı ikiye katlamaması için. Büyüyen bonus, ileride doğru elementle gelmeyi (build) zorunlu kılar (Denge v3). |
| Stamina ayrıntıları (Denge v3) | Tüketim F21'den sonra da her bölgede ×{{P:stamina_drain_growth}} büyür; Blitz ve Boss savaşı Stamina harcamaz; Boss kesimi ve Boss Pass Stamina'yı doldurur; F{{P:stamina_step_from_boss}}'den itibaren kesilen her Region Boss Max Stamina'yı ×{{P:stamina_step_mult}} yapar (Rekor Boss basamağı; Rebirth çarpanı yok, Denge v3.1); tüketim azaltma tabanı ×{{P:stamina_drain_min_mult}} | Kullanıcının "F10'da neredeyse sınırsız, F11'de yine zor" ritmi her bölgede tekrar etsin: her bölge kendi Endurance Node'unu ister. Boss'ta tüketim olmaması "Boss'la canı sayesinde savaşır" isteğinin karşılığıdır. Blitz'in ücretsiz olması tırmanışı ≤ 5 dk tutar. |
| Tam sayı yöntemi (Denge v3) | Ağırlıklı yuvarlama: 5.4 → %60 5, %40 6; en az 1. Havuzlar en yakın tam sayı; DoT ve yenilenme birikimli; {{P:coin_round_below}} altındaki fiyatlar tam sayı | Beklenen değer korunur, böylece simülatör ve formüller aynı kalır; yüzde bonusları küçük sayılarda da hissedilir (hep aşağı yuvarlama +%20'yi yok ederdi). |
| Düşük sayılı oyun başı (Denge v3) | Mouse tabanı {{P:mouse_base_damage}}, F1 düşmanı {{X:f1_enemy_hp}} can / {{X:f1_enemy_dmg}} hasar; ilk Node'lar düz bonus (+1 hasar, +5 can, +8 Stamina) | Küçük tam sayılar okunur ve her +1 hissedilir (Nodebuster yaklaşımı); yüzde çarpanları sayılar büyüyünce gelir. |
| Boss başına run (Denge v3; kullanıcı 8 Aralık 2026'da "şimdilik böyle kalsın" dedi) | "Normal Boss ≤ 3 run" ölçütü kaldırıldı: Act 1'de normal Boss ortalama ~{{X:act1_boss_runs}} run, ama run medyanı ~{{X:act1_run_len}} dk | Stamina run'ları kısalttığı için aynı sürede daha çok run oynanır; Boss başına süre benzer kalır. Kullanıcı daha az run isterse `COST_FRACTION` ve Stamina Node değerleri ayarlanır. |
| Ölü zamanlar (Denge v3) | Dalga arası {{P:wave_gap_s}} sn, kat geçişi {{P:floor_transition_s}} sn, Cruise taban uzunluğu kısaldı, düşmanlar ~%25 hızlı | Stamina saniyeyle harcandığı için bekleme süreleri oyuncuya ceza gibi gelmesin. |
| Crown bonusu (Denge v3.1) | Crown {{P:crown_ascension}} Ascension seviyesi verir; Ascension düşmanı F{{P:endless_enemy_floor_min}} statlarına kadar geri çeker (F{{P:endless_enemy_floor_min}} üstündeki Act 2 katları dahil). Stamina'da ek Crown basamağı yok. | Önceki dengede ilk Endless Boss'u duvar olmasın diye Stamina bütçesi büyütülmüştü; bu, ilk Endless run'ını 2 saatlik bir sürünmeye çeviriyordu. Yeni kuralla ilk Endless run'ı ~{{X:endless_first_run_min}} dk sürer. |
| Yumuşak Upgrade tavanı (Denge v3.1) | Tavan alımı durdurmaz; tavanın üstündeki n. seviye ×{{P:upgrade_overcap_growth}}^n pahalıdır (§5.2) | Kullanıcı kuralı "oyuncu 2–3 dk boyunca hiçbir şey satın almadan kalmamalı". Sert tavanda Act 2'de toplam ~4.6 saat alımsız geçiyordu (oyuncu tipi testi, §16.8). |
| Stamina basamağı (Denge v3.1) | Max Stamina çarpanı Rebirth sayısına değil Rekor Boss'a bağlıdır; çarpan tüketim artışına eşittir (×{{P:stamina_step_mult}}) | Rebirth çarpanıyla Stamina Act 2'de hiç bitmiyor, run'lar güç yetmediği yerde 20–70 dakika sürünüyordu. Yeni kuralla Act 2 run'larının çoğu Stamina ile biter; en uzun run {{X:run_max_min}} dk. |
| Blitz hızı (Denge v3.1) | Ezici güçle düşen kat {{P:blitz_overrun_floor_s}} sn, Blitz kat geçişi {{P:blitz_floor_transition_s}} sn | Endless'ta F900'e yeniden tırmanış 8 dakikayı buluyordu; medyan ~{{X:endless_reclimb}} dk'ya indi. |
| Özet ekranı önerisi (Denge v3.1) | Run Stamina ile bittiyse Endurance, ölümle bittiyse Vitality / Attack Node'ları önerilir | Oyuncu tipi testinde Stamina dalına hiç dokunmayan oyuncu F1'de kalıyor; oyun nedenini söylemeli. |
| Kayıt klasörü (kullanıcı onayı, 8 Aralık 2026) | `use_custom_user_dir`: kayıtlar `%APPDATA%/Majimon` (macOS `~/Library/Application Support/Majimon`) altındadır | Steam Auto-Cloud kuralı Godot'un genel klasörüne değil oyunun kendi klasörüne yazılır. |
| Geliştirici test profilleri (kullanıcı kararı, 8 Aralık 2026) | F12 menüsünden yüklenen test profili hiçbir zaman kaydedilmez; oyun yeniden açılınca oyuncunun kendi kaydı döner | Test profili oyuncunun yuvasının üstüne yazılmasın. |
| Sim: Sovereign's Decree (8 Aralık 2026) | Kartın `sim_value` yaklaşımı kaldırıldı; simülasyon yalnızca gerçek mekaniği (yıldız başına çarpan) uygular | Kart simülasyonda iki kez sayılıyordu; oyun zaten yalnızca gerçek mekaniği uyguluyordu. |
| İlk run garantisi | İlk run en az Root fiyatı kadar NodeCoin verir | Hiç tıklamayan oyuncu da Node ağacını açabilsin. |
| Respec | Ücretsiz, yalnızca run'lar arasında | Run içi durum belirsizliği oluşmaz. |
| Fusion ücreti | 20 × MonCoinBase(F), çarpansız | Gerçek düşüme bağlanınca Endless F999 süresi 12.75 sa → 40+ sa oldu. Fusion'ın asıl bedeli yıldızlardır. |
| Prolog | Yalnızca ara sahne; ilk run sıradan bir run'dır ve Stamina ile ~20 sn'de biter (8 Aralık 2026 kullanıcı kararı; önceki "2 kesimde biten senaryolu run" kaldırıldı) | Stamina ilk run'ı kendiliğinden kısa tutar; ayrı bir senaryo durumuna gerek kalmaz. |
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
| Pixel art çevirme yöntemi | PixelLab `unzoom_image`: konseptin kendi piksel ızgarası bulunur ve görsel o ızgaraya indirilir (uygulama) | Konsepte en sadık sonuç ve görsel başına 0.1 üretim hakkı; yeniden çizen araçlar ayrıntıyı değiştiriyor ve 1–20 hak harcıyor. Kötü çıkan tek tek görseller için öbür araçlar yedekte (§13). |
| PixelLab'te bölüm seçimi | Yaratık ve karakterler **Objects** (tek yönlü nesne), bölgeler **Maps**, katmanlar ve kartlar **Creator galerisi** (uygulama) | PixelLab'te bir Character 4 ya da 8 yön ister; tek yönlü görselden Character yapmak öbür yönleri ürettirir (yaratık başına 5–25 hak) ve "şimdilik tek yön" kararına aykırıdır. Nesneler `animate_object` ile tek yönde canlandırılır. Hazır görsel UI varlığı olarak içe aktarılamaz; kartlar galeridedir. 256 px'i aşan 9 sprite nesne sınırına sığmadığı için galeridedir. |
| Dünya çözünürlüğü | Dünya `Visuals.RENDER_SCALE` (2) katı pikselle çizilir; sprite'lar `Linear + mipmap`, harita `Nearest` (uygulama) | Ayrıntılı sprite'lar 640 px'lik dünyada eziliyordu; koordinatlar ve oynanış değişmedi (§13.1). |
| Alt ön plan şeridinin yeri | Şerit ordunun en alt sırasının altında başlar; büyük kısmı alt HUD panelinin arkasında kalır (uygulama) | Şerit sprite'ların üstüne çizildiği için daha yukarıda orduyu örtüyordu. HUD ya da şerit yeri sanat cilasında yeniden değerlendirilir. |
| Kartlardaki nadirlik yazısı | Konseptteki nadirlik kelimesi silinir, oyundan yazılır (uygulama) | Düşük çözünürlüklü kartlarda gömülü yazı okunmuyordu; oyun metni tek kaynaktan (`tr()`) gelir. |

### 18.3. Denge v3'ün Araştırma Dayanağı (8 Aralık 2026)

Kullanıcının isteğiyle benzer oyunların run uzunluğunu ve oyun başı sayılarını nasıl kurduğu incelendi:

| Oyun / kaynak | Mekanik | Majimon'daki karşılığı |
|---|---|---|
| Nodebuster | Can sürekli azalır; run saniyelerle başlar, Node'larla uzar. Yükseltmeler küçük düz tam sayılardır (+1 hasar). Oyun 3–5 saat sürer. | Stamina run saati; ilk Node'lar düz +1 / +5 / +8; ilk fiyatlar 1–2 NC. |
| A Game About Digging A Hole | Pil (batarya) run'ı sınırlar; derine inmek için pil yükseltmesi gerekir. | Endurance Node'ları: her bölge kendi Stamina yatırımını ister. |
| To The Core | Yakıt biter, üs'e dönülür, kalıcı yükseltme alınır. | Stamina 0 → Özet → Node ağacı → Revive. |
| The Math of Idle Games (Pecorella) | Üstel fiyat, koşu içi açık, kalıcı güçle kapanan fark. | Node fiyatı = run gelirinin sabit payı; kat başına büyüme oranları (§5.5). |
| Enerji / stamina tasarımı yazıları | Bütçe oyuncuyu karar vermeye iter; bedelsiz anlar (ödül, dolum) ritim verir. | Boss'ta ve Blitz'te tüketim yok; Boss kesimi Stamina'yı doldurur. |

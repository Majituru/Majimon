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

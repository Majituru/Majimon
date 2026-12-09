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
| Mouse: önce tek hedef, sonra alan (9 Aralık 2026) | Oyun başında Mouse yalnızca imlecin altındaki düşmana vurur. İlk Mouse alanı bonusuyla (Blast Radius, Wide Sweep…) vuruş alana döner (§3.7). |
| Mouse büyüsü (9 Aralık 2026) | Her Mouse vuruşunda ana karakterden vurulan noktaya hızlı bir büyü gider; dümdüz değil, rastgele yukarıdan ya da aşağıdan kavisli (§3.7, §13.1). |
| Mouse tıklamaları (9 Aralık 2026) | Hızlı çift tıklamada ikinci tıklama sonradan kendiliğinden vurmamalı; vuruş, sprite'ın göründüğü yere tam isabet etmeli (§3.7). |
| Sürü ayrı noktalardan gelir (9 Aralık 2026) | Sürü üyeleri dip dibe gelmez; her biri ayrı noktadan gelir, tek vuruş hepsini düşürmez (§2.3). |
| Genişleyen görüş (9 Aralık 2026) | Düşman ordusu büyüdükçe harita genişler ve kamera uzaklaşır; ordu hiçbir zaman ekran dışına ya da kenarlara taşmaz (§13.1). |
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
| Tıklama belleği | Bekleme bitmeden yapılan tıklama {{P:mouse_click_buffer_s}} sn saklanır, sonra yok sayılır; vuruş hızı ({{P:mouse_strike_rate}}/sn) değişmedi (uygulama) | Eskiden tıklama süresiz saklanıyor ve yarım saniye sonra, hatta bir sonraki dalgada "kendiliğinden" vuruyordu. Hızı artırmak dengeyi bozardı; kısa bellek hem geç vuruşu önler hem de ritmi tam tutturamayan tıklamayı affeder. |
| Büyünün uçuş süresi | {{P:mouse_bolt_s}} sn; hasar büyü varınca işlenir, bekleme atışta başlar (uygulama) | Görsel ile hasar aynı anda olur. Vuruş hızı aynı kaldığı için DPS değişmez; simülatör sürekli DPS kullandığı için etkilenmez. |
| İsabet ölçüsü | Düşmanın isabet yarıçapı = sprite yüksekliğinin yarısı (`Visuals.SPRITE_H`, role göre sabit) (uygulama) | Eski ölçü yer tutucu şeklin 9–26 px yarıçapıydı; 48–124 px'lik sprite'ların kenarına tıklamak ıskalıyordu. Ölçü yine görsel dosyasından bağımsızdır. |
| Alan vuruşunun gövde payı | Alan vuruşu, çemberi gövdenin isabet yarıçapının %35'i kadar aşan düşmanlara da işler (uygulama) | Simülatördeki "alan başına ek hedef" eşdeğerine yakın sonuç verir; komşu şeritteki düşman ancak alan büyüyünce yakalanır. |
| Kamera yalnızca görüntüdür | Kamera uzaklaşınca yaklaşma yolu ekranda uzatılır; simülasyon mesafesi ve süresi değişmez (uygulama) | Doğuş mesafesini gerçekten büyütmek dalga süresini ve Stamina tüketimini değiştirirdi. |
| Blitz'te görüş | Ordunun bir anda erittiği (Overrun) Blitz katlarında kamera uzaklaşmaz; eritilemeyen Blitz katında kalabalık 11 şeridi kullanır ve kamera en uzak görüşe çekilir (uygulama) | Overrun'da kalabalık görünmeden düşer, uzaklaşmak yalnızca orduyu küçültürdü. Eritilemeyen katta sürünün tamamı görünmelidir. |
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
| Efekt üretimi | 18 efekt (sınıf başına vuruş + skill) PixelLab VFX aracıyla kuruldu, "My effects"e kaydedildi (uygulama) | Araç ücretsizdir (üretim hakkı harcamaz), efektler hesapta görünür ve kaydırıcılarla yeniden ayarlanabilir. |
| Efekt kuralları | Vuruş efekti canavarı izler, skill efekti alanda kalır; Evolved / Fusion ve Boss'ta bir boy büyük; Evolved skill'i aynı efektin büyüğünü kullanır (uygulama) | Hangi canavarın vurulduğu ve hangi alanın etkilendiği okunur; 36 ayrı efekt yerine 18 efekt yeterlidir. |
| Node karosu ayrıntıları | Fiyat karonun altında yazar (alınabilirse renkli, yetmiyorsa kırmızı); seviye çubuğu; ok / onay balonu; nabız parıltısı (uygulama) | Renk tek başına yetmez: durum hem renkle hem işaretle hem yazıyla anlatılır. |
| Alım parlaması | Oyuncunun kendi alımında satır bir an parlar (uygulama) | Alımın işlendiği görülür; otomatik alımda ekran titremez. |
| Canavar animasyon seti | Normal canavar: Walk, Attack, Death. Region Boss: Idle, Walk, Attack, Skill, Death (uygulama) | Canavar ya yürür ya vurur; durma ve hasar alma klibi gerekmez (hasar parlaması kodla). Ölüm en sık görülen an olduğu için klibi vardır. Boss sahnede uzun kalır ve yetenek kullanır. |
| Canavar ölümü | Yere yıkılır, parçacıklara dağılıp kaybolur; vuruş efekti çizilmez (uygulama) | Klip bitince gövde kendiliğinden kaybolur, ayrı silme efekti gerekmez. |
| Ölüm klibinin ilk üç karesi oyuna girmez | Oyundaki ölüm, yıkılmanın başladığı kareden başlar (`UNIT_DEATH_FROM`) (uygulama) | İlk kare duran pozdur; sonraki ikisinde çoğu klipte tuvalden taşan, kenarı kesik bir vuruş izi vardır. Öldüren darbe zaten oyundaki mermi ya da büyüdür. Kareler PixelLab'te durur; sabit değişirse geri gelir. |
| Canavar adımı yola, saldırısı vuruş sayacına bağlı | Yürüme karesi katedilen mesafeden, saldırı karesi vuruş sayacından okunur; canavar için ayrı animasyon durumu tutulmaz (uygulama) | Ayak zeminde kaymaz; yavaşlatma, kök ve sersemletme kendiliğinden görünür; hasar tam vuruş karesinde işlenir. |
| Ordu ana karakterin temposunu izler | Majimon'lar ve LunaMon ana karakterle birlikte durur, yürür, koşar; saldırı klibi atışla başlar (uygulama) | Ordu ana karakterin yanında yürüyen tek bir gruptur; ayrı tempo tutarsız görünür. |
| Animasyon sayfaları arka planda yüklenir | Sayfa hazır olana dek tek kare çizilir; geride kalan bölgenin canavar sayfaları bellekten atılır (uygulama) | Yeni bölgeye girerken takılma olmaz; 263 sayfanın hepsi bellekte tutulmaz. |
| Majimon koşusu | Koşu klibi duran poza dönmez, döngüde kalır; öteki klipler duran pozda biter (uygulama) | Duran poza dönen koşu, her turda duraklıyor gibi görünüyordu. |
| Atmosfer partikül takımları | 20 bölgeye 14 takım (leaves, forest, spray, wind, embers, petals, ash, motes, stardust, smoke, dust, rain, forge, blossoms); 56 sprite tek PixelLab üretimiyle (32 px, 64 aday, 10 hak) yapıldı (uygulama) | Bölgenin elementini bir bakışta okutur; tek üretim hakları korur. Sayılar az tutuldu, savaşı örtmesin. |
| Gölge biçimi | Yassı elips, gövde genişliğinin ~%78'i, iki katman, açıklık %24 (uygulama) | Pixel art top-down oyunlarda alışılmış "blob" gölge; zemini karartmadan gövdeyi yere bağlar. |
| Harita akışı ve tempo | Savaşta zemin durur ve karakter durur; dalga arası yürüyüş, kat geçişi ve eritilen Blitz katı koşu; harita bu tempoyla akar (uygulama) | Eski sürekli yavaş akışta duran karakterin ayakları kayıyordu. Tek sabitle (`PACE_*`) geri alınabilir. |
| Hasar geri bildirimi | Her vuruşta sprite kısa kırmızı parlar; yüz buruşturma klibi en çok ~1,4 sn'de bir oynar ve büyü atmayı kesmez (uygulama) | Sürekli hasar alan karakter sürekli aynı klibi oynamasın. |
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

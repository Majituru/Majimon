# Majimon denge ve bug test raporu

Dec 12, 2026 · @Biltan

Yeni bir profille 22 run oynadım (toplam 51,5 dk run süresi) ve Floor 26'ya ulaştım. Oyunun ilk 10 dakikası hızlı ve ödüllendirici. Sonrasında ilerleme tek tek node'lara bağlı platolara ve ×100'lük fiyat duvarlarına takılıyor.

**En önemli 5 bulgu**

1. **Region 2 platosu:** 8 run boyunca (yaklaşık 18 dk) Floor 13–17 arasında takıldım. Platoyu 2,3K'lık tek bir node (Endurance III) kırdı: sonraki run Floor 17'den 24'e, kazanç 2,6K'dan 9,4K'ya çıktı.
2. **Run süreleri hedefin çok altında:** En uzun run 4:27 sürdü, hedefiniz 8–15 dk. Bunun sebebi stamina kaybının region başına 1 → 5 → 10/sn diye katlanması.
3. **Ağaçta değer tersliği ve tuzak node'lar var:** Endurance II'nin son seviyesi 4,1K'ya +45 stamina verirken Endurance III 2,3K'ya +%100 veriyor. Steady Pace ise 15K'ya sadece −%5 stamina kaybı veriyor.
4. **2. kademe node'larda ×100'lük duvarlar var:** 1. kademe node'lar en fazla 3–6K iken Sharp Click II 600K, Regeneration II 1,6M, NajiMon Mastery II 5,7M. Şu anki kazançla (yaklaşık 13K/run) 600K'ya ulaşmak tahminen 25–45 run, yani 2–3,5 saat sürer.
5. **Head Start oyuncuyu fakirleştiriyor:** Floor 11'den başlamak, Floor 1'den başlamaya göre %25 daha az NodeCoin verdi (5,44K'ya karşı 7,28K).

**Kısa öneri:** Endurance zincirini değer sırasına koyun, 2. kademe fiyat sıçramasını ×10–20'ye indirin, Region 2–3 stamina kaybını yumuşatın ve bitirilen region'ları tekrar oynatmayın, stamina ile can/armor'u birbirine bağlı iki sınır haline getirin. Ayrıntılar aşağıda.

## Test yöntemi

Oyunu kodu hiç görmeden, Godot proje yöneticisinden Run ile açıp ekran görüntüleriyle oynadım. Kararları ben verdim, ölçümleri oyunun telemetri log'u tuttu.

- **Profil:** Profile 1, sıfırdan başladı. Rebirth yapılmadı.
- **Tıklama:** Run 1–3 benim kendi tıklamalarımla oynandı. Run 4–6'da test botu 6 CPS'teydi, Run 7'den itibaren 4 CPS'te. Bot en yakın canavara gerçek fare yolundan tıklıyor.
- **Oyuncu profili:** "Ortalama oyuncu" gibi oynadım: run içinde MonCoin yetiştikçe Max modunda tüm yükseltmeleri ve Majimon'ları aldım, Q yeteneğini kullandım, kart seçtim, görebildiğim sandıkları açtım. Run sonunda Node Tree'de parası yeten node'ları aldım. Endurance için iki kez birikim yaptım.
- **Veri:** Rakamlar `~/Documents/Majimon_Telemetry/` altındaki `balance_log_*.csv` ve `run_summary_*.csv` dosyalarından ve run özeti ekranlarından alındı.

**Sınırlamalar:** Her hamlem birkaç saniye sürdüğü için bazı sandıkları ve kısa pop-up'ları kaçırdım. Ayrıca run içindeki alımlarım gerçek bir oyuncudan daha seyrek oldu. Yani bulduğum süreler hafif kötümser, gerçek bir oyuncu biraz daha hızlı ilerler. Run süresi Start Floor hazırlık ekranında beklenen zamanı da içeriyor.

## Run tablosu

NodeCoin kazancı 2. run'dan 22. run'a kadar 40'tan 13,4K'ya çıktı. En uzun düz çizgi Run 8–15 arasındaki Region 2 platosu.

| Run | Süre | Ulaşılan floor | Bitiş | Öldürülen | NodeCoin | Not |
| --- | --- | --- | --- | --- | --- | --- |
| 1–3 | 0:10 | 1 | Kahraman öldü | 0 | 0 | Bot yok, benim tıklamam |
| 4 | 0:23 | 2 | Stamina | 21 | 40 | Bot 6 CPS |
| 5 | 1:00 | 5 | Stamina | 117 | 173 |  |
| 6 | 1:15 | 7 | Stamina | 170 | 300 |  |
| 7 | 1:18 | 7 | Stamina | 177 | 318 | Bot 4 CPS |
| 8 | 2:32 | 13 | Stamina | 416 | 1,33K | Region 1 boss’u ilk kez öldü, +1 MutateCoin |
| 9 | 2:26 | 13 | Stamina | 419 | 1,31K |  |
| 10 | 2:20 | 14 | Stamina | 473 | 1,56K |  |
| 11 | 2:15 | 14 | Stamina | 495 | 1,68K |  |
| 12 | 2:06 | 15 | Stamina | 536 | 1,82K |  |
| 13 | 2:10 | 15 | Stamina | 542 | 1,83K |  |
| 14 | 2:53 | 15 | Stamina | 552 | 2,05K | Süreye hazırlık beklemesi karıştı |
| 15 | 2:14 | 17 | Stamina | 664 | 2,60K | Endurance II maks. |
| 16 | 4:16 | 24 | Stamina | 1.166 | 9,38K | Endurance III Lv1, Region 2 boss’u öldü |
| 17 | 3:21 | 22 | Kahraman öldü | 658 | 5,44K | Floor 11’den başladı |
| 18 | 3:57 | 23 | Kahraman öldü | 1.047 | 7,28K | Floor 1’den |
| 19 | 4:10 | 24 | Stamina | 1.168 | 9,70K | Regeneration I |
| 20 | 4:04 | 25 | Stamina | 1.209 | 10,1K |  |
| 21 | 3:56 | 24 | Kahraman öldü | 1.148 | 8,81K |  |
| 22 | 4:27 | 26 | Stamina | 1.309 | 13,4K | Endurance III Lv3 |

## Dönüm noktalarına ulaşma süresi

Süreler toplam run süresidir. Menü ve Node Tree'de geçen zaman, toplamda yaklaşık %30–40 daha ekliyor.

| Dönüm noktası | Run | Toplam run süresi |
| --- | --- | --- |
| İlk canavar öldürme | 4 | yaklaşık 0:35 |
| Floor 5 | 5 | yaklaşık 1:50 |
| Region 1 boss’u (Floor 10) | 8 | yaklaşık 6:25 |
| Region 2 boss’u (Floor 20) | 16 | yaklaşık 26:30 |
| Floor 26 | 22 | 51:30 |
| Floor 50 milestone boss’u | — | ulaşılmadı |

## Region ve floor analizi

Her yeni region'da hem stamina kaybı hem de floor başına düşman sayısı büyük adımlarla artıyor. Bu yüzden floor başına süre ve run süresi region geçişinde aniden değişiyor.

| Region | Floor | Düşman/floor | Stamina kaybı | Ortalama floor süresi | Durum |
| --- | --- | --- | --- | --- | --- |
| 1 · Hearthwood Village | 1–10 | 20 → 28 | 1/sn | 4–9 sn | Run 8'den sonra çok kolay |
| 2 · Brambledeep Wilds | 11–20 | 56 | 5/sn | 10–16 sn | 8 run'lık plato |
| 3 · Tidebreak Coast | 21–30 | 84 | 10/sn | 20–26 sn | Can ve stamina birlikte sınırlıyor |

**Region 1 (Floor 1–10):** İlk 10 dakika iyi aktı. Kazanç run başına 40 → 173 → 300 diye 2 katına çıkıyor ve her run sonrası alınacak 1–4 coin'lik node var. Boss ilk denemede 9 saniyede öldü. Sonraki geçişlerde sorun şu: Region 1, her run'ın 43–80 saniyesini sıfır riskle yiyor. Bu, Region 2+ run'ların %16–33'ü demek.

**Region 2 (Floor 11–20):** Oyunun en uzun düz çizgisi burada. Stamina kaybı 5 katına, düşman sayısı 2 katına çıkıyor. 156–256 stamina ile Region 2'de 30–50 saniye oynanabiliyor ve run'lar Floor 13–15'te bitiyor. Endurance II'nin 3. ve 4. seviyeleri (1,3K ve 4,1K) sadece 1–2 floor kazandırdı. Endurance III Lv1 ise tek seferde 7 floor kazandırdı. Region 2 boss'u 19 saniyede öldü, boss bir engel değil.

**Region 3 (Floor 21–30):** İlk kez can sınırlayıcı oldu. Run 17, 18 ve 21'i Reef Ripper bitirdi. Regeneration I canı dengeledi ama stamina yine yetmiyor. 6 run'da Floor 22 → 26 ilerledim, run başına yaklaşık 1 floor.

**Run süresi hedefi:** 8–15 dk hedefine karşılık run'lar 2:06 ile 4:27 arasında kaldı. Bu gidişle 8 dakikalık run'lar ancak Endurance IV (26K) ve sonrasıyla, yani en erken Region 4–5'te gelir.

**Bosslar ve ödül eşikleri:** Region boss'ları (Floor 10 ve 20) 9–19 saniyede düştü. Zayıf nokta mekaniği çalışıyor ve eğlenceli. Floor 50 milestone boss'una 51 dakikada ulaşamadım. Mağazadaki bir müşteri tek ziyarette yeni profille 10–15 dk oynarsa en fazla Region 1 boss'unu (Floor 10) geçer. Floor 50/100/150/200 ödülleri mağaza oturumunda ulaşılamaz durumda.

## Node ağacı ve fiyat duvarları

Node fiyatları seviye başına ×3–4 artıyor. Bu kendi içinde tutarlı. Sorun kademe geçişlerinde: 1. kademenin son seviyesi 3–6K iken 2. kademenin ilk seviyesi 100–1000 kat daha pahalı.

| Node | Etki | Fiyat | Değerlendirme |
| --- | --- | --- | --- |
| Endurance I (Lv5) | +10 max stamina | 260 | Zayıf |
| Endurance II (Lv4) | +45 max stamina | 4,10K | Zayıf, Endurance III'ten pahalı |
| Endurance III (Lv1) | +%100 max stamina | 2,30K | Oyunun en güçlü node'u, ağacın görünür alanının dışında |
| Endurance III (Lv3) | +%100 max stamina | 16,0K | Çok iyi |
| Steady Pace (Lv1) | −%5 stamina kaybı | 15,0K | Tuzak: aynı fiyata Endurance III 20 kat daha etkili |
| Vitality I (Lv5) | +5 max HP | 3,20K | Zayıf |
| Head Start I (Lv1–3) | Bitirilmiş region'dan başlar | 65 / 300 / 1,90K | NodeCoin kaybettiriyor |
| Head Start II | — | 490K | Duvar |
| Sharp Click II | Mouse hasarı | 600K | Duvar |
| Vitality II | — | 600K | Duvar |
| Regeneration II | — | 1,60M | Duvar |
| NajiMon Mastery II | — | 5,70M | Duvar |
| FajiMon / WajiMon Passive | Pasif yetenek | 62,0B / 100B | 1 MutateCoin'lik unlock'un hemen yanında |

**600K'lık duvar sorun mu?** Sharp Click II tıklama hasarını büyük ölçüde artıracak gibi duruyor. Şu anki kazançla (son run 13,4K, run başına yaklaşık +1K artış) 600K'ya ulaşmak, başka hiçbir şey almazsan yaklaşık 25 run (2 saat) sürer. Kazanç sabit kalırsa bu süre 45 run'a (3,5 saat) çıkar. Bir incremental oyunda geç duvar normal, ama burada iki sorun var:

- Duvarın önünde 8–45K arasında kalan ara node'ların çoğu zayıf ya da tuzak. Oyuncu 2 saat boyunca "anlamlı bir şey alma" hissini kaybediyor.
- Mağaza etkinliğinde bir müşteri bu duvara hiç ulaşamaz. Oyun uzun soluklu bir incremental olarak düşünüldüyse duvarın yeri makul, ama ödül eşikleriyle uyumlu değil.

**Head Start:** Floor 11'den başlayan Run 17, 5,44K verdi (3:21 ve Floor 22'de ölüm). Floor 1'den başlayan Run 18 ise 7,28K verdi (3:57 ve Floor 23'te ölüm). Dakika başına da Floor 1 daha kârlı: 1,85K/dk'ya karşı 1,63K/dk. Açıklama "skipped floors pay nothing" dediği için bu bilinçli bir tercih olabilir. Ama sonuçta oyuncunun para verip aldığı node onu fakirleştiriyor.

**MutateCoin:** Yalnızca bir region boss'unun ilk öldürülüşü 1 MutateCoin veriyor. Yeni Majimon sınıflarını (FajiMon, WajiMon) bosslara bağlamak iyi bir ödül ritmi yaratıyor.

## Denge önerileri

Öneriler etkisine göre sıralı. Sayılar başlangıç noktası, her değişiklikten sonra aynı testle tekrar ölçmeyi öneririm.

1. **Endurance zincirini değer sırasına koyun.** Endurance III'ü Endurance II'nin yanına, görünür alana alın. Endurance II Lv3–4'ün fiyatını (1,3K / 4,1K) Endurance III Lv1'in (2,3K) altına çekin, ya da etkisini +45'ten +%25'e çıkarın. Amaç: her yeni stamina node'u bir öncekinden daha iyi değer versin.
2. **Region 2–3 stamina kaybını yumuşatın.** 1 → 5 → 10/sn yerine 1 → 3 → 6/sn gibi bir eğri deneyin. Bu, Region 2 platosunu (8 run) yaklaşık 3–4 run'a indirir ve run'ları 8–15 dk hedefine yaklaştırır.
3. **2. kademe fiyat sıçramasını ×10–20'ye indirin.** Örnek: Sharp Click II 600K → 40–60K, Vitality II 600K → 40K, Regeneration II 1,6M → 80K, NajiMon Mastery II 5,7M → 150K. Bunların arasına 10–50K'lık anlamlı node'lar koyun ki 2 saatlik "boş" dönem olmasın.
4. **Steady Pace'i ya güçlendirin ya da ucuzlatın.** Seviye başına −%5 yerine −%15 verin ya da ilk seviyeyi 15K'dan 3K'ya çekin.
5. **Bitirilen region'lar tekrar oynatılmasın.** Bir region'ın boss'u ölünce sonraki run'lar doğrudan yeni region'ın ilk floor'undan başlasın. Bitirilmiş bir region'ı tekrar oynamak anlamlı bir kazanç sağlamıyor, sadece run'ın %16–33'ünü yiyor. Head Start node'u ve başlangıç seçicisi bu durumda gereksiz hale gelir ya da başka bir etkiye dönüştürülebilir.
6. **İlk Merchant'ı erişilebilir yapın.** Floor 5'te ürünler 153–192 MonCoin, oyuncunun elinde 26 vardı. İlk ziyarette fiyatı 60–100'e indirin ya da Merchant'ı Floor 7'den sonra getirin. Trail Ration sadece max stamina'yı artırıyor, mevcut stamina'yı da aynı oranda doldursun.
7. **0 öldürmeyle biten run'lara taban ödül verin.** İlk 3 run'ım 0 NodeCoin ile bitti. Benim tıklama hızım yavaştı, ama çocuk ya da yeni bir müşteri de aynı döngüye girebilir. Run başına en az 1 NodeCoin (MajiMon Awakening'in fiyatı) garanti olsun, ya da ilk run'da canavarlar daha az hasar versin.
8. **Ödül eşiklerini mağaza süresine göre netleştirin.** Bir müşteri 10–15 dk'da en fazla Floor 10 boss'una ulaşır. Mağazada ödül verilecekse eşikleri Floor 5 / 10 / 15 / 20 civarına çekin. Floor 50+ ödülleri uzun soluklu oyuncular için kalsın.

### Tasarım hedefleri (ekip notları)

Aşağıdaki maddeler oyun tasarımcısının hedefleri. Testte gördüklerimle birlikte yazıldı.

1. **İki sınır birlikte çalışmalı: stamina ve hayatta kalma.** Şu an run'ları neredeyse her zaman stamina bitiriyor, oyuncu canavarlara karşı zorlanmıyor. Botla oynanan 19 run'ın 16'sı stamina ile bitti, sadece 3'ü (Region 3'te) kahramanın ölümüyle. Hedef: oyuncu sadece stamina geliştirirse canavarlar kahramanı öldürsün, sadece can ve armor geliştirirse stamina bitsin. Bunun için canavar hasarı region'la birlikte stamina kaybıyla aynı hızda artmalı ve her region'da iki dalı da birlikte geliştirmeyen oyuncu tıkanmalı.
2. **Armor'ın ilk seviyesi çok güçlü.** İlk Armor alındığında canavarlar kahramana neredeyse hiç hasar veremiyor, bu da armor'ı ilk alımdan sonra anlamsız kılıyor. Öneriler: sabit armor puanı yerine düşman hasarına oranla azalan bir azaltma kullanın (örn. azaltma = armor / (armor + düşman hasarı × k)), canavar hasarını region başına katlayın ve armor'ın tek başına hasarı sıfıra indirememesi için en az %20–25 hasarın geçmesini garanti edin.
3. **"No Stamina cost" kaldırılmalı.** Boss savaşında ve Start Floor hazırlık ekranında stamina harcanmıyor, boss sonrası stamina da tamamen doluyor. Bu, stamina sınırını boss'larda devre dışı bırakıyor. Stamina boss'ta da aksın. Hazırlık ekranında oyun zaten durduğu için orada etiket gösterilmesine gerek yok.
4. **Majimon yetenekleri bütün haritaya vuruyor.** Alan çok geniş olduğu için Majimon'ların konumu ve seçimi önemini kaybediyor. Her Majimon'un yeteneği belirli ve birbirinden farklı bir alana vursun. Örneğin NajiMon tek hedefe sekerek, FajiMon kahramanın önünde koni şeklinde, WajiMon bir hat boyunca dalga halinde vursun.

**Dokunulmaması gerekenler:** İlk 10 dakikanın temposu, boss zayıf nokta mekaniği, kart seçimi ve MutateCoin ile yeni sınıf açma ritmi iyi çalışıyor.

## Bug listesi

Oyunu bozan ya da çökerten bir hata bulmadım. 22 run boyunca çökme ya da donma olmadı. Bulduklarım çoğunlukla arayüz ve anlaşılırlık sorunları.

| # | Nerede | Sorun | Önem |
| --- | --- | --- | --- |
| 1 | Node Tree | MutateCoin fiyatı (örn. Unlock: FajiMon, 1) "yetersiz NodeCoin" ile aynı kırmızı elmas ikonla gösteriliyor. Legend'da MutateCoin mor. Oyuncu "elimde 13 coin var, 1 coin'lik node'u neden alamıyorum" diye kafa karışıklığı yaşıyor. | Orta |
| 2 | Node Tree | Sürükleme yönü ters: fareyi aşağı sürükleyince içerik yukarı gidiyor. Bilinçli tercih değilse düzeltilmeli. | Orta |
| 3 | Node Tree | Endurance III / IV, Steady Pace ve Endurance V açılış görünümünün dışında kalıyor ve buna dair bir işaret yok. En güçlü node kaçırılabiliyor. | Orta |
| 4 | Node Tree | Kilitli node'ların "Requires MajiMon Awakening" yazıları yan yana node'larda üst üste biniyor. | Düşük |
| 5 | Node Tree | Recruiter I "Health branch" altında, ama etkisi Majimon fiyatını %5 düşürmek. | Düşük |
| 6 | Run özeti | "You can afford 1 new Nodes" yazıyor, tekil olmalı: "1 new Node". | Düşük |
| 7 | Prologue | Üçüncü ilerleme noktası "Click or Space = next" yazısının üstüne biniyor. | Düşük |
| 8 | Merchant | Trail Ration sadece max stamina'yı artırıyor, mevcut stamina aynı kalıyor. Alındığı an hiçbir etkisi görülmüyor. | Düşük |
| 9 | Majimon sekmesi | "MajiMon (2)" ipucu sekmenin üzerinde takılı kalıyor ve 3 sınıf açıkken de 2 yazıyor. Teyit edilmedi. | Düşük |
| 10 | Telemetri | Run süresi, Start Floor hazırlık ekranında beklenen zamanı da sayıyor (Floor 1 ortalama 25 sn görünüyor). Run 14'te bu yüzden 2:53 çıktı. | Düşük |
| 11 | Telemetri | `boss_fight_started` / `boss_killed` olayları sadece 2 kez yazılmış, ama Floor 10 ve 20 bossları daha fazla run'da geçildi. Cruise / Boss Pass ile geçilen bosslar loglanmıyor olabilir. | Düşük |
| 12 | Test HUD | F9 log yolu bir kez ben basmadan ekranda belirdi. Teyit edilmedi. Test sayacı etiketi can barının yazısının üstüne biniyor. | Sadece test |

**Test sırasında geri aldığım notlar:** "NajiMon" bir yazım hatası değil, gerçek bir yaratık adı. Head Start'ın başlangıç seçicisi de Region 2 bitince doğru şekilde çıktı. Run sonundaki siyah şerit ise "EXHAUSTED" afişiymiş.

## Claude Code'a iletilecek işler

Bug düzeltmeleri dengeyi değiştirmediği için hemen yapılabilir. Denge değişikliklerine ise hangilerini istediğinizi seçtikten sonra geçin. Bug düzeltmeleri için hazır prompt:

```
Fix these UI/UX bugs found in playtesting. Do NOT change any balance values.
1. Node Tree: show MutateCoin costs with the purple MutateCoin icon/colour,
   not the red "not enough NodeCoin" style (e.g. Unlock: FajiMon).
2. Node Tree: dragging moves the view in the opposite direction; make the
   content follow the mouse.
3. Node Tree: Endurance III/IV, Steady Pace, Endurance V sit outside the
   default view with no hint. Fit the visible tree on open, or show an arrow
   when unlocked nodes are off-screen.
4. Node Tree: "Requires ..." labels of neighbouring locked nodes overlap;
   wrap or shorten them.
5. Node Tree: Recruiter I is labelled "Health branch" but reduces Majimon
   price; fix the branch label.
6. Run Summary: "You can afford 1 new Nodes" -> singular/plural.
7. Prologue: the third progress dot overlaps "Click or Space = next".
8. Majimon tab tooltip "MajiMon (2)" sticks and shows 2 with 3 classes.
9. Telemetry: run_time_s should not count time on the Start Floor prep
   screen (or log prep time separately); log boss fights skipped by
   Cruise / Boss Pass as their own event.
10. Test HUD: move the "TEST CLICKER" label so it does not cover the HP text.
```

Denge değişiklikleri için **Denge önerileri** bölümündeki maddeleri seçip Claude Code'a verebilirsiniz. Her değişiklikten sonra aynı test profilini (yeni profil, 4 CPS bot, ortalama oyuncu) tekrar oynayıp bu tabloyla karşılaştırmayı öneririm.

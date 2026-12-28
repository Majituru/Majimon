## 17. v1.0 İncelemesinin Karşılanması

| # | İnceleme maddesi (sayfa) | v2.0 çözümü | Bölüm |
|---|---|---|---|
| 1 | Run geliri F1 için 25 NC varsayımı; ilk ölümde 1–2 NC (s.2) | Gelir kat × gerçekleşen öldürme × rol coin olarak simülasyonda hesaplanır. İlk run ~20 sn sürer ve ~5 NC verir (Denge v3, §2.6); ilk Node'lar 1–2 NC'dir. | §5.1, §6.2 |
| 2 | INT ile ROUND farkı, düşüm yuvarlama (s.2) | Düşümler float'tır ve yuvarlanmaz. Yalnızca Node fiyatları tam sayıdır. | §5.1 |
| 3 | Boss ödülü yalnızca zaferde (s.2, s.4) | Boss ödülü ve MC yalnızca Boss öldüğünde verilir. Kart hakkı her 10 kat temizlenince doğar; Boss katında ölen oyuncu o hakkı alamaz. | §2.3, §9.1 |
| 4 | Farklı başlangıç katlarının net gelir ve NC/dk karşılaştırması (s.2) | Her run F1'den başlar (Momentum Climb); geçilmiş katların coin'i korunur, tırmanış süresi Rekor Boss bandına göre ölçülür (§2.4 tablo). | §2.4 |
| 5 | Node satın alınabilirliğini oyuncu üzerinden ölç (s.3) | Her seviyenin hedef katı kalibre edildi. Simülasyonda Node alamadan biten run %0'dır. | §6.3, §16 |
| 6 | Yuvarlama satın alma anına bağlansın; tekli ve toplu alım aynı (s.3) | Her seviyenin fiyatı ayrı yuvarlanmış olarak JSON'dadır. | §6.3 |
| 7 | MC bütçe cümlesi: 9 değil 17 MC (s.3) | Act 1'de 10 MC, tam ağaç 17 MC. Seçim sınıf çeşitliliği ile evrim derinliği arasındadır. | §6.4 |
| 8 | Tier sıçrama aralığı (s.3) | Tier aralığı kavramı kaldırıldı; fiyat hedef kattan gelir. | §6.3 |
| 9 | Kartın kazanılma anı; giriş ve çıkış kart sayısı (s.4) | Kart Kilometre Taşı: her 10 katta 1 hak. F10'a 0 kartla girilir; seçim oyuncu istediğinde yapılır. | §9.1 |
| 10 | Teklif üretimi: uygunluk, boş nadirlik, kopya, reroll, 4. yuva, Double Card (s.4) | 7 adımlı algoritma. | §9.3 |
| 11 | Kart etkisini doğru yere yaz (Node Magnet ile Giant Slayer) (s.4) | Kartlar stat sözlüğüyle işlenir. Ekonomi ve hasar ayrı statlardır. | §9.4, §3.6 |
| 12 | R1'de Mythic Awakening alınamaz (s.4) | RC ağacı sırası ve bedeli belirlendi. Mythic Awakening en erken R6'da alınır (Root → Star Resonance → Twin Evolution → Mythic = 1+1+2+2 RC); simülasyon sırası onu Endless'a bırakır. | §7.3 |
| 13 | İlk Fusion'ın yolu ve en az 5 MC; masada eksik malzemeler (s.5) | R1'de masa açılır. Masa eksik malzemeleri ayrı gösterir. | §4.5, §12.4 |
| 14 | DPS örneği gerçek statlara bağlansın (s.5) | Fusion DPS formülü sınıf statları, birim gücü ve aktarımla tanımlandı. | §4.5 |
| 15 | Merge Mastery kararı (s.5) | Karar: Evolved güç, harcanan birimle orantılıdır. | §4.3 |
| 16 | Sovereign's Decree çarpımsal patlaması, yıldız harcama paradoksu (s.5) | Toplamsal +%35 / form ağırlığı; Fusion = 3 (Round 56 E: yıldız kalktı, parçalar harcanmaz). | §4.5 |
| 17 | NovajiMon darboğazı (s.5) | Run başına en fazla 20 Fusion; koleksiyon birden fazla run'a yayılır. | §4.5 |
| 18 | Boss HP'si, oyuncu DPS'i, zırh ve ritim (s.6) | Boss HP/hasar/aralık/direnç, öfke, yetenek bütçesi ve simülasyon. | §3.4, §16 |
| 19 | Kritik tavanı mı taban mı (s.6) | Sınıf kritiği tabandır; tek ortak tavan %100'dür. | §3.6 |
| 20 | Armor yüzde puan mı (s.6) | Armor toplamsal puandır (0.01 = %1), tavanı %80'dir. Minimum hasar 1'dir. | §3.5 |
| 21 | Boss'ta root, stun, knockback, infaz, Max HP %; Fusion bölge avantajı (s.6) | Stagger kuralı, infaz bağışıklığı, Max HP % /6. Avantaj Fusion'a bir kez uygulanır. | §3.4, §4.5 |
| 22 | 10. Rebirth F190 koşulu, F200 Relic (s.7) | `Gate(R) = 100 + 10R` Rebirth hakkı veren Boss'tur (9 Aralık 2026: Act 2'de run'ı durdurmaz). F200 = Crown. | §7.1 |
| 23 | Endless RC ödülü (s.7) | Yeni 10'luk eşik başına 1 RC. Tekrar, kayıt veya respec ödül vermez. | §8.1 |
| 24 | Act 2 düşümlerinde Rebirth çarpanları (s.7) | Excel'de taban ve oyuncu düşümü yan yana verilir (Kat_Tablosu). | Excel |
| 25 | Node Overflow 1.18 → 1.22, ~760 kat (s.7) | Karar: 1.18 → 1.19 (F200'de ~×5.3). | §7.3, §18 |
| 26 | Tam ağaç sonrası RC kullanımı (s.7) | Eternal Power: +%10 hasar ve +%10 Max HP / RC. | §7.4 |
| 27 | Floor Skip ve boş ordu; açılmamış Boss'a atlama (s.8) | Floor Skip kaldırıldı. Her run F1'den başlar; ordu ilk katlardan itibaren canlı kurulur ve Blitz düşmanları hasar vermez. Kesilmemiş Boss Boss Pass ile geçilemez. | §2.4 |
| 28 | Telafi kartı ve otomasyon sırası; Auto-Upgrade ile Auto-Recruit aynı MonCoin (s.8) | Telafi kartı yok: kart hakkı Boss'tan bağımsız olarak her 10 katta doğar. Tek harcama algoritması ve Fusion rezervi. | §2.4, §5.4 |
| 29 | Respec run içinde mi (s.8) | Respec yalnızca run'lar arasında yapılır. | §6.1 |
| 30 | Dalga yoğunluğu, 10'lu gruplar, kat süresi (s.8) | Dalga kalktı (10 Aralık 2026 (5)): kat tek akıştır, {{P:floor_slots}} yuva + Crowd Density. Sürü 3'lüdür. Doğuş aralığı ve harita kapasitesi tanımlıdır. | §2.3 |
| 31 | Kayıt ve ödül sırası; bekleyen kart ve RNG (s.8) | Kat başı snapshot, bekleyen teklif ve RNG durumu kaydedilir. | §14.3 |
| 32 | Act 1 sürprizi: Fusion Synergy adı görünüyor (s.8) | Fusion Synergy ve Fusion sekmesi Act 1'de "???" olarak maskelenir. | §6.1 |
| 33 | Demo Fusion'ı göstermiyor; geç oyun test kaydı (s.8) | `test_saves/` (R1, R5/F150, Crown/F201). | §12.5 |
| 34 | Endless tavanları ve sayı hassasiyeti (s.8) | Tavan tablosu, float/int ayrımı ve satın alma epsilon'u. | §8.1, §14.4 |
| 35 | Sahne: tür sayısı sınırsız (s.8) | En fazla 12 görünür sprite ve "+N" rozeti. | §13.2 |
| 36 | Prototip test senaryoları (s.9) | 10 kabul testi ve test vektörleri. | §15.6 |

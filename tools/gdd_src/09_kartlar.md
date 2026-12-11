## 9. Roguelite Kart Sistemi (42 Kart)

### 9.1. Ne Zaman Kart Gelir

**Karar (§18, 7 Aralık 2026): kart Boss'tan bağımsızdır ve ekrana kendiliğinden gelmez.**

- **Kart Kilometre Taşı:** run'da her **{{P:card_every_floors}} kat** temizlenince 1 kart hakkı birikir (F10, F20, F30 …). Katın Boss'unun kesilmesi, Boss Pass ile geçilmesi ya da katın başlangıç katının altında atlanması fark etmez. F10'a 0 kartla girilir; F100 Boss'una F1'den gelen oyuncunun 9 kart hakkı vardır (inceleme s.4).
- **Select Card butonu:** biriken haklar HUD'da sağ üstte **Select Card** butonunda sayı rozetiyle bekler (`ui.card.select`, `ui.card.waiting`). Seçim ekranı **yalnızca oyuncu butona basınca** açılır; Overrun katlarında ekran sürekli kart ekranıyla bölünmez. İlk hak doğduğunda oyun durur ve kart kılavuzu Select Card butonunu gösterir (§12.4, `ui.guide.card_ready`).
- **Auto-Pick Cards (Node, karar §18):** Chance dalında, Card Luck I'in yanında 1 seviyelik Node. Alınınca Realm Auto şeridinde **Cards** anahtarı çıkar (`ui.auto.cards`; ilk alımda açık gelir). Anahtar açıkken hak doğduğu anda teklif üretilir ve **en yüksek nadirlikteki kart** alınır; eşitlikte en soldaki. Reroll kullanılmaz; Double Card tetiklenirse ikinci kart da aynı kuralla alınır. Seçim ekranı açılmaz, oyun durmaz; Select Card butonunun yerinde 2 sn `ui.card.auto_picked` bildirimi görünür. Anahtar açıldığında bekleyen haklar da hemen bu kuralla seçilir. Anahtar kapalıyken Select Card akışı aynen geçerlidir.
- **Seçim ekranı:** açıkken oyun durur. Bekleyen haklar sırayla gösterilir; her teklifin başlığında kazanıldığı kat yazar (`ui.card.milestone`). **Later** (`ui.card.later`) ekranı kapatır, kalan haklar beklemeye devam eder.
- **Teklifin oluşma anı:** teklif, o hak **ilk kez gösterildiğinde** üretilir ve kayda yazılır (§9.3 adım 7). Böylece uygunluk koşulları oyuncunun o anki ordusuna bakar; ekranı kapatıp açmak aynı teklifi getirir.
- **Run sonu:** seçilmemiş haklar run bitince silinir (kartlar zaten run'a özeldir). Özet ekranı kaç hakkın boşa gittiğini gösterir (`ui.summary.cards_unpicked`).
- **Simülasyon politikası:** sim oyuncusu bekleyen kartı hemen seçer; atlanan katların hakları Revive durağında seçilir (açma 1 sn + kart başına 3 sn). Kartlar Endless'ta tırmanış hızının önemli bir parçasıdır: hiç seçim yapmayan bir oyuncu simülasyonda F440 civarında takılır. Auto-Pick Cards alındıktan sonra sim oyuncusu anahtarı hep açık tutar: haklar anında ve süre harcamadan bu kuralla seçilir (sim bu Node'u en iyi kat ~F60 iken alır).
- **Ömür:** kartlar yalnızca o run boyunca geçerlidir; ölüm, Retreat ve Rebirth'te silinir.
- **Yığın:** aynı kart `max_stack`'e kadar tekrar alınabilir. Yığınlar aynı kaynakta **toplanır** (§3.6).

### 9.2. Nadirlik

{{T:rarity}}

- **Ağırlık:** `w(r) = taban(r) + CardLuckI_delta(r) × L1 + CardLuckII_delta(r) × L2`. Mythic Awakening varsa `w(mythic) × 2`. Negatif ağırlık 0 sayılır.
- **Seviyeler:** Card Luck I ve II 5'er seviyedir. Tam şansla Common 45 → 15'e iner; Epic, Legendary ve Mythic yükselir.

### 9.3. Teklif Algoritması (Godot: `CardOffer.gd`)

1. **Havuz:** yığını dolmamış ve koşulu sağlanan kartlar. Koşullar teklif anında **sahnedeki** formlara bakar:
   - `class:x` → x sınıfının temel, Evolved veya onu içeren Fusion formu sahnede.
   - `classes:a+b` → ikisi de sahnede.
   - `elements>=3` → en az 3 farklı element sahnede.
   - `mythic_awakening+fusions>=N` → Mythic Awakening alınmış ve sahnede en az N Fusion türü var.
2. **Yuva sayısı:** `n = 3 + Card Choice (+1)`.
3. **Her yuva için:**
   - Havuzda bu teklife henüz girmemiş en az bir kartı olan nadirlikler arasından ağırlıkla bir nadirlik çekilir. Boş nadirliklerin ağırlığı kalanlara oranla dağılır.
   - Sonra o nadirliğin uygun kartlarından biri eşit olasılıkla seçilir.
   - **Aynı teklifte kopya yoktur.** Havuz biterse teklif daha az yuvayla gösterilir; havuz boşsa kart verilmez.
4. **Reroll:** Card Reroll seviyesi kadar her teklifte ücretsiz yenileme hakkı vardır. Tüm teklif aynı algoritmayla yeniden üretilir.
5. **Seçim:** oyuncu 1 kart seçer. Auto-Pick Cards açıksa seçim `CardOffer.auto_pick()` ile yapılır: en yüksek nadirlik, eşitlikte en soldaki yuva (`tools/sim.py::pick_card_auto`).
6. **Double Card:** Double Card açıksa, seçimden sonra %{{X:double_card_pct}} şansla aynı teklifin kalan kartlarından (hâlâ uygun olanlar) **ikinci bir kart** seçtirilir.
7. **Rastgelelik:** tüm çekilişler run'a ait `card_rng` (64-bit tohum) ile yapılır. Teklif üretilince teklif ve RNG durumu kayda yazılır. Seçim öncesi oyundan çıkıp girmek aynı teklifi geri getirir; ücretsiz reroll veya çift ödül oluşmaz (§14.3).

### 9.4. Kart Etkisinin Hesaba Girişi

- **Stat kartları:** stat sözlüğündeki (§3.6) türüne göre işlenir. Her kart **ayrı bir kaynaktır**: Sharpened Focus ×3 yığın = tek kaynak +%60.
- **Mekanik kartlar:** etkileri §3.8 durum etkileri ve stat sözlüğündeki tanımla uygulanır.
  - Simülasyon bu kartların bir kısmını yaklaşık bir stat değeriyle (`sim_value`) temsil eder; oyun gerçek mekaniği uygular.
  - Bu sapma prototipte ölçülecek (§15.6).
- **Ekonomi kartları:** Node Magnet, Copper Rush ve Golden Crit doğrudan hasar vermez. Hayatta kalma ve ekonomi etkileri ayrı stat olarak işlenir (inceleme s.4).

### 9.5. Kart Havuzu

{{T:cards}}

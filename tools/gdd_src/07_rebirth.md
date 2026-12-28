## 7. Rebirth (Prestige) ve Act 2

### 7.1. Rebirth Basamakları, Haklar ve Çarpanlar

**Karar (§18, 9 Aralık 2026):** Act 2'de Rebirth başına kat sınırı yoktur. Oyuncu yalnızca iki yerde durur: **F100** (Act 1 biter) ve **F200** (Act 2 biter). Arada çıkabildiği kadar çıkar.

- **Çıkılabilen son kat:** ilk Rebirth'e kadar F100, ilk Rebirth'ten sonra F200, Crown ile F999 (`MaxFloor`).
- **Rebirth basamağı:** `Gate(R) = 100 + 10 × R` (F100, F110 … F190; R = yapılmış Rebirth sayısı). Bu katların Boss'u **kapı Boss'u**dur; döngüde ilk kez kesilince **1 Rebirth hakkı** kazandırır.
- **F100 (Act 1 sonu):** kapı Boss'u kesilince run biter ve **Rebirth ekranı** açılır. "Rebirth Yap" önerilendir; "Sonra" seçilirse döngüde kalınır, Rebirth düğmesi Node ekranında bekler, ama Act 2 ilk Rebirth'e kadar açılmaz.
- **Act 2 (F110 … F190):** kapı Boss'u kesilince run **durmaz**; hak birikir (HUD bildirimi, Özet'te ve Node ekranında gösterilir). Aynı run'da birden çok kapı Boss'u kesilebilir.
- **Biriken haklar:** `haklar = min(10, (Rekor Boss − 100) / 10 + 1) − R` (Rekor Boss ≥ F100 ise). Oyuncu istediği zaman Node ekranından Rebirth yapar; Rebirth **biriken hakların hepsini birden** kullanır: R o kadar artar, hak başına +{{P:rebirth_rc_per_rebirth}} RC gelir, sıfırlama bir kez yapılır (§7.2). Örnek: R1'de F130'a çıkan oyuncunun 3 hakkı vardır; Rebirth yapınca R4 olur ve 3 RC alır.
- **F200 (Act 2 sonu):** F200 Boss'u (Aurelia Capital) finaldir. Kesilince run biter, **Aurelia Sovereign Relic** düşer ve Crown of Eternity açılır (§7.4). O anda bekleyen Rebirth hakları **sıfırlama olmadan** işlenir; Crown'a her zaman R10 ile girilir.
- **Çarpanlar (kalıcı, R ile):**
  - MonCoin ×{{P:rebirth_moncoin_mult}}^R.
  - NodeCoin ×{{P:rebirth_nodecoin_mult}}^R.
  - Her Rebirth +{{P:rebirth_rc_per_rebirth}} RC.
- **Düşmanlar da güçlenir (kullanıcı kararı, 9 Aralık 2026 (7)):**
  - **Düşman hasarı ×{{P:rebirth_enemy_dmg_mult}}^R** (`Formulas.rebirth_enemy_dmg_mult`; canları değişmez). MonCoin çarpanı Hero Vitality'yi büyüttüğü için düşman hasarı sabit kalırsa Act 2'de hiçbir düşman can yakamaz.
  - **Act 2 Boss canı:** F100'ün üstündeki her bölge için ×{{P:boss_act2_growth}} (`Formulas.boss_act2_mult`; F110 bir basamak, F200 {{P:boss_act2_steps_max}} basamak, Endless'ta F200 değerinde kalır). Dalga paketleri aynı basamaklarla ×{{P:act2_wave_growth}} büyür (`Formulas.pack_hp_mult`, Denge v5).
  - **Element Kalkanı (Denge v5):** Act 2 canavarları Fusion olmayan Majimon'a karşı bölge bölge dirençlidir (§3.1, `Formulas.act2_ward`); Act 2 Fusion'sız bitirilemez.
  - **Rebirth sonrası ilk katlar izlenmez:** ordunun bir anda erittiği katlar Overrun ile anında geçilir (§2.4); oyuncu saniyeler içinde gücünün yettiği kata gelir.
  - MonCoin çarpanı 10'dan {{P:rebirth_moncoin_mult}}'e indi. Daha düşük değerler (2–3) denendi: Act 2'nin sonu (F190–F200) bu coin'e göre kurulu olduğu için oyun kilitleniyor; asıl sorun (izleme) başlangıç katı ve Overrun ile çözüldü.

  NodeCoin çarpanı (×3), NodeCoin büyümesi {{P:nodecoin_growth}} tabanında ≈ 6.64 kata eşittir. Act 2 Node fiyatlarının "efektif kat" kavramı buradan gelir (§6.3).

{{T:rebirth_gates}}

### 7.2. Sıfırlanan ve Korunan

| Sıfırlanır | Korunur |
|---|---|
| Normal Node ağacı (Root hariç; Keep Merge Mastery ile Merge Mastery seviyeleri korunur) | Root (MajiMon Awakening) |
| NodeCoin bakiyesi (0) | Rebirth Coin bakiyesi ve Rebirth ağacı |
| MutateCoin bakiyesi (0; Mutate Abundance II ile 2) | Fusion Koleksiyonu (keşfedilen tarifler, favoriler) |
| Rekor Boss (0; Remembered Path ile `Gate − 50`) | Node Template'leri, harcama ayarları |
| Bu döngüde kesilen Boss listesi (MC ilk kesim hakları yenilenir) | Endless rekoru, Eternal Ascension, Eternal Power |
| Run içi her şey (MonCoin, ordu, kartlar) | İstatistikler, başarımlar, ayarlar |

### 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power)

- **Toplam bedel:** 16 RC Node'u = **{{X:rc_tree_cost}} RC**. 10 Rebirth 10 RC verir; kalanı Endless eşiklerinden gelir (F210 … F350 ilk geçişleri).
- **Zorunlu ilk alım:** 1. Rebirth'te alınabilen tek Node **Elemental Fusion (Root)**dur (1 RC). Fusion masası R1'de açılır; ilk Fusion, oyuncu yeni ordusunu kurup NovajiMon'u ve iki farklı elementi Evolve ettiğinde alınır (inceleme s.5).
- **Satın alma koşulu:** bir Node için üstü alınmış olmalıdır. RC yalnızca Rebirth ekranında veya Node ekranının Rebirth sekmesinde harcanır.
- **Remembered Path:** Rebirth sonrası, kesilen en yüksek kapı Boss'unun 50 kat altına kadarki Boss'lar (R1: F50, R5: F90, R10: F140) bu döngüde "kesilmiş" sayılır. Rekor Boss oradan başlar ve Boss Pass hemen çalışır; MutateCoin'leri Rebirth anında verilir. Bu Boss'lar **başlangıç katı açmaz** (§2.4): Node ağacı sıfırlandığı için oyuncu F1'den başlar, ordusunu Overrun ve Boss Pass ile hızla yeniden kurar; bir bölgeyi oynayarak geçince oradan başlayabilir.
- **Swift Return:** her run, başlangıç katının {{P:swift_return_head_start}} katlık MonCoin geliriyle daha başlar (Head Start'a eklenir, §2.4).
- **Simülasyonun RC sırası:** Elemental Fusion → Mutate Abundance I → Remembered Path → Veteran Squad → Swift Return → Auto-Evolve → Star Resonance → Fusion Overdrive → Twin Evolution → Mythic Awakening → Passive Mastery → Node Overflow → Mutate Abundance II → Keep Merge → Auto-Fusion → Auto-Node.

{{T:rebirth_nodes}}

### 7.4. Crown of Eternity ve Eternal Power

- **Crown:** F200 Boss'u (ilk Rebirth'ten sonra erişilebilir) kesilince Aurelia Sovereign Relic düşer. Relic ile gizli Node **Crown of Eternity** açılır (RC bedeli yok) ve Endless Mode başlar. Bu run "Crown" sonucu ile biter; Endless ilerlemesi bir sonraki run'da başlar.
- **Eternal Power (tekrarlanabilir):** 16 RC Node'unun tamamı alındıktan sonra her 1 RC = +%10 tüm hasar ve +%10 Max HP.
  - Tek bir kaynaktır; seviyeleri **toplanır**: `dmg_all_pct += 0.10 × n`, `hero_hp_pct += 0.10 × n`.
  - Simülasyonda F999'a kadar ~{{X:eternal_power}} seviye alınır.

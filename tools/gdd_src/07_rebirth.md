## 7. Rebirth (Prestige) ve Act 2

### 7.1. Kapı, Kat Tavanı ve Çarpanlar

- **Kat tavanı:** `MaxFloor(R) = min(200, 100 + 10 × R)`. R = yapılmış Rebirth sayısı. Tavanın üstüne çıkılamaz; tavan katının Boss'u **kapı Boss'udur**.
- **Kapı:** `Gate(R) = 100 + 10 × R` (R0: F100, R1: F110 … R9: F190). Kapı Boss'u kesilince run biter ve **Rebirth ekranı** açılır:
  - "Rebirth Yap" seçeneği önerilendir.
  - "Sonra" seçilirse döngüde kalınır. Rebirth butonu Node ekranında durur, ama tavan nedeniyle yeni kat açılmaz.
- **R10 → F200:** F200 Boss'u (Aurelia Capital) bir kapı değil, finaldir. Kesilince **Aurelia Sovereign Relic** düşer ve Crown of Eternity açılır (§7.4).
- **Çarpanlar (kalıcı, R ile):**
  - MonCoin ×{{P:rebirth_moncoin_mult}}^R.
  - NodeCoin ×{{P:rebirth_nodecoin_mult}}^R.
  - Her Rebirth +{{P:rebirth_rc_per_rebirth}} RC.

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
- **Zorunlu ilk alım:** 1. Rebirth'te alınabilen tek Node **Elemental Fusion (Root)**dur (1 RC). Fusion masası R1'de açılır; ilk Fusion, oyuncu yeni ordusunu kurup NovajiMon ★ + iki farklı Evolved ★ topladığında üretilir (inceleme s.5).
- **Satın alma koşulu:** bir Node için üstü alınmış olmalıdır. RC yalnızca Rebirth ekranında veya Node ekranının Rebirth sekmesinde harcanır.
- **Remembered Path:** Rebirth sonrası `Gate − 50`'ye kadarki Boss'lar (R1: F50, R5: F90, R10: F140) bu döngüde "kesilmiş" sayılır. Rekor Boss oradan başlar, Boss Pass ve Blitz hemen çalışır; MutateCoin'leri Rebirth anında verilir. Node ağacı sıfırlandığı için ilk run'larda Blitz koruması sık devreye girer (§2.4).
- **Swift Return:** Cruise {{P:swift_return_reach}} kat kısalır (en az {{P:blitz_min_cruise}} kat kalır) ve Blitz düşmanları ×{{P:swift_return_speed_mult}} hızlı gelir (§2.4).
- **Simülasyonun RC sırası:** Elemental Fusion → Mutate Abundance I → Remembered Path → Auto-Recruit → Swift Return → Auto-Evolve → Star Resonance → Fusion Overdrive → Twin Evolution → Mythic Awakening → Passive Mastery → Node Overflow → Mutate Abundance II → Keep Merge → Auto-Fusion → Auto-Node.

{{T:rebirth_nodes}}

### 7.4. Crown of Eternity ve Eternal Power

- **Crown:** F200 Boss'u (yalnızca R10'da erişilir) kesilince Aurelia Sovereign Relic düşer. Relic ile gizli Node **Crown of Eternity** açılır (RC bedeli yok) ve Endless Mode başlar. Bu run "Crown" sonucu ile biter; Endless ilerlemesi bir sonraki run'da başlar.
- **Eternal Power (tekrarlanabilir):** 16 RC Node'unun tamamı alındıktan sonra her 1 RC = +%10 tüm hasar ve +%10 Max HP.
  - Tek bir kaynaktır; seviyeleri **toplanır**: `dmg_all_pct += 0.10 × n`, `hero_hp_pct += 0.10 × n`.
  - Simülasyonda F999'a kadar ~{{X:eternal_power}} seviye alınır.

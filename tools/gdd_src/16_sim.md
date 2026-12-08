## 16. Simülasyon Doğrulaması

### 16.1. Yöntem

`tools/sim.py`, oyunun tüm kurallarını içeren bir oyuncu simülatörüdür:

- dalga ve Boss savaşı (0.1 sn adım);
- harcama algoritması (§5.4);
- kart teklifi (§9.3);
- Node, MC ve RC alım politikası;
- Rebirth, Fusion ve Endless.

`tools/sim_report.py` 6 farklı tohumla (1–6) tam oyunu F200'e kadar oynatır. Ayrıca tohum 1 için Endless'ı F999 Final Boss'una kadar sürdürür. Sonuçlar `tools/sim_results.json` dosyasına yazılır; aşağıdaki tablolar bu dosyadan üretilir.

**Simülasyon oyuncusu** hızlı karar verir ve harcama algoritmasını kusursuz uygular. Gerçek oyuncunun süresi tahminen **×1.3–1.5** olur: menülerde düşünme, ara sahneler, manuel tıklama. Süre hedefleri bu yüzden "simülasyon saati" olarak okunmalıdır.

### 16.2. Kabul Ölçütleri

{{T:sim_summary}}

**Karar notu (7 Aralık 2026):** kullanıcının akış kuralı (normal Boss başına en fazla 3 run, neredeyse her ölümde Node) saat hedeflerinden **önceliklidir**. Simülasyonda Act 1 ≈ {{X:act1_h}} saat ve F200 ≈ {{X:f200_h}} saattir. Gerçek oyuncu için tahmin: Act 1 ≈ 4–5 sa, F200 ≈ 22–26 sa. Süre, akışı bozmadan aşağıdaki "zaman düğmeleri" ile ayarlanabilir.

### 16.3. Boss Başına Run Sayısı

Her Boss için ölçülen değer: o bölgeye bu Rebirth döngüsünde ilk girişten Boss'un kesildiği run'a kadar geçen run sayısıdır. 6 tohum üzerinden ortalama ve en yüksek değer verilir.

{{T:boss_runs}}

### 16.4. Rebirth Döngüleri

{{T:cycles}}

### 16.5. Endless İlerlemesi (tohum 1)

{{T:endless_progress}}

### 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı)

| Parametre | Şimdi | Etki |
|---|---|---|
| `wave_gap_s` | {{P:wave_gap_s}} sn | Dalga arası bekleme. +1 sn ≈ kat başına +10 sn. Run sayısını değiştirmez. |
| `slot_stagger_s` | {{P:slot_stagger_s}} sn | Yuva doğuş aralığı. Run başına toplam süreyi uzatır. |
| `floor_transition_s` | {{P:floor_transition_s}} sn | Kat geçişi yürüme animasyonu |
| `node_cost_scale` | {{P:node_cost_scale}} | +0.1 → tüm Node'lar %26 pahalı. Run sayısını **artırır**; akış kuralı yeniden doğrulanmalıdır. |

### 16.7. Bilinen Yaklaşımlar

- **Kontrol etkileri:** simülasyonda `cc_factor` ile alınan hasar azaltması olarak temsil edilir (§3.8).
- **Mekanik kartlar:** `sim_value` ile yaklaşık stat değerine çevrilir (§9.4).
- **Mouse alanı:** ek hedeflere tam hasar oranıyla, düşman yoğunluğundan bağımsız modellenir.
- **Boss yetenekleri:** ortalama DPS'i değiştirmez (bütçe kuralı, §3.4). Simülasyon yalnızca normal vuruş DPS'ini kullanır.

Bu yaklaşımların oyundaki gerçek karşılığı §15.6 test 7 ile ölçülür.

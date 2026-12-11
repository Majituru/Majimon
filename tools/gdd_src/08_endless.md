## 8. Endless Mode (F201–F999)

### 8.1. Kurallar

- **Bölgeler:** F201'den itibaren 20 bölge baştan döngüsel tekrar eder: `bölge = ((F−1) div 10) mod 20 + 1`. F201–F210 Hearthwood Village, F391–F400 Aurelia Capital, F401 tekrar Hearthwood. Boss kitleri bölgeninkidir; görsel olarak "Eternal" renk paleti uygulanır.
- **Düşman eğrileri:**
  - **HP:** aynı eğriyle devam eder: `HP = {{P:hp_base}} × {{P:hp_growth}}^(F_d − 1)`.
  - **Hasar:** F200'den sonra kat başına ×{{P:endless_dmg_growth}} büyür: `DMG = DMG(200) × {{P:endless_dmg_growth}}^(F_d − 200)`.
  - Her ikisinde de `F_d` = düşman katıdır (§8.2).
- **Coin:** her zaman **gerçek kat** `F` ile hesaplanır (×10^10 Rebirth çarpanı dahil).
- **Milestone:** F250, F300 … F950 ve **F999 Final Boss**.
  - F999, 10. katın katı olmadığı halde canavar akışından sonra bir Boss'la biter. Bu Boss Milestone kurallarını kullanır (HP ×10 ×1.3, ödül ×20, %50'de Faz 2) ve kiti Aurelia Capital'dir.
  - F999 Boss'u kesilince final sahnesi oynar, "Sonsuzluk Tamamlandı" başarımı verilir ve profil `eternity_complete = true` olur. Oyuncu Endless'ta oynamaya devam edebilir; yeni kat açılmaz.
- **RC:** F200 üstü her yeni 10'luk Boss eşiğinin **ilk** kesimi +{{P:endless_rc_per_threshold}} RC verir (F210, F220 … F990; toplam 79 RC). Profil `endless_rewarded` (ödenmiş en yüksek Endless Boss katı) tutar:
  - `yeni = max(0, (F − endless_rewarded) div 10)`.
  - Kesilen Boss katı `endless_rewarded`'dan büyükse `yeni` kadar RC verilir ve `endless_rewarded = F` yapılır.
  - Tekrar kesim, yeniden yükleme veya respec aynı eşiği yeniden ödüllendirmez (inceleme s.7).
- **Esneyen tavanlar ("tüm tavanlar esner"):**

| Tavan | Act 1–2 | Endless (F>200) |
|---|---|---|
| Realm Upgrade yumuşak tavanı (§5.2) | 20 / 100 / 250 | + {{P:endless_upgrade_cap_per_floor}} × (F − 200) |
| Armor (hasar azaltma) | %{{X:armor_cap_pct}} | %{{X:armor_cap_endless_pct}} |
| Health Regen | Max HP %{{X:regen_cap_pct}}/sn | Max HP %{{X:regen_cap_endless_pct}}/sn |
| Skill Haste | %55 (Chrono Overdrive ile %65) | %65 |
| Kritik şansı | %100 | %100 (esnemez) |

### 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme)

- **Crown başlangıcı:** Crown of Eternity alınınca profil {{P:crown_ascension}} Ascension seviyesiyle başlar. Ascension, F{{P:endless_enemy_floor_min}}'nın üstündeki her katı geri çeker (Act 2'nin son katları dahil), ama düşmanı F{{P:endless_enemy_floor_min}} statlarının altına indirmez. Böylece Endless'ın ilk katları Crown'ı yeni almış oyuncu için rahattır ve ilk Boss (F210) duvar olmaz. Stamina bütçesi Endless'ta sabittir ({{P:stamina_step_max}} basamak, §2.6); ilk Endless run'ı ölçümde ~{{X:endless_first_run_min}} dk sürer (önceki dengede 2 saatti).
- **Seviye kazanımı:** her Endless run'ında, run başındaki Endless rekorunun en fazla {{P:endless_asc_band}} kat altındaki (veya üstündeki) her Endless Boss kesimi **+1 Ascension yükü** verir. Yükler **run sonunda** profile eklenir: `asc += yük`.
- **Etki:** F{{P:endless_enemy_floor_min}}'nın üstündeki katlarda düşman `F_d = max({{P:endless_enemy_floor_min}}, F − {{P:endless_asc_floors}} × asc)` katının statlarıyla hesaplanır (Crown öncesinde asc = 0 olduğu için F_d = F). Coin'ler gerçek kattan gelir.
- **Neden dengeli:**
  - Her seviye düşmanı {{P:endless_asc_floors}} kat geri çeker, ama yük yalnızca rekorun {{P:endless_asc_band}} kat bandında kazanılır.
  - Oyuncu rekoru geçemiyorsa band içindeki Boss'ları keserek yavaşça güçlenir. Geçiyorsa band yukarı kayar.
  - {{P:endless_asc_floors}} < {{P:endless_asc_band}} olduğu için kaçak (runaway) güç oluşmaz.
  - Simülasyon: Crown'dan F999 Final Boss'una **{{X:endless_h}} saat**, {{X:endless_runs}} run (medyan {{X:endless_run_len}} dk), Ascension {{X:endless_asc}}, Eternal Power {{X:eternal_power}}.
- **Neden geometrik NC fiyatlı Ascension yok:** simülasyonda iki durumdan birine düştü. Ya tek run'da 191 → 860 kaçağı ya da tamamen duraklama oldu (bıçak sırtı). Boss-bandı kuralı her iki uçtan da güvenlidir (§18).

### 8.3. Başlangıç Katı ve Sayı Hassasiyeti

- **Başlangıç:** Endless'ta da run F1'den başlar (Momentum Climb, §2.4). Bitirilmiş bölgelerin altı atlanır (Head Start ile), kalan geçilmiş katların çoğu ezici güçle anında düşer. Boss Pass, Ascension bandındaki (rekorun en fazla {{P:endless_asc_band}} kat altı) geçilen Boss'lar için Ascension yükünü de verir. Ölçülen tırmanış medyanı ~{{X:endless_reclimb}} dk'dır.
- **Sayı türü:**
  - Tüm HP, hasar ve coin değerleri 64-bit float'tır; en büyük değer ~1.8 × 10^308.
  - F999'da coin ~10^105, Upgrade fiyatları ~10^101, düşman HP'si ~10^51 (Ascension sonrası). Float aralığı yeterlidir.
  - MC, RC, seviyeler, Ascension, kat ve eşik kimlikleri **int**'tir. "+1" farkları float'ta kaybolmaz (inceleme s.8).
- **Karşılaştırma:** satın alma kontrolü `bakiye >= fiyat × (1 − 1e−9)` ile yapılır. Böylece float yuvarlama yüzünden "yetiyor ama alınamıyor" durumu oluşmaz.

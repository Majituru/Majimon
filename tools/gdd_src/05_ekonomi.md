## 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli

### 5.1. Dört Para Birimi

| Para | Tür (Godot) | Kazanım | Harcama | Ölümde | Rebirth'te |
|---|---|---|---|---|---|
| MonCoin (MC değil, "Mon") | float | Her öldürme: `MonCoinBase(F) × rol_coin × Π(1+moncoin_pct) × 10^R × (Lucky Drop ise ×2)`. Boss: ×{{P:boss_coin_mult}} (Milestone ek ×{{P:milestone_boss_coin_mult}}). Run 0 MonCoin ile başlar (§2.4). | Realm Upgrade, birim, Evolve ücreti, Fusion ücreti | Silinir | Silinir |
| NodeCoin (NC) | float | Her öldürme: `NodeCoinBase(F) × rol_coin × Π(1+nodecoin_pct) × 3^R × (Lucky Drop ise ×2)`. Boss ×{{P:boss_coin_mult}} (Milestone ek ×{{P:milestone_boss_coin_mult}}). | Normal Node ağacı (NC Node'ları) | **Korunur** (anında profile yazılır) | Bakiye **sıfırlanır** |
| MutateCoin (MC) | int | Bir Region Boss'u bu Rebirth döngüsünde **ilk kez** kesmek: 1 MC (Mutate Abundance I: 2, II: 3). Mutate Abundance II her Rebirth başında +2 MC. | Unlock ve Evolve Node'ları (her biri 1 MC; Unlock ayrıca sırasına göre NodeCoin ister, §6.1) | Korunur | Bakiye sıfırlanır; harcananlar Node'larla birlikte sıfırlanır |
| Rebirth Coin (RC) | int | Her Rebirth +{{P:rebirth_rc_per_rebirth}} RC. Endless'ta F200 üstü her yeni 10'luk Boss eşiğinin ilk kesimi +{{P:endless_rc_per_threshold}} RC. | Rebirth ağacı; ağaç bitince Eternal Power | Korunur | **Korunur** (kalıcı) |

- **Taban eğriler:** `MonCoinBase(F) = {{P:moncoin_base}} × {{P:moncoin_growth}}^(F−1)`, `NodeCoinBase(F) = {{P:nodecoin_base}} × {{P:nodecoin_growth}}^(F−1)` (Node Overflow ile taban {{P:nodecoin_growth_overflow}}).
- **Rol coin çarpanı:** §3.2 tablosundaki `coin` sütunu (Ön Sıra 1.0, Tank 2.0, Arka Sıra 1.2, Sürü 0.4 × 3 kişi).
- **Tam sayı:** her düşüm Tam Sayı Kuralı ile tam sayıya çevrilir (§3.9); bakiyeler float tutulur ama küçük sayılarda hep tamdır. Ekranda §14.4 sayı biçimiyle gösterilir.
- **İlk run:** NodeCoin yalnızca canavar kesimiyle gelir; hiç kesim yapmayan run NodeCoin vermez, ilk run da dahil (kullanıcı kararı 12 Aralık 2026, §18). Root 1 NC'dir; ilk kesimde gelir (§6.2).
- **Endless:** coin'ler her zaman **gerçek kattan** hesaplanır; Eternal Ascension yalnızca düşman statlarını aşağı çeker (§8).

### 5.2. Realm Upgrade Menüsü (MonCoin, run içi)

{{T:upgrade_lines}}

- **Fiyat:** `UpgradeCost(satır, L) = round_coin(taban × {{P:upgrade_cost_growth}}^L)` ({{P:coin_round_below}} altında tam sayı, §3.9). L = mevcut seviye; ilk alım L=0 fiyatıdır. MonCoin kat başına ×{{P:moncoin_growth}} büyüdüğü için oyuncu kat başına yaklaşık 1 seviye alır.
- **Hasar etkisi:** `M(L) = (1 + {{P:upg_dmg_linear}} × L) × {{P:upg_dmg_step}}^(L/10)`. Üs süreklidir; Godot'ta `pow(2.0, L / 10.0)`.
- **Hero Vitality etkisi:** `V(L) = (1 + {{P:upg_hp_linear}} × L) × {{P:upg_hp_step}}^(L/10)`. Seviye alındığında Max HP artar; mevcut can da aynı miktarda artar (iyileştirme değildir, fark eklenir).
- **Pasif etkisi:** `P(L) = 1 + {{P:upg_passive_linear}} × L` (§4.4).
- **Sert tavan (karar 17 Aralık 2026, Round 47 F; Denge v3.1'in yumuşak tavanının yerine):** her satırın (Skill Mastery dahil) tavanı `{{P:upgrade_cap_base}} + Upgrade Cap I/II`'dir: Upgrade Cap I seviye başına +20 (5 seviye: 40 / 60 / 80 / 100 / 120), Upgrade Cap II +30 (5 seviye: 270; üst Node'u Upgrade Cap I; Round 56 D, karar 28 Aralık 2026: F30'dan F100'e hiçbir satır tavanda beklemesin). Endless'ta tavan `+{{P:endless_upgrade_cap_per_floor}} × (F − 200)` kadar esner. **Tavandaki satır alınmaz** (x1 / x10 / Max durur, otomatik alım geçer; `Spending.at_cap`); fiyat tavandan etkilenmez (`UpgradeCost(satır, L) = round_coin(taban × {{P:upgrade_cost_growth}}^L)`).
  - **Neden:** kullanıcı: "Önce Cap koyalım sonra oyuncu bu Upgrade cap alınca 20+ yapabilsin". MonCoin'in tavanda kalan kullanımı Evolve (tek alım; Evolved satırın tavanı +{{P:evolve_cap_bonus}}), Act 2'de Fusion tarifleri ve tavansız Fusion Power satırlarıdır (Round 56 E).
  - Arayüzde satır `Lv n/20` yazar; tavanda ayrıntı satırı altın olur ve kısa "Lv 20/20 · At cap" der (uzun "Raise with Upgrade Cap node" ipucu satırın ve düğmenin üstüne gelince çıkar; ayrıntı metni satırı asla genişletmez, fiyat düğmeleri hep ekranda kalır: Round 54), düğme MAX olur; ilk kez tavana gelen satır kılavuzu açar (Upgrade Cap Node'unu gösterir).
- **Sınıfın kendi fiyatı (kullanıcı hata listesi #4, 13 Aralık 2026 (16)):** "<Sınıf> Gücü" satırının tabanı sınıfın birim fiyat çarpanıyla (`classes.json` `price`) çarpılır, büyümesi `upgrade_cost_growth × price_step^{{P:class_power_growth_share}}`'dir (`sim.py::class_power_cost`, `Spending.base_cost` / `Spending.growth`): sınıflar aynı seviyede aynı fiyatta durmaz.
- **Görünürlük:** "<Sınıf> Gücü" satırı o sınıftan sahnede birim varken, "<Sınıf> Pasifi" satırı pasif Node'u alınmış ve sınıf sahnedeyken görünür.

{{T:upgrade_curve}}

### 5.3. Birim Eşdeğeri, Evolve ve Fusion Fiyatları

- **Birim alımı yoktur (karar 17 Aralık 2026, Round 47 A):** sınıf başına tek MajiMon; gücünün birim eşdeğeri MajiMon Power seviyesinden gelir (§4.2). Trainer I–III Node'ları MajiMon Power satırlarının fiyatını düşürür.
- **Evolve:** run'ın başlangıç katının {{P:evolve_cost_floors}} katlık MonCoin geliri × sınıfın `price`'ı × Merge Mastery × Rebirth MonCoin çarpanı (§4.3).
- **Fusion tarifi:** run'ın başlangıç katının {{P:fusion_cost_floors}} katlık MonCoin geliri × Rebirth MonCoin çarpanı, tarif başına tek alım (§4.5). **Fusion Power** satırı: {{P:fp_cost_floors}} katlık gelir × {{P:fp_cost_growth}}^L, tavansız.

{{T:unit_cost}}

### 5.4. Harcama Önceliği ve Otomasyon

Otomatik harcama (Auto-Upgrade, Auto-Evolve ve Auto-Fusion) **aynı tek algoritmayı** kullanır. Simülasyon da bu algoritmayla oynar:

1. **Evolve öncelikli:** Evolve Node'u açık her sınıfın Evolve'u (tek alım) bir adaydır; Fusion açıksa sıradaki **yeni Fusion tarifi** de aynı ağırlıkla bir adaydır (Round 56 E); fiyatı {{P:evolve_spend_weight}} ile tartılarak karşılaştırılır (en ucuz görünürse ona biriktirilir).
2. **En ucuz aday:** açık adaylar şunlardır:
   - Mouse Attack ve Hero Vitality.
   - Sahnedeki her sınıfın Gücü, Skill Mastery'si ve aktif Pasifi.
   - Evolve aşamaları (1. adım).

   En ucuz (tartılmış) aday alınır. Yetmiyorsa döngü biter.
3. **Fusion (Round 56 E; "Fusion en son" kuralının yerine):** yeni tarif adım 1'deki ağırlıklı adaydır (NovajiMon ve iki farklı element Evolved iken; henüz alınmamış, parçalarının Power seviyesi en yüksek çift önce; `FusionTable.auto_choice`, sim `next_fusion`). Alınmış tariflerin Fusion Power satırları sıradan Upgrade satırlarıdır. Otomasyon yeni tarifi yalnızca Auto-Fusion Favorite açıkken ve favorilerden alır; Fusion Reserve tariflere ayrılır.

**Oyuncu kontrolleri (karar §18):** oyunu etkileyen anahtarlar Ayarlar ekranında değil, oyun sırasında elin altında olsun diye Realm'dedir.

- **Realm Auto şeridi** (sağ panelin altı, her sekmede görünür; §12.2):
  - **Upgrades** (`ui.auto.upgrades`): Auto-Upgrade Node'u. Mouse, Vitality, Güç ve Pasif adaylarını alır.
  - Auto Majimon anahtarı yoktur (Round 47 A). Auto-Evolve (Rebirth) alındıysa Upgrades anahtarı açıkken Evolve aşamaları da alınır.
  - **Cards** (`ui.auto.cards`): Auto-Pick Cards Node'u (§9.1).
  - Kilitli anahtar soluk ve kilit simgeli görünür; üstüne gelince onu açan Node'u söyler (`ui.auto.locked`). Bir otomasyon ilk kez alındığında anahtarı açık gelir.
- **Fusion sekmesinin altı** (Act 2; Act 1'de Fusion sekmesi gizlidir):
  - **Fusion Reserve** (%0–{{X:fusion_reserve_max_pct}}, `ui.fusion.reserve`): her MonCoin gelirinin bu payı Fusion için ayrılan bir birikime (kumbara) eklenir. Otomatik harcama yalnızca kalan MonCoin'i kullanır. Fusion ücreti önce kumbaradan ödenir. Kumbara MonCoin bakiyesini aşamaz; manuel alımlar kumbarayı yok sayar.
  - **Excluded Classes** (`ui.fusion.exclude`): otomatik harcama bu sınıfları Evolve etmez. Manuel alım serbesttir.
  - Auto-Fusion Favorite anahtarı Favorites alt sekmesindedir.
- Bu seçimler profilde (`automation`) saklanır ve Rebirth'te korunur (§14.3).

**Otomatik alım en ucuzdan alır, sınırı yoktur (karar §18, 10 Aralık 2026 (6); "rekorun payına kadar" kuralının (10 Aralık 2026 (4)) yerine):** Auto-Upgrade açıkken her katta, MonCoin yettikçe **alınabilir en ucuz** satırı alır (Auto-Evolve ile Evolve de aday; Fusion Power satırları sıradan satır, yeni tarif Auto-Fusion Favorite ile; yukarıdaki harcama algoritması). Önceki alımlara, rekora ya da katın yeni olup olmamasına bakmaz; anahtar açıldığı an harcamaya başlar. Muscle Memory Node'ları, "By hand" durumu ve kılavuzu kaldırıldı. Kullanıcı: "Otomatik satın alma açınca alınabilir en ucuzdan satın almaya başlasın. Önceki satın alımlara dikkat etmesin." Oyuncunun elinde kalan işler: Evolve (Auto-Evolve'a dek), Boss'un yüklü saldırısı, sandıklar, tüccar, Node ağacı ve otomasyonu açılmamış alımlar (§3.10).

Manuel alım her zaman mümkündür. Otomatik alımlar aynı bütçeyi kullandığı için ayrı kuyruk tutulmaz: tek algoritma her MonCoin değişiminde (öldürme, kat sonu) bir kez çalışır.

**Run başı:** run seçilen başlangıç katından, açık her sınıfın tek MajiMon'u (temel formda) ve 0 MonCoin ile başlar; Head Start'ın başlangıç parası Revive durağında elle (ya da Auto-Upgrade açıkken bu algoritmayla) harcanır (§2.4).

### 5.4.1. MonCoin'e Anlamlı Harcama: Tüccar ve Skill Mastery

**Karar (§18, 9 Aralık 2026 (7), Denge v4 adım 5):** MonCoin yalnızca "en ucuz satırı al" değildir; oyuncu arada **neye yatıracağını seçer**.

**Tüccar (Merchant):**

- Savaşılan (atlanmayan ve Overrun olmayan) katlardan numarası `{{P:shop_floor_offset}}` ile bitenlerin (F5, F15, F25, …) son canavarından sonra gelir. Kart hakları 10'lu katlarda geldiği için oyuncu **her 5 katta bir** seçim yapar.
- {{P:shop_choices}} mal sunar; **yalnızca biri** alınır. Teklif, alınana ya da bir sonraki Tüccar gelene kadar bekler (HUD'daki Merchant düğmesi; ekran oyunu durdurur). Oyuncu parası yetene kadar biriktirebilir.
- Fiyat = `ware_price` = mal çarpanı × {{P:shop_price_floors}} × `Formulas.shop_price_scale(F)` (karar 13 Aralık 2026 (6): kat sayısı bölge sayacı başına {{P:shop_price_floors_step}} azalır, en az {{P:shop_price_floors_min}}; geç katlarda ~1 katın geliri) × teklifin geldiği katın toplam MonCoin geliri (oyuncunun o anki çarpanlarıyla) × {{P:shop_price_growth}}^(o maldan bu run'da alınan). Fiyat teklif anında sabitlenir: ilerledikçe gelir büyür, mal ucuzlar; erken almak pahalıdır. Run'ın **ilk tüccarı** ×{{P:shop_first_mult}} fiyatla satar (12 Aralık 2026 (3), test raporunun önerisi 6: F5'te mallar 153–192 MonCoin, oyuncunun elinde 26).
- Mallar run boyu sürer; aynı mal üst üste alınırsa bonusları **toplanır** (tek kaynak `shop`).
- Otomasyon Tüccar'dan alım yapmaz.

{{T:wares}}

**Skill Mastery (`sk:<sınıf>`):** MajiMon sekmesinde, sahnedeki her sınıf için üçüncü satır. Seviye başına o sınıfın **skill hasarı** +%{{X:skill_mastery_pct}} (Evolved formu ve içinde olduğu Fusion'lar dahil; Fusion iki sınıfın ortalamasını alır). Fiyatı diğer satırlardan çok daha dik büyür (seviye başına ×{{X:skill_mastery_growth}}) ve seviye tavanı yoktur: geç oyunda biriken MonCoin'in pahalı, sınıfa özel hedefidir.

**Simülasyon:** sim oyuncusu Tüccar teklifi açıkken gelirinin %{{X:sim_shop_save_pct}}'unu mal için biriktirir ve sıradaki tercihini (`sim_rank`) parası yetince alır; Skill Mastery "en ucuz aday" kuralına girer.

### 5.5. Matematiksel Omurga (neden bu sayılar)

- **Düşman canı:** kat başına ×{{P:hp_growth}}. MonCoin ×{{P:moncoin_growth}} ve Upgrade fiyatı ×{{P:upgrade_cost_growth}} olduğundan oyuncu her satırda kat başına yaklaşık 1 seviye alır.
  - Tek seviyenin hasar etkisi `M(L+1)/M(L)`: L=10'da ×1.13, L=30'da ×1.10.
  - Oyuncu Mouse, ordu, Güç ve Pasif satırlarını birlikte büyütür, ama run içi toplam büyüme düşman canının ×{{P:hp_growth}}'ünün altında kalır.
  - Bu açık her katta birikir ve run'ı bitirir. Bu bir **koşu içi açık** (in-run deficit) tasarımıdır (Pecorella, Math of Idle Games I).
- **İkinci fren, Stamina:** savaş açığına ek olarak her bölge bir Stamina bütçesi ister (§2.6). Tüketim bölge başına ×{{P:stamina_drain_growth}} artar; yalnızca hasara yatırım yapan oyuncu güçlü olsa da derine inemez.
- **Düşük sayılı oyun başı:** ilk Node'lar 1–2 NodeCoin'dir ve düz bonus verir (+1 Mouse hasarı, +5 can, +10 Stamina); fiyatlar ilerledikçe üstel büyür (§6.3). Benzer oyunların (Nodebuster vb.) "küçük tam sayılarla başla" yaklaşımıdır (§18).
- **Açığı kapatan kalıcı güç:** Node'lar, MC ile açılan sınıflar, Rebirth çarpanları. Node fiyatları her seviyenin hedef katından üretilir (§6.3). Böylece neredeyse her ölümde en az 1 Node seviyesi alınır.
- **NodeCoin ×{{P:nodecoin_growth}} < HP ×{{P:hp_growth}}:** aşağı katta farm yapmak NC/HP oranında verimsizdir (F100'de F1'in ~%1.6'sı). İlerlemenin yolu yeni katlardır.
- **Momentum Climb ekonomisi:** her run F1'den başladığı için oyuncu alt katların coin'ini de toplar. MonCoin ×{{P:moncoin_growth}} büyüdüğü için F1 – B−10 arasının toplamı son katların küçük bir kısmıdır. Trail Memory dalga azaltsa da katın toplam coin'i korunur (§2.4).

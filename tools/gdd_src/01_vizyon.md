## 1. Yönetici Özeti ve Oyun Vizyonu

### 1.1. Tek Cümlelik Özet

{{V1:1.1. Tek Cümlelik Özet (Elevator Pitch)|1.2. Oyun Kimlik Kartı}}

### 1.2. Oyun Kimlik Kartı

{{T:identity}}

### 1.3. Hedef Kitle ve Oyuncu Fantezisi

{{V1:1.3. Hedef Kitle ve Oyuncu Fantezisi|1.4. Tasarım Sütunları (Design Pillars)}}

### 1.4. Tasarım Sütunları

1. **Kesintisiz Gelişim Hissi (kabul ölçütü).** Bu sütun, simülasyonla doğrulanmış sayısal kurallarla tanımlanır:
   - Oyuncu neredeyse her ölümde en az 1 Node seviyesi alır. Simülasyonda NodeCoin'i yetmediği için hiç Node alamadan biten run oranı %0'dır.
   - Normal bir Region Boss'u (F10, F20, … F50/F100/F150/F200 hariç) kesmek, o bölgeye ilk girişten itibaren **en fazla 3 run** sürer.
   - Milestone Boss'ları (her 50 katta bir) biraz daha zorlu olabilir: 1–5 run.
   - Her run F1'den başlar, ama geçilmiş katlar Momentum Climb ile hızla geçilir: kesilmiş Boss'lar tekrar çıkmaz (Boss Pass), alt katlar tek seferde düşer (Blitz). Rekor Boss'un üstüne çıkış birkaç dakika sürer (§2.4).
2. **Temiz Sahne, Görkemli Etki.** Her benzersiz Majimon formundan sahnede en fazla 1 büyük sprite bulunur. Güç artışı kopya yerine Öz Birikimi (xN), Yıldız (★) ve büyüyen efektlerle gösterilir (§4.2).
3. **Esnek Build Özgürlüğü.** Act 1'de 10 Boss 10 MutateCoin verir. Oysa tüm sınıflar ve evrimler için 17 MC gerekir. Bu yüzden oyuncu sınıf çeşitliliği ile evrim derinliği arasında seçim yapar. Respec run'lar arasında ücretsizdir ve 5 Node Template bulunur.
4. **Sürtünmesiz Otomasyon.** Tekrar eden işler, sıkıcılık eşiğinden önce Node ve Rebirth ağaçlarıyla otomatikleşir:
   - **Tıklama:** Auto-Strike, ~F22.
   - **Upgrade:** Auto-Upgrade, ~F29.
   - **Kart seçimi:** Auto-Pick Cards, ~F60 (en yüksek nadirliği seçer; Realm'de aç/kapa).
   - **Birim alma:** Auto-Recruit, R1–R2.
   - **Evolve:** Auto-Evolve.
   - **Fusion:** Auto-Fusion.
   - **Node yerleşimi:** Auto-Node.

### 1.5. Kapsam Dışı Kurallar (Non-Goals)

{{V1:1.5. Kapsam Dışı Kurallar (Non-Goals)|2. Temel Oynanış Döngüsü ve Oyun Modları}}

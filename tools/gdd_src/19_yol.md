## 19. Üretim Yol Haritası ve Sürüm Geçmişi

### 19.1. Üretim Aşamaları

| Faz | Kapsam ve Teslimatlar | Başarı Kriteri (Çıkış Kapısı) |
|---|---|---|
| Faz 1: Çekirdek Prototip | 2D Top-Down sahne, Mouse Attack, 1 Bölge, 5 Monster, NajiMon + 2 Element, MonCoin/NodeCoin, temel Node Ağacı ve Revive döngüsü. | İlk 15 dakikalık oynanış döngüsünün akıcı ve tatmin edici olması; Runs-to-Afford testinin 1–3 run aralığında oturması. |
| Faz 2: Vertical Slice / Demo | İlk 3 Bölge (F1–30), 4 Element + Evolve mekaniği, Öz Birikimi (x1→x10), ilk 20 Roguelite Kartı, temel VFX/SFX, Steam Next Fest Demo paketi. | Dış test oyuncularından ortalama 45+ dk demo oynama süresi ve anlaşılır FTUE geri bildirimi. |
| Faz 3: Act 1 Tamamlanması | Tüm 10 Act 1 Bölgesi (F1–100), 50 Monster, 9 Temel Majimon + 9 Evolve, 78 Normal Node, 42 Kart havuzu, Act 1 dergi sayfası ara sahneleri. | F1'den F100 Boss'una kadar kesintisiz, Respec/Build stratejisi gerektiren dengeli Act 1 deneyimi. |
| Faz 4: Act 2, Fusion ve Rebirth | 10 Act 2 Şehri (F101–200), 50 Monster, 28 Fusion + 3'lü Birleşim Masası + Collection/Favori, 17 Rebirth Node, F200 Finali ve Endless Mode (201+). | 1.–10. Rebirth temposunun Excel modeliyle doğrulanması, otomasyon Node'larının geç-oyun yorgunluğunu sıfırlaması. |
| Faz 5: Polish & Steam Çıkışı | Tüm pixel art & ses cilası, performans/pooling stres testi (F200+), İngilizce metin redaksiyonu (oyun yalnızca İngilizce, §0.2), Steam Cloud & Başarımlar, kapalı beta denge turu. | 60 FPS hedefi, sıfır kritik kayıt/denge hatası ve Steam mağaza yayınına hazır sürüm. |

**v2.0 eki:** her aşamanın çıkış kapısına §15.6'daki ilgili kabul testleri eklenir:

- **Faz 1:** testler 1–4 ve 10.
- **Faz 2:** testler 7–9.
- **Faz 4:** testler 5–6.

"Runs-to-Afford 1–3" ölçütünün yerini §1.4'teki akış kuralları alır. Faz 4'teki "17 Rebirth Node" = 16 RC Node + Crown of Eternity; ağaç bitince tekrarlanabilir Eternal Power açılır (§7.3–§7.4).

### 19.2. Çıkış Sonrası Genişletme

Veri odaklı mimari sayesinde çıkış sonrası şu içerikler ana sistemi bozmadan eklenebilir:

- **Tier 2 ve Tier 3 Evolve Katmanları:** Her element sınıfı için ileri evrim basamakları.
- **Yeni Element Sınıfları:** 8'li temel element setine ek yeni sınıflar ve buna bağlı genişleyen Fusion tarifleri.
- **Zorluk / Ascension Katmanları:** Endless Mode oyuncuları için ek kurallar ve prestij ödülleri sunan isteğe bağlı zorluk basamakları.

### 19.3. Belge Sürüm Geçmişi

| Sürüm | Tarih | Değişiklik Özeti |
|---|---|---|
| 0.1 | Aralık 2026 | İlk planlama (RTF taslağı): temel mekanikler, 8 element, 20 bölge, 100 yaratık, 28 Fusion, Node ağacı iskeleti. |
| 0.2 | Aralık 2026 | 42 kartlık havuz ve Majimon_Sayisal_Denge_Modeli.xlsx. |
| 1.0 | Aralık 2026 | 13 bölümlük GDD formatı; UI/UX, FTUE, Sanat/Ses, Teknik, Yol Haritası. |
| 2.0 (Final) | 7 Aralık 2026 | Tek veri kaynağı (content.py) → GDD, Excel ve Godot JSON. Oyuncu güç eğrisi, simülatörle kalibre edilmiş Node fiyatları ve akış kuralları. v1 incelemesinin 36 maddesi çözüldü. Momentum Climb (Revive her zaman F1'den; Rekor Boss, Boss Pass, Blitz, Trail Memory), Prolog, kart teklif algoritması, Boss kuralları, Rebirth/Endless (Eternal Ascension, F999), kayıt şeması ve Godot uygulama rehberi eklendi. Oyun dili İngilizce olarak sabitlendi: İngilizce metin kataloğu (§21), terim sözlüğü (§0.2) ve 31 başarım eklendi. |

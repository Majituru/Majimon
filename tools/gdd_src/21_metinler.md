## 21. Ek: Oyun İçi İngilizce Metin Kataloğu

Oyunda görünen metinlerin tamamı İngilizcedir ve `godot_data/i18n/strings.csv` dosyasından okunur (§0.2, §14.6). Bu bölüm o dosyanın okunabilir özetidir ve aynı kaynaktan (`content.py`) üretilir. `{ad}` biçimindeki parçalar çalışma zamanında doldurulur. Sınıf, Fusion, bölge ve canavar adları zaten İngilizcedir; ilgili tablolarda (§4, §10) oldukları gibi kullanılır.

### 21.1. Arayüz Metinleri (`ui.*`, {{X:ui_count}} anahtar)

{{T:ui_strings}}

### 21.2. Hikâye Altyazıları (`story.*`, {{X:story_count}} anahtar)

{{T:story_strings}}

### 21.3. Node Açıklamaları (`node.<id>.desc`)

{{T:strings_nodes}}

### 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`)

{{T:strings_rb}}

### 21.5. Kart Açıklamaları (`card.<id>.desc`)

{{T:strings_cards}}

### 21.6. Steam Başarımları ({{X:ach_count}})

Koşullar kayıt dosyasındaki alanlarla değerlendirilir (§14.3): `boss:<kat>` = o Boss en az bir kez kesildi; `node:<id>` = Node alındı; `flag:<ad>` = olay gerçekleşti; diğerleri sayaç karşılaştırmasıdır. Steam API adı `ACH_<ID>` (büyük harf) biçimindedir.

{{T:achievements}}

**Oyun içi başarımlar ({{X:game_ach_count}}; karar 10 Aralık 2026 (2)):** Steam'e gönderilmez, yalnızca Ana Menü → Achievements ekranında görünür (§12). Steam başarımları belli başlı dönüm noktalarıdır; oyun içi liste daha sıktır ve küçük adımları da ödüllendirir.

{{T:game_achievements}}

### 21.7. Diğer Oyun Metinleri

{{T:strings_misc}}

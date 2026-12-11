# MAJIMON — Game Design Document v2.0 (Final)

**Tür:** 2D Top-Down Elemental-Fusion Roguelite Node-Base Incremental · **Platform:** PC (Steam) · **Motor:** Godot 4.x (GDScript)
**Sürüm:** 2.0 (Final) · **Tarih:** 7 Aralık 2026 · **Denge dosyası:** Majimon_Balance_v2.0.xlsx · **Oyun verisi:** godot_data/*.json

## 0. Bu Belge Nasıl Okunur

### 0.1. Tek veri kaynağı kuralı

Bu belgedeki **her sayı** tek bir kaynaktan üretilir: `tools/content.py`. Aynı kaynaktan üç çıktı alınır:

| Çıktı | Üreten script | Kim kullanır |
|---|---|---|
| Majimon_GDD_v2.0.md / .docx (bu belge) | tools/build_gdd.py | Tasarım ve geliştirme ekibi |
| Majimon_Balance_v2.0.xlsx | tools/build_excel.py | Denge incelemesi (canlı formüller) |
| godot_data/*.json | tools/export_json.py | Godot oyunu (çalışma zamanında okunur) |

Bir sayı değişecekse **yalnızca content.py** değişir, ardından `python tools/sim_report.py && python tools/build_gdd.py && node tools/md2docx.js && python tools/build_excel.py && python tools/export_json.py && python tools/crosscheck.py` çalıştırılır. Godot koduna sayı gömülmez; kod yalnızca JSON'daki id'leri ve formülleri bilir.

### 0.2. Oyun Dili, Kimlikler ve Terimler

**Karar (kullanıcı, 7 Aralık 2026): oyun tamamen İngilizcedir.** Bu belge tasarım dili olarak Türkçe yazılmıştır; oyuncunun gördüğü hiçbir metin Türkçe değildir.

- **Kapsam:** menüler, HUD, düğmeler, ipuçları, Node/kart/Rebirth açıklamaları, sınıf ve yetenek adları, hikâye altyazıları, başarımlar, hata/onay pencereleri ve Steam mağaza sayfası İngilizcedir.
- **Kimlikler:** tüm id'ler küçük harf, `snake_case` ve İngilizcedir (`sharp_click_1`, `rb_remembered_path`, `prismatic_resonance`). Kayıt dosyası anahtarları ve dosya adları da İngilizcedir.
- **Metin kaynağı:** oyundaki her metin `res://i18n/strings.csv` dosyasındaki bir anahtardan gelir (`keys,en`; yalnızca İngilizce sütun). Godot'ta `tr("ui.menu.revive")` ile okunur; `.gd` ve `.tscn` dosyalarına oyuncuya görünen metin yazılmaz. Tam katalog: §21.
- **Türkçe alanlar:** `content.py` içindeki `desc_tr`, `text_tr`, `name_tr` ve `theme` alanları yalnızca bu belge içindir. `export_json.py` bunları oyuna aktarmaz.
- **Biçim:** sayılar İngilizce biçimdedir (ondalık nokta: `1.25M`; binlik ayırıcı: `100,000`). Süreler `s` / `min` / `h`, yüzdeler `+25%` biçimindedir.
- **Yazı tipi:** yalnızca Basic Latin (ASCII) ve şu semboller gerekir: {{X:en_glyphs}} (§13.1).
- **Denetim:** `tools/crosscheck.py` her İngilizce metni tarar. Türkçe harf (ç ğ ı ö ş ü İ), boş metin veya izinsiz sembol bulursa üretimi durdurur (§15.6, test 11).

**Terimler (tasarım dili → oyundaki İngilizce terim):** bu belgede Türkçe geçen kavramlar oyunda aşağıdaki adlarla görünür. "Run", "Node", "Boss", "Fusion" gibi zaten İngilizce olan terimler aynen kalır.

{{T:glossary}}

### 0.3. Formül gösterimi

- `F` = kat numarası, `L` = seviye, `R` = Rebirth sayısı, `k` = o run'da o sınıftan alınmış birim sayısı.
- `Π(1+x)` = farklı kaynakların çarpımı; `Σ` = toplam. Ayrıntı: §3.6 Stat Birleştirme Kuralı.
- Tüm para ve hasar değerleri **64-bit float** olarak tutulur, ama oyuncunun gördüğü her vuruş, can, Stamina, düşüm ve küçük fiyat **tam sayıdır** (Tam Sayı Kuralı, §3.9). Node fiyatları tam sayıdır (§6.3). MutateCoin, Rebirth Coin, seviyeler ve sayaçlar **int**'tir.

### 0.4. v1.0 → v2.0 özeti

- Oyuncu güç eğrisi eksiksiz tanımlandı. Mouse, Realm Upgrade, ordu, Evolve, Fusion, kart ve Node etkileri tek bir formül zinciriyle hesaplanıyor (§3–§5).
- Node fiyatları sabit tier aralıklarından değil, **her seviyenin hedef katından** üretiliyor. Bu hedef katlar, 6 farklı tohumla çalışan denge simülatörüyle kalibre edildi (§6.3, §16).
- Kullanıcının akış kuralları kabul ölçütü olarak tanımlandı ve simülatörle doğrulandı:
  - **Kısa run, sık Node (Denge v3):** ilk run ~{{X:first_run_s}} sn sürer; neredeyse her run sonunda en az 1 Node alınıyor.
  - **Stamina:** her run'ın bir Stamina bütçesi var; derin katlar Stamina Node'ları ve doğru build ister (§2.6).
  - **Denge v3.1 (oyuncu tipi testi, §16.8):** Upgrade tavanı yumuşaktır (alım hiç durmaz, §5.2); Max Stamina Act 2'de Rebirth sayısıyla değil kesilen Boss'la büyür (§2.6); Endless girişi yumuşatıldı (§8.2). Run içinde en uzun alımsız süre {{X:idle_max_s}} sn, en uzun run {{X:run_max_min}} dk.
  - **Tam sayılar:** vuruşlar, can ve düşümler tam sayıdır (§3.9).
  - **Momentum Climb:** her run seçilen başlangıç katından (bitirilmiş bir bölgenin ilk katı) başlar; kesilmiş Boss'lar tekrar çıkmaz, ordunun erittiği katlar anında düşer.
- Floor Skip I/II Node'ları kaldırıldı. Ara sürümdeki checkpoint seçici, Stipend, Hazırlık ekranı ve telafi kartları da kaldırıldı; yerlerine **Momentum Climb** (Rekor Boss, Boss Pass, Blitz, Trail Memory) geldi (§2.4).
- **Kartlar Boss'tan bağımsız:** her 10 katta bir kart hakkı birikir; seçim ekranı kendiliğinden açılmaz, oyuncu HUD'daki Select Card butonuyla istediğinde seçer (§9.1).
- **Arayüz modern:** karakterler ve dünya pixel art; arayüz yuvarlak köşeli, yumuşak gradyanlı, Fredoka + Nunito yazı tipli (§12.2.1, §13.1).
- Belirsiz kalan tüm kurallar karara bağlandı:
  - **Kartlar:** teklif algoritması (§9.3).
  - **Kayıt:** run ortasında çıkış (§14.3).
  - **Boss:** kontrol etkileri, öfke, yetenek bütçesi (§3.4).
  - **Endless:** F999'a kadar kendi kendini dengeleyen ilerleme (§8).
- v1.0 incelemesindeki her madde §17'de tek tek karşılandı. Tüm tasarım kararları §18 Karar Kaydı'ndadır.

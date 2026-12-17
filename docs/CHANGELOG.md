# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.77 – Godot 4.8 (2026-12-17)
- Proje Godot 4.8'e geçti (`project.godot` features 4.8; CLAUDE.md / TECHNICAL sürüm satırları); `--import` dosya değiştirmedi, 56 betik hatasız yüklendi.
- 4.8 MP3'ün LAME boşluksuz başlığını (başlangıç gecikmesi + son dolgu) uygulamıyor: parça 26–45 ms uzun ölçülür; `audio.gd` döngü kaydırmasının tavanı 20 ms → `MP3_SHIFT_MAX` (50 ms, iki kare), ses testi kaydırmayı başa ve sona birlikte uygular.
- Godot tam paket 4.8'de: senaryo sayıları 4.7 ile birebir; savaş adımı 5,7 → 5,0 ms. v0.59 arşive.

## update-v0.77 – Tester bridge, step 1 (clock + observe) (2026-12-17)
- Yeni `TestBridge` autoload'u (`game/autoload/test_bridge.gd`, yalnızca debug + `--test-bridge=<port>` + `--save-dir=`): dış tester oyunu `127.0.0.1` üzerinden JSON komutlarıyla sürer; oyun durur, yalnızca `advance` ile ilerler, durum veri olarak okunur.
- Neden: ekran görüntüsüyle test anlık tepki veremiyordu (kullanıcı isteği 17 Aralık 2026); bu, tester MCP'sinin ilk adımı.
- Doğrulama: başsız oyuna bağlanıldı, ilk run başlatılıp ölüme kadar ilerletildi (10 sn savaş ~1,5 sn'de), `run_ended` olayı ve Özet ekranı okundu. Godot 4.8 ile tam paket: aşağıdaki sonuç. v0.57 arşive.

## update-v0.73 – Round 42 (Boss win + Stamina cause, tree view after Rebirth) (2026-12-14)
- Boss kesiminden hemen sonra Stamina biten run'ın Özet sebebi artık "Boss defeated, Stamina spent" (`RunState.kills_at_boss_win`); önce yenilgi gibi "Out of Stamina" yazıyordu.
- Node ağacının saklanan görünümü yalnızca aynı Rebirth sayısında geri gelir; Rebirth'ten sonra ağaç Root'ta açılır (`node_tree_screen.gd::_kept_rebirths`).
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık; yükleme 54/0; metin `--import` ile derlendi. v0.56 arşive.

## update-v0.72 – Round 41 (story panel 2 uses region art) (2026-12-14)
- Hikâye ekranının 2. paneli düz dikdörtgenler yerine o hikâyenin bölge haritasını çizer (`cutscene.gd::_draw_region`: Act 1 sonu yıkık son bölge, final Act 2, Prolog bölge 1); görsel yoksa eski şekiller.
- MC Act 1'i bitirdi: F90 ve F100 Boss'ları 3. denemede (kural); 10. bölge normal katları sim'in görmediği kalabalık hasarıyla duvar (OUTBOX, sonraki iş).
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık; yükleme 54/0. v0.55 arşive.

## update-v0.62 – Round 34 (weak point clear of the HUD, Boss HP bar, Summary guard) (2026-12-14)
- Zayıf nokta artık HUD kartlarının altına düşmüyor (`RunManager.weak_bounds` ← `world_view.gd::WEAK_SAFE`): MC'nin tıklamalarını kart yutuyordu, test tıklayıcısı arayüzü atladığı için kesebiliyordu.
- Boss savaşında üst çubuk Boss'un kalan canını gösterir (önce hep doluydu); Özet düğmeleri `P.summary_click_guard_s` tıklanmaz.
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık; yükleme 54/0. v0.53 arşive.

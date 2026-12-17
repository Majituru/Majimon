# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.83 – Tester bridge: short state, in-run distribute, settle fix (2026-12-17)
- **Ne:** `act set_brief` (yanıtlarda kısa durum, `_brief_state`), `act distribute` run'ın her anında; `_settle` sırasında `RunManager` adım atmaz (tıklama başına ~0,2 sn oyun süresi sızıyordu).
- **Neden:** ilk pencereli test oturumunda yanıtlar çok uzundu ve run içinde alım çok çağrı istiyordu; sızan süre run saatini kaydırıyordu.
- **Doğrulama:** pencereli oyunda 3 run (Prolog → F17, ilk Boss kesildi), kayıttan devam, tüccar, kart, zayıf nokta, tuşlar; tıklamada run saati değişmiyor; oyun günlüğünde hata yok. Godot test süiti çalıştırılmadı.

## update-v0.82 – Tester UI layer + windowed by default (2026-12-17)
- **Ne:** köprüye arayüz katmanı: `ui` (ekrandaki düğme / yazı listesi; `disabled`, `cut_off`, `clipped`, `raw_key` işaretleri), `ui_click` / `ui_key` (oyunun girdi yolundan gerçek tıklama ve tuş; `under`, `pressed`), `screenshot`; MCP araçları `game_ui`, `game_click`, `game_key`, `game_screenshot`. `game_launch` artık pencereli açar (kullanıcı testi izler); tıklanan yerde halka çizilir.
- **Düzeltme:** `speed` yalnız `time_scale`'i ayarlıyordu, oyun hızlanmıyordu (run saati gerçek hızda kalıyordu); artık fizik adım sayısı da çarpılır. `_settle`: durdurulan oyunda ekran yanıttaki duruma yetişir (fiyat düğmesi, kılavuz).
- **Neden:** `act` düğmenin fonksiyonunu çağırır; örtülü / ölü düğmeyi, taşan yazıyı, ham metin anahtarını göremez.
- **Doğrulama:** pencereli oyunda gerçek tıklamalarla Prolog → run → alım (kılavuz kapanır) → Esc menüsü → Özet → Node ağacında çift tıklama ile Node alımı; ekran görüntüleri alındı; oyun günlüğünde hata yok. Godot test süiti çalıştırılmadı (yalnızca test köprüsü değişti).

## update-v0.81 – Tester MCP server (2026-12-17)
- Yeni `tools/tester_mcp.py` (yalnızca standart kütüphane) + `.mcp.json`: Claude oyunu `game_launch / stop / observe / advance / hands / act / log` araçlarıyla oynar; sunucu Godot'yu kendisi başlatır, profiller ve günlükler `.tester/` altında (git'e girmez).
- Köprü: `advance` gerçek süre sınırıyla da döner (`real_limit`, varsayılan 60 sn), araç çağrısı asılı kalmaz.
- Doğrulama: sunucu stdio'dan bir MCP istemcisi gibi sürüldü (initialize, tools/list, yeni profilde ilk run: alım, hata yanıtları, günlük, kapanış); Godot tam paket 3102 geçti, bilinen 4 başarısızlık. v0.72 arşive.

## update-v0.80 – Tester bridge, step 2 (actions + hand model) (2026-12-17)
- `TestBridge` artık oyuncunun yaptığı her şeyi yapar (`_act`: alım, Evolve, Fusion, kart, tüccar, yetenek, Node, başlangıç katı, Rebirth, Auto anahtarları, kılavuz) ve saat akarken eli oynar (`_hand_tick`: tıklama hızı, ıskalama, zayıf nokta ve sandık tepkisi, yetenekler; her tıklama gerçek tıklamanın yolundan).
- `observe` sağ paneli ve Node ağacını fiyat + alınabilirlik verisiyle verir; `advance` koşulla da durur (`can_buy`, `hp<x`, `moncoin>=x`). İstek kimliği `req` oldu (`id` eylem parametresiyle çakışıyordu).
- Doğrulama: köprüden 12 run oynandı (5 tık/sn, en ucuzu alan basit oyuncu; F47, 33 oyun dk, 593 sn gerçek), oyun günlüğünde hata yok; Godot tam paket 3102 geçti, bilinen 4 başarısızlık. v0.62 arşive.

## update-v0.78 – Tester bridge, step 1 (clock + observe) (2026-12-17)
- Yeni `TestBridge` autoload'u (`game/autoload/test_bridge.gd`, yalnızca debug + `--test-bridge=<port>` + `--save-dir=`): dış tester oyunu `127.0.0.1` üzerinden JSON komutlarıyla sürer; oyun durur, yalnızca `advance` ile ilerler, durum veri olarak okunur.
- Neden: ekran görüntüsüyle test anlık tepki veremiyordu (kullanıcı isteği 17 Aralık 2026); bu, tester MCP'sinin ilk adımı.
- Doğrulama: başsız oyuna bağlanıldı, ilk run başlatılıp ölüme kadar ilerletildi (10 sn savaş ~1,5 sn'de), `run_ended` olayı ve Özet ekranı okundu. Godot tam paketinde yeni hata yok. v0.57 arşive.

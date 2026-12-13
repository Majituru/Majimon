# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.31 – Resolve halves on a new Region Boss (user decision) (2026-12-13)
- Kullanıcı kararı 13 Aralık 2026 (14) (AG Review ile iletildi): yeni Region Boss Resolve'u sıfırlamaz, yarıya indirir (`Formulas.resolve_after_run`, `sim.py::resolve_after_run`; sim'in -1 işareti yerine `resolve_new_boss`); run süresi değişmez.
- Metinler (`ui.climb.resolve_tip`, `ui.hint.resolve`), GDD 2.4 / 18, test "halves it"; çeviri yeniden derlendi.
- Hızlı sim (4 tohum): Act 1 2,8–3,2 sa (önce 3,3–3,7; hedef 2,5–7,5), normal Boss en çok 8 run, en uzun Act 1 run'ı 10,9 dk. 1284 anahtar çevriliyor, 54 betik yüklendi. v0.25 arşive.

## update-v0.30 – Round 15 (stale translation file) (2026-12-13)
- MC Round 15: Rally kılavuzu ham anahtar gösterdi: derlenmiş `game/i18n/strings.en.translation` 10:32'den beri yenilenmemişti (8 anahtar eksikti: iki yetenek kılavuzu, tavan kılavuzu, `ui.majimon.buy_n`, `ui.auto.locked_later`).
- `Godot --headless --import` ile yenilendi; CLAUDE.md'ye kural: oyun metni değişince import çalışır.
- Doğrulama: CSV'deki 1284 anahtarın hepsi çevriliyor (eski dosyada 8 eksik); oyun betikleri yüklendi. v0.24 arşive.

## update-v0.29 – Round 14b (guide parse error, boss HP between) (2026-12-13)
- AG Review 39 (yüksek): `guide_layer.gd::text` statik fonksiyonda `tr()` çağırıyordu; betik derlenmiyor, hiçbir kılavuz açılmıyordu → `TranslationServer.translate`.
- MC Round 14b: Boss canı sürü çarpanının ^`boss_horde_share` (0,5) üssüyle büyür (v0.28'de 0; F60 60M → 109M, F50 16M); kartsız da 2–4 run'da kesilebilmeli.
- AG Review 38: `BossAI.poisoned` Earth Fusion zehrini de (`<fusion>~earth`) sayar (sim zaten sayıyordu).
- Doğrulama: hızlı sim (4 tohum) Act 1 3,3–3,7 sa, normal Boss en çok 8 run; 54 oyun betiği autoload'larla yüklendi (yeni kontrol, eski hatayı yakalıyor). v0.23 arşive.

## update-v0.28 – Round 14 (boss HP without horde, later Boss Rage) (2026-12-13)
- MC Round 14: Boss canı sürü çarpanıyla büyümüyor (`sim.py::boss_hp`, `Formulas.boss_hp`; F60 195M → 60M, F50 27M → 9,9M); `boss_rage_start_s` 45 → 60.
- Hızlı sim (analyze, 4 tohum, MC'nin isteğiyle): Act 1 3,3–3,6 sa, normal Boss en çok 8 run, ilk Boss 14 dk; pacing değişmedi (sim oyuncusu Boss'larda duvara çarpmıyordu).
- Doğrulama: Godot testi yok (MC kuralı); betikler derlendi; F120 Boss canı testi yeni formüle uyarlandı. v0.22 girdisi arşive taşındı.

## update-v0.27 – Round 13 (later skill guides never showed) (2026-12-13)
- MC Round 13: Rally / Guard kılavuzu açılmıyordu: `realm.gd::guide_rect` onları HUD yerine sağ panele soruyordu, hedef bulunamayınca kılavuz görünmeden kapanıp "görüldü" yazılıyordu.
- Düzeltme: HUD'a yönlendirildi; kimlikler "new_skill_rally" / "new_skill_guard" oldu (eski profillerde yanlışlıkla görüldü sayılanlar yeniden açılır).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.21 girdisi arşive taşındı.

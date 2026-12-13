# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.33 – Round 18 (attacker cap) (2026-12-13)
- MC Round 18: saldıran sınırı: kahramana aynı anda vuran ilk `attacker_cap` (4) canavar tam, fazlası `attacker_extra_share` (0,3) vurur (`Formulas.crowd_hit_mult`, `sim.py::crowd_hit_mult`, `CombatSim.enemy_attacks`, `sim.py::fight`); kalabalık duraklaması 8'de kalır.
- Nedeni: F69 / F73'te 5–8 Ön Sıra aynı anda vurunca 5 sn'de Max HP'nin %50–59'u gidiyordu (8 gövde artık 5,2 gövde kadar vurur, ×0,65).
- Hızlı sim (4 tohum): Act 1 3,1–3,4 sa, F200 6,4–6,7 sa, normal Boss en çok 8 run; alımsız süre bir tohumda 124 sn (önce de 126 sn). Test vektörleri eklendi; Godot testi yok, betikler yüklendi. v0.28 arşive.

## update-v0.32 – ramped enemy HP whole (AG final review) (2026-12-13)
- AG Final Review (orta): bölge başı rampasında canavar canı kesirliydi (`CombatSim.add_floor`: can × ramp) → `Formulas.round_stat` (Tam Sayı Kuralı).
- MC Round 17 (kalabalık patlaması, Crowd Density metni): yalnızca yanıt, değişiklik yok (OUTBOX).
- Doğrulama: test yok; 54 betik yüklendi. v0.27 arşive.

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

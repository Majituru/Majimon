# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.86 – Round 47 D+E+F + Round 49: no stamina refill, Head Start money, hard cap 20 (2026-12-17)
- D: floor refund gone; a boss step grows Max Stamina only; drain ×~0.3. E: no start purse, start MonCoin only from Head Start I–III (10/25/60 floors). F: hard Lv 20 cap on every row incl. Skill Mastery (`Spending.at_cap`), Upgrade Cap nodes raise it, panel shows "Lv n/cap" + hint.
- Round 49: Evolve price fixed at the run's start floor; "?" has no tooltip; no xN tag on the field; Focus / Spread from the start; old saves fixed on resume (`RunManager.fix_old_army`).
- AG R47-1: every boss ability hit flashes on the hero, Breath pose pulses, the boss's normal swing waits during abilities; floor roles come in a random order (same mix). Excel cache: duplicate `t="str"` fixed (file was unreadable).
- Checks: suite 2966 pass, only the old perf test fails (5.2 ms, machine); crosscheck 48/1 — pacing (first run 62 s, first boss ~9 min, idle) is the next part (rebalance).

## update-v0.85 – Round 47 A+B: one MajiMon per class, MonCoin Evolve (2026-12-17)
- **Ne:** birim alımı kalktı: her run açık her sınıftan bir temel MajiMon ile başlar (`RunManager.start_army`); güç Power seviyesinden (`Formulas.class_units`), x1/x10/Max, Owned, ordu sayısı, Auto Majimon ve Auto-distribute yok. Recruiter → Trainer I–III (Power fiyatı), Merge Mastery → Evolve fiyatı −%8, Auto-Recruit → Veteran Squad (Power 3'ten başlar), Platoon / Legion başarımları Power 20 / 100.
- **Ne:** Evolve: Node alınmadan "?", sonra 10 parçalı MonCoin çubuğu + Evolve / ★N düğmesi (`Formulas.evolve_cost`, `Spending.evolve_price`), ★ aşamaları ×`P.evolve_cost_growth`; 9 yeni **Evolved Start** Node'u (128 Node). Fusion: yıldızı biten parça temel forma döner; Fusion gücü ★ × parçaların Power'ı. Otomatik alım Evolve'u ×`P.evolve_spend_weight` ile tartar (Auto-Evolve gerekir).
- **Neden:** kullanıcı (MC Round 47 A, B): tek Majimon, güç yalnızca Upgrade'den, Evolve Node + para, Evolved hâlde başlatan Node.
- **Doğrulama:** Godot süiti 3045 geçti, 1 kaldı (perf, v0.84'te de bu makinede 5,06 ms); tam hat; crosscheck 48'de 1 hata (ilk Boss 7,8 dk < 12 dk; önceden vardı, yeniden denge adımına kalıyor). Excel Node fiyat formülüne sıçrama tavanı ve `node_cost_lift_span` eklendi.

## update-v0.84 – Round 47 H+G+C: boss hit sync, Ironbark facing, random spawns, no hero skills (2026-12-17)
- **Ne:** Boss yetenek vuruşları ve kesilmeyen yüklü saldırı `attack` klibini önceden başlatır, darbe karesi HP düşüşüyle aynı anda (`BossAI.next_strike` / `since_strike`, `STRIKE_LEAD`; Wave Blast / Laser Rain 0,3 sn bekler); eskiden vuruş anında savunma (`skill`) klibi başlıyordu. Ironbark Colossus aynalandı (`art_anims.json` `mirror`, `art_flip.json`); öteki 9 Boss sola bakıyor.
- **Ne:** rastgele doğuş: grup / ikili yok; her gövde yuvasının ortalamasının çevresinde rastgele (`P.spawn_jitter`), Sürü gövdeleri ayrı zamanlarda, en boş şeritlerden rastgele biri; paket üyeleri bir gövde aralıklı (`member_offset`). `group_spread_s` / `swarm_delay_s` kalktı; `slot_spawn_s` sim + Godot.
- **Ne:** ana karakterin Q/W/E yetenekleri (Nova, Rally, Guard) kalktı: `HeroSkills`, HUD çubuğu, tuşlar, kılavuzlar, 2 oyun içi başarım, `skill_*` parametreleri, sim `with_hands`; Guard'sız yüklü saldırı.
- **Neden:** kullanıcı (MC Round 47 H, G, C): Boss vuruşu animasyonla tutmuyor, Region 2 Boss'u ters bakıyor, canavarlar ikişerli ve dip dibe geliyor, yetenekleri kaldıralım.
- **Doğrulama:** Godot süiti 3099 geçti, 1 kaldı (bilinen perf); yeni testler: darbe karesi, STRIKE_LEAD, doğuş aralığı, rastgelelik; tam hat + crosscheck.

## update-v0.83 – Tester bridge: short state, in-run distribute, settle fix (2026-12-17)
- **Ne:** `act set_brief` (yanıtlarda kısa durum, `_brief_state`), `act distribute` run'ın her anında; `_settle` sırasında `RunManager` adım atmaz (tıklama başına ~0,2 sn oyun süresi sızıyordu).
- **Neden:** ilk pencereli test oturumunda yanıtlar çok uzundu ve run içinde alım çok çağrı istiyordu; sızan süre run saatini kaydırıyordu.
- **Doğrulama:** pencereli oyunda 3 run (Prolog → F17, ilk Boss kesildi), kayıttan devam, tüccar, kart, zayıf nokta, tuşlar; tıklamada run saati değişmiyor; oyun günlüğünde hata yok. Godot test süiti çalıştırılmadı.

## update-v0.82 – Tester UI layer + windowed by default (2026-12-17)
- **Ne:** köprüye arayüz katmanı: `ui` (ekrandaki düğme / yazı listesi; `disabled`, `cut_off`, `clipped`, `raw_key` işaretleri), `ui_click` / `ui_key` (oyunun girdi yolundan gerçek tıklama ve tuş; `under`, `pressed`), `screenshot`; MCP araçları `game_ui`, `game_click`, `game_key`, `game_screenshot`. `game_launch` artık pencereli açar (kullanıcı testi izler); tıklanan yerde halka çizilir.
- **Düzeltme:** `speed` yalnız `time_scale`'i ayarlıyordu, oyun hızlanmıyordu (run saati gerçek hızda kalıyordu); artık fizik adım sayısı da çarpılır. `_settle`: durdurulan oyunda ekran yanıttaki duruma yetişir (fiyat düğmesi, kılavuz).
- **Neden:** `act` düğmenin fonksiyonunu çağırır; örtülü / ölü düğmeyi, taşan yazıyı, ham metin anahtarını göremez.
- **Doğrulama:** pencereli oyunda gerçek tıklamalarla Prolog → run → alım (kılavuz kapanır) → Esc menüsü → Özet → Node ağacında çift tıklama ile Node alımı; ekran görüntüleri alındı; oyun günlüğünde hata yok. Godot test süiti çalıştırılmadı (yalnızca test köprüsü değişti).

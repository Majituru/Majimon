# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.89 – Round 52: Stamina never rises, Trail Ration, Upgrade Cap I path, boss swing (2026-12-17)
- Stamina: in a run only Max grows (card / Node / boss step), the bar never goes up (`refresh_max_stamina` default false; sim `grow_stamina`); Trail Ration is now Stamina drain -15% (was +10% Max, would be dead).
- Upgrade Cap I hangs on Armor I (same parent as Head Start I), Head Start II on Head Start I; Auto-Upgrade / Auto Floor Start one cell left; prices unchanged.
- Removed unused skill_nova/rally/guard sounds (index + .wav) and 3 stale Rally/Guard comments. Boss normal swing does not wind up while an ability plays (timer capped at 0, the ability's budget push kept: boss DPS test within 5%).
- Checks: crosscheck 48/48; suite 2992 pass, only the old perf test; r47 suite + 2 new checks (Upgrade Cap I without Head Start, no swing right after an ability).

## update-v0.87 – Round 47 rebalance + R47 functional suite (2026-12-17)
- Sim rebalance after Round 47: Boss HP x72 -> x200 (F10 fell on try 1, run 4, ~9 min; now ~run 5, 12.6 min), Evolve ★ stage x4 -> x1.6 (the MonCoin sink after the hard cap), Head Start per level 10/25/60 -> 3/8/20 floors (capped every row at run start), drain base 0.3 -> 0.27; first-run target 40–90 s (Round 48).
- Why: tek MajiMon + sert tavan + no refill changed the curve; crosscheck failed first run / first boss / idle.
- New `r47` suite: MC's 9-item functional checklist headless (MC Round 50: the user plays last, MC does not launch the game). Tests: F11 drain, first-run NC adjusted.
- Checks: crosscheck 48/48; suite 2989 pass, only the old perf test fails; playtest.py 4: first boss 12.6–12.7 min, Act 1 2.8–3.7 h.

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

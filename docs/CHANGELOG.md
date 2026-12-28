# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.93 – Round 56 A: hit sync (2026-12-28)
- Back-row shots fly first: the HP drops when the bolt arrives (`CombatSim.shots`, `SHOT_S` 0.18 s; the bolt lands even if its monster died); `enemy_struck` is now always emitted in the step of the HP drop.
- Wave Blast rolls from the Boss to the hero (`BossAI.WAVE_S` 0.5 s) and hits on arrival; Laser Rain marks every beam, then strikes; ability hits carry their id (`res["ids"]`).
- Hero: red "-N" per hit (new `EventBus.hero_hit`, same-moment hits add up), hurt pose also while casting (holds 0.3 s against clicks), plain burst + tint at Minimal VFX, boss bursts x1.5.
- Checks: new `r56` suite (7 checks; 960 HP-drop steps over 10 sources x 2 VFX levels, 0 without tint + number + effect); full suite 3006 pass, only the known perf timing.

## update-v0.90 – Round 54: the 5 bugs of the Round 53 Act 1 test (2026-12-28)
- Upgrade rows: the detail label is clipped and never widens a row, so the buy buttons of all rows stay on screen at any cap text; a capped row reads "Lv n/n · At cap" (full Upgrade Cap hint = tooltip of the row and the button); long names ("NajiMon Skill Mastery") shrink to fit with the scrollbar showing (`name_room` / `name_size`).
- Achievement toast places itself: lowest free spot from the centre outward that covers no button, card or text (clipped rows / tiles ignored); a short card without description where the full one cannot fit (Node Tree top bar). Was top-centre over the Boss HP bar, tree coins and Summary title.
- ★ tag sits on its own unit's feet (never over the unit one row lower). Cutscene: pictures clipped above the text, card 1 uses region art (Act 1 end: the saved village, then the ruined region). `Telemetry._num`: mantissa/exponent by hand from 1e15 (Godot has no %e).
- Checks: new `r54` suite (8 checks, real frames; `--show` prints the measured numbers); full suite 3000 pass, only the known perf timing; crosscheck 48/48.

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

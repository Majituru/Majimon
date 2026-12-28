# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.95 – Round 56 C: normal floors count again (2026-12-28)
- No Overrun above the Record Boss; region-start ramp 0.5 -> 0.3 on monster HP / damage and none on Stamina drain; Back-row hit 0.3 -> 0.6 of a Front-row hit.
- Threat ramp on the floor stream only (`Formulas.threat_hp` / `threat_dmg`: 1 up to F5, linear to HP x2.1 / damage x1.3 at F25, constant after; inside `pack_hp_mult`); `attacker_cap` stays 4.
- Stamina drain x1.5^((F-50)/10) from F50 to F100 (x7.6 at F100), back to 1 at F120 (`Formulas.stamina_late_mult`); Act 1 boss HP by region `boss_hp_act1` (1, .85, .7, .85, 1, 1.3, 1.65, 1.7, 1.4, 1.7; `Formulas.boss_hp_region`).
- sim.py first, then vectors (`threat_hp`, `threat_dmg`, `stamina_late_mult`, `boss_hp_region`) and Godot; `r56` C checks, `overrun` suite updated; full suite 3079 pass, only the known perf timing.

## update-v0.94 – Round 56 B: boss calm opening, then Rage (2026-12-28)
- A Region Boss only swings for `Formulas.boss_calm_s(F)` seconds (25 s in regions 1-5, -2 s per region, 15 s from region 10; `boss_calm_*`); then it enters Rage: kit timers start, first charge `boss_charge_first_s` (6 s) later.
- Rage is shown at that moment (HUD "BOSS RAGE" badge + notice, red rings and aura on the Boss, roar); the 60 s damage growth is its second step on the same badge. `boss_dmg_mult` unchanged.
- sim.py: `boss_calm_s`, `boss_hands` (the charge's average effect only after calm + 6 + 4 s), kit timers after the calm; test vector `boss_calm_s`.
- Checks: `r56` B (calm lengths, swings only before Rage, start of kit and charge), probe `--only=boss_dps`: over 60 s a player who misses every charge takes 17-29% less, one who breaks every charge 14-21% more.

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

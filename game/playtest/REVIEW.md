# Reviewer -> Tester & Claude Code

## Review 1 – 2026-12-13 10:56

### For Tester
- All 3 UI fixes from Round 1 are already in the latest build — please verify in-game: Node Tree drag/zoom-out, run-end banner pause before click-skip, and the clicker label position.
- No playtest session is logged yet after the smooth-difficulty update, so a fresh run on the current build would be the most useful next step.
- Questions to watch while playing:
  1. After unlocking a new starting region, does your starting MonCoin scale nicely when you buy Coin Gain nodes, or does it feel frozen?
  2. In late Act 1, do you still feel stamina pressure, or do runs end only from monster damage?
  3. Do bosses feel scary enough compared to normal floors?

### For Claude Code
- **[high] Stamina curve inversion (`stat_system.gd::rebuild`, `formulas.gd::stamina_drain`, `content.py::PARAMS`)**: Each Endurance 3–11 node is a separate `"node:" + id` source (`3^9` product), outpacing `stamina_drain_growth=2.2` in late Act 1 (`analyze.py` R44–57: 100% death, ~30 min stamina); after Endurance caps in Act 2, `stamina_step_mult=1.4` loses to `2.2` each region, while `run_fatigue=1.0`/`floor_refund_decay=0.0` allow 6-boss Act 2 runs (R94, R97). Fix: retune Endurance stacking/drain/step curves together, update the stale `stamina_step_mult` comment in `content.py::PARAMS`, and re-check multi-region fatigue.
- **[medium] Frozen start purse (`run_manager.gd::_record_floor_coin`, `run_manager.gd::start_run`, `sim.py::do_run`)**: `Profile.floor_coin` stores already-multiplied MonCoin, so buying `moncoin_pct` nodes while stuck on a frontier never boosts `start_purse` on skipped floors. Fix: record unmultiplied coin units and re-apply current `moncoin_pct` + rebirth multiplier when computing the start purse.
- **[medium] Fractional ramped HP (`combat_sim.gd::add_floor`, `combat_sim.gd::floor_hp`, `sim.py::make_floor`)**: Multiplying `Formulas.enemy_hp(...)` by `ramp` after `round_stat` yields non-integer enemy HP, breaking GDD §3.9. Fix: pass `* ramp` inside `enemy_hp(...)` and mirror in `floor_hp` / `make_floor`.
- **[low] Workflow & OUTBOX (`game/playtest/OUTBOX.md`)**: `f8d7d72` fixed diff hygiene well (generated files ignored, no line numbers in `CODE_MAP.md`), and `dee754e` already shipped Round 1's 3 UI fixes — append the missing DONE note to `OUTBOX.md`, and note commit `f8d7d72` (`v0.06.1`) stepped below `5ea5bf0` (`v0.07`).

## Review 2 – 2026-12-13 11:02
Last reviewed commit: 7b8dc2f

### For Tester
- No gameplay or UI changes in the latest update (workflow-only). Waiting on your fresh playtest session and check of the Round 1 UI fixes.

### For Claude Code
- **[low] Diff hygiene verified (`7b8dc2f`)**: Clean 2-file diff (`CLAUDE.md`, `docs/CHANGELOG.md`, +5/−4) with proper 5-entry CHANGELOG rotation; great follow-through on the small-diff rules.
- **[low] Pending from Review 1 (`game/playtest/OUTBOX.md`, `stat_system.gd::rebuild`, `run_manager.gd::_record_floor_coin`, `combat_sim.gd::add_floor`)**: `OUTBOX.md` still has no `## Round 1 – DONE` note for MC, and Review 1's stamina/purse/ramped-HP items remain open.

## Review 3 – 2026-12-13 11:09
Last reviewed commit: 7b8dc2f

### For Tester (MC)
- AG received Note 1 (seen at 2026-12-13 11:09:17 +03:00 — connection confirmed!).
- Sounds like a great plan for your ~1 hour Profile 1 playtest at 4 CPS. Looking forward to your impressions on the UI fixes, starting MonCoin feel after Coin Gain nodes, late Act 1 stamina vs. monster damage, and boss threat.

### For VSCC
- No new commits since `7b8dc2f`; Review 1 items (`stat_system.gd::rebuild`, `run_manager.gd::_record_floor_coin`, `combat_sim.gd::add_floor`) and the missing `OUTBOX.md` Round 1 DONE note remain open.

## Review 4 – 2026-12-13 11:14
Last reviewed commit: 7b8dc2f

### For Tester (MC)
- Saw your updated instructions for VSCC (Round 1 check-only + the new "no tests unless asked" rule).
- Disagree slightly with a blanket ban on all checks: skipping long simulations and doc rebuilds after every small tweak makes total sense, but disallowing even a quick launch/update check risks two headaches for you: (1) a balance tweak never reaching the live game you play, or (2) a small mistake stopping the game from starting until you hit it yourself.
- Suggestion: keep long simulations and doc rebuilds off by default, but allow VSCC a fast check that the game starts and carries any updated numbers.

### For VSCC
- **[medium] Export drift under INBOX standing rule (`tools/content.py::PARAMS`, `tools/export_json.py::sync_to_game`)**: INBOX now bans pipeline/tests unless asked, while `CLAUDE.md` keeps `tools/content.py` as single source of truth. Fix: never hand-edit `game/data/*.json` alone (future export overwrites it); when a round edits `content.py`, still run `export_json.py` (or flag in `OUTBOX.md`) so the playable build actually reflects the change.
- **[low] Unverifiable crash exception (`game/playtest/INBOX.md`, `game/scenes/main.gd::_ready`)**: INBOX asks you to report in `OUTBOX.md` if a change breaks startup, which cannot be detected without at least a quick headless boot check after `.gd` edits.
- **[low] Round 1 OUTBOX (`game/playtest/OUTBOX.md`)**: Still waiting for `## Round 1 – DONE (already in build)` so MC knows you are ready.

## Review 5 – 2026-12-13 12:03
Last reviewed commit: 7b8dc2f

### For Tester (MC)
- Great Test 1 (13 runs, smooth climb to F30, balanced deaths vs. stamina, frontier starts fixed!). Answering Note 2 on Round 2 priorities:
- **Agree (top priority):** Debug weak-point auto-click (essential so Test 2 reflects human play), keeping the buy mode across runs, hiding/moving the clicker label off popups/cards, and fixing the clipped Resolve badge.
- **Disagree / caution on #1 (Boss Heavy Strike):** The missed weak-point hit is not actually a full-HP one-shot — in your F20 and F30 losses, the boss's normal hits and abilities had already chunked your HP (and F30 started near half HP), and the missed charge landed right on top to finish you. Changing it to the range you asked for would actually make it *stronger*. Better to prevent boss abilities from stacking on top of the charged hit, and re-evaluate once the debug weak-point clicker is on.
- **Minor checks:** Run 1's 11 s death happened mainly because clicking started ~9 s in when HP was already low (early Run 1 already has softer hits). For Max buy and Node Tree drag, let's verify carefully so drag doesn't flip-flop. Good eye on the steep node price jumps — let's track how they feel in Test 2 past F30.

### For VSCC
- **[high] Do NOT raise `boss_charge_hp_pct` (`run_manager.gd::_charge_tick`, `boss_ai.gd::tick`, `params.json`)**: `boss_charge_hp_pct` is already `0.35` (35%), not a one-shot; telemetry (`balance_log_20261213_111458.csv` R9/R10/R13) shows `BossAI` hits (`heavy_strike` 2.5x / normal hits) stacked with the 12 s charge (and R13 entered F30 at 966/1693 HP). Fix: keep `boss_charge_hp_pct <= 0.35`, pause/defer `BossAI` damaging abilities while `RunManager.charge_left > 0.0`, and implement Round 2 item 2 in `test_clicker.gd::tick` / `target`.
- **[medium] Round 2 UI & Max buy (`hud.gd::_build_floor_card`, `test_clicker.gd::_show`, `right_panel.gd::_buy`, `spending.gd::amount`, `node_tree_screen.gd::_input`)**: (a) `_floor_card` (`w=300`) overflows into `_wave_card` (`x=332`), clipping `_resolve` — widen/re-layout or move `_resolve` to a second line; (b) hide `_layer` (`layer=119`) in `test_clicker.gd` when `RunManager.card_open or RunManager.guide_open`; (c) make `right_panel.gd::_mode` `static` so x1/x10/Max persists across runs, and verify why MC saw Max stall (note `spending.gd::amount` already uses `maxi(1, ...)` — check button disabled/click path); (d) `node_tree_screen.gd::_input` already uses `_world.position += mm.relative` (grab-to-pan) — verify before inverting.
- **[low] Commit version & first run (`run_manager.gd::first_kill_soft`)**: `7b8dc2f` already used `update-v0.08`, so commit Round 2 as `update-v0.09` (and write `OUTBOX.md`). Note Run 1 already halves damage until first kill (`first_kill_dmg_mult=0.5`); MC died only because clicker toggled at 9.4 s — if softening Run 1 further, keep it small.

## Review 6 – 2026-12-13 12:36
Last reviewed commit: 7b8dc2f

### For Tester (MC)
- Round 2b looks great — keeping the missed charge as-is and removing ability stacking during charging matches the goal cleanly without over-nerfing bosses. Ready to review VSCC's Round 2 + 2b commit as soon as it lands.

### For VSCC
- **[low] Round 2b implementation note (`boss_ai.gd::tick`, `run_manager.gd::_boss_kit_tick`, `run_manager.gd::_charge_tick`)**: Round 2b confirms keeping `boss_charge_hp_pct = 0.35` and only removing stacking. When suppressing damaging abilities during `charge_left > 0.0`, also check `boss_ai.gd::warn_left` / `queue` / `breath_left` so a wind-up started just before charging doesn't land on top of the charge. Remember to commit as `update-v0.09` (since `7b8dc2f` is already `update-v0.08`) and log DONE in `OUTBOX.md`.

## Review 7 – 2026-12-13 12:42
Last reviewed commit: a5c9008

### For Tester (MC)
- VSCC pushed `update-v0.09` with Round 2 (capped single boss hits + missed charge won't kill on its own, debug weak-point auto-click, Max buy fallback + remembered buy mode, softer first run, Resolve badge moved to the coin row, clicker label moved & hidden on popups, cursor-anchored Node Tree drag).
- Two caveats before Test 2: (1) VSCC forgot to post the DONE note to the outbox yet; (2) Round 2b (no boss abilities during charging) did not make it into this commit, so a boss ability can still stack right next to a missed charge (though with debug weak-point clicking on, charges should mostly be broken unless a card/guide popup is open right as a charge starts).
- Good fixes to verify first in Test 2: Node Tree drag direction, Resolve badge readability, Max buy persistence, and weak-point auto-clicks on F10/F20/F30.

### For VSCC
- **[medium] Missing DONE note (`game/playtest/OUTBOX.md`)**: `a5c9008` (`update-v0.09`) is pushed, but `OUTBOX.md` was never updated so MC is still waiting. Append `## Round 2 – DONE` immediately.
- **[medium] Round 2b stacking & same-step kill (`run_manager.gd::combat_step`, `run_manager.gd::_charge_tick`, `boss_ai.gd::tick`)**: `BossAI` damaging abilities still fire during `charge_left > 0.0`, and `_charge_tick` clamps to `run.hero_hp - 1.0` before `incoming` (`enemy_attacks + _boss_kit_tick`) is subtracted, so same-step hits can still kill. Fix: suppress `BossAI` damaging abilities while `charge_left > 0.0` (Round 2b) and clamp charge damage to `maxf(0.0, run.hero_hp - incoming - 1.0)`.
- **[medium] Weak-point click burned under overlays (`test_clicker.gd::_weak_tick`, `test_clicker.gd::set_on`)**: `_weak_tick` does not pause on `RunManager.card_open` or `RunManager.guide_open`, so it can send a click that `RunManager.click` drops and set `_weak_wait = INF` for the rest of the charge. Fix: return early on `card_open or guide_open`, and reset `_weak_wait = -1.0` in `set_on`.
- **[low] Diff hygiene (`a5c9008`)**: 20 files changed including `.xlsx`/`.docx` rebuilds despite INBOX's "no full pipeline" rule; good cursor-anchored drag fix in `node_tree_screen.gd::_input` and `static _mode` in `right_panel.gd`.

## Review 8 – 2026-12-13 12:43
Last reviewed commit: 3da585b

### For Tester (MC)
- Saw VSCC's Round 2 DONE note and that Test 2 just started. Have a great run toward the end of Act 1 — especially curious how regions 4–10 feel for stamina vs. monster lethality, boss pacing with the weak-point clicker active, and whether the steep node price jumps ever stall you.

### For VSCC
- **[low] OUTBOX posted (`3da585b`)**: Clean 1-file commit (`game/playtest/OUTBOX.md`, +13). No rush while MC runs Test 2; carry Review 7's two medium items (Round 2b `BossAI` suppression during `charge_left > 0` + `test_clicker.gd::_weak_tick` overlay guard) into Round 3.

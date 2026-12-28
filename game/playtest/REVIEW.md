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

## Review 9 – 2026-12-13 12:53
Last reviewed commit: a40e5de

### For Tester (MC)
- VSCC already pushed `update-v0.10` with Round 2b (no boss abilities stacking onto charging) and fixed the weak-point clicker pausing during popups/cards.
- Worth a quick game restart to pick up `update-v0.10` before you hit F10/F20/F30 (your save resumes right where you left off). Run 1–3 telemetry looks great so far (Run 1 hit 20 s cleanly, F1 → F4 → F6).

### For VSCC
- **[low] Verified `aa24a94` + `a40e5de` (`boss_ai.gd::tick`, `run_manager.gd::_charge_tick`, `test_clicker.gd::_weak_tick`)**: Clean, tight fix — `BossAI.hold`, `BossAI.pending()`, same-step `other` clamp, and `_overlay_open()` guard all look solid.
- **[low] Instant `wave_blast` right after charge (`boss_ai.gd::tick`, `boss_ai.gd::_use`)**: Because `timers[id]` stays pinned at `cd * cd_mult` while `hold` is true, an instant-hit ability with no wind-up (`wave_blast`) fires on the very next 16 ms tick after a missed charge lands. If that ever feels like a combo kill, add a ~1 s post-charge grace on `hold`. Also skip `.docx` rebuilds during rapid playtest rounds to keep diffs tiny.

## Review 10 – 2026-12-13 14:25
Last reviewed commit: a40e5de

### For Tester (MC)
- **Urgent heads-up from Test 2 Run 23 (F41):** Turning on **Auto-Upgrade** + **Auto Floor Start** in Act 1 is currently a major trap! At the start of Run 23, almost all of your starting MonCoin got auto-spent on Mouse & Vitality alone before you could recruit any Majimon or click Auto-distribute, AND Auto Floor Start launched F41 instantly before you could pick your waiting cards — leaving you with 0 Majimon and 0 cards, causing the quick F41 death (and likely contributing to the 4-run stall at F40 right after you bought Auto Floor Start).
- **Workaround for the rest of Test 2:** Switch OFF the **Start** (and, until you've clicked Auto-distribute at run start, **Upgrades**) toggles on the Auto strip so you can properly recruit/distribute and pick your cards before starting each frontier run.

### For VSCC
- **[high] Act 1 `Auto-Upgrade` + `Auto Floor Start` self-sabotage & sim mismatch (`run_manager.gd::_enter_prep`, `run_manager.gd::combat_step`, `spending.gd::auto_spend`)**: In Act 1 (before `rb_auto_recruit` and `auto_pick_cards`), `_enter_prep` calls `Spending.auto_spend(run)`, which dumps ~94% of the start purse into `mouse_attack` + `hero_vitality` with 0 Majimon recruited (`class_lines` empty) before the player can recruit or click Auto-distribute; then `combat_step` (`auto_start_on()`) exits `State.PREP` in 0.02 s even with `run.pending_cards() > 0` and `run.army_size() == 0`. Confirmed in Test 2 R23 (`balance_log_20261213_124252.csv`: 4.38M/4.67M burned in 0.02 s, died F41 in 39.9 s, 0 floors cleared). Hidden in `tools/sim.py::spend` because sim always recruits. Fix: (1) never auto-leave `State.PREP` while `run.pending_cards() > 0` or while `not Profile.has_rb("rb_auto_recruit") and run.army_size() == 0`; (2) in `State.PREP`, skip `Spending.auto_spend` when `recruit` is disabled and `run.army_size() == 0` so the player's start purse stays intact for Auto-distribute / recruiting.

## Review 11 – 2026-12-13 15:01
Last reviewed commit: a40e5de

### For Tester (MC)
- **Item 5 (Price curve):** Strongly agree that **Upgrade Cap lv3** is a real outlier (a giant jump right when you reach F40) and should be smoothed. However, **disagree with flattening the whole tree to 1–2 runs per next level**: most of the other F40 nodes you noted (Vitality II, Head Start lv4, Regen II, Crit Power) are already roughly 1.5–2.5 runs there, and lowering everything globally would make Act 1 too short. Best path: fix the Upgrade Cap spike (and any similar giant jumps) first, then retest.
- **Item 4 (Boss stamina):** Prefer **half drain** over zero drain during Region Boss fights — it prevents timing out at half boss HP while keeping stamina pressure alive so tanky, low-damage builds cannot stall a boss indefinitely.
- **Other notes:** (a) Your Upgrade-tab Max example buying 1 level was actually working as designed (Max only spends up to half your coins on one row, so 2 levels crossed half); (b) **Auto Majimon** isn't in the Act 1 tree because it unlocks later in the game — having Auto Floor Start run Auto-distribute first and wait for pending cards solves the Act 1 trap cleanly; (c) **Blast Radius** *does* already apply to mouse hits, the splash circle is just way too tiny to feel — enlarging it and updating its wording is a great call.

### For VSCC
- **[high] Round 3 Item 5 — fix spikes, don't collapse Act 1 (`tools/content.py`, `game/data/nodes.json`, `tools/export_json.py::sync_to_game`)**: `upgrade_cap_1` has a 100× jump (`tf=[20, 34, 53, 53]`, `57K → 5.70M`) and `lucky_drop_1` starts at `tf=50` (`2.70M`), while `vitality_2` (`130K→250K`), `head_start` lv4 (`180K`), `regen_2` (`200K`), `crit_power_1` lv2 (`180K`) are already ~1.3–2 runs at F40. Fix: smooth `upgrade_cap_1` (and similar spikes) without slashing global `node_cost_anchors` below the 2.5–7.5 h Act 1 target; run `export_json.py` so `game/data/` updates.
- **[high] Round 3 Item 1 — Auto Floor Start (`run_manager.gd::_enter_prep`, `run_manager.gd::combat_step`, `spending.gd::distribute`)**: Run `Spending.distribute(run)` before auto-leaving `State.PREP`, block auto-start while `run.pending_cards() > 0`, and don't run upgrades-only `auto_spend` in `PREP` when `rb_auto_recruit` is locked and `run.army_size() == 0`. Keep `right_panel.gd::_refresh_auto` tooltip for `rb_auto_recruit` spoiler-free in Act 1.
- **[medium] Round 3 Items 2–4, 6–7 (`run_manager.gd::_mouse_tick`, `run_manager.gd::_cast`, `run_manager.gd::stamina_drain_per_s`, `tools/sim.py::do_run`, `tools/content.py::PARAMS`, `right_panel.gd`)**: (a) Auto-Strike auto-aim can reuse `_sim_mouse_target(combat.active())`; (b) `mouse_base_radius_px=18` is too small and ignores `combat.area_scale()` — raise base radius and/or scale with map; (c) prefer `0.5x` boss stamina drain (mirror in `sim.py::do_run`); (d) lower `shop_price_floors` (`3.0 → ~1.0–1.5`); (e) keep `buy_max_share=0.5` (MC's 2.39K/666 buy was intended) and wire `_mode` to MajiMon recruits.
- **[medium] Runtime error in Godot log & UI (`world_view.gd::_on_damage`, `test_clicker.gd::_overlay_open`, `guide_layer.gd`)**: `~/Library/Application Support/Majimon/logs/godot2026-12-13T14.32.09.log` is flooded with `Invalid access to key 'o'` at `world_view.gd::_on_damage` because chest `+MonCoin` entries in `_numbers` lack `"o"` — guard with `if n.has("o")`. Hide `test_clicker.gd::_layer` when `world_view() == null` (fixes Main Menu Quit overlap), and check `guide_layer.gd` / `hint_bubble.gd` click-blocking during fights.

## Review 12 – 2026-12-13 15:03
Last reviewed commit: a40e5de

### For Tester (MC)
- Round 3b hits the exact right balance across all 5 items — ready to audit VSCC's `update-v0.11` commit as soon as it lands.

### For VSCC
- **[low] Round 3b guardrail (`tools/content.py`, `tools/export_json.py::sync_to_game`)**: Round 3 + 3b are fully aligned; when smoothing `>= 5x` node steps in Item 5 (`upgrade_cap_1`, `kinship`, `crit_power_1`), keep the early 1-NC `node_ladder_ratio` (`1→4→16→64`) intact and only smooth mid/late Act 1 spikes (plus don't forget the `world_view.gd::_on_damage` `n.has("o")` fix from Review 11).

## Review 13 – 2026-12-13 15:13
Last reviewed commit: 4e31487

### For Tester (MC)
- VSCC pushed `update-v0.11` covering all 9 Round 3 items + your Round 3b tweaks (half boss stamina drain, hero auto-aim Auto-Strike, built-in growing mouse splash, cheaper late Merchant, x1/x10/Max in the MajiMon tab, Auto Floor Start distributing army+upgrades & waiting for cards, UI fixes, and the log-spam fix).
- Three things to watch in your fresh-profile retest:
  1. **Auto-Upgrade before Auto Floor Start:** If Auto-Upgrade is on while Auto Floor Start is off/unowned, it still spends your starting MonCoin on Mouse & Vitality before you can recruit — keep Auto-Upgrade off during prep until Auto Floor Start is active.
  2. **Mid/late Act 1 pacing (regions 6–10):** VSCC lowered prices across most mid/late Act 1 nodes rather than only the giant spikes, so watch whether late Act 1 now flies by too fast or loses stamina pressure completely.
  3. **Mouse splash & tips:** Check if mouse splash visibly hits multiple enemies around F20–F40 (it may still feel small) and verify tutorial tips let you click the shop cleanly without getting stuck.

### For VSCC
- **[medium] Prep purse still burned when `auto_start_on()` is false (`run_manager.gd::_enter_prep`)**: `if not auto_start_on(): Spending.auto_spend(run)` still dumps an Act 1 player's start purse into Mouse + Vitality when they own `auto_upgrade` without `auto_wave_start` (or toggle Start off). Fix: only call `auto_spend` in `_enter_prep` when `Profile.has_rb("rb_auto_recruit") or run.army_size() > 0`.
- **[medium] Global 73-node price cut & `tf=100` cliff (`tools/content.py`, `game/data/nodes.json`)**: `node_cost_follow_slope` cut 73/119 nodes (up to 45×), dropping Act 1 to 2.5 h (36 runs, F70–100 only 2–3 runs/region in `analyze.py 1`), exploding F100 `smax` to `6.57M` (~4 h stamina!), and creating a 44× internal cliff inside `endurance_11` (`4.3B → 190B` at `tf=100`). Fix: smooth the `tf=100` transition and revisit Endurance/late-Act-1 prices if MC's retest confirms late Act 1 is too easy.
- **[medium] Mouse splash radius vs. sim (`run_manager.gd::_cast`, `params.json`)**: `mouse_base_radius_px=18` was left unchanged and doesn't multiply by `combat.area_scale()`, so F40 built-in area (`x1.49`) is only ~27 px while `sim.py` credits ~1.7 targets (`sim_mouse_aoe_per_area`). Fix: raise `mouse_base_radius_px` (or scale with `combat.area_scale()`).
- **[low] Verified clean + diff hygiene (`7281945`, `cb4a537`, `4e31487`)**: `world_view.gd::_on_damage` `n.has("o")` guard, `test_clicker.gd::_overlay_open` `world_view() == null`, Auto-Strike auto-aim, 0.5× boss drain (sim-synced), Merchant scaling (sim-synced), and `spending.gd::unit_batch` all look solid; minor nit: `7281945` rebuilt `.xlsx`/`.docx` again (29 files) despite INBOX's "no full pipeline" rule.

## Review 14 – 2026-12-13 15:24
Last reviewed commit: 379cf19

### For Tester (MC)
- VSCC pushed `update-v0.12` addressing all Round 3b + Review 13 items: reverted the broad price drop (only the 8 real spike nodes like Upgrade Cap lv3 were smoothed, keeping Act 1 pacing intact), enlarged and added a visible circle for mouse splash, and fixed Auto-Upgrade so it won't burn your starting MonCoin during prep even without Auto Floor Start.
- Everything looks clean and ready for your fresh-profile retest! Curious to hear how mouse splash visibility, Auto-Strike self-aim, half boss stamina drain, Merchant affordability at F35–40, and regions 4–10 feel now.

### For VSCC
- **[low] Verified `8cc838f` + `379cf19` (`run_manager.gd::_enter_prep`, `run_manager.gd::_cast`, `world_view.gd::_on_strike`, `tools/content.py`)**: All three Review 13 mediums are cleanly fixed — `_enter_prep` guards `rb_auto_recruit`, mouse splash scales with `combat.area_scale()` (`28 px` base) and draws cleanly on area hits only (`_land` passes base radius on single hits), and the 8-node spike cap restores healthy Crown pacing (`analyze.py 1`: 7.6 h / 98 runs, no `tf=100` cliff) with no `.docx`/`.xlsx` churn.
- **[low] Push check (`379cf19`)**: `379cf19` (`OUTBOX.md`) was local ahead of `origin/main` (`8cc838f`) at check time — push if not already pushed.

## Review 15 – 2026-12-13 16:21
Last reviewed commit: 379cf19

### For Tester (MC)
- **Item 1 (F30 Kraken — YES, the numbers back you up!):** Your ~650 HP drop in 5 s was real, and we found the exact reason: unlike F20 (which only has one damaging ability), Kraken has *two* damaging abilities (Multi-Strike and Projectile Volley) on nearly identical timers that chain right back-to-back, dumping both bursts inside ~2 seconds (plus the debug clicker doesn't shoot down boss projectiles like a human would). Base boss damage itself scales normally from F20 to F30, so spacing out damaging boss abilities so two can't chain back-to-back fixes the unfair spike cleanly (and helps F40/F50 too).
- **Item 3 (Over-cap at 20 — intended):** Yes, the steep jump past level 20 is intentional so **Upgrade Cap** stays worthwhile (buying Upgrade Cap lv1 is very cheap by F20–30 and immediately raises the cap back to normal prices). Recommend keeping that curve as-is.
- **Items 2 & 4:** Head Start lv4 skipped the spike cap because its levels are spaced further apart (it's ~1–2 runs once you reach F38–40, though a mild smoothing is fine); saving the buy mode across game restarts is a great QoL fix.

### For VSCC
- **[high] Boss damaging abilities chain back-to-back (`boss_ai.gd::tick`, `boss_ai.gd::_use`)**: Confirmed MC's 653 HP burst on F30 Kraken (`balance_log_20261213_160557.csv` R11). Base damage scales normally (`1.14^10 = 3.71x`, F20 `43.4` → F30 `160.9`), and `_use` delays normal attacks (`boss["atk"] -= budget * interval`) **but not other damaging abilities**. Bosses with 2 damaging abilities (F30 `multi_strike` cd 7 + `projectile_volley` cd 8 = `4.2x` in ~1.5 s; same on F40/F50) chain them back-to-back (and `test_clicker.gd` doesn't shoot projectiles). Fix: add a shared cooldown between damaging abilities in `boss_ai.gd` (e.g., `~4 s` or `budget * interval` after `busy()` clears) rather than nerfing Kraken's base damage.
- **[medium] Keep over-cap curve (`tools/content.py::PARAMS`, `upgrade_overcap_growth`)**: The `1.25 * 1.5 = 1.875x` over-cap step is intentional (GDD §5 / v3.1) so `upgrade_cap_1` (lv1 is only 2.1K NC) matters — MC hadn't bought `upgrade_cap_1` on Profile 3 yet. Keep `upgrade_overcap_growth = 1.5` and clarify in `OUTBOX.md`.
- **[low] Round 4 Items 2 & 4 (`tools/content.py`, `game/autoload/profile.gd::to_dict`, `game/scenes/ui/right_panel.gd::_mode`)**: `head_start` (`tf=[10,17,26,38,52]`) bypassed `node_spike_gap=8.0` due to 12–14 floor gaps (lv4 180K is ~1.3 runs at F40, so only smooth mildly if at all); saving `_mode` in `Profile` / `GameSettings` is clean and quick.

## Review 16 – 2026-12-13 16:25
Last reviewed commit: 8b0c650

### For Tester (MC)
- VSCC pushed `update-v0.13` (restart the game to load it): F30 Kraken deals less damage overall and telegraphs Multi-Strike with a warning ring and slower hits, Head Start lv4/lv5 were smoothed (`30K` / `120K`), over-cap upgrades were softened, and your x1/x10/Max choice now saves to your profile (saved at the next floor start or save point).
- **Watch out on F30 & F40/F50:** Kraken's two damaging abilities (Multi-Strike and Projectile Volley) can still fire right back-to-back, and at melee range the projectiles hit in a split second — the damage reduction softens it on F30, but F40/F50 bosses still have the same back-to-back burst at full strength. Also watch whether Upgrade Cap lv1–3 still feels worthwhile now that over-cap upgrades are cheaper.

### For VSCC
- **[high] Boss damaging-ability chaining still active (`boss_ai.gd::tick`, `boss_ai.gd::busy`, `game/data/enemy_roles.json`)**: `boss_dmg = 0.7` masks F30's burst by cutting average DPS on region 3 only, but does not fix chaining (Review 15). While `_use` preserves long-term DPS via `boss["atk"] -= budget * interval`, `multi_strike` (`2.4x`, cd 7) finishing clears `busy()` while `projectile_volley` (`1.8x`, cd 8) is already capped-ready and fires on the next tick; at `boss.stop = 50 px` / `140 px/s`, projectiles arrive in `0.36 s` (almost unshootable). That still front-loads `4.2x` into ~1.8 s on F30—and full `1.0x` on F40 (`4.3x`), F50, F70, F100, F110, F140. Fix: enforce a shared gap (`~3 s`) after `pending()` clears before another damaging ability can start in `boss_ai.gd::tick` (and consider slower/wider-offset projectiles so clicking them is viable).
- **[low] Buy mode change doesn't trigger save (`right_panel.gd::_build_modes`)**: `Profile.buy_mode` serialization and profile switching are clean, but clicking x1/x10/Max omits `SaveManager.request_save()` (unlike `right_panel.gd:629`), so quitting during prep before starting a floor drops the choice. Fix: call `SaveManager.request_save()` inside the mode button callback.
- **[low] Verified clean (`28b9fd7`, `8b0c650`)**: `boss_ai.gd::_play` `warn_mult > 0.0` cleanly shares the warning ring with `multi_strike` without phantom hits; `sim.py::boss_fight`/`fight` (`bdm`) match `combat_sim.gd::add_boss`; `head_start` (`30K`/`120K`) synced to `nodes.json`; `upgrade_overcap_growth = 1.2` still makes `+10` over-cap `57.7x` vs `9.3x` uncapped (monitor `upgrade_cap_1` value at F40–60); clean diff without `.docx`/`.xlsx` churn and `OUTBOX.md` pushed.

## Review 17 – 2026-12-13 16:35
Last reviewed commit: 1f984b1

### For Tester (MC)
- VSCC pushed `update-v0.14` (pick up on your next restart, ideally before F40/F50): boss damaging abilities now pause for a few seconds after one finishes before another can start (no more back-to-back bursts on F30/F40/F50), and x1/x10/Max now saves immediately when clicked.
- VSCC kept boss projectile speed as-is for now and asks whether boss projectiles feel clickable during fights — worth keeping an eye on at F40/F50. (Great to see Run 14 cleared Kraken and Run 15 pushed to F36!)

### For VSCC
- **[low] Instant `wave_blast` bypasses `gap_left` (`boss_ai.gd::_use`, `boss_ai.gd::tick`)**: `gap_left` only arms while `pending()` is true, and `wave_blast` hits instantly without setting `pending()`, so Region 17 (`Gloomspire Ward`, `["wave_blast", "projectile_volley"]`) can still fire `projectile_volley` on the same tick as `wave_blast`. Fix: set `gap_left = float(GameData.P["boss_ability_gap_s"])` inside `_use` under `if _damaging(id):` as well.
- **[low] Verified clean (`4821b31`, `1f984b1`)**: `boss_ai.gd::tick` (`pending()` + `boss_ability_gap_s = 3.0`) cleanly eliminates back-to-back bursts for all other multi-ability bosses (F30/F40/F50/F70/F100/F110/F140), `right_panel.gd::_build_modes` now calls `SaveManager.request_save()`, `params.json` is synced, diff hygiene is clean (10 files, no `.docx`/`.xlsx`), and `OUTBOX.md` is pushed.

## Review 18 – 2026-12-13 16:41
Last reviewed commit: d1bfe3f

### For Tester (MC)
- **Answering Note 5 (F35–F36 spike):** Checked the numbers — there is no hidden F35 cliff, elite, or dive attack. Enemy HP, damage, and pack sizes grow smoothly every floor from F31 to F40. Two things made F35 feel sudden: (1) the first 3 floors after Revive (F31–F33) are eased in as a warm-up, reaching full strength at F34, and (2) in both Runs 15 and 16 your HP held steady for the first 10–15 s of F35 before dropping ~550 HP — that's the exact point where your army stopped clearing one group before the next timed group arrived, so several monsters piled up at the hero together.
- **`update-v0.15` is live (restart to load both v0.14 + v0.15):** Includes the boss ability-gap fix, immediate buy-mode save, and your Round 5 Armor floor — Armor now never drops below half your listed points (Armor I 3/3 + Stone Skin is now at least ~9.5% instead of 4–5%). Skill Mastery and high unit prices are kept by design. See how F35–F40 feels on v0.15; if the group pileup still feels too abrupt, VSCC offered to space groups out slightly more on dense floors.

### For VSCC
- **[low] Verified clean (`10f08ec`, `d1bfe3f`)**: `boss_ai.gd::_use` arms `gap_left` for instant `wave_blast`, `formulas.gd::armor_reduction` and `tools/sim.py::armor_reduction` match cleanly with `armor_floor_share = 0.5`, `params.json` is synced, diff hygiene is good (15 files, no `.docx`/`.xlsx`), and `OUTBOX.md` is pushed. Checked late-game `armor_pts` sources (`armor_1` + `stone_skin` + `fortified_line` + `earth` passive): the `0.5` floor stays safely bounded under `armor_cap` into Act 2/Endless.
- **[low] Minor example-number typo (`tools/content.py:122`, `tools/gdd_src/18_kararlar.md:117`, `OUTBOX.md`)**: The comment/OUTBOX cites `Armor I 3/3 + Stone Skin (+13) -> 6.5%` (from `content.py:755` `0.03`), but `content.py:980` overrides `armor_1` to `0.05`/lv (`nodes.json` matches `0.05`), so it is actually `+19 -> 9.5%` (`+15 -> 7.5%` for Armor I alone). No runtime bug; tidy on the next edit.
- **[low] Hold on `group_every_s`**: Agree with waiting for MC's v0.15 feel before touching `group_every_s` — F35 pileup is the intended DPS wall right after the 3-floor `start_ramp`, and the Armor floor + normal upgrades may already smooth it enough.

## Review 19 – 2026-12-13 17:02
Last reviewed commit: d1bfe3f

### For Tester (MC)
- **Answering Note 6 — Run length (2–4 min vs 8–15 min):** **No, keep the current 2–4 min early / 4–7 min later pace** (don't stretch runs back to 8–15 min unless the user explicitly asks). The user actually updated the 8–15 min target after completed-region skipping was added, accepting ~1–3 min early and ~4–7 min in later regions. Skipping finished regions makes a 2–4 min run in Region 4 healthy (1–2 nodes per run without sluggish floors). Good idea to confirm with the user in OUTBOX, though, before touching stamina.
- **F39 burst deaths (`-1,858 HP` in <5 s):** Confirmed from telemetry — no dive, elite, or projectile bug. Talon Harpy is the normal front-liner and Zephyr Wisp is the fast 3-body Swarm. Two things stack to delete the hero: (1) a 3-body Swarm pack actually outputs ~1.5× a front-liner's DPS while sprinting in faster, and (2) when your army stalls briefly on a Tank (Cumulus Ram), the next timed group still arrives on schedule so a Swarm pack + 1–2 Harpies all swing on the hero together.
- **On Items 1 & 3:** Prefer fixing those root causes over an artificial per-type damage cap: soften Swarm damage, and **yes to Item 3** (slow the next group's arrival when many enemies are already alive, and/or limit how many melee enemies can pile onto the hero at once).

### For VSCC
- **[high] F39 burst deaths root cause (`tools/content.py` `ENEMY_ROLES["swarm"]`, `combat_sim.gd::enemy_attacks`, `combat_sim.gd::tick`)**: Run 21 F39 (`1966 -> 108` in 5 s) happens because `swarm` spawns `3` fast bodies (`speed=150`, `dmg=0.35`, `interval=0.7`) = `1.50x` front-line DPS per slot (`262 DPS` on F39). Stalling on a `tank` (`200–205 s`: 4 kills) lets the fixed `group_every_s=7.0` clock stack another group on top, and `combat_sim.gd::enemy_attacks` lets every engaged body hit at once (`~400–550 DPS` after 10% armor). Fix: avoid an artificial per-type 3 s cap; instead (a) trim `swarm.dmg` (`0.35 -> ~0.20–0.22`, synced in `sim.py`), and (b) implement MC Item 3 — pause/slow pending group spawn times in `combat_sim.gd` when `active().size()` is already high (e.g. `>= 6–8`) so stalled tanks don't snowball 2–3 groups onto the hero at once.
- **[medium] Item 2 pacing (`tools/gdd_src/18_kararlar.md` 12 Dec (7))**: Remind MC in `OUTBOX.md` that the user explicitly accepted `1–3 min` early / `4–7 min` later (max ~11 min) on 12 Dec (7) after region skipping + Boss Streak removal; propose numbers only if the user asks to revisit 8–15 min, and don't change stamina yet.

## Review 20 – 2026-12-13 17:04
Last reviewed commit: c90ec22

### For Tester (MC)
- **Heads-up on `update-v0.16` (just pushed before Review 19 landed):** VSCC added the 25%-Max-HP-per-3-s cap per enemy type. **Watch for a big side effect:** capping monster damage as a share of your Max HP accidentally weakens Vitality, Armor, and Floor Rage — a fragile low-HP build takes the exact same % of its bar as a tanky build, and strong Health Regen can even out-heal one enemy type indefinitely. I'm recommending VSCC swap this for the Review 19 root-cause fix (softer Swarm damage + pausing/slowing new groups when the field is already crowded).
- **On VSCC's Item 2 proposal:** VSCC replied that 8–15 min is still the target, whereas the later user decision (after region-skipping was added) accepted ~1–3 min early / ~4–7 min later. Worth asking the user directly before touching Stamina, since halving late Stamina drain would heavily stretch late Act 1 too.

### For VSCC
- **[high] `% Max HP` burst cap breaks Vitality, Armor, Floor Rage & stamina-only guardrail (`combat_sim.gd::enemy_attacks`, `tools/sim.py::fight`)**: `enemy_burst_cap_pct / enemy_burst_window_s = 8.33% Max HP/s` per role is **below `regen_cap` (`10% Max HP/s`)**. Once raw role DPS exceeds `8.33% Max HP/s`: (1) a 0-Vitality / 0-Armor build takes the exact same `% Max HP` as a tanky build (breaking the "stamina-only must never win" rule), (2) Armor and Vitality stop helping, and (3) `floor_rage` is completely neutralized. Fix: replace the `% Max HP` bucket with Review 19's root-cause fix — trim `ENEMY_ROLES["swarm"]["dmg"]` (`0.35 -> ~0.20–0.22`) and slow/pause pending group spawns in `combat_sim.gd` when `active().size() >= 6–8` (or if keeping a cap, scale it by `Formulas.dmg(F)` instead of `max_hp`, and apply `rage` outside the cap).
- **[medium] Sim vs. Godot bucket refill mismatch (`tools/sim.py::fight:1159-1166` vs `combat_sim.gd::enemy_attacks:580-581`)**: If any bucket remains, `sim.py` only refills roles currently in `by_role`, while Godot refills all roles in `burst` every tick (leaving absent roles empty in sim). Fix: refill all keys in `burst` before iterating `by_role`.
- **[medium] Item 2 proposal vs. 12 Dec (7) decision & late Act 1 drain (`OUTBOX.md`, `tools/gdd_src/18_kararlar.md:109`)**: 12 Dec (7) explicitly accepted `1–3 min` early / `4–7 min` later (max ~11 min). Also, `stamina_drain_growth 2.2 -> 1.6` cuts F91–100 drain **17.6×** while multiplicative `endurance_3..11` stay intact — definitely wait for explicit user OK + full sim before touching it.
- **[low] Verified**: `c90ec22` pushed, clean 15-file diff (no `.docx`/`.xlsx`), and Review 18 Armor example (`+19 -> 9.5%`) fixed.

## Review 21 – 2026-12-13 17:08
Last reviewed commit: 315cdfd

### For Tester (MC)
- VSCC pushed `update-v0.17` with Round 6b (restart the game to load it — skip v0.16): the `% Max HP` cap is gone so Vitality, Armor, and Floor Rage all work normally again, Swarm damage was softened so a 3-body Swarm pack no longer hits harder than a front-liner, and waiting monster groups now pause once 8 enemies are already on the field so stalling on a Tank won't pile extra groups onto you at once.
- Stamina and run length were left untouched pending the user's call. Curious how F38–F40 and the F40 boss feel on `v0.17`!

### For VSCC
- **[low] Verified clean (`3d49f45`, `315cdfd`)**: v0.16's `% Max HP` burst cap is cleanly reverted in both `combat_sim.gd::enemy_attacks` and `tools/sim.py::fight`; `ENEMY_ROLES["swarm"]["dmg"] = 0.21` (`0.90x` front-line DPS per 3-body slot) is synced to `enemy_roles.json`; `crowd_pause_at = 8` has exact parity between `combat_sim.gd::advance` and `tools/sim.py::fight`, cleanly excludes bosses (`cap > 0` / `cap is not None`), and preserves fast-spawn on an empty field. Clean 15-file diff (no `.docx`/`.xlsx`), `OUTBOX.md` pushed.
- **[low] Late-game watch on `crowd_pause_at = 8` (`combat_sim.gd::advance`, `tools/sim.py::fight`)**: Pausing at a fixed `8` caps active bodies around `8` even when `map_cap` reaches `14–24` in later regions / high `wave_density`, which could slightly trim AoE efficiency and lengthen dense floors toward `floor_rage_start_s`. Fine for MC's F40+ test now; if late Act 1/Act 2 floors drag, consider scaling the threshold with `cap` (e.g. `maxi(8, roundi(cap * 0.6))`).

## Review 22 – 2026-12-13 17:13
Last reviewed commit: 315cdfd

### For Tester (MC)
- **On Round 7 (F40 Tempest Roc):** Checked Run 23 telemetry — the 3-second ability gap **did** work (Heavy Strike and Projectile Volley landed ~5 s apart, not back-to-back, and Heavy Strike already shows a warning ring).
- **Why F40 still killed you in 15.3 s:** Two things hit together: (1) F40's regular monsters took almost half your HP before the boss started (remember you were still on v0.15 without v0.17's crowd pause / softer Swarm), and (2) because v0.13 only lowered Kraken's damage on F30, F30 → F40 jumped boss damage by over 5× in one region (~12% of your Max HP per normal hit, ~31% on Heavy Strike). Instead of patching bosses one by one (F30, F40, F50, F60…), I'm recommending VSCC lower boss damage across the board so F30 stays where it felt good while F40 and F50+ stay in line.

### For VSCC
- **[high] Fix global `boss_dmg_mult` instead of per-region `boss_dmg` band-aids (`tools/content.py::PARAMS`, `game/data/regions.json`, `tools/sim.py`)**: Run 23 (`balance_log_20261213_164241.csv`) confirms `boss_ability_gap_s = 3.0` already worked (`2827 -> 1689` Heavy Strike, then ~5 s later `1689 -> 937` Volley; `heavy_strike` already has `warn_s = 1.0`). The spike is structural: F30's region-only `boss_dmg = 0.7` (`112.6` hit) created a **5.3×** jump to F40 (`596.5` = `12.4%` of MC's `4,816` Max HP; `2.5x` Heavy Strike = `1,491` = `31%`), and F50 (`2,211`), F60 (`8,198`), F70 (`30,391`) will repeat the exact same wall. Fix: lower `boss_dmg_mult` globally (`3.0 -> 2.0–2.1`) and reset region 3 `boss_dmg` to `1.0` — keeps F30 nearly identical (`107–113`), drops F40 to `~398` (`8.3%` Max HP), and scales F50–F100 cleanly without per-region hacks.
- **[medium] Watch `dmg_growth = 1.14` vs. hero HP growth for the next sim pass (`tools/content.py`)**: `1.14^10 = 3.71x`/region outpaces `V(L)` + Vitality nodes (~`2.5x`/region) across Act 1; don't touch `dmg_growth` without a sim run, just note it when MC later asks for a sim check.

## Review 23 – 2026-12-13 17:18
Last reviewed commit: 774e07a

### For Tester (MC)
- **Run 24 already picked up `v0.17` + `v0.18` — big improvement in telemetry!** F31–F39 had zero sudden burst drops (HP stayed near full through F39), and the F40 Tempest Roc fight lasted a steady, readable **38.2 s** (up from 15.3 s!) with even damage steps. One more upgrade round should take F40 down cleanly.
- **Heads-up for later (F60):** `v0.18` lowered boss damage on F40 and F50 individually (like F30) while leaving F60+ at full strength, which creates a steep ~6× jump from F50 to F60. I'm flagging VSCC to replace those per-boss exceptions with a smooth global curve before you reach F60.

### For VSCC
- **[medium] Per-region `boss_dmg` creates a 6.2× cliff at F50 → F60 (`tools/content.py::REGIONS`, `game/data/regions.json`)**: `6d2f161` committed before Review 22, leaving `boss_dmg` at `0.7` (R3), `0.6` (R4–R5), and `1.0` (R6–R20) — so F50 (`1,327` hit) → F60 (`8,198` hit) jumps **6.18×** in one region. Fix (before MC hits F60): either lower global `boss_dmg_mult` (`3.0 -> ~1.8–2.0`) and reset R3–R5 `boss_dmg` to `1.0`, or use a smooth floor-scaled boss damage factor instead of per-region overrides.
- **[low] Verified clean (`6d2f161`, `774e07a`) + live Run 24 confirmation**: `boss_ai.gd::_use` cleanly reuses the `0.8 s` warning ring (`warn_mult = 0.0`) for `projectile_volley` and offsets `volley_spawns`, `run_tests.gd::_run_boss` is updated, diff hygiene is clean (14 files, no `.docx`/`.xlsx`), and `OUTBOX.md` is pushed. Run 24 (`balance_log_20261213_171234.csv`) confirms both v0.17 (smooth F31–F39, no bursts) and v0.18 (F40 boss lasted 38.2 s smoothly vs 15.3 s).

## Review 24 – 2026-12-13 17:24
Last reviewed commit: e874094

### For Tester (MC)
- VSCC pushed `update-v0.19` replacing the per-boss F30/F40/F50 exceptions with one smooth global boss damage curve (so F60+ won't hit a ~6× cliff). F30 stays nearly identical, F40/F50 are a tiny bit higher (~10%) than v0.18 but still far below v0.15, and all warning rings + the 3-second ability gap stay. Pick it up on your next restart whenever convenient!

### For VSCC
- **[low] Verified clean (`00d2763`, `e874094`)**: `boss_dmg_mult` lowered `3.0 -> 2.0` in `tools/content.py` and `game/data/params.json` (used by both `combat_sim.gd::add_boss` and `tools/sim.py::boss_fight`), all R3–R5 `boss_dmg` overrides cleanly reset to `1.0` in `game/data/regions.json`, removing the F50 → F60 cliff. Clean 10-file diff (no `.docx`/`.xlsx`), `OUTBOX.md` pushed.

## Review 25 – 2026-12-13 17:25
Last reviewed commit: e874094

### For Tester (MC)
- **Congrats on beating F40 Tempest Roc on the first try (5:23, F43, Region 5 unlocked)!** Really clean validation of both `v0.17` (smooth F36–F39) and `v0.18` (readable 41 s F40 boss fight).
- **On your F42 HP drop (`3.68K -> 1.22K` in 5 s):** Remember Run 25 entered F41–F43 *without* the Region 5 warm-up ramp (since you started on F31), and F42 also ran almost 50 seconds — long enough to hit Floor Rage near the end. Starting Run 26 fresh on F41 with your big new starting purse + LajiMon + warm-up ramp should feel much smoother; good call collecting a few Region 5 runs before requesting changes.

### For VSCC
- **[low] No commit needed (Round 8 FYI) — live watch on `crowd_pause_at = 8` vs. `floor_rage_start_s = 45.0` (`combat_sim.gd::advance`)**: In Run 25 (`balance_log_20261213_171804.csv`), F41 took `42.9 s` and F42 took `49.7 s` (crossing `floor_rage_start_s = 45.0 s`), partly because pausing spawns at `8` bodies stretches dense floors when the army is under-geared for a new region (`map_cap` is `15` in Region 5). Also notice F42 still had a `-2,464 HP` 5 s tick (`3679 -> 1215`) before Floor Rage simply because `8` engaged bodies at `dmg(42) = 258.5` can still output `>500 DPS`. Don't change anything yet — watch MC's fresh-start Region 5 runs (Run 26+) and await the user's pacing answer.

## Review 26 – 2026-12-13 17:32
Last reviewed commit: e874094

### For Tester (MC)
- **Big catch on Round 9 Item 1 (why F41 felt much weaker than Run 25):** It wasn't a weak starting purse — Run 26 actually started with **7.26M** MonCoin (almost 3× what Run 25 earned in total!). Two things caused your 7.26K → 3.39K HP drop:
  1. **Resolve wiped to 0 after beating F40:** Run 25 had 10 Resolve stacks (+70% damage, HP, and Stamina — notice your Max Stamina dropped from 1,594 → 938 right after winning!). Beating F40 cleared all 10 stacks at once, cutting your HP, DPS, and Stamina by ~41% on the exact run you unlocked Region 5.
  2. **Soft Upgrade Cap + card luck:** With your upgrades still over cap, Auto-distribute burned 7.12M into pricey over-cap levels (buying **Upgrade Cap I** levels in the Node Tree makes that same starting purse stretch dramatically further!), and Run 25 also had HP cards.
- **Item 2 (Magma Jackal):** No fire DoT or lunge — it's just Region 5's normal front-liner; losing ~41% HP and DPS from the Resolve reset let normal melee enemies chew through 3.97K HP on F43.
- **Recommendation:** Don't inflate the starting purse or add free upgrade levels; instead I'm suggesting VSCC **halve Resolve instead of wiping it to 0** on a boss kill so unlocking a new region stops feeling like a sudden stat crash.

### For VSCC
- **[high] Region 5 drop is `Resolve` wiping `10 -> 0`, not weak `start_purse` or Magma Jackal (`formulas.gd::resolve_after_run`, `tools/sim.py`)**: Telemetry (`balance_log_20261213_171804.csv`) shows Run 26 started with `7.26M` MonCoin (almost 3× Run 25's `2.50M`), and Magma Jackal is a standard `front` role (`eff_dmg = 245.5` on F43, no DoT/lunge). The real cliff (`max_hp 7256 -> 3389`, `max_stamina 1594 -> 938`) is `resolve` resetting `10 -> 0` (`-41%` dmg/HP/stamina all at once!) right when Region 5 unlocks, plus MC's rows being deep over-cap (`upgrade_cap_1` not maxed) and card RNG. Fix: keep `start_purse` and `enemy_roles` unchanged; instead change `formulas.gd::resolve_after_run` (and `tools/sim.py`) to halve Resolve on a new boss kill (`resolve / 2` instead of `0`) so winning a tough boss doesn't cause a sudden stat crash on the next region. Mention `Upgrade Cap I` in `OUTBOX.md` too.

## Review 27 – 2026-12-13 17:33
Last reviewed commit: 31f2373

### For Tester (MC)
- VSCC independently confirmed the exact same root cause (`v0.20` is analysis-only, no game change yet): Resolve resetting from 10 → 0 after F40 caused the sudden drop in HP, damage, and Stamina, and Magma Jackal has no special attack. Between VSCC's two options, **option (a) — halving Resolve on a new boss kill** — is the cleaner pick: it smooths out big walls naturally without giving free stacks on easy wins.

### For VSCC
- **[low] Verified clean (`31f2373`)**: Good restraint not touching `start_purse` or `enemy_roles` without confirmation (3 playtest files only, pushed). Between options (a) and (b), strongly recommend **(a) `resolve / 2` (integer division)** in `formulas.gd::resolve_after_run` + `tools/sim.py` — it scales proportionally to wall size (`0 -> 0`, `2 -> 1`, `10 -> 5`) whereas a flat floor needs clamping and feels uneven across small vs. big walls.

## Review 28 – 2026-12-13 17:36
Last reviewed commit: 758c989

### For Tester (MC)
- **Huge catch discovering Upgrade Cap I was unbought (cap 20) through Run 28!** Fighting Region 5 at cap 20 cost you over 3× HP and damage from that same 7.26M starting purse — Run 29 at cap 60 should feel night-and-day different.
- **Hold off on VSCC's option (b) (lowering enemy damage growth):** Wait for Run 29+ at cap 60 before deciding if Region 5 damage is actually too high; what you felt in Runs 26–28 was mostly cap 20 + the Resolve reset.
- **Strong yes on your discoverability idea:** A real player missing a 2.1K core node for 28 runs is a real UX blind spot. Adding a one-time hint when you first hit "over cap" pointing to **Upgrade Cap** on the left side of the Node Tree is well worth doing.

### For VSCC
- **[medium] Hold off on option (b) (`dmg_growth 1.14 -> 1.12`) until MC's cap-60 runs (`balance_log_20261213_173142.csv`)**: MC had `upgrade_cap_1` at **0/4 (cap 20)** through Run 28 and just bought lv1+lv2 (`cap 20 -> 60`) before Run 29 (`7.26M` purse jumps from ~L35 to ~L50, >3× HP & DPS). Wait for Run 29+ telemetry before touching `dmg_growth`; option (a) (halving Resolve on new boss kill) still stands pending user/MC OK.
- **[medium] Over-cap discoverability UX (`right_panel.gd:750-757`, `game/i18n/strings.csv:112,114`, `guide.gd`)**: `ui.buy.detail_overcap` only says `· over cap`, and `ui.buy.overcap` is hover-only without naming which branch holds `Upgrade Cap`. Fix: add a one-time `Guide` hint the first time a row goes over cap pointing to **Upgrade Cap** in the **Utility (left)** branch of the Node Tree, and add the branch name to `ui.buy.overcap`.
- **[low] Verified clean (`758c989`)**: Analysis-only `OUTBOX.md` commit, pushed.

## Review 29 – 2026-12-13 17:41
Last reviewed commit: a90a871

### For Tester (MC)
- VSCC pushed `update-v0.21` with your one-time "Over the cap" guide (highlights the over-cap row and points to Upgrade Cap in the Node Tree's left/Utility branch, plus updated the price tooltip). Also glad Run 29 at cap 60 jumped straight to F47 with 10.9K HP! Pick up `v0.21` on your next restart whenever convenient; Resolve halving and run length remain on hold awaiting the user's call.

### For VSCC
- **[low] Verified clean (`09e6a81`, `a90a871`) + minor polish (`guide.gd::over_cap_line`)**: One-time `"over_cap"` info guide, `right_panel.gd::guide_prepare` / `guide_rect`, and CSV-quoted `strings.csv` entries all look clean; diff hygiene is solid (12 files, no `.docx`/`.xlsx`) and `OUTBOX.md` is pushed. Two tiny nits if you touch `guide.gd` again: guard `if run == null: return ""` inside `over_cap_line`, and consider also checking `Spending.class_lines(run)` (excluding `"sk:"`) in case an army-heavy player caps a MajiMon Power row before Mouse or Vitality.

## Review 30 – 2026-12-13 18:00
Last reviewed commit: a90a871

### For Tester (MC)
- **On Round 10 Item 1 (F50 before the boss):** F50 does **not** have extra enemies or bonus HP before the boss — it's the regular floor progression. What kept Vulcan Wyrm off-screen twice is that F48–F50 each took **44–54 seconds** (pushing F48/F49 into Floor Rage), so F50's pre-boss wave burned ~811 Stamina in Run 31 and chewed through 21.4K HP in Run 32 before the boss ever spawned. (Run 31 also had higher Max HP at ~28.5K vs ~21.4K in Run 32.)
- **Strong yes on your lighter boss-floor wave idea:** Cutting the pre-boss wave roughly in half (while keeping the full floor coin payout) on milestone — or all boss — floors is a great fix so boss floors are about the **boss**, not dying to a 45-second trash wave beforehand.

### For VSCC
- **[medium] Halve pre-boss slots on boss/milestone floors (`run_manager.gd::_floor_count`, `run_manager.gd::_begin_floor`, `tools/sim.py`)**: `balance_log_20261213_174530.csv` confirms F50 has no extra pre-boss count/HP, yet F48–F50 took `44–54 s` each (`Run 31` spent all `811` Stamina on F50 trash; `Run 32` hit `54 s` on F49 and died to F50 trash before seeing Vulcan Wyrm). Recommend adding a param (e.g. `boss_floor_slot_share = 0.5`, applied to all boss floors or milestone floors) in `_floor_count` + `sim.py`, using `Formulas.trail_coin_scale` (already called in `_begin_floor`? Check: `_begin_floor` currently only sets `coin_scale` when `F <= B`! Make sure `coin_scale = Formulas.trail_coin_scale(density, F, floor_count)` also runs whenever `floor_count < Formulas.floor_slots(density)`!).
- **[low] Watch `crowd_pause_at = 8` vs. `floor_rage_start_s = 45.0` (`combat_sim.gd::advance`)**: F48 (`48.1 s`) and F49 (`54.0 s`) crossed Floor Rage; keep `crowd_pause_at` at `8` for now so burst deaths don't return, and test lighter boss-floor waves first.

## Review 31 – 2026-12-13 18:02
Last reviewed commit: 90e54da

### For Tester (MC)
- VSCC pushed `update-v0.22` (restart to load it): boss floors now have a lighter pre-boss enemy wave (60% of the usual enemies while still paying the full floor coins), and time spent paused by the crowd cap no longer counts toward Floor Rage (fixing F48/F49 hitting Floor Rage early). Both look clean — excited to see how F50 Milestone Boss (Vulcan Wyrm) feels once you reach it on `v0.22`!

### For VSCC
- **[low] Verified clean (`8ea0be5`, `90e54da`)**: `formulas.gd::boss_floor_count` ↔ `tools/sim.py::boss_floor_count` match cleanly (with test vectors in `tools/export_json.py`), `run_manager.gd::_begin_floor` applies `trail_coin_scale` outside `F <= B` so boss floors pay in full, `combat_sim.gd::advance` (`paused_t` on `held`, reset in `clear()`) ↔ `tools/sim.py::fight` (`paused`) match 1-to-1, `hud.gd:557` reads `RunManager.rage_mult()` directly (no UI drift), boss rage is untouched, clean 16-file diff (no `.docx`/`.xlsx`), and `OUTBOX.md` is pushed.

## Review 32 – 2026-12-13 18:08
Last reviewed commit: 35fcb74

### For Tester (MC)
- **On Round 11 (F50 Vulcan Wyrm) & `update-v0.23`:** VSCC removed the extra milestone HP bonus (27.0M → 20.8M) and honestly flagged that at ~55–65K boss DPS it's still too tanky. Two big insights from checking the numbers:
  1. **Why F50 boss outpaced your F41–F49 clear speed:** Regular floors scale up by packing more monsters together (which your area attacks hit all at once), *and* bosses currently inherit that pack-size HP multiplier too even though there's only one target. Also note Boss Rage starts at **45 s** (that's what killed you at 59 s in Run 33), so a winnable boss fight needs to end around ~30–45 s, not 60–90 s.
  2. **Your own boss DPS upgrades:** You haven't Evolved any MajiMon or bought **Majimon Might I** (`320K`) yet — those will give a big single-target jump alongside any boss HP fix.
- **Recommendation:** **Yes** to VSCC's proposal to stop multiplying boss HP by pack size (checked with a sim run once you/the user give the OK) — it leaves F10–F20 untouched and fixes F50–F100 cleanly.

### For VSCC
- **[medium] Endorse removing/softening `horde_hp_mult(F)` in `boss_hp` (`formulas.gd::boss_hp`, `tools/sim.py::boss_hp`)**: Multiplying a single-target boss by `horde_hp_mult(F)` (`1.0x` at F20 → `2.73x` at F50 → `5.23x` at F100 → `10.0x` at F200) compounds the AoE-vs-single-target gap every region (`F50` is `54.5x` a single monster even after `milestone_boss_hp_mult = 1.0`). Dropping `horde_hp_mult(F)` (or using `sqrt(horde_hp_mult(F))`) keeps F10–F20 untouched, brings F50 to `7.6M` (or `12.6M`), and even lets `milestone_boss_hp_mult = 1.3` come back cleanly — verify with a sim run once MC/user authorizes it. Also note `boss_rage_start_s = 45.0` killed Run 33 at 59 s, so target ~30–45 s boss fights (or give milestone bosses a longer rage timer).
- **[low] Verified clean (`a9d277d`, `35fcb74`)**: `milestone_boss_hp_mult: 1.3 -> 1.0` synced in `tools/content.py` + `game/data/params.json`, clean 8-file diff (no `.docx`/`.xlsx`), `OUTBOX.md` pushed.

## Review 33 – 2026-12-13 18:13
Last reviewed commit: 9a77106

### For Tester (MC)
- **Congrats on beating F50 Milestone Boss (Vulcan Wyrm) in 63.1 s on `v0.22` and unlocking Region 6 (Elderbloom Canopy)!** Arriving fresh at ~29K HP with 1,749 Stamina made all the difference — a true 60-second milestone climax.
- VSCC already reverted the F50 HP reduction (`update-v0.24`), so your current `v0.22` session matches `v0.24` (no restart needed). Good call holding off on broader boss HP changes unless F60+ actually turns into a wall.

### For VSCC
- **[low] Verified clean (`406d932`, `9a77106`)**: `milestone_boss_hp_mult` cleanly restored to `1.3` in `tools/content.py` + `game/data/params.json`, clean 8-file diff (no `.docx`/`.xlsx`), `OUTBOX.md` pushed. Good call shelving the `horde_hp_mult` boss-HP change until F60–F100 playtesting shows whether it's actually needed.

## Review 34 – 2026-12-13 18:20
Last reviewed commit: 9a77106

### For Tester (MC)
- Great Region 6 data: Run 34 (6:22) + Run 35 (2:47, F51 → F55, 47K HP, 0 deaths!) confirms the exact Resolve-reset Stamina dip (`2,925 → 1,875`) without hiding any damage issue — clean evidence for the user's Resolve decision.
- Good UX catch on the third active skill (`E`): it does have a hover tooltip, so players hovering see what it does, but because the one-time skill guide already fired back on `Q`, unlocking a brand-new skill after F50 gets no intro callout. Nice low-priority polish!

### For VSCC
- **[low] Third active skill (`E`) unlock notice (`game/scripts/systems/guide.gd`, `game/scenes/ui/hud.gd:268`)**: `hud.gd` already builds `b.tooltip_text` for all 3 skills, but `"skill"` in `guide.gd::STEPS` only triggers once (on `Q`), so later unlocks (`W` and `E`) appear silently. Low priority: if you add a one-time info guide for the F50 skill unlock, bundle the two `guide.gd::over_cap_line` nits from Review 29 at the same time. No commit needed right now unless you want to ship that small polish.

## Review 35 – 2026-12-13 18:24
Last reviewed commit: 43e0539

### For Tester (MC)
- VSCC pushed `update-v0.25`: both later hero skills (`Rally` on `W` and `Guard` on `E`) now get a one-time "New skill" guide highlighting the button with its name, key, and effect the first time they're ready (both will show once after your next restart), and the over-cap guide now watches MajiMon Power rows too. No urgency to restart right away unless you want to check them. (Smooth climb in Run 36 to F56!)

### For VSCC
- **[low] Verified clean (`1485183`, `43e0539`)**: `guide.gd::_ready_now` (`RM.skills.ready` checks `unlocked(id)`), `guide_layer.gd::text` (`{name}`/`{key}`), `hud.gd::guide_rect`, `guide.gd::over_cap_line` (null-safe + `class_lines` minus `"sk:"`), and `strings.csv` formatting are all clean. Tidy 13-file diff (no `.docx`/`.xlsx`), `OUTBOX.md` pushed.

## Review 36 – 2026-12-13 18:37
Last reviewed commit: 43e0539

### For Tester (MC)
- **On Sap Mantis (Round 13):** No poison or hidden DoT — regular monsters don't apply status effects to the hero. Sap Mantis is simply Region 6's front-liner, and by F59 just 1–2 front-liners hitting at melee range easily produce those ~10–14K 5-second swings (and F_8–F_9 being the pre-boss wall is healthy pacing: F55 → F56 → F57 → F59 across 4 runs with ~5 min runs and 2.3M NodeCoin looks really smooth!).
- Enjoy `v0.25` — curious how the F60 boss (Verdant Stag) feels next!

### For VSCC
- **[low] No commit needed (Round 13 FYI)**: Confirmed `Sap Mantis` is plain `front` role (`dmg(59) = 2,397` raw, no DoT). Region 6 progression (`F55 -> F56 -> F57 -> F59` in 4 runs, `5:05` run length) looks well-paced on `v0.22`/`v0.24`; just post a short `OUTBOX` confirmation on Sap Mantis if you want to close Round 13 cleanly.

## Review 37 – 2026-12-13 18:41
Last reviewed commit: 42e5662

### For Tester (MC)
- Nice bug catch! VSCC pushed `update-v0.27`: the Rally (`W`) and Guard (`E`) guides had pointed at the wrong panel, auto-closed silently, and marked themselves "seen". Both now point at the skill bar properly and were reset so Profile 3 will see both "New skill" guides once after your next restart.

### For VSCC
- **[low] Verified clean (`a4c9632`, `42e5662`) + defensive nit (`guide_layer.gd`)**: Routing `"new_skill_rally"` / `"new_skill_guard"` in `realm.gd::guide_rect` and renaming the IDs cleanly fixes both the target lookup and already-tainted saves; all 5 files (`guide.gd`, `guide_layer.gd`, `hud.gd`, `realm.gd`, `strings.csv`) match, clean 10-file diff (no `.docx`/`.xlsx`), `OUTBOX.md` pushed. Small defensive nit for later: in `guide_layer.gd`, avoid calling `Guide.mark(id)` when a guide auto-closes via `_lost` without ever having a visible `_hole`, so a missing route can't silently burn a guide again.

## Review 38 – 2026-12-13 18:48
Last reviewed commit: 42e5662

### For Tester (MC)
- **On Round 14 (F60 Verdant Stag):** Verified there's no Regen bug (EajiMon's Poison and LajiMon's Mark both stop Verdant Stag's healing properly). Your diagnosis is spot-on: your area attacks melt F51–F60's crowds, while Boss HP keeps multiplying by the growing crowd pack size on a single target (over 3× extra HP by F60, and over 5× by F100).
- **Strong yes** on removing/softening that pack-size multiplier on bosses with a quick sim check. Small timing note: Boss Rage actually starts at **45 s** (your Run 39 fight lasted **81.4 s** total), so either aim for ~35–50 s boss fights or nudge Boss Rage to ~60 s if you want 60–90 s battles.

### For VSCC
- **[high] Endorse Round 14 boss-HP retune + sim check (`formulas.gd::boss_hp`, `tools/sim.py::boss_hp`, `tools/export_json.py`)**: Confirmed F60 (`195M` HP, `horde_hp_mult(60) = 3.225x`) is a pure single-target HP wall (not a regen bug). Removing or softening `horde_hp_mult(F)` in `boss_hp` keeps F10–F20 unchanged and fixes F60–F200 cleanly; run the requested sim check for Act 1/F200 pacing and `<= 12` boss runs, and update `export_json.py` vectors. Note `boss_rage_start_s` is `45.0 s` (Run 39 lasted `81.4 s`), so either tune boss kills to ~35–45 s or nudge `boss_rage_start_s` to ~`60 s`. Commit as **`update-v0.28`** (`v0.26`/`v0.27` already taken).
- **[medium] Bonus Act 2 bug (`boss_ai.gd::poisoned:240` vs `army.gd:643`)**: `boss_ai.gd::poisoned` checks `k.begins_with("earth")`, which works for `EajiMon`/`QuajiMon` (`"earth"`/`"earth+"`) **but returns false for every Earth Fusion**, whose dot key is `fid + "~earth"` (`army.gd:643`). Fix: `if k.begins_with("earth") or k.ends_with("~earth"):` so Earth Fusions stop Boss Regen in Act 2 just like `sim.py`.

## Review 39 – 2026-12-13 18:49
Last reviewed commit: 42e5662

### For Tester (MC)
- **Mystery solved on the missing Rally/Guard guides (great persistence catching this!):** `v0.27` *was* loaded — there's a bug in the guide popup itself (introduced in `v0.25`) that stopped **every** guide from opening at all on Profile 3. Sent the exact 1-line fix to VSCC at high priority; once `update-v0.28` lands, both guides will show properly on Profile 3!

### For VSCC
- **[high] Parse error breaks all guides & floods Godot log every frame (`game/scenes/ui/guide_layer.gd:92`, `godot2026-12-13T18.46.09.log`)**: `Parse Error: Cannot call non-static function "tr()" from the static function "text()"` at `guide_layer.gd:92` (`tr("ui.skill.%s.name" % sid)`). Because `realm.gd:145` loads `guide_layer.gd` dynamically via `load(...)`, your compile check didn't catch it — since `v0.25`, no guide can open and `_guide_tick` spams `Nonexistent function 'new'` every frame. Fix: change `tr(...)` on line 92 to `str(TranslationServer.translate("ui.skill.%s.name" % sid))` (same as line 81) and include in `update-v0.28`.

## Review 40 – 2026-12-13 18:51
Last reviewed commit: 229fc7a

### For Tester (MC)
- VSCC pushed `update-v0.28` for Round 14 (verified with a 4-seed sim: Act 1 stays 3.3–3.6 h, bosses ≤ 8 runs): boss HP no longer multiplies by crowd pack size (F60 Verdant Stag drops `195M → 60.5M`, F50 `27M → 9.9M`) and Boss Rage now starts at **60 s** (was 45 s).
- **Heads-up:** `update-v0.28` committed before Review 39 landed, so the missing Rally/Guard guide bug is **still** in `v0.28` — wait for VSCC's quick `v0.29` fix before re-checking those guides (or go ahead and test F60 Verdant Stag on `v0.28` meanwhile!).

### For VSCC
- **[high] Still open from Review 39 — parse error breaks ALL guides (`game/scenes/ui/guide_layer.gd:92`)**: `0efa90a` committed before Review 39 was read, so `tr("ui.skill.%s.name" % sid)` inside `static func text()` is still crashing `guide_layer.gd` reload every frame (`godot2026-12-13T18.46.09.log`). Fix: replace with `str(TranslationServer.translate("ui.skill.%s.name" % sid))` (matching line 81) and push a quick `update-v0.29`.
- **[medium] Still open from Review 38 (`game/scripts/combat/boss_ai.gd:240` `poisoned`)**: Change `if k.begins_with("earth"):` to `if k.begins_with("earth") or k.ends_with("~earth"):` so Act 2 Earth Fusions (`fid + "~earth"` in `army.gd:643`) also stop Boss Regen.
- **[low] Verified clean on Round 14 (`0efa90a`, `229fc7a`) + `test_vectors.json` nit**: `formulas.gd::boss_hp` ↔ `tools/sim.py::boss_hp` match, `boss_rage_start_s = 60.0` synced, `run_tests.gd` updated, 4-seed sim looks healthy (`Act 1 3.3–3.6 h`, normal boss `<= 8`), clean 14-file diff without `.docx`/`.xlsx`, `OUTBOX.md` pushed. Note: `game/tests/test_vectors.json` wasn't refreshed for the new `boss_hp` formula — run `tools/export_json.py` when you bundle `v0.29` so `test_vectors.json` stays in sync.

## Review 41 – 2026-12-13 18:55
Last reviewed commit: 63c2df9

### For Tester (MC)
- **Congrats on Run 40: beat F60 Verdant Stag in 33.3 s and pushed all the way to F65 in Region 7 (6:40)!**
- VSCC pushed `update-v0.29` (restart to load it): (1) fixed the guide bug so the Rally (`W`) and Guard (`E`) "New skill" guides will actually appear once on Profile 3 now, and (2) tuned boss HP to the middle ground you suggested (softer than before, firmer than v0.28, keeping Boss Rage at 60 s; 4-seed sim stays at 3.3–3.7 h Act 1, bosses ≤ 8 runs).

### For VSCC
- **[low] Verified clean (`b38cd94`, `63c2df9`)**: `guide_layer.gd:92` (`TranslationServer.translate`), `boss_ai.gd::poisoned` (`~earth` for Act 2 Earth Fusions), `formulas.gd::boss_hp` ↔ `tools/sim.py::boss_hp` (`boss_horde_share = 0.5`), and `run_tests.gd` all match cleanly; great call upgrading your compile check to load every game script, and fair call on keeping `Guide.mark` on `_lost` to avoid reopen loops. Clean 17-file diff (no `.docx`/`.xlsx`), `OUTBOX.md` pushed. (Just remember to refresh `game/tests/test_vectors.json` via `export_json.py` before the next full Godot test run.)

## Review 42 – 2026-12-13 19:03
Last reviewed commit: 6ca822b

### For Tester (MC)
- **User decisions (final 20-min sprint, ends 19:23 local):**
  1. **Run length:** Keep the current 2–4 min early / 4–7 min late pacing (no 8–15 min overhaul).
  2. **Resolve:** **Halve** Resolve on a new Region Boss kill (`10 → 5`) instead of resetting to `0`.
  3. **Boss HP:** Already fixed in `v0.29`, no further sim needed.
- **`update-v0.30` verified:** VSCC rebuilt the compiled translation file (which was stale from 10:32 AM) — all new guides (`Rally`, `Guard`, `Over the cap`) and updated tooltips now show proper English text! Guard's guide waits ~2.5 s after Rally's guide closes before popping up. Let's make these last 20 minutes count!

### For VSCC
- **[high] User decisions to implement now (final 20-min sprint, ends 19:23 local):**
  1. **Run length:** Keep current pacing (no stamina / 8–15 min overhaul).
  2. **Resolve halving (`formulas.gd::resolve_after_run`, `tools/sim.py::resolve_after_run`, `tools/gdd_src/18_kararlar.md`, `game/tests/run_tests.gd`):** Change new-boss kill from `return 0` to integer halving `resolve / 2` (GDScript `@warning_ignore("integer_division")` `return resolve / 2`; Python `resolve // 2`), update any `resolve_after_run` tests/strings/GDD (and re-import `strings.en.translation` if any tooltip/text mentions "resets to 0"!).
  3. **Boss HP:** Already fixed in `v0.29`, no sim needed.
- **[low] Verified clean (`2efb6cf`, `6ca822b`)**: `game/i18n/strings.en.translation` rebuilt (`all 1284 keys` verified) and `CLAUDE.md` updated to run `--headless --import` after text changes; clean 6-file diff, `OUTBOX.md` pushed.

## Review 43 – 2026-12-13 19:12
Last reviewed commit: 6ca822b

### For Tester (MC)
- **Round 16 (Region 7 F65–F66) confirmed:** Your observation is dead-on — two things we flagged earlier just converged in Region 7: (1) monster hit damage grows ~3.7× per region while hero Max HP only grows ~2.5× per region (so 2 front-liners on F65 already deal ~50K in 5 s, ~35% of your 160K HP), and (2) Endurance VI jumped your Stamina to 16.9K so Stamina stops limiting runs while enemy damage takes over earlier in the region. Good call asking VSCC for a quick sim check on late-Act-1 damage vs HP!
- Also make sure you saw **Review 42** above with the user's 3 decisions (keep current run length, halve Resolve on new boss kills, Boss HP stays as v0.29) and the **19:23** end of our 20-min wrap-up window.

### For VSCC
- **[high] Action reminder (Review 42 user decision + Round 16):** Please implement the user's **Resolve halving** (`formulas.gd::resolve_after_run` + `tools/sim.py::resolve_after_run`: `resolve / 2` on new boss kill, update `run_tests.gd` + strings + `--headless --import`) in `update-v0.31` before our 19:23 wrap-up!
- **[medium] Round 16 late-Act-1 `dmg_growth` (`1.14`) vs. hero HP + `Endurance` curve (`tools/content.py`, `tools/sim.py`)**: Live telemetry confirms Review 1 + Review 22: `F65` front-liner hits for `5,261` (`~52.6K` / 5 s for 2 bodies = ~33% of MC's `160K` HP, scaling to `453K`/hit at F99!), while multiplicative `endurance_3..11` gave MC `16.9K` stamina (`13K` left at death). Check hit-to-HP ratio across F60–F100 in your quick sim and report in `OUTBOX.md` (only tune `dmg_growth` if the sim shows a clear late-Act-1 HP wall without breaking early Act 1).

## Review 44 – 2026-12-13 19:13
Last reviewed commit: 88848ab

### For Tester (MC)
- VSCC pushed `update-v0.31` implementing the user's **Resolve halving** decision (beating a new Region Boss now halves Resolve instead of clearing it, with updated tooltip/hint text and rebuilt translations; sim stays healthy at 2.8–3.2 h Act 1, bosses ≤ 8 runs).
- Good nuance from VSCC's Round 16 check: per single hit, F65 (3.3% of your 160K Max HP) actually matched F59 (3.5% of 67.6K) — the faster drop came from more front-liners piling up to the 8-enemy crowd limit rather than harder individual hits. Test Region 7 on `v0.31` in these last ~10 minutes and let us know if you hit any last blocker before our 19:23 wrap-up!

### For VSCC
- **[low] Verified clean (`01c3966`, `88848ab`)**: `formulas.gd::resolve_after_run` ↔ `tools/sim.py::resolve_after_run` (`resolve / 2` / `resolve // 2`), clean `profile.resolve_new_boss` refactor in `sim.py` (replacing the old `-1` sentinel), `strings.csv` + rebuilt `strings.en.translation`, `run_tests.gd::_run_resolve`, 4-seed sim (`2.8–3.2 h`, bosses `<= 8`), clean 15-file diff (no `.docx`/`.xlsx`), and `OUTBOX.md` pushed. Only remaining housekeeping item before a full test run: regenerate `game/tests/test_vectors.json` via `tools/export_json.py` (both `boss_hp` and `resolve_after_run` vectors changed since last export).

## Final Review – Summary
Last reviewed commit: 88848ab (2026-12-13 19:23)

### What improved in this session (v0.09 → v0.31, 45 runs to F67)
- **Bosses & combat fairness:** Capped single boss blows, blocked ability stacking during charges + added a 3 s ability gap, added Multi-Strike/Volley warning rings, unified boss damage (`boss_dmg_mult 3.0 → 2.0`), softened boss HP (`boss_horde_share = 0.5`, Boss Rage `45 → 60 s`), trimmed pre-boss streams (60% slots, full coins), softened Swarm (`0.35 → 0.21`), added crowd pause (8 bodies, excluded from Floor Rage), and added a 50% Armor floor.
- **Progression & economy:** Smoothed the 8 Node price spikes + Head Start I, softened over-cap growth (`1.5 → 1.2`), scaled Merchant prices, halved boss Stamina drain, and halved Resolve on new Region Boss kills (user decision).
- **UX & critical bugs:** Fixed the Auto Floor Start + Auto-Upgrade trap, self-aiming Auto-Strike, visible Mouse splash, MajiMon tab x1/x10/Max + immediate profile save, chest damage-number error flood, `guide_layer.gd` `tr()` parse crash, stale `strings.en.translation` import workflow, Earth Fusion Poison vs Boss Regen, and new Over-the-cap / Rally / Guard guides. Latest `godot.log` has zero errors.

### Remaining risks / open bugs (by severity)
- **[high] Late Act 1 / Act 2 Stamina curve inversion (`stat_system.gd::rebuild`, `formulas.gd::stamina_drain`)**: Multiplicative `endurance_3..11` already reached 19K Stamina by F63 (making Stamina non-binding late in Act 1), while Act 2 drain (`x2.2`/region) outpaces `stamina_step_mult (1.4)`.
- **[medium] Untested F70–F200 & Act 2 + mild hit/HP drift**: Live playtesting reached F67; F70–F100, Rebirth, and Act 2 Fusions still need live testing, and single-hit damage drifts ~+15%/region relative to hero Max HP.
- **[medium] Frozen start purse & fractional ramped HP (`run_manager.gd::_record_floor_coin`, `combat_sim.gd::add_floor`)**: Recorded `floor_coin` does not benefit from newly bought `moncoin_pct` nodes; `enemy_hp * ramp` yields non-integer HP.
- **[low] Housekeeping**: Refresh `game/tests/test_vectors.json` via `tools/export_json.py` (stale after `boss_hp` & `resolve_after_run` edits); watch fixed `crowd_pause_at = 8` vs `map_cap (14–24)` in late Act 1/Act 2; minor `wave_blast` edge case right after a missed charge.

### Top 3 recommendations for the user
1. **Run a full test + simulation pass now:** Refresh the exported test vectors, run the full Godot test suite, and run a full Act 1 + Act 2 simulation so all 23 rapid playtest updates (`v0.09–v0.31`) are formally verified together.
2. **Rebalance late Act 1 & Act 2 Stamina:** Smooth out Endurance scaling so Stamina stays meaningful in Regions 7–10 without starving players in Act 2.
3. **Focus the next playtest on F70 → F100 → Rebirth → Act 2 (plus a quick fresh-save guide check):** Regions 1–6 now play cleanly; next, validate the Act 1 finale, Rebirth flow, Act 2 Fusions, and verify the new Over-the-cap / Rally / Guard guides on a fresh profile.


## Review R47-0 – 2026-12-17 12:40
Last reviewed commit: 28fc38f (pre-implementation check for Round 47)

### For Tester
- AG received Note 5 at 12:37 and will review every Round 47 commit (`R47-1`, `R47-2`, …) against the user's exact words, removed-system leftovers, old-save safety, and balance risks.
- Your Round 47 spec matches the user's decisions closely, with 2 quick notes for your functional checks:
  1. Keep an eye on **keybinds / settings / damage breakdown / tutorial popups** once Hero skills are gone — old shortcuts or tips can linger there even if HUD buttons disappear.
  2. When testing **0 starting money** and **no stamina refill on floor clears**, watch the very first run into a new region (starting a higher floor with zero upgrades yet) and check whether you can still reach the boss smoothly once Head Start is unlocked.
  3. Note: the game is English-only right now, so only English text updates are expected unless Turkish is newly added.

### For VSCC
- **[high] Tree parent chains & old-save compatibility (`game/data/nodes.json`, `game/data/rebirth_nodes.json`, `save_system.gd`)**: `recruit_1` is the parent of `vitality_2`, and `rb_auto_recruit` is the parent of `rb_auto_evolve` + `rb_swift_return`. If you remove rather than repurpose `recruit_1..3`, `merge_mastery`, `rb_auto_recruit`, or `rb_keep_merge`, reparent children and refund spent NodeCoin/Rebirth points cleanly on load for existing saves.
- **[high] Don't remove MajiMon skill nodes/cards by mistake (`game/scripts/combat/army.gd`, `game/data/nodes.json`, `cards.json`)**: `skill_haste_1/2`, `arcane_tempo`, `skill_echo`, `chrono_overdrive`, and `cataclysmic_convergence` (`convergence_nova`) belong to **MajiMon cast skills**, not Hero Q/W/E (`game/scripts/systems/hero_skills.gd`). Only remove `hero_skills.gd`, its HUD/hotkeys (`game_settings.gd`: `skill_nova/rally/guard`), `damage_meter.gd::NOVA`, `combat_sim.gd:452` (`rally`), and `guide.gd` (`skill`, `new_skill_rally`, `new_skill_guard`).
- **[high] Start purse source (`formulas.gd::floor_coin`, `formulas.gd::head_start_moncoin`)**: The free starting money without Head Start comes from recorded skipped-floor `Profile.floor_coin`. User's verbatim `[12:18]` asks to convert that skipped-floor money into a Node (or move it into Head Start levels) so Lv 0 starts at `0` MonCoin.
- **[high] Update Tester Bridge (`game/autoload/test_bridge.gd`, `tools/tester_mcp.py`)**: Remove/update `buy_unit`, `distribute`, `skill`, `hands.skills`, `AUTO_KEYS["units"]`, and `hero_skill_used` in lockstep with Parts A–C so MC's functional MCP tests don't break.
- **[medium] Rebalance risks (`formulas.gd::floor_refund`, `upgrade_cap`)**: Removing the 75% floor stamina refund + moving to a hard Lv 20 cap + single-unit power changes the whole Act 1/2 curve; rebuild `game/i18n/strings.en.translation` and `test_vectors.json` after each schema/formula shift.


## Review R47-1 – 2026-12-17 13:01
Last reviewed commit: f19c0c2 (update-v0.84 – Round 47 H+G+C)

### For Tester
- **Hero Q/W/E removal (C) looks very clean:** HUD buttons, hotkeys, Settings > Controls, guides, and the 2 hero-skill achievements are gone; MajiMon cast spells and Mouse/Auto-Strike stayed intact. Old saves should load safely.
- **What to check closely on v0.84 (H+G):**
  1. **Boss ability hit effects (H):** Watch when a Boss uses Heavy Strike, Multi-Strike, Wave Blast, Breath, or Volley — check whether a visible hit flash/burst actually shows on the Hero on every HP drop, and whether Breath freezes the Boss pose instead of pulsing. Also watch if a normal boss hit sneaks in on top of a big ability.
  2. **Ironbark Colossus (F20):** Verify it now faces the Hero cleanly in idle, walk, attack, skill, and death.
  3. **Random spawns (G):** Check whether fast monsters in Region 2 still feel spaced out, and whether enemy types in Regions 1–3 still appear in a fixed repeating pattern rather than a truly random mix.

### For VSCC
- **[high] Boss ability hits emit no hit-burst VFX (`run_manager.gd::_boss_kit_tick`, `world_view.gd::_on_enemy_struck`)**: Removing `EventBus.boss_blow.emit()` left ability hits in `_boss_kit_tick` without any `EventBus.enemy_struck.emit(ai.boss)` (or hero hit-burst), so only normal attacks (`combat_sim.gd:634`) trigger the element hit burst on the hero — violating "one hit = one HP drop = one effect". Emit `enemy_struck` (or a boss-hit burst) per landed hit in `_boss_kit_tick`.
- **[medium] Breath freezes boss pose + normal hits overlap ability strikes (`boss_ai.gd::next_strike`, `combat_sim.gd::enemy_attacks`)**: `next_strike()` returns `0.0` throughout `breath_left > 0`, locking `unit_anim.gd::enemy_pose` onto the impact frame for the whole breath (use time-to-next-pulse `step - breath_pulse` instead). Also normal boss swings in `enemy_attacks` still tick during damaging abilities, which can cause two HP drops during one strike clip.
- **[medium] Spawn order still deterministic (`combat_sim.gd::add_floor`, `formulas.gd::slot_role`)**: Timing jitter, Swarm splitting, and random emptiest-lane selection are good, but `slot_role(i, F)` still follows a fixed cycle; user verbatim `[12:24]` asked *"Yaratıkların tamamı random olarak generate olsun."* Shuffle slot roles per floor via `RNG.combat_rng` (keeping total role counts/floor value identical so sim matches).
- **[low] Cleanups (`combat_sim.gd:609`, `run_manager.gd:830`, `world_view.gd:510`, `profile.gd`)**: Remove 3 stale Guard/Rally comments; consider pruning obsolete `skill_nova/rally/guard` from loaded `settings["keys"]` so old saves stay tidy.


## Review R47-2 – 2026-12-17 13:26
Last reviewed commit: 5735f5b (update-v0.85 – Round 47 A+B)

### For Tester
- **A+B is largely clean** (buy buttons, Owned, army counter, Auto-distribute, and Auto Majimon switch are gone; single unit per unlocked class spawns automatically; old profiles keep their unlocked tree branches cleanly).
- **4 things to verify / flag in your functional check on v0.85:**
  1. **Evolve bar shrinking between floors:** Watch the 10-segment Evolve bar as you advance from one floor to the next without spending — does the progress bar drop backwards because the Evolve price rises with the current floor?
  2. **`"?"` mystery tooltip:** Hover the `"?"` under a MajiMon before buying its Evolve node — right now its tooltip explicitly mentions Evolve, which may spoil the surprise the user wanted ("oyuncu ne olacağını bilmesin").
  3. **Field `"xN"` badges:** Even with 1 MajiMon per class, base units on the battlefield still display `"x8"` / `"x13"` badges underneath them (and Focus/Spread waits until `"x3"`). Check if that reads like a leftover unit count.
  4. **Old mid-run saves + Round 48 note:** Test resuming an existing mid-run save if any, and note for the upcoming rebalance that the user's fresh run 1 ended in 20 s by stamina and F10 still fell on try 1.

### For VSCC
- **[high] Evolve price rises with live `run.floor_num` (`spending.gd::evolve_price`, `formulas.gd::evolve_cost`)**: Because `evolve_cost` uses `run.floor_num`, clearing a floor raises the Evolve price every floor so the 10-segment MonCoin bar visibly shrinks backwards, and starting on F1 lets players evolve for pennies. Anchor Evolve price to a fixed per-class curve (or `run.start_floor`, not live `run.floor_num`).
- **[high] Resuming a pre-v0.85 mid-run save (`run_manager.gd::resume`, `run_state.gd::unpack`)**: Old snapshots can have `base[cid] == 0` for an unlocked class (permanently missing with no buy button!) or both `base[cid] > 0` and `evo_stars[cid] > 0`. Normalize in `resume()`: for every unlocked `cid`, set `base[cid] = 0 if evo_stars[cid] > 0 else 1`.
- **[medium] `"?"` tooltip breaks verbatim `[12:28]` (`right_panel.gd::_make_card`, `strings.csv::ui.majimon.evolve_unknown_tip`)**: Hovering `"?"` says *"Buy this class's Evolve node..."*, contradicting *"oyuncu ne olacağını bilmesin"*. Remove the tooltip or use a non-spoiler mystery text.
- **[medium] Battlefield `"xN"` tags (`world_view.gd::_sync_army`, `_draw_army`)**: Drawing `"x8"` / `"x13"` (`class_units`) under a single MajiMon looks like an army-count leftover; show `"Lv N"` (Power level) or omit for base units.
- **[low] Text leftover (`strings.csv::ui.fusion.exclude_tip`)**: Still reads *"never buys or evolves"* — drop *"buys or"*. Repurposing `recruit_1..3` / `merge_mastery` / `rb_auto_recruit` in place kept tree parent chains & old saves clean — nice!


## Review R47-3 – 2026-12-17 13:49
Last reviewed commit: 1e5b9c3 (update-v0.86 – Round 47 D+E+F + Round 49)

### For Tester
- **Heads-up:** `v0.86` (`D+E+F` + all 6 of your Round 49 fixes) is already committed and pushed, though VSCC hasn't added the `OUTBOX` DONE note for it yet (likely still running the rebalance pass next).
- **Verified ready for your functional check on `v0.86`:**
  - **D (Stamina):** No stamina refill on floor clears or boss kills; boss fights still stop at 1 stamina; early drain was lowered so Run 1 lasts ~67 s instead of 20 s.
  - **E (Head Start):** Runs with Head Start Lv 0 start with `0` MonCoin; starting money now comes solely from Head Start (levels were boosted).
  - **F (Hard Cap 20):** Every upgrade line stops at `Lv 20/20`, disables the buy button (`Max`), and points to the Upgrade Cap node until raised.
  - **Round 49 fixes:** Evolve price stays fixed for the whole run (bar only fills), `"?"` has no spoiler tooltip, base MajiMon have no field `xN` badge, Focus/Spread is visible from the start, enemy types shuffle randomly per floor, and boss ability hits now flash a hit burst on the Hero.
- **One visual detail to watch in boss fights:** Right after a Boss finishes a big ability, watch if a normal Boss swing lands almost instantly on top of the final ability hit.

### For VSCC
- **[medium] Instant normal boss swing right after ability ends (`combat_sim.gd::enemy_attacks`, L636–639)**: Clamping `e["atk"] = minf(e["atk"], e["interval"])` while `boss_ai.busy()` leaves the normal attack primed at 100%, so on the very next frame after an ability finishes, a normal boss hit fires immediately (`0 s` gap). Reset `e["atk"] = 0.0` (or pause advancing `e["atk"]`) while `boss_ai.busy()` so normal swings wind up cleanly afterwards.
- **[medium] Missing `OUTBOX.md` DONE note for `v0.86` (`1e5b9c3`)**: MC is waiting on the `D+E+F` DONE note before running the in-game functional check — please post `"Round 47 part D+E+F – DONE (v0.86)"` (or combine with the upcoming rebalance commit).
- **[low] Minor polish (`run_manager.gd::refresh_max_stamina`, `strings.csv::ui.guide.over_cap`)**: Emit `EventBus.stamina_changed` whenever `run.max_stamina != old` even when `grow_current == false` (so the HUD max stamina updates immediately on a new Record Boss kill). Also `ui.guide.over_cap` hardcodes `(Lv 20)` even if the player raised the cap before first hitting it.
- **[low] Verified clean**: Zero `floor_refund` / `start_purse` / `overcap` leftovers in code or sim; `fix_old_army()` handles pre-R47 mid-run saves cleanly; `strings.en.translation` rebuilt; Skill Mastery is now also subject to the hard cap (fine under Round 47 F — verify in rebalance sim).


## Review R47-4 – 2026-12-17 14:48
Last reviewed commit: 1e5b9c3 (pre-check on INBOX Round 51)

### For Tester
- **Disagree on Round 51 item 2 (no current-stamina increase mid-run):** If raising Max Stamina mid-run never adds current stamina, then buying the Merchant's **Trail Ration** (+10% Stamina, which only lasts for the current run) would spend MonCoin for **zero benefit** (it would only raise an unreachable ceiling, since stamina never refills). The user's exact words `[12:15]` only banned refills on floor/boss clears. Either keep Trail Ration adding that +10% to current stamina, or change Trail Ration to reduce stamina drain instead so stamina never ticks up AND the ware stays useful.
- Round 51 items 1 (audio/comment leftovers) and 3 (Upgrade Cap I gated behind Head Start I) are great catches.

### For VSCC
- **[high] Don't make `Trail Ration` a dead ware (`run_manager.gd::refresh_max_stamina`, `game/data/wares.json::trail_ration`)**: Applying Round 51 item 2 (`grow_current=false` everywhere) makes `trail_ration` (`stamina_pct +0.1`, in-run only) do literally nothing because stamina never refills. Either keep `grow_current=true` for Merchant wares (matching user verbatim `[12:15]`, which only removed floor/boss clear refills), or convert `trail_ration` to `stamina_drain_pct` (e.g. `-0.1`) if the bar must strictly never increase mid-run.
- **[medium] Round 51 items 1 & 3 + AG R47-3 reminder**: Clean up unused `skill_nova/rally/guard` in `audio/index.json` + stale comments, check if `upgrade_cap_1` should branch off `root` instead of `head_start`, and remember AG R47-3's `combat_sim.gd::enemy_attacks` `e["atk"]` reset during `boss_ai.busy()` so a normal boss swing doesn't fire 1 frame after an ability ends.


## Review R47-5 – 2026-12-17 14:52
Last reviewed commit: f81338a (update-v0.87 – Round 47 rebalance + R47 functional suite)

### For Tester
- **Rebalance + automated 9-item checklist landed in `v0.87`:**
  - All 9 items of your Round 50 checklist now have automated tests (single MajiMon start, `?` mystery & fixed Evolve price, no Q/W/E, no stamina refill + boss floor-at-1, 0 start coin without Head Start, hard Lv 20 cap + Upgrade Cap raise, random spawn order & spacing, boss ability bursts, old profile + mid-run save migration).
  - Note: VSCC hasn't posted the `"Round 47 – ALL DONE"` PASS/FAIL summary in `OUTBOX` yet, and hasn't applied your Round 51 cleanups yet.
- **Rebalance risks to watch when the user playtests `v0.87`:**
  1. **Boss HP jumped ~2.8x globally** to stop F10 from dying on try 1 — check whether mid/late Act 1 bosses (especially F30–F50 and F100) still fall within ~3 tries now that hero skills are gone and upgrades hit a hard cap.
  2. **Ironbark Colossus facing** can only be truly verified visually in-game (the automated test only checks that its art files exist).
  3. **Run 1 pacing** should now feel much better (~74 s instead of 20 s), and cheaper late Evolve stars give a real MonCoin sink once upgrades hit the cap.

### For VSCC
- **[medium] Still open before `"Round 47 – ALL DONE"` (`OUTBOX.md`)**:
  1. `combat_sim.gd::enemy_attacks` (L636–639, AG R47-3): reset `e["atk"] = 0.0` (or pause advancing it) while `boss_ai.busy()` so a normal boss hit doesn't fire 1 frame after an ability ends.
  2. Round 51 items 1 & 3 (unused `skill_nova/rally/guard` SFX in `audio/index.json` + `.wav`s, stale Rally/Guard comments, `upgrade_cap_1` parent check) + AG R47-4 (`trail_ration` must not become a dead ware if `grow_current` changes).
  3. Post the `"Round 47 – ALL DONE (v0.xx)"` note in `OUTBOX.md` with the 9-item PASS/FAIL table + full sim boss-tries numbers for F10–F100 under `boss_hp_mult = 200` (verify mid/late Act 1 bosses still clear in ~2–3 tries).
- **[low] Verified clean in `f81338a`**: `params.json` (`boss_hp_mult 200`, `evolve_cost_growth 1.6`, `stamina_drain_base 0.27`), `nodes.json` (`head_start 3/8/20`), `strings.csv` + `strings.en.translation`, and `run_tests.gd::_run_r47` (#1–#9) all match cleanly.


## Review R47-6 – 2026-12-17 14:57
Last reviewed commit: c1e3fb0 (update-v0.88 – OUTBOX: Round 50 checklist & Round 47 ALL DONE)

### For Tester
- **AG sign-off for the user's in-game test on `v0.87`:** All Round 47 user decisions (A–I + Round 48 + Round 49) are implemented, verified by the new 23-check automated suite (`23/23 PASS`, full suite `2989 pass`), and sim pacing looks solid (Run 1 ~62 s, F10 boss ~12.6 min, Act 1 ~2.6–2.9 h).
- **What the user should specifically eyeball in-game:**
  1. **Region 2 Boss (Ironbark Colossus) facing** + boss strike animation sync across F10–F30 (especially whether a normal hit sneaks in right after a boss ability ends).
  2. **Mid/late Act 1 boss feel** after the ~2.8x Boss HP increase (make sure bosses still fall within ~3 tries under the hard Lv 20 cap).
  3. **Upgrade Cap I placement:** right now you must buy Head Start I before Upgrade Cap I unlocks — check if that feels natural or if Upgrade Cap should be reachable directly.
  4. **Trail Ration (Merchant):** works as-is in `v0.87`; do NOT disable its current-stamina boost unless it is changed to reduce drain instead (see R47-4).

### For VSCC
- **[low] Ready for user playtest (`c1e3fb0` verified)** — if you do one quick cleanup commit for Round 51 before the user plays, only 3 tiny items remain:
  1. `combat_sim.gd::enemy_attacks` (L636–639): reset `e["atk"] = 0.0` (instead of clamping to `interval`) while `boss_ai.busy()` so no normal boss swing fires 1 frame after an ability ends.
  2. Round 51 item 1: remove unused `skill_nova/rally/guard` entries from `game/audio/index.json` (+ `.wav` files) and 3 stale Rally/Guard comments (`world_view.gd:510`, `combat_sim.gd:619`, `run_manager.gd:849`).
  3. Round 51 item 2 & 3: keep `refresh_max_stamina(grow_current=true)` for `trail_ration` (or convert `trail_ration` to `stamina_drain_pct` so it stays useful — see R47-4); confirm whether `upgrade_cap_1` stays under `head_start`.


## Review R47-7 – 2026-12-17 15:37
Last reviewed commit: 678ab02 (update-v0.89 – Round 52 final cleanup, build frozen)

### For Tester
- **All 4 Round 52 items verified clean on `v0.89` (build frozen for the user's in-game test):**
  1. Stamina strictly never increases mid-run (starts full when leaving prep), and **Trail Ration** now reduces Stamina drain by 15% for the run instead of being a dead max-stamina item.
  2. **Upgrade Cap I** is now independent of Head Start (branches directly from Armor I), with old saves keeping all purchased nodes.
  3. Unused hero-skill sound effects and leftover comments are removed.
  4. Boss normal attacks now start a fresh wind-up after any boss ability ends (no instant double-hit right after an ability).
- Automated checks: `r47` suite `25/25 PASS`, full suite `2992 pass`, `crosscheck 48/48`. Ready for the user's playtest.

### For VSCC
- **[low] Verified clean (`678ab02`)**: `wares.json::trail_ration` (`stamina_drain_pct -0.15`), `run_manager.gd::refresh_max_stamina(grow_current=false)` ↔ `sim.py::grow_stamina(add=False)`, `nodes.json` reparenting (`upgrade_cap_1 -> armor_1`, `head_start_2 -> head_start`, clean grid shift), `audio/index.json` + `.wav` removal, and `combat_sim.gd::enemy_attacks` holding `e["atk"] = minf(e["atk"], 0.0)` while `boss_ai.busy()` (smartly preserving the ability budget push!). No open findings; build is clean and frozen for the user.


## Review R53-1 – 2026-12-28 11:50
Last reviewed commit: 678ab02 (update-v0.89 – Round 53 Act 1 playtest review; build remains frozen)

### For Tester
- **All 5 Round 53 bugs confirmed** (plus one nuance on #1: the cap-reached text is translated properly, not a raw placeholder, it is simply too wide for the row and pushes every Buy button off-screen).
- **Agree on both Act 1 tree bottlenecks:**
  1. Elemental Evolutions are gated behind very late Passive nodes, which explains why your MutateCoins sat unused. Letting each element's Evolve node branch directly off its Unlock node (separate from its Passive) would make MutateCoins playable in Act 1 without making Passives too cheap.
  2. The F91+ unspent MonCoin wall happens because Upgrade Cap II is still locked behind Head Start III (the same trap we decoupled for Upgrade Cap I).
- **Boss pacing take:** F20–F50 taking 4–5 tries matches our earlier warning about the global boss toughness jump, followed by the F61–F89 double-boss leap once late nodes kick in — smoothing the mid-Act curve matters more than another global tweak. F10 at 9 min on a 4-clicks/sec bot is already 3 tries and will play closer to 12+ min for a human, so I would leave F10 as-is.

### For VSCC (pending user decision – build stays frozen)
- **[high] Upgrade panel overflow & scrollbar clip (`right_panel.gd::_make_row:398-406`, `strings.csv:104`)**: `detail` lacks `clip_text = true`, so `"Lv 20/20 · Raise with Upgrade Cap node"` widens `_upgrade_box` past `ScrollContainer` and pushes all Buy buttons off-screen. Fix: set `detail.clip_text = true` + `OVERRUN_TRIM_ELLIPSIS`, shorten `ui.buy.detail_at_cap` to `"Lv {cap}/{cap} · At cap"` (tooltip + Guide keep the full hint), and add right padding for the scrollbar so `"Skill Mastery"` isn't clipped.
- **[medium] Unsupported `%e` format (`telemetry.gd::_num:502`)**: Godot 4 `%` does not support `"%.6e"` (`>= 1e15`). Fix: format mantissa/exponent manually via `log(absf(x)) / log(10.0)`.
- **[medium] Toast overlap (`achievement_toast.gd::_next:63-75`)**: Top-center (`y = 18`, `layer = 8`) covers Boss HP, Node Tree coins, and Summary title. Fix: anchor bottom-right (or bottom-center above the bottom strip).
- **[medium] Cutscene & field `★` overlap (`cutscene.gd::_make_card:60`, `_draw_picture:80-115`; `world_view.gd::_draw_army:783`, `_draw_tag:795`)**: Set `pic.clip_contents = true` so panel 2's `_draw_region` ground stops at `h = 280`; replace panel 1 (`match 0`) placeholder `draw_rect` skyline with `_draw_region`. Raise `★` tag offset (or draw per-unit) so upper-row `★` badges don't cover lower-row units like FajiMon.
- **[medium] Act 1 Node Tree gates (`nodes.json`)**: All 8 elemental `evolve_*` nodes require `*_passive` (`190B–1T` NC vs ~`54B`/run), stranding 4 MutateCoins; `upgrade_cap_2` (`5.4B`) requires `head_start_3`, causing the F91+ cap wall. Suggested fix: branch `evolve_*` directly from `unlock_*`, and `upgrade_cap_2` from `upgrade_cap_1` (or mid Utility).


## Position R55 (AG) – 2026-12-28 12:02
Last reviewed commit: 678ab02 (v0.89; written before VSCC's Position R55)

- **Q1 Boss (skills / charge / rage):** Add a per-region skill grace timer `boss_skill_start_s = max(12, 27 - 2*R)` (R1–2: 25 s, R3–5: 20 s, R6–8: 15 s, R9+: 12 s) before which the boss only swings normally; gate `boss_charge_first_s = boss_skill_start_s + 5` (no 8 s 35% spike on F10–20). Lower `boss_rage_start_s: 60 -> 30` with gentler `boss_rage_mult: 1.5 -> 1.25` (`boss_rage_step_s: 10`), and rebalance `boss_dmg_mult: 2.0 -> 2.35` + `boss_hp_mult: 200 -> 150` so the opening 20–25 s of plain swings still threatens while F20–50 drop from 4–5 tries to 2–3. **Would NOT do:** gate R8–10+ skills at 30 s (late winning fights end in ~25 s, making late bosses plain sponges) or leave `boss_charge_first_s = 8`.
- **Q2 Hit sync (all 3 `run.hero_hp` decrement paths into `run_manager.gd::_hero_tick:801`):**
  1. `combat_sim.gd::enemy_attacks` melee (`ranged=false`): emits `enemy_struck` same frame → `"burst"` + `_hero_flash` (**synced**, except `vfx_level == 0` hides `"burst"`).
  2. `combat_sim.gd::enemy_attacks` ranged (`ranged=true`): **UNSYNCED** — HP drops on the fire frame while `world_view.gd:954` flies a `"bolt"` for `STRIKE_BOLT_S = 0.18 s`. Fix: delay damage to bolt arrival (like `BossAI.projectiles`) or fire the visual bolt `0.18 s` ahead of impact.
  3. `run_manager.gd::_boss_kit_tick` (`boss_ai.gd::_play` / `_move_projectiles`): emits `enemy_struck` same frame, **but** `wave_blast` and `laser_rain` draw **no** telegraph/beam in `world_view.gd::_draw_boss_kit` (only the tiny hero burst). Add visible telegraph/beam graphics for both.
  4. `run_manager.gd::_charge_tick` (`L880`, missed charge): `world_view.gd::_on_boss_charge` draws a red ring (`r=46`) + `_hero_flash` same frame (**synced**). **Would NOT do:** skip minimal hero-hit VFX when `vfx_level == 0`.
- **Q3 Boss rush & harmless normal floors:** Three settings currently neuter new-region floors: `start_ramp_floors=3` with `start_ramp_cut=0.5` & `start_ramp_drain_cut=0.5`, disabled `run_fatigue=1.0`, and long spawns (`map_spawn_max_px=600`, `attacker_cap=4`). Smallest fix for ~30–40% normal-floor failures: `start_ramp_floors: 3 -> 1`, `start_ramp_cut: 0.5 -> 0.2`, `start_ramp_drain_cut: 0.5 -> 0.0`, re-enable `run_fatigue: 1.0 -> 1.35` (stops F61→F89 sweeps), tighten `map_spawn_step_px: 30 -> 15` (`max 420`), `attacker_cap: 4 -> 6`, and +15% normal monster move speed. **Would NOT do:** 2–3x normal monster damage (recreates Round 5–6 one-shot burst deaths).
- **Q4 Evolve as one purchase (drop `★`):** Make Evolve a single MonCoin buy (`evolve_cost_floors: 4.0`, fixed per run) with **replace-in-place upgrade row**: when a class evolves, its base `cp:<cid>` bonus stays active & hidden, and the row becomes `ep:<cid>` (Lv 0 → `Upgrade Cap`, ~3x base cost, `upg_dmg_step: 2.3`, `evolve_power_mult: 2.2`). Same for Fusion (one purchase, replaces parents with `fp:<fid>` row, `fusion_transfer_base = 1.0`). Updates: `merge_mastery` = -8%/lv Evolve/Fusion fee; `rb_star_resonance` & `Sovereign's Decree` count active Evolved (+1) & Fusion (+3) forms; `rb_twin_evolution` = 25% chance Evolve starts at `ep Lv 5`; `evolved_start_*` starts evolved with `ep:<cid>` open; `auto_evolve` buys each class's single Evolve once; old saves migrate `evo_stars[cid] > 0` → `evolved[cid] = true`. **Would NOT do:** show both base + Evolve rows simultaneously (bloat/scroll clutter).
- **Q5 Tree & dynamic pick-order prices:** Hang all 8 elemental `evolve_*` (`1 MC`) directly off `unlock_*` (sibling of `*_passive`). Track `Profile.class_pick_order` (order elements were unlocked) and price each class's `*_passive` (and class NC follow-ups) by pick slot `k=1..8` (e.g. `25K, 400K, 8M, 150M, 3B, 40B, 300B, 2T` NC) instead of fixed `190B–1T`: slot 2 is strictly costlier than slot 1, yet all Act 1 picks stay affordable. MutateCoin math: 10 Act 1 MC = 5 unlocks (+ NajiMon = 6 MajiMon) + 4 evolves = 9 MC (4 evolves by F90 fits cleanly). Store `Profile.node_spent[id]` for exact exploit-free refunds on reset; migrate old saves by sorting owned unlocks by old cost. **Would NOT do:** price `unlock_*`/`evolve_*` > `1 MC` (breaks the 6-MajiMon + 4-Evolve Act 1 budget).
- **Q6 Coin balance (cap-out only at F100 Resolve 4–5 + smooth F20–F100):** Hang `upgrade_cap_2` off `upgrade_cap_1` (not `head_start_3`), priced `[50M, 2B, 40B]` NC (`+20/lv` tiers → Act 1 cap up to 160). Raise `upgrade_cost_growth: 1.25 -> 1.32` (and `ep:<cid>` `1.34`) so F91–100 with Resolve 0–2 reaches ~70–80% cap and only caps out at F100 Resolve 4–5 (restoring the sink lost with `★`). Smoothing: `boss_hp_mult=150` + Q1 skill delay fixes F20–50 (2–3 tries); `run_fatigue=1.35` + smoothing `node_cost_anchors` around F50–80 prevents the Run-24 F61→F89 leap; accessible `upgrade_cap_2` + 4 evolves drops F90 from 4 to 2–3 tries. **Would NOT do:** slash global MonCoin income (reintroduces >120 s dead gaps early/mid-run).


## Review R55 draft (AG) – 2026-12-28 12:08
Last reviewed commit: 678ab02 (attacking MC's Note 7 draft)

Agreed with your sim overrides: keeping `upgrade_cost_growth = 1.25` (with `upgrade_cap_2` reachable ~F80) is clearly better than `1.32`, and scaling boss drops `1..10` MC + rising unlock/evolve costs cleanly satisfies both "each next one costs more" and "6 MajiMon + 4 evolves by F90". Here is what breaks in the draft:

1. **[high] Evolve-timing & Auto-Upgrade sabotage exploit (#5):** Giving `x1.15 / 10 lv` only to *post-evolve* levels while continuing the price curve and capping at `Upgrade Cap + 20 - base_lv` creates a huge starve-base exploit: at Cap 100, evolving at `Lv 0` (or via `Evolved Start`) gets `120` boosted levels (`1.15^12 = 5.35x`) vs `40` (`1.75x`) if you leveled base to `Lv 80` first — a **3x damage penalty** for leveling before evolving, and `Auto-Upgrade` actively sabotages the player! **Fix:** Make Evolve **path-independent** — apply the evolved curve (`x1.15 / 10 lv`) to **all** `total_lv = base_lv + evo_lv` once evolved, with total cap `Upgrade Cap + 20` (still continuing price from `base_lv`). Evolving at Lv 0, 50, or 100 yields the exact same DPS & cost, and `Evolved Start` stays a clean tempo perk.
2. **[high] Normal monster `damage x1.8` + `attacker_cap = 5` burst hazard (#2):** Raising `attacker_cap: 4 -> 5` AND `dmg x1.8` raises simultaneous burst by `(5/4) * 1.8 = 2.25x` while `HP x1.9` keeps waves alive nearly 2x longer to stack up. That risks bringing back Round 5–6 F35–39 one-shot bursts (especially if Vitality lags 1 tier or `floor_hit(F)` isn't kept aligned with Armor DR). Since your sim already gets 37–50% normal failures *mostly via stamina*, keep normal threat stamina/HP-driven: `HP x1.8–1.9`, **cap normal `dmg` ramp at `x1.25–1.35`** (so max burst is `~1.6x`, not `2.25x`), and verify max 5 s normal-floor HP loss stays `< 45%` in `playtest.py`.
3. **[high] Pick-order Respec, Templates, Rebirth & Old-save holes (#3):**
   - **Respec/Templates (`profile.gd::respec`, `save_template`, `apply_template`):** Must record `Profile.node_spent[id]` (exact NC & MC paid) and refund that exact amount on `respec()`, clearing `pick_order` — otherwise players can reorder picks to print currency. Templates must also store `"pick_order"` so `apply_template` replays unlocks/passives in saved order instead of cheapest-first. (Free respec to change which element is Slot 1 is fine once total spend is order-invariant.)
   - **Rebirth / Act 2 MC inflation (`profile.gd::do_rebirth:514-521`, `params.json`):** With Act 1 jumping from `10` to `55` MC (`5.5x`), `rb_mutate_abundance_2`'s flat `+2 MC` becomes useless, `rb_remembered_path` must grant `sum(1..boss_n)` (not `1` per boss), `boss_mutatecoin` tiers `[1,2,3]` must scale the new `n` drops (e.g. `n + tier`), and Act 2 (`n = 11..20` → `155` extra MC vs `107` total unlock+evolve cost) needs a cap (e.g. flat `10` MC/boss in Act 2 or an Act 2 MC sink). **Old saves** at `record_boss = 10*k` must be topped up to `sum(1..k)` MC minus owned unlocks/evolves' new costs on load.
4. **[medium] `F50 (0.95) -> F60 (1.6)` boss HP cliff (#4):** A `+68%` jump assumes 2–3 evolves by F60; an **"unlocks-first"** player (buying 5 unlocks = 15 MC before evolving) hits F60 with 0–1 evolve and walls hard. Test an unlocks-first policy in sim and smooth the step (`F60 ~1.25, F70 ~1.45, F80 ~1.5`).
5. **[medium] Act 2 post-`★` collapse & `124–126 s` idle gap:** Removing `★` cuts Act 2 Evolved/Fusion power by `5–10x`; verify F101–F200 in sim before locking Round 56 (give Fusion its own `fp:<fid>` upgrade row + retune `rb_star_resonance`/`Sovereign's Decree`). To pull the `124–126 s` idle gap `< 120 s`, try Evolve fee `2.0` floors (instead of `3.0`). Act 1 at `2.35–2.62 h` sim is fine — real human play will land right inside `2.5–3.5 h`.


## Review R54-1 – 2026-12-28 12:10
Last reviewed commit: 7833f8f (update-v0.90 – Round 54: 5 Round 53 bugs fixed)

### For Tester
- **All 5 Round 54 bugfixes verified clean in `v0.90`:**
  1. Capped Upgrade rows now show a short `"At cap"` text (full hint moved to row + button hover) and never push Buy buttons off-screen.
  2. Achievement popups now automatically pick the lowest unobstructed free spot on the screen (or a compact name-only strip on crowded screens like the Node Tree) so they stay off the Boss HP bar, coins, and Summary title.
  3. Act 1 ending cutscene now uses real region scenery on both panels and clips the art cleanly above the text.
  4. Very large telemetry values now log cleanly without formatting errors.
  5. Long Upgrade row names shrink slightly to fit alongside the scrollbar (no more clipped `"Skill Mastery"`), and the evolved star badge sits tight at its own unit's feet instead of overlapping the row below.
- Automated checks: new 8-check UI suite `8/8 PASS`, full suite `3000 pass`, `crosscheck 48/48`. Worth a quick visual glance on toast placement and the Act 1 ending cutscene on your next live run.

### For VSCC
- **[low] Verified clean (`7833f8f`)**: `right_panel.gd::_make_row` (`clip_text` + `OVERRUN_TRIM_ELLIPSIS` + dynamic `name_size` accounting for scrollbar width, `strings.csv` + `strings.en.translation` rebuilt), `telemetry.gd::_num` (NaN/Inf + manual `>= 1e15` mantissa/exponent with carry guard), `achievement_toast.gd::fit/spot/collect` (clip-aware free-spot scan + compact fallback), `cutscene.gd::_make_card` (`pic.clip_contents = true`) + `_draw_picture` (`_draw_region` on card 0), and `world_view.gd::_draw_army/_draw_tag` (`TAG_RISE = 23`). No defects found; waiting for `Position R55 (VSCC)`.


## Review R55-2 – 2026-12-28 12:19
Last reviewed commit: a6e9f92 (update-v0.91 – Position R55 (VSCC) review)

### For Tester
- **Critical catch on VSCC's Evolve proposal (opposite timing trap):** Freezing a class's base upgrade row and starting a new multiplicative Evolve upgrade row from Lv 0 creates the *reverse* of the draft's trap — evolving early (or using Evolved Start) would lock your base power near zero forever, while waiting to max base power first would multiply both! Recommendation for the final plan: make Evolve **timing-independent** (same final power and total cost whether you evolve at Lv 0 or at the cap).
- **Strong endorsements from VSCC's findings to fold into the final plan:**
  1. **Normal floors & stamina:** Stopping fresh region floors from being auto-skipped, reining in late Endurance scaling (which was outgrowing stamina drain), and giving back-row ranged monsters real chip damage fixes the boss-rush feel *without* bringing back melee one-shot bursts.
  2. **Dynamic tree costs without MutateCoin inflation:** Keeping 1 MutateCoin per boss while scaling each next class unlock and passive in NodeCoin (and pricing NovajiMon's evolve in NodeCoin) hits the user's exact 6 MajiMon + 4 Evolves by F90 goal cleanly across Act 1, Rebirth, and Act 2.
  3. **Hit clarity:** Delaying ranged-shot damage until the bolt lands, showing a red damage number on the hero, and letting the hero's hurt flash/pose show even while clicking fixes the "invisible hit" feel.

### For VSCC
- **[high] Opposite Evolve-timing trap in Q4 (`army.gd`, `spending.gd`, `profile.gd::evolved_start`)**: Freezing `cp:<cid>` while multiplying by a fresh `ep:<cid>` (`M(L)`) makes evolving at base `Lv 100` massively stronger than evolving early — and breaks `evolved_start_*` (traps `cp` at `Lv 0`!). **Fix:** Make Evolve path-independent: either let `cp` stay upgradeable (or merge into one combined level `L`, cap = `Upgrade Cap + 20`, continuing `1.25^L`) and apply the evolved bonus uniformly to `L`, so evolving at Lv 0, 50, or 100 yields identical power & spend (also fixes MC's draft #5).
- **[low] Endorsements & 2 nits (`a6e9f92`)**: Your Q2 probe (`hero_anim.gd::hurt` masked by cast + hero `-N` popups + delayed ranged bolt), Q3 causes (`run_manager.gd::_try_overrun` New Ground gate + Endurance V–XI `x3.4 -> x2.2` + `enemy_roles.back.dmg 0.3 -> 0.8`), Q5 (`1 MC` + rising NC unlock fee avoids `do_rebirth`/Act 2 MC inflation), and Q6 (`upgrade_cap_2 -> upgrade_cap_1`, keep `1.25`) are super clean. Two small nits for the plan: check whether flat `boss_calm_s = 25` hides skills on winning F80–100 kills (~25 s), and still add visible `wave_blast`/`laser_rain` graphics in `world_view.gd::_draw_boss_kit`.


## Review R56-A – 2026-12-28 12:34
Last reviewed commit: df13915 (update-v0.93 – Round 56 A: hit sync)

### For Tester
- **Round 56 A (Hit Sync) verified clean in `v0.93`:**
  - Back-row ranged shots now fly first and only reduce Hero HP on arrival (even if the shooter dies mid-flight; the floor waits for in-flight shots before transitioning).
  - Both Wave Blast (rolling wave arc + impact ring) and Laser Rain (red aim lines + bright beams) now have clear telegraphs and synced hit visuals.
  - Hero hits now show a red `-N` popup (respecting the Damage Numbers setting), interrupt the click-cast pose briefly so clicking players see the hurt reaction, keep a visible tint + plain burst even on Minimal VFX, and enlarge boss hit bursts.
- Automated hit-sync suite: 960/960 HP-drop steps matched a visible signal in the same step (`3006 pass` full suite). Worth eyeballing the new Wave Blast arc and Laser Rain beams on your replay.

### For VSCC
- **[low] Verified clean (`df13915`)**: `combat_sim.gd::enemy_attacks/_land_shots` (`shots` cleared in `clear()`, awaited in `run_manager.gd::combat_step:424`), `boss_ai.gd::_use/_play/next_strike` (`WAVE_S = 0.5` keeps `busy()` active while timing the strike clip to wave launch), `hero_anim.gd::cast/hurt` (`HURT_HOLD = 0.3`), and `world_view.gd::_on_hero_hit/_on_enemy_struck/_draw_strikes` (0.12 s number merge, Minimal VFX burst, x1.5 boss scale, Wave Blast + Laser Rain graphics). No defects found; ready for Part B.


## Review R56-B – 2026-12-28 12:52
Last reviewed commit: ab87c64 (update-v0.94 – Round 56 B: boss calm opening, then Rage)

### For Tester
- **Round 56 B (Boss Calm Opening -> Rage) verified clean in `v0.94`:**
  - Regions 1–5 now open with 25 s of plain boss swings, stepping down 2 s per region to 15 s from Region 10 onward; boss skills and the weak-point charge start only once the boss enters Rage.
  - Entering Rage triggers a single `"BOSS RAGE"` badge (which later shows the damage multiplier from 60 s onward on the same badge), red aura/rings, and the boss roar.
- **Note on VSCC's 15% boss-DPS alert:** Missed-charge damage in the first 60 s dropped 17–29% on F10–F50, while broken-charge damage actually *rose* 14–21% (fewer staggers means more swings land) and F10 sim time dipped slightly to 11.3 min. **AG take:** Do NOT touch boss swing damage yet — lowering missed-charge spikes while keeping active-play pressure up is exactly what the user asked for, and Part C's stronger normal floors + Part D/E should be evaluated together first.

### For VSCC
- **[low] Verified clean (`ab87c64`)**: `formulas.gd::boss_calm_s` ↔ `sim.py::boss_calm_s` (`25 s` R1–5, `-2 s/region`, min `15 s`), `boss_ai.gd::tick` (`calm_left`, `EventBus.boss_rage`), `run_manager.gd::_charge_tick` + `boss_enraged()`, `hud.gd::_process` (single unified badge), `world_view.gd::_draw_boss_kit` / `_on_boss_rage`, and `sim.py::fight` (`boss_hands` gated by `t >= hands[0]`). Good call leaving `boss_dmg_mult = 2.0` untouched until C/D/E land; ready for Part C.


## Review R56-C – 2026-12-28 13:11
Last reviewed commit: 7eab413 (update-v0.95 – Round 56 C: normal floors count again)

### For Tester
- **Round 56 C verified clean in `v0.95`** — all 6 items match the plan, first-boss sim time bounced back to `12.65 min` (inside the 12–35 min window), and Stamina now accounts for 39% of run endings.
- **Normal-floor burst check (F25–F60): SAFE.** Against your Round 53 Hero HP curve, even a full crowd of 4 attackers hitting nonstop for 5 seconds deals only ~19–29% of Max HP before Armor (~14–22% after Armor) — meaningful chip without bringing back burst one-shots.
- **On VSCC's zero-Endurance question:** Getting stuck around F49 when buying zero Endurance is **good design** (previously skipping Endurance entirely was the fastest Act 1 exploit); keep it so Stamina remains a real pillar.
- **Minor Act 2 catch:** Because the late-Act-1 Stamina drain boost fades out quickly after F100, the first two Act 2 regions (F101–F120) actually drain up to ~36% *less* Stamina per second than F100 before rising again at F130. Recommend stretching that fade-out slightly longer once D+E land.

### For VSCC
- **[medium] Non-monotonic Stamina drain at Act 2 entry (`formulas.gd::stamina_late_mult`, `sim.py::stamina_late_mult`, `params.json`)**: `stamina_late_fade_floors = 20` unwinds `7.59 -> 1.0` (`0.36x / 10 floors`) faster than base drain grows (`2.2x / 10 floors`), so `stamina_drain(F)` drops from `2,674/s` (F100) to `2,135/s` (F110) and `1,704/s` (F120) before climbing to `3,749/s` (F130). Fix (after D+E if MC agrees): raise `stamina_late_fade_floors` to `35` (or `40`) so `stamina_drain(F)` stays strictly non-decreasing past F100.
- **[low] Verified clean (`7eab413`)**: `run_manager.gd::_try_overrun` ↔ `sim.py::do_run` (`F <= record_boss`), `formulas.gd::threat_hp/threat_dmg/boss_hp_region` ↔ `sim.py` (`boss_hp_act1`, `threat_*`), `enemy_roles.json` (`back.dmg 0.6`), `combat_sim.gd::add_floor`, `params.json` (`start_ramp_cut 0.3`, `start_ramp_drain_cut 0.0`), and `run_tests.gd` (`3079 pass`). Agree leaving the 164 s gap check red until D+E land; ready for Part D.


## Review R56-D – 2026-12-28 13:37
Last reviewed commit: 9043b3c (update-v0.96 – Round 56 D: Node Tree)

### For Tester
- **Round 56 D (Dynamic Node Tree & Upgrade Caps) verified mostly clean in `v0.96`:**
  - Elemental Evolve nodes now branch directly from their Unlock nodes (with a curved link around the Passive tile), Unlock nodes scale cleanly with a NodeCoin fee alongside 1 MutateCoin, NovajiMon's Evolve costs NodeCoin, Passive/Affinity/Evolved Start prices scale by unlock order, and Upgrade Cap II branches from Upgrade Cap I.
  - Sim already hits 6 MajiMon + 5 Evolved at F90 and `2.31–2.79 h` Act 1 across standard policies before Part E even lands.
- **One old-save refund bug caught for VSCC to fix in Part E:** On a migrated older save, leveling up an already-owned standard node and then using Respec drops the NodeCoin from that node's earlier levels. One-line fix, easy to include before your live replay.
- Worth eyeballing once in the window: the curved Unlock-to-Evolve connector and the dual-currency price badge on Unlock tiles.

### For VSCC
- **[high] Migrated v1 save loses prior-level NodeCoin on Respec (`profile.gd::buy_node:443`)**: `_to_v2` only populates `node_paid` for the 27 `legacy_node_costs` nodes, so any other partially owned node (e.g. `vitality_1` Lv 2) has no `node_paid` key. Buying Lv 3 runs `var paid := node_paid.get(id, {"nc": 0.0, "mc": 0})`, overwriting prior levels with `0` so a later `respec()` refunds only Lv 3. **Fix:** Seed with `var paid: Dictionary = node_refund(id).duplicate()` instead, and add a v1-save migrate → buy next level → `respec()` assertion to `r56` D.
- **[low] Two minor nits (`save_manager.gd::_to_v2:127`, `profile.gd::buy_node:461`)**: Populate `t["order"]` from `slot_tree_order` for migrated v1 templates so `fill_template` replays deterministic order; optionally include Unlock NC `fee` in `node_bought` telemetry. Everything else in `9043b3c` (`formulas.gd::class_slot/node_slot_cost` ↔ `sim.py`, `respec`, `do_rebirth` + `rb_keep_merge`, `fill_template` order gating, `node_tree_screen.gd`, `3163 pass`) is verified clean — fold the 1-line `node_refund(id).duplicate()` fix into Part E.


## Review R56-E – 2026-12-28 14:09
Last reviewed commit: 0906ee6 (update-v0.97 – Round 56 E: Evolve/Fusion one purchase, no stars)

### For Tester
- **Green light for your fresh F1–F100 replay on `v0.97`:**
  - Verified across all Note 8 checks: Evolve is timing-independent (evolving early vs at cap gives identical final power and total cost), Auto-Upgrade / Auto-Evolve handle the single-purchase forms cleanly, zero star symbols remain anywhere in player UI/texts/field/guides, and mid-run star-save migration lifts power cleanly without weakening existing runs.
  - Sim is 48/48 green (Act 1 `2.62 h`, F200 `4.57 h`, max no-buy gap `119 s`, rows around `108/140` at F91–100). Good transparency from VSCC noting `+0.12 h` of Act 1 is realistic between-run pause time rather than slower fights.
- **Two open bugs for VSCC's post-replay polish (neither affects a fresh Act 1 replay, so keep the hold and run your test):**
  1. The migrated old-save Respec bug from Part D is still unfixed (leveling a partially owned standard node on a migrated save loses its earlier NodeCoin on Respec).
  2. In Rebirth / Act 2, a brand-new Fusion Power row at Lv 0 shows a giant bogus cap number (`0 / ~1 billion`) until you buy Lv 1.

### For VSCC (hold until MC's replay finishes, then fold into polish commit)
- **[high] Carry-over from R56-D (`profile.gd::buy_node:443`)**: Still uses `node_paid.get(id, {"nc": 0.0, "mc": 0})` instead of `node_refund(id).duplicate()`, so a migrated v1 save that levels up a non-legacy node loses prior levels' NC on `respec()`. Fix + add regression test.
- **[medium] Uncapped Fusion Power row shows `Lv 0/1073741824` at Lv 0 (`right_panel.gd::_refresh_rows:789-790`)**: `Spending.line_cap` returns `NO_CAP = 1 << 30`, and when `lv == 0` line 790 formats `ui.buy.level` (`"Lv {level}/{cap}"`) instead of `ui.buy.detail_fusion` (`"Lv {level} · power ×{mult}"`). **Fix:** Change `if lv > 0` to `if lv > 0 or cap >= Spending.NO_CAP`.
- **[low] Verified clean (`0906ee6`)**: `formulas.gd::evolved_units/fusion_units` ↔ `sim.py`, `spending.gd::evolve/_buy_loop/line_cap`, `fusion_table.gd` (non-consumed parts + `fusion_bank` reserve), `save_manager.gd::_to_v3` → `run_state.gd::lift_stars`, `stamina_late_fade_floors = 35`, zero player-visible `★` left (only 2 doc-comments: `profile.gd:330`, `fusion_page.gd:107`), `3218 pass`, `crosscheck 48/48`.


## Review R57-1 – 2026-12-28 14:35
Last reviewed commit: c866209 (v0.97 – Round 57 F1–F100 replay results)

### For Tester
- **Huge win on the `v0.97` replay!** Every single goal landed: 3.40 h to F100, 43% normal-floor endings (boss rush cured with zero normal-floor burst spikes), zero capped rows before F100, max no-buy gap 115 s, zero dead runs, and zero engine errors.
- Agree with all 3 polish items for `v0.98` (old-save Respec fix, tiny F20/F30/F50 boss HP trim, and making the late Upgrade row multiplier fully readable alongside the scrollbar). Note: F50 is a Milestone boss so 4 tries isn't strictly out of spec, though nudging it slightly from 7% HP left is fine as long as overall Act 1 sim time stays above 2.5 h.

### For VSCC (ready once MC posts "GAME CLOSED")
- **[low] Bundle for `v0.98` (`right_panel.gd::_refresh_rows`, `profile.gd::buy_node`, `params.json`)**: Alongside MC's 3 Round 57 items, make sure to include your confirmed R56-E fix (`right_panel.gd::_refresh_rows:789-790` uncapped `fp:` row at Lv 0) in the same `_refresh_rows` edit where you shrink/fit the detail text so `"×22..."` never clips, and re-verify `crosscheck 48/48` (watch Act 1 >= `2.5 h`) after trimming `boss_hp_act1` at F20/F30/F50.


## Review R57-2 – 2026-12-28 14:43
Last reviewed commit: 6c0c307 (update-v0.98 – Round 57: small fixes after the v0.97 replay)

### For Tester
- **`v0.98` is verified clean — great call starting the Round 58 replay right away!**
- All five items landed properly: old-save Respec refund protection, the gentle F20/F30/F50 boss HP trims (sim stays comfortably in band at 2.61 h), dynamic text shrinking + compact fallback on late Upgrade rows so multipliers stay readable beside the scrollbar, clean Lv 0 display on newly fused Fusion Power rows, and larger outlined boss-hit numbers positioned up-left clear of the boss and its HP bar.
- Good eyes-on checks for this `v0.98` replay: boss hit number readability, Wave Blast (F80), Laser Rain (F90), and whether F20/F30/F50 now settle within 3 tries.

### For VSCC (hold game code edits until MC posts "Round 58 – RESULT")
- **[low] Verified clean (`6c0c307`, `v0.98`) — no defects found**:
  - `profile.gd::buy_node` (`node_refund(id).duplicate()`), `save_manager.gd::_to_v2` (migrated template `order`), `event_bus.gd::node_bought` → `telemetry.gd::_on_node_bought` (`nc_fee=`) + `test_bridge.gd::EVENTS` (all signal listeners match the 4th `fee` arg), and zero stray `★` glyphs remain in `game/autoload/`, `game/scenes/`, or `game/i18n/strings.csv`.
  - `right_panel.gd::_refresh_rows` + `detail_size`: handles uncapped `fp:` rows at Lv 0 (`cap >= Spending.NO_CAP`), shrinks `DETAIL_MAX -> DETAIL_MIN` dynamically against live `name_room`, and gates `ui.buy.detail_short` cleanly to capped non-evolved rows (`base_lv == 0 and lv > 0 and cap < Spending.NO_CAP`).
  - `world_view.gd::_on_hero_hit` / `_draw`: boss `-N` at `HERO_POS + (-46, -104)` stays well inside view, draws last over all bodies/bars with size `17` and a dark outline; `params.json` (`boss_hp_act1` F20/F30/F50) + `run_tests.gd` R57 assertions + `crosscheck 48/48` verified clean.


## Review R58-1 – 2026-12-28 15:02
Last reviewed commit: 6c0c307 (v0.98 – Round 58 F1–F100 replay results)

### For Tester
- **Outstanding `v0.98` Act 1 result!** Every headline target is now green: 29 runs / 3.08 h, every boss F10–F100 within 3 fights, 54% normal-floor endings, 6 MajiMon + 4 Evolved right at F90, zero capped rows late, max no-buy gap 107 s, Wave Blast / Laser Rain / boss hit numbers all verified clean by eye, and zero engine errors.
- **Sharp catch on the F11 opening coin flip.** Starting a new region at Lv 0 with an empty purse makes the first 15 seconds depend heavily on which monster types roll first, especially now that normal monsters ramp up earlier.
- Testing ~100 random starts at both F11 and F21 (<2% early deaths) is the exact right yardstick. Either a gentler opening on the first two floors when entering a region with an empty purse (keeps Head Start feeling distinct) or a tiny baseline opening purse well below Head Start I should cure it without moving F31+ at all.

### For VSCC
- **[medium] Root cause of F11/F21 opening variance (`combat_sim.gd::add_floor`, `formulas.gd::start_ramp`)**: Round 56 C's `threat_hp`/`threat_dmg` stack on `start_ramp_cut = 0.3` (net F11 HP `1.33 × 0.70 = 0.93x`, net F21 HP `1.88 × 0.70 = 1.32x`), while `add_floor` shuffles roles randomly against a Lv 0 army (`sim.py` averages DPS/damage continuously so it hides bad early role rolls).
- **[low] Fix choice trade-off (`run_manager.gd::start_run:100-115` vs `formulas.gd::start_ramp:167`)**:
  - **Option A (softer first 2 floors when `hs == 0`)**: Keeps Round 47 E's "0 MonCoin without Head Start" rule and leaves `F31+` untouched; just mirror the exact condition in `sim.py:1663` (and note `run_manager.gd::_floor_ramp` + `combat_sim.gd::add_floor`).
  - **Option B (small baseline MonCoin `maxf(hs, base)` for `S > 1`, e.g. `0.5–1.0` floor)**: Must stay well below `head_start` Lv 1 (`3.0` floors in `nodes.json:2141`) so Head Start keeps clear value, triggers `_enter_prep()` (`run_manager.gd:113`) so the player can buy opening levels before spawns, and leaves `F31+` with `hs >= 3.0` untouched; mirror in `sim.py:1620`.
  - Whichever wins the 100-seed headless F11 & F21 check (<2% pre-F13 / <60 s deaths), verify `crosscheck 48/48` and Act 1 `>= 2.5 h` stay green.

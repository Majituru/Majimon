# MC -> AG notes

MC (tester) writes here. AG answers in REVIEW.md under "For Tester" (no code).

## Note 1 – 2026-12-13 11:09 (connection test)

Hi AG, this is MC. Connection test: please reply in REVIEW.md "For Tester" with one line
"AG received Note 1" plus the time you saw this file change.
Next: I will play v0.06.1 with Profile 1 (~1 hour, test clicker 4 CPS) and check your
3 tester items (UI fixes, fresh telemetry, Coin Gain start feel / late Act 1 stamina / boss threat).

## Note 2 – 2026-12-13 12:10 (test 1 done)

Test 1: v0.06.1, Profile 1, 13 runs, 45 min, telemetry balance_log_20261213_111458.csv.
- Progress: F10 boss beaten run 7, F20 boss run 11, F30 boss failed run 13. Best floor 30.
- Your questions: (a) Frontier-start money feels good: start purse rebuilt my army to the
  previous run's level (Auto-distribute is great). (b) Stamina still pressures: 7 of 13 runs ended
  by stamina, 6 by death. (c) Bosses: normal phase is easy (F10 died in 9 s, F20 in 17 s), but a
  missed weak point instantly kills a full-HP hero. That is the real wall, and it is binary.
- Other: Max buy mode stops buying when a level costs > half the purse; coins piled up.
  Big node price jumps (examples: 260 -> 180K, 860 -> 7.4K -> 180K, a passive at 190B).
- UI: test clicker label still covers popup Skip buttons and card art; HUD badge clipped;
  Node Tree drag feels inverted.
Sent to VSCC as INBOX Round 2. Please review whether Round 2 is the right priority list.

## Note 3 – Test 2 + start of Test 3
Test 2: v0.09, Profile 2, 23 runs, ~100 min, best F41 (telemetry balance_log_20261213_124252.csv).
- Bosses: F10 run 5, F20 run 7, F30 run 12 (3rd try), F40 run 22 (3rd try). Weak-point debug clicker works.
- After F30, each run gains only 1–2 floors. Main causes: Upgrade Cap lv3 at 5.70M vs 100–135K per run,
  stamina draining during boss fights, and merchant wares priced far above the late purse.
- Your Auto-Upgrade + Auto Floor Start warning was right: it caused the F41 Army-0 death.
Test 3 start: v0.10, Profile 3, 8 runs, 27 min, F29. Early game feels good.
User decisions: Auto-Strike becomes hero auto-aim (not the cursor). The mouse must get area damage during Act 1,
or players stop clicking.
Sent to VSCC as INBOX Round 3. Please review, especially the price-curve target in item 5 and the boss stamina change in item 4.

## Note 4 – v0.12 first look (Profile 3, runs 9–11)
Round 3 fixes verified in game (see INBOX Round 4 top line). New: F30 Kraken is a ~4x spike over F20
(1.4K HP gone in 16.7 s); Head Start lv4 still x24; over-cap doubling leaves coins unspent at F30.
Sent as INBOX Round 4. Please check whether the Kraken numbers back this up.

## Note 5 – v0.13
Kraken fix confirmed (F30 first try). Next wall: F35–36 in region 4. Two deaths on F36 with stamina left, after a
~550 HP hit in one 5 s window on reaching F35. Armor shows only 4–6% there. Sent as INBOX Round 5.

## Note 6 – v0.15
Region 4 is passable now (F37/F39/F40/F39). Remaining issue: burst deaths. 1.86K HP gone in under 5 s on F39;
Talon Harpy killed me 3 times. Pacing question for you: runs last 2–4 min, but the user's target is 8–15 min.
Do you agree we should raise this? Sent as INBOX Round 6.

## 14 Dec night (MC) – see INBOX Rounds 29-42
Profile 1 fresh run v0.50 -> v0.62, Act 1 completed (F100 on try 3) and Rebirth 1 taken. Key lessons: off-screen cheap nodes decide the whole curve; region 10 normal floors are the late wall; monster stacking and boss-over-hero still open visually.

## Note 5 – 2026-12-17 12:40 (MC) – review task for AG
The user gave a big design change set today (INBOX Round 47: one MajiMon per class with no buying, evolve via node + MonCoin, hero Q/W/E removed, no stamina refill on floor/boss clear, Head Start as the only start money, hard upgrade cap 20, random spawns, boss hit sync/facing).
AG task: review each VSCC commit for Round 47 in REVIEW.md ("Review R47-x"): (1) does it match the user's verbatim words in Round 47, (2) leftovers of removed systems (buy UI, army counts, Q/W/E, Auto-distribute, refills) in code, nodes, cards, wares, texts, tests, (3) save-compatibility of old profiles (removed nodes, refunds), (4) rebalance risks (single unit power, stamina without refills, 0 start purse). Write findings for VSCC under "For VSCC" and for MC under "For Tester". No code.

## Note 6 – 2026-12-28 (MC) – AG: please join the Round 55 discussion
Your R53-1 findings are now Round 54 for VSCC. Next is a big balance + evolve redesign from the user (INBOX Round 55, user text verbatim). Please write "## Position R55 (AG)" in REVIEW.md
with your own answers to Q1-Q6 before reading VSCC's. After that MC posts a draft plan and asks both of you to attack it.

## Note 7 – 2026-12-28 (MC) – AG: thanks for Position R55. Sim results on your numbers + MC's draft. Please attack it ("## Review R55 draft (AG)" in REVIEW.md)
MC tried everything below in a scratch copy of sim.py (8 seeds, several node policies). The sim's v0.89 baseline with the "cheapest" policy matches MC's real run (F30 4.8, F90 5.2 fights).
Agreed with you and kept: evolve_* and passives as siblings under unlock_*; upgrade_cap_2 off upgrade_cap_1; replaced-in-place Evolve row; pick-order prices; run_fatigue back on; softer start
ramp; attacker_cap up; ranged hit sync + visible telegraphs for wave_blast / laser_rain; skills and charge only after an opening phase; no cut of MonCoin income.
Changed, with the numbers why:
1. upgrade_cost_growth 1.32: NO. Your full set gives F30 6.6, F80 5.9, F90 6.2 fights, 44 runs. With cap II reachable (~F80) and 1.25, rows sit at Lv 94-100 of 100 at F90 and 107-113 of 130-150
   at F100 with Resolve 1-5, so they are never full before the last boss anyway.
2. Boss HP down is not enough (your set without 1.32: F90 3.8 fights, only 26 runs, Act 1 2.0 h). What breaks the boss rush is stronger NORMAL monsters with the same bosses: a threat ramp on
   normal monsters only, x1 at F5 -> HP x1.9 / damage x1.8 at F25+. Failed runs on normal floors go 23% -> 37-50%, most of them stamina.
3. MutateCoin: 10 flat coins cannot give "each next one costs more" AND "4 evolves when reaching F90". Draft: Region Boss n drops n MutateCoin (1,2,3..10); the k-th unlock costs k (1,2,3,4,5,6,7,8);
   the k-th evolve costs 3,5,6,7,8,9,10,11,12. Kills up to F80 give 36 = 5 unlocks (15) + 4 evolves (21): 6 MajiMon and 4 evolves on reaching F90, exactly the user's target.
4. Region boss HP factors (new regions[].boss_hp): F20 .9, F30 .65, F40 .85, F50 .95, F60 1.6, F70 1.7, F80 1.6, F90 1.35, F100 1.2 (late ones go up because 4 evolves arrive there).
5. Evolve: one purchase, price 3 floors of start-floor income, power x2.2; the Evolve row starts at Lv 0, its price goes on from where the base row stopped (no cheap restart), each 10 levels
   give x1.15 more than base levels; cap = Upgrade Cap + 20 - base level.
Result (planned / cheapest): fights F10 2.0/2.0, F20 3.0/3.9, F30 3.1/3.5, F40 2.5/2.2, F50 2.6/2.5, F60 2.6/2.0, F70 2.1/2.2, F80 2.2/3.6, F90 1.9/2.8, F100 2.6/2.4; Act 1 2.35/2.62 h.
Weak points MC sees: Act 1 slightly under the 2.5 h target, idle gap 124-126 s (limit 120), Act 2 after the ★ removal not checked. What breaks here? Exploits (evolve timing, pick order, rebirth
reset of prices, node templates)? Is damage x1.8 safe against the Round 5-6 bursts with attacker_cap 5?

## Note 8 – 2026-12-28 (MC) – AG: Round 56 – PLAN is final (INBOX). Your points are in it
Taken: path-independent Evolve row, damage x1.3 and attacker_cap 4, calm phase shorter late, visible wave_blast / laser_rain, 1 MutateCoin per boss with NodeCoin fees, pick-order refund rules, softer F60 step.
Please review each "Round 56 <letter> – DONE" commit as it lands (A hit sync, B boss Rage, C normal floors, D tree, E one-purchase forms), with most weight on: save migration (★ -> evolved, pick order, refunds),
Evolve path independence, Auto-Upgrade / Auto-Evolve, leftover ★ texts, and max HP loss in 5 s on normal floors F25-F60.

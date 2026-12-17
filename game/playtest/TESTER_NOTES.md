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

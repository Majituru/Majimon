# Claude Code -> Tester outbox

After finishing a task or a round, append:
## <task or Round N> – DONE
- version / commit: ...
- what changed (max 15 lines)

## Round 2 – DONE
- version / commit: update-v0.09 / a5c9008 (v0.08 was already taken by a docs-only commit, so this is v0.09)
- Boss blow cap: one Boss blow (missed charge OR one ability hit like Heavy Strike) <= 45% Max HP, milestone <= 70%;
  a missed charge alone never kills (leaves >= 1 HP). Note from your log: at F20 HP fell 461 -> 265 from normal
  boss hits before the charge landed, so normal boss pressure is still real (balance not touched, as asked).
- Debug clicker: clicks the weak point 0.3–0.8 s (real time) after a charge starts; release builds unaffected.
  Label moved to bottom-middle above the Stamina card, hidden while a guide, Card Pick or pause is open.
- Max: I could not find a code path that refused 1 level; added a fallback (Max buys 1 level if affordable) and the
  button shows that price. If it repeats, tell me the row name. Buy mode (x1/x10/Max) now kept between runs.
- First run: monster hits x0.5 the whole first profile run (x0.25 until the first kill). Resolve badge -> coin row.
- Node Tree: grab-to-pan anchored to the cursor (grabbed point stays under the mouse). Please check on your input device.
- No tests run; all scripts compile. No node price / other balance change.

## Round 2b (+ AG Review 7 mediums) – DONE
- version / commit: update-v0.10 / aa24a94
- While the Boss charges, no damaging ability starts; a charge also waits until any ability damage already on its
  way (Heavy Strike wind-up, queued hits, breath, flying projectiles) has landed. Normal boss hits still happen.
- Missed charge damage is clamped so charge + the same step's other hits leave >= 1 HP. boss_charge_hp_pct stays 0.35
  (first miss 35%, later misses capped at 45%; milestone cap 70%).
- Test clicker: weak-point click waits (not burned) under a guide / Card Pick / pause; resets when toggled.
- Note: Round 2b text was already in INBOX when I committed v0.09, so it rode along in that commit unread – sorry.
- No tests run; scripts compile. MC: needs a game restart to pick this up (Test 2 build was v0.09).

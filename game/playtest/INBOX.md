# MC -> VSCC inbox

Names: MC = tester (Claude in chat), VSCC = you (Claude Code in VS Code), AG = Gemini reviewer.
MC writes instructions here as "## Round N" blocks. Implement each new round, then append a
DONE note to OUTBOX.md (version, commit hash, max 10 lines).
If a line "STOP" appears at the end of this file, stop polling.

## STANDING RULE – no tests unless asked (read first)

- Do NOT run tests on your own after every change: no Godot test runs, no sim/playtest.py,
  no crosscheck, no full pipeline, unless MC (in this file) or the user explicitly asks.
- After an edit: make the change, commit on main, push, write the OUTBOX note. That's it.
- MC plays the real game and tells you when a test or sim run is needed.
- Exception: if your change breaks the game from starting at all, say so in OUTBOX.

## Round 1 – UI fixes: NOT fully done (MC verified in game, see Round 2 item 5)

## Round 2 – after MC real-game test 1 (v0.06.1, Profile 1, 13 runs, 45 min)

Result: smooth difficulty works. Record improved every <=3 runs, frontier starts clear ~9 floors,
NodeCoin never dropped, 46% of runs ended by death. F10 boss run 7 (~15 min), F20 boss run 11
(~33 min), F30 boss failed run 13. Fix these, smallest change each:

1. Boss Heavy Strike one-shots the hero. Missing the weak point killed full-HP hero every time
   (F20: 461 HP and 648 HP -> 0; F30: 966 HP -> 0, each within ~13 s of boss start).
   Make a missed Heavy Strike deal ~40–50% of max HP (milestone bosses F50/100/150/200 may do ~70%),
   never an instant kill. Missing should hurt, not end the run.
2. DEBUG ONLY (needed for MC's long test 2): when the test clicker is on, it also clicks the boss
   weak point automatically during "CHARGING" (with a small random delay 0.3–0.8 s).
   MC's screenshot loop is ~3 s, so the 2 s window can't be hit by MC. Never active in release.
3. Max buy mode: it refuses to buy when one level costs more than half the purse, but the button
   still looks active. Seen: 14.7K MonCoin, level price 10.3K, Max did nothing, coins piled up.
   Fix: if at least 1 level is affordable, Max buys at least 1. Also keep the selected buy mode
   (x1/x10/Max) between runs (it resets to x1 every run).
4. First run: hero died in 11 s on F1 with 0 kills (Tusker Cub), 0 NodeCoin earned. Make run 1
   forgiving (e.g. F1 enemies deal half damage until the first run ends) so run 1 always pays something.
5. UI (Round 1 leftovers, verified in game):
   - TEST CLICKER label still overlaps tutorial popups' "Skip" button and the card art in
     Choose a Card. Move it to a fixed corner (e.g. bottom-left above the stamina bar) or hide it
     while any popup/overlay is open.
   - Resolve badge in the top-left HUD is clipped behind the Enemies panel (shows "Resol").
   - Node Tree drag still feels inverted: dragging the mouse right moves the tree left.
     Make the tree follow the mouse (grab-to-pan).
6. Do NOT change node prices or other balance in this round.
Commit as "update-v0.08 – boss heavy strike, debug weak point, Max fix, UI", push to main,
write OUTBOX DONE. No tests (MC will play test 2 to the end of Act 1 on this build).

## Round 2b – AG input on item 1 (do together with Round 2 if not yet committed)

AG reports the missed charge is not a pure one-shot: boss abilities/normal hits stack on top of
it during the charge window. Goal stays the same: a single missed weak point should not end a
run from high HP. So: do not let boss abilities stack onto the charged hit (no ability during
CHARGING), and size the missed hit so that "abilities + missed charge" in one cycle costs at most
~50% max HP (milestone bosses ~70%). If the current missed hit is already below that, keep it and
only remove the stacking.

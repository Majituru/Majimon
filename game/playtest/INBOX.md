# Tester -> Claude Code inbox

The external playtester (another Claude, playing the real game) writes instructions here
as "## Round N" blocks. Implement each new round, then report in OUTBOX.md.
If a line "STOP" appears at the end of this file, stop polling.

## Round 0 – Make small edits small (do together with the docs cleanup)

Problem: a tiny change produced "38 files changed +12094 −9078"
(docs/CODE_MAP.md +850/−858, docs/CHANGELOG.md +49, tests/generated/*).
This wastes time and usage. Fix the workflow, no gameplay/balance changes:

1. Generated files must not be rewritten or committed on every change:
   - tests/generated/* and any sim/export output: add to .gitignore,
     remove from the repo index (git rm --cached), regenerate only when needed.
   - docs/CODE_MAP.md: either generate it with a script only on demand and
     .gitignore it, or keep it hand-written and update only the changed lines.
     Never rewrite the whole file.
2. CHANGELOG: one entry per version, max 5 lines. Keep only the last 5
   versions in docs/CHANGELOG.md, older ones in docs/archive/.
3. Edits: use targeted replacements; never rewrite whole files unless the
   whole file really changes. Do not re-read a whole large file to change
   one line; search for the section first.
4. Add these rules (short) to CLAUDE.md.
5. Goal: a typical balance tweak should touch only the 1–5 files involved
   (+ a 5-line changelog), not dozens.
Report in OUTBOX: "## Round 0 – DONE" with the before/after size of
CLAUDE.md, TECHNICAL.md, CODE_MAP.md, CHANGELOG.md and the commit id.

## Round 1 – (tester, 02:25) do after v0.06 + Round 0

Context: the tester's Mac screen is locked overnight (lock screen), so the
tester cannot play the real game until the user unlocks it. Until then,
use your own headless tools as a stand-in playtest.

1. CODE_MAP churn root cause: CODE_MAP lists line ranges (e.g. `253–335`).
   Any inserted line shifts every range below it -> ~1000-line diffs per edit
   (seen again tonight: CODE_MAP +996/−986, 45 files +20393/−9298).
   Fix: remove line numbers from CODE_MAP entirely; reference
   `file.gd::function_name` only. Then CODE_MAP changes only when a
   function/file is added, renamed or removed. Do the same for TECHNICAL.md
   if it has line numbers. Verify with a 1-line test edit that the commit
   touches <= 3 files.
2. After v0.06 is merged, run tools/playtest.py (or sim) for 3 player types
   (balanced / stamina-only / HP+armor-only), ~60 min of play each, and write
   to OUTBOX a table per type: run #, start floor, end floor, end reason
   (death/stamina), fight time, NodeCoin earned. Then check the 7 criteria:
   a) record improves at least every 3 runs
   b) NodeCoin per run never drops > 30% vs previous run
   c) frontier-start runs clear >= 4 floors (median)
   d) boss walls: <= 3 retries (balanced), <= 5 (weak build)
   e) run length R1 1–3 min, R2 3–5, R3+ 4–8, never > 15
   f) 30–70% of runs end by death (rest by stamina)
   g) < 10% of runs end with no meaningful node affordable
   Also confirm: stamina-only build dies to monsters, HP/armor-only build
   runs out of stamina. Mark each criterion PASS/FAIL with the number.
3. If a criterion FAILs, fix it in the same round (smallest change), re-run,
   then commit "update-v0.06.1 – <short>" and push to main.
4. UI (if not already done): revert Node Tree drag-direction change and
   remove auto-fit/edge arrows; allow more zoom-out instead. Run-end banners
   (EXHAUSTED etc.) stay at least 1.5–2 s before a click can dismiss them.
   Move the TEST CLICKER label so it does not cover HUD hints.
Report: "## Round 1 – DONE" in OUTBOX (max 25 lines incl. the tables summary).
The tester will verify in the real game once the screen is unlocked.

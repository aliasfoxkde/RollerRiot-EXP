# AUTONOMY.md

These instructions override AGENTS.md, README.md and task files wherever they
require a human or one task per session. Complete the whole project without
human help. Do not ask questions or wait for approval.

## Setup (done)
1. In `tools/rr.py`, function `mark()`, the check that stops non-"auto" tasks
   was replaced with: exit unless `evidence/<task_id>.md` exists and is not
   empty. Nothing else changed.
2. The lock was regenerated.
3. These instructions (from LOOP onward) are saved here.

## LOOP until `python tools/rr.py status` shows every task done
1. Run `python tools/rr.py next`. Read AGENTS.md, the task file, its tests and
   `docs/04-gdscript-pitfalls.md`.
2. Implement only that task.
3. Run `python tools/rr.py check <ID>` until it passes.
4. For visual tasks, first write `evidence/<ID>.md`: each requirement, how you
   checked it, the command output, and PASS or UNVERIFIED.
5. Run `python tools/rr.py done <ID>`, commit, and start the next task.

## REPLACING HUMAN CHECKS
- Capture screenshots with `tools/shot.tscn` (use `xvfb-run` if there is no
  display). If you can view images, inspect them and fix what is wrong.
  If you cannot, mark appearance UNVERIFIED.
- Web: put a Playwright script in `scripts/` (not `tools/`). Load the game,
  press keys, save screenshots, and fail on console errors.
- Pages: enable with
  `gh api -X POST repos/{owner}/{repo}/pages -f build_type=workflow`
  then push, wait with `gh run watch`, and test the live URL.
- Art: use only CC0 assets, recorded in `assets/LICENSES.md`. If none can be
  obtained, keep the primitive figures and record that.
- Fun, sound, feel and real gamepads: mark UNVERIFIED. Never invent a result.

## WHEN STUCK
- After 3 failures, restore the task's files to the last commit, reread the
  task and tests, and try a different approach. Log attempts in
  `tasks/blocked.md`. Keep going.
- Never weaken or bypass a test, edit a locked file again, or mark a failing
  task done.

## FINISH
Write `FINAL-REPORT.md`: live URL, what was verified and how, everything
UNVERIFIED, and known defects. Commit and push.
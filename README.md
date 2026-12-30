# Roller Riot: rebuild pack (attempt 2)

A specification, task list and locked acceptance tests for a local model. It contains **no gameplay code**; the model writes that.

## What you need
- Godot **4.7.2** stable (set `GODOT` to the executable path if `godot` is not on PATH)
- Python 3.9+ and git
- Any local agent harness that can read files, edit files and run commands

## Start
```
# copy this folder into a NEW empty repository (do not build on top of attempt 1)
git init && git add -A && git commit -m "spec pack"
git tag pack
python tools/rr.py status
python tools/rr.py next
```

## The loop
Start a **fresh session for every task** and give the model exactly this:

> Run `python tools/rr.py next` and follow AGENTS.md.

Recommended local settings, as starting points to adjust: at least 32k context, low temperature (0.1 to 0.3), and tool calling enabled.

## Your part
- After each task: `git log -1 --stat`. Only the files named by the task should change.
- Weekly or when suspicious: `git diff pack -- tests tools tasks/tasks.json src/sim/sim_config.gd` must be empty (unless you tuned on purpose). This also catches a model that edits the lock file itself.
- `visual` tasks are yours to accept: run the game, look, then `python tools/rr.py approve <ID>` in your own terminal.
- The first real milestone is **P4-08**: you play a full match with placeholder shapes. Tune until it is fun before any art.

## Tuning on purpose
Edit `src/sim/sim_config.gd`, then update its hash:
```
python -c "import json,sys;sys.path.insert(0,'tools');import rr;d=json.loads(rr.LOCK.read_text());p=rr.ROOT/'src/sim/sim_config.gd';d['src/sim/sim_config.gd']=rr.digest(p);rr.LOCK.write_text(json.dumps(d,indent=1))"
```
Some tests assert specific numbers, so large changes will need those tests updated by you.

## Reading order
`docs/00` why attempt 1 failed, `01` product, `02` rules, `03` architecture, `04` GDScript pitfalls, `05` art and audio, `06` testing, `07` roadmap, then `tasks/phase-*`.

## What has been checked
- The tests for phases 0 to 4 were run against a throwaway reference implementation (not included) and passed. Six AI matches produced 31 goals with no 0-0.
- A small cloud model (Claude Haiku 5.5), given only this pack, committed tasks P0-01 to P4-05 and got P4-06 passing before a usage limit stopped it. The locked files' contents were unchanged, and its full-match result was the same 31 goals.
- **Not checked:** your Qwen model (it may well do worse than the trial model), P4-07 onward with a model, gamepads, Windows, and anything a human has to judge. The P4-03 visual details were added after the trial.

## How far the tests go
Phases 0 to 3 and most of 4 are decided by tests. Looks, feel, fun and Phases 5 to 7 cannot be, so a human decides. Expect the tasks in Phase 6 (rigged art) to need outside assets.

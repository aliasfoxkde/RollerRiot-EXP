# Testing and "done"

`python tools/rr.py check <ID>`:
1. locked files unchanged,
2. the task's files exist,
3. project imports,
4. tests of this and all finished tasks pass,
5. no `SCRIPT ERROR` anywhere.

A test that makes no assertion fails, so a crash cannot pass silently.

## Run one test while working
```
godot --headless --fixed-fps 60 --path . res://tests/runner.tscn -- test_pass
```

## What tests cannot prove
Fun, readability, feel, looks, sound, real gamepads, exports. Those are `visual` tasks: a human runs the game.

## Commit
One task per commit: `P2-03: Push, guard and evade`.

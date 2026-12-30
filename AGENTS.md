# Rules for the coding agent (read every session)

You are building Roller Riot in Godot 4.7.2, GDScript, one small task at a time.

## Each session
If `python` is not found, use `python3`.

1. Run `python tools/rr.py next`. It names ONE task file.
2. Read that task file and the tests it lists. Before writing GDScript also read `docs/04-gdscript-pitfalls.md`.
3. Edit only the files the task names.
4. Run `python tools/rr.py check <ID>`. Fix your code until it prints PASS.
5. `auto` task: `python tools/rr.py done <ID>`, then commit. `visual` task: stop and ask the human.
6. End the session. One task per session.

## Never
- Never edit anything in `tests/`, `tools/`, `tasks/`, or `src/sim/sim_config.gd`. They are locked. `rr.py` detects changes.
- Never say something works unless you ran it in this session and saw it. Reading code is not verification.
- Never add features, systems or files the task did not ask for.
- Never use `randf()`, `randi()`, `randomize()` or the clock in `src/sim` or `src/ai`.

## When stuck
After 3 failed attempts at the same failure, stop. Write in `tasks/blocked.md`: task ID, the exact output, what you tried, your best guess. Then ask the human. A documented blocker is a good result. A faked pass is the worst one.

## Layers
`src/sim` = rules (no Nodes). `src/ai` = reads sim, returns commands. `src/view` = reads sim, draws it, reads input.
Sim coordinates: `Vector2(x, y)` is world `(X, Z)`. Team 0 (human) attacks +y.

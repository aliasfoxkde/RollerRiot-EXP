#!/usr/bin/env python3
"""LOCKED. Task runner and gate.

Commands:
  status          Show task progress
  next            Show the next task to work on
  check [ID]      Run tests for a task (default: current task)
  done ID         Mark a task complete (requires evidence for non-auto tasks)
  approve ID      Mark a task complete with human approval
  verify          Verify locked files are unchanged

Set the GODOT environment variable if `godot` is not on your PATH.

Examples:
  python3 tools/rr.py status
  python3 tools/rr.py next
  python3 tools/rr.py check P6-02
  python3 tools/rr.py done P6-02
  python3 tools/rr.py verify
"""
import hashlib, json, os, pathlib, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
TASKS = json.loads((ROOT / "tasks/tasks.json").read_text(encoding="utf-8"))
STATUS = ROOT / "tasks/status.json"
LOCK = ROOT / "tools/lock.json"
GODOT = os.environ.get("GODOT", "godot")


def locked_files():
    out = [ROOT / "src/sim/sim_config.gd", ROOT / "tasks/tasks.json"]
    for folder in ("tests", "tools"):
        out += [p for p in (ROOT / folder).iterdir() if p.suffix in (".gd", ".tscn", ".py")]
    return sorted(out)


def digest(path):
    return hashlib.sha256(path.read_bytes().replace(b"\r\n", b"\n")).hexdigest()


def verify():
    expected = json.loads(LOCK.read_text(encoding="utf-8"))
    actual = {p.relative_to(ROOT).as_posix(): digest(p) for p in locked_files()}
    bad = sorted(k for k in set(expected) | set(actual) if expected.get(k) != actual.get(k))
    for name in bad:
        print(f"LOCKED FILE CHANGED: {name}  (restore it: git checkout -- {name})")
    return not bad


def done_ids():
    return json.loads(STATUS.read_text(encoding="utf-8")) if STATUS.exists() else []


def current():
    done = done_ids()
    return next((t for t in TASKS if t["id"] not in done), None)


def godot(args, timeout):
    try:
        r = subprocess.run([GODOT, "--headless", "--path", str(ROOT), *args],
                           capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout)
    except subprocess.TimeoutExpired:
        return 1, "TIMEOUT: something loops forever or never quits"
    except FileNotFoundError:
        sys.exit(f"Cannot run '{GODOT}'. Install Godot 4.7.2 and set GODOT to its full path.\n"
                 f"Example: GODOT=/usr/local/bin/godot python3 tools/rr.py check P6-02")
    return r.returncode, r.stdout + r.stderr


def check(task_id):
    if not verify():
        return False
    ids = [t["id"] for t in TASKS]
    if task_id not in ids:
        sys.exit(f"Unknown task {task_id}\n"
                 f"Available tasks: {', '.join(ids[:10])}...\n"
                 f"Example: python3 tools/rr.py check P6-02")
    missing = [f for t in TASKS if t["id"] == task_id for f in t["files"] if not (ROOT / f).exists()]
    if missing:
        print("FAIL missing files:", ", ".join(missing))
        return False
    wanted = [t for t in TASKS if t["id"] in done_ids() or t["id"] == task_id]
    tests = list(dict.fromkeys(x for t in wanted for x in t["tests"]))
    code, log = godot(["--import"], 300)
    bad = ("SCRIPT ERROR", "Parse Error", "Compile Error")
    if code == 0 and not any(b in log for b in bad) and tests:
        code, log = godot(["--fixed-fps", "60", "res://tests/runner.tscn", "--", *tests], 600)
        if "RESULT " not in log:
            code = 1
    errors = [ln for ln in log.splitlines() if any(b in ln for b in bad)]
    shown = [ln for ln in log.splitlines() if ln.startswith(("FAIL", "RESULT", "  ", "TIMEOUT")) or any(b in ln for b in bad)]
    print("\n".join(shown[:60]))
    ok = code == 0 and not errors
    print(f"{'PASS' if ok else 'FAIL'} {task_id}" + (f" ({len(errors)} script errors)" if errors else ""))
    return ok


def mark(task_id, human):
    task = current()
    if task is None or task["id"] != task_id:
        sys.exit(f"Tasks are done in order. Current task: {task and task['id']}\n"
                 f"Example: python3 tools/rr.py done {task and task['id']}")
    if task["kind"] != "auto":
        ev = ROOT / "evidence" / f"{task_id}.md"
        if not ev.exists() or ev.read_text(encoding="utf-8").strip() == "":
            sys.exit(f"{task_id} needs evidence/{task_id}.md, non-empty. Write it first.\n"
                     f"Example: echo 'Evidence for {task_id}' > evidence/{task_id}.md")
    if not check(task_id):
        sys.exit(1)
    if human:
        if not sys.stdin.isatty() or input(f"Did you personally run and look at it? Type {task_id}: ").strip() != task_id:
            sys.exit("Not approved.")
    STATUS.write_text(json.dumps(done_ids() + [task_id], indent=1), encoding="utf-8")
    print(f"DONE {task_id}. Now: git add -A && git commit -m \"{task_id}: {task['title']}\"")


def main():
    args = sys.argv[1:] + [None, None]
    cmd, arg = args[0] or "status", args[1]
    task = current()
    if cmd in ("--help", "-h", "help"):
        print(__doc__)
        sys.exit(0)
    elif cmd == "status":
        print(f"{len(done_ids())}/{len(TASKS)} tasks done. Current: {task['id'] + ' ' + task['title'] if task else 'none'}")
    elif cmd == "next":
        if task is None:
            print("All tasks done.")
        else:
            print(f"Read AGENTS.md, then {task['path']}. Do only that task. ({task['kind']})")
    elif cmd == "check":
        sys.exit(0 if check(arg or task["id"]) else 1)
    elif cmd in ("done", "approve"):
        mark(arg, cmd == "approve")
    elif cmd == "verify":
        sys.exit(0 if verify() else 1)
    else:
        print(__doc__)
        sys.exit(1)


if __name__ == "__main__":
    main()
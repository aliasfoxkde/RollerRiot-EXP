#!/usr/bin/env python3
"""Invoke the headless viewtests runner and propagate its exit code.
Usage: python3 viewtests/run_unittest.py [test_name ...]
With no names the runner auto-discovers every viewtests/test_*.gd.
Set the GODOT environment variable if `godot` is not on your PATH."""
import os, pathlib, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
GODOT = os.environ.get("GODOT", "godot")


def main():
    args = sys.argv[1:]
    cmd = [GODOT, "--headless", "--fixed-fps", "60", "--path", str(ROOT),
           "res://viewtests/runner.tscn"]
    if args:
        cmd += ["--", *args]
    try:
        r = subprocess.run(cmd, timeout=600)
    except FileNotFoundError:
        sys.exit(f"Cannot run '{GODOT}'. Install Godot 4.7.2 and set GODOT to its full path.")
    except subprocess.TimeoutExpired:
        sys.exit("TIMEOUT: viewtests runner did not quit")
    sys.exit(r.returncode)


if __name__ == "__main__":
    main()

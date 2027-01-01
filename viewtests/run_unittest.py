#!/usr/bin/env python3
"""Invoke the headless viewtests runner and propagate its exit code.

Usage:
  python3 viewtests/run_unittest.py [test_name ...]

With no names the runner auto-discovers every viewtests/test_*.gd.

Set the GODOT environment variable if `godot` is not on your PATH.

Examples:
  python3 viewtests/run_unittest.py
  python3 viewtests/run_unittest.py test_palette
  python3 viewtests/run_unittest.py test_menu_buttons test_menu_geometry
  GODOT=/usr/local/bin/godot python3 viewtests/run_unittest.py

Exit codes:
  0  All tests passed
  1  One or more tests failed
  2  Runner could not start (Godot not found, timeout, etc.)
"""
import os, pathlib, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
GODOT = os.environ.get("GODOT", "godot")


def main():
    args = sys.argv[1:]
    if args and args[0] in ("--help", "-h", "help"):
        print(__doc__)
        sys.exit(0)
    
    cmd = [GODOT, "--headless", "--fixed-fps", "60", "--path", str(ROOT),
           "res://viewtests/runner.tscn"]
    if args:
        cmd += ["--", *args]
    try:
        r = subprocess.run(cmd, timeout=600)
    except FileNotFoundError:
        sys.exit(f"Cannot run '{GODOT}'. Install Godot 4.7.2 and set GODOT to its full path.\n"
                 f"Example: GODOT=/usr/local/bin/godot python3 viewtests/run_unittest.py")
    except subprocess.TimeoutExpired:
        sys.exit("TIMEOUT: viewtests runner did not quit\n"
                 "Example: Check that Godot is installed and accessible at: " + GODOT)
    sys.exit(r.returncode)


if __name__ == "__main__":
    main()
#!/usr/bin/env python3
"""Wrapper to run Godot tests via pytest-compatible interface."""
import subprocess
import sys
import re

def run_godot_test(test_name: str) -> bool:
    """Run a single Godot test and return True if it passed."""
    cmd = [
        "godot", "--headless", "--fixed-fps", "60",
        "res://tests/runner.tscn", "--", test_name
    ]
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    output = result.stdout + result.stderr
    
    # Check for RESULT line
    match = re.search(r"RESULT passed=(\d+) failed=(\d+)", output)
    if not match:
        print(f"FAIL {test_name}: no RESULT line in output")
        return False
    
    passed = int(match.group(1))
    failed = int(match.group(2))
    
    if failed > 0:
        print(f"FAIL {test_name}: {failed} test(s) failed")
        return False
    
    if passed == 0:
        print(f"FAIL {test_name}: no tests ran")
        return False
    
    print(f"PASS {test_name}: {passed} test(s) passed")
    return True

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 tools/run_tests.py <test_name> [test_name2...]")
        sys.exit(1)
    
    all_passed = True
    for test_name in sys.argv[1:]:
        if not run_godot_test(test_name):
            all_passed = False
    
    sys.exit(0 if all_passed else 1)

if __name__ == "__main__":
    main()
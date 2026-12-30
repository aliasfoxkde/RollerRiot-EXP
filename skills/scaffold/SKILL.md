---
name: scaffold
description: Create the skeleton and gates that are proven able to fail.
---

# Scaffold

If code already exists, keep its layout and add the gates around it. Exclude `aak/`, `aak.py` and `selftest.py` from every linter, type checker and test run. List in `protected` the lint, type and test settings files; leave a manifest unprotected if later tickets must add dependencies to it and it holds no such settings.

Create the folders, manifest, lockfile, strict compiler and linter settings, `.gitignore`, and `aak.gates.toml`. Install project-local dependencies only.

```toml
protected = ["pyproject.toml"]          # config files nobody may loosen later

[[gate]]
name = "lint"                           # "lint" and "test" are required
cmd = "ruff check ."
canary_path = "src/_canary.py"          # must not exist; the driver creates then deletes it
canary_text = "import os\n"             # a defect this gate MUST reject
```

Add every gate the stack supports: `format`, `lint`, `types`, `test`, `build`, `e2e` (drive the real program), `duplicates` (for example `npx jscpd`), `secrets`, `audit` of dependencies. Commands run from the project root and must not modify files (use format *check* mode). The test command must succeed with only a smoke test and fail on a failing canary test. CI, if the intake asks for it, runs these same commands.

Starting points (check the current docs; the canary decides whether a gate is real):

| stack | lint / format / types | test |
|---|---|---|
| Python | `ruff check` with a broad rule set, `ruff format --check`, `mypy --strict` | `pytest -q` |
| TypeScript | `eslint --max-warnings 0` (strict-type-checked), `prettier --check`, `tsc --noEmit` with `strict` | `vitest run`; Playwright for `e2e` |
| Rust | `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings` | `cargo test` |
| Go | `gofmt -l` (fail on output), `golangci-lint run`, `go vet ./...` | `go test ./...` |

For the test canary, plant a test that fails. For a stack not listed, find its strictest standard tools.

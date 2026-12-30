---
name: standards
description: Code quality rules applied to every step.
---

# Standards

**Before writing:** search the codebase (`rg`) for something that already does it. Extend or parameterise it. Then check the standard library, then installed dependencies, then consider a new one.

- One source of truth for each rule, constant and type. Configuration is data passed in, not copies of code.
- Parameterise when two real callers differ only in values. Do not abstract for a caller that does not exist.
- Small interface, large implementation. If callers must know how it works inside, redesign it.
- Deterministic: inject clock, randomness, filesystem and network. Seed randomness. Sort before iterating unordered data. Pin dependency versions and commit the lockfile.
- Validate at boundaries (user input, files, network). Inside, trust types. No empty catch blocks and no silent fallbacks.
- Strict mode everywhere the language has it; warnings are errors. Never suppress a warning: fix it.
- Comments explain why, only when the code cannot. Never describe status.
- Delete what you replace. No dead code, commented-out code or placeholder functions.

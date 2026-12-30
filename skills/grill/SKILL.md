---
name: grill
description: First-run interview that closes every gap before anything is built.
---

# Grill

Map the idea as a tree of decisions. Ask in rounds. A round holds every question whose prerequisites are already settled. Number each, give your recommended answer, and word it so "yes" accepts it. Wait for answers.

- Look facts up yourself (files, `docs/tools.md`, the web). Only ask for decisions.
- Cover: the problem and who has it; the three things it must do; what it must not do; platforms, language, hosting; data and privacy; accounts and secrets; budget and licences; how the human will judge success; software to learn from and what permission exists to inspect it.
- Challenge vague words ("fast", "simple", "secure") until each has a number or an observable behaviour.
- Use one name per concept. Record names in `docs/glossary.md`, and hard-to-reverse choices in `docs/adr/NNNN-title.md`, as they are settled.
- Anything secret stays out of files. Record the environment variable name only.

`docs/intake.md` needs these `## ` sections, all non-empty: Goal, Users, Must have, Out of scope, Stack and platforms, Constraints, Definition of done, References and permissions, Decisions, Assumptions. No "TBD" or "OPEN:". Write "none" when there is nothing.

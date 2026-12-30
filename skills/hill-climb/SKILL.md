---
name: hill-climb
description: Improve one measurable thing at a time, keeping every gain and reverting every loss.
---

# Hill climbing

Use when a ticket says "make X better" and X can be measured (a score, a count, a latency, a pass rate).

1. **Define the metric before touching anything.** One number, one command that prints it, recorded in the ticket. If it cannot be measured, stop and say so.
2. **Record the baseline.** Run the metric command, keep the number.
3. **One change per climb.** Change the single thing most likely to move the metric. Run the metric. Run the tests.
4. **Keep or revert.** Better: keep, and note the delta. Worse or equal: revert completely and try the next candidate. Never keep a change because it "feels right".
5. **Stop when the metric stops moving** or the ticket's target is met. Write the final number and the commands that show it.

Never trade a passing test for a better metric. Never report a gain you did not measure with the recorded command.
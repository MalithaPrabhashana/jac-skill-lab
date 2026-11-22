# 2026-11-22 jacify on a messy repo

Question: on a repo with real layers (ORM, repositories, services, DTO mappers, JWT, a second
server language, Redux), does a top-level jacify skill help agents that already have the area
skills? The 2026-11-21 repos were too clean to tell.

Practice task: `areas/jacify/tuning/jacify-L5-01-pronet` (3,257-line original in 114 files; Jac
reference 754 lines; 46 checks including a new carried-over-layers check).

Plan:

1. `baseline`: new-all-v3 and jacify-v1, 3 runs each. Read every transcript.
2. Held-out messy task written by a separate agent (`areas/jacify/heldout/`), not opened by me.
3. Jacify skill v2 from the baseline mistakes plus the three v1 gaps (tool functions made
   `def:pub`, a task-specific test example, an off-topic `with entry:__main__` example).
4. `v2`: jacify-v2 on the practice task, 3 runs.
5. `final`: new-all-v3 and jacify-v2 on the held-out task, 3 runs each.

Student budget: $90. No-skill and today's-skills arms left out for cost; the 2026-11-21 baseline
covered them.

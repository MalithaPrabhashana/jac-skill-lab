# 2026-11-21 jacify

Question: can a short top-level "jacify" skill, sitting on top of the area skills, get an agent to
convert a polyglot repo (Python server, React client, LLM call) into a proper Jac web app?

Task: `areas/jacify/tuning/jacify-L4-01-linkednotes` (see `areas/jacify/AREA.md`). Behaviour is
graded by the linked-notes tests and browser checks; "proper" by five `jacify:` checks.

Plan:

1. `baseline`: none, today-all, new-all-v3, 3 runs each. Read every transcript.
2. A held-out jacify task written by a separate agent (`areas/jacify/heldout/`), not opened by me.
3. Jacify skill v1 from the baseline mistakes, checked in the container; arm `jacify-v1`.
4. `v1`: jacify-v1 on the practice task, 3 runs.
5. `final`: today-all, new-all-v3, jacify-v1 on the held-out task, 3 runs each.

Student budget for the experiment: $120.

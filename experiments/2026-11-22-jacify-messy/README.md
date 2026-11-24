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

## Results

Spend: $69.96 for 15 student runs (baseline $27.81, v2 $11.69, final $30.46).

| Batch | Task | Arm | Pass | Turns/run (range) | Cost/run | Total tokens | Peak context |
|---|---|---|---|---|---|---|---|
| baseline | practice | new-all-v3 | 2/3 | 162.7 (121 to 192) | $4.91 | 16.6M | 214k |
| baseline | practice | jacify-v1 | 3/3 | 174.0 (163 to 186) | $4.36 | 14.6M | 198k |
| v2 | practice | jacify-v2 | 2/3 | 109.0 (96 to 118) | $3.90 | 13.5M | 181k |
| final | held-out | new-all-v3 | 3/3 | 152.7 (103 to 190) | $4.75 | 16.2M | 208k |
| final | held-out | jacify-v2 | 3/3 | 140.7 (122 to 165) | $5.40 | 19.6M | 210k |

Every run in every arm passed all six `jacify:` checks, including the new carried-over-layers
check: even on a 3,257-line layered repo with a second server language, agents with the area
skills drop the repositories, services, mappers, JWT and the AI service on their own.

What the transcripts show:

- Reading the original is the biggest cost. Runs that read file by file made 56 to 82 Read calls;
  runs that read one layer per shell command made 7 to 14. v2 told agents to read in bulk and all
  6 v2 runs did; 2 of 6 area-skill runs did it unprompted.
- Behaviour hides in the layers that disappear. The two practice failures (one area-skill, one
  v2) both lost a rule from the database layer: cascade deletes of a person's posts and job, a
  case-insensitive company match, and in the v2 run a company linked only from the person who
  works there, so removing that person lost the company (shared nodes must hang off root).
- `jac browse` self-checking varies from 20 to 66 calls a run and is the main source of spread;
  v2's "one pass per page" line did not reduce it (v2 final r3: 66 calls, 165 turns, $6.82).

Verdict: the jacify skill changes how agents work (bulk reading, the cascade rule) and is
followed every time (all 12 jacify-arm runs load it first, then every area skill), but on the
held-out repo it did not make runs clearly cheaper: 141 vs 153 turns with overlapping ranges, and
$5.40 vs $4.75 a run. Both arms passed 3/3. At this size and with these checks, the area skills
already do the jacify job; the top skill is not yet earning its 770 words.

Next if this continues: shared nodes on root and a browser-check budget in the skill (v3), and a
check that catches what really separates arms here, behaviour rules lost from deleted layers,
which the hidden tests already measure. More runs per arm (5+) before reading turns or cost.

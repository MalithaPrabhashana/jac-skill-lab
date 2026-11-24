# Package test, 2026-11-25

Question: does the forge's jac-streaming v2 help on the hidden exam, and is the gap in the
skills' text or in students not opening the right skills?

Task: areas/forge-streaming/heldout/forge-streaming-exam (streaming + login + saved data in one app).
Student: haiku. Judge: the usual browser judge. 8 runs per setup, interleaved A1 B1 C1 A2 ...

| Setup | Arm | Student gets |
|---|---|---|
| A | new-all-v3 | today's package, opened on demand |
| B | forge-2026-11-23-forge-poc-streaming-v2 | A plus jac-streaming v2 |
| C | forge-poc-streaming-v2-preload | B's skills, with all text preloaded in CLAUDE.md |

Readings: B > A means v2 helps and the POC tie was luck. C > B means the text is fine and the gap
is students not opening skills. All tied means the skill text itself needs work.

Health check before start (2026-11-25 01:25): colima started, proxy up, 53 GB free for Docker,
the exam's reference app judged 9/9 ($0.65). Cap: $60 for students and judges together.

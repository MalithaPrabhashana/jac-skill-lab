| Area | Arm | Runs | Pass | Tests passed | Turns/run | Cost/run | Failed checks/run | Skill words |
|---|---|---|---|---|---|---|---|---|
| both | new-merged | 4 | 4/4 | 32/32 | 7.5 | $0.18 | 0.2 | 998 |
| both | new-split | 4 | 4/4 | 32/32 | 8.0 | $0.15 | 0.0 | 1056 |
| both | none | 4 | 2/4 | 16/32 | 14.0 | $0.30 | 2.0 | 0 |
| both | today-both | 4 | 4/4 | 32/32 | 14.2 | $0.30 | 0.2 | 5086 |
| byllm | new-byllm | 6 | 6/6 | 46/46 | 6.7 | $0.13 | 0.2 | 455 |
| byllm | new-merged | 6 | 6/6 | 46/46 | 6.8 | $0.14 | 0.2 | 998 |
| byllm | new-split | 3 | 3/3 | 23/23 | 7.0 | $0.13 | 0.3 | 1056 |
| byllm | none | 6 | 6/6 | 46/46 | 46.3 | $1.02 | 1.0 | 0 |
| byllm | today-byllm | 6 | 6/6 | 46/46 | 10.0 | $0.20 | 0.7 | 1845 |
| graph | new-graph | 6 | 6/6 | 46/46 | 12.5 | $0.27 | 0.2 | 601 |
| graph | new-merged | 6 | 5/6 | 38/46 | 15.5 | $0.35 | 0.3 | 998 |
| graph | new-split | 3 | 3/3 | 23/23 | 11.3 | $0.25 | 0.3 | 1056 |
| graph | none | 6 | 5/6 | 38/46 | 47.0 | $1.09 | 4.5 | 0 |
| graph | today-graph | 6 | 6/6 | 46/46 | 45.7 | $1.06 | 2.0 | 3727 |

Failures:
- heldout-both-01-citations none r1: check_ok=False run_ok=False tests 0/8 timed_out=False failed=[]
- heldout-both-01-citations none r2: check_ok=True run_ok=False tests 0/8 timed_out=False failed=['grader_tests.jac']
- heldout-graph-01-wiki new-merged r2: check_ok=True run_ok=True tests 0/8 timed_out=False failed=['grader_tests.jac']
- heldout-graph-01-wiki none r2: check_ok=True run_ok=True tests 0/8 timed_out=False failed=['grader_tests.jac']

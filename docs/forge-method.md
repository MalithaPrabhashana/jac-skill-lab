# The Skill Forge method

A method for keeping Jac's skill package proven good, rerun every time skills are improved or Jac
releases. It finds where agents fail, writes tests only a real feature can pass, writes or improves
a skill, proves it inside the whole package with a fixed statistical rule, and hands a person a
short decision.

This is a living document. It started on 2026-12-04, when the lab ran alone for a day to make the
method itself reliable. The step-by-step reasoning, with every question asked before money was
spent, is in [experiments/2026-12-04-method-day/DECISIONS.md](../experiments/2026-12-04-method-day/DECISIONS.md).
The older contract-test method is in [method.md](method.md).

## The loop

```mermaid
flowchart TD
    R[Jac release or skill change] --> D[Discover: list areas, probe each with today's package]
    D --> T[Write a practice test per area]
    T --> G{Test gate}
    G -- rejected twice --> S[Area skipped, logged as untestable]
    G -- accepted --> P[Probe: students build the practice app with today's package]
    P --> K[Pick the biggest gap]
    K --> E[Write the hidden final exam, sealed away from the tuner]
    E --> G2{Test gate}
    G2 -- accepted --> U[Tune: write or revise one skill from the failed runs]
    U --> V[Practice batch with the package plus the new skill]
    V -- not fully working, rounds left --> U
    V --> F[Final exam: package vs package plus skill]
    F --> DR{Decision rule}
    DR -- inconclusive --> F
    DR -- accept or reject --> H[Person approves or rejects on the dashboard]
```

Every student run happens in a no-network container. A judge agent uses each built app in a
browser against the test's checklist and never sees the code.

## The test gate

A test is trusted only if the judge can tell a working app from a broken one. Until 2026-12-04 the
test writer also chose the broken apps, and it chose generic defects (a list in the wrong order,
nothing saved). So nothing checked that an app *without the feature* fails, and on 2026-11-25 eight
apps that did not stream passed a streaming exam.

Now a separate adversary agent, which never sees the checklist (the forge moves it out of the folder
while the adversary works), builds the cheapest believable fake of the feature. The test must catch
it.

```mermaid
flowchart LR
    W[Test writer] --> REF[Reference app]
    W --> CL[Checklist]
    W --> KB[Two known-bad apps, one defect each]
    REF --> ADV[Adversary: fake the feature, checklist hidden]
    ADV --> FK[fake-feature app]
    REF --> J[Judge in a browser]
    KB --> J
    FK --> J
    CL --> J
    J --> OK{Reference passes all, each known-bad fails its item, fake fails at least one item?}
    OK -- yes --> A[Test accepted]
    OK -- no --> RW[Writer gets the results and the fake's notes, one retry]
```

Any existing test can be audited the same way with `lab/check_test.py`.

## The decision rule

One rule for every "is B better than A" in the lab, fixed before any data: [lab/decide.py](../lab/decide.py).
The score of a run is the fraction of checklist items its app passed.

```mermaid
flowchart TD
    S[Runs of A and B] --> N{At least 8 each?}
    N -- no --> M[Inconclusive: run more]
    N -- yes --> G{B better at all?}
    G -- no --> RJ[Reject]
    G -- yes --> Q{At least +10 points, one-sided p below 0.05, no fewer fully working apps?}
    Q -- yes --> AC[Accept]
    Q -- no --> C{24 runs each already?}
    C -- yes --> RJ
    C -- no --> M2[Inconclusive: run as many more as a power estimate asks]
    M --> S
    M2 --> S
```

Why: single apps on the same setup range from 0 to 100% of checks, so three runs each decide
nothing. The forge's final stage loops on this rule until it can call it.

## The package

Skills are always judged inside the whole package, never alone: on 2026-11-25 the same streaming
skill scored 35% when the agent had to open it and 75% when every skill was preloaded. The forge's
`--base-arm` sets the package, and an arm with `@preload` puts every skill's text in the agent's
context from the start.

## Journey so far

| Step | What changed in the method | Evidence | Status |
|---|---|---|---|
| 1 | Adversary fake in the test gate | E1: does the new gate reject the old streaming exam? | running |
| 2 | One decision rule, adaptive final exam | self-check on 11-25-shaped numbers | done, not yet used on a run |
| 3 | Health check before every batch | | done |
| 4 | Package loading as a measured choice | E3: new-all-v3 with and without preload | waiting on a strict exam |
| 5 | Several practice tests per area, to stop overfitting | | not started |
| 6 | Forge runs end to end on a fresh area with no help | | not started |

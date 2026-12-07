#!/usr/bin/env python3
"""The one rule for "is setup B better than setup A", used by the forge and the package test.

Input: the fraction of checklist items each app passed (one number per student run), per setup.
Output: accept / reject / inconclusive, with the reason in words and, when inconclusive, how many
more runs per setup would likely settle it.

The rule, fixed before any data (2026-12-04):
  accept        B is at least MIN_GAIN points better and the one-sided p is below ALPHA, with at
                least MIN_RUNS runs each, and B has no fewer fully working apps than A.
  reject        B is not better (gain <= 0), or the gain is below MIN_GAIN with MAX_RUNS runs each,
                or (with a guard) B drops the other checklist items by more than MAX_DROP.
  inconclusive  anything else: run more (up to MAX_RUNS per setup) and decide again.
Single apps range from 0 to 100% on the same setup (2026-11-25), so 3 runs decide nothing.
"""
import math, random, statistics

MIN_RUNS, MAX_RUNS = 8, 24
MIN_GAIN = 0.10   # 10 points of checks passed
ALPHA = 0.05      # one-sided
MAX_DROP = 0.10   # guard: the items outside the area may not fall by more than 10 points


def read_depends(task):
    """judge/depends: lines like "8: 6 7" = item 8 only counts if items 6 and 7 passed (2026-12-05: an
    un-share check passed in apps where sharing never worked, because the list was empty anyway)."""
    deps = {}
    try:
        for line in open(f"{task}/judge/depends"):
            if ":" in line:
                k, v = line.split(":", 1)
                deps[int(k)] = [int(t) for t in v.replace(",", " ").split()]
    except (OSError, ValueError):
        pass
    return deps


def read_requires(task):
    """judge/requires: the jac_use keys (lab/jac_static.sh) the area's Jac feature shows up as, e.g.
    `by_llm`. An app that does not use the feature scores 0 on the area items, however it looks to a
    user (D19, 2026-12-07: without jac-byllm, working apps called the OpenAI SDK from Python)."""
    try:
        return open(f"{task}/judge/requires").read().split()
    except OSError:
        return []


def uses_feature(result, req):
    """True when the run's app uses every Jac feature in req (no req: always True)."""
    use = result.get("jac_use") or {}
    return all(use.get(k) for k in req)


def apply_depends(passed, deps):
    """passed: {item: bool}. An item passes only if every item it depends on passes (transitively)."""
    out = dict(passed)
    for _ in range(len(out)):
        for k, need in deps.items():
            if out.get(k) and not all(out.get(i) for i in need):
                out[k] = False
    return out


def perm_p(x, y, n=20000, one_sided=False):
    """Permutation p-value for mean(y) - mean(x). Two-sided unless one_sided (then: y > x)."""
    if not x or not y:
        return None
    obs = statistics.mean(y) - statistics.mean(x)
    pool, k, hit = list(x) + list(y), len(x), 0
    rng = random.Random(7)
    for _ in range(n):
        rng.shuffle(pool)
        d = statistics.mean(pool[k:]) - statistics.mean(pool[:k])
        if (d >= obs - 1e-12) if one_sided else (abs(d) >= abs(obs) - 1e-12):
            hit += 1
    return hit / n


def runs_needed(x, y):
    """Rough runs per setup for 80% power to see the observed gain (normal approximation)."""
    gain = statistics.mean(y) - statistics.mean(x)
    sd = statistics.pstdev(list(x) + list(y)) or 0.25
    g = max(gain, MIN_GAIN)
    return math.ceil(2 * ((1.28 + 0.84) * sd / g) ** 2)


def decide(x, y, full_x=None, full_y=None, names=("A", "B"), guard_x=None, guard_y=None):
    """x = base setup, y = candidate (per-run scores on the area's items, or the whole checklist).
    guard_x/guard_y: per-run scores on the other items, when x/y are area scores.
    Returns {verdict, gain, p, runs, reason, more}."""
    a, b = names
    if guard_x and guard_y and len(guard_x) >= MIN_RUNS and len(guard_y) >= MIN_RUNS:
        drop = statistics.mean(guard_x) - statistics.mean(guard_y)
        if drop > MAX_DROP:
            return {"gain": round(statistics.mean(y) - statistics.mean(x), 3), "p": None, "runs": min(len(x), len(y)), "more": 0,
                    "verdict": "reject", "reason": f"{b} breaks other things: the items outside the area fall by {round(drop * 100)} points"}
    n = min(len(x), len(y))
    gain = statistics.mean(y) - statistics.mean(x) if x and y else 0.0
    p = perm_p(x, y, one_sided=True)
    pts = f"{'+' if gain >= 0 else ''}{round(gain * 100)} points"
    out = {"gain": round(gain, 3), "p": None if p is None else round(p, 3), "runs": n, "more": 0}
    if n < MIN_RUNS:
        out.update(verdict="inconclusive", more=MIN_RUNS - n,
                   reason=f"only {n} runs each; the rule needs {MIN_RUNS}")
    elif gain <= 0:
        out.update(verdict="reject", reason=f"{b} is not better than {a} ({pts})")
    elif gain >= MIN_GAIN and p < ALPHA and (full_x is None or full_y >= full_x):
        out.update(verdict="accept", reason=f"{b} beats {a} by {pts}, p = {p:.3f}")
    elif gain >= MIN_GAIN and p < ALPHA:
        out.update(verdict="reject", reason=f"{b} scores {pts} but has fewer fully working apps ({full_y} vs {full_x})")
    elif n >= MAX_RUNS:
        out.update(verdict="reject", reason=f"after {n} runs each, {b} is {pts} (p = {p:.3f}): too small or too noisy to count")
    else:
        need = min(MAX_RUNS, max(runs_needed(x, y), n + 4))
        out.update(verdict="inconclusive", more=need - n,
                   reason=f"{b} is {pts} with p = {p:.3f} on {n} runs each; about {need} runs each would settle it")
    return out


if __name__ == "__main__":
    # Self-check on made-up numbers shaped like the 2026-11-25 package test (not the real runs).
    A = [.56, 1, .33, .78, .11, .89, .56, .44]; C = [.78, .89, .56, 1, .67, .78, .56, .78]; B = [.33, .11, .44, .56, .22, .33, .67, .11]
    for x, y, nm in [(A, C, ("A", "C")), (A, B, ("A", "B")), (A[:3], C[:3], ("A", "C")), (A * 3, C * 3, ("A", "C"))]:
        print(nm, decide(x, y, names=nm))

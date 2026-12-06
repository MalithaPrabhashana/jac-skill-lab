#!/usr/bin/env python3
"""Offline test of lab/sweep.py on real judged runs (E6's final), no student runs, no cost:

    python3 lab/test_sweep.py

1. Scoring uses area items after judge/depends (E6 v2: 6%, not the whole-checklist 70%).
2. Against a baseline 40 points higher the area is flagged as a drop, and sweep exits 1.
3. Against a baseline at the same score nothing is flagged, and sweep exits 0.
4. The default test list holds only tests a forge run accepted through its gate.
"""
import json, os, shutil, subprocess, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sweep  # noqa: E402

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEST = "areas/forge-sharing/heldout/forge-sharing-exam"
SRC = os.path.join(LAB, "experiments", "2026-12-05-forge-v3", "results", "final-best")
NOW, BASE = "_sweep_now", "_sweep_base"


def exp(name):
    return os.path.join(LAB, "experiments", name)


def run(baseline_mean):
    os.makedirs(exp(BASE), exist_ok=True)
    json.dump({"arm": "x", "results": [{"test": TEST, "scored_on": "area items", "runs": 16, "mean": baseline_mean, "scores": []}], "drops": []},
              open(os.path.join(exp(BASE), "sweep.json"), "w"))
    tests = os.path.join(exp(NOW), "tests.txt")
    open(tests, "w").write(TEST + "\n")
    p = subprocess.run([sys.executable, "lab/sweep.py", NOW, "--arm", "x", "--tests", tests, "--report-only", "--baseline", BASE],
                       cwd=LAB, capture_output=True, text=True)
    return p.returncode, json.load(open(os.path.join(exp(NOW), "sweep.json")))


def main():
    try:
        os.makedirs(os.path.join(exp(NOW), "results"), exist_ok=True)
        shutil.copytree(SRC, os.path.join(exp(NOW), "results", os.path.basename(TEST)), dirs_exist_ok=True)
        rc, out = run(0.46)
        r = out["results"][0]
        assert r["runs"] == 16 and r["scored_on"] == "area items" and abs(r["mean"] - 0.062) < 0.01, r
        print("1 area score after depends:", r["mean"], "over", r["runs"], "runs")
        assert rc == 1 and out["drops"] == [TEST], (rc, out["drops"])
        print("2 baseline 46% -> drop flagged, exit", rc)
        rc, out = run(0.07)
        assert rc == 0 and out["drops"] == [], (rc, out["drops"])
        print("3 baseline 7% -> no drop, exit", rc)
        d = sweep.default_tests()
        assert "areas/forge-byllm/tuning/forge-byllm-practice" in d, d
        assert "areas/forge-js-interop/tuning/forge-js-interop-practice-2" not in d, "a test that failed its gate must not be swept"
        print("4 default tests: only gate-accepted ones,", len(d))
        print("ALL PASS")
    finally:
        for n in (NOW, BASE):
            shutil.rmtree(exp(n), ignore_errors=True)


if __name__ == "__main__":
    main()

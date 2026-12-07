#!/usr/bin/env python3
"""Offline test of the forge's control flow: agents, judge and student batches are replaced by stand-ins,
so every stage runs in seconds and costs nothing. Run after any change to lab/forge.py or lab/decide.py:

    python3 lab/test_forge.py

Scenario 1: the new skill lifts the area items and keeps the rest -> accept.
Scenario 2: the new skill lifts the area items but breaks the others -> reject ("breaks other things").
Scenario 3: the adversary's fake passes the area items -> the gate rejects the test twice, area skipped.
Scenario 4: the mechanical gate passes but the reviewer finds the test unusable -> rejected twice.
Scenario 5: the writer stops before writing its known-bad apps -> one nudge, then the test passes.
Scenario 6: a fake gets through but the reviewer says no user could notice it -> blind spot, test passes.
Scenario 7: a subtle fake fails only one area item -> caught, test passes (D8).
Scenario 8: students never open the new skill -> final verdict "not opened", no extra runs.
Scenario 9: the new skill passes items 2 and 3 only vacuously (item 1, which they depend on, fails) -> reject (D9).
Scenario 10: the reviewer's only note is a missing dependency -> it supplies it, the test passes, judge/depends is written.
Scenario 11: the budget runs out after the final's first round -> inconclusive with the reason, report written (D16).
Scenario 12: the package already has jac-selftest -> the forge edits a copy of it and replaces it, no second skill (D17).
Scenario 13: --improve with a skill the package lacks -> every setup starts from package + that skill; output is a patch (D17).
Scenario 14: --reuse-tests after scenario 1 -> both practice tests are reused, only the exam is written (D18).
Scenario 15: the new skill's apps pass the area items without the area's Jac feature (judge/requires) -> not accepted (D19).
Every scenario: the exam and extra practice writers get the first practice test's area items as capabilities (D15).
"""
import argparse, glob, json, os, re, shutil, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import forge  # noqa: E402
from forge import FAKE, LAB, Forge, Stop, is_fake  # noqa: E402

EXP, AREA = "_selftest", "selftest"
EXP2 = "_selftest2"     # a second run that reuses the first one's tests (scenario 14)
ITEMS = 6          # checklist items
AREA_IDS = [1, 2, 3]


ORIG = f"areas/forge-{AREA}/skills/orig/jac-{AREA}"   # an existing skill for scenarios 12 and 13
PKG = f"forge-{EXP}-pkg"                             # a package arm that holds it (scenario 12)


def cleanup():
    forge.BASE_ARM = "new-all-v3"
    for e in (EXP2,):
        shutil.rmtree(os.path.join(LAB, "experiments", e), ignore_errors=True)
        shutil.rmtree(os.path.join(LAB, "areas", f"forge-{AREA}-{e}"), ignore_errors=True)
        shutil.rmtree(os.path.join(os.path.expanduser("~"), ".jac-skill-lab-sealed", e), ignore_errors=True)
        for f in glob.glob(os.path.join(LAB, "arms", f"forge-{e}-*.arm")):
            os.remove(f)
    shutil.rmtree(os.path.join(LAB, "experiments", EXP), ignore_errors=True)
    shutil.rmtree(os.path.join(LAB, "areas", f"forge-{AREA}"), ignore_errors=True)
    shutil.rmtree(os.path.join(LAB, "areas", f"forge-{AREA}-{EXP}"), ignore_errors=True)  # ORIG made forge-<area> exist first
    shutil.rmtree(os.path.join(os.path.expanduser("~"), ".jac-skill-lab-sealed", EXP), ignore_errors=True)
    for f in glob.glob(os.path.join(LAB, "arms", f"forge-{EXP}-*.arm")):
        os.remove(f)


class Fake(Forge):
    """The forge with its paid parts replaced. mode: 'good', 'breaks', 'weak-test'."""

    def __init__(self, a, mode):
        super().__init__(a)
        self.mode, self.runs, self.written = mode, {}, []

    def healthy(self):
        pass

    def agent(self, role, area, prompt, timeout=0):
        if role == "discover":
            json.dump({"areas": [{"id": AREA, "name": "Self test"}], "probe": [AREA]},
                      open(os.path.join(self.dir, "areas.json"), "w"))
        elif role == "tests":
            folder = re.search(r"Folder to write: (\S+)", prompt).group(1)
            self.written.append(os.path.basename(folder.rstrip("/")))
            if "final exam" in prompt or "Other practice tests" in prompt:  # D15
                assert "Capabilities to test" in prompt and "- item 1\n" in prompt and "- item 4" not in prompt, \
                    "the exam and extra practice writers must get the first practice test's area items"
            else:
                assert "Capabilities to test" not in prompt, "the first practice test defines the capabilities"
            os.makedirs(os.path.join(folder, "reference"), exist_ok=True)
            os.makedirs(os.path.join(folder, "judge"), exist_ok=True)
            open(os.path.join(folder, "prompt.md"), "w").write("make an app\n")
            open(os.path.join(folder, "judge", "checklist.md"), "w").write(
                "".join(f"{i}. item {i}\n" for i in range(1, ITEMS + 1)))
            open(os.path.join(folder, "judge", "area_items"), "w").write(" ".join(map(str, AREA_IDS)))
            if self.mode == "vacuous":
                open(os.path.join(folder, "judge", "depends"), "w").write("2: 1\n3: 1\n")
            if self.mode == "workaround":
                open(os.path.join(folder, "judge", "requires"), "w").write("by_llm\n")
            os.makedirs(os.path.join(folder, "reference"), exist_ok=True)
            open(os.path.join(folder, "reference", "main.jac"), "w").write("")
            if self.mode == "lazy-writer" and "not finished" not in prompt:
                return "I'll report back once the judge finishes."
            for name, expect in (("bad-a", 4), ("bad-b", 5)):
                d = os.path.join(folder, "judge", "known-bad", name)
                os.makedirs(d, exist_ok=True)
                open(os.path.join(d, "EXPECT"), "w").write(str(expect))
        elif role == "adversary":
            folder = re.search(r"Test folder: (\S+)", prompt).group(1)
            assert not os.path.exists(os.path.join(folder, "judge", "checklist.md")), "adversary could see the checklist"
            d = re.search(r"Write your fake to: (\S+)", prompt).group(1)
            assert os.path.isabs(d) and d.startswith(folder), f"fake path must be absolute, inside the test folder: {d}"
            os.makedirs(d, exist_ok=True)
            open(os.path.join(d, "FAKE.md"), "w").write("faked it\n")
        elif role == "reviewer":
            assert "gate's result lines" in prompt, "the reviewer must see the gate's results (D12)"
            first = re.search(r"Test folder: (\S+)", prompt).group(1).rstrip("/").endswith("-practice")
            assert ("Capabilities to test" in prompt) != first, "the reviewer checks capabilities on every test but the first (D15)"
            names = json.loads(m.group(1)) if (m := re.search(r"Uncaught fakes .*?: (\[.*\])", prompt)) else []
            return json.dumps({"verdict": "not usable" if self.mode == "bad-review" else "usable",
                               "problems": ["reference fakes the feature"] if self.mode == "bad-review" else [],
                               "fakes": [{"name": n, "visible": False, "why": "only by typing a URL"} for n in names]
                               if self.mode == "blind-spot" else [],
                               **({"depends": {"3": [2]}} if self.mode == "review-depends" else {})})
        elif role == "tuner":
            path = re.search(r"Write it to (\S+)/SKILL.md", prompt).group(1)
            if self.mode in ("clash", "improve") and "v1/" in path:  # D17: v1 is an edit of a copy of the existing skill
                assert "change to an existing skill" in prompt and ORIG in prompt, "the tuner must be told it edits a skill"
                assert open(os.path.join(LAB, path, "SKILL.md")).read() == open(os.path.join(LAB, ORIG, "SKILL.md")).read(), \
                    "v1 must start as a copy of the existing skill"
            os.makedirs(os.path.join(LAB, path), exist_ok=True)
            open(os.path.join(LAB, path, "SKILL.md"), "w").write("---\nname: jac-selftest\n---\nrule\n")
        return "{}"

    def judge(self, app, checklist, label):
        app = app.rstrip("/")
        if is_fake(os.path.basename(app)):
            fail = ([] if self.mode in ("weak-test", "blind-spot") else
                    AREA_IDS[:1] if self.mode == "subtle-fake" else AREA_IDS[:2])
        elif "known-bad" in app:
            fail = [int(open(os.path.join(app, "EXPECT")).read())]
        else:
            fail = []
        items = [{"id": i, "verdict": "fail" if i in fail else "pass"} for i in range(1, ITEMS + 1)]
        return {"served": True, "passed": ITEMS - len(fail), "total": ITEMS, "items": items, "cost_usd": 0}

    def spent(self):
        # budget-final: the budget is all but gone once the final's first round is done (D16)
        if self.mode == "budget-final" and len(self.runs.get("final-best", [])) >= 8:
            return self.a.budget - 0.01
        return super().spent()

    def batch(self, name, task_rel, arm, n, start=1, per_run=None):
        if self.mode == "budget-final" and name.startswith("final"):
            self.guard((per_run or forge.COST["run"]) * n, f"batch {name}")
        new = arm.startswith((f"forge-{EXP}-{AREA}-", f"forge-{EXP2}-{AREA}-"))  # a tuned version; the package arm may be forge-made too
        out = self.runs.setdefault(name, [])
        for i in range(start, start + n):
            area_pass = 3 if new else i % 2          # new skill: every area item; base: 0 or 1
            if self.mode == "budget-final" and name.startswith("final"):
                area_pass = i % 2 + (1 if new and i % 4 == 1 else 0)   # +8 points, p 0.37: inconclusive at 8
            other_pass = 0 if (new and self.mode == "breaks") else 3
            fail = AREA_IDS[area_pass:] + [4, 5, 6][other_pass:]
            if new and self.mode == "vacuous":
                fail = [1]                           # 2 and 3 "pass" only because nothing was there to check
            items = [{"id": k, "verdict": "fail" if k in fail else "pass"} for k in range(1, ITEMS + 1)]
            out.append({"cost_usd": 0, "skills_loaded": ["jac-selftest"] if new and self.mode != "unopened" else [],
                        "jac_use": {"by_llm": 0 if (new and self.mode == "workaround") else 1},
                        "judge": {"passed": ITEMS - len(fail), "total": ITEMS, "items": items}})
        return list(out)


def run(mode, keep=False):
    if not keep:
        cleanup()
    a = argparse.Namespace(experiment=EXP2 if mode == "reuse" else EXP, reuse_tests=mode == "reuse", budget=1000, probe=1, runs=3, rounds=2, practice_tests=2,
                           student="haiku", agent_model="sonnet", par=1, skip_areas="",
                           improve=ORIG if mode == "improve" else None)
    if mode in ("clash", "improve"):
        os.makedirs(os.path.join(LAB, ORIG), exist_ok=True)
        open(os.path.join(LAB, ORIG, "SKILL.md"), "w").write("---\nname: jac-selftest\n---\nold rule\n")
    if mode == "clash":
        pkg = [l for l in open(os.path.join(LAB, "arms", "new-all-v3.arm")) if not l.startswith("#")]
        open(os.path.join(LAB, "arms", PKG + ".arm"), "w").write("".join(pkg) + ORIG + "\n")
        forge.BASE_ARM = PKG
    forge.improve_base(a)
    fg = Fake(a, mode)
    stages = [("discover", fg.s_discover), ("tests", fg.s_tests), ("probe", fg.s_probe), ("pick", fg.s_pick),
              ("more_practice", fg.s_more_practice), ("exam", fg.s_exam), ("tune", fg.s_tune),
              ("final", fg.s_final), ("report", fg.s_report)]
    try:
        for name, fn in stages:
            fg.stage(name, fn)
    except Stop as e:
        return fg, str(e)
    return fg, None


def main():
    os.chdir(LAB)
    try:
        fg, stop = run("good")
        d = fg.state["data"]
        assert stop is None, stop
        assert len(d["practice_all"][AREA]) == 2, d["practice_all"]
        assert d["versions"]["v1"]["score"]["runs"] == 6, "tuning must run on both practice tests"
        dec = d["final"]["decision"]
        assert dec["verdict"] == "accept" and d["final"]["base"]["runs"] >= 8, dec
        assert os.path.exists(os.path.join(fg.dir, "REPORT.md"))
        gates = sorted(os.path.basename(g) for g in glob.glob(os.path.join(fg.dir, "gates", "*-1.json")))
        assert gates == [f"{AREA}-exam-1.json", f"{AREA}-practice-1.json", f"{AREA}-practice2-1.json"], gates
        print("1 good skill:", dec["verdict"], "-", dec["reason"])

        fg, stop = run("breaks")
        dec = fg.state["data"]["final"]["decision"]
        assert dec["verdict"] == "reject" and "breaks other things" in dec["reason"], dec
        print("2 breaks others:", dec["verdict"], "-", dec["reason"])

        fg, stop = run("weak-test")
        assert stop == "no area got a working test", stop
        gate = json.load(open(os.path.join(fg.dir, "gates", f"{AREA}-practice-2.json")))
        assert not gate["ok"] and any("NOT caught" in l for l in gate["lines"]), gate
        assert [l.split(":")[0] for l in gate["lines"] if is_fake(l.split(":")[0])] == [FAKE, FAKE + "-2"], gate["lines"]
        print("3 weak test: rejected twice -", [l for l in gate["lines"] if FAKE in l][0])
        fg, stop = run("bad-review")
        assert stop == "no area got a working test", stop
        reviews = glob.glob(os.path.join(fg.dir, "gates", "*-review.json"))
        assert len(reviews) == 2 and all(json.load(open(r))["verdict"] == "not usable" for r in reviews), reviews
        assert os.path.exists(os.path.join(fg.dir, "gates", f"{AREA}-practice-1.json"))
        print("4 bad review: rejected -", len(reviews), "reviews, all 'not usable'")
        fg, stop = run("lazy-writer")
        assert stop is None, stop
        nudges = [l for l in open(os.path.join(fg.dir, "events.jsonl")) if '"incomplete"' in l]
        assert nudges and "known-bad" in nudges[0], nudges
        print("5 lazy writer:", len(nudges), "nudges, run finished")
        fg, stop = run("blind-spot")
        assert stop is None, stop
        exam = fg.state["data"]["exam_sealed"]
        assert os.path.exists(os.path.join(exam, "judge", "BLIND_SPOTS.md")), "blind spot not recorded"
        assert [os.path.basename(f) for f in forge.fakes(exam)] == [FAKE], forge.fakes(exam)
        print("6 blind spot: test passed, BLIND_SPOTS.md written")
        fg, stop = run("subtle-fake")
        assert stop is None, stop
        print("7 subtle fake: caught on one area item, run finished")
        fg, stop = run("unopened")
        f = fg.state["data"]["final"]
        assert f["decision"]["verdict"] == "not opened" and f["best"]["runs"] == 8, f["decision"]
        print("8 unopened:", f["decision"]["verdict"], "after", f["best"]["runs"], "runs")
        fg, stop = run("vacuous")
        dec = fg.state["data"]["final"]["decision"]
        assert dec["verdict"] == "reject", dec
        print("9 vacuous passes:", dec["verdict"], "-", dec["reason"])
        fg, stop = run("review-depends")
        assert stop is None, stop
        exam = fg.state["data"]["exam_sealed"]
        assert forge.read_depends(exam) == {3: [2]}, forge.read_depends(exam)
        print("10 reviewer-supplied depends: test passed, judge/depends =", forge.read_depends(exam))
        fg, stop = run("budget-final")
        f = fg.state["data"].get("final") or {}
        assert stop is None, f"the forge must end with a verdict, not stop: {stop}"
        assert f["decision"]["verdict"] == "inconclusive" and f["decision"].get("budget_stop"), f.get("decision")
        assert f["best"]["runs"] == 8 and os.path.exists(os.path.join(fg.dir, "REPORT.md")), f["best"]["runs"]
        print("11 budget runs out in the final:", f["decision"]["reason"])
        for mode, n in (("clash", 12), ("improve", 13)):
            fg, stop = run(mode)
            d = fg.state["data"]
            assert stop is None, stop
            arm = open(os.path.join(LAB, "arms", d["versions"]["v1"]["arm"] + ".arm")).read().split("\n")[1:]
            assert ORIG not in arm and d["versions"]["v1"]["skill"] in arm, "the new version must replace the old skill, not sit beside it"
            base = open(os.path.join(LAB, "arms", forge.BASE_ARM + ".arm")).read().split("\n")[1:]
            assert ORIG in base, "the baseline must hold the skill being improved"
            if mode == "improve":
                assert forge.BASE_ARM == f"forge-{EXP}-base", forge.BASE_ARM
            dec = json.load(open(glob.glob(os.path.join(fg.dir, "decisions", "*-skill.json"))[0]))
            diff = open(os.path.join(LAB, dec["data"]["diff"])).read()
            assert dec["title"].startswith("Change jac-selftest") and "-old rule" in diff and "+rule" in diff, (dec["title"], diff)
            print(n, mode + ":", dec["title"])
        fg, stop = run("workaround")
        f = fg.state["data"]["final"]
        assert f["decision"]["verdict"] != "accept" and f["best"]["feature_used"] == 0 and f["best"]["area_mean"] == 0, f
        print("15 workaround:", f["decision"]["verdict"], "- new skill's apps used the feature in", f["best"]["feature_used"], "of", f["best"]["runs"])
        fg1, _ = run("good")
        fg, stop = run("reuse", keep=True)
        d = fg.state["data"]
        assert stop is None, stop
        assert d["practice_all"][AREA] == fg1.state["data"]["practice_all"][AREA], (d["practice_all"], fg1.state["data"]["practice_all"])
        assert fg.written == [f"forge-{AREA}-exam"], f"only the exam may be written: {fg.written}"
        assert d["final"]["decision"]["verdict"] == "accept", d["final"]["decision"]
        print("14 reuse tests: practice reused", d["practice_all"][AREA], "- written:", fg.written)
        print("ALL PASS")
    finally:
        cleanup()


if __name__ == "__main__":
    main()

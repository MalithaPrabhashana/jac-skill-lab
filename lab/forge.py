#!/usr/bin/env python3
"""Skill Forge: the tuning loop end to end, with no human in it until the final decision.

  discover areas -> write a user-style test per area (gated by the judge, incl. an adversary's fake) -> probe with students
  -> pick the biggest gap -> more practice tests for it -> write a final exam (sealed) -> tune a skill (rounds) -> final exam
  -> scorecard, report and an open decision for a person.

Usage: python3 lab/forge.py <experiment> [--budget 150] [--probe 5] [--runs 3] [--rounds 2]
                            [--student haiku] [--agent-model sonnet] [--par 2]
Resumable: finished stages are kept in experiments/<exp>/forge/state.json; run the same command again.
Control: touch experiments/<exp>/forge/PAUSE (waits) or STOP (ends after the current step).
Everything the dashboard shows is in experiments/<exp>/forge/events.jsonl, one JSON object a line.
Budget counts students, judges, gates and the forge's own agents.
"""
import argparse, concurrent.futures as cf, glob, json, os, re, shutil, signal, subprocess, sys, threading, time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from decide import MAX_RUNS, MIN_RUNS, apply_depends, decide, read_depends, read_requires, uses_feature  # noqa: E402

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JAC_VERSION = os.environ.get("JAC_VERSION", "0.39.2")
TMP = os.path.realpath("/tmp/jac-skill-lab")
BASE_ARM = os.environ.get("FORGE_BASE_ARM", "new-all-v3")  # --base-arm sets it
FAKE = "fake-feature"  # the adversary's apps: fake-feature, fake-feature-2, ... (playbook/forge/ADVERSARY.md)


def is_fake(name):
    return name == FAKE or name.startswith(FAKE + "-")


def fakes(task):
    """The adversary's fake apps in a test folder, oldest first."""
    ds = [d.rstrip("/") for d in glob.glob(os.path.join(task, "judge", "known-bad", FAKE + "*", ""))]
    return sorted((d for d in ds if is_fake(os.path.basename(d))), key=lambda d: (len(d), d))
# Every forge agent runs once, headless: a reply ends it. On 2026-12-04 writers started the judge in
# the background, replied "I'll report back", and so never wrote their known-bad apps (7 transcripts).
ONE_SHOT = ("\n\nThis is a one-shot, non-interactive run: nobody will answer you and you cannot continue later. "
            "Never run a command in the background; wait for every command to finish. When you reply, you are finished, "
            "so reply only after everything you were asked to write exists.")
# Rough costs for the budget check before each step (from the 2026-11-22 runs).
COST = {"test": 9.0, "run": 2.0, "agent": 3.0}

lock = threading.Lock()


class Stop(Exception):
    pass


class Forge:
    def __init__(self, a):
        self.a = a
        self.exp = a.experiment
        self.dir = os.path.join(LAB, "experiments", self.exp, "forge")
        for d in ("agents", "gates", "decisions"):
            os.makedirs(os.path.join(self.dir, d), exist_ok=True)
        self.state_path = os.path.join(self.dir, "state.json")
        self.state = json.load(open(self.state_path)) if os.path.exists(self.state_path) else {"done": [], "data": {}}
        # Outside the lab (the tuner works there) and outside /tmp (macOS empties it on restart).
        self.sealed = os.path.join(os.path.expanduser("~"), ".jac-skill-lab-sealed", self.exp)
        self.env = dict(os.environ, SANDBOX_NET="jsl-llm")
        # A kill must still run `finally` blocks (the adversary hides the checklist while it works).
        self.stopping = False

        def on_term(*_):
            # sys.exit here waited for in-flight runs inside the thread pool (2026-12-05: a kill
            # seemed ignored). Put any hidden checklist back and leave now; a run already started
            # finishes on its own and a resume skips it.
            self.stopping = True
            self.restore_hidden()
            os._exit(143)
        signal.signal(signal.SIGTERM, on_term)
        self.restore_hidden()

    # ---------- bookkeeping ----------
    def emit(self, kind, **kw):
        rec = {"t": time.strftime("%Y-%m-%dT%H:%M:%S"), "kind": kind, **kw}
        with lock:
            with open(os.path.join(self.dir, "events.jsonl"), "a") as f:
                f.write(json.dumps(rec) + "\n")
        print(f"[{rec['t'][11:]}] {kind} " + " ".join(f"{k}={v}" for k, v in kw.items() if k not in ("detail",)), flush=True)

    def save(self):
        with lock:
            json.dump(self.state, open(self.state_path, "w"), indent=1)

    def spent(self):
        total = 0.0
        for f in glob.glob(os.path.join(LAB, "experiments", self.exp, "results", "*", "*", "result.json")):
            r = json.load(open(f))
            total += r.get("cost_usd") or 0
            total += ((r.get("judge") or {}).get("cost_usd")) or 0
        for f in glob.glob(os.path.join(self.dir, "gates", "*.json")):
            total += json.load(open(f)).get("cost_usd", 0)
        p = os.path.join(self.dir, "agents.jsonl")
        if os.path.exists(p):
            total += sum(json.loads(l).get("cost_usd") or 0 for l in open(p) if l.strip())
        return round(total, 2)

    def guard(self, need, what):
        while os.path.exists(os.path.join(self.dir, "PAUSE")):
            time.sleep(30)
        if os.path.exists(os.path.join(self.dir, "STOP")):
            raise Stop("stopped by STOP file")
        s = self.spent()
        self.emit("budget", spent=s, limit=self.a.budget)
        if s + need > self.a.budget:
            self.decide("budget", f"Budget reached before: {what}", {"spent": s, "needed": need, "limit": self.a.budget})
            raise Stop(f"budget: spent {s}, {what} needs about {need}, limit {self.a.budget}")

    def decide(self, kind, title, data, status="open"):
        did = f"{len(os.listdir(os.path.join(self.dir, 'decisions'))) + 1:02d}-{kind}"
        rec = {"id": did, "kind": kind, "title": title, "status": status, "data": data,
               "t": time.strftime("%Y-%m-%dT%H:%M:%S")}
        json.dump(rec, open(os.path.join(self.dir, "decisions", did + ".json"), "w"), indent=1)
        self.emit("decision", id=did, title=title, status=status)

    def stage(self, name, fn):
        if name in self.state["done"]:
            return
        self.emit("stage", name=name, status="running")
        fn()
        self.state["done"].append(name)
        self.save()
        self.emit("stage", name=name, status="done")

    # ---------- workers ----------
    def agent(self, role, area, prompt, timeout=5400):
        self.guard(COST["agent"], f"{role} agent")
        n = len(glob.glob(os.path.join(self.dir, "agents", f"{role}-{area}-*.jsonl"))) + 1
        aid = f"{role}-{area}-{n}"
        out = os.path.join(self.dir, "agents", aid + ".jsonl")
        self.emit("agent", id=aid, role=role, area=area, status="running")
        cmd = ["claude", "-p", prompt + ONE_SHOT, "--model", self.a.agent_model, "--output-format", "stream-json",
               "--verbose", "--no-session-persistence", "--setting-sources", "project",
               "--allowedTools", "Bash", "Read", "Write", "Edit", "Glob", "Grep",
               "--disallowedTools", "WebFetch", "WebSearch", "Agent"]
        try:
            with open(out, "w") as f:
                subprocess.run(cmd, cwd=LAB, env=self.env, stdout=f, stderr=subprocess.DEVNULL, timeout=timeout)
        except subprocess.TimeoutExpired:
            pass
        final = {}
        for line in open(out):
            if '"type":"result"' in line:
                final = json.loads(line)
        cost = final.get("total_cost_usd") or 0
        with lock:
            with open(os.path.join(self.dir, "agents.jsonl"), "a") as f:
                f.write(json.dumps({"id": aid, "role": role, "area": area, "cost_usd": cost,
                                    "turns": final.get("num_turns")}) + "\n")
        ok = bool(final) and not final.get("is_error")
        self.emit("agent", id=aid, role=role, area=area, status="done" if ok else "failed",
                  cost=round(cost, 2), turns=final.get("num_turns"))
        return (final.get("result") or "").strip()

    def judge(self, app, checklist, label):
        out = os.path.join(TMP, "forge-judge", self.exp, label)
        os.makedirs(out, exist_ok=True)
        self.emit("run", id=label, role="judge", status="running")
        p = subprocess.run(["bash", "lab/judge.sh", app, checklist, out], cwd=LAB, env=self.env,
                           capture_output=True, text=True)
        try:
            j = json.loads(p.stdout.strip().splitlines()[-1])
        except (ValueError, IndexError):
            j = {"served": False, "passed": 0, "total": 0, "items": []}
        self.emit("run", id=label, role="judge", status="done", served=j.get("served"),
                  score=f"{j.get('passed', 0)}/{j.get('total', 0)}")
        return j

    def gate(self, task, label):
        """The test is trusted only if the judge passes the reference and catches every broken app."""
        checklist = os.path.join(task, "judge", "checklist.md")
        res = {"reference": self.judge(os.path.join(task, "reference"), checklist, f"{label}-ref")}
        ref = res["reference"]
        ok = ref.get("served") and ref.get("total", 0) > 0 and ref.get("passed") == ref.get("total")
        lines = [f"reference: {ref.get('passed')}/{ref.get('total')}"]
        for bad in sorted(glob.glob(os.path.join(task, "judge", "known-bad", "*", ""))):
            name = os.path.basename(bad.rstrip("/"))
            if is_fake(name):
                continue
            try:
                expect = int(open(os.path.join(bad, "EXPECT")).read().strip())
            except (OSError, ValueError):
                expect = None
            j = self.judge(bad, checklist, f"{label}-bad-{name}")
            res[name] = j
            fails = [it.get("id") for it in j.get("items", []) if it.get("verdict") != "pass"]
            caught = bool(j.get("served")) and expect in fails
            ok = ok and caught
            lines.append(f"{name}: fails {fails}, expected {expect}, {'caught' if caught else 'NOT caught'}")
        if len(res) < 3:
            ok = False
            lines.append("fewer than 2 known-bad apps")
        # The adversary's fake has the feature replaced by the cheapest look-alike. A test it passes
        # cannot tell whether a student built the feature at all (2026-11-25: 0 of 8 caught).
        # The area's items: the ones only the real feature passes. A skill is judged on these
        # (2026-12-04: one streaming item in nine let the other eight decide a streaming skill).
        area = self.area_items(task)
        if len(area) < 3:
            ok = False
            lines.append(f"judge/area_items lists {len(area)} items; at least 3 are needed")
        # Every fake so far must be caught, including the one the writer was shown before a retry
        # (2026-12-04: a fresh fake on the retry meant the writer could never converge).
        other_ok, uncaught = ok, []
        for fk in fakes(task):
            name = os.path.basename(fk)
            j = self.judge(fk, checklist, f"{label}-{name}")
            res[name] = j
            fails = [it.get("id") for it in j.get("items", []) if it.get("verdict") != "pass"]
            hit = [i for i in area if i in fails]
            # One area item is enough: a clever fake copies most of the feature and breaks one part, and
            # the honest result is that it fails the item about that part (2026-12-04, D8). The decision
            # is on the area score, so 1 of 3 area items failed is still a 33-point gap.
            caught = bool(j.get("served")) and len(hit) >= 1
            if not caught and j.get("served"):
                uncaught.append(name)
            ok = ok and caught
            lines.append(f"{name}: fails {fails}, area items {area}, " + ("caught" if caught else
                         "did not serve" if not j.get("served") else
                         f"NOT caught: an app without the feature passes all {len(area)} area items"))
        if not fakes(task):
            ok = other_ok = False
            lines.append("no fake-feature app (the adversary wrote none)")
        # When only fakes got through, the reviewer decides whether a user could ever notice them.
        self.last_gate = {"only_fakes": bool(other_ok and uncaught and len(uncaught) == len([l for l in lines if "NOT caught: an app" in l])),
                          "uncaught": uncaught, "lines": lines}
        cost = sum((v.get("cost_usd") or 0) for v in res.values())
        json.dump({"ok": ok, "lines": lines, "cost_usd": cost},
                  open(os.path.join(self.dir, "gates", label + ".json"), "w"), indent=1)
        self.emit("gate", id=label, ok=ok, detail=lines)
        return ok, "\n".join(lines)

    def restore_hidden(self):
        """Put back any checklist an interrupted adversary step left hidden (path recorded in .where)."""
        for w in glob.glob(os.path.join(self.sealed, "_hidden", "*.where")):
            hidden = w[: -len(".where")]
            dest = open(w).read().strip()
            if os.path.exists(hidden) and not os.path.exists(dest):
                shutil.move(hidden, dest)
            os.remove(w)

    def adversary(self, area, folder):
        """A separate agent fakes the area's feature in a copy of the reference, without the checklist.
        The checklist is moved out of the folder while it works, so it cannot read it."""
        info = self.state["data"]["areas"][area]
        cl = os.path.join(folder, "judge", "checklist.md")
        hidden = os.path.join(self.sealed, "_hidden", os.path.basename(folder.rstrip("/")) + "-checklist.md")
        os.makedirs(os.path.dirname(hidden), exist_ok=True)
        open(hidden + ".where", "w").write(cl)
        n = len(fakes(folder))
        name = FAKE if n == 0 else f"{FAKE}-{n + 1}"
        shutil.rmtree(os.path.join(folder, "judge", "known-bad", name), ignore_errors=True)
        shutil.move(cl, hidden)
        try:
            return self.agent("adversary", area, "Read playbook/forge/ADVERSARY.md and follow it.\n\n"
                              f"Area: {json.dumps(info)}\nTest folder: {folder}\nWrite your fake to: {os.path.join(folder, 'judge', 'known-bad', name)}/\n"
                              + (f"Earlier fakes exist in {os.path.join(folder, 'judge', 'known-bad', FAKE)}*/; fake the feature in a different way.\n" if n else "")
                              + f"JAC_VERSION={JAC_VERSION}.")
        finally:
            shutil.move(hidden, cl)
            os.remove(hidden + ".where")

    def review(self, area, folder, label, uncaught=(), gate_lines=()):
        """A fresh agent reviews a test the mechanical gate passed (2026-12-04: a reference that faked
        streaming passed the gate). With uncaught fakes, it also says whether a user could notice each;
        if none could, they are recorded as the test's blind spots and the test passes. Returns (ok, notes)."""
        first = self.state["data"].get("practice", {}).get(area)
        caps = [] if not first or os.path.join(LAB, first) == folder.rstrip("/") else self.capabilities(area)
        reply = self.agent("reviewer", area, "Read playbook/forge/REVIEWER.md and follow it.\n\n"
                           f"Area: {json.dumps(self.state['data']['areas'][area])}\nTest folder: {folder}"
                           + ("\nCapabilities to test (question 4c):\n" + "".join(f"- {c}\n" for c in caps) if caps else "")
                           + (f"\nUncaught fakes (answer question 5 for each): {json.dumps(list(uncaught))}" if uncaught else "")
                           + ("\nThe gate's result lines (2026-12-06: give the reviewer what the judge saw):\n" + "\n".join(gate_lines) if gate_lines else ""))
        try:
            r = json.loads(reply[reply.index("{"): reply.rindex("}") + 1])
        except ValueError:
            r = {"verdict": "unreadable", "problems": [reply[-400:]]}
        ok = r.get("verdict") == "usable"
        add = {}
        for k, v in (r.get("depends") or {}).items():  # reviewer-supplied item dependencies (2026-12-06)
            try:
                add[int(k)] = sorted({int(x) for x in (v if isinstance(v, list) else [v])})
            except (TypeError, ValueError):
                pass
        if add:
            have = read_depends(folder)
            for k, v in add.items():
                have[k] = sorted(set(have.get(k, [])) | set(v))
            with open(os.path.join(folder, "judge", "depends"), "w") as f:
                f.write("".join(f"{k}: {' '.join(map(str, v))}\n" for k, v in sorted(have.items())))
        if uncaught:
            seen = {f.get("name"): f for f in (r.get("fakes") or [])}
            visible = [n for n in uncaught if (seen.get(n) or {"visible": True}).get("visible", True)]
            ok = ok and not visible
            if ok:
                with open(os.path.join(folder, "judge", "BLIND_SPOTS.md"), "w") as f:
                    f.write("# What this test cannot catch\n\nFakes the judge passed that a user using links and buttons "
                            "could not notice (forge reviewer):\n\n" + "".join(f"- {n}: {seen[n].get('why', '')}\n" for n in uncaught))
            r["visible_uncaught"] = visible
        notes = "Reviewer: " + str(r.get("verdict")) + "\n" + "\n".join("- " + p for p in (r.get("problems") or []) + (r.get("changes") or []))
        json.dump(r, open(os.path.join(self.dir, "gates", f"{label}-review.json"), "w"), indent=1)
        self.emit("review", folder=os.path.basename(folder.rstrip("/")), verdict=r.get("verdict"), detail=notes)
        return ok, notes

    def checked(self, area, folder, label):
        """Mechanical gate, then the reviewer: always when the gate passed, and also when the only
        failures were fakes, so it can tell a lazy checklist from a browser blind spot."""
        ok, summary = self.gate(folder, label)
        lg = getattr(self, "last_gate", {})
        if ok or lg.get("only_fakes"):
            ok, notes = self.review(area, folder, label, uncaught=() if ok else lg["uncaught"], gate_lines=lg.get("lines", []))
            summary += "\n" + notes
        return ok, summary

    @staticmethod
    def missing(folder):
        """What a finished test folder lacks (checked before any judging money is spent)."""
        need = []
        for f in ("prompt.md", "judge/checklist.md", "judge/area_items", "reference/main.jac"):
            if not os.path.exists(os.path.join(folder, f)):
                need.append(f)
        bad = [d for d in glob.glob(os.path.join(folder, "judge", "known-bad", "*", "")) if not is_fake(os.path.basename(d.rstrip("/")))]
        if len(bad) < 2:
            need.append(f"two judge/known-bad/<defect>/ apps (found {len(bad)})")
        need += [f"{os.path.relpath(d, folder)}EXPECT" for d in bad if not os.path.exists(os.path.join(d, "EXPECT"))]
        return need

    def finish(self, area, folder, base):
        """One nudge for an unfinished test folder; free compared with a gate attempt."""
        need = self.missing(folder)
        if need:
            self.emit("incomplete", folder=os.path.basename(folder.rstrip("/")), missing=need)
            self.agent("tests", area, base + "\n\nThe folder is not finished. Still missing:\n- " + "\n- ".join(need)
                       + "\nWrite what is missing; keep everything else.")

    def write_test(self, area, kind, folder, avoid=()):
        """kind: practice or exam. Two attempts; returns True when the test passed its gate.
        avoid: existing tests of the area to build a different app from."""
        info = self.state["data"]["areas"][area]
        caps = self.capabilities(area) if kind == "exam" or avoid else []
        base = (f"Read playbook/forge/TEST-WRITER.md and follow it.\n\nArea: {json.dumps(info)}\n"
                f"Folder to write: {folder}\nThis is the {'final exam' if kind == 'exam' else 'practice test'}.\n"
                + (f"Other practice tests of this area already exist: {json.dumps(list(avoid))}. Build a different kind of app "
                   "with a different user, so skills tuned on all of them must generalize.\n" if avoid else "")
                + ("Capabilities to test (the first practice test's area items, written for its own app):\n"
                   + "".join(f"- {c}\n" for c in caps)
                   + "Your area items must test these same capabilities, in your own app and your own words. "
                   "Do not make area items for other parts of the area (see 'Same capabilities' in the playbook).\n" if caps else "")
                + f"JAC_VERSION={JAC_VERSION}.")
        self.guard(COST["test"], f"{kind} test for {area}")
        # Gate labels name the test: practice, practice2, ... (2026-12-04: a second practice test's
        # gate record overwrote the first's). Still starts with "<area>-<kind>" for the dashboard.
        tail = os.path.basename(folder.rstrip("/")).split(f"forge-{area}-{kind}", 1)[-1].replace("-", "")
        lab = f"{area}-{kind}{tail}"
        self.agent("tests", area, base)
        self.finish(area, folder, base)
        self.adversary(area, folder)
        ok, summary = self.checked(area, folder, f"{lab}-1")
        if not ok:
            fake_note = "".join(f"\n[{os.path.basename(fk)}]\n" + open(os.path.join(fk, "FAKE.md")).read()
                                for fk in fakes(folder) if os.path.exists(os.path.join(fk, "FAKE.md")))
            self.agent("tests", area, base + f"\n\nYour test failed its check:\n{summary}\n"
                       + (f"\nThe independent fakes ({FAKE}*/, do not edit them) did this:\n{fake_note}\n"
                          "Your test will be judged on these fakes and on a new one.\n" if fake_note else "")
                       + "Fix what is wrong (reference, checklist or your own known-bad apps) and keep the rest.")
            self.finish(area, folder, base)
            self.adversary(area, folder)  # the reference may have changed; fake the new one
            ok, summary = self.checked(area, folder, f"{lab}-2")
        if not ok:
            self.decide("tests", f"{kind} test for {area} failed its check twice; "
                        + ("this extra practice test is dropped" if avoid else "area skipped"),
                        {"area": area, "gate": summary}, status="auto-skipped")
        return ok

    def capabilities(self, area):
        """The first practice test's area items. The exam and extra practice tests must test the same
        ones (D15, 2026-12-06: the skill was tuned on timers and examined on browser drafts)."""
        task_rel = self.state["data"].get("practice", {}).get(area)
        if not task_rel:
            return []
        task = os.path.join(LAB, task_rel)
        ids = set(self.area_items(task) or [])
        try:
            lines = open(os.path.join(task, "judge", "checklist.md")).read().splitlines()
        except OSError:
            return []
        return [m.group(2).strip() for l in lines if (m := re.match(r"\s*(\d+)[.)]\s*(.*)", l)) and int(m.group(1)) in ids]

    def batch(self, name, task_rel, arm, n, start=1, per_run=None):
        """n student runs (each judged by run_one.sh), par at a time, numbered from start.
        Returns the result.json dicts of every run in the batch so far (earlier calls included).
        Only runs not already done count against the budget (a resumed batch costs nothing)."""
        todo = [i for i in range(start, start + n) if not glob.glob(os.path.join(
            LAB, "experiments", self.exp, "results", name, f"*__{arm}__r{i}", "result.json"))]
        self.guard((per_run or COST["run"]) * len(todo), f"batch {name}")
        self.healthy()
        env = dict(self.env, MODEL=self.a.student, BUDGET_USD=str(self.a.budget))
        area = task_rel.split("/")[1]

        def one(i):
            rid = f"{name}-r{i}"
            if self.stopping or os.path.exists(os.path.join(self.dir, "STOP")):
                return {}  # 2026-12-05: a stopped forge kept starting queued runs
            done = glob.glob(os.path.join(LAB, "experiments", self.exp, "results", name, f"*__{arm}__r{i}", "result.json"))
            if done:
                return json.load(open(done[0]))  # resumed: never pay twice for a finished run
            self.emit("run", id=rid, role="student", area=area, batch=name, status="running")
            subprocess.run(["bash", "lab/run_one.sh", self.exp, name, task_rel, arm, str(i)], cwd=LAB, env=env,
                           capture_output=True, text=True)
            hits = glob.glob(os.path.join(LAB, "experiments", self.exp, "results", name, f"*__{arm}__r{i}", "result.json"))
            r = json.load(open(hits[0])) if hits else {}
            j = r.get("judge") or {}
            self.emit("run", id=rid, role="student", area=area, batch=name, status="done" if r else "failed",
                      turns=r.get("turns"), cost=round(r.get("cost_usd") or 0, 2),
                      score=f"{j.get('passed', 0)}/{j.get('total', 0)}", loaded=r.get("skills_loaded"))
            return r

        with cf.ThreadPoolExecutor(self.a.par) as ex:
            list(ex.map(one, range(start, start + n)))
        hits = glob.glob(os.path.join(LAB, "experiments", self.exp, "results", name, f"*__{arm}__r*", "result.json"))
        return [json.load(open(h)) for h in sorted(hits)]

    def healthy(self):
        """Docker and the model proxy must answer before money is spent; one restart is tried."""
        ok = lambda: (subprocess.run(["docker", "info"], capture_output=True).returncode == 0 and
                      bool(subprocess.run(["bash", "lab/llm_proxy.sh", "status"], cwd=LAB, capture_output=True, text=True).stdout.strip()))
        if ok():
            return
        self.emit("health", status="down", action="colima start + proxy start")
        subprocess.run(["colima", "start"], capture_output=True)
        subprocess.run(["bash", "lab/llm_proxy.sh", "start"], cwd=LAB, capture_output=True)
        time.sleep(10)
        if not ok():
            raise Stop("infrastructure down: docker or the model proxy does not answer after a restart")

    @staticmethod
    def preloaded(arm):
        """An @preload arm puts every skill's text in the student's context, so 'opened' does not apply."""
        try:
            return any(l.strip() == "@preload" for l in open(os.path.join(LAB, "arms", arm + ".arm")))
        except OSError:
            return False

    @staticmethod
    def opened_enough(score, arm):
        """A skill opened in fewer than half its runs cannot be judged (2026-12-04: v1 opened 0 of 3)."""
        return Forge.preloaded(arm) or score.get("loaded") is None or score["loaded"] * 2 >= score["runs"]

    @staticmethod
    def area_items(task):
        try:
            return [int(t) for t in open(os.path.join(task, "judge", "area_items")).read().replace(",", " ").split()]
        except (OSError, ValueError):
            return []

    @staticmethod
    def score(results, skill=None, area=None, deps=None, req=None):
        """area: the task's area item ids; then also per-run scores on those items and on the rest.
        deps: judge/depends of the task; an item counts only if the items it depends on passed.
        req: judge/requires; area items count only in apps that use the area's Jac feature (D19)."""
        if deps:
            results = [dict(r, judge=dict(r.get("judge") or {}, items=[
                dict(it, verdict="pass" if ok else "fail") for it, ok in zip(
                    (r.get("judge") or {}).get("items") or [],
                    apply_depends({it.get("id"): it.get("verdict") == "pass" for it in (r.get("judge") or {}).get("items") or []}, deps).values())]))
                for r in results]
            for r in results:
                its = r["judge"]["items"]
                r["judge"]["passed"] = sum(it["verdict"] == "pass" for it in its)
        n = len(results)
        fr, full, loaded = [], 0, 0
        for r in results:
            j = r.get("judge") or {}
            t = j.get("total") or 0
            fr.append((j.get("passed", 0) / t) if t else 0.0)
            full += 1 if t and j.get("passed") == t else 0
            loaded += 1 if skill and skill in (r.get("skills_loaded") or []) else 0
        part = lambda r, inside: [it for it in ((r.get("judge") or {}).get("items") or []) if (it.get("id") in area) == inside]
        frac = lambda its: sum(it.get("verdict") == "pass" for it in its) / len(its) if its else 0.0
        if area:
            af = [frac(part(r, True)) if uses_feature(r, req or []) else 0.0 for r in results]
            of = [frac(part(r, False)) for r in results]
        return {"runs": n, "full": full, "mean": round(sum(fr) / n, 3) if n else 0.0, "fracs": fr,
                "area_mean": round(sum(af) / n, 3) if area and n else None, "area_fracs": af if area else None,
                "other_fracs": of if area else None,
                "loaded": loaded if skill else None,
                "feature_used": sum(uses_feature(r, req) for r in results) if req else None,
                "cost": round(sum((r.get("cost_usd") or 0) for r in results), 2)}

    # ---------- stages ----------
    def s_discover(self):
        out = self.dir
        reply = self.agent("discover", "all", f"Read playbook/forge/DISCOVER.md and follow it.\n\n"
                           f"JAC_VERSION={JAC_VERSION}, platform macos-aarch64. Package arm file: arms/{BASE_ARM}.arm.\n"
                           f"Probe set size: {self.a.probe}. out_dir: {out}"
                           + (f"\nAreas already worked on, leave them out of the probe set: {self.a.skip_areas}." if self.a.skip_areas else "")
                           + (f"\nEarlier runs have tested practice tests for these area ids: {sorted(self.prior_tests())}. "
                              "When one of your areas is the same capability, use that id." if getattr(self.a, "reuse_tests", False) else "")
                           + (f"\nThis run improves one existing skill, {self.a.improve}: read it, and probe only areas that skill "
                              "is meant to cover (its description says when it loads)." if getattr(self.a, "improve", None) else ""))
        d = json.load(open(os.path.join(out, "areas.json")))
        self.state["data"]["areas"] = {x["id"]: x for x in d["areas"]}
        self.state["data"]["probe"] = d["probe"][: self.a.probe]
        self.emit("discover", areas=len(d["areas"]), probe=self.state["data"]["probe"], detail=reply)

    def area_dir(self, area):
        """Fixed per run in state. A run that started before this (2026-12-06) keeps areas/forge-<area>;
        a new run whose area folder already belongs to another experiment gets its own folder."""
        dirs = self.state["data"].setdefault("area_dirs", {})
        if area not in dirs:
            legacy = os.path.join("areas", f"forge-{area}")
            old_run = area in self.state["data"].get("practice", {})
            dirs[area] = legacy if old_run or not os.path.exists(os.path.join(LAB, legacy)) else f"{legacy}-{self.exp}"
        return dirs[area]

    def prior_tests(self, area=None):
        """Practice tests earlier forge runs got through the gate, newest run first: {area: [test, ...]}
        (D18). Exams are never reused: a copy of each sits in the lab tree, where a later tuner could read it."""
        out = {}
        states = glob.glob(os.path.join(LAB, "experiments", "*", "forge", "state.json"))
        for st in sorted(states, key=os.path.getmtime, reverse=True):
            if os.path.dirname(os.path.dirname(st)) == os.path.join(LAB, "experiments", self.exp):
                continue
            d = json.load(open(st)).get("data", {})
            for a, t in (d.get("practice") or {}).items():
                for task in [t] + [x for x in (d.get("practice_all") or {}).get(a, []) if x != t]:
                    if task and task not in out.setdefault(a, []) and os.path.exists(os.path.join(LAB, task, "judge", "area_items")):
                        out[a].append(task)
        return out.get(area, []) if area else {a: v for a, v in out.items() if v}

    def s_tests(self):
        ok = self.state["data"].setdefault("practice", {})
        for area in self.state["data"]["probe"]:
            if area in ok:
                continue
            old = self.prior_tests(area) if getattr(self.a, "reuse_tests", False) else []
            if old:
                ok[area] = old[0]
                self.emit("reuse", area=area, test=old[0])
                self.save()
                continue
            ad = os.path.join(LAB, self.area_dir(area))
            os.makedirs(os.path.join(ad, "tuning"), exist_ok=True)
            info = self.state["data"]["areas"][area]
            with open(os.path.join(ad, "AREA.md"), "w") as f:
                f.write(f"# Area: forge-{area}\n\n{info.get('name', '')}\n\nWritten by the forge ({self.exp}).\n")
            task_rel = os.path.join(self.area_dir(area), "tuning", f"forge-{area}-practice")
            ok[area] = task_rel if self.write_test(area, "practice", os.path.join(LAB, task_rel)) else None
            self.save()

    def s_probe(self):
        sc = self.state["data"].setdefault("probe_scores", {})
        for area, task_rel in self.state["data"]["practice"].items():
            if task_rel and area not in sc:
                sc[area] = self.score(self.batch(f"probe-{area}", task_rel, BASE_ARM, self.a.runs),
                                      area=self.area_items(os.path.join(LAB, task_rel)), deps=read_depends(os.path.join(LAB, task_rel)),
                                      req=read_requires(os.path.join(LAB, task_rel)))
                self.emit("score", batch=f"probe-{area}", **{m: v for m, v in sc[area].items() if not m.endswith("fracs")})
                self.save()

    def s_pick(self):
        sc = self.state["data"]["probe_scores"]
        if not sc:
            raise Stop("no area got a working test")
        m = lambda k: sc[k]["area_mean"] if sc[k].get("area_mean") is not None else sc[k]["mean"]
        area = min(sc, key=lambda k: (m(k), sc[k]["full"]))
        self.state["data"]["pick"] = area if m(area) < 0.95 else None
        self.emit("pick", area=self.state["data"]["pick"], scores=sc)
        if not self.state["data"]["pick"]:
            self.decide("no-gap", "Every probed area already works with the current package", {"scores": sc}, "info")
            raise Stop("no gap found")

    def s_exam(self):
        area = self.state["data"]["pick"]
        folder = os.path.join(self.sealed, area, f"forge-{area}-exam")
        os.makedirs(os.path.dirname(folder), exist_ok=True)
        if not self.write_test(area, "exam", folder):
            raise Stop(f"final exam for {area} failed its check")
        self.state["data"]["exam_sealed"] = folder

    def s_more_practice(self):
        """Extra practice tests for the picked area, each probed with today's package, so the tuner
        sees several apps and cannot fit one (2026-11-23: practice 3% -> 81%, exam 41% vs 41%)."""
        d = self.state["data"]
        area = d["pick"]
        tasks = d.setdefault("practice_all", {}).setdefault(area, [d["practice"][area]])
        if getattr(self.a, "reuse_tests", False):
            for t in self.prior_tests(area):
                if len(tasks) < self.a.practice_tests and t not in tasks:
                    tasks.append(t)
                    self.emit("reuse", area=area, test=t)
            self.save()
        for k in range(len(tasks) + 1, self.a.practice_tests + 1):
            task_rel = os.path.join(self.area_dir(area), "tuning", f"forge-{area}-practice-{k}")
            if self.write_test(area, "practice", os.path.join(LAB, task_rel), avoid=[os.path.join(LAB, t) for t in tasks]):
                tasks.append(task_rel)
                self.save()
        for k, task_rel in enumerate(tasks[1:], 2):
            key = f"probe-{area}-t{k}"
            if key not in d["probe_scores"]:
                d["probe_scores"][key] = self.score(self.batch(key, task_rel, BASE_ARM, self.a.runs),
                                                    area=self.area_items(os.path.join(LAB, task_rel)),
                                                    deps=read_depends(os.path.join(LAB, task_rel)),
                                                    req=read_requires(os.path.join(LAB, task_rel)))
                self.emit("score", batch=key, **{m: v for m, v in d["probe_scores"][key].items() if not m.endswith("fracs")})
                self.save()

    @staticmethod
    def merge(scores):
        """One score from several tasks' scores (per-run lists are concatenated)."""
        out = {"runs": sum(s["runs"] for s in scores), "full": sum(s["full"] for s in scores),
               "cost": round(sum(s["cost"] for s in scores), 2)}
        for f in ("fracs", "area_fracs", "other_fracs"):
            out[f] = sum([s.get(f) or [] for s in scores], [])
        out["mean"] = round(sum(out["fracs"]) / len(out["fracs"]), 3) if out["fracs"] else 0.0
        out["area_mean"] = round(sum(out["area_fracs"]) / len(out["area_fracs"]), 3) if out["area_fracs"] else None
        ld = [s.get("loaded") for s in scores if s.get("loaded") is not None]
        out["loaded"] = sum(ld) if ld else None
        return out

    def target(self, area):
        """(skill name, package line it replaces or None). --improve names an existing skill folder;
        otherwise jac-<area>, which replaces a package skill of the same name instead of adding a second (D17)."""
        if getattr(self.a, "improve", None):
            orig = self.a.improve.rstrip("/")
            return os.path.basename(orig), orig
        name = f"jac-{area}"
        same = [l.strip().rstrip("/") for l in open(os.path.join(LAB, "arms", BASE_ARM + ".arm"))
                if l.strip() and l[0] not in "#@" and os.path.basename(l.strip().rstrip("/")) == name]
        return name, (same[0] if same else None)

    def s_tune(self):
        d = self.state["data"]
        area = d["pick"]
        tasks = d.get("practice_all", {}).get(area) or [d["practice"][area]]
        skill, orig = self.target(area)
        d["replaces"] = orig
        versions = d.setdefault("versions", {})
        last = [f"probe-{area}"] + [f"probe-{area}-t{k}" for k in range(2, len(tasks) + 1)]
        prev = None
        for v in range(1, self.a.rounds + 1):
            key = f"v{v}"
            sdir_rel = os.path.join(self.area_dir(area), "skills", self.exp, key, skill)  # per experiment: never overwrite a skill an older arm uses
            if key not in versions:
                runs = sorted(sum([glob.glob(os.path.join("experiments", self.exp, "results", b, "*", "")) for b in last], []))
                lines = [l.strip() for l in open(os.path.join(LAB, "arms", BASE_ARM + ".arm")) if l.strip() and not l.startswith("#")]
                pkg = [l for l in lines if not l.startswith("@")]
                edit = ""
                if orig and prev is None:  # an edit of an existing skill: v1 starts as a copy of it
                    shutil.copytree(os.path.join(LAB, orig), os.path.join(LAB, sdir_rel), dirs_exist_ok=True)
                    edit = (f"This is a change to an existing skill, {orig}. {sdir_rel} already holds a copy of it: "
                            "edit that copy, keep its name, keep what works and fix what the runs show is missing or wrong.\n")
                reply = self.agent("tuner", area, "Read playbook/forge/TUNER.md and follow it.\n\n"
                                   f"Area: {json.dumps(d['areas'][area])}\nPractice tests: {json.dumps(tasks)}\n"
                                   f"Result folders of the latest batches (all practice tests): {json.dumps(runs)}\n"
                                   f"Current package skill folders: {json.dumps(pkg)}\n"
                                   f"Version to write: {key}. Write it to {sdir_rel}/SKILL.md, with `name: {skill}` in the frontmatter.\n"
                                   f"Previous version: {prev or orig or 'none'}\n{edit}JAC_VERSION={JAC_VERSION}.")
                if not os.path.exists(os.path.join(LAB, sdir_rel, "SKILL.md")):
                    raise Stop(f"tuner wrote no skill for {key}")
                if edit and open(os.path.join(LAB, sdir_rel, "SKILL.md")).read() == open(os.path.join(LAB, orig, "SKILL.md")).read():
                    raise Stop(f"tuner left {orig} unchanged in {key}")
                arm = f"forge-{self.exp}-{area}-{key}"
                with open(os.path.join(LAB, "arms", arm + ".arm"), "w") as f:
                    f.write(f"# {BASE_ARM} with the forge's {skill} {key}" + (f" in place of {orig}" if orig else "") + "\n"
                            + "\n".join(l for l in lines if l.rstrip("/") != orig) + f"\n{sdir_rel}\n")
                words = len(open(os.path.join(LAB, sdir_rel, "SKILL.md")).read().split())
                per = [self.score(self.batch(f"tune-{area}-{key}" + (f"-t{k}" if k > 1 else ""), t, arm, self.a.runs), skill,
                                  self.area_items(os.path.join(LAB, t)), read_depends(os.path.join(LAB, t)),
                                  read_requires(os.path.join(LAB, t))) for k, t in enumerate(tasks, 1)]
                s = self.merge(per)
                versions[key] = {"arm": arm, "skill": sdir_rel, "words": words, "score": s, "tuner": reply[-600:]}
                self.emit("skill", area=area, version=key, words=words, **{m: x for m, x in s.items() if not m.endswith("fracs")})
                self.save()
            prev = versions[key]["skill"]
            last = [f"tune-{area}-{key}" + (f"-t{k}" if k > 1 else "") for k in range(1, len(tasks) + 1)]
            if versions[key]["score"]["full"] == versions[key]["score"]["runs"]:
                break
        am = lambda sc: sc["area_mean"] if sc.get("area_mean") is not None else sc["mean"]
        # A version nobody opened scored by luck; prefer versions that were opened.
        best = max(versions, key=lambda k: (self.opened_enough(versions[k]["score"], versions[k]["arm"]),
                                            am(versions[k]["score"]), -versions[k]["words"]))
        d["best"] = best

    def s_final(self):
        d = self.state["data"]
        area = d["pick"]
        dest_rel = os.path.join(self.area_dir(area), "heldout", f"forge-{area}-exam")
        if not os.path.exists(os.path.join(LAB, dest_rel)):
            shutil.copytree(d["exam_sealed"], os.path.join(LAB, dest_rel))
        best = d["versions"][d["best"]]
        # Both setups are the whole package (same loading); only the new skill differs. Runs grow
        # until lab/decide.py can call it (MIN_RUNS first, then what it asks for, up to MAX_RUNS).
        n, more, per_run, dec = 0, max(self.a.runs, MIN_RUNS), None, None
        while more > 0 and n < MAX_RUNS:
            if dec:  # an extension: size it to what is left of the budget (D16, 2026-12-06)
                can = int((self.a.budget - self.spent()) / (2 * per_run))
                if can < 2:
                    dec = {**dec, "budget_stop": True, "reason": dec["reason"] + f"; the forge's budget (${self.a.budget:g}) ran out "
                           f"at {n} runs each, about ${2 * per_run * more:.0f} more would be needed"}
                    self.emit("score", batch="final", runs=n, base=sb["area_mean"], best=sn["area_mean"], verdict=dec["verdict"], reason=dec["reason"])
                    break
                more = min(more, can)
            base = self.batch("final-base", dest_rel, BASE_ARM, more, start=n + 1, per_run=per_run)
            new = self.batch("final-best", dest_rel, best["arm"], more, start=n + 1, per_run=per_run)
            costs = [(r.get("cost_usd") or 0) + ((r.get("judge") or {}).get("cost_usd") or 0) for r in base + new]
            per_run = max(sum(costs) / len(costs), 0.05) if costs else COST["run"]
            n += more
            ids = self.area_items(os.path.join(LAB, dest_rel))
            dp = read_depends(os.path.join(LAB, dest_rel))
            rq = read_requires(os.path.join(LAB, dest_rel))
            name = self.target(area)[0]
            sb, sn = self.score(base, name, ids, dp, rq), self.score(new, name, ids, dp, rq)
            dec = decide(sb["area_fracs"], sn["area_fracs"], sb["full"], sn["full"], names=("today's package", "package + new skill"),
                         guard_x=sb["other_fracs"], guard_y=sn["other_fracs"])
            if not self.opened_enough(sn, best["arm"]):
                dec = {**dec, "verdict": "not opened", "more": 0,
                       "reason": f"students opened the new skill in {sn['loaded']} of {sn['runs']} runs, so the exam cannot judge it; "
                                 "fix its description or preload the package"}
            self.emit("score", batch="final", runs=n, base=sb["area_mean"], best=sn["area_mean"], verdict=dec["verdict"], reason=dec["reason"])
            more = min(dec["more"], MAX_RUNS - n) if dec["verdict"] == "inconclusive" else 0
        d["final"] = {"base": sb, "best": sn, "decision": dec}

    def s_report(self):
        d = self.state["data"]
        area, f = d["pick"], d["final"]
        best = d["versions"][d["best"]]
        pct = lambda m: f"{int(m * 100 + 0.5)}%"
        # A skill earns its place only by doing better on the hidden exam; "no worse" is not enough.
        improved = f["decision"]["verdict"] == "accept"
        am = lambda sc: sc["area_mean"] if sc.get("area_mean") is not None else sc["mean"]
        base_practice = am(d["probe_scores"][area])
        dv = f["decision"]
        verdict = (f"The new skill helps: {pct(f['best']['area_mean'])} of checks with it vs {pct(f['base']['area_mean'])} without, on a test it never saw ({dv['reason']})."
                   if improved else
                   f"Not proven on the hidden exam ({pct(f['base']['area_mean'])} with today's package, {pct(f['best']['area_mean'])} with the new skill; {dv['reason']}), "
                   f"although it scored {pct(am(best['score']))} vs {pct(base_practice)} on the practice test. Recommended: reject.")
        orig = d.get("replaces")
        diff = ""
        if orig:  # the change as a patch against the skill it replaces, ready for a PR in the skill's own repo
            diff = os.path.join("experiments", self.exp, "forge", "skill.diff")
            out = subprocess.run(["diff", "-ruN", orig, best["skill"]], cwd=LAB, capture_output=True, text=True).stdout
            open(os.path.join(LAB, diff), "w").write(out)
        card = {"area": area, "skill": best["skill"], "replaces": orig, "diff": diff, "version": d["best"], "words": best["words"],
                "final": f, "probe": d["probe_scores"], "tuning": {k: v["score"] for k, v in d["versions"].items()},
                "merge_rule_met": improved, "improved": improved, "verdict": verdict,
                "practice_before": base_practice, "practice_after": am(best["score"]), "spent": self.spent()}
        json.dump(card, open(os.path.join(self.dir, "scorecard.json"), "w"), indent=1)
        rows = "\n".join(f"| {a} | {s['full']} of {s['runs']} | {pct(am(s))} | ${s['cost']:.2f} |" for a, s in d["probe_scores"].items())
        tune = "\n".join(f"| {k} | {v['words']} | {v['score']['full']} of {v['score']['runs']} | {pct(am(v['score']))} | {v['score']['loaded']} of {v['score']['runs']} |"
                         for k, v in d["versions"].items())
        rep = f"""**{verdict}**

Spent ${card['spent']:.2f} of ${self.a.budget:.2f} (students, judges and the run's own agents). Each setup was built {self.a.runs} times by student agents (model: {self.a.student}), and a judge agent used every app in a browser.

### Try today's skills

| Area | Apps that fully work | Area checks passed | Students' cost (judges not included) |
|---|---|---|---|
{rows}

Picked: **{area}** (lowest score).

### Write the skill (practice test)

| Version | Words | Apps that fully work | Area checks passed | Skill loaded |
|---|---|---|---|---|
| today's skills | - | {d['probe_scores'][area]['full']} of {d['probe_scores'][area]['runs']} | {pct(base_practice)} | - |
{tune}

### Final exam (hidden test, never seen while the skill was written)

| Skills | Apps that fully work | Area checks passed | Skill loaded | Students' cost (judges not included) |
|---|---|---|---|---|
| today's skills | {f['base']['full']} of {f['base']['runs']} | {pct(f['base']['area_mean'])} | - | ${f['base']['cost']:.2f} |
| + {best['skill'].split('/')[-1]} {d['best']} | {f['best']['full']} of {f['best']['runs']} | {pct(f['best']['area_mean'])} | {f['best']['loaded']} of {f['best']['runs']} | ${f['best']['cost']:.2f} |

Rule for adding a skill (lab/decide.py: at least {MIN_RUNS} runs each, +10 points, one-sided p below 0.05, no fewer fully working apps): {'met' if improved else 'not met'} ({f['decision']['verdict']}: {f['decision']['reason']}).
"""
        open(os.path.join(self.dir, "REPORT.md"), "w").write(rep)
        name = best["skill"].split("/")[-1]
        self.decide("skill", f"Change {name} to the forge's {d['best']}? (patch: {diff})" if orig
                    else f"Add {name} {d['best']} to the package?", card)


def improve_base(a):
    """--improve with a skill the package does not hold (say a jaseci repo skill): every setup, the probe
    included, starts from the package plus that skill, so the forge measures its change and nothing else."""
    global BASE_ARM
    orig = (a.improve or "").rstrip("/")
    if not orig:
        return
    if not os.path.exists(os.path.join(LAB, orig, "SKILL.md")):
        raise SystemExit(f"--improve: no SKILL.md in {orig}")
    lines = [l.strip() for l in open(os.path.join(LAB, "arms", BASE_ARM + ".arm")) if l.strip() and not l.startswith("#")]
    if orig in [l.rstrip("/") for l in lines]:
        return
    arm = f"forge-{a.experiment}-base"
    with open(os.path.join(LAB, "arms", arm + ".arm"), "w") as f:
        f.write(f"# {BASE_ARM} plus {orig}, the skill this forge run improves\n" + "\n".join(lines) + f"\n{orig}\n")
    BASE_ARM = arm


def main():
    p = argparse.ArgumentParser()
    p.add_argument("experiment")
    p.add_argument("--budget", type=float, default=150)
    p.add_argument("--probe", type=int, default=5)
    p.add_argument("--runs", type=int, default=3)
    p.add_argument("--rounds", type=int, default=2)
    p.add_argument("--practice-tests", type=int, default=2, help="practice tests for the picked area (the tuner sees all)")
    p.add_argument("--student", default="haiku")
    p.add_argument("--agent-model", default="sonnet")
    p.add_argument("--par", type=int, default=2)
    p.add_argument("--until", default=None, help="stop after this stage (for smoke tests)")
    p.add_argument("--skip-areas", default="", help="comma-separated area ids discover must not probe (worked on before)")
    p.add_argument("--reuse-tests", action="store_true", help="reuse practice tests earlier runs got through the gate "
                   "(D18); the hidden exam is always new")
    p.add_argument("--improve", default=None, help="an existing skill folder to improve (its change is the output, D17); "
                   "without it the forge writes jac-<area>, replacing a package skill of that name")
    p.add_argument("--base-arm", default=None, help="the package every setup starts from (default new-all-v3); an arm with @preload preloads it")
    a = p.parse_args()
    if a.base_arm:
        global BASE_ARM
        BASE_ARM = a.base_arm
    os.chdir(LAB)
    improve_base(a)
    fg = Forge(a)
    if not subprocess.run(["bash", "lab/llm_proxy.sh", "status"], capture_output=True, text=True).stdout.strip():
        subprocess.run(["bash", "lab/llm_proxy.sh", "start"])
    fg.emit("forge", status="start", budget=a.budget, student=a.student, probe=a.probe, runs=a.runs, base_arm=BASE_ARM)
    try:
        for name, fn in [("discover", fg.s_discover), ("tests", fg.s_tests), ("probe", fg.s_probe),
                         ("pick", fg.s_pick), ("more_practice", fg.s_more_practice), ("exam", fg.s_exam), ("tune", fg.s_tune),
                         ("final", fg.s_final), ("report", fg.s_report)]:
            fg.stage(name, fn)
            if name == a.until:
                fg.emit("forge", status="paused", reason=f"--until {name}", spent=fg.spent())
                return
        fg.emit("forge", status="done", spent=fg.spent())
    except Stop as e:
        fg.emit("forge", status="stopped", reason=str(e), spent=fg.spent())
        sys.exit(3)


if __name__ == "__main__":
    main()

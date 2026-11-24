import os;
import shutil;
import json;
import tempfile;
import from pathlib { Path }
import from jaclang.testing.testing { JacTestClient }
import from lab {
    ArmStat, Batch, RunRow, ExpSummary, ExpDetail, SkillInfo,
    list_experiments, get_experiment, list_areas, list_skills, stop_batch, resume_batch
}

glob A: str = "2026-01-02-alpha",
     B: str = "2026-01-01-beta",
     G: str = "2026-01-03-gamma";

"""A fresh copy of the sample lab in a temp folder, set as LAB_DIR."""
def fresh_lab -> Path {
    labroot = Path(tempfile.mkdtemp()) / "lab";
    files = json.loads(Path("grader_fixture.json").read_text());
    for (rel, text) in files.items() {
        p = labroot / rel;
        if rel.endswith("/") {
            p.mkdir(parents=True, exist_ok=True);
            continue;
        }
        p.parent.mkdir(parents=True, exist_ok=True);
        p.write_text(text);
    }
    os.environ["LAB_DIR"] = str(labroot);
    return labroot;
}

def exp(name: str) -> ExpDetail {
    d = get_experiment(name);
    if d is None {
        raise AssertionError(f"get_experiment({name!r}) returned None");
    }
    return d;
}

def batch(d: ExpDetail, name: str) -> Batch {
    for b in d.batches {
        if b.name == name {
            return b;
        }
    }
    raise AssertionError(f"no batch {name}");
}

def near(a: float, b: float) -> bool {
    return abs(a - b) < 0.006;
}

def arms_of(stats: list[ArmStat]) -> list[tuple[str, str, int, int, float, float]] {
    return [(s.level, s.arm, s.runs, s.passes, s.turns, round(s.cost, 2)) for s in stats];
}

test "list_experiments is newest first and skips folders starting with _" {
    fresh_lab();
    assert [e.name for e in list_experiments()] == [G, A, B];
}

test "the experiment summary counts a cut batch by its done runs" {
    fresh_lab();
    s = [e for e in list_experiments() if e.name == A][0];
    assert s.done == 9;
    assert s.planned == 9;
    assert near(s.spend, 13.0);
}

test "the summary counts results outside the plan and a paused batch in full" {
    fresh_lab();
    s = [e for e in list_experiments() if e.name == B][0];
    assert (s.done, s.planned) == (4, 6);
    assert near(s.spend, 6.16);
}

test "a batch with no results is not started and counts its plan" {
    fresh_lab();
    s = [e for e in list_experiments() if e.name == G][0];
    assert (s.done, s.planned) == (0, 2);
    assert s.final_arms == [];
    assert s.summary == "";
    assert batch(exp(G), "final").status == "not started";
}

test "the summary is the first intro paragraph on one line" {
    fresh_lab();
    sums = {e.name: e.summary for e in list_experiments()};
    assert sums[A] == "Two short skills cut the turns students need from 60.0 to 25.0. Every run passed.";
    assert sums[B] == "Question: does the sandbox matter? Same tasks.";
}

test "final arms combine every final batch, ordered none, today, new" {
    fresh_lab();
    got = arms_of(exp(A).final_arms);
    assert got == [
        ("", "none", 1, 0, 90.0, 3.0),
        ("", "today-alpha", 3, 3, 60.0, 1.92),
        ("", "new-alpha", 3, 3, 25.0, 0.58)
    ];
    s = [e for e in list_experiments() if e.name == A][0];
    assert arms_of(s.final_arms) == got;
}

test "final levels group by level, then arm order" {
    fresh_lab();
    got = [(s.level, s.arm, s.runs, s.turns) for s in exp(A).final_levels];
    assert got == [
        ("L1", "none", 1, 90.0), ("L1", "today-alpha", 2, 65.0), ("L1", "new-alpha", 2, 25.0),
        ("L2", "today-alpha", 1, 50.0), ("L2", "new-alpha", 1, 25.0)
    ];
    l1new = [s for s in exp(A).final_levels if s.level == "L1" and s.arm == "new-alpha"][0];
    assert near(l1new.cost, 0.62) or near(l1new.cost, 0.63);
}

test "a cut batch: status, reason, about, and its unrun runs marked cut" {
    fresh_lab();
    d = exp(A);
    b = batch(d, "explore");
    assert b.status == "cut";
    assert b.reason == "Cut for budget at 02:36.";
    assert b.about == "Students without a skill, to see what they get wrong.";
    assert (b.planned, b.done) == (3, 2);
    assert near(b.spend, 2.5);
    assert arms_of(b.arms) == [("", "none", 2, 2, 45.0, 1.25)];
    left = [(r.name, r.status, r.turns, r.task, r.arm, r.run) for r in d.runs if r.batch == "explore" and r.status not in ("pass", "fail")];
    assert left == [("task-L2-b__none__r1", "cut", 0, "task-L2-b", "none", 1)];
}

test "a finished batch is done with no about and no reason" {
    fresh_lab();
    b = batch(exp(A), "final");
    assert (b.status, b.about, b.reason, b.planned, b.done) == ("done", "", "", 5, 5);
    assert batch(exp(A), "final-extra").about == "Two more runs for the compared arms.";
}

test "a paused batch keeps its unrun runs queued and counts extra results" {
    fresh_lab();
    d = exp(B);
    b = batch(d, "v1");
    assert (b.status, b.reason, b.planned, b.done) == ("paused", "", 4, 2);
    rows = [(r.name, r.status) for r in d.runs if r.batch == "v1"];
    assert rows == [
        ("task-L1-q__v1-beta__r1", "pass"), ("task-L1-q__v1-beta__r2", "queued"),
        ("task-L1-q__v1-beta__r3", "queued"), ("task-L1-q__v1-beta__r9", "pass")
    ];
}

test "runs are sorted by batch then name and carry result values" {
    fresh_lab();
    d = exp(A);
    keys = [(r.batch, r.name) for r in d.runs];
    assert keys == sorted(keys);
    assert len(d.runs) == 10;
    r = [x for x in d.runs if x.name == "task-L1-x__none__r1"][0];
    assert (r.status, r.turns, r.arm, r.task, r.run) == ("fail", 90, "none", "task-L1-x", 1);
    assert near(r.cost, 3.0);
    assert [b.name for b in d.batches] == ["explore", "final", "final-extra"];
    assert near(d.spend, 13.0);
}

test "intro stops at the first section; writeup is the whole file" {
    fresh_lab();
    d = exp(A);
    assert d.intro == "Two short skills cut the turns students need from 60.0 to 25.0.\nEvery run passed.\n\nThe overseer ran it alone.";
    assert d.writeup.startswith("# alpha: short skills") and "## Notes" in d.writeup;
}

test "a README write-up and its Result section form the intro" {
    fresh_lab();
    d = exp(B);
    assert d.intro == "Question: does the sandbox matter?\nSame tasks.\n\n## Result\n\nYes, a little.";
    assert exp(G).writeup == "" and exp(G).intro == "";
}

test "get_experiment refuses unknown and unsafe names" {
    labroot = fresh_lab();
    assert get_experiment("nope") is None;
    assert get_experiment("../lab") is None;
    assert get_experiment("2026-01-02-alpha/plans") is None;
}

test "list_areas lists area folders sorted" {
    fresh_lab();
    assert list_areas() == ["alpha", "beta", "empty"];
}

test "list_skills sorts versions, counts words and finds identical texts" {
    fresh_lab();
    got = [(s.version, s.name, s.words, s.same_as) for s in list_skills("alpha")];
    assert got == [("new", "skill-a", 10, ""), ("new", "skill-b", 8, ""), ("v1", "skill-a", 10, "new/skill-a")];
    assert list_skills("alpha")[1].text == "# Skill B\n\nOne two three four five.\n";
    assert list_skills("empty") == [];
    assert list_skills("nope") == [];
}

test "functions read LAB_DIR at call time" {
    labroot = fresh_lab();
    shutil.rmtree(labroot / "experiments" / G);
    assert [e.name for e in list_experiments()] == [A, B];
}

test "stop_batch pauses a batch and resume_batch undoes it" {
    labroot = fresh_lab();
    assert stop_batch(G, "final") is True;
    f = labroot / "experiments" / G / "logs" / "final.stop";
    assert f.read_text().strip() == "stop requested from the dashboard";
    assert batch(exp(G), "final").status == "paused";
    assert resume_batch(G, "final") is True;
    assert not f.exists();
    assert batch(exp(G), "final").status == "not started";
    assert resume_batch(G, "final") is False;
}

test "a cut batch cannot be resumed and unknown batches are refused" {
    labroot = fresh_lab();
    assert resume_batch(A, "explore") is False;
    assert (labroot / "experiments" / A / "logs" / "explore.stop").exists();
    assert stop_batch(A, "nope") is False;
    assert stop_batch("nope", "final") is False;
    assert not (labroot / "experiments" / A / "logs" / "nope.stop").exists();
}

test "the functions are public HTTP endpoints" {
    fresh_lab();
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        r = client.post("/function/list_experiments", json={});
        assert r.status_code == 200;
        names = [e["name"] for e in r.json()["data"]["result"]];
        assert names == [G, A, B];
        r = client.post("/function/get_experiment", json={"name": B});
        assert r.status_code == 200;
        assert r.json()["data"]["result"]["batches"][1]["status"] == "paused";
        r = client.post("/function/stop_batch", json={"exp": G, "batch": "final"});
        assert r.status_code == 200 and r.json()["data"]["result"] is True;
    } finally {
        client.close();
    }
}

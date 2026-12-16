"""Tests of the command line: what each command prints, its exit status, and plans with loops and other faults."""

import json;
import os;

with entry {
    scratch = os.environ["NEOJAC_TEST_DIR"];
    for leftover in os.listdir(scratch) {
        os.remove(os.path.join(scratch, leftover));
    }
}

test "a plan is built and listed from the command line" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    for argv in [
        ["init", "Apollo", "--start", "2027-01-04"],
        ["add", "person", "ann"],
        ["add", "team", "eng"],
        ["join", "ann", "eng"],
        ["add", "task", "spec", "--estimate", "3"],
        ["add", "milestone", "launch"],
        ["wait", "launch", "spec", "--gap", "2", "--reason", "settle"],
        ["assign", "spec", "ann"],
    ] {
        got = run(["--file", f] + argv);
        assert got.status == 0, f"{argv}: {got.errors}";
    }
    items = run(["--file", f, "list", "items"]);
    assert items.status == 0 and len(items.lines) == 2;
    assert items.lines[0].startswith("spec") and "lead ann" in items.lines[0];
    shown = run(["show", "item", "launch", "--file", f]);
    assert "    spec (gap 2 working days, \"settle\"), open" in shown.lines, str(shown.lines);
    person = run(["--file", f, "show", "person", "ann"]);
    assert "  teams: eng" in person.lines
        and any(["spec" in line and "lead" in line for line in person.lines]);
    team = run(["--file", f, "show", "team", "eng"]);
    assert any(["leads 1 open item" in line for line in team.lines]), str(team.lines);
}

test "exit status is 1 for a wrong plan or name, 2 for a wrong command line" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    assert run(["--file", f, "list", "items"]).status == 1, "no plan yet";
    assert run(["--file", f, "init", "P", "--start", "2027-01-04"]).status == 0;
    assert run(["--file", f, "init", "P", "--start", "2027-01-04"]).status == 1;
    assert run(["--file", f, "show", "item", "ghost"]).status == 1;
    assert run(["--file", f, "add", "task", "t"]).status == 2;
    assert run(["--file", f, "add", "task", "t", "--estimate", "many"]).status == 2;
    assert run(["--file", f, "frobnicate"]).status == 2;
    assert run([]).status == 2;
    assert run(["--file", f, "schedule", "--if", "nothing"]).status == 2;
    assert run(["--help"]).status == 0;
    assert run(["schedule", "--help"]).status == 0;
    assert run(["add", "approval", "--help"]).status == 0;
}

test "a wait that would make a loop is refused and named, and the plan is unchanged" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    for argv in [
        ["init", "P", "--start", "2027-01-04"],
        ["add", "task", "a", "--estimate", "1"],
        ["add", "task", "b", "--estimate", "1"],
        ["add", "task", "c", "--estimate", "1"],
        ["wait", "b", "a"],
        ["wait", "c", "b"],
    ] {
        assert run(["--file", f] + argv).status == 0;
    }
    before = open(f).read();
    got = run(["--file", f, "wait", "a", "c"]);
    assert got.status == 1;
    assert "a -> c -> b -> a" in got.errors[0], str(got.errors);
    assert run(["--file", f, "wait", "a", "a"]).status == 1;
    assert open(f).read() == before;
}

test "check reports every problem in a hand-edited plan" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "edited.json");
    with open(f, "w") as fh {
        fh.write(
            json.dumps({
                "project": "Edited",
                "start": "2027-01-04",
                "people": [{"name": "ann"}],
                "teams": [],
                "items": [
                    {"name": "a", "kind": "task", "estimate": 2, "waits_for": ["c"]},
                    {
                        "name": "b",
                        "kind": "approval",
                        "approver": None,
                        "estimate": 2,
                        "waits_for": ["a"],
                    },
                    {"name": "c", "kind": "task", "estimate": 1, "waits_for": ["b"]},
                    {"name": "m", "kind": "milestone", "helpers": ["ann"], "waits_for": ["m"]},
                    {"name": "x", "kind": "task", "estimate": 1, "lead": "nobody"},
                ],
            }),
        );
    }
    got = run(["--file", f, "check"]);
    assert got.status == 1;
    text = "\n".join(got.lines);
    assert "approval \"b\" has no approver" in text, text;
    assert "approval \"b\" has an estimate" in text, text;
    assert "milestone \"m\" has people on it" in text, text;
    assert "the lead \"nobody\", who is not a person" in text, text;
    assert "loop: a -> c -> b -> a" in text, text;
    assert "loop: m -> m" in text, text;
    assert got.lines[0].endswith("6 problems"), got.lines[0];
}

test "check passes a good plan" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    first = run(["--file", f, "init", "P", "--start", "2027-01-04"]);
    assert first.status == 0, str(first.errors);
    got = run(["--file", f, "check"]);
    assert got.status == 0 and got.lines == [f"{f}: no problems"];
}

test "no command hangs or crashes on a plan with a loop" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "loop.json");
    with open(f, "w") as fh {
        fh.write(
            json.dumps({
                "project": "Loopy",
                "start": "2027-01-04",
                "people": [{"name": "ann"}],
                "teams": [{"name": "eng", "members": ["ann"]}],
                "items": [
                    {"name": "a", "kind": "task", "estimate": 1, "lead": "ann", "waits_for": ["c"]},
                    {"name": "b", "kind": "task", "estimate": 1, "waits_for": ["a"]},
                    {"name": "c", "kind": "task", "estimate": 1, "waits_for": ["b"]},
                    {"name": "m", "kind": "milestone", "waits_for": ["c", "n"]},
                    {"name": "n", "kind": "milestone", "waits_for": ["m"]},
                    {"name": "d", "kind": "task", "estimate": 2, "waits_for": ["m"]},
                ],
            }),
        );
    }
    for argv in [
        ["list", "items"],
        ["list", "people"],
        ["list", "teams"],
        ["show", "item", "a"],
        ["show", "item", "m"],
        ["show", "person", "ann"],
        ["show", "team", "eng"],
        ["blocked-by", "a"],
        ["blocked-by", "d"],
        ["impact", "b"],
        ["impact", "m"],
        ["ready"],
        ["unowned", "d"],
        ["schedule"],
        ["schedule", "--if", "a+2"],
        ["check"],
    ] {
        got = run(["--file", f] + argv);
        assert got.status in [0, 1], f"{argv}: {got.status}";
    }
    blocked = run(["--file", f, "blocked-by", "d"]);
    names = [line.split()[0] for line in blocked.lines[1:] if not line.startswith("note")];
    assert sorted(names) == ["a", "b", "c", "m", "n"], str(blocked.lines);
    assert run(["--file", f, "blocked-by", "a"]).lines[-1].startswith("note: a is on a loop");
    sched = run(["--file", f, "schedule"]);
    assert sched.status == 1 and "a -> c -> b -> a" in sched.errors[0], str(sched.errors);
    assert run(["--file", f, "wait", "b", "c"]).status == 1;
}

test "schedule prints every open item, marks the longest chain, and says how far a slip moves the "
    "finish" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    for argv in [
        ["init", "P", "--start", "2027-01-04"],
        ["add", "task", "a", "--estimate", "2"],
        ["add", "task", "b", "--estimate", "3"],
        ["add", "task", "side", "--estimate", "1"],
        ["add", "milestone", "end"],
        ["wait", "b", "a", "--gap", "1"],
        ["wait", "end", "b"],
        ["wait", "end", "side"],
        ["add", "holiday", "2027-01-07"],
    ] {
        assert run(["--file", f] + argv).status == 0;
    }
    got = run(["--file", f, "schedule"]);
    assert got.status == 0;
    rows = {
        line.split()[1] if line.strip().startswith("*") else line.split()[0]: line
        for line in got.lines[2:6]
    };
    assert rows["a"].strip().startswith("*") and "Mon 2027-01-04" in rows["a"];
    assert rows["b"].strip().startswith("*")
        and "Fri 2027-01-08" in rows["b"]
        and "Tue 2027-01-12" in rows["b"];
    assert not rows["side"].strip().startswith("*");
    assert "The project finishes Tue 2027-01-12, after 6 working days." in got.lines, str(
        got.lines
    );
    slip = run(["--file", f, "schedule", "--if", "b+2"]);
    assert slip.status == 0;
    assert any(["moves 2 working days later" in line for line in slip.lines]), str(slip.lines);
    calm = run(["--file", f, "schedule", "--if", "side+3"]);
    assert any(["does not move" in line for line in calm.lines]), str(calm.lines);
    assert run(["--file", f, "schedule", "--if", "ghost+1"]).status == 1;
}

test "ready and unowned answer from the command line" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    for argv in [
        ["init", "P", "--start", "2027-01-04"],
        ["add", "person", "ann"],
        ["add", "task", "a", "--estimate", "1"],
        ["add", "task", "b", "--estimate", "1"],
        ["add", "task", "c", "--estimate", "1"],
        ["wait", "c", "b"],
        ["wait", "b", "a"],
        ["assign", "b", "ann"],
    ] {
        assert run(["--file", f] + argv).status == 0;
    }
    assert [line.split()[0] for line in run(["--file", f, "ready"]).lines] == ["a"];
    hit = run(["--file", f, "unowned", "c"]);
    assert hit.lines[0].startswith("a: task, open, no lead, 2 steps back"), str(hit.lines);
    assert run(["--file", f, "done", "a"]).status == 0;
    assert [line.split()[0] for line in run(["--file", f, "ready"]).lines] == ["b"];
    assert run(["--file", f, "done", "ghost"]).status == 1;
}

import json;
import tempfile;

glob BAD_PLAN: str = """{
  "project": "Bad",
  "start": "2027-01-04",
  "people": ["ann"],
  "teams": [{"name": "eng", "members": ["ann", "ghost"]}],
  "items": [
    {"name": "a", "kind": "task", "estimate": 2, "lead": "nobody"},
    {"name": "b", "kind": "approval"},
    {"name": "c", "kind": "approval", "approver": "ann", "estimate": 3},
    {"name": "m", "kind": "milestone", "lead": "ann"}
  ],
  "waits": [
    {"item": "a", "on": "b"},
    {"item": "b", "on": "a"},
    {"item": "c", "on": "missing"}
  ]
}""";

glob LOOP_PLAN: str = """{
  "project": "Loop",
  "start": "2027-01-04",
  "people": ["ann"],
  "items": [
    {"name": "x", "kind": "task", "estimate": 1, "lead": "ann"},
    {"name": "y", "kind": "task", "estimate": 1},
    {"name": "w", "kind": "milestone"},
    {"name": "v", "kind": "milestone"}
  ],
  "waits": [
    {"item": "x", "on": "y"},
    {"item": "y", "on": "w"},
    {"item": "w", "on": "x"},
    {"item": "v", "on": "w"}
  ]
}""";

test "a plan is started, filled and listed, and the file keeps it" {
    with tempfile.TemporaryDirectory() as top {
        f = top + "/plan.json";
        assert run(["init", "Apollo", "2027-01-04", "--file", f]).code == 0;
        assert run(["init", "Apollo", "2027-01-04", "--file", f]).code == 1;
        for cmd in [
            ["add", "person", "ann"],
            ["add", "person", "bob"],
            ["add", "team", "eng"],
            ["join", "ann", "eng"],
            ["join", "bob", "eng"],
            ["add", "task", "design", "--estimate", "3"],
            ["add", "approval", "signoff", "--approver", "bob"],
            ["add", "milestone", "launch"],
            ["assign", "design", "ann"],
            ["assign", "design", "bob", "--role", "helper"],
            ["wait", "signoff", "design", "--gap", "2", "--reason", "needs 2 days to cure"],
            ["wait", "launch", "signoff"],
        ] {
            r = run(["--file", f] + cmd);
            assert r.code == 0, f"{cmd}: {r.error}";
        }
        listed = run(["list", "items", "--file", f]).lines;
        assert len(listed) == 3;
        assert listed[0].startswith("design  task  open  3d  lead ann");
        shown = run(["show", "signoff", "--file", f]).lines;
        assert "approver: bob" in shown;
        assert "  design  task  open  gap 2d  \"needs 2 days to cure\"" in shown, f"{shown}";
        team = run(["show", "eng", "--file", f]).lines;
        assert team[1:] == ["  ann  leads 1 open item", "  bob  leads 0 open items"], f"{team}";
        bob = run(["show", "bob", "--file", f]).lines;
        assert "  design  task  helper" in bob and "  signoff  approval  approver" in bob;
        with open(f) as fh {
            saved: dict[str, any] = json.loads(fh.read());
        }
        assert saved["waits"][0] == {
            "item": "signoff",
            "on": "design",
            "gap": 2,
            "reason": "needs 2 days to cure",
        };
    }
}

test "names and kinds are enforced" {
    with tempfile.TemporaryDirectory() as top {
        f = top + "/plan.json";
        run(["init", "P", "2027-01-04", "--file", f]);
        run(["add", "person", "ann", "--file", f]);
        run(["add", "task", "t", "-e", "2", "--file", f]);
        run(["add", "milestone", "m", "--file", f]);
        assert run(["add", "task", "ann", "-e", "1", "--file", f]).code == 1;
        assert run(["add", "approval", "ok", "--approver", "zed", "--file", f]).code == 1;
        assert run(["done", "m", "--file", f]).code == 1;
        assert run(["assign", "m", "ann", "--file", f]).code == 1;
        assert run(["assign", "t", "ann", "--file", f]).code == 0;
        run(["add", "person", "bob", "--file", f]);
        assert run(["assign", "t", "bob", "--file", f]).code == 1;
        assert run(["assign", "t", "bob", "--role", "helper", "--file", f]).code == 0;
        assert run(["done", "t", "--file", f]).code == 0;
        assert "m: milestone, done" in run(["show", "m", "--file", f]).lines;
    }
}

test "a wrong command line exits 2, a wrong name exits 1" {
    with tempfile.TemporaryDirectory() as top {
        f = top + "/plan.json";
        assert run(["init", "P", "2027-02-30", "--file", f]).code == 2;
        run(["init", "P", "2027-01-04", "--file", f]);
        assert run(["frobnicate", "--file", f]).code == 2;
        assert run(["add", "task", "t", "--file", f]).code == 2;
        assert run(["add", "task", "bad name", "-e", "1", "--file", f]).code == 2;
        assert run(["schedule", "--if", "t", "--file", f]).code == 2;
        assert run(["show", "nobody", "--file", f]).code == 1;
        assert run(["blocked-by", "nobody", "--file", f]).code == 1;
        assert run(["ready", "--file", top + "/none.json"]).code == 1;
    }
}

test "a wait that would make a loop is refused, named, and not saved" {
    with tempfile.TemporaryDirectory() as top {
        f = top + "/plan.json";
        run(["init", "P", "2027-01-04", "--file", f]);
        for n in ["a", "b", "c"] {
            run(["add", "task", n, "-e", "1", "--file", f]);
        }
        run(["wait", "b", "a", "--file", f]);
        run(["wait", "c", "b", "--file", f]);
        r = run(["wait", "a", "c", "--file", f]);
        assert r.code == 1;
        assert "a -> c -> b -> a" in r.error, r.error;
        assert run(["wait", "a", "a", "--file", f]).code == 1;
        assert run(["check", "--file", f]).code == 0;
        assert run(["blocked-by", "c", "--file", f]).lines[1:] == [
            "  1  b  task  open",
            "  2  a  task  open",
        ];
    }
}

test "check reports every problem of a hand-edited plan" {
    with tempfile.TemporaryDirectory() as top {
        f = top + "/plan.json";
        with open(f, "w") as fh {
            fh.write(BAD_PLAN);
        }
        r = run(["check", "--file", f]);
        assert r.code == 1;
        found = "\n".join(r.lines);
        for expected in [
            "team 'eng': member 'ghost' does not exist",
            "task 'a': lead \"nobody\" does not exist",
            "approval 'b': has no approver",
            "approval 'c': an approval always takes 1 working day and has no estimate",
            "milestone 'm': a milestone has nobody assigned",
            "waits: 'c' waits for 'missing', and there is no item 'missing'",
            "loop: a -> b -> a",
        ] {
            assert expected in found, f"missing: {expected}\n{found}";
        }
        assert r.lines[-1].endswith("7 problems");
        other = run(["ready", "--file", f]);
        assert other.code == 1 and "check" in other.error;
    }
}

test "no command hangs or crashes on a plan with a loop" {
    with tempfile.TemporaryDirectory() as top {
        f = top + "/plan.json";
        with open(f, "w") as fh {
            fh.write(LOOP_PLAN);
        }
        for cmd in [
            ["blocked-by", "x"],
            ["impact", "x"],
            ["ready"],
            ["unowned", "v"],
            ["show", "w"],
            ["list", "items"],
        ] {
            r = run(cmd + ["--file", f]);
            assert r.code == 0, f"{cmd}: {r.error}";
        }
        assert "loop" in "\n".join(run(["blocked-by", "x", "--file", f]).lines);
        s = run(["schedule", "--file", f]);
        assert s.code == 1 and "x -> y -> w -> x" in s.error, s.error;
        c = run(["check", "--file", f]);
        assert c.code == 1 and "loop: x -> y -> w -> x (-> means waits for)" in c.lines;
        assert run(["unwait", "x", "y", "--file", f]).code == 0;
        assert run(["check", "--file", f]).code == 0;
        assert run(["schedule", "--file", f]).code == 0;
    }
}

test "schedule and what-if print the finish and how far it moves" {
    with tempfile.TemporaryDirectory() as top {
        f = top + "/plan.json";
        run(["init", "P", "2027-01-04", "--file", f]);
        run(["add", "task", "a", "-e", "2", "--file", f]);
        run(["add", "task", "b", "-e", "3", "--file", f]);
        run(["add", "task", "side", "-e", "1", "--file", f]);
        run(["wait", "b", "a", "--file", f]);
        r = run(["schedule", "--file", f]);
        assert r.lines[0] == "P: starts Mon 2027-01-04, finishes Fri 2027-01-08, 5 working days";
        marked = [line.split()[1] for line in r.lines[3:] if line.startswith("*")];
        assert marked == ["a", "b"], f"{r.lines}";
        w = run(["schedule", "--if", "a+2", "--file", f]);
        assert w.lines[-1]
            == "the finish moves 2 working days, from Fri 2027-01-08 to Tue 2027-01-12";
        quiet = run(["schedule", "--if", "side+1", "--file", f]);
        assert quiet.lines[-1].startswith("the finish does not move");
    }
}

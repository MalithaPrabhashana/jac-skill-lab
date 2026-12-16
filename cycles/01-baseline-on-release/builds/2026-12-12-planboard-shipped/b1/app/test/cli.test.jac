import io;

glob plan_path: str = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");

with entry {
    if os.path.exists(plan_path) {
        os.remove(plan_path);
    }
}

obj Ran {
    has status: int,
        out: str,
        err: str;
}

def planboard(line: list[str]) -> Ran {
    out = io.StringIO();
    err = io.StringIO();
    (real_out, real_err) = (sys.stdout, sys.stderr);
    (sys.stdout, sys.stderr) = (out, err);
    try {
        status = run(["--file", plan_path] + line);
    } finally {
        (sys.stdout, sys.stderr) = (real_out, real_err);
    }
    return Ran(status=status, out=out.getvalue(), err=err.getvalue());
}

def start {
    for line in [
        ["init", "Garage", "--start", "2026-01-05"],
        ["add-team", "Build"],
        ["add-person", "Ann", "--team", "Build"],
        ["add-task", "Dig", "--estimate", "3"],
        ["add-task", "Pour slab", "--estimate", "2"],
        ["add-approval", "Inspect", "--approver", "Ann"],
        ["add-milestone", "Shell"],
        ["assign", "Dig", "Ann", "--lead"],
        ["wait", "Pour slab", "Dig"],
        ["wait", "Inspect", "Pour slab", "--gap", "2", "--reason", "needs 2 days to cure"],
        ["wait", "Shell", "Inspect"],
    ] {
        ran = planboard(line);
        assert ran.status == 0, ran.err;
    }
}

test "an item shows its waits, with gap and reason, and its people" {
    start();
    shown = planboard(["show", "Inspect"]).out;
    for text in [
        "approval",
        "Ann  (approver)",
        "Pour slab",
        "gap 2 working days",
        "needs 2 days to cure",
        "Shell",
    ] {
        assert text in shown, shown;
    }
}

test "a person and a team show open work only" {
    start();
    assert "Dig  (task, lead)" in planboard(["person", "Ann"]).out;
    assert "Ann  (leads 1 open item)" in planboard(["team", "Build"]).out;
    planboard(["done", "Dig"]);
    assert "Dig" not in planboard(["person", "Ann"]).out;
    assert "Ann  (leads 0 open items)" in planboard(["team", "Build"]).out;
}

test "chain commands print one item a line" {
    start();
    lines = planboard(["blocked-by", "Shell"]).out.splitlines();
    assert [l.split("  ")[0] for l in lines] == ["Inspect", "Pour slab", "Dig"];
    assert "3 steps away" in lines[2];
    assert planboard(["impact", "Dig"]).out.count("\n") == 3;
    assert planboard(["ready"]).out.startswith("Dig  ");
    assert planboard(["unowned", "Shell"]).out.startswith("Pour slab  (2 steps away");
}

test "the schedule marks the longest chain and answers what if" {
    start();
    shown = planboard(["schedule"]).out;
    assert "* 2026-01-05  2026-01-07  Dig" in shown and "finishes on 2026-01-14" in shown, shown;
    assert "3 working days later than 2026-01-14"
        in planboard(["schedule", "--if", "Pour slab+3"]).out;
}

test "status is 1 for a wrong name or plan, and 2 for a wrong command line" {
    assert planboard(["items"]).status == 1;
    start();
    for line in [
        ["show", "Nope"],
        ["done", "Shell"],
        ["wait", "Dig", "Shell"],
        ["init", "x", "--start", "2026-01-05"],
        ["schedule", "--if", "Nope+1"],
        ["assign", "Inspect", "Ann", "--lead"],
    ] {
        ran = planboard(line);
        assert ran.status == 1 and ran.err.startswith("planboard: ") and ran.out == "", str(line);
    }
    for line in [
        [],
        ["frob"],
        ["show"],
        ["add-task", "x"],
        ["add-task", "x", "--estimate", "0"],
        ["schedule", "--if", "Dig"],
        ["add-holiday", "2026-02-30"],
        ["wait", "Dig", "Shell", "--gap", "-1"],
    ] {
        assert planboard(line).status == 2, str(line);
    }
}

test "every command explains itself" {
    assert planboard(["--help"]).status == 0;
    for called in CommandLine().commands.choices {
        ran = planboard([called, "--help"]);
        assert ran.status == 0 and "usage: planboard " + called in ran.out, called;
    }
}

test "every command ends on a plan with a loop" {
    start();
    with open(plan_path) as f {
        text = f.read();
    }
    with open(plan_path, "w") as f {
        f.write(text.replace('"waits_for": []', '"waits_for": [{"item": "Shell"}]'));
    }
    for line in [
        ["items"],
        ["show", "Dig"],
        ["blocked-by", "Dig"],
        ["impact", "Dig"],
        ["ready"],
        ["unowned", "Dig"],
        ["person", "Ann"],
        ["team", "Build"],
        ["add-task", "New", "--estimate", "1"],
        ["wait", "New", "Dig"],
    ] {
        assert planboard(line).status == 0, str(line);
    }
    named = "Dig waits for Shell waits for Inspect waits for Pour slab waits for Dig";
    checked = planboard(["check"]);
    assert checked.status == 1 and named in checked.out;
    for line in [["schedule"], ["schedule", "--if", "Dig+1"]] {
        refused = planboard(line);
        assert refused.status == 1 and named in refused.err;
    }
}

impl run(words: list[str]) -> Outcome {
    return execute(["--file", plan_path] + words);
}

impl ok(words: list[str]) -> list[str] {
    result = run(words);
    assert result.code == 0, f"{words}: {result.err}";
    return result.out;
}

impl fresh_plan {
    plan_path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "plan.json");
    if os.path.exists(plan_path) {
        os.remove(plan_path);
    }
    ok(["init", "Demo", "--start", "2027-01-04"]);
    ok(["add-person", "ann"]);
    ok(["add-person", "bo"]);
    ok(["add-team", "eng"]);
    ok(["join", "ann", "eng"]);
    ok(["add-task", "spec", "2"]);
    ok(["add-task", "build", "3"]);
    ok(["add-approval", "signoff", "bo"]);
    ok(["add-milestone", "launch"]);
    ok(["wait", "build", "spec", "--gap", "2", "--reason", "needs 2 days to cure"]);
    ok(["wait", "signoff", "build"]);
    ok(["wait", "launch", "signoff"]);
    ok(["assign", "spec", "ann"]);
}

impl write_plan(doc: dict[str, any]) {
    with open(plan_path, "w") as f {
        f.write(json.dumps(doc));
    }
}

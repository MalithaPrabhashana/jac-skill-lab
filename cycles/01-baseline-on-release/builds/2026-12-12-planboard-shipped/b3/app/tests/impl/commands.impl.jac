impl run(*args: str) -> tuple[int, str] {
    (out, err) = (sys.stdout, sys.stderr);
    caught = io.StringIO();
    sys.stdout = caught;
    sys.stderr = caught;
    status = 0;
    try {
        status = planboard(
            ["--file", os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json")] + args
        );
    } except SystemExit as e {
        status = e.code;
    } finally {
        sys.stdout = out;
        sys.stderr = err;
    }
    return (status, caught.getvalue());
}

impl begin {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    for line in [
        "init P --start 2026-01-05",
        "add-person Ann",
        "add-team Core",
        "join Ann Core",
        "add-task Dig --estimate 3",
        "add-task Pour --estimate 2",
        "assign Ann Dig --as lead",
        "wait Pour Dig --gap 2 --reason cure",
    ] {
        (status, text) = run(*line.split());
        assert status == 0, text;
    }
}

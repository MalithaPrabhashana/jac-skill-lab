impl plan_path -> str {
    return os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
}

impl say(*words: str) -> Said {
    (out, err) = (io.StringIO(), io.StringIO());
    sys.stdout = out;
    sys.stderr = err;
    status = -1;
    try {
        status = run(["--file", plan_path()] + [word for word in words]);
    } finally {
        sys.stdout = sys.__stdout__;
        sys.stderr = sys.__stderr__;
    }
    return Said(status=status, out=out.getvalue(), err=err.getvalue());
}

impl must(*words: str) -> str {
    said = say(*words);
    assert said.status == 0, said.err;
    return said.out;
}

impl start_house {
    if os.path.exists(plan_path()) {
        os.remove(plan_path());
    }
    must("init", "House", "--start", "2026-01-05");
    must("add-person", "Ann");
    must("add-person", "Bob");
    must("add-team", "Core");
    must("join", "Ann", "Core");
    must("add-task", "Dig", "--estimate", "3");
    must("add-task", "Pour", "--estimate", "1");
    must("add-approval", "Inspect", "--approver", "Bob");
    must("add-milestone", "Ground");
    must("assign", "Dig", "Ann", "--as", "lead");
    must("wait", "Pour", "Dig", "--gap", "2", "--reason", "needs 2 days to cure");
    must("wait", "Ground", "Pour");
}

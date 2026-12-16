import os;
import tempfile;

glob CHAIN: dict[str, any] = {
    "project": "Chain",
    "start": "2027-01-04",
    "people": ["ann", "bob"],
    "items": [
        {"name": "a", "kind": "task", "estimate": 1},
        {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
        {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
        {"name": "m", "kind": "milestone", "waits_for": [{"item": "c"}]},
    ],
};

test "a wait that would make a loop is refused, and the loop named" {
    build(CHAIN);
    try {
        cmd_wait("a", "m", 0, "");
        assert False, "the loop was allowed";
    } except PlanError as e {
        assert "a -> m -> c -> b -> a" in str(e), str(e);
    }
    try {
        cmd_wait("b", "b", 0, "");
        assert False, "a self wait was allowed";
    } except PlanError as e {
        assert "b -> b" in str(e), str(e);
    }
    assert [it.name for it in waits_for(find_item("a"))] == [];
}

test "a wait that makes no loop is kept, and saying it again updates it" {
    build(CHAIN);
    cmd_wait("c", "a", 2, "needs 2 days to cure");
    e = wait_on(find_item("c"), find_item("a"));
    assert e is not None and e.gap == 2 and e.reason == "needs 2 days to cure";
    cmd_wait("c", "a", 1, "");
    e = wait_on(find_item("c"), find_item("a"));
    assert e is not None and e.gap == 1 and e.reason == "";
    assert len(waits_for(find_item("c"))) == 2;
}

test "a milestone cannot be marked done by hand" {
    build(CHAIN);
    try {
        cmd_done("m");
        assert False, "a milestone was marked done";
    } except PlanError {}
    cmd_done("a");
    cmd_done("b");
    cmd_done("c");
    assert is_done(find_item("m"));
}

test "a task has one lead at most and any number of helpers" {
    build(CHAIN);
    cmd_assign("a", "ann", "lead");
    try {
        cmd_assign("a", "bob", "lead");
        assert False, "a second lead was allowed";
    } except PlanError {}
    cmd_assign("a", "bob", "helper");
    assert [p.name for p in helpers_of(find_item("a"))] == ["bob"];
    try {
        cmd_assign("m", "bob", "helper");
        assert False, "a milestone got a person";
    } except PlanError {}
}

test "check finds every loop in a plan file" {
    path = os.path.join(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "loops.json");
    looped: dict[str, any] = {
        "project": "Loops",
        "start": "2027-01-04",
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "c"}]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
            {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
            {"name": "d", "kind": "approval", "estimate": 1, "waits_for": [{"item": "d"}]},
        ],
    };
    write_doc(path, looped);
    found = plan_findings(path);
    assert found == [
        "approval 'd' has an estimate: an approval always takes 1 working day",
        "approval 'd' has no approver",
        "loop: a -> c -> b -> a (each waits for the next)",
        "loop: d -> d (each waits for the next)",
    ], f"got {found}";
}

test "a what-if is written ITEM+N" {
    assert parse_slip("design+3") == ("design", 3);
    assert parse_slip("a+b+2") == ("a+b", 2);
    for bad in ["design", "design+", "+3", "design+x", "design+-1"] {
        try {
            parse_slip(bad);
            assert False, f"{bad} was taken";
        } except UsageError {}
    }
}

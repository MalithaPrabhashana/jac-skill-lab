test "a chain adds estimates and gaps, and approvals take one day" {
    dig = root ++> Task(name="dig", seq=1, estimate=3);
    pour = root ++> Task(name="pour", seq=2, estimate=2);
    ok = root ++> Approval(name="ok", seq=3);
    pour +>:Waits(gap=2, reason="cure"):+> dig;
    ok +>:Waits:+> pour;
    sched = plan_schedule({});
    got = [(sl.item.name, sl.early, sl.finish) for sl in sched.slots];
    assert got == [("dig", 0, 3), ("pour", 5, 7), ("ok", 7, 8)], f"got {got}";
    assert sched.end == 8;
    assert all([sl.slack == 0 for sl in sched.slots]);
}

test "the longest chain has no slack and a shorter branch has some" {
    a = root ++> Task(name="a", seq=1, estimate=2);
    long = root ++> Task(name="long", seq=2, estimate=5);
    short = root ++> Task(name="short", seq=3, estimate=1);
    end = root ++> Milestone(name="end", seq=4);
    long +>:Waits:+> a;
    short +>:Waits(gap=1):+> a;
    end +>:Waits:+> long;
    end +>:Waits:+> short;
    sched = plan_schedule({});
    assert sched.end == 7;
    slack = {sl.item.name: sl.slack for sl in sched.slots};
    assert slack == {"a": 0, "long": 0, "short": 3, "end": 0}, f"got {slack}";
    end_slot = sched.slot("end");
    assert end_slot is not None and end_slot.early == 7 and end_slot.finish == 7;
}

test "done items are left out and hold nothing up" {
    a = root ++> Task(name="a", seq=1, estimate=4, done=True);
    b = root ++> Task(name="b", seq=2, estimate=2);
    b +>:Waits(gap=3):+> a;
    sched = plan_schedule({});
    assert [sl.item.name for sl in sched.slots] == ["b"];
    assert sched.end == 2;
}

test "a slip on the longest chain moves the finish, and slack absorbs a small one" {
    a = root ++> Task(name="a", seq=1, estimate=3);
    b = root ++> Task(name="b", seq=2, estimate=1);
    c = root ++> Task(name="c", seq=3, estimate=1);
    c +>:Waits:+> a;
    c +>:Waits:+> b;
    base = plan_schedule({});
    assert base.end == 4;
    assert plan_schedule({"b": 2}).end == 4;
    assert plan_schedule({"b": 4}).end == 6;
    assert plan_schedule({"a": 2}).end == 6;
}

test "a plan with a loop has no schedule, and the error names the loop" {
    a = root ++> Task(name="a", seq=1);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Task(name="c", seq=3);
    a +>:Waits:+> b;
    b +>:Waits:+> a;
    c +>:Waits:+> a;
    try {
        plan_schedule({});
        assert False, "no error";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}

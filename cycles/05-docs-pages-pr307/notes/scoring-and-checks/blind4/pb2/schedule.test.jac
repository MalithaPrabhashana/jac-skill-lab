test "working days skip weekends and holidays" {
    new_project("p", "2027-01-02");
    add_holiday("2027-01-05");
    cal = make_calendar();
    got = [cal.day(i).isoformat() for i in range(5)];
    assert got == [
        "2027-01-04",
        "2027-01-06",
        "2027-01-07",
        "2027-01-08",
        "2027-01-11",
    ], f"got {got}";
}

test "a chain of tasks runs back to back across a weekend" {
    new_project("p", "2027-01-06");
    a = add_task("a", 2);
    b = add_task("b", 3);
    safe_wait(b, a, 0, "");
    s = make_schedule({});
    slot = {x.it.name: x for x in s.slots};
    assert s.start_date(slot["a"]).isoformat() == "2027-01-06";
    assert s.finish_date(slot["a"]).isoformat() == "2027-01-07";
    assert s.start_date(slot["b"]).isoformat() == "2027-01-08";
    assert s.finish_date(slot["b"]).isoformat() == "2027-01-12";
    end = s.end_date();
    assert end is not None and end.isoformat() == "2027-01-12";
    assert s.finish == 5;
}

test "a gap is that many working days between finish and start" {
    new_project("p", "2027-01-04");
    pour = add_task("pour", 1);
    frame = add_task("frame", 1);
    safe_wait(frame, pour, 2, "needs 2 days to cure");
    s = make_schedule({});
    slot = {x.it.name: x for x in s.slots};
    assert s.finish_date(slot["pour"]).isoformat() == "2027-01-04";
    assert s.start_date(slot["frame"]).isoformat() == "2027-01-07";
}

test "an approval takes one day and a milestone takes none" {
    new_project("p", "2027-01-04");
    add_person("cy");
    a = add_task("a", 3);
    ok = add_approval("ok", "cy");
    m = add_milestone("m");
    after = add_task("after", 1);
    safe_wait(ok, a, 0, "");
    safe_wait(m, ok, 0, "");
    safe_wait(after, m, 0, "");
    s = make_schedule({});
    slot = {x.it.name: x for x in s.slots};
    assert s.start_date(slot["ok"]).isoformat() == "2027-01-07";
    assert s.finish_date(slot["ok"]).isoformat() == "2027-01-07";
    assert slot["m"].days == 0;
    assert s.start_date(slot["m"]).isoformat() == "2027-01-07";
    assert s.start_date(slot["after"]).isoformat() == "2027-01-08";
}

test "the longest chain is marked and a shorter branch has slack" {
    new_project("p", "2027-01-04");
    start = add_task("start", 1);
    long = add_task("long", 5);
    short = add_task("short", 2);
    finish = add_milestone("finish");
    safe_wait(long, start, 0, "");
    safe_wait(short, start, 0, "");
    safe_wait(finish, long, 0, "");
    safe_wait(finish, short, 0, "");
    s = make_schedule({});
    slot = {x.it.name: x for x in s.slots};
    assert [x.it.name for x in s.slots if x.critical()] == ["start", "long", "finish"];
    assert slot["short"].slack() == 3;
    assert s.finish == 6;
}

test "a slip on the longest chain moves the finish, one within slack does not" {
    new_project("p", "2027-01-04");
    start = add_task("start", 1);
    long = add_task("long", 5);
    short = add_task("short", 2);
    finish = add_milestone("finish");
    safe_wait(long, start, 0, "");
    safe_wait(short, start, 0, "");
    safe_wait(finish, long, 0, "");
    safe_wait(finish, short, 0, "");
    base = make_schedule({});
    (it, n) = parse_slip("long+2");
    assert it.name == "long" and n == 2;
    assert make_schedule({"long": 2}).finish - base.finish == 2;
    assert make_schedule({"short": 3}).finish - base.finish == 0;
    assert make_schedule({"short": 5}).finish - base.finish == 2;
    moved = make_schedule({"long": 2}).end_date();
    assert moved is not None and moved.isoformat() == "2027-01-13";
}

test "a slip is written ITEM+N and the item must be open" {
    new_project("p", "2027-01-04");
    add_task("a+b", 1);
    gone = add_task("gone", 1);
    mark_done(gone);
    (it, n) = parse_slip("a+b+4");
    assert it.name == "a+b" and n == 4;
    for bad in ["a+b", "nope+1", "a+b+0", "a+b+x", "gone+1", "+3"] {
        try {
            parse_slip(bad);
            assert False, f"{bad} was accepted";
        } except PlanError {}
    }
}

test "done items hold nothing up" {
    new_project("p", "2027-01-04");
    a = add_task("a", 5);
    b = add_task("b", 1);
    safe_wait(b, a, 3, "");
    mark_done(a);
    s = make_schedule({});
    assert [x.it.name for x in s.slots] == ["b"];
    assert s.start_date(s.slots[0]).isoformat() == "2027-01-04";
}

test "a plan with nothing open finishes nowhere" {
    new_project("p", "2027-01-04");
    a = add_task("a", 1);
    mark_done(a);
    s = make_schedule({});
    assert s.slots == [] and s.end_date() is None;
}

test "a plan with a loop has no schedule, and the loop is named" {
    new_project("p", "2027-01-04");
    a = add_task("a", 1);
    b = add_task("b", 1);
    add_wait(a, b, 0, "");
    add_wait(b, a, 0, "");
    try {
        make_schedule({});
        assert False, "a looped plan was scheduled";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}

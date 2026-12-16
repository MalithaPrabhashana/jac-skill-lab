def task(called: str, days: int) -> Task {
    return root ++> Task(name=called, estimate=days);
}

def items_now -> list[Item] {
    return [root --> [?:Item]];
}

def plan_from(start: str, holidays: list[str] = []) -> Plan {
    return root ++> Plan(project="t", start=start, holidays=holidays);
}

def row(s: Schedule, called: str) -> Slot {
    for slot in s.slots {
        if slot.item.name == called {
            return slot;
        }
    }
    raise PlanError(f"no slot {called}");
}

def dates(s: Schedule, called: str) -> str {
    slot = row(s, called);
    return f"{slot.start_day(s.calendar).isoformat()} {slot.finish_day(s.calendar).isoformat()}";
}

test "working days skip weekends and holidays" {
    cal = Calendar(start=date(2027, 1, 2), holidays={"2027-01-06"});
    assert cal.day(0).isoformat() == "2027-01-04";
    assert cal.day(1).isoformat() == "2027-01-05";
    assert cal.day(2).isoformat() == "2027-01-07";
    assert cal.day(4).isoformat() == "2027-01-11";
    assert not cal.is_working(date(2027, 1, 9));
}

test "a chain of tasks runs end to end over working days" {
    p = plan_from("2027-01-04");
    a = task("a", 2);
    b = task("b", 3);
    b +>:Waits:+> a;
    s = make_schedule(p, items_now(), {});
    assert dates(s, "a") == "2027-01-04 2027-01-05";
    assert dates(s, "b") == "2027-01-06 2027-01-08";
    assert s.end == 5;
    assert s.finish_day().isoformat() == "2027-01-08";
}

test "a gap is counted in working days, across a weekend and a holiday" {
    p = plan_from("2027-01-04", ["2027-01-11"]);
    a = task("a", 4);
    b = task("b", 1);
    b +>:Waits(gap=2, reason="cure"):+> a;
    s = make_schedule(p, items_now(), {});
    assert dates(s, "a") == "2027-01-04 2027-01-07";
    assert dates(s, "b") == "2027-01-13 2027-01-13";
}

test "an approval takes one day, a milestone none, and done items drop out" {
    p = plan_from("2027-01-04");
    a = task("a", 2);
    ok = root ++> Approval(name="ok");
    m = root ++> Milestone(name="m");
    old = task("old", 9);
    old.done = True;
    ok +>:Waits:+> a;
    ok +>:Waits:+> old;
    m +>:Waits:+> ok;
    s = make_schedule(p, items_now(), {});
    assert [x.item.name for x in s.slots] == ["a", "ok", "m"];
    assert dates(s, "ok") == "2027-01-06 2027-01-06";
    assert dates(s, "m") == "2027-01-06 2027-01-06";
    assert s.finish_day().isoformat() == "2027-01-06";
}

test "the longest chain has no slack and the rest do" {
    p = plan_from("2027-01-04");
    a = task("a", 1);
    long = task("long", 5);
    short = task("short", 2);
    end = root ++> Milestone(name="end");
    long +>:Waits:+> a;
    short +>:Waits:+> a;
    end +>:Waits:+> long;
    end +>:Waits:+> short;
    s = make_schedule(p, items_now(), {});
    assert [x.item.name for x in s.slots if x.critical()] == ["a", "long", "end"];
    assert row(s, "short").slack == 3;
    assert s.finish_day().isoformat() == "2027-01-11";
    assert s.end == 6;
}

test "a slip on the longest chain moves the finish, one within slack does not" {
    p = plan_from("2027-01-04");
    a = task("a", 1);
    long = task("long", 5);
    short = task("short", 2);
    long +>:Waits:+> a;
    short +>:Waits:+> a;
    base = make_schedule(p, items_now(), {});
    within = make_schedule(p, items_now(), {"short": 3});
    beyond = make_schedule(p, items_now(), {"short": 5});
    on_chain = make_schedule(p, items_now(), {"long": 2});
    assert within.end - base.end == 0;
    assert beyond.end - base.end == 2;
    assert on_chain.end - base.end == 2;
    assert [x.item.name for x in beyond.slots if x.critical()] == ["a", "short"];
}

test "a loop is refused by name, not scheduled" {
    p = plan_from("2027-01-04");
    a = task("a", 1);
    b = task("b", 1);
    c = task("c", 1);
    a +>:Waits:+> b;
    b +>:Waits:+> a;
    c +>:Waits:+> a;
    try {
        make_schedule(p, items_now(), {});
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "a waits for b waits for a" in str(e);
    }
}

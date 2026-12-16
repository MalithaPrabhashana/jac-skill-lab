def chain_plan -> Plan {
    p = Plan(project="t", start=date(2027, 1, 4));
    spec = p.add_task("spec", 2);
    design = p.add_task("design", 3);
    api = p.add_task("api", 4);
    ui = p.add_task("ui", 2);
    joined = p.add_task("join", 2);
    ok = p.add_approval("ok", None);
    ship = p.add_milestone("ship");
    docs = p.add_task("docs", 1);
    p.add_wait(design, spec, 0, "");
    p.add_wait(api, design, 1, "settle");
    p.add_wait(ui, design, 0, "");
    p.add_wait(joined, api, 0, "");
    p.add_wait(joined, ui, 0, "");
    p.add_wait(ok, joined, 0, "");
    p.add_wait(ship, ok, 0, "");
    p.add_wait(docs, spec, 0, "");
    p.add_wait(ship, docs, 0, "");
    return p;
}

def dates(line: Timeline, called: str) -> tuple[str, str] {
    for s in line.slots {
        if s.item.name == called {
            return (s.first_day(line.calendar).isoformat(), s.last_day(line.calendar).isoformat());
        }
    }
    return ("", "");
}

def slack_of(line: Timeline, called: str) -> int {
    for s in line.slots {
        if s.item.name == called {
            return s.slack();
        }
    }
    return -1;
}

def critical_names(line: Timeline) -> list[str] {
    return [s.item.name for s in line.slots if s.critical()];
}

test "working days skip weekends" {
    assert weekdays_after(date(2027, 1, 4), 0) == date(2027, 1, 4);
    assert weekdays_after(date(2027, 1, 4), 4) == date(2027, 1, 8);
    assert weekdays_after(date(2027, 1, 4), 5) == date(2027, 1, 11);
    assert weekdays_after(date(2027, 1, 2), 0) == date(2027, 1, 4);
    assert weekdays_after(date(2027, 1, 8), 1) == date(2027, 1, 11);
    assert weekdays_after(date(2027, 1, 4), 52 * 5) == date(2028, 1, 3);
}

test "working days skip holidays, and a weekend start begins on Monday" {
    cal = Calendar(start=date(2027, 1, 2), holidays=[date(2027, 1, 5), date(2027, 1, 9)]);
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 6);
    assert cal.day(4) == date(2027, 1, 11);
    first_off = Calendar(start=date(2027, 1, 4), holidays=[date(2027, 1, 4)]);
    assert first_off.day(0) == date(2027, 1, 5);
    two = Calendar(start=date(2027, 1, 4), holidays=[date(2027, 1, 6), date(2027, 1, 5)]);
    assert two.day(1) == date(2027, 1, 7);
}

test "earliest dates follow estimates, gaps and the calendar" {
    line = schedule(chain_plan(), {});
    assert dates(line, "spec") == ("2027-01-04", "2027-01-05");
    assert dates(line, "design") == ("2027-01-06", "2027-01-08");
    assert dates(line, "api") == ("2027-01-12", "2027-01-15");
    assert dates(line, "ui") == ("2027-01-11", "2027-01-12");
    assert dates(line, "join") == ("2027-01-18", "2027-01-19");
    assert dates(line, "ok") == ("2027-01-20", "2027-01-20");
    assert dates(line, "ship") == ("2027-01-20", "2027-01-20");
    assert dates(line, "docs") == ("2027-01-06", "2027-01-06");
    assert line.end == 13;
    assert line.finish() == date(2027, 1, 20);
}

test "the longest chain has no slack, and the rest have room" {
    line = schedule(chain_plan(), {});
    assert critical_names(line) == ["spec", "design", "api", "join", "ok", "ship"], str(
        critical_names(line)
    );
    assert slack_of(line, "ui") == 3;
    assert slack_of(line, "docs") == 10;
}

test "a holiday pushes the finish back a working day" {
    p = chain_plan();
    p.add_holiday(date(2027, 1, 18));
    line = schedule(p, {});
    assert dates(line, "join") == ("2027-01-19", "2027-01-20");
    assert line.finish() == date(2027, 1, 21);
    assert line.end == 13;
}

test "done items are behind us: what waits for them starts at once" {
    p = chain_plan();
    p.mark_done(p.item("spec"));
    p.mark_done(p.item("design"));
    line = schedule(p, {});
    assert [s.item.name for s in line.slots if s.item.name in ["spec", "design"]] == [];
    assert dates(line, "api") == ("2027-01-04", "2027-01-07");
    assert line.finish() == date(2027, 1, 12);
}

test "slipping an item on the longest chain moves the finish by as much" {
    p = chain_plan();
    before = schedule(p, {});
    after = schedule(p, {"api": 2});
    assert after.end - before.end == 2;
    assert after.finish() == date(2027, 1, 22);
    assert dates(after, "api") == ("2027-01-12", "2027-01-19");
}

test "slipping an item with slack moves the finish only past its slack" {
    p = chain_plan();
    before = schedule(p, {});
    assert schedule(p, {"ui": 3}).end == before.end;
    assert schedule(p, {"ui": 4}).end == before.end + 1;
    assert "ui" in critical_names(schedule(p, {"ui": 3}));
}

test "a plan with nothing open has nothing to schedule" {
    p = Plan(project="t", start=date(2027, 1, 4));
    a = p.add_task("a", 3);
    p.mark_done(a);
    line = schedule(p, {});
    assert line.slots == [] and line.finish() is None;
}

test "a plan with a loop is refused, and the loop is named" {
    p = chain_plan();
    p.add_wait(p.item("spec"), p.item("ship"), 0, "");
    try {
        schedule(p, {});
        assert False, "a looped plan was scheduled";
    } except PlanError as e {
        assert str(e)
            == "the plan cannot be scheduled while it has a loop: 'api' waits for 'design', which "
                "waits for 'spec', which waits for 'ship', which waits for 'ok', which waits for "
                "'join', which waits for 'api'", str(e);
    }
}

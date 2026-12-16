def begin_plan(start: date, holidays: list[date] = []) -> Project {
    return root ++> Project(name="t", start=start, holidays=holidays);
}

def task(called: str, days: int) -> Task {
    return root ++> Task(name=called, estimate=days);
}

def needs(waiter: Item, target: Item, gap: int = 0) {
    waiter +>:WaitsFor(gap=gap):+> target;
}

def slot_of(plan: Schedule, called: str) -> Slot {
    for slot in plan.slots {
        if slot.item.name == called {
            return slot;
        }
    }
    raise KeyError(called);
}

def nothing -> dict[str, int] {
    empty: dict[str, int] = {};
    return empty;
}

test "the calendar skips weekends and holidays" {
    cal = Calendar(start=date(2027, 1, 1), holidays={date(2027, 1, 5)});
    assert cal.day(0) == date(2027, 1, 1);
    assert cal.day(1) == date(2027, 1, 4);
    assert cal.day(2) == date(2027, 1, 6);
    assert cal.day(6) == date(2027, 1, 12);
}

test "a project starting on a weekend starts on the Monday" {
    cal = Calendar(start=date(2027, 1, 2));
    assert cal.day(0) == date(2027, 1, 4);
}

test "a chain of tasks runs one after another, over a weekend" {
    begin_plan(date(2027, 1, 4));
    a = task("a", 3);
    b = task("b", 4);
    needs(b, a);
    plan = make_schedule(nothing());
    assert plan.start_date(slot_of(plan, "a")) == date(2027, 1, 4);
    assert plan.finish_date(slot_of(plan, "a")) == date(2027, 1, 6);
    assert plan.start_date(slot_of(plan, "b")) == date(2027, 1, 7);
    assert plan.finish_date(slot_of(plan, "b")) == date(2027, 1, 12);
    assert plan.finish == 7 and plan.finish_day() == date(2027, 1, 12);
}

test "a gap leaves working days between two items" {
    begin_plan(date(2027, 1, 4));
    pour = task("pour", 1);
    frame = task("frame", 1);
    needs(frame, pour, 2);
    plan = make_schedule(nothing());
    assert plan.start_date(slot_of(plan, "frame")) == date(2027, 1, 7);
}

test "holidays push the dates back" {
    begin_plan(date(2027, 1, 4), [date(2027, 1, 5), date(2027, 1, 6)]);
    task("a", 2);
    plan = make_schedule(nothing());
    assert plan.finish_date(slot_of(plan, "a")) == date(2027, 1, 7);
}

test "an approval takes one day and a milestone none" {
    begin_plan(date(2027, 1, 4));
    a = task("a", 2);
    ok = root ++> Approval(name="ok");
    m = root ++> Milestone(name="m");
    after = task("after", 1);
    needs(ok, a);
    needs(m, ok);
    needs(after, m);
    plan = make_schedule(nothing());
    assert plan.start_date(slot_of(plan, "ok")) == date(2027, 1, 6);
    assert plan.finish_date(slot_of(plan, "ok")) == date(2027, 1, 6);
    assert plan.finish_date(slot_of(plan, "m")) == date(2027, 1, 6);
    assert plan.start_date(slot_of(plan, "after")) == date(2027, 1, 7);
    assert plan.finish == 4;
}

test "the longest chain has no slack, a shorter branch has some" {
    begin_plan(date(2027, 1, 4));
    start = task("start", 1);
    long_one = task("long", 5);
    short_one = task("short", 2);
    end = root ++> Milestone(name="end");
    needs(long_one, start);
    needs(short_one, start);
    needs(end, long_one);
    needs(end, short_one);
    plan = make_schedule(nothing());
    assert slot_of(plan, "start").critical();
    assert slot_of(plan, "long").critical();
    assert slot_of(plan, "end").critical();
    assert not slot_of(plan, "short").critical();
    assert slot_of(plan, "short").slack() == 3;
}

test "a slip on the longest chain moves the finish by the same days" {
    begin_plan(date(2027, 1, 4));
    a = task("a", 2);
    b = task("b", 3);
    side = task("side", 1);
    needs(b, a);
    needs(b, side);
    base = make_schedule(nothing());
    slipped = make_schedule({"a": 4});
    assert slipped.finish - base.finish == 4;
    assert slipped.finish_day() == date(2027, 1, 14);
}

test "a slip within the slack does not move the finish, past it moves it by the rest" {
    begin_plan(date(2027, 1, 4));
    a = task("a", 5);
    side = task("side", 2);
    b = task("b", 1);
    needs(b, a);
    needs(b, side);
    base = make_schedule(nothing());
    assert make_schedule({"side": 3}).finish == base.finish;
    assert make_schedule({"side": 5}).finish - base.finish == 2;
}

test "done items are left out and hold nothing up" {
    begin_plan(date(2027, 1, 4));
    a = task("a", 10);
    b = task("b", 2);
    needs(b, a);
    a.done = True;
    plan = make_schedule(nothing());
    assert [s.item.name for s in plan.slots] == ["b"];
    assert plan.start_date(slot_of(plan, "b")) == date(2027, 1, 4);
}

test "a plan with a loop has no schedule, and the loop is named" {
    begin_plan(date(2027, 1, 4));
    a = task("a", 1);
    b = task("b", 1);
    needs(a, b);
    needs(b, a);
    try {
        make_schedule(nothing());
        assert False, "a loop was scheduled";
    } except PlanError as err {
        assert "a -> b -> a" in str(err), str(err);
    }
}

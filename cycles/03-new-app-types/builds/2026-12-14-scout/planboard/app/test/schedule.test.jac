glob plan: Plan = Plan(path="diamond.json", project="Diamond", start=date(2027, 1, 4));

with entry {
    plan.add_person("cy");
    plan.add_task("spec", 2);
    plan.add_task("design", 3);
    plan.add_task("api", 4);
    plan.add_task("ui", 2);
    plan.add_task("build", 5);
    plan.add_approval("review", "cy");
    plan.add_milestone("launch");
    plan.add_wait("design", "spec", 0, "");
    plan.add_wait("api", "design", 0, "");
    plan.add_wait("ui", "design", 1, "needs a day to settle");
    plan.add_wait("build", "api", 0, "");
    plan.add_wait("build", "ui", 0, "");
    plan.add_wait("review", "build", 0, "");
    plan.add_wait("launch", "review", 0, "");
    plan.add_wait("launch", "build", 0, "");
    plan.mark_done("spec", True);
}

test "working days skip weekends and holidays" {
    cal = Calendar(start=date(2027, 1, 2), holidays={date(2027, 1, 6)});
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 5);
    assert cal.day(2) == date(2027, 1, 7);
    assert cal.day(4) == date(2027, 1, 11);
    assert cal.day(9) == date(2027, 1, 18);
    assert not cal.is_working(date(2027, 1, 9));
    assert cal.is_working(date(2027, 1, 8));
}

test "the schedule gives earliest dates with gaps and the longest chain" {
    timeline = build_timeline(plan, {});
    cal = timeline.calendar;
    got = {
        s.item.name: (
            cal.day(s.start_index()).isoformat(),
            cal.day(s.finish_index()).isoformat(),
            s.slack,
        )
        for s in timeline.slots
    };
    assert got == {
        "design": ("2027-01-04", "2027-01-06", 0),
        "api": ("2027-01-07", "2027-01-12", 0),
        "ui": ("2027-01-08", "2027-01-11", 1),
        "build": ("2027-01-13", "2027-01-19", 0),
        "review": ("2027-01-20", "2027-01-20", 0),
        "launch": ("2027-01-20", "2027-01-20", 0),
    }, str(got);
    assert [s.item.name for s in timeline.slots] == [
        "design",
        "api",
        "ui",
        "build",
        "review",
        "launch",
    ];
    assert [s.item.name for s in timeline.critical()] == [
        "design",
        "api",
        "build",
        "review",
        "launch",
    ];
    assert cal.day(timeline.finish_index()) == date(2027, 1, 20);
}

test "done items are left out and hold nothing up" {
    timeline = build_timeline(plan, {});
    assert "spec" not in [s.item.name for s in timeline.slots];
    plan.mark_done("design", True);
    timeline = build_timeline(plan, {});
    starts = {s.item.name: s.early_start for s in timeline.slots};
    assert starts["api"] == 0 and starts["ui"] == 0, str(starts);
}

test "a holiday pushes everything after it" {
    plan.add_holiday(date(2027, 1, 13));
    timeline = build_timeline(plan, {});
    assert timeline.calendar.day(timeline.finish_index()) == date(2027, 1, 21);
}

test "what if: slipping into slack moves nothing, past it moves the finish" {
    base = build_timeline(plan, {}).finish_index();
    assert build_timeline(plan, {"ui": 1}).finish_index() == base;
    assert build_timeline(plan, {"ui": 3}).finish_index() == base + 2;
    assert build_timeline(plan, {"design": 2}).finish_index() == base + 2;
    assert build_timeline(plan, {"review": 4}).finish_index() == base + 4;
    slipped = build_timeline(plan, {"ui": 1});
    assert [s.slack for s in slipped.slots if s.item.name == "ui"] == [0];
}

test "a gap after a task is counted in working days" {
    p = Plan(path="gap.json", project="Gap", start=date(2027, 1, 7));
    p.add_task("pour", 1);
    p.add_task("build", 1);
    p.add_wait("build", "pour", 2, "needs 2 days to cure");
    timeline = build_timeline(p, {});
    cal = timeline.calendar;
    days = {s.item.name: cal.day(s.start_index()) for s in timeline.slots};
    assert days["pour"] == date(2027, 1, 7);
    assert days["build"] == date(2027, 1, 12);
}

test "a milestone is reached when the last thing it waits for finishes" {
    p = Plan(path="m.json", project="M", start=date(2027, 1, 4));
    p.add_milestone("kickoff");
    p.add_task("work", 2);
    p.add_milestone("done");
    p.add_wait("work", "kickoff", 0, "");
    p.add_wait("done", "work", 0, "");
    p.add_milestone("free");
    p.add_task("other", 1);
    p.add_wait("free", "other", 0, "");
    timeline = build_timeline(p, {});
    cal = timeline.calendar;
    reached = {s.item.name: cal.day(s.finish_index()) for s in timeline.slots};
    assert reached["work"] == date(2027, 1, 5);
    assert reached["done"] == date(2027, 1, 5);
    assert "kickoff" not in reached;
    assert cal.day(timeline.finish_index()) == date(2027, 1, 5);
    assert [s.slack for s in timeline.slots if s.item.name == "free"] == [1];
}

test "a plan with a loop is refused, not scheduled for ever" {
    p = Plan(path="loop.json", project="L", start=date(2027, 1, 4));
    p.add_task("a", 1);
    p.add_task("b", 1);
    p.add_wait("a", "b", 0, "");
    p.add_wait("b", "a", 0, "");
    try {
        build_timeline(p, {});
        assert False, "a loop was scheduled";
    } except PlanError as refused {
        assert "a -> b -> a" in str(refused), str(refused);
    }
}

test "a plan with everything done has nothing to schedule" {
    p = Plan(path="done.json", project="D", start=date(2027, 1, 4));
    p.add_task("a", 1);
    p.mark_done("a", True);
    assert build_timeline(p, {}).slots == [];
}

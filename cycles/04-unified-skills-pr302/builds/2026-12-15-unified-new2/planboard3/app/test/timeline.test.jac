import json;

glob DIAMOND: str = """
{"project": "p", "start": "2027-01-04", "people": ["ann"],
 "items": [
  {"name": "a", "kind": "task", "estimate": 2},
  {"name": "b", "kind": "task", "estimate": 3, "waits": [{"for": "a"}]},
  {"name": "c", "kind": "task", "estimate": 1, "waits": [{"for": "a", "gap": 1}]},
  {"name": "d", "kind": "task", "estimate": 4, "waits": [{"for": "b"}, {"for": "c"}]},
  {"name": "ok", "kind": "approval", "approver": "ann", "waits": [{"for": "d"}]},
  {"name": "m", "kind": "milestone", "waits": [{"for": "ok"}, {"for": "a"}]}
 ]}
""";

def load(text: str) {
    load_data(json.loads(text));
}

def dates(plan: Timeline) -> dict[str, str] {
    return {
        s.item.name: f"{plan.start_day(s).isoformat()} {plan.finish_day(s).isoformat()} {s.slack}"
        for s in plan.slots
    };
}

test "earliest dates follow estimates, gaps and weekends" {
    load(DIAMOND);
    plan = schedule({});
    assert dates(plan) == {
        "a": "2027-01-04 2027-01-05 0",
        "b": "2027-01-06 2027-01-08 0",
        "c": "2027-01-07 2027-01-07 1",
        "d": "2027-01-11 2027-01-14 0",
        "ok": "2027-01-15 2027-01-15 0",
        "m": "2027-01-15 2027-01-15 0",
    };
    assert plan.end == 10;
    assert plan.end_day().isoformat() == "2027-01-15";
    assert [s.item.name for s in plan.critical()] == ["a", "b", "d", "ok", "m"];
}

test "a holiday is not a working day" {
    load(DIAMOND);
    project().holidays.append("2027-01-12");
    plan = schedule({});
    assert dates(plan)["d"] == "2027-01-11 2027-01-15 0";
    assert plan.end_day().isoformat() == "2027-01-18";
}

test "a start on a weekend begins on the next working day" {
    load(
        '{"project": "p", "start": "2027-01-02", "items": [{"name": "t", "kind": "task", '
        '"estimate": 1}]}',
    );
    plan = schedule({});
    assert dates(plan)["t"] == "2027-01-04 2027-01-04 0";
}

test "what if an item on the longest chain takes longer" {
    load(DIAMOND);
    before = schedule({});
    after = schedule({"b": 2});
    assert after.end - before.end == 2;
    assert after.end_day().isoformat() == "2027-01-19";
    assert dates(after)["c"] == "2027-01-07 2027-01-07 3";
}

test "what if an item with slack takes longer" {
    load(DIAMOND);
    before = schedule({});
    assert schedule({"c": 1}).end == before.end;
    assert schedule({"c": 3}).end - before.end == 2;
}

test "done items are left out and hold nothing up" {
    load(DIAMOND);
    find_item("a").done = True;
    find_item("b").done = True;
    plan = schedule({});
    assert [s.item.name for s in plan.slots] == ["c", "d", "ok", "m"];
    assert dates(plan)["c"] == "2027-01-04 2027-01-04 0";
    assert plan.end_day().isoformat() == "2027-01-11";
}

test "a gap after the last item moves a milestone" {
    load(
        '{"project": "p", "start": "2027-01-04", "items": [{"name": "t", "kind": "task", '
        '"estimate": 2}, {"name": "m", "kind": "milestone", "waits": [{"for": "t", "gap": 2}]}]}',
    );
    plan = schedule({});
    assert dates(plan)["m"] == "2027-01-07 2027-01-07 0";
    assert plan.end == 4;
}

test "a plan with every item done has nothing to schedule" {
    load(
        '{"project": "p", "start": "2027-01-04", "items": [{"name": "t", "kind": "task", '
        '"estimate": 2, "done": true}]}',
    );
    plan = schedule({});
    assert plan.slots == [];
    assert plan.end == 0;
}

test "a plan with a loop has no schedule, and says which loop" {
    load(
        '{"project": "p", "start": "2027-01-04", "items": [{"name": "a", "kind": "task", '
        '"estimate": 1, "waits": [{"for": "b"}]}, {"name": "b", "kind": "task", "estimate": 1, '
        '"waits": [{"for": "a"}]}]}',
    );
    try {
        schedule({});
        assert False, "no error";
    } except PlanError as e {
        assert "a -> b -> a" in str(e);
    }
}

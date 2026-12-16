import json;

def plan_of(text: str) -> Loaded {
    return load_data(json.loads(text));
}

def names_of(found: list[Reached]) -> list[str] {
    return [f"{r.item.name}:{r.steps}" for r in found];
}

glob DIAMOND: str = """
{"project": "p", "start": "2027-01-04", "people": ["ann"],
 "items": [
  {"name": "a", "kind": "task", "estimate": 2, "lead": "ann"},
  {"name": "b", "kind": "task", "estimate": 3, "waits": [{"for": "a"}]},
  {"name": "c", "kind": "task", "estimate": 1, "lead": "ann", "waits": [{"for": "a", "gap": 1}]},
  {"name": "d", "kind": "task", "estimate": 4, "waits": [{"for": "b"}, {"for": "c"}]},
  {"name": "ok", "kind": "approval", "approver": "ann", "waits": [{"for": "d"}]},
  {"name": "m", "kind": "milestone", "waits": [{"for": "ok"}, {"for": "a"}]}
 ]}
""";

test "blocked-by lists everything behind an item, nearest first, each once" {
    plan_of(DIAMOND);
    assert names_of(blocked_by(find_item("m"))) == ["ok:1", "a:1", "d:2", "b:3", "c:3"];
    assert names_of(blocked_by(find_item("d"))) == ["b:1", "c:1", "a:2"];
    assert blocked_by(find_item("a")) == [];
}

test "impact lists everything ahead of an item, however far, each once" {
    plan_of(DIAMOND);
    assert names_of(impact_of(find_item("a"))) == ["b:1", "c:1", "m:1", "d:2", "ok:3"];
    assert names_of(impact_of(find_item("ok"))) == ["m:1"];
    assert impact_of(find_item("m")) == [];
}

test "many paths between two items never list an item twice" {
    items_text: list[str] = ['{"name": "start", "kind": "task", "estimate": 1}'];
    previous = ["start"];
    for layer in range(6) {
        current: list[str] = [];
        for col in range(4) {
            name = f"n{layer}_{col}";
            waits = ", ".join([f'{{"for": "{p}"}}' for p in previous]);
            items_text.append(
                f'{{"name": "{name}", "kind": "task", "estimate": 1, "waits": [{waits}]}}'
            );
            current.append(name);
        }
        previous = current;
    }
    sink_waits = ", ".join([f'{{"for": "{p}"}}' for p in previous]);
    items_text.append(f'{{"name": "end", "kind": "milestone", "waits": [{sink_waits}]}}');
    plan_of('{"project": "grid", "start": "2027-01-04", "items": [' + ", ".join(items_text) + "]}");
    behind = blocked_by(find_item("end"));
    assert len(behind) == 25;
    assert len({r.item.name for r in behind}) == 25;
    assert behind[-1].item.name == "start" and behind[-1].steps == 7;
    ahead = impact_of(find_item("start"));
    assert len(ahead) == 25;
    assert ahead[-1].item.name == "end";
}

test "ready is the open items whose every wait is done" {
    plan_of(DIAMOND);
    assert [i.name for i in ready_items()] == ["a"];
    find_item("a").done = True;
    assert [i.name for i in ready_items()] == ["b", "c"];
    find_item("b").done = True;
    find_item("c").done = True;
    find_item("d").done = True;
    assert [i.name for i in ready_items()] == ["ok"];
    assert not is_done(find_item("m"));
    find_item("ok").done = True;
    assert is_done(find_item("m"));
    assert ready_items() == [];
}

test "unowned finds the nearest open task with no lead and stops there" {
    plan_of(DIAMOND);
    found = unowned_behind(find_item("m"));
    assert found is not None;
    assert found.item.name == "d" and found.steps == 2;
    found_d = unowned_behind(find_item("d"));
    assert found_d is not None and found_d.item.name == "b" and found_d.steps == 1;
    assert unowned_behind(find_item("c")) is None;
    find_item("b").done = True;
    assert unowned_behind(find_item("d")) is None;
}

test "unowned never names the item it starts from" {
    plan_of(
        '{"project": "p", "start": "2027-01-04", "items": [{"name": "x", "kind": "task", '
        '"estimate": 1}]}',
    );
    assert unowned_behind(find_item("x")) is None;
}

test "a wait that would close a loop is named, at any distance" {
    plan_of(DIAMOND);
    assert [i.name for i in loop_if_waits(find_item("a"), find_item("m"))] == ["a", "m", "a"];
    assert [i.name for i in loop_if_waits(find_item("a"), find_item("ok"))] == [
        "a",
        "ok",
        "d",
        "b",
        "a",
    ];
    assert [i.name for i in loop_if_waits(find_item("b"), find_item("b"))] == ["b", "b"];
    assert loop_if_waits(find_item("m"), find_item("b")) == [];
    assert loop_if_waits(find_item("c"), find_item("b")) == [];
}

glob LOOPED: str = """
{"project": "p", "start": "2027-01-04",
 "items": [
  {"name": "a", "kind": "task", "estimate": 1, "waits": [{"for": "c"}]},
  {"name": "b", "kind": "task", "estimate": 1, "waits": [{"for": "a"}]},
  {"name": "c", "kind": "task", "estimate": 1, "waits": [{"for": "b"}, {"for": "x"}]},
  {"name": "x", "kind": "task", "estimate": 1},
  {"name": "m", "kind": "milestone", "waits": [{"for": "m2"}]},
  {"name": "m2", "kind": "milestone", "waits": [{"for": "m"}]},
  {"name": "s", "kind": "task", "estimate": 1, "waits": [{"for": "s"}]},
  {"name": "after", "kind": "task", "estimate": 1, "waits": [{"for": "a"}]}
 ]}
""";

test "every loop in a plan is found once" {
    plan_of(LOOPED);
    assert [loop_text(c) for c in loops()] == ["a -> c -> b -> a", "m -> m2 -> m", "s -> s"];
    assert cycle_through(find_item("x")) == [];
    assert cycle_through(find_item("after")) == [];
}

test "chains finish on a plan with loops" {
    plan_of(LOOPED);
    assert names_of(blocked_by(find_item("a"))) == ["c:1", "b:2", "x:2"];
    assert names_of(impact_of(find_item("a"))) == ["b:1", "after:1", "c:2"];
    assert names_of(blocked_by(find_item("s"))) == [];
    assert not is_done(find_item("m"));
    assert [i.name for i in ready_items()] == ["x"];
    found = unowned_behind(find_item("after"));
    assert found is not None and found.item.name == "a";
}

test "a plan with no loops has none" {
    plan_of(DIAMOND);
    assert loops() == [];
}

def item_spec(called: str, kind: str, waits: list[str]) -> dict[str, any] {
    spec: dict[str, any] = {
        "name": called,
        "kind": kind,
        "waits_for": [{"item": w} for w in waits],
    };
    if kind == "task" {
        spec["estimate"] = 1;
    }
    return spec;
}

def graph_of(edges: dict[str, list[str]]) -> Plan {
    items: list[any] = [item_spec(n, "task", w) for (n, w) in edges.items()];
    data: dict[str, any] = {"project": "p", "start": "2027-01-04", "people": [], "items": items};
    return plan_from(data).plan;
}

def named(plan: Plan, called: str) -> Item {
    return [i for i in items_of(plan) if i.name == called][0];
}

def pairs(found: list[Step]) -> list[tuple[str, int]] {
    return [(s.item.name, s.steps) for s in found];
}

test "blocked-by lists every item back, nearest first, each once" {
    plan = graph_of({
        "r": [],
        "a": ["r"],
        "b": ["a"],
        "c": ["a"],
        "d": ["b", "c"],
        "e": ["d", "a"],
    });
    assert pairs(blockers(named(plan, "e"))) == [("a", 1), ("d", 1), ("b", 2), ("c", 2), ("r", 2)];
    assert pairs(blockers(named(plan, "d"))) == [("b", 1), ("c", 1), ("a", 2), ("r", 3)];
    assert blockers(named(plan, "r")) == [];
}

test "impact lists everything forward, each once, at its nearest distance" {
    plan = graph_of({"a": [], "b": ["a"], "c": ["a"], "d": ["b", "c"], "e": ["d", "a"]});
    assert pairs(impacted(named(plan, "a"))) == [("b", 1), ("c", 1), ("e", 1), ("d", 2)];
    assert pairs(impacted(named(plan, "d"))) == [("e", 1)];
}

test "many paths between two items never list an item twice" {
    edges: dict[str, list[str]] = {"s": []};
    for n in range(1, 30) {
        edges[f"x{n}"] = ["s"] + ([f"x{n - 1}"] if n > 1 else []);
    }
    plan = graph_of(edges);
    found = blockers(named(plan, "x29"));
    names = [s.item.name for s in found];
    assert len(names) == len(set(names)) == 29;
    assert found[0].steps == 1;
    assert len(impacted(named(plan, "s"))) == 29;
}

test "impact leaves out items that are done" {
    plan = graph_of({"a": [], "b": ["a"], "c": ["b"]});
    named(plan, "c").done = True;
    assert pairs(impacted(named(plan, "a"))) == [("b", 1)];
}

test "ready lists the open items whose waits are all done" {
    plan = graph_of({"a": [], "b": ["a"], "c": ["a"], "d": ["b", "c"]});
    assert [i.name for i in ready_items(plan)] == ["a"];
    named(plan, "a").done = True;
    assert [i.name for i in ready_items(plan)] == ["b", "c"];
    named(plan, "b").done = True;
    assert [i.name for i in ready_items(plan)] == ["c"];
}

test "a milestone is done once everything it waits for is done, and is never ready" {
    data: dict[str, any] = {
        "project": "p",
        "start": "2027-01-04",
        "items": [
            item_spec("a", "task", []),
            item_spec("m", "milestone", ["a"]),
            item_spec("b", "task", ["m"]),
        ],
    };
    plan = plan_from(data).plan;
    assert not is_done(named(plan, "m"));
    assert [i.name for i in ready_items(plan)] == ["a"];
    named(plan, "a").done = True;
    assert is_done(named(plan, "m"));
    assert [i.name for i in ready_items(plan)] == ["b"];
}

test "unowned finds the nearest open item with no lead and stops there" {
    data: dict[str, any] = {
        "project": "p",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [
            {"name": "far", "kind": "task", "estimate": 1},
            {"name": "near", "kind": "task", "estimate": 1, "waits_for": [{"item": "far"}]},
            {
                "name": "led",
                "kind": "task",
                "estimate": 1,
                "lead": "ann",
                "waits_for": [{"item": "near"}],
            },
            {"name": "gate", "kind": "milestone", "waits_for": [{"item": "led"}]},
            {
                "name": "top",
                "kind": "task",
                "estimate": 1,
                "lead": "ann",
                "waits_for": [{"item": "gate"}],
            },
        ],
    };
    plan = plan_from(data).plan;
    found = unowned_before(named(plan, "top"));
    assert found is not None;
    assert found.item.name == "near" and found.steps == 3;
    named(plan, "near").done = True;
    deeper = unowned_before(named(plan, "top"));
    assert deeper is not None and deeper.item.name == "far" and deeper.steps == 4;
    named(plan, "far").done = True;
    assert unowned_before(named(plan, "top")) is None;
}

test "an approval's approver counts as its lead for unowned" {
    data: dict[str, any] = {
        "project": "p",
        "start": "2027-01-04",
        "people": ["cy"],
        "items": [
            {"name": "ok", "kind": "approval", "approver": "cy"},
            {"name": "t", "kind": "task", "estimate": 1, "waits_for": [{"item": "ok"}]},
        ],
    };
    plan = plan_from(data).plan;
    assert unowned_before(named(plan, "t")) is None;
}

test "path_between follows waits and finds none where there is none" {
    plan = graph_of({"a": [], "b": ["a"], "c": ["b"]});
    assert [i.name for i in path_between(named(plan, "c"), named(plan, "a"))] == ["c", "b", "a"];
    assert path_between(named(plan, "a"), named(plan, "c")) == [];
}

test "loops are found and named, one per tangle" {
    plan = graph_of({"a": ["c"], "b": ["a"], "c": ["b"], "d": ["c"], "s": ["s"], "x": []});
    found = [loop_text(l) for l in loops(plan)];
    assert found == ["a -> c -> b -> a", "s -> s"];
    assert loops(graph_of({"a": [], "b": ["a"]})) == [];
}

test "chain questions finish on a plan with loops" {
    plan = graph_of({"a": ["c"], "b": ["a"], "c": ["b"], "d": ["c"], "e": ["e", "d"]});
    assert pairs(blockers(named(plan, "d"))) == [("c", 1), ("b", 2), ("a", 3)];
    assert pairs(impacted(named(plan, "a"))) == [("b", 1), ("c", 2), ("d", 3), ("e", 4)];
    assert [i.name for i in ready_items(plan)] == [];
    found = unowned_before(named(plan, "e"));
    assert found is not None and found.item.name == "d";
}

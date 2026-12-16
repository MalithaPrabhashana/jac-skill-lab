def good -> dict[str, any] {
    return {
        "project": "p",
        "start": "2027-01-04",
        "holidays": [],
        "people": ["ann"],
        "teams": [{"name": "eng", "members": ["ann"]}],
        "items": [
            {
                "name": "a",
                "kind": "task",
                "estimate": 1,
                "done": False,
                "lead": "ann",
                "helpers": [],
                "approver": None,
                "waits_for": [],
            },
            {
                "name": "ok",
                "kind": "approval",
                "estimate": None,
                "done": False,
                "lead": None,
                "helpers": [],
                "approver": "ann",
                "waits_for": [{"item": "a", "gap": 0, "reason": ""}],
            },
            {
                "name": "m",
                "kind": "milestone",
                "estimate": None,
                "done": False,
                "lead": None,
                "helpers": [],
                "approver": None,
                "waits_for": [{"item": "ok", "gap": 0, "reason": ""}],
            },
        ],
    };
}

def texts(raw: dict[str, any]) -> list[str] {
    return [p.text for p in audit_plan(raw)];
}

def with_item(rec: dict[str, any]) -> dict[str, any] {
    raw = good();
    items: list[any] = raw["items"];
    items.append(rec);
    return raw;
}

test "a sound plan has no problems" {
    assert texts(good()) == [];
}

test "every loop is reported once and named" {
    raw = good();
    items: list[any] = raw["items"];
    items.append({"name": "x", "kind": "task", "estimate": 1, "waits_for": [{"item": "y"}]});
    items.append({"name": "y", "kind": "task", "estimate": 1, "waits_for": [{"item": "z"}]});
    items.append({
        "name": "z",
        "kind": "task",
        "estimate": 1,
        "waits_for": [{"item": "x"}, {"item": "y"}],
    });
    items.append({"name": "s", "kind": "task", "estimate": 1, "waits_for": [{"item": "s"}]});
    found = texts(raw);
    loops = [t for t in found if t.startswith("loop:")];
    assert len(loops) == 2, str(found);
    assert "loop: s -> s (each waits for the next)" in loops;
    assert "loop: x -> y -> z -> x (each waits for the next)" in loops;
}

test "approvals with no approver or with an estimate" {
    found = texts(with_item({"name": "ap", "kind": "approval", "estimate": 2}));
    assert "approval 'ap' has no approver" in found, str(found);
    assert "approval 'ap' has an estimate; an approval always takes 1 working day" in found;
}

test "milestones with people" {
    found = texts(with_item({"name": "ms", "kind": "milestone", "lead": "ann"}));
    assert "milestone 'ms' has people on it; nobody is assigned to a milestone" in found, str(
        found
    );
    found = texts(with_item({"name": "ms", "kind": "milestone", "helpers": ["ann"]}));
    assert "milestone 'ms' has people on it; nobody is assigned to a milestone" in found;
}

test "names that do not exist block every other command" {
    raw = with_item({
        "name": "t",
        "kind": "task",
        "estimate": 1,
        "lead": "zed",
        "helpers": ["yan"],
        "waits_for": [{"item": "nowhere"}],
    });
    team: dict[str, any] = raw["teams"][0];
    members: list[any] = team["members"];
    members.append("ghost");
    bad = [p.text for p in blocking_problems(raw)];
    assert "the lead of 't' is 'zed', and there is no person named 'zed'" in bad, str(bad);
    assert "'t' has the helper 'yan', and there is no person named 'yan'" in bad;
    assert "'t' waits for 'nowhere', and there is no item named 'nowhere'" in bad;
    assert "team 'eng' has the member 'ghost', and there is no person named 'ghost'" in bad;
}

test "kinds, loops and misuse alone do not block" {
    raw = with_item({
        "name": "ap",
        "kind": "approval",
        "estimate": 2,
        "waits_for": [{"item": "ap"}],
    });
    assert texts(raw) != [];
    assert blocking_problems(raw) == [];
}

test "malformed entries are reported, not crashed on" {
    raw: dict[str, any] = {
        "project": 3,
        "start": "2027-13-01",
        "people": "ann",
        "items": [
            7,
            {"kind": "task"},
            {"name": "q", "kind": "epic"},
            {
                "name": "r",
                "kind": "task",
                "estimate": "x",
                "done": "no",
                "waits_for": [3, {"gap": 1}],
            },
        ],
    };
    found = texts(raw);
    assert len(found) >= 8, str(found);
    assert "item 'q' has the kind \"epic\"; an item is a task, an approval or a milestone" in found;
}

test "a tangle of loops is reported once, with everything caught in it" {
    raw = good();
    items: list[any] = raw["items"];
    items.append({"name": "p", "kind": "task", "estimate": 1, "waits_for": [{"item": "q"}]});
    items.append({
        "name": "q",
        "kind": "task",
        "estimate": 1,
        "waits_for": [{"item": "p"}, {"item": "r"}],
    });
    items.append({"name": "r", "kind": "task", "estimate": 1, "waits_for": [{"item": "s"}]});
    items.append({
        "name": "s",
        "kind": "task",
        "estimate": 1,
        "waits_for": [{"item": "q"}, {"item": "a"}],
    });
    found = [t for t in texts(raw) if t.startswith("loop:")];
    assert found == ["loop: p -> q -> p (each waits for the next); also caught in it: r, s"], str(
        found
    );
}

test "a long loop is found without walking every path" {
    raw = good();
    items: list[any] = raw["items"];
    for i in range(2000) {
        items.append({
            "name": f"n{i:04d}",
            "kind": "milestone",
            "waits_for": [{"item": f"n{(i + 1) % 2000:04d}"}],
        });
    }
    found = [t for t in texts(raw) if t.startswith("loop:")];
    assert len(found) == 1 and found[0].startswith("loop: n0000 -> n0001 -> n0002"), str(
        found
    )[:200];
}

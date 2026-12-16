glob DIAMOND: str = """
{"project": {"name": "Diamond", "start": "2027-01-04"},
 "people": ["ann", "bob"],
 "items": [
  {"name": "a", "kind": "task", "estimate": 2, "lead": "ann"},
  {"name": "b", "kind": "task", "estimate": 3, "waits_for": [{"item": "a"}]},
  {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
  {"name": "d", "kind": "task", "estimate": 2, "waits_for": [{"item": "b"}, {"item": "c"}]},
  {"name": "e", "kind": "approval", "approver": "bob", "waits_for": [{"item": "d"}]},
  {"name": "m", "kind": "milestone", "waits_for": [{"item": "e"}, {"item": "b"}]}
 ]}
""";

glob LOOPED: str = """
{"project": {"name": "Looped", "start": "2027-01-04"},
 "items": [
  {"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "c"}]},
  {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
  {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
  {"name": "d", "kind": "task", "estimate": 1, "waits_for": [{"item": "c"}]},
  {"name": "s", "kind": "milestone", "waits_for": [{"item": "s"}]}
 ]}
""";

test "blocked-by lists everything upstream once, nearest first, with its steps" {
    assert load_text(DIAMOND) == [];
    w = blocked_by(find_item("m"));
    got = {st.item.name: st.steps for st in w.reached};
    assert got == {"e": 1, "b": 1, "d": 2, "a": 2, "c": 3}, f"got {got}";
    assert len(w.reached) == len(got), "an item was listed twice";
    steps = [st.steps for st in w.reached];
    assert steps == sorted(steps), "not nearest first";
}

test "blocked-by of an item that waits for nothing is empty" {
    load_text(DIAMOND);
    assert blocked_by(find_item("a")).reached == [];
}

test "impact lists everything downstream once, nearest first" {
    load_text(DIAMOND);
    w = impact_of(find_item("a"));
    got = {st.item.name: st.steps for st in w.reached};
    assert got == {"b": 1, "c": 1, "d": 2, "m": 2, "e": 3}, f"got {got}";
    assert len(w.reached) == 5;
    steps = [st.steps for st in w.reached];
    assert steps == sorted(steps);
}

test "impact stops at items that are done already" {
    load_text(DIAMOND);
    find_item("d").done = True;
    got = {st.item.name for st in impact_of(find_item("b")).reached};
    assert got == {"m"}, f"got {got}";
}

test "ready lists open items whose waits are all done" {
    load_text(DIAMOND);
    assert [it.name for it in ready_items()] == ["a"];
    find_item("a").done = True;
    assert [it.name for it in ready_items()] == ["b", "c"];
    for n in ["b", "c", "d", "e"] {
        find_item(n).done = True;
    }
    assert ready_items() == [];
    assert is_done(find_item("m")), "a milestone is done when all it waits for is done";
}

test "unowned stops at the nearest open item with no owner" {
    load_text(DIAMOND);
    st = nearest_unowned(find_item("m"));
    assert st is not None;
    assert st.item.name == "b" and st.steps == 1, f"got {st.item.name} at {st.steps}";
}

test "unowned skips done items, owned items and milestones" {
    load_text(DIAMOND);
    find_item("b").done = True;
    st = nearest_unowned(find_item("m"));
    assert st is not None;
    assert st.item.name == "d" and st.steps == 2, f"got {st.item.name} at {st.steps}";
    find_item("c").done = True;
    find_item("d").done = True;
    assert nearest_unowned(find_item("m")) is None;
}

test "many paths between two items never list one twice" {
    width = 4;
    depth = 12;
    rows: list[str] = [];
    for level in range(depth) {
        for k in range(width) {
            waits: list[str] = [];
            if level > 0 {
                waits = [f"{{\"item\": \"n{level - 1}_{j}\"}}" for j in range(width)];
            }
            rows.append(
                f"{{\"name\": \"n{level}_{k}\", \"kind\": \"task\", \"estimate\": 1, "
                f"\"waits_for\": [{', '.join(waits)}]}}",
            );
        }
    }
    text = "{\"project\": {\"name\": \"Lattice\", \"start\": \"2027-01-04\"}, \"items\": ["
        + ", ".join(rows)
        + "]}";
    assert load_text(text) == [];
    w = blocked_by(find_item(f"n{depth - 1}_0"));
    names = [st.item.name for st in w.reached];
    assert len(names) == len(set(names)) == width * (depth - 1);
    assert {st.steps for st in w.reached} == set(range(1, depth));
    down = impact_of(find_item("n0_0"));
    assert len(down.reached) == width * (depth - 1);
}

test "a loop does not hang the chain questions" {
    assert load_text(LOOPED) == [];
    w = blocked_by(find_item("d"));
    got = {st.item.name: st.steps for st in w.reached};
    assert got == {"c": 1, "b": 2, "a": 3}, f"got {got}";
    assert w.loops_back == False;
    around = blocked_by(find_item("a"));
    assert {st.item.name for st in around.reached} == {"c", "b"};
    assert around.loops_back;
    assert {st.item.name for st in impact_of(find_item("a")).reached} == {"b", "c", "d"};
    assert ready_items() == [];
    assert nearest_unowned(find_item("d")) is not None;
    assert not is_done(find_item("s"));
}

test "find_loops names each loop once" {
    load_text(LOOPED);
    loops = [loop_text(c) for c in find_loops()];
    assert loops == ["a -> c -> b -> a", "s -> s"], f"got {loops}";
}

test "a wait that would close a loop is found, at any distance" {
    load_text(DIAMOND);
    cycle = would_loop(find_item("a"), find_item("m"));
    assert loop_text(cycle) == "a -> m -> b -> a", f"got {loop_text(cycle)}";
    assert loop_text(would_loop(find_item("a"), find_item("a"))) == "a -> a";
    assert would_loop(find_item("m"), find_item("a")) == [];
    assert find_loops() == [];
}

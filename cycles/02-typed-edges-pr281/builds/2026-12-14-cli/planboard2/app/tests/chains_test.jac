"""Tests of the chain questions: blocked-by, impact, ready, unowned, and the loops a plan can have."""

with entry {
    start_plan("Apollo", "2027-01-04");
    for who in ["ann", "bo", "cy"] {
        add_person(who);
    }
    add_task("spec", 3);
    add_task("design", 2);
    add_task("api", 4);
    add_task("ui", 3);
    add_task("test", 2);
    add_approval("review", "cy");
    add_milestone("launch");
    add_task("docs", 1);
    add_wait("design", "spec");
    add_wait("api", "design");
    add_wait("ui", "design");
    add_wait("test", "api");
    add_wait("test", "ui", 1);
    add_wait("review", "test");
    add_wait("launch", "review");
    add_wait("launch", "docs");
    add_wait("docs", "spec");
    assign("spec", "ann", "lead");
    assign("api", "bo", "lead");
    mark_done("spec");
}

test "blocked-by lists everything back, nearest first, each once" {
    got = [(r.item.name, r.steps) for r in blocked_by(item_named("launch"))];
    assert got == [
        ("docs", 1),
        ("review", 1),
        ("spec", 2),
        ("test", 2),
        ("api", 3),
        ("ui", 3),
        ("design", 4),
    ], str(got);
}

test "blocked-by of an item that waits for nothing is empty" {
    assert blocked_by(item_named("spec")) == [];
}

test "impact lists everything forward, by the shortest way" {
    got = [(r.item.name, r.steps) for r in impact(item_named("design"))];
    assert got == [("api", 1), ("ui", 1), ("test", 2), ("review", 3), ("launch", 4)], str(got);
    from_spec = {r.item.name: r.steps for r in impact(item_named("spec"))};
    assert from_spec["launch"] == 2, str(from_spec);
    assert len(from_spec) == 7;
}

test "impact does not go through done items" {
    mark_done("docs");
    got = [r.item.name for r in impact(item_named("docs"))];
    assert got == ["launch"], str(got);
    mark_done("design");
    assert "api" not in [r.item.name for r in impact(item_named("spec"))];
}

test "ready lists open items whose waits are all done" {
    assert [it.name for it in ready()] == ["design", "docs"];
    mark_done("design");
    assert [it.name for it in ready()] == ["api", "ui", "docs"];
}

test "a milestone is done once everything it waits for is done" {
    launch = item_named("launch");
    assert not is_done(launch);
    for called in ["design", "api", "ui", "test", "review", "docs"] {
        mark_done(called);
    }
    assert is_done(launch);
    assert ready() == [];
}

test "unowned finds the nearest open item with no lead and stops" {
    hit = unowned(item_named("launch"));
    assert hit is not None and hit.item.name == "docs" and hit.steps == 1;
    assign("docs", "bo", "lead");
    hit = unowned(item_named("launch"));
    assert hit is not None and hit.item.name == "test" and hit.steps == 2;
}

test "unowned skips milestones and done items, and counts an approver as owner" {
    add_task("final", 1);
    assign("final", "ann", "lead");
    add_wait("final", "launch");
    hit = unowned(item_named("final"));
    assert hit is not None and hit.item.name == "docs", "the milestone is passed over";
    assert unowned(item_named("design")) is None, "spec is done";
    assert unowned(item_named("spec")) is None;
}

test "unowned reports an approval with no approver" {
    unassign("review", "cy");
    hit = unowned(item_named("launch"));
    assert hit is not None and hit.item.name == "review";
}

test "a wait that closes a loop is found and named" {
    assert loop_text(would_loop("spec", "launch")) == "spec -> launch -> docs -> spec";
    assert loop_text(would_loop("design", "review")) == "design -> review -> test -> api -> design";
    assert loop_text(would_loop("ui", "ui")) == "ui -> ui";
    assert would_loop("launch", "docs") == [];
    assert would_loop("docs", "design") == [];
}

test "loops in the graph are found once each, and chain questions still end" {
    assert find_loops() == [];
    item_named("design") +>:WaitsFor:+> item_named("test");
    rings = [loop_text(r) for r in find_loops()];
    assert rings == ["api -> design -> test -> api", "design -> test -> ui -> design"], str(rings);
    back = [r.item.name for r in blocked_by(item_named("design"))];
    assert sorted(back) == ["api", "spec", "test", "ui"], str(back);
    forward = [r.item.name for r in impact(item_named("test"))];
    assert len(forward) == len(set(forward));
    assert "test" not in forward;
    assert loop_text(loop_through(item_named("test"))) == "test -> api -> design -> test";
    assert loop_through(item_named("docs")) == [];
    assert unowned(item_named("test")) is not None;
    assert [it.name for it in ready()] == ["docs"];
}

test "a loop through milestones does not hang is_done" {
    add_milestone("m1");
    add_milestone("m2");
    add_wait("m1", "m2");
    item_named("m2") +>:WaitsFor:+> item_named("m1");
    assert not is_done(item_named("m1"));
    assert [loop_text(r) for r in find_loops()] == ["m1 -> m2 -> m1"];
}

test "many paths to one item list it once" {
    add_task("root0", 1);
    prev = ["root0"];
    for level in range(1, 7) {
        row: list[str] = [];
        for k in range(4) {
            called = f"n{level}_{k}";
            add_task(called, 1);
            for p in prev {
                add_wait(called, p);
            }
            row.append(called);
        }
        prev = row;
    }
    add_task("sink", 1);
    for p in prev {
        add_wait("sink", p);
    }
    back = blocked_by(item_named("sink"));
    names = [r.item.name for r in back];
    assert len(names) == 25 and len(set(names)) == 25;
    assert back[-1].item.name == "root0" and back[-1].steps == 7;
    ahead = impact(item_named("root0"));
    assert len(ahead) == 25;
    assert ahead[-1].item.name == "sink";
}

"""Tests of the chain questions: blocked-by, impact, ready, unowned, and loops."""

def task(called: str, days: int, waits: list[str] = [], lead: str = "") -> dict[str, any];

def board_of(items: list[any]) -> Board;

def diamond -> Board;

def pairs(found: list[Reached]) -> list[tuple[str, int]];

test "blocked-by lists everything upstream, nearest first, each once" {
    b = diamond();
    got = pairs(blocked_by(b.item("release")));
    assert got == [("spec", 1), ("tests", 1), ("api", 2), ("ui", 2)], f"got {got}";
}

test "blocked-by of an item that waits for nothing is empty" {
    assert blocked_by(diamond().item("spec")) == [];
}

test "impact lists everything downstream, nearest first, each once" {
    b = diamond();
    got = pairs(impact(b.item("spec")));
    assert got == [("api", 1), ("release", 1), ("ui", 1), ("tests", 2)], f"got {got}";
}

test "many paths and many waiters never list an item twice" {
    items: list[any] = [task("root", 1)];
    for i in range(6) {
        items.append(task(f"mid{i}", 1, ["root"]));
    }
    items.append(task("top", 1, [f"mid{i}" for i in range(6)] + ["root"]));
    b = board_of(items);
    up = pairs(blocked_by(b.item("top")));
    assert len(up) == 7;
    assert up[0] == ("mid0", 1) and ("root", 1) in up;
    down = pairs(impact(b.item("root")));
    assert len(down) == 7 and down[-1] == ("top", 1);
}

test "ready lists open items whose waits are all done" {
    b = diamond();
    assert [it.name for it in ready(b)] == ["spec"];
    b.item("spec").done = True;
    assert [it.name for it in ready(b)] == ["api", "ui"];
    b.item("api").done = True;
    assert [it.name for it in ready(b)] == ["ui"];
}

test "a milestone is never ready and is done when all it waits for is done" {
    b = diamond();
    for called in ["spec", "api", "ui", "tests"] {
        b.item(called).done = True;
    }
    assert b.is_done(b.item("release"));
    assert ready(b) == [];
}

test "unowned finds the nearest open item with no lead, and stops there" {
    b = diamond();
    hit = unowned(b, b.item("release"));
    assert hit is not None and hit.item.name == "tests" and hit.steps == 1;
    b.item("tests").done = True;
    hit = unowned(b, b.item("release"));
    assert hit is not None and hit.item.name == "api" and hit.steps == 2;
}

test "unowned passes over done items, owned items and milestones" {
    b = diamond();
    b.item("api").done = True;
    b.item("tests").done = True;
    assert unowned(b, b.item("release")) is None;
}

test "loops do not hang the chain questions" {
    b = board_of([
        task("a", 1, ["c"]),
        task("b", 1, ["a"]),
        task("c", 1, ["b"]),
        task("d", 1, ["a"]),
    ]);
    assert pairs(blocked_by(b.item("a"))) == [("c", 1), ("b", 2)];
    assert pairs(impact(b.item("a"))) == [("b", 1), ("d", 1), ("c", 2)];
    assert in_loop(b.item("a"));
    assert not in_loop(b.item("d"));
    assert ready(b) == [];
    hit = unowned(b, b.item("d"));
    assert hit is not None and hit.item.name == "a";
}

test "a loop of milestones is not done and does not hang" {
    b = board_of([
        {"name": "m", "kind": "milestone", "waits": [{"on": "n"}]},
        {"name": "n", "kind": "milestone", "waits": [{"on": "m"}]},
    ]);
    assert not b.is_done(b.item("m"));
    assert pairs(blocked_by(b.item("m"))) == [("n", 1)];
}

test "a wait that would close a loop is found and named" {
    b = diamond();
    looped = [it.name for it in loop_if_waits(b.item("spec"), b.item("release"))];
    assert looped == ["spec", "release", "spec"], f"got {looped}";
    looped = [it.name for it in loop_if_waits(b.item("api"), b.item("tests"))];
    assert looped == ["api", "tests", "api"];
    looped = [it.name for it in loop_if_waits(b.item("spec"), b.item("tests"))];
    assert looped[0] == "spec" and looped[-1] == "spec" and len(looped) == 4;
    assert loop_text(["a", "b", "a"]) == "a waits for b, b waits for a";
}

test "a wait on itself is a loop, and a wait downstream is not" {
    b = diamond();
    assert [it.name for it in loop_if_waits(b.item("ui"), b.item("ui"))] == ["ui", "ui"];
    assert loop_if_waits(b.item("tests"), b.item("spec")) == [];
}

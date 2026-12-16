def task(name: str) -> Task {
    return root ++> Task(name=name, estimate=1);
}

def names(steps: list[Step]) -> list[tuple[str, int]] {
    return [(s.item.name, s.steps) for s in steps];
}

test "reach gives every item once, at its shortest distance" {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    a +>:WaitsFor:+> b;
    a +>:WaitsFor:+> c;
    b +>:WaitsFor:+> d;
    c +>:WaitsFor:+> d;
    a +>:WaitsFor:+> d;
    assert names(blocked_by(a)) == [("b", 1), ("c", 1), ("d", 1)];
    assert names(impact(d)) == [("a", 1), ("b", 1), ("c", 1)];
    assert names(blocked_by(d)) == [];
}

test "a walk round a loop ends, and leaves out where it started" {
    a = task("a");
    b = task("b");
    c = task("c");
    a +>:WaitsFor:+> b;
    b +>:WaitsFor:+> c;
    c +>:WaitsFor:+> a;
    assert names(blocked_by(a)) == [("b", 1), ("c", 2)];
    assert names(impact(a)) == [("c", 1), ("b", 2)];
}

test "loop_through names the loop a new wait would close" {
    a = task("a");
    b = task("b");
    c = task("c");
    b +>:WaitsFor:+> c;
    c +>:WaitsFor:+> a;
    assert [i.name for i in loop_through(a, b)] == ["a", "b", "c", "a"];
    assert loop_through(b, a) == [];
}

test "all_loops finds each separate loop once" {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    e = task("e");
    a +>:WaitsFor:+> b;
    b +>:WaitsFor:+> a;
    b +>:WaitsFor:+> c;
    c +>:WaitsFor:+> d;
    d +>:WaitsFor:+> c;
    e +>:WaitsFor:+> e;
    e +>:WaitsFor:+> a;
    loops = [[i.name for i in l] for l in all_loops()];
    assert loops == [["a", "b", "a"], ["c", "d", "c"], ["e", "e"]];
}

test "a plan with no loop has none" {
    a = task("a");
    b = task("b");
    a +>:WaitsFor:+> b;
    assert all_loops() == [];
}

test "ready needs every wait done, and a milestone counts as done when its waits are" {
    a = task("a");
    b = task("b");
    m = root ++> Milestone(name="m");
    m +>:WaitsFor:+> a;
    b +>:WaitsFor:+> m;
    assert [i.name for i in ready()] == ["a"];
    a.done = True;
    assert [i.name for i in ready()] == ["b"];
}

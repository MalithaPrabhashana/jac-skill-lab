def task(called: str, days: int = 1) -> Task {
    return root ++> Task(name=called, estimate=days);
}

def names(found: list[tuple[Item, int]]) -> list[str] {
    return [f"{i.name}:{n}" for (i, n) in found];
}

def diamond -> dict[str, Item] {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    e = task("e");
    d +>:Waits:+> b;
    d +>:Waits:+> c;
    b +>:Waits:+> a;
    c +>:Waits:+> a;
    e +>:Waits:+> d;
    e +>:Waits:+> a;
    return {"a": a, "b": b, "c": c, "d": d, "e": e};
}

test "blocked-by lists everything before an item once, nearest first" {
    g = diamond();
    assert names(blocked_by(g["e"])) == ["a:1", "d:1", "b:2", "c:2"];
    assert names(blocked_by(g["d"])) == ["b:1", "c:1", "a:2"];
    assert blocked_by(g["a"]) == [];
}

test "impact lists everything after an item once, nearest first" {
    g = diamond();
    assert names(impact(g["a"])) == ["b:1", "c:1", "e:1", "d:2"];
    assert names(impact(g["d"])) == ["e:1"];
    assert impact(g["e"]) == [];
}

test "many items waiting on one item are each listed once" {
    hub = task("hub");
    for k in range(20) {
        w = task(f"w{k}");
        w +>:Waits:+> hub;
        task(f"x{k}") +>:Waits:+> w;
    }
    hit = impact(hub);
    assert len(hit) == 40;
    assert len({i.name for (i, _) in hit}) == 40;
    assert all(n == 1 for (i, n) in hit if i.name.startswith("w"));
}

test "ready lists open items whose waits are all done" {
    g = diamond();
    assert [i.name for i in ready_items(all_of())] == ["a"];
    g["a"].done = True;
    assert [i.name for i in ready_items(all_of())] == ["b", "c"];
    g["b"].done = True;
    g["c"].done = True;
    assert [i.name for i in ready_items(all_of())] == ["d"];
}

test "a milestone is done when everything it waits for is, and is never ready itself" {
    a = task("a");
    m = root ++> Milestone(name="m");
    after = task("after");
    m +>:Waits:+> a;
    after +>:Waits:+> m;
    assert not is_done(m);
    assert [i.name for i in ready_items(all_of())] == ["a"];
    a.done = True;
    assert is_done(m);
    assert [i.name for i in ready_items(all_of())] == ["after"];
}

test "unowned stops at the nearest open item with no lead" {
    g = diamond();
    ann = root ++> Person(name="ann");
    for k in ["a", "b", "c", "d"] {
        i = g[k];
        if isinstance(i, Task) {
            ann +>:Leads:+> i;
        }
    }
    assert unowned(g["e"]) is None;
    g["d"] del <-:Leads:<- ann;
    hit = unowned(g["e"]);
    assert hit is not None and hit[0].name == "d" and hit[1] == 1;
    g["d"].done = True;
    assert unowned(g["e"]) is None;
    g["a"] del <-:Leads:<- ann;
    hit = unowned(g["e"]);
    assert hit is not None and hit[0].name == "a" and hit[1] == 1;
    hit = unowned(g["b"]);
    assert hit is not None and hit[0].name == "a";
}

test "an approval with no approver counts as unowned, a milestone never does" {
    a = root ++> Approval(name="sign");
    m = root ++> Milestone(name="m");
    top = task("top");
    top +>:Waits:+> m;
    m +>:Waits:+> a;
    hit = unowned(top);
    assert hit is not None and hit[0].name == "sign" and hit[1] == 2;
}

test "a wait that closes a loop is found and named" {
    g = diamond();
    loop = loop_if_waits(g["a"], g["e"]);
    assert loop_text(loop) == "a waits for e waits for a";
    loop = loop_if_waits(g["a"], g["d"]);
    assert loop_text(loop) == "a waits for d waits for b waits for a";
    assert loop_text(loop_if_waits(g["b"], g["b"])) == "b waits for b";
    assert loop_if_waits(g["e"], g["c"]) == [];
    assert loop_if_waits(g["b"], g["c"]) == [];
}

test "chain questions finish on a plan with loops" {
    a = task("a");
    b = task("b");
    c = task("c");
    a +>:Waits:+> b;
    b +>:Waits:+> c;
    c +>:Waits:+> a;
    a +>:Waits:+> a;
    assert names(blocked_by(a)) == ["b:1", "c:2"];
    assert names(impact(a)) == ["c:1", "b:2"];
    assert unowned(a) is not None;
    assert ready_items(all_of()) == [];
    m = root ++> Milestone(name="m");
    n = root ++> Milestone(name="n");
    m +>:Waits:+> n;
    n +>:Waits:+> m;
    assert not is_done(m);
}

test "every loop is reported once" {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    a +>:Waits:+> b;
    b +>:Waits:+> a;
    c +>:Waits:+> c;
    d +>:Waits:+> a;
    found = [loop_text(l) for l in find_loops(all_of())];
    assert found == ["a waits for b waits for a", "c waits for c"];
    assert find_loops(list(diamond().values())) == [];
}

def all_of -> list[Item] {
    return [root --> [?:Item]];
}

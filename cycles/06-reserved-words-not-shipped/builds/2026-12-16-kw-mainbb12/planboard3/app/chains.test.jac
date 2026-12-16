test "blocked-by lists everything before an item, nearest first, each once" {
    s = root ++> Task(name="s", seq=1);
    a = root ++> Task(name="a", seq=2);
    b = root ++> Task(name="b", seq=3);
    c = root ++> Task(name="c", seq=4);
    d = root ++> Task(name="d", seq=5);
    a +>:Waits:+> s;
    b +>:Waits:+> a;
    c +>:Waits:+> a;
    d +>:Waits:+> b;
    d +>:Waits:+> c;
    got = [(st.item.name, st.steps) for st in blocked_by(d)];
    assert got == [("b", 1), ("c", 1), ("a", 2), ("s", 3)], f"got {got}";
    assert blocked_by(s) == [];
}

test "an item reached by a short and a long path is listed once, at the short distance" {
    a = root ++> Task(name="a", seq=1);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Task(name="c", seq=3);
    d = root ++> Task(name="d", seq=4);
    d +>:Waits:+> c;
    c +>:Waits:+> b;
    b +>:Waits:+> a;
    d +>:Waits:+> a;
    got = [(st.item.name, st.steps) for st in blocked_by(d)];
    assert got == [("a", 1), ("c", 1), ("b", 2)], f"got {got}";
}

test "impact lists everything that moves, however far forward, each once" {
    a = root ++> Task(name="a", seq=1);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Approval(name="c", seq=3);
    m = root ++> Milestone(name="m", seq=4);
    e = root ++> Task(name="e", seq=5);
    b +>:Waits:+> a;
    c +>:Waits:+> a;
    m +>:Waits:+> b;
    m +>:Waits:+> c;
    e +>:Waits:+> m;
    e +>:Waits:+> a;
    got = [(st.item.name, st.steps) for st in impact(a)];
    assert got == [("b", 1), ("c", 1), ("e", 1), ("m", 2)], f"got {got}";
    assert impact(e) == [];
}

test "ready lists the open items whose waits are all done" {
    a = root ++> Task(name="a", seq=1, done=True);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Task(name="c", seq=3);
    m = root ++> Milestone(name="m", seq=4);
    d = root ++> Task(name="d", seq=5);
    f = root ++> Task(name="f", seq=6);
    b +>:Waits:+> a;
    c +>:Waits:+> b;
    m +>:Waits:+> a;
    d +>:Waits:+> m;
    f +>:Waits:+> c;
    assert [it.name for it in ready()] == ["b", "d"];
}

test "a milestone is done when everything it waits for is done, through other milestones" {
    a = root ++> Task(name="a", seq=1, done=True);
    b = root ++> Task(name="b", seq=2);
    m1 = root ++> Milestone(name="m1", seq=3);
    m2 = root ++> Milestone(name="m2", seq=4);
    top = root ++> Milestone(name="top", seq=5);
    m1 +>:Waits:+> a;
    m2 +>:Waits:+> m1;
    top +>:Waits:+> m1;
    top +>:Waits:+> m2;
    assert is_done(m1) and is_done(m2) and is_done(top);
    m2 +>:Waits:+> b;
    assert is_done(m1) and not is_done(m2) and not is_done(top);
}

test "unowned finds the nearest open item with no lead and stops there" {
    ann = root ++> Person(name="ann");
    a = root ++> Task(name="a", seq=1);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Task(name="c", seq=3, done=True);
    p = root ++> Approval(name="p", seq=4);
    m = root ++> Milestone(name="m", seq=5);
    t = root ++> Task(name="t", seq=6);
    ann +>:Leads:+> b;
    ann +>:Approves:+> p;
    t +>:Waits:+> m;
    m +>:Waits:+> b;
    m +>:Waits:+> c;
    m +>:Waits:+> p;
    b +>:Waits:+> a;
    st = unowned(t);
    assert st is not None and st.item.name == "a" and st.steps == 3;
    ann +>:Leads:+> a;
    assert unowned(t) is None;
}

test "unowned picks the earliest item in the plan among the nearest" {
    late = root ++> Task(name="late", seq=1);
    early = root ++> Task(name="early", seq=2);
    x = root ++> Task(name="x", seq=3);
    y = root ++> Task(name="y", seq=4);
    top = root ++> Task(name="top", seq=5);
    ann = root ++> Person(name="ann");
    ann +>:Leads:+> x;
    ann +>:Leads:+> y;
    top +>:Waits:+> y;
    top +>:Waits:+> x;
    y +>:Waits:+> early;
    x +>:Waits:+> late;
    st = unowned(top);
    assert st is not None and st.item.name == "late" and st.steps == 2;
}

test "chain questions end on a plan with loops" {
    a = root ++> Task(name="a", seq=1);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Task(name="c", seq=3);
    a +>:Waits:+> b;
    b +>:Waits:+> c;
    c +>:Waits:+> a;
    a +>:Waits:+> a;
    assert [st.item.name for st in blocked_by(a)] == ["b", "c"];
    assert [st.item.name for st in impact(a)] == ["c", "b"];
    assert ready() == [];
    st = unowned(a);
    assert st is not None and st.item.name == "b";
}

test "a loop at any distance is found and named" {
    a = root ++> Task(name="a", seq=1);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Task(name="c", seq=3);
    d = root ++> Task(name="d", seq=4);
    a +>:Waits:+> b;
    b +>:Waits:+> c;
    c +>:Waits:+> d;
    assert loop_text(wait_would_loop(d, a)) == "d -> a -> b -> c -> d";
    assert loop_text(wait_would_loop(b, b)) == "b -> b";
    assert wait_would_loop(a, d) == [];
    assert find_loops() == [];
    d +>:Waits:+> a;
    assert loop_text(loop_through(c)) == "c -> d -> a -> b -> c";
    loops = find_loops();
    assert [loop_text(l) for l in loops] == ["a -> b -> c -> d -> a"];
}

test "find_loops reports each separate loop, self waits too" {
    a = root ++> Task(name="a", seq=1);
    b = root ++> Task(name="b", seq=2);
    c = root ++> Milestone(name="c", seq=3);
    d = root ++> Task(name="d", seq=4);
    e = root ++> Task(name="e", seq=5);
    a +>:Waits:+> b;
    b +>:Waits:+> a;
    c +>:Waits:+> c;
    d +>:Waits:+> e;
    e +>:Waits:+> d;
    e +>:Waits:+> a;
    got = [loop_text(l) for l in find_loops()];
    assert got == ["a -> b -> a", "c -> c", "d -> e -> d"], f"got {got}";
}

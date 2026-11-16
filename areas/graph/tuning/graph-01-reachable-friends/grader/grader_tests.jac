import from main { Person, Friend, count_reachable }

# Edge type the agent never sees; it must be ignored.
edge Blocks: Person --> Person {}

test "chain of three" {
    a = Person(name="a");
    b = Person(name="b");
    c = Person(name="c");
    d = Person(name="d");
    a +>:Friend:+> b;
    b +>:Friend:+> c;
    c +>:Friend:+> d;
    assert count_reachable(a) == 3;
}

test "isolated person" {
    a = Person(name="a");
    assert count_reachable(a) == 0;
}

test "cycle ends and counts once" {
    a = Person(name="a");
    b = Person(name="b");
    c = Person(name="c");
    a +>:Friend:+> b;
    b +>:Friend:+> c;
    c +>:Friend:+> a;
    assert count_reachable(a) == 2;
}

test "diamond counts shared friend once" {
    a = Person(name="a");
    b = Person(name="b");
    c = Person(name="c");
    d = Person(name="d");
    a +>:Friend:+> b;
    a +>:Friend:+> c;
    b +>:Friend:+> d;
    c +>:Friend:+> d;
    assert count_reachable(a) == 3;
}

test "incoming edges are not followed" {
    a = Person(name="a");
    b = Person(name="b");
    b +>:Friend:+> a;
    assert count_reachable(a) == 0;
}

test "other edge types are ignored" {
    a = Person(name="a");
    b = Person(name="b");
    x = Person(name="x");
    y = Person(name="y");
    a +>:Friend:+> b;
    a +>:Blocks:+> x;
    b +>:Blocks:+> y;
    assert count_reachable(a) == 1;
}

test "same name, different people" {
    a = Person(name="a");
    b1 = Person(name="sam");
    b2 = Person(name="sam");
    a +>:Friend:+> b1;
    a +>:Friend:+> b2;
    assert count_reachable(a) == 2;
}

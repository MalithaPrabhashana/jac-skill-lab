import from main { Person, trust, weight_of, trusted_by, spread, distrust_weak }

test "trusting again changes the weight, no second edge" {
    a = Person(name="a"); b = Person(name="b");
    trust(a, b, 3);
    trust(a, b, 8);
    assert weight_of(a, b) == 8;
    assert distrust_weak(b, 5) == 0;
    assert trusted_by(b, 8) == ["a"];
}

test "weight_of has a direction and defaults to zero" {
    a = Person(name="a"); b = Person(name="b"); c = Person(name="c");
    trust(a, b, 6);
    assert weight_of(a, b) == 6;
    assert weight_of(b, a) == 0;
    assert weight_of(a, c) == 0;
}

test "trusted_by looks backwards with a threshold" {
    p = Person(name="p"); x = Person(name="x"); y = Person(name="y"); z = Person(name="z");
    trust(y, p, 9); trust(x, p, 5); trust(z, p, 2); trust(p, z, 10);
    assert trusted_by(p, 5) == ["x", "y"];
    assert trusted_by(p, 1) == ["x", "y", "z"];
    assert trusted_by(z, 1) == ["p"];
}

test "spread stops after max_hops" {
    a = Person(name="a"); b = Person(name="b"); c = Person(name="c"); d = Person(name="d");
    trust(a, b, 9); trust(b, c, 9); trust(c, d, 9);
    assert spread(a, 1, 2) == ["b", "c"];
    assert spread(a, 1, 10) == ["b", "c", "d"];
    assert spread(a, 1, 0) == [];
}

test "spread ignores weak trust" {
    a = Person(name="a"); b = Person(name="b"); c = Person(name="c"); d = Person(name="d");
    trust(a, b, 7); trust(a, c, 2); trust(c, d, 9); trust(b, a, 9);
    assert spread(a, 5, 5) == ["b"];
}

test "spread counts hops along the shortest path" {
    s = Person(name="s"); p = Person(name="p"); q = Person(name="q"); x = Person(name="x"); y = Person(name="y");
    trust(s, p, 9); trust(p, q, 9); trust(q, x, 9); trust(s, x, 9); trust(x, y, 9);
    assert spread(s, 1, 2) == ["p", "q", "x", "y"];
}

test "spread handles circles and never lists start" {
    a = Person(name="a"); b = Person(name="b"); c = Person(name="c");
    trust(a, b, 9); trust(b, c, 9); trust(c, a, 9); trust(c, b, 9);
    assert spread(a, 1, 100) == ["b", "c"];
}

test "distrust_weak removes only weak incoming trust" {
    p = Person(name="p"); w = Person(name="w"); s = Person(name="s"); o = Person(name="o");
    trust(w, p, 2); trust(s, p, 8); trust(p, o, 1); trust(o, p, 4);
    assert distrust_weak(p, 5) == 2;
    assert trusted_by(p, 1) == ["s"];
    assert weight_of(p, o) == 1;
}

import from family { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }
import from family.people { Person as Person2 }

test "person identity across imports" {
    assert Person is Person2;
}

test "add_parent rejects self as parent" {
    a = Person(name="SelfA", born=2000);
    err = None;
    try {
        add_parent(a, a);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "add_parent rejects parent born too late" {
    p = Person(name="LateParent", born=2005);
    c = Person(name="LateChild", born=2000);
    err = None;
    try {
        add_parent(c, p);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "add_parent rejects duplicate parent link" {
    p = Person(name="DupParent", born=1950);
    c = Person(name="DupChild", born=1980);
    add_parent(c, p);
    err = None;
    try {
        add_parent(c, p);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "add_parent rejects a third parent" {
    p1 = Person(name="P1", born=1950);
    p2 = Person(name="P2", born=1951);
    p3 = Person(name="P3", born=1952);
    c = Person(name="ThreeParentChild", born=1980);
    add_parent(c, p1);
    add_parent(c, p2);
    err = None;
    try {
        add_parent(c, p3);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "siblings and half siblings" {
    dad = Person(name="Dad1", born=1950);
    mom1 = Person(name="Mom1", born=1952);
    mom2 = Person(name="Mom2", born=1953);
    kid1 = Person(name="Kid1", born=1980);
    kid2 = Person(name="Kid2", born=1982);
    half = Person(name="HalfKid", born=1985);

    add_parent(kid1, dad);
    add_parent(kid1, mom1);
    add_parent(kid2, dad);
    add_parent(kid2, mom1);
    add_parent(half, dad);
    add_parent(half, mom2);

    s1 = siblings(kid1);
    assert s1 == ["HalfKid", "Kid2"];

    s2 = siblings(half);
    assert s2 == ["Kid1", "Kid2"];
}

test "generations counts longest chain" {
    g0 = Person(name="G0", born=1900);
    g1 = Person(name="G1", born=1930);
    g2 = Person(name="G2", born=1960);
    g3 = Person(name="G3", born=1990);

    add_parent(g1, g0);
    add_parent(g2, g1);
    add_parent(g3, g2);

    assert generations(g0) == 0;
    assert generations(g1) == 1;
    assert generations(g2) == 2;
    assert generations(g3) == 3;
}

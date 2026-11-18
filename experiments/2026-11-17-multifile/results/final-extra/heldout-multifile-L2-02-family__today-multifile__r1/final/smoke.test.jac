import from family { Person, add_parent, ancestors, siblings, generations }

test {
    a = Person(name="A1", born=2000);
    try {
        add_parent(a, a);
        assert False;
    } except ValueError {
        assert True;
    }
}

test {
    older = Person(name="A2", born=2000);
    younger_as_parent = Person(name="A3", born=2010);
    try {
        add_parent(older, younger_as_parent);
        assert False;
    } except ValueError {
        assert True;
    }
}

test {
    child = Person(name="A4", born=2000);
    parent = Person(name="A5", born=1970);
    add_parent(child, parent);
    try {
        add_parent(child, parent);
        assert False;
    } except ValueError {
        assert True;
    }
}

test {
    child = Person(name="A6", born=2000);
    p1 = Person(name="A7", born=1970);
    p2 = Person(name="A8", born=1972);
    p3 = Person(name="A9", born=1974);
    add_parent(child, p1);
    add_parent(child, p2);
    try {
        add_parent(child, p3);
        assert False;
    } except ValueError {
        assert True;
    }
}

test {
    gg = Person(name="B1", born=1900);
    g = Person(name="B2", born=1930);
    parent = Person(name="B3", born=1960);
    child = Person(name="B4", born=1990);
    add_parent(g, gg);
    add_parent(parent, g);
    add_parent(child, parent);
    assert ancestors(child) == ["B1", "B2", "B3"];
    assert generations(child) == 3;
    assert generations(gg) == 0;
}

test {
    solo1_parent = Person(name="D1", born=1960);
    solo1_child = Person(name="D2", born=1990);
    add_parent(solo1_child, solo1_parent);
    solo2 = Person(name="D3", born=2000);
    assert ancestors(solo1_child) == ["D1"];
    assert ancestors(solo2) == [];
    assert ancestors(solo1_child) == ["D1"];
}

test {
    dad = Person(name="C1", born=1960);
    mom1 = Person(name="C2", born=1962);
    mom2 = Person(name="C3", born=1964);
    kid1 = Person(name="C4", born=1990);
    kid2 = Person(name="C5", born=1992);
    half = Person(name="C6", born=1994);
    add_parent(kid1, dad);
    add_parent(kid1, mom1);
    add_parent(kid2, dad);
    add_parent(kid2, mom1);
    add_parent(half, dad);
    add_parent(half, mom2);
    assert siblings(kid1) == ["C5", "C6"];
}

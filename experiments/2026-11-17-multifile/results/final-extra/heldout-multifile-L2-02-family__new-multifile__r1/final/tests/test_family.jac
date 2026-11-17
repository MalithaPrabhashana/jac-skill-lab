import from family { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }
import from family.people { Person as PersonFromPeople }

test "same Person type across paths" {
    assert Person is PersonFromPeople;
}

test "ancestors and generations" {
    alice = Person(name="Alice", born=1950);
    bob = Person(name="Bob", born=1952);
    carol = Person(name="Carol", born=1975);
    dave = Person(name="Dave", born=1978);
    erin = Person(name="Erin", born=2000);

    add_parent(carol, alice);
    add_parent(carol, bob);
    add_parent(erin, carol);
    add_parent(erin, dave);

    assert ancestors(erin) == ["Alice", "Bob", "Carol", "Dave"];
    assert ancestors(carol) == ["Alice", "Bob"];
    assert ancestors(alice) == [];
    assert generations(erin) == 2;
    assert generations(carol) == 1;
    assert generations(alice) == 0;
}

test "siblings" {
    p1 = Person(name="P1", born=1950);
    p2 = Person(name="P2", born=1952);
    p3 = Person(name="P3", born=1954);
    s1 = Person(name="S1", born=1980);
    s2 = Person(name="S2", born=1982);
    s3 = Person(name="S3", born=1984);

    add_parent(s1, p1);
    add_parent(s1, p2);
    add_parent(s2, p1);
    add_parent(s2, p3);
    add_parent(s3, p3);

    assert siblings(s1) == ["S2"];
    assert siblings(s2) == ["S1", "S3"];
    assert siblings(p1) == [];
}

test "add_parent rejects self parenting" {
    a = Person(name="SelfA", born=1990);
    raised = False;
    try {
        add_parent(a, a);
    } except ValueError as e {
        raised = True;
    }
    assert raised;
}

test "add_parent rejects wrong birth order" {
    child = Person(name="OrderChild", born=1980);
    parent = Person(name="OrderParent", born=1990);
    raised = False;
    try {
        add_parent(child, parent);
    } except ValueError as e {
        raised = True;
    }
    assert raised;
}

test "add_parent rejects equal birth years" {
    a = Person(name="EqA", born=1990);
    b = Person(name="EqB", born=1990);
    raised = False;
    try {
        add_parent(a, b);
    } except ValueError as e {
        raised = True;
    }
    assert raised;
}

test "add_parent rejects duplicate parent" {
    child = Person(name="DupChild", born=2000);
    parent = Person(name="DupParent", born=1970);
    add_parent(child, parent);
    raised = False;
    try {
        add_parent(child, parent);
    } except ValueError as e {
        raised = True;
    }
    assert raised;
}

test "add_parent rejects a third parent" {
    child = Person(name="ThirdChild", born=2000);
    p1 = Person(name="ThirdP1", born=1970);
    p2 = Person(name="ThirdP2", born=1971);
    p3 = Person(name="ThirdP3", born=1972);
    add_parent(child, p1);
    add_parent(child, p2);
    raised = False;
    try {
        add_parent(child, p3);
    } except ValueError as e {
        raised = True;
    }
    assert raised;
}

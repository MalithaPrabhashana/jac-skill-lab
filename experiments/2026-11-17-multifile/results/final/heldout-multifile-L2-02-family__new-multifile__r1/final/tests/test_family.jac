import from family { Person, add_parent, ancestors, siblings, generations }
import from family.people { Person as PersonFromPeople }

test "person types match" {
    assert Person is PersonFromPeople;
}

test "basic tree" {
    gpa = Person(name="Gpa", born=1900);
    gma = Person(name="Gma", born=1902);
    dad = Person(name="Dad", born=1925);
    mom = Person(name="Mom", born=1928);
    aunt = Person(name="Aunt", born=1927);
    kid = Person(name="Kid", born=1950);

    add_parent(dad, gpa);
    add_parent(dad, gma);
    add_parent(aunt, gpa);
    add_parent(aunt, gma);
    add_parent(kid, dad);
    add_parent(kid, mom);

    assert ancestors(kid) == ["Dad", "Gma", "Gpa", "Mom"];
    assert siblings(dad) == ["Aunt"];
    assert siblings(kid) == [];
    assert generations(kid) == 2;
    assert generations(gpa) == 0;
}

test "rejects self parent" {
    solo = Person(name="Solo", born=2000);
    err = None;
    try {
        add_parent(solo, solo);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "rejects wrong birth order" {
    older = Person(name="Older", born=2000);
    younger = Person(name="Younger", born=1990);
    err = None;
    try {
        add_parent(younger, older);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "rejects duplicate parent link" {
    p = Person(name="DupParent", born=1900);
    c = Person(name="DupChild", born=1930);
    add_parent(c, p);
    err = None;
    try {
        add_parent(c, p);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "rejects third parent" {
    p1 = Person(name="P1", born=1900);
    p2 = Person(name="P2", born=1901);
    p3 = Person(name="P3", born=1902);
    c = Person(name="ThirdParentChild", born=1930);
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

import from family { Person, add_parent, ancestors, siblings, generations }

test "siblings and validation" {
    a = Person(name="A", born=1950);
    b = Person(name="B", born=1952);
    c = Person(name="C", born=1980);
    d = Person(name="D", born=1982);
    e = Person(name="E", born=1983);

    add_parent(c, a);
    add_parent(c, b);
    add_parent(d, a);
    add_parent(e, b);

    assert sorted(siblings(c)) == ["D", "E"];
    assert generations(c) == 1;
    assert generations(a) == 0;

    err1 = False;
    try {
        add_parent(c, c);
    } except ValueError as ex {
        err1 = True;
    }
    assert err1;

    err2 = False;
    try {
        add_parent(c, e);
    } except ValueError as ex {
        err2 = True;
    }
    assert err2;

    err3 = False;
    try {
        add_parent(c, b);
    } except ValueError as ex {
        err3 = True;
    }
    assert err3;

    f = Person(name="F", born=1940);
    err4 = False;
    try {
        add_parent(c, f);
    } except ValueError as ex {
        err4 = True;
    }
    assert err4;
}

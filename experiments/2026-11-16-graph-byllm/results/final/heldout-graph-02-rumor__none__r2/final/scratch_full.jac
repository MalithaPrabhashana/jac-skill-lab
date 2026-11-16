include main;

with entry {
    a = Person(name="A");
    b = Person(name="B");
    c = Person(name="C");
    d = Person(name="D");

    trust(a, b, 5);
    trust(a, b, 7);
    assert weight_of(a, b) == 7;
    assert weight_of(b, a) == 0;

    trust(b, c, 2);
    trust(c, a, 9);
    trust(c, d, 1);
    trust(d, b, 10);

    assert trusted_by(b, 1) == ["A", "D"];
    assert trusted_by(b, 8) == ["D"];

    assert spread(a, 5, 1) == ["B"];
    assert spread(a, 1, 5) == ["B", "C", "D"];
    assert spread(a, 100, 5) == [];

    removed = distrust_weak(b, 8);
    assert removed == 1;
    assert weight_of(a, b) == 0;
    assert weight_of(d, b) == 10;
    assert weight_of(b, c) == 2;

    print("ALL PASSED");
}

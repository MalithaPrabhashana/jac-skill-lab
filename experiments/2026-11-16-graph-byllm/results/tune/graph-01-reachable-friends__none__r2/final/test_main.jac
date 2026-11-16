import from main { Person, Friend, count_reachable }

edge Enemy: Person --> Person {}

test "chain_example" {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    assert count_reachable(alice) == 2;
}

test "cycle_and_non_friend_edges" {
    a = Person(name="A");
    b = Person(name="B");
    c = Person(name="C");
    d = Person(name="D");
    a +>:Friend:+> b;
    b +>:Friend:+> c;
    c +>:Friend:+> a;
    a +>:Enemy:+> d;
    assert count_reachable(a) == 2;
}

test "no_friends" {
    lonely = Person(name="Lonely");
    assert count_reachable(lonely) == 0;
}

test "branching" {
    a = Person(name="A");
    b = Person(name="B");
    c = Person(name="C");
    d = Person(name="D");
    a +>:Friend:+> b;
    a +>:Friend:+> c;
    b +>:Friend:+> d;
    c +>:Friend:+> d;
    assert count_reachable(a) == 3;
}

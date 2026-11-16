import from main { Person, Friend, count_reachable }

edge Enemy: Person --> Person {}

with entry:__main__ {
    # simple chain: alice -> bob -> carol
    alice = Person(name="alice");
    bob = Person(name="bob");
    carol = Person(name="carol");
    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    print("chain:", count_reachable(alice));  # expect 2

    # cycle: a -> b -> c -> a
    a = Person(name="a");
    b = Person(name="b");
    c = Person(name="c");
    a +>:Friend:+> b;
    b +>:Friend:+> c;
    c +>:Friend:+> a;
    print("cycle:", count_reachable(a));  # expect 2 (b, c), not a

    # no friends
    lonely = Person(name="lonely");
    print("lonely:", count_reachable(lonely));  # expect 0

    # diamond: x -> y, x -> z, y -> w, z -> w
    x = Person(name="x");
    y = Person(name="y");
    z = Person(name="z");
    w = Person(name="w");
    x +>:Friend:+> y;
    x +>:Friend:+> z;
    y +>:Friend:+> w;
    z +>:Friend:+> w;
    print("diamond:", count_reachable(x));  # expect 3 (y, z, w) not double counted

    # non-Friend edge must be ignored
    p = Person(name="p");
    q = Person(name="q");
    p +>:Enemy:+> q;
    print("non-friend-edge:", count_reachable(p));  # expect 0
}

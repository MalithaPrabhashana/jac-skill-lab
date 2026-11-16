import from main { Person, Friend, count_reachable }

with entry:__main__ {
    alice = Person(name="alice");
    bob = Person(name="bob");
    carol = Person(name="carol");
    dave = Person(name="dave");

    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    carol +>:Friend:+> alice;
    bob +>:Friend:+> dave;

    print(count_reachable(alice));

    lonely = Person(name="lonely");
    print(count_reachable(lonely));
}

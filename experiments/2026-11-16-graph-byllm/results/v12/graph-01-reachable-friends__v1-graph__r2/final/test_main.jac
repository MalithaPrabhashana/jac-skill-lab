import from main { Person, Friend, count_reachable }

with entry {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    dave = Person(name="Dave");

    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;

    print("linear:", count_reachable(alice));

    carol +>:Friend:+> alice;
    print("cycle:", count_reachable(alice));

    dave +>:Friend:+> dave;
    print("self-loop isolated:", count_reachable(dave));

    print("bob only reaches carol:", count_reachable(bob));
}

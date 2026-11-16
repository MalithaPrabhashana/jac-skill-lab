import from main { Person, Friend, count_reachable }

with entry {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    dave = Person(name="Dave");

    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    print("linear chain (expect 2):", count_reachable(alice));

    carol +>:Friend:+> alice;
    print("cycle (expect 2):", count_reachable(alice));

    bob +>:Friend:+> dave;
    print("branch (expect 3):", count_reachable(alice));

    lonely = Person(name="Lonely");
    print("isolated (expect 0):", count_reachable(lonely));
}

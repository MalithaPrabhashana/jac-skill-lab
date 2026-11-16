import from main { Person, Friend, count_reachable }

with entry {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");

    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;

    print(count_reachable(alice));

    dave = Person(name="Dave");
    eve = Person(name="Eve");
    dave +>:Friend:+> eve;
    eve +>:Friend:+> dave;

    print(count_reachable(dave));

    frank = Person(name="Frank");
    print(count_reachable(frank));
}

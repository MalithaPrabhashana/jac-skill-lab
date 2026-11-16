import from main { Person, Friend, count_reachable }

edge Other: Person --> Person {}

with entry:__main__ {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    dave = Person(name="Dave");

    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    carol +>:Friend:+> alice;  # cycle

    print(count_reachable(alice));  # expect 2
    print(count_reachable(dave));   # expect 0

    eve = Person(name="Eve");
    alice +>:Other:+> eve;
    print(count_reachable(alice));  # still expect 2
}

import from main { Person, Friend, count_reachable }

edge Other: Person --> Person {}

with entry:__main__ {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    dave = Person(name="Dave");

    alice +>:Friend():+> bob;
    bob +>:Friend():+> carol;

    print(count_reachable(alice));  # expect 2

    carol +>:Friend():+> alice;     # cycle
    print(count_reachable(alice));  # expect 2 still

    print(count_reachable(dave));   # expect 0

    alice +>:Other():+> dave;
    print(count_reachable(alice));  # expect 2, Other edge ignored
}

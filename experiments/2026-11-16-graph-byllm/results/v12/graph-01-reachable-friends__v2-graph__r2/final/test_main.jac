import from main { Person, Friend, count_reachable }

node Other { has x: int = 0; }
edge NotFriend: Person --> Person {}

with entry:__main__ {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    dave = Person(name="Dave");

    alice +>:Friend():+> bob;
    bob +>:Friend():+> carol;
    carol +>:Friend():+> alice;
    alice +>:NotFriend():+> dave;

    print(count_reachable(alice));
    print(count_reachable(bob));

    lonely = Person(name="Lonely");
    print(count_reachable(lonely));
}

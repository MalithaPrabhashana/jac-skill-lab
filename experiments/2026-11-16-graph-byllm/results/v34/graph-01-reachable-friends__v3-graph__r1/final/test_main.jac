import from main { Person, Friend, count_reachable }

edge Enemy: Person --> Person {}

with entry:__main__ {
    alice = Person(name="alice");
    bob = Person(name="bob");
    carol = Person(name="carol");
    dave = Person(name="dave");
    erin = Person(name="erin");

    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    carol +>:Friend:+> alice;   # cycle back to alice
    dave +>:Friend:+> dave;     # self loop
    alice +>:Enemy:+> erin;     # non-Friend edge, should be ignored

    print(count_reachable(alice)); # expect 2 (bob, carol), erin excluded
    print(count_reachable(dave));  # expect 0 (self loop doesn't count dave itself)
    print(count_reachable(erin));  # expect 0, no outgoing friend edges
}

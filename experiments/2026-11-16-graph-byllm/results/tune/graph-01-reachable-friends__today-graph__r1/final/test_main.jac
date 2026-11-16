import from main { Person, Friend, count_reachable }

with entry {
    # Alice -> Bob -> Carol (linear chain)
    alice = Person(name="alice");
    bob = Person(name="bob");
    carol = Person(name="carol");
    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    print("linear:", count_reachable(alice));  # expect 2

    # isolated node, no friends
    dave = Person(name="dave");
    print("isolated:", count_reachable(dave));  # expect 0

    # cycle: eve -> frank -> eve
    eve = Person(name="eve");
    frank = Person(name="frank");
    eve +>:Friend:+> frank;
    frank +>:Friend:+> eve;
    print("cycle:", count_reachable(eve));  # expect 1

    # non-Friend edge should be ignored
    grace = Person(name="grace");
    heidi = Person(name="heidi");
    grace ++> heidi;  # generic edge, not Friend
    print("ignored-edge:", count_reachable(grace));  # expect 0

    # diamond shape: ivan -> jack, ivan -> kate, jack -> leo, kate -> leo
    ivan = Person(name="ivan");
    jack = Person(name="jack");
    kate = Person(name="kate");
    leo = Person(name="leo");
    ivan +>:Friend:+> jack;
    ivan +>:Friend:+> kate;
    jack +>:Friend:+> leo;
    kate +>:Friend:+> leo;
    print("diamond:", count_reachable(ivan));  # expect 3 (jack, kate, leo)
}

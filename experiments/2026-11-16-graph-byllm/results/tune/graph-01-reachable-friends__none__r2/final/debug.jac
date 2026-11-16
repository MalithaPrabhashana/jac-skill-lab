import from main { Person, Friend, count_reachable }

with entry {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    alice +>:Friend:+> bob;
    bob +>:Friend:+> carol;
    for e in [edge alice -->] {
        print(e);
    }
    neighbors = [alice ->:Friend:->];
    print(len(neighbors));
    for n in neighbors {
        print(n.name);
    }
    print(count_reachable(alice));
}

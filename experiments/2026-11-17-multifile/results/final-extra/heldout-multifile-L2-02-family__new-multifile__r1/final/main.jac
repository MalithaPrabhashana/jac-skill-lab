import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    alice = Person(name="Alice", born=1950);
    bob = Person(name="Bob", born=1952);
    carol = Person(name="Carol", born=1975);
    dave = Person(name="Dave", born=1978);
    erin = Person(name="Erin", born=2000);

    add_parent(carol, alice);
    add_parent(carol, bob);
    add_parent(erin, carol);
    add_parent(erin, dave);

    print("Ancestors of Erin:", ancestors(erin));
    print("Siblings of Erin:", siblings(erin));
    print("Generations above Erin:", generations(erin));
}

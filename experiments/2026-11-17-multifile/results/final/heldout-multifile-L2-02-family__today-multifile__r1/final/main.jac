import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    alice = Person(name="Alice", born=1950);
    bob = Person(name="Bob", born=1980);
    carol = Person(name="Carol", born=1982);
    dave = Person(name="Dave", born=2010);

    add_parent(bob, alice);
    add_parent(dave, bob);
    add_parent(dave, carol);

    print(f"Ancestors of {dave.name}: {ancestors(dave)}");
    print(f"Siblings of {dave.name}: {siblings(dave)}");
    print(f"Generations above {dave.name}: {generations(dave)}");
}

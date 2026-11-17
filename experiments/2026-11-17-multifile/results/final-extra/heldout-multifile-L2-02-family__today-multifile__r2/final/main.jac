import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    alice = Person(name="Alice", born=1950);
    bob = Person(name="Bob", born=1952);
    carol = Person(name="Carol", born=1975);
    dave = Person(name="Dave", born=1978);
    eve = Person(name="Eve", born=2000);

    add_parent(carol, alice);
    add_parent(carol, bob);
    add_parent(dave, alice);
    add_parent(dave, bob);
    add_parent(eve, carol);

    print(f"Ancestors of Eve: {ancestors(eve)}");
    print(f"Siblings of Carol: {siblings(carol)}");
    print(f"Generations above Eve: {generations(eve)}");
}

import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandma = Person(name="Alice", born=1930);
    grandpa = Person(name="Bob", born=1928);
    mom = Person(name="Carol", born=1955);
    dad = Person(name="Dave", born=1953);
    aunt = Person(name="Erin", born=1958);
    kid = Person(name="Frank", born=1980);

    add_parent(mom, grandma);
    add_parent(mom, grandpa);
    add_parent(aunt, grandma);
    add_parent(aunt, grandpa);
    add_parent(kid, mom);
    add_parent(kid, dad);

    print("Ancestors of Frank:", ancestors(kid));
    print("Siblings of Carol:", siblings(mom));
    print("Generations above Frank:", generations(kid));
}

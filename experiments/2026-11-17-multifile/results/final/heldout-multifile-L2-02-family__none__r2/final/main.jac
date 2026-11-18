import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandma = Person(name="Grandma", born=1950);
    grandpa = Person(name="Grandpa", born=1948);
    mom = Person(name="Mom", born=1975);
    dad = Person(name="Dad", born=1973);
    kid = Person(name="Kid", born=2000);
    sibling = Person(name="Sibling", born=2002);

    add_parent(mom, grandma);
    add_parent(mom, grandpa);
    add_parent(kid, mom);
    add_parent(kid, dad);
    add_parent(sibling, mom);
    add_parent(sibling, dad);

    print("Ancestors of Kid:", ancestors(kid));
    print("Siblings of Kid:", siblings(kid));
    print("Generations above Kid:", generations(kid));
}

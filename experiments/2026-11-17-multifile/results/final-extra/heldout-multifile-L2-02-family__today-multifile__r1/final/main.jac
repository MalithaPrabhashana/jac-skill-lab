import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandma = Person(name="Grandma", born=1930);
    grandpa = Person(name="Grandpa", born=1932);
    mom = Person(name="Mom", born=1960);
    dad = Person(name="Dad", born=1958);
    kid = Person(name="Kid", born=1990);
    sibling = Person(name="Sibling", born=1992);

    add_parent(mom, grandma);
    add_parent(mom, grandpa);
    add_parent(kid, mom);
    add_parent(kid, dad);
    add_parent(sibling, mom);
    add_parent(sibling, dad);

    print(f"Ancestors of Kid: {ancestors(kid)}");
    print(f"Siblings of Kid: {siblings(kid)}");
    print(f"Generations above Kid: {generations(kid)}");
}

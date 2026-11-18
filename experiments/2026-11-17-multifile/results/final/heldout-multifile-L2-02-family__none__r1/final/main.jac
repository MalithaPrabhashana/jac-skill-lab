import from family { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandma = Person(name="Grandma", born=1940);
    grandpa = Person(name="Grandpa", born=1938);
    mom = Person(name="Mom", born=1965);
    dad = Person(name="Dad", born=1962);
    child = Person(name="Child", born=1990);
    sibling = Person(name="Sibling", born=1993);

    add_parent(mom, grandma);
    add_parent(mom, grandpa);
    add_parent(child, mom);
    add_parent(child, dad);
    add_parent(sibling, mom);
    add_parent(sibling, dad);

    print("Ancestors of Child: " + str(ancestors(child)));
    print("Siblings of Child: " + str(siblings(child)));
    print("Generations above Child: " + str(generations(child)));
}

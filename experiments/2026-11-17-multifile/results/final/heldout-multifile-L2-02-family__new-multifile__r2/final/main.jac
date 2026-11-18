import from family { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    gpa = Person(name="Alice", born=1950);
    gpb = Person(name="Bob", born=1952);
    mom = Person(name="Carol", born=1975);
    dad = Person(name="Dave", born=1973);
    kid = Person(name="Eve", born=2000);

    add_parent(mom, gpa);
    add_parent(mom, gpb);
    add_parent(kid, mom);
    add_parent(kid, dad);

    print("Ancestors of Eve:", ancestors(kid));
    print("Siblings of Eve:", siblings(kid));
    print("Generations above Eve:", generations(kid));
}

import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandpa = Person(name="Alan", born=1930);
    grandma = Person(name="Beth", born=1932);
    dad = Person(name="Carl", born=1955);
    mom = Person(name="Dana", born=1958);
    kid = Person(name="Eve", born=1985);

    add_parent(dad, grandpa);
    add_parent(dad, grandma);
    add_parent(kid, dad);
    add_parent(kid, mom);

    print("Ancestors of Eve:", ancestors(kid));
    print("Siblings of Eve:", siblings(kid));
    print("Generations above Eve:", generations(kid));
}

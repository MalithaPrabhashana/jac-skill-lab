import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandpa = Person(name="Grandpa", born=1950);
    dad = Person(name="Dad", born=1975);
    aunt = Person(name="Aunt", born=1978);
    kid = Person(name="Kid", born=2000);

    add_parent(dad, grandpa);
    add_parent(aunt, grandpa);
    add_parent(kid, dad);

    print(f"Ancestors of {kid.name}: {ancestors(kid)}");
    print(f"Siblings of {dad.name}: {siblings(dad)}");
    print(f"Generations above {kid.name}: {generations(kid)}");
}

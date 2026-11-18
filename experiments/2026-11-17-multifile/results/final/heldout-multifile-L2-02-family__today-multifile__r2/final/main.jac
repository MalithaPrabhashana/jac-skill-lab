import from family { Person, Ancestors, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    gp = Person(name="Grandpa", born=1930);
    gma = Person(name="Grandma", born=1932);
    dad = Person(name="Dad", born=1960);
    mom = Person(name="Mom", born=1962);
    me = Person(name="Me", born=1990);
    sib = Person(name="Sib", born=1992);

    add_parent(dad, gp);
    add_parent(dad, gma);
    add_parent(me, dad);
    add_parent(me, mom);
    add_parent(sib, dad);
    add_parent(sib, mom);

    print(f"Ancestors of {me.name}: {ancestors(me)}");
    print(f"Siblings of {me.name}: {siblings(me)}");
    print(f"Generations above {me.name}: {generations(me)}");
}

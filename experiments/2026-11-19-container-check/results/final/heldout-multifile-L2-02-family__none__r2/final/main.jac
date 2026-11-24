import from family { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandpa = Person(name="Grandpa", born=1930);
    grandma = Person(name="Grandma", born=1932);
    dad = Person(name="Dad", born=1960);
    mom = Person(name="Mom", born=1962);
    aunt = Person(name="Aunt", born=1958);
    me = Person(name="Me", born=1990);
    sister = Person(name="Sister", born=1992);

    add_parent(dad, grandpa);
    add_parent(dad, grandma);
    add_parent(aunt, grandpa);
    add_parent(aunt, grandma);
    add_parent(me, dad);
    add_parent(me, mom);
    add_parent(sister, dad);
    add_parent(sister, mom);

    print("Ancestors of Me:", ancestors(me));
    print("Siblings of Me:", siblings(me));
    print("Generations above Me:", generations(me));
}

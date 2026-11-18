import from fam { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }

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

    print(ancestors(me));
    print(siblings(me));
    print(generations(me));
    print(generations(dad));
    print(generations(gp));

    try {
        add_parent(me, dad);
    } except ValueError {
        print("rejected duplicate parent");
    }

    try {
        add_parent(dad, me);
    } except ValueError {
        print("rejected born-order violation");
    }

    try {
        add_parent(me, me);
    } except ValueError {
        print("rejected self parent");
    }

    extra = Person(name="Extra", born=1960);
    try {
        add_parent(me, extra);
    } except ValueError {
        print("rejected third parent");
    }
}

node Person {
    has name: str;
    has born: int;
}

edge ParentOf: Person --> Person {}

with entry:__main__ {
    gp = Person(name="Grandpa", born=1930);
    dad = Person(name="Dad", born=1960);
    mom = Person(name="Mom", born=1962);
    me = Person(name="Me", born=1990);
    sib = Person(name="Sib", born=1992);
    gp +>:ParentOf:+> dad;
    dad +>:ParentOf:+> me;
    mom +>:ParentOf:+> me;
    dad +>:ParentOf:+> sib;

    children = [dad ->:ParentOf:->];
    print([c.name for c in children]);

    parents = [me <-:ParentOf:<-];
    print([pp.name for pp in parents]);

    print(dad == dad);
    print(dad == gp);
}

node Person {
    has name: str;
    has born: int;
}

edge ParentOf: Person --> Person {}

walker Ancestors {
    has found: list[str] = [];

    can look with Person entry {
        for p in [<-:ParentOf:<-] {
            self.found.append(p.name);
            visit p;
        }
    }
}

with entry:__main__ {
    gp = Person(name="Grandpa", born=1930);
    dad = Person(name="Dad", born=1960);
    me = Person(name="Me", born=1990);
    gp +>:ParentOf:+> dad;
    dad +>:ParentOf:+> me;

    result = me spawn Ancestors();
    print(result.found);
}

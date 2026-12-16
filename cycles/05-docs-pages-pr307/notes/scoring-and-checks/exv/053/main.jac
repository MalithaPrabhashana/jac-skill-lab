node Person {
    has name: str,
        age: int = 0;
}

edge Knows: Person --> Person {
    has since: int = 0;
}

def names(people: list[Person]) -> list[str] {
    return [p.name for p in people];
}

with entry {
    ann = Person(name="ann", age=30);
    bob = Person(name="bob", age=20);
    cat = Person(name="cat", age=40);
    dan = Person(name="dan", age=50);
    ann +>:Knows(since=2001):+> bob;
    ann +>:Knows(since=2010):+> cat;
    bob +>:Knows(since=2015):+> dan;
    cat +>:Knows(since=2016):+> dan;
    print(names([ann ->:Knows:-> ->:Knows:->]));
    print(names([ann ->:Knows:-> [?age > 25]]), names([ann --> [?:Person, age > 25] -->]));
    print(names([ann --> cat]), names([ann --> dan]));
    print([e.since for e in [edge ann ->:Knows:-> cat]], [e.since for e in [edge dan <-:Knows:<-]]);
}

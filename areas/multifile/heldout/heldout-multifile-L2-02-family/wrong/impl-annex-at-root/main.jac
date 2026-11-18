"""Family tree demo."""

import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    gran = Person(name="Gran", born=1940);
    mum = Person(name="Mum", born=1968);
    dad = Person(name="Dad", born=1965);
    kid = Person(name="Kid", born=1995);
    sis = Person(name="Sis", born=1998);
    add_parent(mum, gran);
    add_parent(kid, mum);
    add_parent(kid, dad);
    add_parent(sis, mum);
    print(ancestors(kid));
    print(siblings(kid));
    print(generations(kid));
}

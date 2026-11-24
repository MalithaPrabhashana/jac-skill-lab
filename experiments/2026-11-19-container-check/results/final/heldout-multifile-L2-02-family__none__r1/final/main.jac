"""Demo entry point for the family-tree package."""

import from family { Person, add_parent, ancestors, siblings, generations }

with entry:__main__ {
    grandpa = Person(name="Alistair", born=1930);
    grandma = Person(name="Beatrice", born=1932);
    dad = Person(name="Charles", born=1955);
    mom = Person(name="Diana", born=1958);
    aunt = Person(name="Edith", born=1957);
    me = Person(name="Fiona", born=1985);
    sibling = Person(name="George", born=1988);

    add_parent(dad, grandpa);
    add_parent(dad, grandma);
    add_parent(aunt, grandpa);
    add_parent(aunt, grandma);
    add_parent(me, dad);
    add_parent(me, mom);
    add_parent(sibling, dad);
    add_parent(sibling, mom);

    print("Ancestors of Fiona:", ancestors(me));
    print("Siblings of Fiona:", siblings(me));
    print("Generations above Fiona:", generations(me));
}

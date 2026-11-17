import from family { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }
import from family.people { Person as PeoplePerson }

# Touching root keeps this file in the server codespace (jac 0.39.2 link quirk with imported modules).
def _server_side() -> bool {
    return root is not None;
}

def raises_value_error(child: Person, parent: Person) -> bool {
    try {
        add_parent(child, parent);
    } except ValueError {
        return True;
    }
    return False;
}

test "barrel re-exports the same Person type" {
    assert Person is PeoplePerson;
    p = PeoplePerson(name="a", born=1);
    assert p.name == "a" and p.born == 1;
}

test "add_parent links parent to child" {
    c = Person(name="c", born=2000);
    m = Person(name="m", born=1970);
    add_parent(c, m);
    assert [x.name for x in [m ->:ParentOf:->]] == ["c"];
    assert [x.name for x in [c <-:ParentOf:<-]] == ["m"];
}

test "add_parent rejects self and younger parents" {
    c = Person(name="c", born=2000);
    same = Person(name="same", born=2000);
    young = Person(name="young", born=2005);
    assert raises_value_error(c, c);
    assert raises_value_error(c, same);
    assert raises_value_error(c, young);
    assert len([c <-:ParentOf:<-]) == 0;
}

test "add_parent rejects a duplicate parent" {
    c = Person(name="c", born=2000);
    m = Person(name="m", born=1970);
    add_parent(c, m);
    assert raises_value_error(c, m);
    assert len([c <-:ParentOf:<-]) == 1;
}

test "add_parent allows at most two parents" {
    c = Person(name="c", born=2000);
    m = Person(name="m", born=1970);
    d = Person(name="d", born=1968);
    x = Person(name="x", born=1960);
    add_parent(c, m);
    add_parent(c, d);
    assert raises_value_error(c, x);
    assert sorted([p.name for p in [c <-:ParentOf:<-]]) == ["d", "m"];
}

test "Ancestors walker collects every ancestor once" {
    gg = Person(name="gg", born=1900);
    g1 = Person(name="g1", born=1930);
    g2 = Person(name="g2", born=1935);
    m = Person(name="m", born=1960);
    d = Person(name="d", born=1962);
    c = Person(name="c", born=1990);
    add_parent(g1, gg);
    add_parent(g2, gg);
    add_parent(m, g1);
    add_parent(d, g2);
    add_parent(c, m);
    add_parent(c, d);
    w = c spawn Ancestors();
    assert sorted(w.found) == ["d", "g1", "g2", "gg", "m"];
    assert len(w.found) == 5;
}

test "ancestors sorted and empty for a root person" {
    g = Person(name="g", born=1940);
    m = Person(name="m", born=1965);
    c = Person(name="c", born=1990);
    add_parent(m, g);
    add_parent(c, m);
    assert ancestors(c) == ["g", "m"];
    assert ancestors(m) == ["g"];
    assert ancestors(g) == [];
}

test "ancestors does not include descendants or the start" {
    g = Person(name="g", born=1940);
    m = Person(name="m", born=1965);
    c = Person(name="c", born=1990);
    add_parent(m, g);
    add_parent(c, m);
    assert ancestors(m) == ["g"];
}

test "siblings include half siblings, once, never self" {
    m = Person(name="m", born=1960);
    d = Person(name="d", born=1958);
    d2 = Person(name="d2", born=1955);
    a = Person(name="a", born=1990);
    b = Person(name="b", born=1992);
    h = Person(name="h", born=1995);
    add_parent(a, m);
    add_parent(a, d);
    add_parent(b, m);
    add_parent(b, d);
    add_parent(h, m);
    add_parent(h, d2);
    assert siblings(a) == ["b", "h"];
    assert siblings(h) == ["a", "b"];
    assert siblings(m) == [];
}

test "generations follows the longest line" {
    gg = Person(name="gg", born=1900);
    g = Person(name="g", born=1930);
    m = Person(name="m", born=1960);
    d = Person(name="d", born=1961);
    c = Person(name="c", born=1990);
    add_parent(g, gg);
    add_parent(m, g);
    add_parent(c, d);
    add_parent(c, m);
    assert generations(c) == 3;
    assert generations(d) == 0;
    assert generations(g) == 1;
}

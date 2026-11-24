import from store { PersonSummary, PersonView, add_person, list_people, get_person, remove_person,
                    connect, disconnect, set_job, colleagues, suggestions, degree }

def unwrap_summary(p: PersonSummary | None) -> PersonSummary {
    assert p is not None;
    return p;
}

def unwrap_view(v: PersonView | None) -> PersonView {
    assert v is not None;
    return v;
}

test "add_person trims and dedupes skills" {
    p = unwrap_summary(add_person(" Ann ", " Engineer ", ["Py", " py ", "", "Go"]));
    v = unwrap_view(get_person(p.id));
    assert v.name == "Ann";
    assert v.headline == "Engineer";
    assert v.skills == ["py", "go"];
}

test "add_person rejects duplicate name and empty name" {
    a = unwrap_summary(add_person("Bob", "H", []));
    dup = add_person("bob", "H2", []);
    assert dup is None;
    empty = add_person("   ", "H", []);
    assert empty is None;
}

test "list_people sorted by name ignoring case" {
    add_person("zeta", "z", []);
    add_person("Alpha", "a", []);
    names = [p.name for p in list_people()];
    assert names == sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

test "connect and disconnect are symmetric" {
    a = unwrap_summary(add_person("Carl", "c", []));
    b = unwrap_summary(add_person("Dana", "d", []));
    ok = connect(a.id, b.id);
    assert ok;
    va = unwrap_view(get_person(a.id));
    vb = unwrap_view(get_person(b.id));
    assert [c.id for c in va.connections] == [b.id];
    assert [c.id for c in vb.connections] == [a.id];
    again = connect(a.id, b.id);
    assert not again;
    same = connect(a.id, a.id);
    assert not same;
    d = disconnect(a.id, b.id);
    assert d;
    d2 = disconnect(a.id, b.id);
    assert not d2;
}

test "set_job and colleagues" {
    a = unwrap_summary(add_person("Eve", "e", []));
    b = unwrap_summary(add_person("Frank", "f", []));
    set_job(a.id, " Acme ", " Dev ");
    set_job(b.id, "acme", "Manager");
    cols = colleagues(a.id);
    assert cols == ["Frank"];
    v = unwrap_view(get_person(a.id));
    assert v.company == "Acme";
    assert v.title == "Dev";
}

test "suggestions and degree" {
    a = unwrap_summary(add_person("P1", "", []));
    b = unwrap_summary(add_person("P2", "", []));
    c = unwrap_summary(add_person("P3", "", []));
    d = unwrap_summary(add_person("P4", "", []));
    connect(a.id, b.id);
    connect(b.id, c.id);
    connect(b.id, d.id);
    sugg = suggestions(a.id);
    assert "P3" in sugg;
    assert "P4" in sugg;
    assert degree(a.id, a.id) == 0;
    assert degree(a.id, b.id) == 1;
    assert degree(a.id, c.id) == 2;
    unknown_deg = degree(a.id, "nope");
    assert unknown_deg == -1;
}

test "remove_person removes connections" {
    a = unwrap_summary(add_person("Gina", "", []));
    b = unwrap_summary(add_person("Hank", "", []));
    connect(a.id, b.id);
    ok = remove_person(a.id);
    assert ok;
    assert get_person(a.id) is None;
    vb = unwrap_view(get_person(b.id));
    assert vb.connections == [];
}

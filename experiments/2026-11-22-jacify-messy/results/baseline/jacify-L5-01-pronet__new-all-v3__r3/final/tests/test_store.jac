import from store { PersonSummary, PersonView, add_person, list_people, get_person, remove_person,
                     connect, disconnect, set_job, colleagues, suggestions, degree }

def pid(v: PersonSummary | None) -> str {
    assert v is not None;
    return v.id;
}

test "people and connections" {
    ada = pid(add_person("  Ada ", " Analyst ", [" Math", "math", "", "Poetry "]));
    bob = pid(add_person("bob", "Builder", ["jac"]));
    cy = pid(add_person("Cy", "", []));
    assert add_person(" ADA ", "", []) is None;
    names = [p.name for p in list_people()];
    assert names == ["Ada", "bob", "Cy"];

    view: PersonView | None = get_person(ada);
    assert view is not None;
    assert view.headline == "Analyst" and view.skills == ["math", "poetry"];
    assert view.company == "" and view.title == "";

    assert connect(ada, bob) == True;
    assert connect(bob, ada) == False;
    assert connect(bob, cy) == True;
    assert suggestions(ada) == ["Cy"];
    assert degree(ada, cy) == 2;

    assert set_job(ada, " Initech ", " Engineer ") == True;
    assert set_job(bob, "initech", "Manager") == True;
    view = get_person(ada);
    assert view is not None;
    assert view.company == "Initech" and view.title == "Engineer";
    assert colleagues(ada) == ["bob"];
    assert set_job(ada, "Globex", "Lead") == True;
    assert colleagues(bob) == [];

    assert disconnect(ada, bob) == True;
    view = get_person(ada);
    assert view is not None;
    assert view.connections == [];

    assert remove_person(bob) == True;
    assert get_person(bob) is None;
    assert remove_person(bob) == False;
}

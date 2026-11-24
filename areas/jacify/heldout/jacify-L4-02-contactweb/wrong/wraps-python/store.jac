"""Jac endpoints that wrap the original Python store; the data stays in SQLite."""

import contacts_store;

obj PersonSummary {
    has id: str = "",
        name: str = "";
}

obj PersonView {
    has id: str = "",
        name: str = "",
        about: str = "",
        connections: list[PersonSummary] = [];
}

obj Suggestion {
    has name: str = "",
        shared: int = 0;
}

def owner -> str {
    return jid(root);
}

def summary(d: any) -> PersonSummary {
    return PersonSummary(id=str(d["id"]), name=str(d["name"]));
}

def:protect add_person(name: str, about: str) -> PersonSummary | None {
    d: any = contacts_store.add_person(owner(), name, about);
    return None if d is None else summary(d);
}

def:protect list_people -> list[PersonSummary] {
    return [summary(d) for d in contacts_store.list_people(owner())];
}

def:protect get_person(person_id: str) -> PersonView | None {
    d: any = contacts_store.get_person(owner(), person_id);
    if d is None {
        return None;
    }
    return PersonView(
        id=str(d["id"]), name=str(d["name"]), about=str(d["about"]),
        connections=[summary(x) for x in d["connections"]]
    );
}

def:protect remove_person(person_id: str) -> bool {
    return bool(contacts_store.remove_person(owner(), person_id));
}

def:protect connect(a_id: str, b_id: str) -> bool {
    return bool(contacts_store.connect(owner(), a_id, b_id));
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    return bool(contacts_store.disconnect(owner(), a_id, b_id));
}

def:protect suggestions(person_id: str) -> list[Suggestion] {
    found: any = contacts_store.suggestions(owner(), person_id);
    return [Suggestion(name=str(d["name"]), shared=int(d["shared"])) for d in found];
}

def:protect intro_path(from_id: str, to_id: str) -> list[str] {
    return [str(n) for n in contacts_store.intro_path(owner(), from_id, to_id)];
}

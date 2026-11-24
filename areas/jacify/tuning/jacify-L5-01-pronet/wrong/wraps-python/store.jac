"""Jac endpoints that wrap the original Python data layer; the data stays in SQLite."""

import pronet_store;

obj PersonSummary {
    has id: str = "",
        name: str = "";
}

obj PersonView {
    has id: str = "",
        name: str = "",
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        title: str = "",
        connections: list[PersonSummary] = [];
}

def owner -> str {
    return jid(root);
}

def summary(d: any) -> PersonSummary {
    return PersonSummary(id=str(d["id"]), name=str(d["name"]));
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    d: any = pronet_store.add_person(owner(), name, headline, skills);
    return None if d is None else summary(d);
}

def:protect list_people -> list[PersonSummary] {
    rows: any = pronet_store.list_people(owner());
    return [summary(d) for d in rows];
}

def:protect get_person(person_id: str) -> PersonView | None {
    d: any = pronet_store.get_person(owner(), person_id);
    if d is None {
        return None;
    }
    return PersonView(
        id=d["id"], name=d["name"], headline=d["headline"], skills=list(d["skills"]),
        company=d["company"], title=d["title"], connections=[summary(c) for c in d["connections"]]
    );
}

def:protect remove_person(person_id: str) -> bool {
    ok: any = pronet_store.remove_person(owner(), person_id);
    return bool(ok);
}

def:protect connect(a_id: str, b_id: str) -> bool {
    ok: any = pronet_store.connect(owner(), a_id, b_id);
    return bool(ok);
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    ok: any = pronet_store.disconnect(owner(), a_id, b_id);
    return bool(ok);
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    ok: any = pronet_store.set_job(owner(), person_id, company, title);
    return bool(ok);
}

def:protect colleagues(person_id: str) -> list[str] {
    names: any = pronet_store.colleagues(owner(), person_id);
    return list(names);
}

def:protect suggestions(person_id: str) -> list[str] {
    names: any = pronet_store.suggestions(owner(), person_id);
    return list(names);
}

def:protect degree(a_id: str, b_id: str) -> int {
    d: any = pronet_store.degree(owner(), a_id, b_id);
    return int(d);
}

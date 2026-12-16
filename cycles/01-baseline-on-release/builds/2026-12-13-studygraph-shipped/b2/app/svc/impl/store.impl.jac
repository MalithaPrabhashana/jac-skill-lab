impl courses -> list[Course] {
    return [root --> [?:Course]];
}

impl course_of(id: str) -> Course {
    for c in courses() {
        if jid(c) == id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course does not exist.");
}

impl notes_of(c: Course) -> list[Note] {
    return [c --> [?:Note]];
}

impl note_of(c: Course, id: str) -> Note {
    for n in notes_of(c) {
        if jid(n) == id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note does not exist.");
}

impl clean_name(raw: str, what: str, most: int = 80) -> str {
    name = " ".join(raw.split());
    if name == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(name) > most {
        raise RemoteRejected(detail=f"Keep the {what}'s name under {most} characters.");
    }
    return name;
}

impl add_course(name: str) -> Course {
    for c in courses() {
        if c.name.lower() == name.lower() {
            raise RemoteRejected(detail=f"You already have a course called {c.name}.");
        }
    }
    return root ++> Course(name=name, created=time.time());
}

impl concepts_of(c: Course) -> list[Concept] {
    return [c --> [?:Concept]];
}

impl concept_named(c: Course, name: str) -> Concept | None {
    for k in concepts_of(c) {
        if same_name(k.name, name) {
            return k;
        }
    }
    return None;
}

impl links_of(c: Course) -> list[Linked] {
    found: list[Linked] = [];
    for k in concepts_of(c) {
        found.extend([edge k ->:Linked:->]);
    }
    return found;
}

impl can_link(a: Concept, b: Concept) -> bool {
    return a is not b and b not in [a ->:Linked:->] and a not in [b ->:Linked:->];
}

impl quizzes_of(c: Course) -> list[Quiz] {
    return [c --> [?:Quiz]];
}

impl turns_of(c: Course) -> list[Turn] {
    return [c --> [?:Turn]];
}

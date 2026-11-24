"""People and the connections between them, per user. A connection has no direction."""

node Person {
    has name: str,
        about: str;
}

edge Connection: Person --> Person {}

obj PersonSummary {
    has id: str,
        name: str;
}

obj PersonView {
    has id: str,
        name: str,
        about: str,
        connections: list[PersonSummary];
}

obj Suggestion {
    has name: str,
        shared: int;
}

def _people -> list[Person] {
    return [root -->][?:Person];
}

def _find_person(person_id: str) -> Person | None {
    for p in _people() {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _neighbours(p: Person) -> list[Person] {
    return [p ->:Connection:->];
}

def _summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def _summaries(people: list[Person]) -> list[PersonSummary] {
    ordered = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [_summary(p) for p in ordered];
}

def:protect add_person(name: str, about: str) -> PersonSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    for p in _people() {
        if p.name.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Person(name=clean, about=about.strip());
    return _summary(made);
}

def:protect list_people -> list[PersonSummary] {
    return _summaries(_people());
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = _find_person(person_id);
    if p is None {
        return None;
    }
    return PersonView(
        id=jid(p), name=p.name, about=p.about, connections=_summaries(_neighbours(p))
    );
}

def:protect remove_person(person_id: str) -> bool {
    p = _find_person(person_id);
    if p is None {
        return False;
    }
    del p;
    return True;
}

def:protect connect(person_id: str, other_id: str) -> bool {
    a = _find_person(person_id);
    b = _find_person(other_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if [edge a ->:Connection:-> b] {
        return False;
    }
    a +>:Connection:+> b;
    b +>:Connection:+> a;
    return True;
}

def:protect disconnect(person_id: str, other_id: str) -> bool {
    a = _find_person(person_id);
    b = _find_person(other_id);
    if a is None or b is None {
        return False;
    }
    existed = len([edge a ->:Connection:-> b]) > 0;
    del [edge a ->:Connection:-> b];
    del [edge b ->:Connection:-> a];
    return existed;
}

"""People the person is not connected to yet, ranked by how many connections they share."""
def:protect suggestions(person_id: str) -> list[Suggestion] {
    start = _find_person(person_id);
    if start is None {
        return [];
    }
    direct = _neighbours(start);
    direct_ids = [jid(p) for p in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for friend in direct {
        for other in _neighbours(friend) {
            oid = jid(other);
            if oid != jid(start) and oid not in direct_ids {
                counts[oid] = counts.get(oid, 0) + 1;
                names[oid] = other.name;
            }
        }
    }
    found = [Suggestion(name=names[i], shared=c) for (i, c) in counts.items()];
    return sorted(found, key=lambda (s: Suggestion) -> tuple { return (-s.shared, s.name.lower()); });
}

"""Names along a shortest chain of connections from one person to another, both ends included."""
def:protect intro_path(person_id: str, to_id: str) -> list[str] {
    start = _find_person(person_id);
    goal = _find_person(to_id);
    if start is None or goal is None {
        return [];
    }
    start_id = jid(start);
    goal_id = jid(goal);
    prev: dict[str, str | None] = {start_id: None};
    node_by_id: dict[str, Person] = {start_id: start};
    queue: list[Person] = [start];
    while len(queue) > 0 {
        cur = queue.pop(0);
        if jid(cur) == goal_id {
            break;
        }
        for nxt in _neighbours(cur) {
            nid = jid(nxt);
            if nid not in prev {
                prev[nid] = jid(cur);
                node_by_id[nid] = nxt;
                queue.append(nxt);
            }
        }
    }
    if goal_id not in prev {
        return [];
    }
    chain: list[str] = [];
    step: str | None = goal_id;
    while step is not None {
        chain.append(step);
        step = prev[step];
    }
    chain.reverse();
    return [node_by_id[i].name for i in chain];
}

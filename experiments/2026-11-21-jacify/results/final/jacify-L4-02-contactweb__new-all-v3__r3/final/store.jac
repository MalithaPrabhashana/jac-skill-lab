"""People and the connections between them, per user. A connection has no direction."""

node Person {
    has name: str,
        about: str;
}

edge Connected: Person --> Person {}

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

def _find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id { return p; }
    }
    return None;
}

def _neighbours(p: Person) -> list[Person] {
    return [p ->:Connected:->];
}

def _summaries(people: list[Person]) -> list[PersonSummary] {
    ordered = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [PersonSummary(id=jid(p), name=p.name) for p in ordered];
}

def:protect add_person(name: str, about: str) -> PersonSummary | None {
    clean = name.strip();
    if clean == "" { return None; }
    for p in [root -->][?:Person] {
        if p.name.lower() == clean.lower() { return None; }
    }
    person = root ++> Person(name=clean, about=about.strip());
    return PersonSummary(id=jid(person), name=clean);
}

def:protect list_people -> list[PersonSummary] {
    return _summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = _find_person(person_id);
    if p is None { return None; }
    return PersonView(
        id=jid(p),
        name=p.name,
        about=p.about,
        connections=_summaries(_neighbours(p)),
    );
}

def:protect remove_person(person_id: str) -> bool {
    p = _find_person(person_id);
    if p is None { return False; }
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = _find_person(a_id);
    b = _find_person(b_id);
    if a is None or b is None or jid(a) == jid(b) { return False; }
    if [edge a ->:Connected:-> b] { return False; }
    a +>:Connected:+> b;
    b +>:Connected:+> a;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = _find_person(a_id);
    b = _find_person(b_id);
    if a is None or b is None { return False; }
    if not [edge a ->:Connected:-> b] { return False; }
    del [edge a ->:Connected:-> b];
    del [edge b ->:Connected:-> a];
    return True;
}

def:protect suggestions(person_id: str) -> list[Suggestion] {
    # People the person is not connected to yet, ranked by how many connections they share.
    start = _find_person(person_id);
    if start is None { return []; }
    direct = _neighbours(start);
    direct_ids = [jid(n) for n in direct];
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
    found: list[Suggestion] = [];
    for oid in counts {
        found.append(Suggestion(name=names[oid], shared=counts[oid]));
    }
    return sorted(found, key=lambda (s: Suggestion) -> tuple[int, str] { return (-s.shared, s.name.lower()); });
}

def:protect intro_path(from_id: str, to_id: str) -> list[str] {
    # Names along a shortest chain of connections from one person to another, both ends included.
    start = _find_person(from_id);
    goal = _find_person(to_id);
    if start is None or goal is None { return []; }
    prev: dict[str, str | None] = {jid(start): None};
    node_by_id: dict[str, Person] = {jid(start): start};
    queue: list[Person] = [start];
    while queue {
        cur = queue.pop(0);
        if jid(cur) == jid(goal) { break; }
        for nxt in _neighbours(cur) {
            nid = jid(nxt);
            if nid not in prev {
                prev[nid] = jid(cur);
                node_by_id[nid] = nxt;
                queue.append(nxt);
            }
        }
    }
    if jid(goal) not in prev { return []; }
    chain: list[str] = [];
    step: str | None = jid(goal);
    while step is not None {
        chain.append(step);
        step = prev[step];
    }
    chain.reverse();
    return [node_by_id[i].name for i in chain];
}

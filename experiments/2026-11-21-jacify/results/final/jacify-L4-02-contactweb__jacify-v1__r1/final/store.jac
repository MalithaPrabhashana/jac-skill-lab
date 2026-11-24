"""People and the connections between them, per user. A connection has no direction."""

node Person {
    has name: str,
        about: str;
}

edge Knows: Person --> Person {}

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

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def neighbours(p: Person) -> list[Person] {
    return [p ->:Knows:->];
}

def connected(a: Person, b: Person) -> bool {
    bid = jid(b);
    for n in neighbours(a) {
        if jid(n) == bid {
            return True;
        }
    }
    return False;
}

def summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def summaries(people: list[Person]) -> list[PersonSummary] {
    ordered = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [summary(p) for p in ordered];
}

def:protect add_person(name: str, about: str) -> PersonSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    for p in [root -->][?:Person] {
        if p.name.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Person(name=clean, about=about.strip());
    return summary(made);
}

def:protect list_people() -> list[PersonSummary] {
    return summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    return PersonView(
        id=jid(p),
        name=p.name,
        about=p.about,
        connections=summaries(neighbours(p))
    );
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if connected(a, b) {
        return False;
    }
    a +>:Knows:+> b;
    b +>:Knows:+> a;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    if not connected(a, b) {
        return False;
    }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

#  People the person is not connected to yet, ranked by how many connections they share.
def:protect suggestions(person_id: str) -> list[Suggestion] {
    start = find_person(person_id);
    if start is None {
        return [];
    }
    direct = neighbours(start);
    direct_ids = [jid(d) for d in direct];
    start_id = jid(start);
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for friend in direct {
        for other in neighbours(friend) {
            oid = jid(other);
            if oid != start_id and oid not in direct_ids {
                counts[oid] = counts.get(oid, 0) + 1;
                names[oid] = other.name;
            }
        }
    }
    found: list[Suggestion] = [];
    for oid in counts.keys() {
        found.append(Suggestion(name=names[oid], shared=counts[oid]));
    }
    return sorted(found, key=lambda (s: Suggestion) -> tuple { return (-s.shared, s.name.lower()); });
}

#  Names along a shortest chain of connections from one person to another, both ends included.
def:protect intro_path(from_id: str, to_id: str) -> list[str] {
    start = find_person(from_id);
    goal = find_person(to_id);
    if start is None or goal is None {
        return [];
    }
    start_id = jid(start);
    goal_id = jid(goal);
    prev: dict[str, str | None] = {start_id: None};
    nodes: dict[str, Person] = {start_id: start};
    queue: list[Person] = [start];
    while len(queue) > 0 {
        cur = queue.pop(0);
        if jid(cur) == goal_id {
            break;
        }
        for nxt in neighbours(cur) {
            nid = jid(nxt);
            if nid not in prev {
                prev[nid] = jid(cur);
                nodes[nid] = nxt;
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
    return [nodes[i].name for i in chain];
}

"""People, connections and jobs for the logged-in user."""

node Person {
    has name: str,
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        title: str = "";
}

edge Connected: Person --> Person {}

obj PersonSummary {
    has id: str,
        name: str;
}

obj PersonView {
    has id: str,
        name: str,
        headline: str,
        skills: list[str],
        company: str = "",
        title: str = "",
        connections: list[PersonSummary] = [];
}

def clean_skills(skills: list[str]) -> list[str] {
    out: list[str] = [];
    for raw in skills {
        skill = raw.strip().lower();
        if skill and skill not in out {
            out.append(skill);
        }
    }
    return out;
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
    return [p ->:Connected:->] + [p <-:Connected:<-];
}

def are_connected(a: Person, b: Person) -> bool {
    return len([a ->:Connected:-> b]) > 0 or len([b ->:Connected:-> a]) > 0;
}

def to_summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def to_summaries(people: list[Person]) -> list[PersonSummary] {
    ranked = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [to_summary(p) for p in ranked];
}

def to_view(p: Person) -> PersonView {
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=p.company,
        title=p.title,
        connections=to_summaries(neighbours(p)),
    );
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean = name.strip();
    if not clean {
        return None;
    }
    key = clean.lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == key {
            return None;
        }
    }
    made = root ++> Person(name=clean, headline=headline.strip(), skills=clean_skills(skills));
    return to_summary(made);
}

def:protect list_people -> list[PersonSummary] {
    return to_summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    return None if p is None else to_view(p);
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    del [edge p ->:Connected:->];
    del [edge p <-:Connected:<-];
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if are_connected(a, b) {
        return False;
    }
    a +>:Connected():+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    if not are_connected(a, b) {
        return False;
    }
    del [edge a ->:Connected:-> b];
    del [edge b ->:Connected:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    name = company.strip();
    if p is None or not name {
        return False;
    }
    p.company = name;
    p.title = title.strip();
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None or not p.company {
        return [];
    }
    key = p.company.lower();
    others = [x for x in [root -->][?:Person] if jid(x) != jid(p) and x.company.lower() == key];
    ranked = sorted(others, key=lambda (o: Person) -> str { return o.name.lower(); });
    return [o.name for o in ranked];
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    mine = neighbours(p);
    mine_ids = [jid(m) for m in mine];
    mutual: dict[str, int] = {};
    names: dict[str, str] = {};
    for friend in mine {
        for other in neighbours(friend) {
            oid = jid(other);
            if oid == jid(p) or oid in mine_ids {
                continue;
            }
            mutual[oid] = mutual.get(oid, 0) + 1;
            names[oid] = other.name;
        }
    }
    ranked = sorted(
        mutual.keys(),
        key=lambda (pid: str) -> tuple[int, str, str] {
            return (-mutual[pid], names[pid].lower(), names[pid]);
        },
    );
    return [names[pid] for pid in ranked];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    dist: dict[str, int] = {jid(a): 0};
    queue: list[Person] = [a];
    while queue {
        current = queue.pop(0);
        if jid(current) == jid(b) {
            return dist[jid(current)];
        }
        for nxt in neighbours(current) {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = dist[jid(current)] + 1;
                queue.append(nxt);
            }
        }
    }
    return -1;
}

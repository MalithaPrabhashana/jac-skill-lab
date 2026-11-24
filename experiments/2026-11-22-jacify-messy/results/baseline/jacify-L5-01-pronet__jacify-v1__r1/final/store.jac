"""People, their connections and jobs, and the shape of the network: one owner's own graph."""

node Person {
    has name: str,
        name_key: str,
        headline: str = "",
        skills: list[str] = [];
}

node Company {
    has name: str,
        name_key: str;
}

edge WorksAt: Person --> Company {
    has title: str = "";
}

edge Connects: Person --> Person {}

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

def all_people -> list[Person] {
    return [root -->][?:Person];
}

def neighbours(person: Person) -> list[Person] {
    out: list[Person] = [];
    out.extend([person ->:Connects:->]);
    out.extend([person <-:Connects:<-]);
    return out;
}

def connected(a: Person, b: Person) -> bool {
    for n in neighbours(a) {
        if jid(n) == jid(b) {
            return True;
        }
    }
    return False;
}

def to_summary(person: Person) -> PersonSummary {
    return PersonSummary(id=jid(person), name=person.name);
}

def to_summaries(people: list[Person]) -> list[PersonSummary] {
    ordered = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [to_summary(p) for p in ordered];
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean = name.strip();
    if not clean {
        return None;
    }
    key = clean.lower();
    for p in [root -->][?:Person] {
        if p.name_key == key {
            return None;
        }
    }
    made = root ++> Person(name=clean, name_key=key, headline=headline.strip(), skills=clean_skills(skills));
    return to_summary(made);
}

def:protect list_people -> list[PersonSummary] {
    return to_summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = find_person(person_id);
    if person is None {
        return None;
    }
    company = "";
    title = "";
    companies = [person ->:WorksAt:->];
    if companies {
        comp = companies[0];
        edges = [edge person ->:WorksAt:-> comp];
        company = comp.name;
        if edges {
            title = edges[0].title;
        }
    }
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=list(person.skills),
        company=company,
        title=title,
        connections=to_summaries(neighbours(person)),
    );
}

def:protect remove_person(person_id: str) -> bool {
    person = find_person(person_id);
    if person is None {
        return False;
    }
    del person;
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
    a +>:Connects():+> b;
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
    del [edge a ->:Connects:-> b];
    del [edge b ->:Connects:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    person = find_person(person_id);
    name = company.strip();
    if person is None or not name {
        return False;
    }
    key = name.lower();
    target: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name_key == key {
            target = c;
        }
    }
    if target is None {
        target = root ++> Company(name=name, name_key=key);
    }
    del [edge person ->:WorksAt:->];
    person +>:WorksAt(title=title.strip()):+> target;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    companies = [person ->:WorksAt:->];
    if not companies {
        return [];
    }
    company = companies[0];
    mates: list[Person] = [];
    for c in [company <-:WorksAt:<-] {
        if jid(c) != jid(person) {
            mates.append(c);
        }
    }
    mates = sorted(mates, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in mates];
}

def:protect suggestions(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    mine = neighbours(person);
    mine_ids: list[str] = [jid(p) for p in mine];
    mutual: dict[str, int] = {};
    names: dict[str, str] = {};
    for friend in mine {
        for other in neighbours(friend) {
            oid = jid(other);
            if oid == jid(person) or oid in mine_ids {
                continue;
            }
            if oid in mutual {
                mutual[oid] = mutual[oid] + 1;
            } else {
                mutual[oid] = 1;
            }
            names[oid] = other.name;
        }
    }
    ranked = sorted(
        mutual.keys(),
        key=lambda (pid: str) -> tuple[int, str, str] { return (-mutual[pid], names[pid].lower(), names[pid]); }
    );
    return [names[pid] for pid in ranked];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    bid = jid(b);
    dist: dict[str, int] = {jid(a): 0};
    queue: list[Person] = [a];
    while queue {
        current = queue.pop(0);
        cid = jid(current);
        if cid == bid {
            return dist[cid];
        }
        for nxt in neighbours(current) {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = dist[cid] + 1;
                queue.append(nxt);
            }
        }
    }
    return -1;
}

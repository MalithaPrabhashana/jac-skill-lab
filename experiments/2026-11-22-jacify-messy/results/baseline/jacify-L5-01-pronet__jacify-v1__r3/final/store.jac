"""People, connections, jobs and the shape of the network, for the logged-in user."""

node Person {
    has name: str;
    has name_key: str;
    has headline: str = "";
    has skills: list[str] = [];
}

node Company {
    has name: str;
    has name_key: str;
}

edge Connected: Person --> Person {}
edge WorksAt: Person --> Company { has title: str = ""; }

obj PersonSummary {
    has id: str;
    has name: str;
}

obj PersonView {
    has id: str;
    has name: str;
    has headline: str;
    has skills: list[str];
    has company: str = "";
    has title: str = "";
    has connections: list[PersonSummary] = [];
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

def by_name_key(name_key: str) -> Person | None {
    for p in [root -->][?:Person] {
        if p.name_key == name_key {
            return p;
        }
    }
    return None;
}

def find_company(name_key: str) -> Company | None {
    for c in [root -->][?:Company] {
        if c.name_key == name_key {
            return c;
        }
    }
    return None;
}

def get_or_create_company(name: str) -> Company {
    existing = find_company(name.lower());
    if existing is not None {
        return existing;
    }
    return root ++> Company(name=name, name_key=name.lower());
}

def neighbours(person: Person) -> list[Person] {
    return [person ->:Connected:->] + [person <-:Connected:<-];
}

def job_of(person: Person) -> tuple[str, str] {
    companies = [person ->:WorksAt:->];
    if len(companies) == 0 {
        return ("", "");
    }
    edges = [edge person ->:WorksAt:->];
    return (companies[0].name, edges[0].title);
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
    if not clean or by_name_key(clean.lower()) is not None {
        return None;
    }
    person = root ++> Person(
        name=clean,
        name_key=clean.lower(),
        headline=headline.strip(),
        skills=clean_skills(skills),
    );
    return to_summary(person);
}

def:protect list_people -> list[PersonSummary] {
    return to_summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = find_person(person_id);
    if person is None {
        return None;
    }
    job = job_of(person);
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=person.skills,
        company=job[0],
        title=job[1],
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
    if len([edge a ->:Connected:-> b]) > 0 or len([edge b ->:Connected:-> a]) > 0 {
        return False;
    }
    a +>:Connected:+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    if len([edge a ->:Connected:-> b]) == 0 and len([edge b ->:Connected:-> a]) == 0 {
        return False;
    }
    del [edge a ->:Connected:-> b];
    del [edge b ->:Connected:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    person = find_person(person_id);
    name = company.strip();
    if person is None or not name {
        return False;
    }
    del [edge person ->:WorksAt:->];
    comp = get_or_create_company(name);
    person +>:WorksAt(title=title.strip()):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    companies = [person ->:WorksAt:->];
    if len(companies) == 0 {
        return [];
    }
    company = companies[0];
    others: list[Person] = [];
    for p in [company <-:WorksAt:<-] {
        if jid(p) != jid(person) {
            others.append(p);
        }
    }
    ordered = sorted(others, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in ordered];
}

def:protect suggestions(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    mine = neighbours(person);
    mine_ids = [jid(p) for p in mine];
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
    ids = list(mutual.keys());
    ranked = sorted(ids, key=lambda (pid: str) -> tuple[int, str, str] {
        return (-mutual[pid], names[pid].lower(), names[pid]);
    });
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
    while len(queue) > 0 {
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

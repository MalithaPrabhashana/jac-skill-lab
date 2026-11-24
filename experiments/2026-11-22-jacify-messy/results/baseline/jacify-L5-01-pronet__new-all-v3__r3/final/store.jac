"""People, companies, connections and the network questions about them (colleagues, suggestions,
degrees of separation) for the logged-in user."""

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

edge WorksAt: Person --> Company {
    has title: str = "";
}

edge Connected: Person --> Person {
    has to_id: str;
}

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

def to_summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def to_summaries(people: list[Person]) -> list[PersonSummary] {
    ranked = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [to_summary(p) for p in ranked];
}

def neighbours(p: Person) -> list[Person] {
    return [p ->:Connected:->] + [p <-:Connected:<-];
}

def already_connected(a: Person, b: Person) -> bool {
    if [edge a ->:Connected:to_id == jid(b):->] {
        return True;
    }
    if [edge b ->:Connected:to_id == jid(a):->] {
        return True;
    }
    return False;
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
    person = root ++> Person(
        name=clean, name_key=key, headline=headline.strip(), skills=clean_skills(skills)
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
    works = [person ->:WorksAt:->];
    company_name = "";
    job_title = "";
    if works {
        company_name = works[0].name;
        edges = [edge person ->:WorksAt:->];
        job_title = edges[0].title;
    }
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=person.skills,
        company=company_name,
        title=job_title,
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
    if already_connected(a, b) {
        return False;
    }
    a +>:Connected(to_id=jid(b)):+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    fwd = [edge a ->:Connected:to_id == jid(b):->];
    if fwd {
        del fwd;
        return True;
    }
    back = [edge b ->:Connected:to_id == jid(a):->];
    if back {
        del back;
        return True;
    }
    return False;
}

def get_or_create_company(name: str) -> Company {
    key = name.lower();
    for c in [root -->][?:Company] {
        if c.name_key == key {
            return c;
        }
    }
    return root ++> Company(name=name, name_key=key);
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    person = find_person(person_id);
    name = company.strip();
    if person is None or not name {
        return False;
    }
    target = get_or_create_company(name);
    del [edge person ->:WorksAt:->];
    person +>:WorksAt(title=title.strip()):+> target;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    works = [person ->:WorksAt:->];
    if not works {
        return [];
    }
    company = works[0];
    others = [p for p in [company <-:WorksAt:<-] if jid(p) != jid(person)];
    others = sorted(others, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in others];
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
            mutual[oid] = mutual.get(oid, 0) + 1;
            names[oid] = other.name;
        }
    }
    ranked = sorted(
        list(mutual.keys()),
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

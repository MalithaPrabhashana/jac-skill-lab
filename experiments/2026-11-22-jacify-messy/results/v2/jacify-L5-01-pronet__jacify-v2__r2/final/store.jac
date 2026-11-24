"""People, connections and jobs for the logged-in user."""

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

node Post {
    has text: str,
        seq: int;
}

edge Connected: Person --> Person {}

edge Employed: Person --> Company {
    has title: str = "";
}

edge Wrote: Person --> Post {}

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

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def neighbours(person: Person) -> list[Person] {
    return [person ->:Connected:->] + [person <-:Connected:<-];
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

def company_of(person: Person) -> Company | None {
    found = [person ->:Employed:->];
    return found[0] if found else None;
}

def title_of(person: Person) -> str {
    found = [edge person ->:Employed:->];
    return found[0].title if found else "";
}

def to_summaries(people: list[Person]) -> list[PersonSummary] {
    ordered = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [PersonSummary(id=jid(p), name=p.name) for p in ordered];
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
    person = root ++> Person(name=clean, name_key=key, headline=headline.strip(), skills=clean_skills(skills));
    return PersonSummary(id=jid(person), name=person.name);
}

def:protect list_people() -> list[PersonSummary] {
    return to_summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = find_person(person_id);
    if person is None {
        return None;
    }
    company = company_of(person);
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=person.skills,
        company=company.name if company else "",
        title=title_of(person),
        connections=to_summaries(neighbours(person)),
    );
}

def:protect remove_person(person_id: str) -> bool {
    person = find_person(person_id);
    if person is None {
        return False;
    }
    for post in [person ->:Wrote:->] {
        del post;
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
    if [edge a ->:Connected:-> b] or [edge b ->:Connected:-> a] {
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
    forward = [edge a ->:Connected:-> b];
    backward = [edge b ->:Connected:-> a];
    if not forward and not backward {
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
    key = name.lower();
    target: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name_key == key {
            target = c;
            break;
        }
    }
    if target is None {
        target = root ++> Company(name=name, name_key=key);
    }
    del [edge person ->:Employed:->];
    person +>:Employed(title=title.strip()):+> target;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    company = company_of(person);
    if company is None {
        return [];
    }
    others = [p for p in [company <-:Employed:<-] if jid(p) != jid(person)];
    others_sorted = sorted(others, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in others_sorted];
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
    ranked = sorted(mutual.keys(), key=lambda (pid: str) -> tuple[int, str, str] {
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

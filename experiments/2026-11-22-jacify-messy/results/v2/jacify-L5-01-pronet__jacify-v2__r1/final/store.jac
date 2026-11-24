"""People, connections and jobs for the logged-in user."""

node Person {
    has name: str;
    has name_key: str;
    has headline: str = "";
    has skills: list[str] = [];
    has company: str = "";
    has company_key: str = "";
    has title: str = "";
}

node Post {
    has text: str;
    has seq: int = 0;
}

edge Connected: Person --> Person {}
edge Authored: Person --> Post {}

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
    person = root ++> Person(
        name=clean,
        name_key=key,
        headline=headline.strip(),
        skills=clean_skills(skills),
    );
    return PersonSummary(id=jid(person), name=person.name);
}

def:protect list_people -> list[PersonSummary] {
    return to_summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = find_person(person_id);
    if person is None {
        return None;
    }
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=person.skills,
        company=person.company,
        title=person.title,
        connections=to_summaries(neighbours(person)),
    );
}

def:protect remove_person(person_id: str) -> bool {
    person = find_person(person_id);
    if person is None {
        return False;
    }
    for post in [person ->:Authored:->] {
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
    if not [edge a ->:Connected:-> b] and not [edge b ->:Connected:-> a] {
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
    canonical = name;
    for p in [root -->][?:Person] {
        if p.company_key == key {
            canonical = p.company;
            break;
        }
    }
    person.company = canonical;
    person.company_key = key;
    person.title = title.strip();
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None or not person.company_key {
        return [];
    }
    mates = [
        p for p in [root -->][?:Person]
        if p.company_key == person.company_key and jid(p) != jid(person)
    ];
    ordered = sorted(mates, key=lambda (p: Person) -> str { return p.name.lower(); });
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
            mutual[oid] = mutual.get(oid, 0) + 1;
            names[oid] = other.name;
        }
    }
    ranked = sorted(
        mutual.keys(),
        key=lambda (pid: str) -> tuple[int, str, str] { return (-mutual[pid], names[pid].lower(), names[pid]); },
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
            if jid(nxt) not in dist {
                dist[jid(nxt)] = dist[jid(current)] + 1;
                queue.append(nxt);
            }
        }
    }
    return -1;
}

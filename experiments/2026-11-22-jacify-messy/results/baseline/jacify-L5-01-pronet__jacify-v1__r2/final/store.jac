"""People, connections, jobs-at-companies and the network's shape, for the logged-in user."""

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

edge Connection: Person --> Person {}
edge Employment: Person --> Company { has title: str = ""; }

obj PersonSummary { has id: str; has name: str; }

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
    for p in [root --> ][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def find_or_create_company(name: str) -> Company {
    key = name.lower();
    for c in [root --> ][?:Company] {
        if c.name_key == key {
            return c;
        }
    }
    return root ++> Company(name=name, name_key=key);
}

def person_neighbours(person: Person) -> list[Person] {
    return [person ->:Connection:->] + [person <-:Connection:<-];
}

def by_name_lower(p: Person) -> str {
    return p.name.lower();
}

def to_summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def to_summaries(people: list[Person]) -> list[PersonSummary] {
    ranked = sorted(people, key=by_name_lower);
    return [to_summary(p) for p in ranked];
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean = name.strip();
    if not clean {
        return None;
    }
    key = clean.lower();
    for p in [root --> ][?:Person] {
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
    return to_summary(person);
}

def:protect list_people -> list[PersonSummary] {
    return to_summaries([root --> ][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = find_person(person_id);
    if person is None {
        return None;
    }
    companies = [person ->:Employment:->];
    company = "";
    title = "";
    if companies {
        edges = [edge person ->:Employment:->];
        company = companies[0].name;
        title = edges[0].title;
    }
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=person.skills,
        company=company,
        title=title,
        connections=to_summaries(person_neighbours(person)),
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
    if [edge a ->:Connection:-> b] or [edge b ->:Connection:-> a] {
        return False;
    }
    a +>:Connection():+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    if [edge a ->:Connection:-> b] {
        del [edge a ->:Connection:-> b];
        return True;
    }
    if [edge b ->:Connection:-> a] {
        del [edge b ->:Connection:-> a];
        return True;
    }
    return False;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    person = find_person(person_id);
    name = company.strip();
    if person is None or not name {
        return False;
    }
    target = find_or_create_company(name);
    if [edge person ->:Employment:->] {
        del [edge person ->:Employment:->];
    }
    person +>:Employment(title=title.strip()):+> target;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    companies = [person ->:Employment:->];
    if not companies {
        return [];
    }
    company = companies[0];
    others = [p for p in [company <-:Employment:<-] if jid(p) != jid(person)];
    ranked = sorted(others, key=by_name_lower);
    return [p.name for p in ranked];
}

def:protect suggestions(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    mine = person_neighbours(person);
    mine_ids = [jid(p) for p in mine];
    mutual: dict[str, int] = {};
    people_by_id: dict[str, Person] = {};
    for friend in mine {
        for other in person_neighbours(friend) {
            oid = jid(other);
            if oid == jid(person) or oid in mine_ids {
                continue;
            }
            mutual[oid] = mutual.get(oid, 0) + 1;
            people_by_id[oid] = other;
        }
    }
    ids = list(mutual.keys());
    by_name = sorted(ids, key=lambda (pid: str) -> str { return people_by_id[pid].name.lower(); });
    ranked = sorted(by_name, key=lambda (pid: str) -> int { return -mutual[pid]; });
    return [people_by_id[pid].name for pid in ranked];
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
        for nxt in person_neighbours(current) {
            if jid(nxt) not in dist {
                dist[jid(nxt)] = dist[jid(current)] + 1;
                queue.append(nxt);
            }
        }
    }
    return -1;
}

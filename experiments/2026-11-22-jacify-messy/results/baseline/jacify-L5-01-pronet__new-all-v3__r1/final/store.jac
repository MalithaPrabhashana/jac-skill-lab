"""People, their connections and jobs, for the logged-in user's own network."""

node Person {
    has name: str;
    has headline: str = "";
    has skills: list[str] = [];
}

node Company {
    has name: str;
}

node Post {
    has text: str;
    has seq: int;
}

node Counter {
    has value: int = 0;
}

edge Connected: Person --> Person {}
edge WorksAt: Person --> Company { has title: str = ""; }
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

def find_company(name: str) -> Company | None {
    key = name.strip().lower();
    for c in [root -->][?:Company] {
        if c.name.lower() == key {
            return c;
        }
    }
    return None;
}

def to_summary(person: Person) -> PersonSummary {
    return PersonSummary(id=jid(person), name=person.name);
}

def sorted_summaries(people: list[Person]) -> list[PersonSummary] {
    ordered = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [to_summary(p) for p in ordered];
}

def neighbours(person: Person) -> list[Person] {
    out_nodes = [person ->:Connected:->];
    in_nodes = [person <-:Connected:<-];
    return out_nodes + in_nodes;
}

def next_post_seq -> int {
    counters = [root -->][?:Counter];
    counter = counters[0] if counters else root ++> Counter();
    counter.value += 1;
    return counter.value;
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
    person = root ++> Person(name=clean, headline=headline.strip(), skills=clean_skills(skills));
    return to_summary(person);
}

def:protect list_people -> list[PersonSummary] {
    return sorted_summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = find_person(person_id);
    if person is None {
        return None;
    }
    companies = [person ->:WorksAt:->];
    edges = [edge person ->:WorksAt:->];
    company_name = companies[0].name if companies else "";
    title = edges[0].title if edges else "";
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=list(person.skills),
        company=company_name,
        title=title,
        connections=sorted_summaries(neighbours(person)),
    );
}

def:protect remove_person(person_id: str) -> bool {
    person = find_person(person_id);
    if person is None {
        return False;
    }
    for post in [person ->:Authored:->][?:Post] {
        del post;
    }
    del [edge person ->:Authored:->];
    del [edge person ->:Connected:->];
    del [edge person <-:Connected:<-];
    del [edge person ->:WorksAt:->];
    del person;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    for other in neighbours(a) {
        if jid(other) == jid(b) {
            return False;
        }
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
    found = False;
    out_nodes = [a ->:Connected:->];
    out_edges = [edge a ->:Connected:->];
    for i in range(len(out_nodes)) {
        if jid(out_nodes[i]) == jid(b) {
            del out_edges[i];
            found = True;
        }
    }
    in_nodes = [a <-:Connected:<-];
    in_edges = [edge a <-:Connected:<-];
    for i in range(len(in_nodes)) {
        if jid(in_nodes[i]) == jid(b) {
            del in_edges[i];
            found = True;
        }
    }
    return found;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    person = find_person(person_id);
    name = company.strip();
    if person is None or not name {
        return False;
    }
    target = find_company(name);
    if target is None {
        target = root ++> Company(name=name);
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
    mates = [p.name for p in [company <-:WorksAt:<-][?:Person] if jid(p) != jid(person)];
    return sorted(mates, key=lambda (n: str) -> str { return n.lower(); });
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
    ranked = sorted(list(mutual.keys()), key=lambda (pid: str) -> str { return names[pid].lower(); });
    ranked = sorted(ranked, key=lambda (pid: str) -> int { return -mutual[pid]; });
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
        current = queue[0];
        queue = queue[1:];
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

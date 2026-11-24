node Person {
    has name: str,
        headline: str,
        skills: list[str];
}

node Company {
    has name: str;
}

edge Knows: Person --> Person {}
edge WorksAt: Person --> Company { has title: str; }

obj PersonSummary {
    has id: str,
        name: str;
}

obj PersonView {
    has id: str,
        name: str,
        headline: str,
        skills: list[str],
        company: str,
        title: str,
        connections: list[PersonSummary];
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def person_summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def connections_of(p: Person) -> list[Person] {
    out: list[Person] = [p ->:Knows:->];
    inn: list[Person] = [p <-:Knows:<-];
    all: list[Person] = out + inn;
    seen: list[Person] = [];
    for o in all {
        if o not in seen {
            seen.append(o);
        }
    }
    return seen;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean_name: str = name.strip();
    if not clean_name {
        return None;
    }
    for p in [root -->][?:Person] {
        if p.name.lower() == clean_name.lower() {
            return None;
        }
    }
    clean_skills: list[str] = [];
    for s in skills {
        cs: str = s.strip().lower();
        if not cs {
            continue;
        }
        if cs not in clean_skills {
            clean_skills.append(cs);
        }
    }
    p: Person = Person(name=clean_name, headline=headline.strip(), skills=clean_skills);
    root ++> p;
    return person_summary(p);
}

def:protect list_people() -> list[PersonSummary] {
    people: list[Person] = [root -->][?:Person];
    sorted_people: list[Person] = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [person_summary(p) for p in sorted_people];
}

def:protect get_person(person_id: str) -> PersonView | None {
    p: Person | None = find_person(person_id);
    if p is None {
        return None;
    }
    company_name: str = "";
    job_title: str = "";
    works: list[Company] = [p ->:WorksAt:->];
    if works {
        edges: list[WorksAt] = [edge p ->:WorksAt:->];
        company_name = works[0].name;
        job_title = edges[0].title;
    }
    conns: list[Person] = connections_of(p);
    sorted_conns: list[Person] = sorted(conns, key=lambda (c: Person) -> str { return c.name.lower(); });
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=job_title,
        connections=[person_summary(c) for c in sorted_conns]
    );
}

def:protect remove_person(person_id: str) -> bool {
    p: Person | None = find_person(person_id);
    if p is None {
        return False;
    }
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    if a_id == b_id {
        return False;
    }
    a: Person | None = find_person(a_id);
    b: Person | None = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    for c in connections_of(a) {
        if jid(c) == b_id {
            return False;
        }
    }
    a +>:Knows():+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a: Person | None = find_person(a_id);
    b: Person | None = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    forward: list[Knows] = [edge a ->:Knows:-> b];
    backward: list[Knows] = [edge b ->:Knows:-> a];
    if not forward and not backward {
        return False;
    }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p: Person | None = find_person(person_id);
    clean_company: str = company.strip();
    if p is None or not clean_company {
        return False;
    }
    clean_title: str = title.strip();
    comp: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == clean_company.lower() {
            comp = c;
            break;
        }
    }
    if comp is None {
        comp = Company(name=clean_company);
        root ++> comp;
    }
    del [edge p ->:WorksAt:->];
    p +>:WorksAt(title=clean_title):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p: Person | None = find_person(person_id);
    if p is None {
        return [];
    }
    works: list[Company] = [p ->:WorksAt:->];
    if not works {
        return [];
    }
    comp: Company = works[0];
    mates: list[Person] = [comp <-:WorksAt:<-];
    names: list[str] = [m.name for m in mates if jid(m) != person_id];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p: Person | None = find_person(person_id);
    if p is None {
        return [];
    }
    direct: list[Person] = connections_of(p);
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for cand in connections_of(d) {
            cid: str = jid(cand);
            if cid == person_id or cid in direct_ids {
                continue;
            }
            counts[cid] = counts.get(cid, 0) + 1;
            names[cid] = cand.name;
        }
    }
    ids: list[str] = list(counts.keys());
    sorted_ids: list[str] = sorted(ids, key=lambda (i: str) -> tuple[int, str] { return (-counts[i], names[i].lower()); });
    return [names[i] for i in sorted_ids];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a: Person | None = find_person(a_id);
    b: Person | None = find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    if a_id == b_id {
        return 0;
    }
    visited: list[str] = [a_id];
    frontier: list[Person] = [a];
    dist: int = 0;
    while frontier {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in connections_of(node) {
                nid: str = jid(nb);
                if nid == b_id {
                    return dist;
                }
                if nid not in visited {
                    visited.append(nid);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

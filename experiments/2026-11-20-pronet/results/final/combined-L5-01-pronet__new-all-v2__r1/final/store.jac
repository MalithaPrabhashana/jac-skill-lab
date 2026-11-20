node Person {
    has name: str,
        headline: str,
        skills: list[str] = [];
}

node Company {
    has name: str;
}

edge Knows: Person --> Person {}

edge WorksAt: Person --> Company {
    has title: str;
}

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

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean_name = name.strip();
    if not clean_name {
        return None;
    }
    for p in [root -->][?:Person] {
        if p.name.lower() == clean_name.lower() {
            return None;
        }
    }
    clean_skills: list[str] = [];
    seen: list[str] = [];
    for s in skills {
        cs = s.strip().lower();
        if not cs {
            continue;
        }
        if cs in seen {
            continue;
        }
        seen.append(cs);
        clean_skills.append(cs);
    }
    p = root ++> Person(name=clean_name, headline=headline.strip(), skills=clean_skills);
    return person_summary(p);
}

def:protect list_people() -> list[PersonSummary] {
    people = [root -->][?:Person];
    ordered = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [person_summary(p) for p in ordered];
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    company_name = "";
    job_title = "";
    works = [p ->:WorksAt:->];
    if len(works) > 0 {
        company_name = works[0].name;
        edges = [edge p ->:WorksAt:->];
        job_title = edges[0].title;
    }
    conn_people = connected_people(p);
    conn_sorted = sorted(conn_people, key=lambda (q: Person) -> str { return q.name.lower(); });
    conns = [person_summary(q) for q in conn_sorted];
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=job_title,
        connections=conns
    );
}

def connected_people(p: Person) -> list[Person] {
    out_people = [p ->:Knows:->];
    in_people = [p <-:Knows:<-];
    result: list[Person] = [];
    for q in out_people {
        if q not in result {
            result.append(q);
        }
    }
    for q in in_people {
        if q not in result {
            result.append(q);
        }
    }
    return result;
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    del [edge p -->];
    del [edge p <--];
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    if a_id == b_id {
        return False;
    }
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    if b in connected_people(a) {
        return False;
    }
    a +>:Knows():+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    forward = [edge a ->:Knows:-> b];
    backward = [edge b ->:Knows:-> a];
    if len(forward) == 0 and len(backward) == 0 {
        return False;
    }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    clean_company = company.strip();
    if not clean_company {
        return False;
    }
    clean_title = title.strip();
    comp: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == clean_company.lower() {
            comp = c;
            break;
        }
    }
    if comp is None {
        comp = root ++> Company(name=clean_company);
    }
    del [edge p ->:WorksAt:->];
    p +>:WorksAt(title=clean_title):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    works = [p ->:WorksAt:->];
    if len(works) == 0 {
        return [];
    }
    comp = works[0];
    others = [comp <-:WorksAt:<-];
    names = [o.name for o in others if jid(o) != person_id];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = connected_people(p);
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for q in connected_people(d) {
            qid = jid(q);
            if qid == person_id {
                continue;
            }
            if qid in direct_ids {
                continue;
            }
            if qid in counts {
                counts[qid] = counts[qid] + 1;
            } else {
                counts[qid] = 1;
                names[qid] = q.name;
            }
        }
    }
    ids = list(counts.keys());
    ids_sorted = sorted(ids, key=lambda (i: str) -> tuple[int, str] { return (-counts[i], names[i].lower()); });
    return [names[i] for i in ids_sorted];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    if a_id == b_id {
        return 0;
    }
    frontier: list[Person] = [a];
    seen_ids: list[str] = [a_id];
    dist = 0;
    while len(frontier) > 0 {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in connected_people(node) {
                nid = jid(nb);
                if nid in seen_ids {
                    continue;
                }
                if nid == b_id {
                    return dist;
                }
                seen_ids.append(nid);
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

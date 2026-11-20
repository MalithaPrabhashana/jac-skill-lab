node Person {
    has name: str;
    has headline: str;
    has skills: list[str];
}

node Company {
    has name: str;
}

edge Knows: Person --> Person {}

edge WorksAt: Person --> Company {
    has title: str;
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
    has company: str;
    has title: str;
    has connections: list[PersonSummary];
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def are_connected(a: Person, b: Person) -> bool {
    return len([edge a ->:Knows:-> b]) > 0 or len([edge b ->:Knows:-> a]) > 0;
}

def connections_of(p: Person) -> list[Person] {
    result: list[Person] = [];
    seen: list[str] = [];
    for n in [p ->:Knows:->] {
        if jid(n) not in seen {
            result.append(n);
            seen.append(jid(n));
        }
    }
    for n in [p <-:Knows:<-] {
        if jid(n) not in seen {
            result.append(n);
            seen.append(jid(n));
        }
    }
    return result;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    nm = name.strip();
    hl = headline.strip();
    if not nm {
        return None;
    }
    for p in [root -->][?:Person] {
        if p.name.lower() == nm.lower() {
            return None;
        }
    }
    cleaned: list[str] = [];
    for s in skills {
        cs = s.strip().lower();
        if not cs {
            continue;
        }
        if cs in cleaned {
            continue;
        }
        cleaned.append(cs);
    }
    person = Person(name=nm, headline=hl, skills=cleaned);
    root ++> person;
    return PersonSummary(id=jid(person), name=person.name);
}

def:protect list_people -> list[PersonSummary] {
    people = [root -->][?:Person];
    summaries = [PersonSummary(id=jid(p), name=p.name) for p in people];
    return sorted(summaries, key=lambda (s: PersonSummary) -> str { return s.name.lower(); });
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    comp_name = "";
    job_title = "";
    works = [p ->:WorksAt:->];
    if len(works) > 0 {
        comp = works[0];
        comp_name = comp.name;
        edges = [edge p ->:WorksAt:-> comp];
        if len(edges) > 0 {
            job_title = edges[0].title;
        }
    }
    conns = connections_of(p);
    summaries = [PersonSummary(id=jid(c), name=c.name) for c in conns];
    summaries_sorted = sorted(summaries, key=lambda (s: PersonSummary) -> str { return s.name.lower(); });
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=comp_name,
        title=job_title,
        connections=summaries_sorted
    );
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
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
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    if are_connected(a, b) {
        return False;
    }
    a +>:Knows:+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    found: bool = False;
    if len([edge a ->:Knows:-> b]) > 0 {
        del [edge a ->:Knows:-> b];
        found = True;
    }
    if len([edge b ->:Knows:-> a]) > 0 {
        del [edge b ->:Knows:-> a];
        found = True;
    }
    return found;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    comp_name = company.strip();
    ttl = title.strip();
    if p is None or not comp_name {
        return False;
    }
    if len([p ->:WorksAt:->]) > 0 {
        del [edge p ->:WorksAt:->];
    }
    comp: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == comp_name.lower() {
            comp = c;
            break;
        }
    }
    if comp is None {
        comp = Company(name=comp_name);
        root ++> comp;
    }
    p +>:WorksAt(title=ttl):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    companies = [p ->:WorksAt:->];
    if len(companies) == 0 {
        return [];
    }
    comp = companies[0];
    names: list[str] = [];
    for other in [comp <-:WorksAt:<-] {
        if jid(other) != jid(p) {
            names.append(other.name);
        }
    }
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = connections_of(p);
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for cand in connections_of(d) {
            cid = jid(cand);
            if cid == jid(p) {
                continue;
            }
            if cid in direct_ids {
                continue;
            }
            if cid not in counts {
                counts[cid] = 0;
                names[cid] = cand.name;
            }
            counts[cid] = counts[cid] + 1;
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
    if jid(a) == jid(b) {
        return 0;
    }
    visited: list[str] = [jid(a)];
    frontier: list[Person] = [a];
    dist: int = 0;
    while len(frontier) > 0 {
        dist = dist + 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for n in connections_of(node) {
                nid = jid(n);
                if nid == jid(b) {
                    return dist;
                }
                if nid not in visited {
                    visited.append(nid);
                    next_frontier.append(n);
                }
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

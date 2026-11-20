node Person {
    has name: str;
    has headline: str;
    has skills: list[str];
}

node Company {
    has name: str;
}

node Post {
    has text: str;
    has seq: int = 0;
}

edge Knows: Person --> Person {}

edge WorksAt: Person --> Company {
    has title: str;
}

edge Wrote: Person --> Post {}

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

def knows_neighbors(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def are_connected(a: Person, b: Person) -> bool {
    return b in knows_neighbors(a);
}

def job_of(p: Person) -> tuple[str, str] {
    companies = [p ->:WorksAt:->];
    if not companies {
        return ("", "");
    }
    edges = [edge p ->:WorksAt:->];
    return (companies[0].name, edges[0].title);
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
        sk = s.strip().lower();
        if not sk {
            continue;
        }
        if sk in cleaned {
            continue;
        }
        cleaned.append(sk);
    }
    p = root ++> Person(name=nm, headline=hl, skills=cleaned);
    return PersonSummary(id=jid(p), name=p.name);
}

def:protect list_people() -> list[PersonSummary] {
    people = [root -->][?:Person];
    people = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [PersonSummary(id=jid(p), name=p.name) for p in people];
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    job = job_of(p);
    conns = sorted(knows_neighbors(p), key=lambda (x: Person) -> str { return x.name.lower(); });
    summaries = [PersonSummary(id=jid(x), name=x.name) for x in conns];
    return PersonView(
        id=jid(p), name=p.name, headline=p.headline, skills=p.skills,
        company=job[0], title=job[1], connections=summaries
    );
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    for post in [p ->:Wrote:->] {
        del post;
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
    if not are_connected(a, b) {
        return False;
    }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    comp_name = company.strip();
    job_title = title.strip();
    if p is None or not comp_name {
        return False;
    }
    comp: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == comp_name.lower() {
            comp = c;
            break;
        }
    }
    if comp is None {
        comp = root ++> Company(name=comp_name);
    }
    del [edge p ->:WorksAt:->];
    p +>:WorksAt(title=job_title):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    companies = [p ->:WorksAt:->];
    if not companies {
        return [];
    }
    comp = companies[0];
    others = [x for x in [comp <-:WorksAt:<-] if jid(x) != person_id];
    return sorted([x.name for x in others], key=lambda (s: str) -> str { return s.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = knows_neighbors(p);
    direct_ids = [jid(x) for x in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for cand in knows_neighbors(d) {
            cid = jid(cand);
            if cid == person_id {
                continue;
            }
            if cid in direct_ids {
                continue;
            }
            counts[cid] = counts.get(cid, 0) + 1;
            names[cid] = cand.name;
        }
    }
    ids = sorted(
        list(counts.keys()),
        key=lambda (i: str) -> tuple[int, str] { return (-counts[i], names[i].lower()); }
    );
    return [names[i] for i in ids];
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
    visited: list[str] = [a_id];
    frontier: list[Person] = [a];
    dist = 0;
    while frontier {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in knows_neighbors(node) {
                nid = jid(nb);
                if nid in visited {
                    continue;
                }
                if nid == b_id {
                    return dist;
                }
                visited.append(nid);
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

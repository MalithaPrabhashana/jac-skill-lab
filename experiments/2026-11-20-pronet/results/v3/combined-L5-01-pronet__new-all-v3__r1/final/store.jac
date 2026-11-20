node Person {
    has name: str,
        headline: str,
        skills: list[str];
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

def _find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _connections(p: Person) -> list[Person] {
    out = [p ->:Knows:->];
    inn = [p <-:Knows:<-];
    result: list[Person] = [];
    for o in out {
        result.append(o);
    }
    for i in inn {
        result.append(i);
    }
    return result;
}

def _to_view(p: Person) -> PersonView {
    company = "";
    title = "";
    companies = [p ->:WorksAt:->];
    if companies {
        c = companies[0];
        edges = [edge p ->:WorksAt:->];
        company = c.name;
        title = edges[0].title;
    }
    conns = _connections(p);
    summaries = sorted(
        [PersonSummary(id=jid(o), name=o.name) for o in conns],
        key=lambda (ps: PersonSummary) -> str { return ps.name.lower(); }
    );
    return PersonView(
        id=jid(p), name=p.name, headline=p.headline, skills=p.skills,
        company=company, title=title, connections=summaries
    );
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
    seen: list[str] = [];
    cleaned: list[str] = [];
    for s in skills {
        sc = s.strip().lower();
        if not sc {
            continue;
        }
        if sc in seen {
            continue;
        }
        seen.append(sc);
        cleaned.append(sc);
    }
    p = root ++> Person(name=nm, headline=hl, skills=cleaned);
    return PersonSummary(id=jid(p), name=p.name);
}

def:protect list_people -> list[PersonSummary] {
    people = [root -->][?:Person];
    return sorted(
        [PersonSummary(id=jid(p), name=p.name) for p in people],
        key=lambda (ps: PersonSummary) -> str { return ps.name.lower(); }
    );
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = _find_person(person_id);
    if p is None {
        return None;
    }
    return _to_view(p);
}

def:protect remove_person(person_id: str) -> bool {
    p = _find_person(person_id);
    if p is None {
        return False;
    }
    del [edge p ->:Knows:->];
    del [edge p <-:Knows:<-];
    del [edge p ->:WorksAt:->];
    for n in [p -->] {
        del n;
    }
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    if a_id == b_id {
        return False;
    }
    a = _find_person(a_id);
    b = _find_person(b_id);
    if a is None or b is None {
        return False;
    }
    if [a ->:Knows:-> b] or [b ->:Knows:-> a] {
        return False;
    }
    a +>:Knows():+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = _find_person(a_id);
    b = _find_person(b_id);
    if a is None or b is None {
        return False;
    }
    edges = [edge a ->:Knows:-> b] + [edge b ->:Knows:-> a];
    if not edges {
        return False;
    }
    del edges;
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = _find_person(person_id);
    comp = company.strip();
    t = title.strip();
    if p is None or not comp {
        return False;
    }
    c: Company | None = None;
    for existing in [root -->][?:Company] {
        if existing.name.lower() == comp.lower() {
            c = existing;
            break;
        }
    }
    if c is None {
        c = root ++> Company(name=comp);
    }
    del [edge p ->:WorksAt:->];
    p +>:WorksAt(title=t):+> c;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    companies = [p ->:WorksAt:->];
    if not companies {
        return [];
    }
    c = companies[0];
    others = [c <-:WorksAt:<-];
    names = [o.name for o in others if jid(o) != jid(p)];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    direct = _connections(p);
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for s in _connections(d) {
            sid = jid(s);
            if sid == jid(p) {
                continue;
            }
            if sid in direct_ids {
                continue;
            }
            counts[sid] = counts.get(sid, 0) + 1;
            names[sid] = s.name;
        }
    }
    ids_by_name = sorted(counts.keys(), key=lambda (sid: str) -> str { return names[sid].lower(); });
    ids_sorted = sorted(ids_by_name, key=lambda (sid: str) -> int { return -counts[sid]; });
    return [names[sid] for sid in ids_sorted];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = _find_person(a_id);
    b = _find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    if jid(a) == jid(b) {
        return 0;
    }
    visited: list[str] = [jid(a)];
    frontier: list[Person] = [a];
    dist = 0;
    while frontier {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in _connections(node) {
                nid = jid(nb);
                if nid in visited {
                    continue;
                }
                if nid == jid(b) {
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

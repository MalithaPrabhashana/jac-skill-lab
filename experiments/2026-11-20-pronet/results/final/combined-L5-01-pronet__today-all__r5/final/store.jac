"""Pronet - people, their connections, and their jobs."""

node Person {
    has name: str;
    has headline: str;
    has skills: list[str];
}

edge Knows: Person --> Person {}

node Company {
    has name: str;
}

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

def _find_company_by_name(name: str) -> Company | None {
    for c in [root -->][?:Company] {
        if c.name.lower() == name.lower() {
            return c;
        }
    }
    return None;
}

def _company_of(p: Person) -> Company | None {
    targets = [p ->:WorksAt:->];
    if len(targets) > 0 {
        return targets[0];
    }
    return None;
}

def _title_of(p: Person) -> str {
    edges = [edge p ->:WorksAt:->];
    if len(edges) > 0 {
        return edges[0].title;
    }
    return "";
}

def connections_of(p: Person) -> list[Person] {
    out = [p ->:Knows:->];
    inn = [p <-:Knows:<-];
    result: list[Person] = [];
    seen_ids: list[str] = [];
    for c in out + inn {
        cid = jid(c);
        if cid not in seen_ids {
            seen_ids.append(cid);
            result.append(c);
        }
    }
    return result;
}

def _are_connected(a: Person, b: Person) -> bool {
    bid = jid(b);
    for c in connections_of(a) {
        if jid(c) == bid {
            return True;
        }
    }
    return False;
}

def _to_view(p: Person) -> PersonView {
    comp = _company_of(p);
    company_name = comp.name if comp is not None else "";
    conns = [PersonSummary(id=jid(c), name=c.name) for c in connections_of(p)];
    conns.sort(key=lambda (s: PersonSummary) { s.name.lower(); });
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=_title_of(p),
        connections=conns
    );
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean_name = name.strip();
    clean_headline = headline.strip();
    if clean_name == "" {
        return None;
    }
    for p in [root -->][?:Person] {
        if p.name.lower() == clean_name.lower() {
            return None;
        }
    }
    seen: list[str] = [];
    clean_skills: list[str] = [];
    for s in skills {
        v = s.strip().lower();
        if v == "" {
            continue;
        }
        if v in seen {
            continue;
        }
        seen.append(v);
        clean_skills.append(v);
    }
    person = root ++> Person(name=clean_name, headline=clean_headline, skills=clean_skills);
    return PersonSummary(id=jid(person), name=person.name);
}

def:protect list_people -> list[PersonSummary] {
    summaries = [PersonSummary(id=jid(p), name=p.name) for p in [root -->][?:Person]];
    summaries.sort(key=lambda (s: PersonSummary) { s.name.lower(); });
    return summaries;
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    return _to_view(p);
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    del [edge p ->:Knows:->];
    del [edge p ->:WorksAt:->];
    for other in [p -->] {
        del other;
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
    if _are_connected(a, b) {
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
    if not _are_connected(a, b) {
        return False;
    }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    clean_company = company.strip();
    clean_title = title.strip();
    if p is None or clean_company == "" {
        return False;
    }
    del [edge p ->:WorksAt:->];
    comp = _find_company_by_name(clean_company);
    if comp is None {
        comp = root ++> Company(name=clean_company);
    }
    p +>:WorksAt(title=clean_title):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    comp = _company_of(p);
    if comp is None {
        return [];
    }
    pid = jid(p);
    names: list[str] = [];
    for other in [comp <-:WorksAt:<-] {
        if jid(other) == pid {
            continue;
        }
        names.append(other.name);
    }
    names.sort(key=lambda (n: str) { n.lower(); });
    return names;
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    pid = jid(p);
    direct = connections_of(p);
    direct_ids: list[str] = [jid(c) for c in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for c in direct {
        for cc in connections_of(c) {
            ccid = jid(cc);
            if ccid == pid {
                continue;
            }
            if ccid in direct_ids {
                continue;
            }
            counts[ccid] = counts.get(ccid, 0) + 1;
            names[ccid] = cc.name;
        }
    }
    ids = list(counts.keys());
    ids.sort(key=lambda (i: str) { (-counts[i], names[i].lower()); });
    return [names[i] for i in ids];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    bid = jid(b);
    if jid(a) == bid {
        return 0;
    }
    visited: list[str] = [jid(a)];
    frontier: list[Person] = [a];
    dist = 0;
    while len(frontier) > 0 {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in connections_of(node) {
                nid = jid(nb);
                if nid == bid {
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

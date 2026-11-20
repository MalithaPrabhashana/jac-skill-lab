node Person {
    has name: str;
    has headline: str;
    has skills: list[str] = [];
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

def _find_person(person_id: str) -> Person | None {
    for p in [root --> ][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _clean_skills(skills: list[str]) -> list[str] {
    seen: list[str] = [];
    for s in skills {
        cleaned = s.strip().lower();
        if cleaned == "" {
            continue;
        }
        if cleaned in seen {
            continue;
        }
        seen.append(cleaned);
    }
    return seen;
}

def _connections_of(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def _to_summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def _to_view(p: Person) -> PersonView {
    companies = [p ->:WorksAt:->];
    company_name = "";
    title = "";
    if len(companies) > 0 {
        company_name = companies[0].name;
        edges = [edge p ->:WorksAt:->];
        if len(edges) > 0 {
            title = edges[0].title;
        }
    }
    conns = [_to_summary(c) for c in _connections_of(p)];
    conns.sort(key=lambda (c: PersonSummary) { c.name.lower(); });
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=title,
        connections=conns
    );
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean_name = name.strip();
    clean_headline = headline.strip();
    if clean_name == "" {
        return None;
    }
    for p in [root --> ][?:Person] {
        if p.name.lower() == clean_name.lower() {
            return None;
        }
    }
    p = root ++> Person(name=clean_name, headline=clean_headline, skills=_clean_skills(skills));
    return _to_summary(p);
}

def:protect list_people -> list[PersonSummary] {
    people = [root --> ][?:Person];
    summaries = [_to_summary(p) for p in people];
    summaries.sort(key=lambda (s: PersonSummary) { s.name.lower(); });
    return summaries;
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
    if len([a ->:Knows:-> b]) > 0 or len([b ->:Knows:-> a]) > 0 {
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
    found = False;
    if len([a ->:Knows:-> b]) > 0 {
        del [edge a ->:Knows:-> b];
        found = True;
    }
    if len([b ->:Knows:-> a]) > 0 {
        del [edge b ->:Knows:-> a];
        found = True;
    }
    return found;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    clean_company = company.strip();
    clean_title = title.strip();
    if clean_company == "" {
        return False;
    }
    p = _find_person(person_id);
    if p is None {
        return False;
    }
    target_company: Company | None = None;
    for c in [root --> ][?:Company] {
        if c.name.lower() == clean_company.lower() {
            target_company = c;
        }
    }
    if target_company is None {
        target_company = root ++> Company(name=clean_company);
    }
    del [edge p ->:WorksAt:->];
    p +>:WorksAt(title=clean_title):+> target_company;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    companies = [p ->:WorksAt:->];
    if len(companies) == 0 {
        return [];
    }
    company = companies[0];
    names: list[str] = [];
    for c in [company <-:WorksAt:<-] {
        if jid(c) == person_id {
            continue;
        }
        names.append(c.name);
    }
    names.sort(key=lambda (n: str) { n.lower(); });
    return names;
}

def:protect suggestions(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    direct = _connections_of(p);
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for c in _connections_of(d) {
            cid = jid(c);
            if cid == person_id or cid in direct_ids {
                continue;
            }
            counts[cid] = counts.get(cid, 0) + 1;
            names[cid] = c.name;
        }
    }
    rows: list[tuple[int, str, str]] = [];
    for cid in counts {
        rows.append((-counts[cid], names[cid].lower(), names[cid]));
    }
    rows.sort();
    return [r[2] for r in rows];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = _find_person(a_id);
    b = _find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    if a_id == b_id {
        return 0;
    }
    visited: list[str] = [jid(a)];
    frontier: list[Person] = [a];
    dist = 0;
    while len(frontier) > 0 {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in _connections_of(node) {
                nid = jid(nb);
                if nid == b_id {
                    return dist;
                }
                if nid in visited {
                    continue;
                }
                visited.append(nid);
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

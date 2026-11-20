"""Pronet - people, companies and connections."""

node Person {
    has name: str = "";
    has headline: str = "";
    has skills: list[str] = [];
}

node Company {
    has name: str = "";
}

edge Knows: Person --> Person {}

edge WorksAt: Person --> Company {
    has title: str = "";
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
    for p in [root --> ][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def find_company(name: str) -> Company | None {
    target = name.lower();
    for c in [root --> ][?:Company] {
        if c.name.lower() == target {
            return c;
        }
    }
    return None;
}

def connections_of(p: Person) -> list[Person] {
    result: list[Person] = [];
    seen: set[str] = set();
    for o in [p ->:Knows:->] {
        if jid(o) not in seen {
            seen.add(jid(o));
            result.append(o);
        }
    }
    for i in [p <-:Knows:<-] {
        if jid(i) not in seen {
            seen.add(jid(i));
            result.append(i);
        }
    }
    return result;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    trimmed_name = name.strip();
    trimmed_headline = headline.strip();
    if trimmed_name == "" {
        return None;
    }
    for p in [root --> ][?:Person] {
        if p.name.lower() == trimmed_name.lower() {
            return None;
        }
    }
    cleaned: list[str] = [];
    seen: set[str] = set();
    for s in skills {
        v = s.strip().lower();
        if v == "" {
            continue;
        }
        if v in seen {
            continue;
        }
        seen.add(v);
        cleaned.append(v);
    }
    person = root ++> Person(name=trimmed_name, headline=trimmed_headline, skills=cleaned);
    return PersonSummary(id=jid(person), name=person.name);
}

def:protect list_people -> list[PersonSummary] {
    people = [root --> ][?:Person];
    summaries = [PersonSummary(id=jid(p), name=p.name) for p in people];
    summaries.sort(key=lambda (s: PersonSummary) { s.name.lower(); });
    return summaries;
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    company = "";
    title = "";
    companies = [p ->:WorksAt:->];
    if len(companies) > 0 {
        edges = [edge p ->:WorksAt:->];
        company = companies[0].name;
        title = edges[0].title;
    }
    conns = connections_of(p);
    summaries = [PersonSummary(id=jid(c), name=c.name) for c in conns];
    summaries.sort(key=lambda (s: PersonSummary) { s.name.lower(); });
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company,
        title=title,
        connections=summaries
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
    for c in connections_of(a) {
        if jid(c) == jid(b) {
            return False;
        }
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
    out_nodes = [a ->:Knows:->];
    out_edges = [edge a ->:Knows:->];
    for i in range(len(out_nodes)) {
        if jid(out_nodes[i]) == jid(b) {
            del out_edges[i];
            return True;
        }
    }
    in_nodes = [b ->:Knows:->];
    in_edges = [edge b ->:Knows:->];
    for i in range(len(in_nodes)) {
        if jid(in_nodes[i]) == jid(a) {
            del in_edges[i];
            return True;
        }
    }
    return False;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    trimmed_company = company.strip();
    trimmed_title = title.strip();
    p = find_person(person_id);
    if p is None or trimmed_company == "" {
        return False;
    }
    comp = find_company(trimmed_company);
    if comp is None {
        comp = root ++> Company(name=trimmed_company);
    }
    old_edges = [edge p ->:WorksAt:->];
    for e in old_edges {
        del e;
    }
    p +>:WorksAt(title=trimmed_title):+> comp;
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
    company = companies[0];
    names: list[str] = [];
    for other in [root --> ][?:Person] {
        if jid(other) == jid(p) {
            continue;
        }
        other_companies = [other ->:WorksAt:->];
        if len(other_companies) > 0 and jid(other_companies[0]) == jid(company) {
            names.append(other.name);
        }
    }
    names.sort(key=lambda (n: str) { n.lower(); });
    return names;
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = connections_of(p);
    direct_ids: set[str] = set();
    for d in direct {
        direct_ids.add(jid(d));
    }
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for c in direct {
        for cand in connections_of(c) {
            cid = jid(cand);
            if cid == jid(p) {
                continue;
            }
            if cid in direct_ids {
                continue;
            }
            counts[cid] = counts.get(cid, 0) + 1;
            names[cid] = cand.name;
        }
    }
    ids = list(counts.keys());
    ids.sort(key=lambda (cid: str) { names[cid].lower(); });
    ids.sort(key=lambda (cid: str) { -counts[cid]; });
    return [names[cid] for cid in ids];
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
    visited: set[str] = set();
    visited.add(jid(a));
    frontier: list[Person] = [a];
    dist = 0;
    while len(frontier) > 0 {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in connections_of(node) {
                nid = jid(nb);
                if nid == jid(b) {
                    return dist;
                }
                if nid not in visited {
                    visited.add(nid);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

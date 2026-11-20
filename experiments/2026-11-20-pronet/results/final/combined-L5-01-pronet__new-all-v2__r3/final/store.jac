node Person {
    has name: str,
        headline: str,
        skills: list[str];
}

node Company {
    has name: str;
}

node Post {
    has text: str;
}

edge Knows: Person --> Person {}

edge WorksAt: Person --> Company {
    has title: str;
}

edge Wrote: Person --> Post {}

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

def connected_people(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    name_t = name.strip();
    headline_t = headline.strip();
    if name_t == "" {
        return None;
    }
    for existing in [root -->][?:Person] {
        if existing.name.lower() == name_t.lower() {
            return None;
        }
    }
    seen: set[str] = set();
    clean_skills: list[str] = [];
    for s in skills {
        s_t = s.strip().lower();
        if s_t == "" {
            continue;
        }
        if s_t in seen {
            continue;
        }
        seen.add(s_t);
        clean_skills.append(s_t);
    }
    p = root ++> Person(name=name_t, headline=headline_t, skills=clean_skills);
    return PersonSummary(id=jid(p), name=p.name);
}

def:protect list_people() -> list[PersonSummary] {
    people = sorted([root -->][?:Person], key=lambda (p: Person) { p.name.lower(); });
    return [PersonSummary(id=jid(p), name=p.name) for p in people];
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    companies = [p ->:WorksAt:->];
    company_name = "";
    job_title = "";
    if companies {
        work_edges = [edge p ->:WorksAt:->];
        company_name = companies[0].name;
        job_title = work_edges[0].title;
    }
    summaries = sorted(
        [PersonSummary(id=jid(c), name=c.name) for c in connected_people(p)],
        key=lambda (s: PersonSummary) { s.name.lower(); }
    );
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=job_title,
        connections=summaries
    );
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    del [edge p ->:Knows:->];
    del [edge p <-:Knows:<-];
    del [edge p ->:WorksAt:->];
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
    existing_ids = [jid(n) for n in connected_people(a)];
    if jid(b) in existing_ids {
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
    out_nodes = [a ->:Knows:->];
    out_edges = [edge a ->:Knows:->];
    for i in range(len(out_nodes)) {
        if jid(out_nodes[i]) == jid(b) {
            del out_edges[i];
            return True;
        }
    }
    in_nodes = [a <-:Knows:<-];
    in_edges = [edge a <-:Knows:<-];
    for i in range(len(in_nodes)) {
        if jid(in_nodes[i]) == jid(b) {
            del in_edges[i];
            return True;
        }
    }
    return False;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    company_t = company.strip();
    title_t = title.strip();
    if company_t == "" {
        return False;
    }
    comp: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == company_t.lower() {
            comp = c;
        }
    }
    if comp is None {
        comp = root ++> Company(name=company_t);
    }
    del [edge p ->:WorksAt:->];
    p +>:WorksAt(title=title_t):+> comp;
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
    company = companies[0];
    workers = [company <-:WorksAt:<-];
    names = [w.name for w in workers if jid(w) != jid(p)];
    return sorted(names, key=lambda (n: str) { n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = connected_people(p);
    direct_ids: set[str] = set([jid(n) for n in direct]);
    direct_ids.add(jid(p));
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for c in direct {
        for cc in connected_people(c) {
            cid = jid(cc);
            if cid in direct_ids {
                continue;
            }
            counts[cid] = counts.get(cid, 0) + 1;
            names[cid] = cc.name;
        }
    }
    ids_sorted = sorted(counts.keys(), key=lambda (cid: str) { (-counts[cid], names[cid].lower()); });
    return [names[cid] for cid in ids_sorted];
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
    visited: set[str] = set([jid(a)]);
    frontier = [a];
    dist = 0;
    while frontier {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in connected_people(node) {
                if jid(nb) == jid(b) {
                    return dist;
                }
                if jid(nb) not in visited {
                    visited.add(jid(nb));
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

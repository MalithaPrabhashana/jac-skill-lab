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

def find_company(name: str) -> Company | None {
    target = name.lower();
    for c in [root -->][?:Company] {
        if c.name.lower() == target {
            return c;
        }
    }
    return None;
}

def neighbors(p: Person) -> list[Person] {
    out = [p ->:Knows:->];
    inn = [p <-:Knows:<-];
    seen: dict[str, Person] = {};
    for n in out {
        seen[jid(n)] = n;
    }
    for n in inn {
        seen[jid(n)] = n;
    }
    return list(seen.values());
}

def connected_ids(p: Person) -> list[str] {
    return [jid(n) for n in neighbors(p)];
}

def are_connected(a: Person, b: Person) -> bool {
    return jid(b) in connected_ids(a);
}

def normalize_skills(skills: list[str]) -> list[str] {
    seen: dict[str, bool] = {};
    result: list[str] = [];
    for s in skills {
        v = s.strip().lower();
        if v == "" {
            continue;
        }
        if v in seen {
            continue;
        }
        seen[v] = True;
        result.append(v);
    }
    return result;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    n = name.strip();
    h = headline.strip();
    if n == "" {
        return None;
    }
    target = n.lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == target {
            return None;
        }
    }
    sk = normalize_skills(skills);
    person = root ++> Person(name=n, headline=h, skills=sk);
    return PersonSummary(id=jid(person), name=person.name);
}

def:protect list_people -> list[PersonSummary] {
    people = [root -->][?:Person];
    people.sort(key=lambda (p: Person) { p.name.lower(); });
    return [PersonSummary(id=jid(p), name=p.name) for p in people];
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    comp_nodes = [p ->:WorksAt:->];
    company = "";
    title = "";
    if len(comp_nodes) > 0 {
        company = comp_nodes[0].name;
        edges = [edge p ->:WorksAt:->];
        if len(edges) > 0 {
            title = edges[0].title;
        }
    }
    conns = neighbors(p);
    summaries = [PersonSummary(id=jid(c), name=c.name) for c in conns];
    summaries.sort(key=lambda (s: PersonSummary) { s.name.lower(); });
    return PersonView(
        id=jid(p), name=p.name, headline=p.headline, skills=p.skills,
        company=company, title=title, connections=summaries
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
    found = False;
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
    c = company.strip();
    t = title.strip();
    if p is None or c == "" {
        return False;
    }
    old = [edge p ->:WorksAt:->];
    for e in old {
        del e;
    }
    comp = find_company(c);
    if comp is None {
        comp = root ++> Company(name=c);
    }
    p +>:WorksAt(title=t):+> comp;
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
    coworkers = [comp <-:WorksAt:<-];
    names = [c.name for c in coworkers if jid(c) != jid(p)];
    names.sort(key=lambda (n: str) { n.lower(); });
    return names;
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = neighbors(p);
    direct_ids = [jid(n) for n in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for n2 in neighbors(d) {
            nid = jid(n2);
            if nid == jid(p) {
                continue;
            }
            if nid in direct_ids {
                continue;
            }
            if nid in counts {
                counts[nid] = counts[nid] + 1;
            } else {
                counts[nid] = 1;
                names[nid] = n2.name;
            }
        }
    }
    ids = list(counts.keys());
    ids.sort(key=lambda (i: str) { names[i].lower(); });
    ids.sort(key=lambda (i: str) { -counts[i]; });
    return [names[i] for i in ids];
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
    visited: dict[str, bool] = {};
    visited[jid(a)] = True;
    frontier = [a];
    dist = 0;
    while len(frontier) > 0 {
        dist = dist + 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for n in neighbors(node) {
                nid = jid(n);
                if nid in visited {
                    continue;
                }
                if nid == jid(b) {
                    return dist;
                }
                visited[nid] = True;
                next_frontier.append(n);
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

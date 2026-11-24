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

def _people() -> list[Person] {
    return [root -->][?:Person];
}

def _find_person(person_id: str) -> Person | None {
    for p in _people() {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _knows_neighbors(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def _person_company(p: Person) -> Company | None {
    companies = [p ->:WorksAt:->];
    if len(companies) == 0 {
        return None;
    }
    return companies[0];
}

def _person_title(p: Person) -> str {
    edges = [edge p ->:WorksAt:->];
    if len(edges) == 0 {
        return "";
    }
    return edges[0].title;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    nm = name.strip();
    hl = headline.strip();
    if not nm {
        return None;
    }
    for p in _people() {
        if p.name.lower() == nm.lower() {
            return None;
        }
    }
    cleaned: list[str] = [];
    for s in skills {
        t = s.strip().lower();
        if not t {
            continue;
        }
        if t in cleaned {
            continue;
        }
        cleaned.append(t);
    }
    p = root ++> Person(name=nm, headline=hl, skills=cleaned);
    return PersonSummary(id=jid(p), name=p.name);
}

def:protect list_people() -> list[PersonSummary] {
    people = sorted(_people(), key=lambda (p: Person) -> str { return p.name.lower(); });
    return [PersonSummary(id=jid(p), name=p.name) for p in people];
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = _find_person(person_id);
    if p is None {
        return None;
    }
    comp = _person_company(p);
    company_name = comp.name if comp is not None else "";
    title = _person_title(p) if comp is not None else "";
    conns = sorted(_knows_neighbors(p), key=lambda (c: Person) -> str { return c.name.lower(); });
    summaries = [PersonSummary(id=jid(c), name=c.name) for c in conns];
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=title,
        connections=summaries
    );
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
    a +>:Knows:+> b;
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
    p = _find_person(person_id);
    co = company.strip();
    ti = title.strip();
    if p is None or not co {
        return False;
    }
    comp: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == co.lower() {
            comp = c;
            break;
        }
    }
    if comp is None {
        comp = root ++> Company(name=co);
    }
    if len([p ->:WorksAt:->]) > 0 {
        del [edge p ->:WorksAt:->];
    }
    p +>:WorksAt(title=ti):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    comp = _person_company(p);
    if comp is None {
        return [];
    }
    names = [o.name for o in [comp <-:WorksAt:<-] if jid(o) != jid(p)];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    direct = _knows_neighbors(p);
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for dd in _knows_neighbors(d) {
            dd_id = jid(dd);
            if dd_id == jid(p) {
                continue;
            }
            if dd_id in direct_ids {
                continue;
            }
            if dd_id in counts {
                counts[dd_id] = counts[dd_id] + 1;
            } else {
                counts[dd_id] = 1;
                names[dd_id] = dd.name;
            }
        }
    }
    keys = sorted(list(counts.keys()), key=lambda (k: str) -> tuple[int, str] { return (-counts[k], names[k].lower()); });
    return [names[k] for k in keys];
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
    while len(frontier) > 0 {
        dist = dist + 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in _knows_neighbors(node) {
                nb_id = jid(nb);
                if nb_id in visited {
                    continue;
                }
                if nb_id == jid(b) {
                    return dist;
                }
                visited.append(nb_id);
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

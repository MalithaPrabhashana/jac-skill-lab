node Person {
    has name: str,
        headline: str,
        skills: list[str];
}

edge Knows: Person --> Person {}

node Company {
    has name: str;
}

edge WorksAt: Person --> Company {
    has title: str;
}

node Post {
    has text: str,
        ts: int;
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

def:priv find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:priv connected(a: Person, b: Person) -> bool {
    if b in [a ->:Knows:->] {
        return True;
    }
    if a in [b ->:Knows:->] {
        return True;
    }
    return False;
}

def:priv neighbors(p: Person) -> list[Person] {
    result: list[Person] = [];
    for n in [p ->:Knows:->] {
        result.append(n);
    }
    for n in [p <-:Knows:<-] {
        result.append(n);
    }
    return result;
}

def:priv person_summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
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
    clean_skills: list[str] = [];
    seen: list[str] = [];
    for s in skills {
        cs = s.strip().lower();
        if cs == "" {
            continue;
        }
        if cs in seen {
            continue;
        }
        seen.append(cs);
        clean_skills.append(cs);
    }
    made: Person = root ++> Person(name=clean_name, headline=clean_headline, skills=clean_skills);
    return person_summary(made);
}

def:protect list_people -> list[PersonSummary] {
    people = [root -->][?:Person];
    sorted_people = sorted(people, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [person_summary(p) for p in sorted_people];
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    company_name = "";
    title = "";
    works = [p ->:WorksAt:->];
    if len(works) > 0 {
        c = works[0];
        edges = [edge p ->:WorksAt:-> c];
        title = edges[0].title;
        company_name = c.name;
    }
    conns = neighbors(p);
    sorted_conns = sorted(conns, key=lambda (n: Person) -> str { return n.name.lower(); });
    conn_summaries = [person_summary(n) for n in sorted_conns];
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=title,
        connections=conn_summaries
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
    posts = [p ->:Wrote:->];
    for post in posts {
        del [edge p ->:Wrote:-> post];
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
    if connected(a, b) {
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
    removed = False;
    if b in [a ->:Knows:->] {
        del [edge a ->:Knows:-> b];
        removed = True;
    }
    if a in [b ->:Knows:->] {
        del [edge b ->:Knows:-> a];
        removed = True;
    }
    return removed;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    clean_company = company.strip();
    clean_title = title.strip();
    p = find_person(person_id);
    if p is None or clean_company == "" {
        return False;
    }
    target: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == clean_company.lower() {
            target = c;
            break;
        }
    }
    if target is None {
        made_company: Company = root ++> Company(name=clean_company);
        target = made_company;
    }
    del [edge p ->:WorksAt:->];
    p +>:WorksAt(title=clean_title):+> target;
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
    company = works[0];
    others: list[str] = [];
    for other in [company <-:WorksAt:<-] {
        if jid(other) != jid(p) {
            others.append(other.name);
        }
    }
    return sorted(others, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = neighbors(p);
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for cand in neighbors(d) {
            cid = jid(cand);
            if cid == person_id {
                continue;
            }
            if cid in direct_ids {
                continue;
            }
            if cid in counts {
                counts[cid] = counts[cid] + 1;
            } else {
                counts[cid] = 1;
                names[cid] = cand.name;
            }
        }
    }
    ids = list(counts.keys());
    sorted_ids = sorted(ids, key=lambda (cid: str) -> tuple[int, str] { return (-counts[cid], names[cid].lower()); });
    return [names[cid] for cid in sorted_ids];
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
    frontier: list[Person] = [a];
    visited: list[str] = [jid(a)];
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
                visited.append(nid);
                next_frontier.append(n);
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

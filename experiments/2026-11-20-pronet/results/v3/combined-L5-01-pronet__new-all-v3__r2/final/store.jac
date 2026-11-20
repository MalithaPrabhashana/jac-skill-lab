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

def _find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _find_company(name: str) -> Company | None {
    for c in [root -->][?:Company] {
        if c.name.lower() == name.lower() {
            return c;
        }
    }
    return None;
}

def _neighbors(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def _summary(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean_name = name.strip();
    clean_headline = headline.strip();
    if not clean_name {
        return None;
    }
    for p in [root -->][?:Person] {
        if p.name.lower() == clean_name.lower() {
            return None;
        }
    }
    clean_skills: list[str] = [];
    for s in skills {
        cs = s.strip().lower();
        if not cs {
            continue;
        }
        if cs in clean_skills {
            continue;
        }
        clean_skills.append(cs);
    }
    p = root ++> Person(name=clean_name, headline=clean_headline, skills=clean_skills);
    return _summary(p);
}

def:protect list_people -> list[PersonSummary] {
    people = [root -->][?:Person];
    return sorted([_summary(p) for p in people], key=lambda (s: PersonSummary) { return s.name.lower(); });
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = _find_person(person_id);
    if p is None {
        return None;
    }
    company_name = "";
    job_title = "";
    works = [p ->:WorksAt:->];
    if works {
        c = works[0];
        edges = [edge p ->:WorksAt:-> c];
        company_name = c.name;
        job_title = edges[0].title;
    }
    conns = sorted(
        [_summary(n) for n in _neighbors(p)],
        key=lambda (s: PersonSummary) { return s.name.lower(); }
    );
    return PersonView(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=company_name,
        title=job_title,
        connections=conns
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
    forward = [edge a ->:Knows:-> b];
    if forward {
        del forward;
        return True;
    }
    backward = [edge b ->:Knows:-> a];
    if backward {
        del backward;
        return True;
    }
    return False;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    clean_company = company.strip();
    clean_title = title.strip();
    p = _find_person(person_id);
    if p is None or not clean_company {
        return False;
    }
    old = [edge p ->:WorksAt:->];
    if old {
        del old;
    }
    c = _find_company(clean_company);
    if c is None {
        c = root ++> Company(name=clean_company);
    }
    p +>:WorksAt(title=clean_title):+> c;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    works = [p ->:WorksAt:->];
    if not works {
        return [];
    }
    company = works[0];
    mates = [company <-:WorksAt:<-];
    names = [m.name for m in mates if jid(m) != jid(p)];
    return sorted(names, key=lambda (n: str) { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    direct = _neighbors(p);
    exclude: list[str] = [jid(p)];
    for n in direct {
        exclude.append(jid(n));
    }
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for n in direct {
        for n2 in _neighbors(n) {
            nid = jid(n2);
            if nid in exclude {
                continue;
            }
            counts[nid] = counts.get(nid, 0) + 1;
            names[nid] = n2.name;
        }
    }
    ids = list(counts.keys());
    ids = sorted(ids, key=lambda (i: str) { return (-counts[i], names[i].lower()); });
    return [names[i] for i in ids];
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
    dist: dict[str, int] = {};
    dist[jid(a)] = 0;
    queue: list[Person] = [a];
    i = 0;
    while i < len(queue) {
        cur = queue[i];
        i += 1;
        for n in _neighbors(cur) {
            if jid(n) not in dist {
                dist[jid(n)] = dist[jid(cur)] + 1;
                if jid(n) == jid(b) {
                    return dist[jid(n)];
                }
                queue.append(n);
            }
        }
    }
    return -1;
}

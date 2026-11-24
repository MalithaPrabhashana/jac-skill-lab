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

def person_by_id(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _company_by_name_ci(name: str) -> Company | None {
    lowered = name.lower();
    for c in [root -->][?:Company] {
        if c.name.lower() == lowered {
            return c;
        }
    }
    return None;
}

def connected_people(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def _summary_of(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    trimmed_name = name.strip();
    trimmed_headline = headline.strip();
    if trimmed_name == "" {
        return None;
    }
    lowered = trimmed_name.lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == lowered {
            return None;
        }
    }
    cleaned: list[str] = [];
    for s in skills {
        cleaned_skill = s.strip().lower();
        if cleaned_skill == "" {
            continue;
        }
        if cleaned_skill in cleaned {
            continue;
        }
        cleaned.append(cleaned_skill);
    }
    person = root ++> Person(name=trimmed_name, headline=trimmed_headline, skills=cleaned);
    return _summary_of(person);
}

def:protect list_people -> list[PersonSummary] {
    summaries = [_summary_of(p) for p in [root -->][?:Person]];
    return sorted(summaries, key=lambda (s: PersonSummary) { s.name.lower(); });
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = person_by_id(person_id);
    if person is None {
        return None;
    }
    company_name = "";
    job_title = "";
    companies = [person ->:WorksAt:->];
    if len(companies) > 0 {
        company_name = companies[0].name;
        work_edges = [edge person ->:WorksAt:->];
        if len(work_edges) > 0 {
            job_title = work_edges[0].title;
        }
    }
    connections = sorted(
        [_summary_of(c) for c in connected_people(person)],
        key=lambda (s: PersonSummary) { s.name.lower(); }
    );
    return PersonView(
        id=jid(person), name=person.name, headline=person.headline,
        skills=person.skills, company=company_name, title=job_title,
        connections=connections
    );
}

def:protect remove_person(person_id: str) -> bool {
    person = person_by_id(person_id);
    if person is None {
        return False;
    }
    neighbors = [person -->];
    for n in neighbors {
        if not isinstance(n, Person) and not isinstance(n, Company) {
            del n;
        }
    }
    del person;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    if a_id == b_id {
        return False;
    }
    a = person_by_id(a_id);
    b = person_by_id(b_id);
    if a is None or b is None {
        return False;
    }
    forward = [edge a ->:Knows:-> b];
    backward = [edge b ->:Knows:-> a];
    if len(forward) > 0 or len(backward) > 0 {
        return False;
    }
    a +>:Knows:+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = person_by_id(a_id);
    b = person_by_id(b_id);
    if a is None or b is None {
        return False;
    }
    forward = [edge a ->:Knows:-> b];
    backward = [edge b ->:Knows:-> a];
    if len(forward) == 0 and len(backward) == 0 {
        return False;
    }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    trimmed_company = company.strip();
    trimmed_title = title.strip();
    person = person_by_id(person_id);
    if person is None or trimmed_company == "" {
        return False;
    }
    company_node = _company_by_name_ci(trimmed_company);
    if company_node is None {
        company_node = root ++> Company(name=trimmed_company);
    }
    del [edge person ->:WorksAt:->];
    person +>:WorksAt(title=trimmed_title):+> company_node;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = person_by_id(person_id);
    if person is None {
        return [];
    }
    companies = [person ->:WorksAt:->];
    if len(companies) == 0 {
        return [];
    }
    company = companies[0];
    names: list[str] = [];
    for w in [company <-:WorksAt:<-] {
        if jid(w) != jid(person) {
            names.append(w.name);
        }
    }
    return sorted(names, key=lambda (n: str) { n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    person = person_by_id(person_id);
    if person is None {
        return [];
    }
    direct = connected_people(person);
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names_by_id: dict[str, str] = {};
    for d in direct {
        for s in connected_people(d) {
            sid = jid(s);
            if sid == jid(person) {
                continue;
            }
            if sid in direct_ids {
                continue;
            }
            names_by_id[sid] = s.name;
            if sid in counts {
                counts[sid] = counts[sid] + 1;
            } else {
                counts[sid] = 1;
            }
        }
    }
    ids = list(counts.keys());
    ids_sorted = sorted(ids, key=lambda (i: str) { (-counts[i], names_by_id[i].lower()); });
    return [names_by_id[i] for i in ids_sorted];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = person_by_id(a_id);
    b = person_by_id(b_id);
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
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for neighbor in connected_people(node) {
                nid = jid(neighbor);
                if nid == jid(b) {
                    return dist;
                }
                if nid not in visited {
                    visited.append(nid);
                    next_frontier.append(neighbor);
                }
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

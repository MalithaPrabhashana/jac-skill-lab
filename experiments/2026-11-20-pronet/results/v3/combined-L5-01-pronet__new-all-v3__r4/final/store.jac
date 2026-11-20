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

def _find(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id { return p; }
    }
    return None;
}

def _neighbors(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    name_trimmed = name.strip();
    headline_trimmed = headline.strip();
    if name_trimmed == "" { return None; }
    for p in [root -->][?:Person] {
        if p.name.lower() == name_trimmed.lower() { return None; }
    }
    cleaned: list[str] = [];
    for s in skills {
        sv = s.strip().lower();
        if sv == "" { continue; }
        if sv in cleaned { continue; }
        cleaned.append(sv);
    }
    p = root ++> Person(name=name_trimmed, headline=headline_trimmed, skills=cleaned);
    return PersonSummary(id=jid(p), name=p.name);
}

def:protect list_people() -> list[PersonSummary] {
    summaries = [PersonSummary(id=jid(p), name=p.name) for p in [root -->][?:Person]];
    return sorted(summaries, key=lambda (s: PersonSummary) -> str { return s.name.lower(); });
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = _find(person_id);
    if p is None { return None; }
    company_name = "";
    job_title = "";
    works_edges = [edge p ->:WorksAt:->];
    if len(works_edges) > 0 {
        job_title = works_edges[0].title;
        company_name = [p ->:WorksAt:->][0].name;
    }
    summaries = [PersonSummary(id=jid(c), name=c.name) for c in _neighbors(p)];
    summaries_sorted = sorted(summaries, key=lambda (s: PersonSummary) -> str { return s.name.lower(); });
    return PersonView(
        id=jid(p), name=p.name, headline=p.headline, skills=p.skills,
        company=company_name, title=job_title, connections=summaries_sorted
    );
}

def:protect remove_person(person_id: str) -> bool {
    target = _find(person_id);
    if target is None { return False; }
    safe_ids: list[str] = [jid(n) for n in [target ->:Knows:->]];
    safe_ids += [jid(n) for n in [target <-:Knows:<-]];
    safe_ids += [jid(n) for n in [target ->:WorksAt:->]];
    for n in [target -->] {
        if jid(n) not in safe_ids { del n; }
    }
    del [edge target ->:Knows:->];
    del [edge target <-:Knows:<-];
    del [edge target ->:WorksAt:->];
    del target;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = _find(a_id);
    b = _find(b_id);
    if a is None or b is None or a_id == b_id { return False; }
    if len([edge a ->:Knows:-> b]) > 0 or len([edge b ->:Knows:-> a]) > 0 { return False; }
    a +>:Knows():+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = _find(a_id);
    b = _find(b_id);
    if a is None or b is None { return False; }
    if len([edge a ->:Knows:-> b]) == 0 and len([edge b ->:Knows:-> a]) == 0 { return False; }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = _find(person_id);
    company_trimmed = company.strip();
    title_trimmed = title.strip();
    if p is None or company_trimmed == "" { return False; }
    del [edge p ->:WorksAt:->];
    comp: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == company_trimmed.lower() { comp = c; }
    }
    if comp is None {
        comp = root ++> Company(name=company_trimmed);
    }
    p +>:WorksAt(title=title_trimmed):+> comp;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = _find(person_id);
    if p is None { return []; }
    companies = [p ->:WorksAt:->];
    if len(companies) == 0 { return []; }
    comp = companies[0];
    names: list[str] = [];
    for other in [comp <-:WorksAt:<-] {
        if jid(other) != jid(p) { names.append(other.name); }
    }
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect suggestions(person_id: str) -> list[str] {
    p = _find(person_id);
    if p is None { return []; }
    direct = _neighbors(p);
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for d in direct {
        for cand in _neighbors(d) {
            cid = jid(cand);
            if cid == person_id { continue; }
            if cid in direct_ids { continue; }
            if cid in counts { counts[cid] = counts[cid] + 1; } else { counts[cid] = 1; }
            names[cid] = cand.name;
        }
    }
    ids_sorted = sorted(list(counts.keys()), key=lambda (i: str) -> tuple[int, str] { return (-counts[i], names[i].lower()); });
    return [names[i] for i in ids_sorted];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = _find(a_id);
    b = _find(b_id);
    if a is None or b is None { return -1; }
    if jid(a) == jid(b) { return 0; }
    visited: list[str] = [jid(a)];
    frontier: list[Person] = [a];
    dist = 0;
    while len(frontier) > 0 {
        dist += 1;
        next_frontier: list[Person] = [];
        for node in frontier {
            for nb in _neighbors(node) {
                nid = jid(nb);
                if nid in visited { continue; }
                if nid == jid(b) { return dist; }
                visited.append(nid);
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
    }
    return -1;
}

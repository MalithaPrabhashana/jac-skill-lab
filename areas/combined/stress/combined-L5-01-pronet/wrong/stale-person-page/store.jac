"""People on the user's root, connected both ways by Knows edges, working at companies."""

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

obj PersonSummary {
    has id: str = "",
        name: str = "";
}

obj PersonView {
    has id: str = "",
        name: str = "",
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        title: str = "",
        connections: list[PersonSummary] = [];
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def name_key(p: Person) -> str {
    return p.name.lower();
}

def summaries(people: list[Person]) -> list[PersonSummary] {
    return [PersonSummary(id=jid(p), name=p.name) for p in sorted(people, key=name_key)];
}

def conns(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def company_of(p: Person) -> Company | None {
    cs = [p ->:WorksAt:->][?:Company];
    return cs[0] if cs else None;
}

def clean_skills(skills: list[str]) -> list[str] {
    out: list[str] = [];
    for s in skills {
        k = s.strip().lower();
        if k != "" and k not in out {
            out.append(k);
        }
    }
    return out;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    for p in [root -->][?:Person] {
        if p.name.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Person(name=clean, headline=headline.strip(), skills=clean_skills(skills));
    return PersonSummary(id=jid(made), name=clean);
}

def:protect list_people -> list[PersonSummary] {
    return summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    c = company_of(p);
    title = "";
    if c is not None {
        title = [edge p ->:WorksAt:-> c][0].title;
    }
    return PersonView(
        id=person_id, name=p.name, headline=p.headline, skills=list(p.skills),
        company=c.name if c is not None else "", title=title, connections=summaries(conns(p))
    );
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    # Posts live in feed.jac (which imports this module): everything the person points to that is
    # not a person or a company is one of their posts.
    for x in [p -->] {
        if not isinstance(x, Person) and not isinstance(x, Company) {
            del x;
        }
    }
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or a_id == b_id or b in conns(a) {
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
    if b in [a ->:Knows:->] {
        del [edge a ->:Knows:-> b];
        return True;
    }
    if a in [b ->:Knows:->] {
        del [edge b ->:Knows:-> a];
        return True;
    }
    return False;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    cname = company.strip();
    if p is None or cname == "" {
        return False;
    }
    target: Company | None = None;
    for c in [root -->][?:Company] {
        if c.name.lower() == cname.lower() {
            target = c;
        }
    }
    if target is None {
        target = root ++> Company(name=cname);
    }
    old = company_of(p);
    if old is not None {
        del [edge p ->:WorksAt:-> old];
    }
    p +>:WorksAt(title=title.strip()):+> target;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    c = company_of(p);
    if c is None {
        return [];
    }
    others = [x for x in [c <-:WorksAt:<-][?:Person] if jid(x) != person_id];
    return [x.name for x in sorted(others, key=name_key)];
}

def:protect suggestions(person_id: str) -> list[str] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    mine = conns(p);
    mutual: dict[str, int] = {};
    names: dict[str, str] = {};
    for f in mine {
        for g in conns(f) {
            gid = jid(g);
            if gid == person_id or g in mine {
                continue;
            }
            mutual[gid] = mutual.get(gid, 0) + 1;
            names[gid] = g.name;
        }
    }
    ranked = sorted([(-mutual[k], names[k].lower(), names[k]) for k in mutual.keys()]);
    return [r[2] for r in ranked];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    dist: dict[str, int] = {a_id: 0};
    frontier: list[Person] = [a];
    while frontier {
        nxt: list[Person] = [];
        for p in frontier {
            if jid(p) == b_id {
                return dist[b_id];
            }
            for q in conns(p) {
                if jid(q) not in dist {
                    dist[jid(q)] = dist[jid(p)] + 1;
                    nxt.append(q);
                }
            }
        }
        frontier = nxt;
    }
    return -1;
}

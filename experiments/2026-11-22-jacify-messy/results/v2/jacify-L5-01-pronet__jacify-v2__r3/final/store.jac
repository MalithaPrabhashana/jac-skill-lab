"""People, connections, jobs and posts for the logged-in user's own network."""

node Person {
    has name: str;
    has headline: str = "";
    has skills: list[str] = [];
}

node Company {
    has name: str;
}

node Post {
    has text: str;
}

edge Connected: Person --> Person {}
edge WorksAt: Person --> Company { has title: str = ""; }
edge Wrote: Person --> Post {}

obj PersonSummary {
    has id: str;
    has name: str;
}

obj PersonView {
    has id: str;
    has name: str;
    has headline: str;
    has skills: list[str];
    has company: str = "";
    has title: str = "";
    has connections: list[PersonSummary] = [];
}

def clean_skills(skills: list[str]) -> list[str] {
    out: list[str] = [];
    for raw in skills {
        skill = raw.strip().lower();
        if skill and skill not in out {
            out.append(skill);
        }
    }
    return out;
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def find_person_by_name(name: str) -> Person | None {
    key = name.strip().lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == key {
            return p;
        }
    }
    return None;
}

def find_or_create_company(name: str) -> Company {
    key = name.lower();
    for c in [root -->][?:Company] {
        if c.name.lower() == key {
            return c;
        }
    }
    return root ++> Company(name=name);
}

def person_neighbours(person: Person) -> list[Person] {
    return [person ->:Connected:->] + [person <-:Connected:<-];
}

def connected(a: Person, b: Person) -> bool {
    for n in person_neighbours(a) {
        if jid(n) == jid(b) {
            return True;
        }
    }
    return False;
}

def disconnect_edge(a: Person, b: Person) -> bool {
    removed = False;
    a_targets = [a ->:Connected:->];
    a_edges = [edge a ->:Connected:->];
    i = 0;
    while i < len(a_targets) {
        if jid(a_targets[i]) == jid(b) {
            del a_edges[i];
            removed = True;
        }
        i += 1;
    }
    b_targets = [b ->:Connected:->];
    b_edges = [edge b ->:Connected:->];
    i = 0;
    while i < len(b_targets) {
        if jid(b_targets[i]) == jid(a) {
            del b_edges[i];
            removed = True;
        }
        i += 1;
    }
    return removed;
}

def create_post(person: Person, text: str) -> Post {
    post = root ++> Post(text=text);
    person +>:Wrote:+> post;
    return post;
}

def post_author(post: Post) -> Person | None {
    authors = [post <-:Wrote:<-];
    return authors[0] if authors else None;
}

def posts_by_authors_newest_first(author_ids: list[str]) -> list[Post] {
    all_posts = [root -->][?:Post];
    out: list[Post] = [];
    for p in reversed(all_posts) {
        author = post_author(p);
        if author is not None and jid(author) in author_ids {
            out.append(p);
        }
    }
    return out;
}

def remove_posts_for(person: Person) {
    for p in [person ->:Wrote:->] {
        del p;
    }
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean = name.strip();
    if not clean or find_person_by_name(clean) is not None {
        return None;
    }
    person = root ++> Person(name=clean, headline=headline.strip(), skills=clean_skills(skills));
    return PersonSummary(id=jid(person), name=person.name);
}

def:protect list_people() -> list[PersonSummary] {
    people = sorted([root -->][?:Person], key=lambda (p: Person) -> str { return p.name.lower(); });
    return [PersonSummary(id=jid(p), name=p.name) for p in people];
}

def:protect get_person(person_id: str) -> PersonView | None {
    person = find_person(person_id);
    if person is None {
        return None;
    }
    neighbours = sorted(person_neighbours(person), key=lambda (p: Person) -> str { return p.name.lower(); });
    company_name = "";
    job_title = "";
    companies = [person ->:WorksAt:->];
    if companies {
        company_name = companies[0].name;
        edges = [edge person ->:WorksAt:->];
        job_title = edges[0].title;
    }
    return PersonView(
        id=jid(person),
        name=person.name,
        headline=person.headline,
        skills=person.skills,
        company=company_name,
        title=job_title,
        connections=[PersonSummary(id=jid(p), name=p.name) for p in neighbours],
    );
}

def:protect remove_person(person_id: str) -> bool {
    person = find_person(person_id);
    if person is None {
        return False;
    }
    remove_posts_for(person);
    del person;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if connected(a, b) {
        return False;
    }
    a +>:Connected:+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return False;
    }
    return disconnect_edge(a, b);
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    person = find_person(person_id);
    name = company.strip();
    if person is None or not name {
        return False;
    }
    target = find_or_create_company(name);
    for e in [edge person ->:WorksAt:->] {
        del e;
    }
    person +>:WorksAt(title=title.strip()):+> target;
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    companies = [person ->:WorksAt:->];
    if not companies {
        return [];
    }
    company = companies[0];
    others: list[Person] = [];
    for p in [root -->][?:Person] {
        if jid(p) == jid(person) {
            continue;
        }
        p_companies = [p ->:WorksAt:->];
        if p_companies and jid(p_companies[0]) == jid(company) {
            others.append(p);
        }
    }
    ordered = sorted(others, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in ordered];
}

def:protect suggestions(person_id: str) -> list[str] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    mine = person_neighbours(person);
    mine_ids = [jid(p) for p in mine];
    mutual: dict[str, int] = {};
    names: dict[str, str] = {};
    for friend in mine {
        for other in person_neighbours(friend) {
            oid = jid(other);
            if oid == jid(person) or oid in mine_ids {
                continue;
            }
            mutual[oid] = mutual.get(oid, 0) + 1;
            names[oid] = other.name;
        }
    }
    ranked = sorted(
        mutual.keys(),
        key=lambda (pid: str) -> tuple[int, str, str] { return (-mutual[pid], names[pid].lower(), names[pid]); },
    );
    return [names[pid] for pid in ranked];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None {
        return -1;
    }
    dist: dict[str, int] = {};
    dist[jid(a)] = 0;
    queue: list[Person] = [a];
    while queue {
        current = queue.pop(0);
        if jid(current) == jid(b) {
            return dist[jid(current)];
        }
        for nxt in person_neighbours(current) {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = dist[jid(current)] + 1;
                queue.append(nxt);
            }
        }
    }
    return -1;
}

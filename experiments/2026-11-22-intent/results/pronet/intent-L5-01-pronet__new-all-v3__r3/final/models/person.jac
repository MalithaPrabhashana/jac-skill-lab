import time;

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
    has ts: int;
}

edge Connected: Person --> Person {}
edge WorksAt: Person --> Company {}
edge Authored: Person --> Post {}

obj SuggestionItem {
    has id: str;
    has name: str;
    has headline: str;
    has mutual: int;
}

obj FeedItem {
    has author_id: str;
    has author_name: str;
    has text: str;
    has ts: int;
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id { return p; }
    }
    return None;
}

def find_company(name: str) -> Company | None {
    target = name.strip().lower();
    for c in [root -->][?:Company] {
        if c.name.strip().lower() == target { return c; }
    }
    return None;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> Person | None {
    if not name.strip() { return None; }
    return root ++> Person(name=name.strip(), headline=headline.strip(), skills=skills);
}

def:protect list_people() -> list[Person] {
    return [root -->][?:Person];
}

def:protect get_person(person_id: str) -> Person | None {
    return find_person(person_id);
}

def:protect update_person(person_id: str, headline: str, skills: list[str]) -> bool {
    p: Person | None = find_person(person_id);
    if p is None { return False; }
    p.headline = headline.strip();
    p.skills = skills;
    return True;
}

def:protect connect_people(a_id: str, b_id: str) -> bool {
    a: Person | None = find_person(a_id);
    b: Person | None = find_person(b_id);
    if a is None or b is None { return False; }
    if jid(a) == jid(b) { return False; }
    if b in [a ->:Connected:->] { return True; }
    a +>:Connected:+> b;
    b +>:Connected:+> a;
    return True;
}

def:protect get_connections(person_id: str) -> list[Person] {
    p: Person | None = find_person(person_id);
    if p is None { return []; }
    return [p ->:Connected:->];
}

def:protect get_suggestions(person_id: str) -> list[SuggestionItem] {
    p: Person | None = find_person(person_id);
    if p is None { return []; }
    direct: list[Person] = [p ->:Connected:->];
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    nodes: dict[str, Person] = {};
    for f in direct {
        for fof in [f ->:Connected:->] {
            fid = jid(fof);
            if fid == person_id { continue; }
            if fid in direct_ids { continue; }
            counts[fid] = counts.get(fid, 0) + 1;
            nodes[fid] = fof;
        }
    }
    items: list[SuggestionItem] = [
        SuggestionItem(id=fid, name=nodes[fid].name, headline=nodes[fid].headline, mutual=counts[fid])
        for fid in counts
    ];
    return sorted(items, key=lambda (s: SuggestionItem) -> int { return -s.mutual; });
}

def:protect set_works_at(person_id: str, company_name: str) -> bool {
    p: Person | None = find_person(person_id);
    if p is None { return False; }
    name = company_name.strip();
    del [edge p ->:WorksAt:->];
    if not name { return True; }
    company: Company | None = find_company(name);
    if company is None {
        company = root ++> Company(name=name);
    }
    if company is not None {
        p +>:WorksAt:+> company;
    }
    return True;
}

def:protect get_company_for(person_id: str) -> str {
    p: Person | None = find_person(person_id);
    if p is None { return ""; }
    cs: list[Company] = [p ->:WorksAt:->];
    if len(cs) == 0 { return ""; }
    return cs[0].name;
}

def:protect add_post(person_id: str, text: str) -> Post | None {
    p: Person | None = find_person(person_id);
    if p is None or not text.strip() { return None; }
    return p +>:Authored:+> Post(text=text.strip(), ts=int(time.time()));
}

def:protect get_feed(person_id: str) -> list[FeedItem] {
    p: Person | None = find_person(person_id);
    if p is None { return []; }
    items: list[FeedItem] = [];
    for c in [p ->:Connected:->] {
        for post in [c ->:Authored:->] {
            items.append(FeedItem(author_id=jid(c), author_name=c.name, text=post.text, ts=post.ts));
        }
    }
    return sorted(items, key=lambda (i: FeedItem) -> int { return -i.ts; });
}

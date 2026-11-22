import time;
import from .models { Person, Post, Connects, Authored, Suggestion, FeedItem }

def:protect add_person(name: str, headline: str, skills_csv: str, company: str, title: str) -> Person | None {
    if not name.strip() {
        return None;
    }
    skills: list[str] = [s.strip() for s in skills_csv.split(",") if s.strip()];
    return root ++> Person(name=name.strip(), headline=headline.strip(), skills=skills,
                            company=company.strip(), title=title.strip());
}

def:protect list_people -> list[Person] {
    return [root -->][?:Person];
}

def get_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:protect get_person_detail(person_id: str) -> Person | None {
    return get_person(person_id);
}

def:protect update_profile(person_id: str, headline: str, skills_csv: str) -> bool {
    p = get_person(person_id);
    if p is None {
        return False;
    }
    p.headline = headline.strip();
    p.skills = [s.strip() for s in skills_csv.split(",") if s.strip()];
    return True;
}

def:protect update_employer(person_id: str, company: str, title: str) -> bool {
    p = get_person(person_id);
    if p is None {
        return False;
    }
    p.company = company.strip();
    p.title = title.strip();
    return True;
}

def:protect connect_people(person_id: str, other_id: str) -> bool {
    a = get_person(person_id);
    b = get_person(other_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    for existing in [a ->:Connects:->] {
        if jid(existing) == jid(b) {
            return True;
        }
    }
    a +>:Connects:+> b;
    b +>:Connects:+> a;
    return True;
}

def:protect list_connections(person_id: str) -> list[Person] {
    p = get_person(person_id);
    if p is None {
        return [];
    }
    return [p ->:Connects:->];
}

def:protect suggestions(person_id: str) -> list[Suggestion] {
    p = get_person(person_id);
    if p is None {
        return [];
    }
    direct = [p ->:Connects:->];
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    nodes: dict[str, Person] = {};
    for d in direct {
        for fof in [d ->:Connects:->] {
            fid = jid(fof);
            if fid == jid(p) {
                continue;
            }
            if fid in direct_ids {
                continue;
            }
            counts[fid] = counts.get(fid, 0) + 1;
            nodes[fid] = fof;
        }
    }
    ids = list(counts.keys());
    ids = sorted(ids, key=lambda (i: str) -> int { return -counts[i]; });
    return [Suggestion(id=i, name=nodes[i].name, headline=nodes[i].headline, mutual=counts[i]) for i in ids];
}

def:protect feed(person_id: str) -> list[FeedItem] {
    p = get_person(person_id);
    if p is None {
        return [];
    }
    items: list[FeedItem] = [];
    for c in [p ->:Connects:->] {
        for post in [c ->:Authored:->] {
            items.append(FeedItem(author=c.name, content=post.content, ts=post.ts));
        }
    }
    return sorted(items, key=lambda (i: FeedItem) -> int { return -i.ts; });
}

def:protect add_post(person_id: str, content: str) -> Post | None {
    p = get_person(person_id);
    if p is None or not content.strip() {
        return None;
    }
    ts = int(time.time() * 1000);
    return p +>:Authored:+> Post(content=content.strip(), ts=ts);
}

def:protect own_posts(person_id: str) -> list[Post] {
    p = get_person(person_id);
    if p is None {
        return [];
    }
    return sorted([p ->:Authored:->], key=lambda (post: Post) -> int { return -post.ts; });
}

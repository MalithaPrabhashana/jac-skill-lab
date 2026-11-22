import from server.models { Person, Post, Job, Connected, Authored }
import time;
import datetime;

obj FeedItem {
    has author_id: str;
    has author_name: str;
    has text: str;
    has created_at: int;
    has created_at_display: str;
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id { return p; }
    }
    return None;
}

def find_job(job_id: str) -> Job | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id { return j; }
    }
    return None;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> Person | None {
    if not name.strip() { return None; }
    return root ++> Person(name=name.strip(), headline=headline.strip(), skills=skills);
}

def:protect list_people -> list[Person] {
    return [root -->][?:Person];
}

def:protect get_person(person_id: str) -> Person | None {
    return find_person(person_id);
}

def:protect update_person(person_id: str, name: str, headline: str, skills: list[str]) -> bool {
    p = find_person(person_id);
    if p is None or not name.strip() { return False; }
    p.name = name.strip();
    p.headline = headline.strip();
    p.skills = skills;
    return True;
}

def:protect set_employer(person_id: str, company: str, title: str) -> bool {
    p = find_person(person_id);
    if p is None { return False; }
    p.company = company.strip();
    p.title = title.strip();
    return True;
}

def:protect connect_people(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or jid(a) == jid(b) { return False; }
    if b in [a ->:Connected:->] { return False; }
    a +>:Connected():+> b;
    b +>:Connected():+> a;
    return True;
}

def:protect get_connections(person_id: str) -> list[Person] {
    p = find_person(person_id);
    if p is None { return []; }
    return [p ->:Connected:->];
}

def:protect suggest_people(person_id: str) -> list[Person] {
    p = find_person(person_id);
    if p is None { return []; }
    direct = [p ->:Connected:->];
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    nodes: dict[str, Person] = {};
    for friend in direct {
        for fof in [friend ->:Connected:->] {
            fid = jid(fof);
            if fid == jid(p) or fid in direct_ids { continue; }
            if fid in counts {
                counts[fid] = counts[fid] + 1;
            } else {
                counts[fid] = 1;
                nodes[fid] = fof;
            }
        }
    }
    ranked = sorted(counts.keys(), key=lambda (k: str) -> int { return -counts[k]; });
    return [nodes[k] for k in ranked];
}

def:protect add_post(person_id: str, text: str) -> Post | None {
    p = find_person(person_id);
    if p is None or not text.strip() { return None; }
    now = time.time();
    display = datetime.datetime.now().strftime("%Y-%m-%d %H:%M");
    post = Post(text=text.strip(), created_at=int(now), created_at_display=display);
    p +>:Authored:+> post;
    return post;
}

def:protect get_feed(person_id: str) -> list[FeedItem] {
    p = find_person(person_id);
    if p is None { return []; }
    items: list[FeedItem] = [];
    for friend in [p ->:Connected:->] {
        for post in [friend ->:Authored:->] {
            items.append(FeedItem(
                author_id=jid(friend),
                author_name=friend.name,
                text=post.text,
                created_at=post.created_at,
                created_at_display=post.created_at_display
            ));
        }
    }
    return sorted(items, key=lambda (i: FeedItem) -> int { return -i.created_at; });
}

def:protect add_job(title: str, company: str, description: str, skills: list[str]) -> Job | None {
    if not title.strip() or not company.strip() { return None; }
    return root ++> Job(title=title.strip(), company=company.strip(), description=description.strip(), skills=skills);
}

def:protect list_jobs -> list[Job] {
    return [root -->][?:Job];
}

def:protect get_job(job_id: str) -> Job | None {
    return find_job(job_id);
}

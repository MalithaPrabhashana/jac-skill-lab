import time;

node Person {
    has name: str,
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        title: str = "";
}

node Post {
    has text: str,
        ts: int,
        posted_at: str;
}

node Job {
    has title: str,
        company: str = "",
        description: str = "",
        skills: list[str] = [];
}

edge Connected: Person --> Person {}
edge Posted: Person --> Post {}

obj Suggestion {
    has person: Person,
        mutual: int;
}

obj FeedItem {
    has post: Post,
        author: Person;
}

def parse_skills(csv: str) -> list[str] {
    return [s.strip() for s in csv.split(",") if s.strip()];
}

def:protect add_person(name: str, headline: str, skills_csv: str, company: str, title: str) -> Person | None {
    if not name.strip() { return None; }
    return root ++> Person(
        name=name.strip(),
        headline=headline.strip(),
        skills=parse_skills(skills_csv),
        company=company.strip(),
        title=title.strip()
    );
}

def:protect list_people -> list[Person] {
    return [root -->][?:Person];
}

def:protect get_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id { return p; }
    }
    return None;
}

def:protect update_person(person_id: str, headline: str, skills_csv: str, company: str, title: str) -> Person | None {
    p = get_person(person_id);
    if p is None { return None; }
    p.headline = headline.strip();
    p.skills = parse_skills(skills_csv);
    p.company = company.strip();
    p.title = title.strip();
    return p;
}

def:protect connect_people(a_id: str, b_id: str) -> bool {
    a = get_person(a_id);
    b = get_person(b_id);
    if a is None or b is None or a_id == b_id { return False; }
    if b in [a ->:Connected:->] { return True; }
    a +>:Connected:+> b;
    b +>:Connected:+> a;
    return True;
}

def:protect connections_of(person_id: str) -> list[Person] {
    p = get_person(person_id);
    if p is None { return []; }
    return [p ->:Connected:->];
}

def:protect suggestions_for(person_id: str) -> list[Suggestion] {
    p = get_person(person_id);
    if p is None { return []; }
    direct = [p ->:Connected:->];
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    cand: dict[str, Person] = {};
    for d in direct {
        for f in [d ->:Connected:->] {
            fid = jid(f);
            if fid == person_id or fid in direct_ids { continue; }
            if fid in counts {
                counts[fid] = counts[fid] + 1;
            } else {
                counts[fid] = 1;
                cand[fid] = f;
            }
        }
    }
    ids = sorted(list(counts.keys()), key=lambda (i: str) -> int { return -counts[i]; });
    return [Suggestion(person=cand[i], mutual=counts[i]) for i in ids];
}

def:protect add_post(person_id: str, text: str) -> Post | None {
    p = get_person(person_id);
    if p is None or not text.strip() { return None; }
    now = int(time.time());
    post = Post(
        text=text.strip(),
        ts=now,
        posted_at=time.strftime("%Y-%m-%d %H:%M", time.localtime(now))
    );
    p +>:Posted:+> post;
    return post;
}

def:protect feed_for(person_id: str) -> list[FeedItem] {
    p = get_person(person_id);
    if p is None { return []; }
    items: list[FeedItem] = [];
    for f in [p ->:Connected:->] {
        for post in [f ->:Posted:->] {
            items.append(FeedItem(post=post, author=f));
        }
    }
    return sorted(items, key=lambda (i: FeedItem) -> int { return -i.post.ts; });
}

def:protect add_job(title: str, company: str, description: str, skills_csv: str) -> Job | None {
    if not title.strip() { return None; }
    return root ++> Job(
        title=title.strip(),
        company=company.strip(),
        description=description.strip(),
        skills=parse_skills(skills_csv)
    );
}

def:protect list_jobs -> list[Job] {
    return [root -->][?:Job];
}

def:protect get_job(job_id: str) -> Job | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id { return j; }
    }
    return None;
}

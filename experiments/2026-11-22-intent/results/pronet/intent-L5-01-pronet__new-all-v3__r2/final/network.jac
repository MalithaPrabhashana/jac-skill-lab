import time;
import from ai { FitRating, rate_fit, ask_network }

node Person {
    has name: str;
    has headline: str = "";
    has skills: list[str] = [];
    has company: str = "";
}

node Post {
    has text: str;
    has ts: int;
}

node JobOpening {
    has title: str;
    has company: str = "";
    has description: str = "";
}

edge Connection: Person --> Person {}
edge Authored: Person --> Post {}

obj Suggestion {
    has person: Person;
    has mutual: int;
}

obj FeedItem {
    has post_id: str;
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

def find_job(job_id: str) -> JobOpening | None {
    for j in [root -->][?:JobOpening] {
        if jid(j) == job_id { return j; }
    }
    return None;
}

def:protect add_person(name: str, headline: str, skills: list[str], company: str) -> Person | None {
    clean = name.strip();
    if not clean { return None; }
    return root ++> Person(name=clean, headline=headline.strip(), skills=skills, company=company.strip());
}

def:protect list_people() -> list[Person] {
    return [root -->][?:Person];
}

def:protect get_person(person_id: str) -> Person | None {
    return find_person(person_id);
}

def:protect update_person(person_id: str, headline: str, skills: list[str], company: str) -> bool {
    p = find_person(person_id);
    if p is None { return False; }
    p.headline = headline.strip();
    p.skills = skills;
    p.company = company.strip();
    return True;
}

def:protect connect_people(a_id: str, b_id: str) -> bool {
    if a_id == b_id { return False; }
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None { return False; }
    existing = [a ->:Connection:->];
    if b in existing { return False; }
    a +>:Connection:+> b;
    b +>:Connection:+> a;
    return True;
}

def:protect list_connections(person_id: str) -> list[Person] {
    p = find_person(person_id);
    if p is None { return []; }
    return [p ->:Connection:->];
}

def:protect suggest_people(person_id: str) -> list[Suggestion] {
    p = find_person(person_id);
    if p is None { return []; }
    direct = [p ->:Connection:->];
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    candidates: dict[str, Person] = {};
    for d in direct {
        for fof in [d ->:Connection:->] {
            fid = jid(fof);
            if fid == person_id { continue; }
            if fid in direct_ids { continue; }
            if fid in counts { counts[fid] = counts[fid] + 1; }
            else { counts[fid] = 1; candidates[fid] = fof; }
        }
    }
    result: list[Suggestion] = [];
    for cid in counts {
        result.append(Suggestion(person=candidates[cid], mutual=counts[cid]));
    }
    result = sorted(result, key=lambda (s: Suggestion) -> int { return -s.mutual; });
    return result;
}

def:protect add_post(person_id: str, text: str) -> Post | None {
    p = find_person(person_id);
    clean = text.strip();
    if p is None or not clean { return None; }
    post = Post(text=clean, ts=int(time.time() * 1000));
    p +>:Authored:+> post;
    return post;
}

def:protect list_feed(person_id: str) -> list[FeedItem] {
    p = find_person(person_id);
    if p is None { return []; }
    items: list[FeedItem] = [];
    for friend in [p ->:Connection:->] {
        for post in [friend ->:Authored:->] {
            items.append(FeedItem(post_id=jid(post), author_id=jid(friend), author_name=friend.name, text=post.text, ts=post.ts));
        }
    }
    items = sorted(items, key=lambda (i: FeedItem) -> int { return -i.ts; });
    return items;
}

def:protect add_job(title: str, company: str, description: str) -> JobOpening | None {
    clean = title.strip();
    if not clean { return None; }
    return root ++> JobOpening(title=clean, company=company.strip(), description=description.strip());
}

def:protect list_jobs() -> list[JobOpening] {
    return [root -->][?:JobOpening];
}

def:protect get_job(job_id: str) -> JobOpening | None {
    return find_job(job_id);
}

def:protect rate_person_for_job(person_id: str, job_id: str) -> FitRating | None {
    p = find_person(person_id);
    j = find_job(job_id);
    if p is None or j is None { return None; }
    return rate_fit(p.name, p.headline, p.skills, p.company, j.title, j.company, j.description);
}

def:protect ask_about_network(question: str) -> str {
    people = [root -->][?:Person];
    jobs = [root -->][?:JobOpening];
    lines: list[str] = [];
    for p in people {
        conn_names = [n.name for n in [p ->:Connection:->]];
        post_texts = [po.text for po in [p ->:Authored:->]];
        conn_str = ", ".join(conn_names) if conn_names else "none";
        post_str = " | ".join(post_texts) if post_texts else "none";
        skill_str = ", ".join(p.skills) if p.skills else "none";
        line = "Person: " + p.name + ". Headline: " + p.headline + ". Skills: " + skill_str + ". Works at: " + p.company + ". Connections: " + conn_str + ". Posts: " + post_str + ".";
        lines.append(line);
    }
    for j in jobs {
        line = "Job opening: " + j.title + " at " + j.company + ". Description: " + j.description + ".";
        lines.append(line);
    }
    summary = "\n".join(lines) if lines else "The network is empty.";
    return ask_network(question, summary);
}

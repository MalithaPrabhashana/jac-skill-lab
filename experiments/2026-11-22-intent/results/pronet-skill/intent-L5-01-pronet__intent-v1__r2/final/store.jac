import time;
import from ai { rate_fit, ask_network, FitRating }

node Person {
    has name: str;
    has headline: str = "";
    has skills: list[str] = [];
    has company: str = "";
    has title: str = "";
}

node Post {
    has text: str;
    has ts: int;
}

node JobOpening {
    has title: str;
    has company: str;
    has description: str;
}

edge Connection: Person --> Person {}
edge Authored: Person --> Post {}

obj PersonSummary {
    has id: str;
    has name: str;
    has headline: str;
    has skills: list[str];
    has company: str;
    has title: str;
}

obj FeedItem {
    has post_id: str;
    has author_id: str;
    has author_name: str;
    has text: str;
    has ts: int;
}

obj Suggestion {
    has person_id: str;
    has name: str;
    has headline: str;
    has mutual: int;
}

def to_summary(p: Person) -> PersonSummary {
    return PersonSummary(
        id=jid(p),
        name=p.name,
        headline=p.headline,
        skills=p.skills,
        company=p.company,
        title=p.title
    );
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

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    name = name.strip();
    if not name { return None; }
    clean_skills = [s.strip() for s in skills if s.strip()];
    made: Person = Person(name=name, headline=headline.strip(), skills=clean_skills);
    root ++> made;
    return to_summary(made);
}

def:protect list_people -> list[PersonSummary] {
    return [to_summary(p) for p in [root -->][?:Person]];
}

def:protect get_person(person_id: str) -> PersonSummary | None {
    p = find_person(person_id);
    if p is None { return None; }
    return to_summary(p);
}

def:protect update_work(person_id: str, company: str, title: str) -> bool {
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
    existing_ids = [jid(x) for x in [a ->:Connection:->]];
    if jid(b) in existing_ids { return False; }
    a +>:Connection:+> b;
    b +>:Connection:+> a;
    return True;
}

def:protect list_connections(person_id: str) -> list[PersonSummary] {
    p = find_person(person_id);
    if p is None { return []; }
    return [to_summary(c) for c in [p ->:Connection:->]];
}

def:protect suggestions(person_id: str) -> list[Suggestion] {
    p = find_person(person_id);
    if p is None { return []; }
    direct = [p ->:Connection:->];
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    cand: dict[str, Person] = {};
    for f in direct {
        for fof in [f ->:Connection:->] {
            fid = jid(fof);
            if fid == jid(p) or fid in direct_ids { continue; }
            counts[fid] = counts.get(fid, 0) + 1;
            cand[fid] = fof;
        }
    }
    ids = sorted(list(counts.keys()), key=lambda (i: str) -> int { return -counts[i]; });
    return [
        Suggestion(person_id=i, name=cand[i].name, headline=cand[i].headline, mutual=counts[i])
        for i in ids
    ];
}

def:protect write_post(person_id: str, text: str) -> bool {
    p = find_person(person_id);
    clean_text = text.strip();
    if p is None or not clean_text { return False; }
    p +>:Authored:+> Post(text=clean_text, ts=int(time.time() * 1000));
    return True;
}

def:protect feed(person_id: str) -> list[FeedItem] {
    p = find_person(person_id);
    if p is None { return []; }
    items: list[FeedItem] = [];
    for f in [p ->:Connection:->] {
        for post in [f ->:Authored:->] {
            items.append(FeedItem(
                post_id=jid(post),
                author_id=jid(f),
                author_name=f.name,
                text=post.text,
                ts=post.ts
            ));
        }
    }
    return sorted(items, key=lambda (x: FeedItem) -> int { return -x.ts; });
}

def:protect add_job(title: str, company: str, description: str) -> JobOpening | None {
    clean_title = title.strip();
    if not clean_title { return None; }
    made: JobOpening = JobOpening(title=clean_title, company=company.strip(), description=description.strip());
    root ++> made;
    return made;
}

def:protect list_jobs -> list[JobOpening] {
    return [root -->][?:JobOpening];
}

def:protect get_job(job_id: str) -> JobOpening | None {
    return find_job(job_id);
}

def:protect rate_person_for_job(person_id: str, job_id: str) -> FitRating | None {
    p = find_person(person_id);
    j = find_job(job_id);
    if p is None or j is None { return None; }
    return rate_fit(p.name, p.headline, p.skills, p.company, p.title, j.title, j.company, j.description);
}

def:protect ask_about_network(question: str) -> str {
    people = [root -->][?:Person];
    lines: list[str] = [];
    for p in people {
        conns = ", ".join([c.name for c in [p ->:Connection:->]]);
        skills_txt = ", ".join(p.skills);
        work_txt = f"{p.title} at {p.company}" if p.title or p.company else "not recorded";
        lines.append(
            f"- {p.name}: headline \"{p.headline}\"; skills: {skills_txt}; works: {work_txt}; connections: {conns}"
        );
        for post in [p ->:Authored:->] {
            lines.append(f"  post by {p.name}: \"{post.text}\"");
        }
    }
    context = "\n".join(lines);
    if not context.strip() {
        context = "The network has no people yet.";
    }
    return ask_network(question, context);
}

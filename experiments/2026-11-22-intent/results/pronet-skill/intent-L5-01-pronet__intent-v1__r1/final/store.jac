import time;

node Person {
    has name: str,
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        job_title: str = "";
}

node Post {
    has content: str,
        ts: int = 0,
        author_name: str = "";
}

node JobOpening {
    has title: str,
        company: str = "",
        description: str = "";
}

edge Connects: Person --> Person {}
edge Authored: Person --> Post {}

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

def:protect add_person(name: str, headline: str, skills: list[str], company: str, job_title: str) -> Person | None {
    if not name.strip() { return None; }
    return root ++> Person(
        name=name.strip(),
        headline=headline.strip(),
        skills=skills,
        company=company.strip(),
        job_title=job_title.strip()
    );
}

def:protect list_people -> list[Person] {
    return [root -->][?:Person];
}

def:protect get_person(person_id: str) -> Person | None {
    return find_person(person_id);
}

def:protect update_person(person_id: str, headline: str, skills: list[str], company: str, job_title: str) -> Person | None {
    person = find_person(person_id);
    if person is None { return None; }
    person.headline = headline.strip();
    person.skills = skills;
    person.company = company.strip();
    person.job_title = job_title.strip();
    return person;
}

def:protect connectable_people(person_id: str) -> list[Person] {
    person = find_person(person_id);
    if person is None { return []; }
    direct_ids: list[str] = [jid(p) for p in [person ->:Connects:->]];
    return [p for p in [root -->][?:Person] if jid(p) != person_id and jid(p) not in direct_ids];
}

def:protect connect_people(a_id: str, b_id: str) -> bool {
    if a_id == b_id { return False; }
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None { return False; }
    existing_ids: list[str] = [jid(p) for p in [a ->:Connects:->]];
    if b_id in existing_ids { return False; }
    a +>:Connects():+> b;
    b +>:Connects():+> a;
    return True;
}

def:protect add_post(person_id: str, content: str) -> Post | None {
    person = find_person(person_id);
    if person is None or not content.strip() { return None; }
    post = Post(content=content.strip(), ts=int(time.time() * 1000), author_name=person.name);
    person +>:Authored():+> post;
    return post;
}

def:protect list_jobs -> list[JobOpening] {
    return [root -->][?:JobOpening];
}

def:protect get_job(job_id: str) -> JobOpening | None {
    return find_job(job_id);
}

def:protect add_job(title: str, company: str, description: str) -> JobOpening | None {
    if not title.strip() { return None; }
    return root ++> JobOpening(
        title=title.strip(),
        company=company.strip(),
        description=description.strip()
    );
}

node Person {
    has name: str,
        headline: str = "",
        company: str = "",
        skills: list[str] = [];
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:protect add_person(name: str, headline: str, company: str, skills: list[str]) -> Person | None {
    if not name.strip() {
        return None;
    }
    return root ++> Person(name=name.strip(), headline=headline.strip(), company=company.strip(), skills=skills);
}

def:protect list_people -> list[Person] {
    return [root -->][?:Person];
}

def:protect get_person(person_id: str) -> Person | None {
    return find_person(person_id);
}

def:protect update_person(person_id: str, name: str, headline: str, company: str, skills: list[str]) -> Person | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    p.name = name.strip();
    p.headline = headline.strip();
    p.company = company.strip();
    p.skills = skills;
    return p;
}

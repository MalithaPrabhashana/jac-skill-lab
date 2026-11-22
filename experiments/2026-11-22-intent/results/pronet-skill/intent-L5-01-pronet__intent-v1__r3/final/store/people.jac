node Person {
    has name: str;
    has headline: str = "";
    has skills: list[str] = [];
    has company: str = "";
}

edge ConnectedTo: Person --> Person {}

def:protect add_person(name: str, headline: str, skills: list[str], company: str) -> Person | None {
    if not name.strip() {
        return None;
    }
    return root ++> Person(name=name.strip(), headline=headline.strip(), skills=skills, company=company.strip());
}

def:protect list_people -> list[Person] {
    return [root -->][?:Person];
}

def:protect get_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:protect update_person(person_id: str, headline: str, skills: list[str], company: str) -> bool {
    p = get_person(person_id);
    if p is None {
        return False;
    }
    p.headline = headline.strip();
    p.skills = skills;
    p.company = company.strip();
    return True;
}

def:protect connect_people(a_id: str, b_id: str) -> bool {
    a = get_person(a_id);
    b = get_person(b_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if b in [a ->:ConnectedTo:->] {
        return False;
    }
    a +>:ConnectedTo():+> b;
    b +>:ConnectedTo():+> a;
    return True;
}

def:protect connections_of(person_id: str) -> list[Person] {
    p = get_person(person_id);
    if p is None {
        return [];
    }
    return [p ->:ConnectedTo:->];
}

obj Suggestion {
    has person: Person;
    has mutual: int;
}

def:protect suggestions_for(person_id: str) -> list[Suggestion] {
    p = get_person(person_id);
    if p is None {
        return [];
    }
    direct: list[Person] = [p ->:ConnectedTo:->];
    direct_ids: list[str] = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    refs: dict[str, Person] = {};
    for friend in direct {
        for fof in [friend ->:ConnectedTo:->] {
            fid = jid(fof);
            if fid != jid(p) and fid not in direct_ids {
                counts[fid] = counts.get(fid, 0) + 1;
                refs[fid] = fof;
            }
        }
    }
    result: list[Suggestion] = [Suggestion(person=refs[k], mutual=counts[k]) for k in counts];
    return sorted(result, key=lambda (s: Suggestion) -> int { return -s.mutual; });
}

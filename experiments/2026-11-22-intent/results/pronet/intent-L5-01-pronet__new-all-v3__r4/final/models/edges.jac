import from .person { Person, find_person }

edge Connects: Person --> Person {}

obj Suggestion {
    has person: Person,
        mutual: int;
}

def:protect connect_people(person_a_id: str, person_b_id: str) -> bool {
    a = find_person(person_a_id);
    b = find_person(person_b_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if len([a ->:Connects:-> b]) > 0 {
        return False;
    }
    a +>:Connects():+> b;
    b +>:Connects():+> a;
    return True;
}

def get_connections(person: Person) -> list[Person] {
    return [person ->:Connects:->];
}

def:protect list_connections(person_id: str) -> list[Person] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    return get_connections(p);
}

def:protect suggest_people(person_id: str) -> list[Suggestion] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = get_connections(p);
    direct_ids = [jid(d) for d in direct];
    counts: dict[str, int] = {};
    by_id: dict[str, Person] = {};
    for c in direct {
        for q in get_connections(c) {
            qid = jid(q);
            if qid == person_id or qid in direct_ids {
                continue;
            }
            counts[qid] = counts.get(qid, 0) + 1;
            by_id[qid] = q;
        }
    }
    ranked = sorted(counts.keys(), key=lambda (k: str) -> int { return -counts[k]; });
    return [Suggestion(person=by_id[k], mutual=counts[k]) for k in ranked];
}

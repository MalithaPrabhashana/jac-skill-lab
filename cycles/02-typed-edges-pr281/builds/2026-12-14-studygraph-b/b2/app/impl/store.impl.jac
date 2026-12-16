impl now -> float {
    return time.time();
}

impl today -> str {
    return datetime.date.today().isoformat();
}

impl profile -> Profile {
    found = [root --> [?:Profile]];
    if found {
        return found[0];
    }
    return root ++> Profile();
}

impl mark_active {
    p = profile();
    day = today();
    if day not in p.days {
        p.days = p.days + [day];
    }
}

impl my_courses -> list[Course] {
    return sorted([root --> [?:Course]], key=lambda (c: Course) -> float { c.created });
}

impl my_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found. It may have been deleted.");
}

impl notes_of(course: Course) -> list[Note] {
    return sorted([course ->:Holds:->], key=lambda (n: Note) -> float { n.created });
}

impl course_note(course: Course, note_id: str) -> Note {
    for n in [course ->:Holds:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found. It may have been deleted.");
}

impl concept_key(name: str) -> str {
    lowered = name.lower().replace("-", " ").replace("_", " ");
    kept = "".join([ch if ch.isalnum() or ch == " " else " " for ch in lowered]);
    words = kept.split();
    if len(words) > 1 and words[0] in ["the", "a", "an"] {
        words = words[1:];
    }
    if len(words) > 0 {
        last = words[-1];
        if len(last) > 3 and last.endswith("ies") {
            words[-1] = last[:-3] + "y";
        } elif len(last) > 3
            and last.endswith("s")
            and not last.endswith("ss")
            and not last.endswith("us")
            and not last.endswith("is")
        {
            words[-1] = last[:-1];
        }
    }
    return " ".join(words);
}

impl concepts_of(course: Course) -> list[Concept] {
    return [course ->:Covers:->];
}

impl course_concept(course: Course, concept_id: str) -> Concept {
    for c in [course ->:Covers:->] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found. It may have been removed.");
}

impl concept_by_key(course: Course, key: str) -> Concept | None {
    for c in [course ->:Covers:->] {
        if c.key == key {
            return c;
        }
    }
    return None;
}

impl course_mastery(course: Course) -> float {
    cs = [course ->:Covers:->];
    if len(cs) == 0 {
        return 0.0;
    }
    return sum([c.mastery for c in cs]) / len(cs);
}

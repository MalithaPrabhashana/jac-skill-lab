impl now -> float {
    return time.time();
}

impl concept_key(name: str) -> str {
    words = re.sub(r"[^a-z0-9]+", " ", name.lower()).split();
    keyed: list[str] = [];
    for w in words {
        if len(w) > 3 and w.endswith("ies") {
            keyed.append(w[:-3] + "y");
        } elif len(w) > 3 and w.endswith("s") and not w.endswith("ss") {
            keyed.append(w[:-1]);
        } else {
            keyed.append(w);
        }
    }
    return " ".join(keyed);
}

impl my_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found. It may have been deleted.");
}

impl note_of(course: Course, note_id: str) -> Note {
    for n in [course ->:HasNote:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found in this course.");
}

impl concept_of(course: Course, concept_id: str) -> Concept {
    for c in [course ->:HasConcept:->] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found in this course.");
}

impl level_of(c: Concept) -> str {
    if c.reviews == 0 {
        return "new";
    }
    if c.mastery < 0.4 {
        return "weak";
    }
    if c.mastery < 0.75 {
        return "learning";
    }
    return "strong";
}

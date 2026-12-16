impl new_id -> str {
    return uuid.uuid4().hex[:12];
}

impl now -> float {
    return time.time();
}

impl concept_key(name: str) -> str {
    words = [
        w
        for w in "".join([ch if ch.isalnum() else " " for ch in name.lower()]).split()
        if w != ""
    ];
    if len(words) > 1 and words[0] in ["the", "a", "an"] {
        words = words[1:];
    }
    joined = " ".join(words);
    if joined.endswith("ies") and len(joined) > 4 {
        return joined[:-3] + "y";
    }
    if joined.endswith("s") and not joined.endswith("ss") and len(joined) > 3 {
        return joined[:-1];
    }
    return joined;
}

impl my_courses -> list[Course] {
    return sorted(
        [c for c in [root --> [?:Course]]], key=lambda (c: Course) -> float { c.created }
    );
}

impl find_course(cid: str) -> Course {
    for c in [root --> [?:Course]] {
        if c.id == cid {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found. It may have been deleted.");
}

impl course_notes(c: Course) -> list[Note] {
    return [n for n in [c ->:HasNote:->]];
}

impl course_concepts(c: Course) -> list[Concept] {
    return [k for k in [c ->:HasConcept:->]];
}

impl find_note(c: Course, nid: str) -> Note {
    for n in course_notes(c) {
        if n.id == nid {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found. It may have been deleted.");
}

impl find_concept(c: Course, kid: str) -> Concept {
    for k in course_concepts(c) {
        if k.id == kid {
            return k;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl concept_notes(k: Concept) -> list[Note] {
    return [n for n in [k ->:FromNote:->]];
}

impl note_concepts(n: Note) -> list[Concept] {
    return [k for k in [n <-:FromNote:<-]];
}

impl note_info(c: Course, n: Note) -> NoteInfo {
    url = "";
    if n.file is not None {
        try {
            url = n.file.url();
        } except Exception {
            url = "";
        }
    }
    return NoteInfo(
        id=n.id,
        course_id=c.id,
        title=n.title,
        kind=n.kind,
        status=n.status,
        stage=n.stage,
        error=n.error,
        created=n.created,
        concepts=len(note_concepts(n)),
        chars=len(n.text),
        file_url=url,
    );
}

impl concept_info(k: Concept) -> ConceptInfo {
    return ConceptInfo(
        id=k.id,
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=k.mastery,
        reviews=k.reviews,
        next_review=k.next_review,
        notes=[n.id for n in concept_notes(k)],
    );
}

impl average_mastery(ks: list[Concept]) -> float {
    if len(ks) == 0 {
        return 0.0;
    }
    return sum([k.mastery for k in ks]) / len(ks);
}

impl course_info(c: Course) -> CourseInfo {
    ks = course_concepts(c);
    t = now();
    return CourseInfo(
        id=c.id,
        name=c.name,
        created=c.created,
        notes=len(course_notes(c)),
        concepts=len(ks),
        mastery=average_mastery(ks),
        due=len([k for k in ks if k.next_review <= t]),
    );
}

impl course_chat(c: Course) -> ChatLog {
    found = [x for x in [c ->:HasChat:->]];
    if len(found) > 0 {
        return found[0];
    }
    log = ChatLog();
    c +>:HasChat:+> log;
    return log;
}

impl course_quizzes(c: Course) -> list[Quiz] {
    return [q for q in [c ->:HasQuiz:->]];
}

impl course_summary(c: Course) -> Summary | None {
    found = [s for s in [c ->:HasSummary:->]];
    if len(found) > 0 {
        return found[0];
    }
    return None;
}

impl my_activity -> Activity {
    found = [a for a in [root --> [?:Activity]]];
    if len(found) > 0 {
        return found[0];
    }
    a = Activity();
    root ++> a;
    return a;
}

impl log_activity {
    a = my_activity();
    kept = a.stamps;
    if len(kept) > 3000 {
        kept = kept[-2000:];
    }
    a.stamps = kept + [now()];
}

impl band(m: float) -> str {
    if m >= 0.75 {
        return "strong";
    }
    if m >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl purge_course(c: Course) {
    for k in course_concepts(c) {
        del k;
    }
    for n in course_notes(c) {
        del n;
    }
    for q in course_quizzes(c) {
        del q;
    }
    for x in [c ->:HasChat:->] {
        del x;
    }
    for s in [c ->:HasSummary:->] {
        del s;
    }
}

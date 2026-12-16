impl new_id -> str {
    return uuid.uuid4().hex[:12];
}

impl now_iso -> str {
    return datetime.now(timezone.utc).isoformat();
}

impl my_courses -> list[Course] {
    return [root --> [?:Course]];
}

impl my_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if c.id == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found.");
}

impl course_notes(c: Course) -> list[Note] {
    return [c --> [?:Note]];
}

impl course_concepts(c: Course) -> list[Concept] {
    return [c --> [?:Concept]];
}

impl find_note(c: Course, note_id: str) -> Note {
    for n in [c --> [?:Note]] {
        if n.id == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl log_activity(c: Course, kind: str, detail: str = "", score: float = -1.0) {
    c ++> Activity(at=now_iso(), kind=kind, detail=detail, score=score);
}

impl note_view(n: Note) -> NoteView {
    preview = " ".join(n.text[:240].split());
    return NoteView(
        id=n.id,
        title=n.title,
        kind=n.kind,
        status=n.status,
        error=n.error,
        created=n.created,
        chars=len(n.text),
        concept_count=len([n ->:Mentions:->]),
        preview=preview,
        doc=n.doc,
    );
}

impl is_due(k: Concept, now: str) -> bool {
    return k.next_review == "" or k.next_review <= now;
}

impl course_view(c: Course) -> CourseView {
    concepts = course_concepts(c);
    total = 0.0;
    for k in concepts {
        total += k.mastery;
    }
    now = now_iso();
    return CourseView(
        id=c.id,
        name=c.name,
        created=c.created,
        note_count=len(course_notes(c)),
        concept_count=len(concepts),
        mastery=(total / len(concepts)) if len(concepts) > 0 else 0.0,
        due_count=len([k for k in concepts if is_due(k, now)]),
    );
}

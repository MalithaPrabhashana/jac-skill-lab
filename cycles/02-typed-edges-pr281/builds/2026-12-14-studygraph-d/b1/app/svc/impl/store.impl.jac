impl now -> float {
    return time.time();
}

impl day_of(ts: float) -> str {
    return datetime.date.fromtimestamp(ts).isoformat();
}

impl concept_key(name: str) -> str {
    cleaned = "".join([ch if ch.isalnum() else " " for ch in name.lower()]);
    words = [w for w in cleaned.split() if w not in ["the", "a", "an", "of"]];
    out: list[str] = [];
    for w in words {
        if len(w) > 3 and w.endswith("s") and not w.endswith("ss") {
            out.append(w[:-1]);
        } else {
            out.append(w);
        }
    }
    return " ".join(out);
}

impl level_of(mastery: float) -> str {
    if mastery >= 0.75 {
        return "strong";
    }
    if mastery >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl my_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found. It may have been deleted.");
}

impl course_note(course: Course, note_id: str) -> Note {
    for n in [course --> [?:Note]] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found in this course.");
}

impl course_concept(course: Course, concept_id: str) -> Concept {
    for c in [course --> [?:Concept]] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found in this course.");
}

impl notes_of(course: Course) -> list[Note] {
    return [course --> [?:Note]];
}

impl concepts_of(course: Course) -> list[Concept] {
    return [course --> [?:Concept]];
}

impl course_info(course: Course) -> CourseInfo {
    concepts = concepts_of(course);
    t = now();
    total = 0.0;
    due = 0;
    for c in concepts {
        total += c.mastery;
        if c.next_review <= t {
            due += 1;
        }
    }
    return CourseInfo(
        id=jid(course),
        name=course.name,
        description=course.description,
        created=course.created,
        note_count=len(notes_of(course)),
        concept_count=len(concepts),
        mastery=round(total / len(concepts), 3) if concepts else 0.0,
        due_count=due,
    );
}

impl note_info(note: Note) -> NoteInfo {
    return NoteInfo(
        id=jid(note),
        title=note.title,
        kind=note.kind,
        status=note.status,
        stage=note.stage,
        percent=note.percent,
        error=note.error,
        created=note.created,
        size=note.size,
        chars=len(note.text),
        concept_count=len([note <-:FromNote:<-]),
        source=note.source,
    );
}

impl concept_info(c: Concept) -> ConceptInfo {
    return ConceptInfo(
        id=jid(c),
        name=c.name,
        definition=c.definition,
        difficulty=c.difficulty,
        mastery=round(c.mastery, 3),
        level=level_of(c.mastery),
        next_review=c.next_review,
        reviews=c.reviews,
        note_count=len([c ->:FromNote:->]),
        due=c.next_review <= now(),
    );
}

impl today_activity -> Activity {
    today = day_of(now());
    found = [root --> [?:Activity, day == today]];
    if found {
        return found[0];
    }
    return root ++> Activity(day=today);
}

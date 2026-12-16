impl now -> float {
    return time.time();
}

impl concept_key(name: str) -> str {
    out = "";
    for ch in name.lower() {
        if ch.isalnum() {
            out += ch;
        } elif out != "" and not out.endswith(" ") {
            out += " ";
        }
    }
    key = out.strip();
    if len(key) > 3 and key.endswith("s") and not key.endswith("ss") {
        key = key[:-1];
    }
    return key;
}

impl profile -> Profile {
    found = [root --> [?:Profile]];
    if len(found) > 0 {
        return found[0];
    }
    made = Profile();
    root ++> made;
    return made;
}

impl record_activity {
    p = profile();
    stamps = p.activity + [now()];
    if len(stamps) > 3000 {
        stamps = stamps[-3000:];
    }
    p.activity = stamps;
}

impl my_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found in your account.");
}

impl my_note(course: Course, note_id: str) -> Note {
    for n in [course ->:HasNote:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found in this course.");
}

impl my_concept(course: Course, concept_id: str) -> Concept {
    for c in [course ->:HasConcept:->] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found in this course.");
}

impl course_concepts(course: Course) -> list[Concept] {
    return [course ->:HasConcept:->];
}

impl course_notes(course: Course) -> list[Note] {
    return sorted([course ->:HasNote:->], key=lambda (n: Note) -> float { n.created });
}

impl course_info(course: Course) -> CourseInfo {
    concepts = course_concepts(course);
    total = 0.0;
    for c in concepts {
        total += c.mastery;
    }
    avg = total / len(concepts) if len(concepts) > 0 else 0.0;
    return CourseInfo(
        id=jid(course),
        name=course.name,
        created=course.created,
        notes=len([course ->:HasNote:->]),
        concepts=len(concepts),
        mastery=avg,
    );
}

impl note_info(note: Note) -> NoteInfo {
    url = "";
    f = note.file;
    if f is not None and note.kind == "image" {
        url = f.url();
    }
    preview = note.text[:220];
    return NoteInfo(
        id=jid(note),
        title=note.title,
        kind=note.kind,
        status=note.status,
        stage=note.stage,
        error=note.error,
        created=note.created,
        chars=len(note.text),
        concepts=len([note <-:FromNote:<-]),
        file_url=url,
        preview=preview,
    );
}

impl concept_info(concept: Concept) -> ConceptInfo {
    return ConceptInfo(
        id=jid(concept),
        name=concept.name,
        definition=concept.definition,
        difficulty=concept.difficulty,
        mastery=concept.mastery,
        next_review=concept.next_review,
        reviews=concept.reviews,
        sources=[jid(n) for n in [concept ->:FromNote:->]],
    );
}

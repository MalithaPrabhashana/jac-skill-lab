impl now -> float {
    return time.time();
}

impl my_courses -> list[Course] {
    return [root --> [?:Course]];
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
    for n in [course ->:HasNote:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found in this course.");
}

impl course_concept(course: Course, concept_id: str) -> Concept {
    for c in [course ->:HasConcept:->] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found in this course.");
}

impl profile -> Profile {
    found = [root --> [?:Profile]];
    if found {
        return found[0];
    }
    return root ++> Profile();
}

impl note_view(n: Note) -> NoteView {
    shown = n.text.strip().replace("\n", " ");
    return NoteView(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=n.status,
        error=n.error,
        created=n.created,
        concepts=len([n <-:FromNote:<-]),
        chars=len(n.text),
        preview=shown[:220],
        file=n.file,
    );
}

impl course_view(c: Course) -> CourseView {
    concepts = [c ->:HasConcept:->];
    mastery = 0.0;
    if concepts {
        mastery = sum([k.mastery for k in concepts]) / len(concepts);
    }
    t = now();
    return CourseView(
        id=jid(c),
        name=c.name,
        notes=len([c ->:HasNote:->]),
        concepts=len(concepts),
        mastery=mastery,
        due=len([k for k in concepts if k.due <= t]),
    );
}

impl today -> str {
    return time.strftime("%Y-%m-%d", time.localtime(time.time()));
}

impl mark_studied {
    p = profile();
    day = today();
    if day not in p.days {
        p.days = p.days + [day];
    }
}

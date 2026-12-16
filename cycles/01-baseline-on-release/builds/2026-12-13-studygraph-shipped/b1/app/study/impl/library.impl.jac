impl my_courses -> list[Course] {
    return [root ->:Studies:->];
}

impl my_course(id: str) -> Course {
    for course in my_courses() {
        if jid(course) == id {
            return course;
        }
    }
    raise RemoteRejected(detail="That course isn't in your account. It may have been deleted.");
}

impl note_in(course: Course, id: str) -> Note {
    for note in [course ->:HasNote:->] {
        if jid(note) == id {
            return note;
        }
    }
    raise RemoteRejected(detail="That note isn't in this course any more.");
}

impl required(text: str, what: str, most: int) -> str {
    kept = " ".join(text.split());
    if kept == "" {
        raise RemoteRejected(detail=f"{what} can't be empty.");
    }
    if len(kept) > most {
        raise RemoteRejected(detail=f"{what} can have at most {most} characters.");
    }
    return kept;
}

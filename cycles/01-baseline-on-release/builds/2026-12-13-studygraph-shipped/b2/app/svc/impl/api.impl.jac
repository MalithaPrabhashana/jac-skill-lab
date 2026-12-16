impl course_view(c: Course, offset: int = 0) -> CourseView {
    return CourseView(
        id=jid(c),
        name=c.name,
        created=c.created,
        notes=len(notes_of(c)),
        concepts=len(concepts_of(c)),
        due=len(due_in(c, offset)),
        mastery=mastery_of(concepts_of(c)),
    );
}

impl note_view(n: Note) -> NoteView {
    (status, error) = (n.status, n.error);
    if status == NoteStatus.WORKING and not is_running(n) {
        status = NoteStatus.FAILED;
        error = "Reading this note was interrupted. Try again to pick it up.";
    }
    return NoteView(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=status,
        stage=n.stage,
        progress=n.progress,
        error=error,
        created=n.created,
        chars=len(n.text),
        concepts=len(concepts_in(n)),
        file=n.source,
    );
}

impl list_courses(offset: int) -> list[CourseView] {
    return [course_view(c, offset) for c in courses()];
}

impl create_course(name: str) -> CourseView {
    return course_view(add_course(clean_name(name, "course")));
}

impl rename_course(course: str, name: str) -> CourseView {
    c = course_of(course);
    c.name = clean_name(name, "course");
    return course_view(c);
}

impl delete_course(course: str) {
    c = course_of(course);
    stop_course(c);
    for k in concepts_of(c) {
        remove(k);
    }
    for q in quizzes_of(c) {
        remove(q);
    }
    for t in turns_of(c) {
        remove(t);
    }
    for n in notes_of(c) {
        remove(n);
    }
    remove(c);
}

impl list_notes(course: str) -> list[NoteView] {
    found = [note_view(n) for n in notes_of(course_of(course))];
    found.reverse();
    return found;
}

impl read_note(course: str, note: str) -> NoteDetail {
    n = note_of(course_of(course), note);
    return NoteDetail(note=note_view(n), text=n.text);
}

impl add_file_note(course: str, title: str, file: File) -> NoteView {
    c = course_of(course);
    kind = "text";
    if file.ctype == "application/pdf" {
        kind = "pdf";
    } elif file.ctype.startswith("image/") {
        kind = "image";
    }
    if file.size == 0 {
        raise RemoteRejected(detail="That file is empty.");
    }
    n = c ++> Note(
        title=clean_name(title, "note", 160), kind=kind, created=time.time(), source=file
    );
    start_reading(c, n);
    return note_view(n);
}

impl add_text_note(course: str, title: str, text: str) -> NoteView {
    c = course_of(course);
    if text.strip() == "" {
        raise RemoteRejected(detail="Write or paste some notes first.");
    }
    if len(text) > 400000 {
        raise RemoteRejected(detail="That is too much text for one note. Split it into several.");
    }
    n = c ++> Note(
        title=clean_name(title, "note", 160), kind="text", created=time.time(), text=text.strip()
    );
    start_reading(c, n);
    return note_view(n);
}

impl retry_note(course: str, note: str) -> NoteView {
    c = course_of(course);
    n = note_of(c, note);
    start_reading(c, n);
    return note_view(n);
}

impl delete_note(course: str, note: str) {
    c = course_of(course);
    n = note_of(c, note);
    if is_running(n) {
        raise RemoteRejected(detail="This note is still being read. Delete it once that is done.");
    }
    drop_note(c, n);
}

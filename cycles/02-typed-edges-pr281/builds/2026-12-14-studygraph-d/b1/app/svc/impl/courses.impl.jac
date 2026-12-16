impl clean_name(name: str, what: str, most: int) -> str {
    cleaned = " ".join(name.split());
    if cleaned == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(cleaned) > most {
        raise RemoteRejected(detail=f"That {what} name is too long (at most {most} characters).");
    }
    return cleaned;
}

impl list_courses -> list[CourseInfo] {
    courses = sorted([root --> [?:Course]], key=lambda (c: Course) -> float { c.created });
    return [course_info(c) for c in courses];
}

impl get_course(course_id: str) -> CourseInfo {
    return course_info(my_course(course_id));
}

impl create_course(name: str, description: str = "") -> CourseInfo {
    cleaned = clean_name(name, "course", 80);
    for c in [root --> [?:Course]] {
        if c.name.lower() == cleaned.lower() {
            raise RemoteRejected(detail=f"You already have a course called \"{c.name}\".");
        }
    }
    course = root ++> Course(name=cleaned, description=description.strip()[:300], created=now());
    return course_info(course);
}

impl update_course(course_id: str, name: str, description: str = "") -> CourseInfo {
    course = my_course(course_id);
    course.name = clean_name(name, "course", 80);
    course.description = description.strip()[:300];
    return course_info(course);
}

impl drop_concept(c: Concept) {
    remove(c);
}

impl delete_course(course_id: str) -> bool {
    course = my_course(course_id);
    for quiz in [course --> [?:Quiz]] {
        for q in [quiz --> [?:Question]] {
            remove(q);
        }
        remove(quiz);
    }
    for chat in [course --> [?:Chat]] {
        remove(chat);
    }
    for e in [course --> [?:ChatEntry]] {
        remove(e);
    }
    for s in [course --> [?:Summary]] {
        remove(s);
    }
    for c in concepts_of(course) {
        remove(c);
    }
    for n in notes_of(course) {
        remove(n);
    }
    remove(course);
    return True;
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    course = my_course(course_id);
    notes = notes_of(course);
    for n in notes {
        settle_interrupted(n);
    }
    ordered = sorted(notes, key=lambda (n: Note) -> float { -n.created });
    return [note_info(n) for n in ordered];
}

impl get_note(course_id: str, note_id: str) -> NoteDetail {
    course = my_course(course_id);
    note = course_note(course, note_id);
    names = sorted([c.name for c in [note <-:FromNote:<-]]);
    return NoteDetail(note=note_info(note), text=note.text, concepts=names);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    course = my_course(course_id);
    body = text.strip();
    if len(body) < 20 {
        raise RemoteRejected(
            detail="Those notes are too short to study from: paste at least a few sentences."
        );
    }
    if len(body) > 300000 {
        raise RemoteRejected(
            detail="Those notes are too long: split them into parts of under 300,000 characters."
        );
    }
    heading = " ".join(title.split())[:120];
    if heading == "" {
        heading = " ".join(body.split("\n")[0].split())[:60] or "Untitled notes";
    }
    note = course ++> Note(title=heading, kind="text", text=body, created=now(), size=len(body));
    start_processing(course, note);
    return note_info(note);
}

impl upload_note(course_id: str, title: str, upload: File) -> NoteInfo {
    course = my_course(course_id);
    kind = "text";
    if upload.ctype == "application/pdf" {
        kind = "pdf";
    } elif upload.ctype.startswith("image/") {
        kind = "image";
    }
    heading = " ".join(title.split())[:120];
    if heading == "" {
        heading = "Untitled " + ("photo notes" if kind == "image" else "notes");
    }
    note = course ++> Note(
        title=heading, kind=kind, created=now(), size=upload.size, source=upload
    );
    start_processing(course, note);
    return note_info(note);
}

impl retry_note(course_id: str, note_id: str) -> NoteInfo {
    course = my_course(course_id);
    note = course_note(course, note_id);
    if not is_running(note) {
        start_processing(course, note);
    }
    return note_info(note);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    course = my_course(course_id);
    note = course_note(course, note_id);
    if is_running(note) {
        raise RemoteRejected(
            detail="This note is still being processed: wait for it to finish, then delete it."
        );
    }
    for c in [note <-:FromNote:<-] {
        if len([c ->:FromNote:->]) <= 1 {
            drop_concept(c);
        }
    }
    remove(note);
    return True;
}

impl watch_note(course_id: str, note_id: str) -> Iterator[Progress] {
    course = my_course(course_id);
    note = course_note(course, note_id);
    last = "";
    waited = 0.0;
    while waited < 900.0 {
        settle_interrupted(note);
        seen = f"{note.status}|{note.stage}|{note.percent}";
        if seen != last {
            last = seen;
            yield Progress(
                stage=note.stage, percent=note.percent, status=note.status, message=note.error
            );
        }
        if note.status != "processing" {
            return;
        }
        time.sleep(0.4);
        waited += 0.4;
    }
}

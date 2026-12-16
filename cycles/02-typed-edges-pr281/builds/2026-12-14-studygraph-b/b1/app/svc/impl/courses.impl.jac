impl list_courses -> list[CourseView] {
    shown = sorted(my_courses(), key=lambda (c: Course) -> float { c.created });
    return [course_view(c) for c in shown];
}

impl create_course(name: str) -> CourseView {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        raise RemoteRejected(detail="Keep the course name under 80 characters.");
    }
    made = root ++> Course(name=clean, created=now());
    return course_view(made);
}

impl rename_course(course_id: str, name: str) -> CourseView {
    c = my_course(course_id);
    clean = name.strip();
    if clean == "" or len(clean) > 80 {
        raise RemoteRejected(detail="A course name is 1 to 80 characters.");
    }
    c.name = clean;
    return course_view(c);
}

impl delete_course(course_id: str) -> bool {
    c = my_course(course_id);
    for k in [c ->:HasConcept:->] {
        del k;
    }
    for n in [c ->:HasNote:->] {
        del n;
    }
    del c;
    return True;
}

impl get_course(course_id: str) -> CourseView {
    return course_view(my_course(course_id));
}

impl list_notes(course_id: str) -> list[NoteView] {
    c = my_course(course_id);
    shown = sorted([c ->:HasNote:->], key=lambda (n: Note) -> float { -n.created });
    return [note_view(n) for n in shown];
}

impl get_note(course_id: str, note_id: str) -> NoteDetail {
    c = my_course(course_id);
    n = course_note(c, note_id);
    return NoteDetail(
        note=note_view(n), text=n.text, concept_names=sorted([k.name for k in [n <-:FromNote:<-]])
    );
}

impl add_note(course_id: str, title: str, text: str, file: File | None = None) -> NoteView {
    c = my_course(course_id);
    kind = "text";
    if file is not None {
        kind = "pdf" if file.ctype == "application/pdf" else "image";
    } elif text.strip() == "" {
        raise RemoteRejected(detail="That note is empty: add some text or pick a file.");
    }
    if len(text) > MAX_NOTE_CHARS {
        raise RemoteRejected(
            detail="That note is too long. Split it into smaller notes (under 200,000 characters "
                "each).",
        );
    }
    clean = title.strip()[:120];
    if clean == "" {
        clean = "Untitled note";
    }
    made = c +>:HasNote:+> Note(
        title=clean,
        kind=kind,
        text=text if file is None else "",
        file=file,
        status="processing",
        stage="queued",
        created=now(),
    );
    return note_view(made);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = my_course(course_id);
    n = course_note(c, note_id);
    for k in [n <-:FromNote:<-] {
        if len([k ->:FromNote:->]) <= 1 {
            del k;
        }
    }
    del n;
    return True;
}

impl read_note(n: Note) -> str {
    if n.file is None {
        return n.text;
    }
    got = transcribe(n.file, n.title);
    if n.title == "" or n.title.startswith("Untitled") {
        n.title = got.title.strip()[:120] or n.title;
    }
    return got.text.strip()[:MAX_NOTE_CHARS];
}

impl process_note(course_id: str, note_id: str) -> Iterator[Step] {
    c = my_course(course_id);
    n = course_note(c, note_id);
    n.status = "processing";
    n.error = "";
    try {
        if n.file is not None or n.text.strip() == "" {
            n.stage = "reading";
            yield Step(stage="reading", label="Reading your notes", percent=10);
            n.text = read_note(n);
            if n.text.strip() == "" {
                raise ValueError(
                    "No readable text was found in this file. Try a clearer photo or a different "
                    "file.",
                );
            }
            commit();
        }
        yield Step(stage="extracting", label="Finding key concepts", percent=40);
        n.stage = "extracting";
        found = ingest_concepts(c, n);
        commit();
        yield Step(
            stage="linking", label=f"Found {len(found)} concepts · linking them", percent=70
        );
        n.stage = "linking";
        link_concepts(c, n, found);
        commit();
        yield Step(stage="linking", label="Concepts linked", percent=95);
        n.status = "ready";
        n.stage = "done";
        n.error = "";
        yield Step(stage="done", label="Done", percent=100, done=True);
    } except ByError as e {
        n.status = "failed";
        n.error = "The AI could not process this note: " + str(e)[:300];
        yield Step(stage="error", label="Failed", percent=100, done=True, error=n.error);
    } except ValueError as e {
        n.status = "failed";
        n.error = str(e);
        yield Step(stage="error", label="Failed", percent=100, done=True, error=n.error);
    }
}

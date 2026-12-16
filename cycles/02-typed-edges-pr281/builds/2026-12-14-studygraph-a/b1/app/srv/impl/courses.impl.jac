impl list_courses -> list[CourseView] {
    courses = sorted(my_courses(), key=lambda (c: Course) -> str { c.created });
    return [course_view(c) for c in courses];
}

impl create_course(name: str) -> CourseView {
    clean = " ".join(name.split());
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        raise RemoteRejected(detail="Keep the course name under 80 characters.");
    }
    c = Course(id=new_id(), name=clean, created=now_iso());
    root ++> c;
    return course_view(c);
}

impl rename_course(course_id: str, name: str) -> CourseView {
    c = my_course(course_id);
    clean = " ".join(name.split());
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = clean[:80];
    return course_view(c);
}

impl delete_course(course_id: str) -> bool {
    c = my_course(course_id);
    for n in course_notes(c) {
        del n;
    }
    for k in course_concepts(c) {
        del k;
    }
    del c;
    return True;
}

impl get_course(course_id: str) -> CourseView {
    return course_view(my_course(course_id));
}

impl list_notes(course_id: str) -> list[NoteView] {
    c = my_course(course_id);
    notes = sorted(course_notes(c), key=lambda (n: Note) -> str { n.created }, reverse=True);
    return [note_view(n) for n in notes];
}

impl kind_of(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl clean_title(title: str, fallback: str) -> str {
    t = " ".join(title.split());
    return t[:120] if t != "" else fallback;
}

impl upload_note(course_id: str, title: str, doc: File) -> NoteView {
    c = my_course(course_id);
    if doc.ctype not in NOTE_KINDS {
        raise RemoteRejected(
            detail="Upload a PDF, a text file or a photo (PNG, JPEG, WebP or GIF)."
        );
    }
    n = Note(
        id=new_id(),
        title=clean_title(title, "Untitled notes"),
        kind=kind_of(doc.ctype),
        created=now_iso(),
        doc=doc,
    );
    c ++> n;
    log_activity(c, "upload", n.title);
    return note_view(n);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteView {
    c = my_course(course_id);
    if text.strip() == "" {
        raise RemoteRejected(detail="The notes are empty.");
    }
    if len(text) > 400000 {
        raise RemoteRejected(detail="That is too much text for one note: split it into parts.");
    }
    n = Note(
        id=new_id(),
        title=clean_title(title, "Pasted notes"),
        kind="text",
        created=now_iso(),
        text=text.strip(),
    );
    c ++> n;
    log_activity(c, "upload", n.title);
    return note_view(n);
}

impl get_note(course_id: str, note_id: str) -> NoteText {
    n = find_note(my_course(course_id), note_id);
    return NoteText(id=n.id, title=n.title, kind=n.kind, text=n.text, doc=n.doc);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = my_course(course_id);
    n = find_note(c, note_id);
    for k in [n ->:Mentions:->] {
        if len([k <-:Mentions:<-]) <= 1 {
            del k;
        }
    }
    del n;
    return True;
}

impl read_text(n: Note) -> str {
    if n.doc is None {
        return n.text;
    }
    d: File = n.doc;
    if n.kind == "text" {
        return d.read().decode("utf-8", errors="replace").strip();
    }
    return transcribe(d, n.title).strip();
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = my_course(course_id);
    n = find_note(c, note_id);
    finished = False;
    try {
        n.status = "processing";
        n.error = "";
        commit();
        yield Progress(stage="reading", percent=5, message=reading_message(n));
        if n.text == "" {
            n.text = read_text(n);
        }
        if n.text == "" {
            raise ValueError("No readable text was found in these notes.");
        }
        commit();
        parts = split_text(n.text);
        before = len(course_concepts(c));
        touched: list[str] = [];
        for (i, part) in enumerate(parts) {
            share = 25 + int(45 * i / len(parts));
            label = f" (part {i + 1} of {len(parts)})" if len(parts) > 1 else "";
            yield Progress(
                stage="extracting",
                percent=share,
                message=f"Read {len(n.text)} characters. Extracting key concepts{label}...",
            );
            known = [k.name for k in course_concepts(c)];
            drafts = extract_concepts(n.title, part, known[:300]);
            for name in ingest(c, n, drafts) {
                if name not in touched {
                    touched.append(name);
                }
            }
            commit();
        }
        if len(touched) == 0 {
            raise ValueError("No concepts were found in these notes.");
        }
        yield Progress(
            stage="linking",
            percent=75,
            message=f"Found {len(touched)} concepts ({len(course_concepts(c)) - before} new). "
                f"Finding how they relate...",
        );
        links = link_concepts(c, touched);
        n.status = "ready";
        log_activity(c, "processed", n.title);
        finished = True;
        yield Progress(
            stage="done",
            percent=100,
            message=f"Done: {len(touched)} concepts and {links} new links.",
            done=True,
        );
    } except ByError as e {
        n.status = "failed";
        n.error = "The AI could not read these notes just now. Retry in a moment.";
        finished = True;
        yield Progress(stage="failed", percent=100, message=n.error, failed=True);
    } except ValueError as e {
        n.status = "failed";
        n.error = str(e);
        finished = True;
        yield Progress(stage="failed", percent=100, message=n.error, failed=True);
    } finally {
        if not finished {
            n.status = "failed";
            n.error = "Processing stopped before it finished. Retry to continue.";
        }
    }
}

impl reading_message(n: Note) -> str {
    if n.kind == "pdf" {
        return "Reading the PDF...";
    }
    if n.kind == "image" {
        return "Reading the photo of your notes...";
    }
    return "Reading the text...";
}

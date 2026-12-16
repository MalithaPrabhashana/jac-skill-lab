impl note_view(n: Note) -> NoteView {
    src = n.source;
    url = src.url() if src is not None else "";
    plain = re.sub(
        r"(?<![A-Za-z0-9])[_*]+|[_*]+(?![A-Za-z0-9])", "", n.text[:400].replace("#", "")
    );
    plain = plain.replace("\n- ", "\n");
    preview = " ".join(plain.split())[:220];
    return NoteView(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=n.status,
        error=n.error,
        created=n.created,
        chars=len(n.text),
        concepts=len([n ->:Teaches:->]),
        preview=preview,
        file_url=url,
    );
}

impl course_view(c: Course) -> CourseView {
    return CourseView(
        id=jid(c),
        name=c.name,
        notes=len(notes_of(c)),
        concepts=len(concepts_of(c)),
        mastery=course_mastery(c),
        created=c.created,
    );
}

impl clean_name(name: str, what: str) -> str {
    cleaned = " ".join(name.split());
    if cleaned == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(cleaned) > 80 {
        raise RemoteRejected(detail=f"Keep the {what} name under 80 characters.");
    }
    return cleaned;
}

impl friendly_error(e: Exception) -> str {
    text = str(e);
    if "429" in text or "rate" in text.lower() {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "timed out" in text.lower() or "timeout" in text.lower() {
        return "The AI took too long to answer. Try again.";
    }
    if "key" in text.lower() and "set" in text.lower() {
        return "The AI service is not configured on this server.";
    }
    return "The AI could not finish this step. Try again in a moment.";
}

impl list_courses -> list[CourseView] {
    return [course_view(c) for c in my_courses()];
}

impl create_course(name: str) -> CourseView {
    c = root ++> Course(name=clean_name(name, "course"), created=now());
    return course_view(c);
}

impl rename_course(course_id: str, name: str) -> CourseView {
    c = my_course(course_id);
    c.name = clean_name(name, "course");
    return course_view(c);
}

impl delete_course(course_id: str) -> bool {
    c = my_course(course_id);
    for n in notes_of(c) {
        remove(n);
    }
    for k in concepts_of(c) {
        remove(k);
    }
    forget_quizzes(c);
    forget_chat(c);
    forget_digest(c);
    remove(c);
    return True;
}

impl list_notes(course_id: str) -> list[NoteView] {
    c = my_course(course_id);
    return [note_view(n) for n in notes_of(c)];
}

impl read_note(course_id: str, note_id: str) -> NoteBody {
    n = course_note(my_course(course_id), note_id);
    src = n.source;
    return NoteBody(
        id=jid(n),
        title=n.title,
        text=n.text,
        file_url=src.url() if src is not None else "",
        kind=n.kind,
    );
}

impl add_note(course_id: str, title: str, upload: File) -> NoteView {
    c = my_course(course_id);
    kind = "pdf" if upload.ctype == "application/pdf" else "image";
    n = c +>:Holds:+> Note(
        title=clean_name(title, "note"), kind=kind, created=now(), source=upload, status="new"
    );
    return note_view(n);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteView {
    c = my_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="That note is empty. Paste or upload some text first.");
    }
    if len(body) > 400000 {
        raise RemoteRejected(detail="That note is too long. Split it into smaller notes.");
    }
    n = c +>:Holds:+> Note(
        title=clean_name(title, "note"), kind="text", created=now(), text=body, status="new"
    );
    return note_view(n);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    n = course_note(my_course(course_id), note_id);
    for k in [n ->:Teaches:->] {
        if len([k <-:Teaches:<-]) <= 1 {
            remove(k);
        }
    }
    remove(n);
    return True;
}

impl read_into_text(n: Note) {
    if n.text != "" {
        return;
    }
    src = n.source;
    if src is None {
        raise ValueError("This note has no file to read.");
    }
    reading = read_document(src, n.title);
    n.text = reading.text.strip();
    if n.text == "" {
        raise ValueError("No readable text was found in this file.");
    }
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = my_course(course_id);
    n = course_note(c, note_id);
    key = jid(n);
    if key in running {
        yield Progress(
            stage="busy",
            percent=0,
            message="These notes are already being processed.",
            failed=True,
            note=note_view(n),
        );
        return;
    }
    running.add(key);
    n.status = "processing";
    n.error = "";
    commit();
    try {
        message = "Reading your notes…" if n.text == "" else "Preparing your notes…";
        yield Progress(stage="reading", percent=10, message=message);
        read_into_text(n);
        commit();
        yield Progress(
            stage="concepts",
            percent=45,
            message=f"Read {len(n.text):,} characters. Finding the key concepts…",
        );
        found = extract_from(c, n);
        yield Progress(
            stage="linking",
            percent=85,
            message=f"Found {len(found.concepts)} concepts. Linking them into your graph…",
        );
        merged = merge_extraction(c, n, found);
        n.status = "ready";
        mark_active();
        commit();
        yield Progress(
            stage="done",
            percent=100,
            message=f"Done: {merged.added} new concepts, {merged.merged} merged with existing "
                f"ones, {merged.links} links.",
            done=True,
            note=note_view(n),
        );
    } except ByError as e {
        print("process_note: AI failed:", e);
        n.status = "failed";
        n.error = friendly_error(e);
        commit();
        yield Progress(
            stage="failed", percent=100, message=n.error, failed=True, note=note_view(n)
        );
    } except ValueError as e {
        n.status = "failed";
        n.error = str(e);
        commit();
        yield Progress(
            stage="failed", percent=100, message=n.error, failed=True, note=note_view(n)
        );
    } finally {
        running.discard(key);
        if n.status == "processing" {
            n.status = "failed";
            n.error = "Processing was interrupted. Try again.";
        }
    }
}

impl get_course(course_id: str) -> CourseView {
    return course_view(my_course(course_id));
}

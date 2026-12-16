impl now_iso -> str {
    return datetime.now().isoformat(timespec="seconds");
}

impl today -> str {
    return date.today().isoformat();
}

impl owned_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found in your account.");
}

impl owned_note(course: Course, note_id: str) -> Note {
    for n in [course --> [?:Note]] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found in this course.");
}

impl course_info(course: Course) -> CourseInfo {
    concepts = course_concepts(course);
    avg = 0.0;
    if len(concepts) > 0 {
        avg = sum([c.mastery for c in concepts]) / len(concepts);
    }
    return CourseInfo(
        id=jid(course),
        name=course.name,
        created=course.created,
        note_count=len([course --> [?:Note]]),
        concept_count=len(concepts),
        mastery=avg,
    );
}

impl note_info(course: Course, note: Note) -> NoteInfo {
    url = "";
    if note.doc is not None {
        url = note.doc.url();
    }
    return NoteInfo(
        id=jid(note),
        title=note.title,
        kind=note.kind,
        ctype=note.ctype,
        status=note.status,
        error=note.error,
        created=note.created,
        chars=len(note.text),
        concept_count=len([c for c in course_concepts(course) if jid(note) in c.source_notes]),
        file_url=url,
    );
}

impl friendly_error(e: Exception) -> str {
    msg = str(e);
    low = msg.lower();
    if "timed out" in low or "timeout" in low {
        return "The AI took too long to answer. Please try again.";
    }
    if "429" in low or "rate" in low {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "key" in low and ("isn't set" in low or "401" in low or "invalid" in low) {
        return "The AI service is not configured correctly (API key problem).";
    }
    if len(msg) > 300 {
        msg = msg[:300] + "...";
    }
    return "The AI request failed: " + msg;
}

impl read_note_text(note: Note) -> str {
    doc = note.doc;
    if doc is None {
        return note.text;
    }
    if note.ctype.startswith("text/") {
        return doc.read().decode("utf-8", errors="replace");
    }
    return transcribe(doc, note.title).strip();
}

impl list_courses -> list[CourseInfo] {
    courses = [root --> [?:Course]];
    return [course_info(c) for c in courses];
}

impl get_course(course_id: str) -> CourseInfo {
    return course_info(owned_course(course_id));
}

impl create_course(name: str) -> CourseInfo {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        clean = clean[:80];
    }
    c = Course(name=clean, created=now_iso());
    root ++> c;
    return course_info(c);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    c = owned_course(course_id);
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = clean[:80];
    return course_info(c);
}

impl delete_course(course_id: str) -> bool {
    c = owned_course(course_id);
    remove(c);
    return True;
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = owned_course(course_id);
    notes = [c --> [?:Note]];
    infos = [note_info(c, n) for n in notes];
    return sorted(infos, key=lambda (i: NoteInfo) -> str { i.created }, reverse=True);
}

impl get_note(course_id: str, note_id: str) -> NoteDetail {
    c = owned_course(course_id);
    n = owned_note(c, note_id);
    nid = jid(n);
    names = sorted([k.name for k in course_concepts(c) if nid in k.source_notes]);
    return NoteDetail(info=note_info(c, n), text=n.text, concepts=names);
}

impl upload_note(course_id: str, title: str, doc: File) -> NoteInfo {
    c = owned_course(course_id);
    kind = "text";
    if doc.ctype == "application/pdf" {
        kind = "pdf";
    } elif doc.ctype.startswith("image/") {
        kind = "image";
    }
    clean = title.strip() or "Untitled notes";
    n = Note(title=clean[:120], kind=kind, created=now_iso(), doc=doc, ctype=doc.ctype);
    c ++> n;
    return note_info(c, n);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    c = owned_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="The note is empty.");
    }
    clean = title.strip() or "Pasted notes";
    n = Note(title=clean[:120], kind="text", created=now_iso(), text=body);
    c ++> n;
    return note_info(c, n);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = owned_course(course_id);
    n = owned_note(c, note_id);
    drop_note_from_concepts(c, note_id);
    remove(n);
    return True;
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = owned_course(course_id);
    n = owned_note(c, note_id);
    n.status = "processing";
    n.error = "";
    commit();
    try {
        yield Progress(stage="reading", message="Reading your notes...", percent=10);
        if n.text == "" {
            n.text = read_note_text(n);
        }
        if n.text.strip() == "" {
            raise ValueError("No readable text was found in this file.");
        }
        commit();
        yield Progress(
            stage="read",
            message=f"Read {len(n.text)} characters. Pulling out the key concepts...",
            percent=35,
        );
        found = merge_concepts(c, n);
        commit();
        yield Progress(
            stage="concepts",
            message=f"Found {len(found)} concepts. Working out how they connect...",
            percent=70,
        );
        link_concepts(c, found);
        n.status = "ready";
        commit();
        yield Progress(
            stage="done",
            message=f"Done: {len(found)} concepts added to your map.",
            percent=100,
            done=True,
        );
    } except ByError as e {
        n.status = "error";
        n.error = friendly_error(e);
        commit();
        yield Progress(stage="error", message=n.error, percent=100, done=True, error=n.error);
    } except ValueError as e {
        n.status = "error";
        n.error = str(e);
        commit();
        yield Progress(stage="error", message=n.error, percent=100, done=True, error=n.error);
    }
}

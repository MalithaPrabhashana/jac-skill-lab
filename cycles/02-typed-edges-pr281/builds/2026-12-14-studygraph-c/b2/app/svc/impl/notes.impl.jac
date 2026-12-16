impl note_kind(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl clean_title(title: str) -> str {
    cleaned = " ".join(title.split());
    if cleaned == "" {
        return "Untitled notes";
    }
    return cleaned[:120];
}

impl add_note(course_id: str, title: str, upload: File) -> NoteInfo {
    course = my_course(course_id);
    made = Note(title=clean_title(title), kind=note_kind(upload.ctype), created=now(), file=upload);
    course +>:HasNote:+> made;
    record_activity();
    return note_info(made);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    course = my_course(course_id);
    if text.strip() == "" {
        raise RemoteRejected(detail="The note is empty: paste or type some text first.");
    }
    if len(text) > 400000 {
        raise RemoteRejected(detail="That text is too long: split it into several notes.");
    }
    made = Note(title=clean_title(title), kind="text", created=now(), text=text);
    course +>:HasNote:+> made;
    record_activity();
    return note_info(made);
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    course = my_course(course_id);
    return [note_info(n) for n in course_notes(course)];
}

impl note_text(course_id: str, note_id: str) -> NoteText {
    course = my_course(course_id);
    note = my_note(course, note_id);
    names = sorted([c.name for c in [note <-:FromNote:<-]]);
    return NoteText(
        id=jid(note),
        title=note.title,
        text=note.text,
        concepts=names,
        file_url=note_info(note).file_url if note.kind == "image" else "",
    );
}

impl delete_note(course_id: str, note_id: str) -> bool {
    course = my_course(course_id);
    note = my_note(course, note_id);
    for c in [note <-:FromNote:<-] {
        if len([c ->:FromNote:->]) <= 1 {
            remove(c);
        }
    }
    remove(note);
    return True;
}

impl read_note(note: Note) -> str {
    f = note.file;
    if f is None {
        return note.text;
    }
    if note.kind == "text" {
        return f.read().decode("utf-8", errors="replace");
    }
    got = transcribe(f, note.title);
    if not got.legible {
        return "";
    }
    return got.text;
}

impl split_text(text: str, size: int) -> list[str] {
    chunks: list[str] = [];
    current = "";
    for para in text.split("\n\n") {
        if len(current) + len(para) > size and current != "" {
            chunks.append(current);
            current = "";
        }
        while len(para) > size {
            chunks.append(para[:size]);
            para = para[size:];
        }
        current = current + para + "\n\n";
    }
    if current.strip() != "" {
        chunks.append(current);
    }
    return chunks;
}

impl process_note(course_id: str, note_id: str) -> Iterator[ProcessStep] {
    course = my_course(course_id);
    note = my_note(course, note_id);
    note.status = "processing";
    note.error = "";
    stage_name = "reading";
    try {
        note.stage = "reading";
        commit();
        reading = "Reading your notes"
            if note.kind == "text"
            else "Reading your notes with AI (this can take a minute)";
        yield ProcessStep(stage="reading", message=reading, percent=8);
        if note.text.strip() == "" {
            note.text = read_note(note);
        }
        if note.text.strip() == "" {
            note.status = "failed";
            note.stage = "";
            note.error = "No readable text was found in this file.";
            yield ProcessStep(stage="failed", message=note.error, percent=100, failed=True);
            return;
        }
        commit();
        stage_name = "extracting";
        note.stage = "extracting";
        chunks = split_text(note.text, 24000)[:8];
        drafts: list[ConceptDraft] = [];
        for (i, chunk) in enumerate(chunks) {
            part = f" (part {i + 1} of {len(chunks)})" if len(chunks) > 1 else "";
            yield ProcessStep(
                stage="extracting",
                message=f"Extracting key concepts{part}",
                percent=25 + (35 * i) // len(chunks),
            );
            known = [c.name for c in course_concepts(course)][:300] + [d.name for d in drafts];
            got = extract_concepts(note.title, chunk, known);
            drafts = drafts + got.concepts;
        }
        stage_name = "merging";
        yield ProcessStep(
            stage="merging", message=f"Merging {len(drafts)} concepts with the course", percent=62
        );
        fresh = merge_drafts(course, note, drafts);
        commit();
        stage_name = "linking";
        note.stage = "linking";
        yield ProcessStep(
            stage="linking", message=f"Linking {len(fresh)} new concepts into your map", percent=75
        );
        made = link_new_concepts(course, fresh);
        note.status = "ready";
        note.stage = "";
        commit();
        merged = len([note <-:FromNote:<-]) - len(fresh);
        summary = f"Done: {len(fresh)} new concepts, {merged} merged with existing ones, {made} "
            f"links";
        yield ProcessStep(stage="done", message=summary, percent=100, done=True);
    } except ByError as e {
        note.status = "failed";
        note.stage = "";
        what = {
            "reading": "read these notes",
            "extracting": "extract concepts",
            "merging": "merge concepts",
            "linking": "link the concepts",
        }.get(stage_name, "process these notes");
        note.error = f"Couldn't {what}: {ai_problem(e)}. Please try again.";
        yield ProcessStep(stage="failed", message=note.error, percent=100, failed=True);
    }
}

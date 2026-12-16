impl note_view(n: Note) -> NoteView {
    status = n.status;
    error = n.error;
    if status == "processing" and now() - n.touched > STALE_SECONDS {
        status = "failed";
        error = "Processing was interrupted before it finished. Retry to read this note again.";
    }
    url = "";
    if n.file is not None {
        url = n.file.url();
    }
    return NoteView(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=status,
        error=error,
        stage=n.stage,
        percent=n.percent,
        created=n.created,
        chars=len(n.text),
        concept_count=len([n <-:FromNote:<-]),
        preview=n.text[:600],
        file_url=url,
    );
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

impl list_notes(course_id: str) -> list[NoteView] {
    c = my_course(course_id);
    found = sorted([c ->:HasNote:->], key=lambda (n: Note) -> float { -n.created });
    return [note_view(n) for n in found];
}

impl add_note(course_id: str, title: str, upload: File) -> NoteView {
    c = my_course(course_id);
    name = title.strip() or "Untitled note";
    n = Note(
        title=name[:120],
        kind=kind_of(upload.ctype),
        file=upload,
        status="pending",
        created=now(),
        touched=now(),
    );
    c +>:HasNote:+> n;
    return note_view(n);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteView {
    c = my_course(course_id);
    body = text.strip();
    if len(body) < 20 {
        raise RemoteRejected(detail="Paste at least a few sentences of notes.");
    }
    if len(body) > 400000 {
        raise RemoteRejected(
            detail="That is too much text for one note. Split it into several notes."
        );
    }
    name = title.strip() or "Pasted notes";
    n = Note(
        title=name[:120], kind="text", text=body, status="pending", created=now(), touched=now()
    );
    c +>:HasNote:+> n;
    return note_view(n);
}

impl note_text(course_id: str, note_id: str) -> str {
    return note_of(my_course(course_id), note_id).text;
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = my_course(course_id);
    n = note_of(c, note_id);
    for k in [n <-:FromNote:<-] {
        if len([k ->:FromNote:->]) <= 1 {
            remove(k);
        }
    }
    remove(n);
    return True;
}

impl mark(n: Note, stage: str, percent: int) -> ProgressStep {
    n.stage = stage;
    n.percent = percent;
    n.touched = now();
    commit();
    return ProgressStep(stage=stage, message=stage, percent=percent);
}

impl read_into_text(n: Note) -> str {
    if n.kind == "text" and n.file is None {
        return n.text;
    }
    f = n.file;
    if f is None {
        raise ValueError("This note has no file attached.");
    }
    if n.kind == "image" {
        t = transcribe_notes(f, n.title);
        if not t.readable or t.text.strip() == "" {
            raise ValueError(
                "No legible notes were found in this image. Try a sharper, well-lit photo."
            );
        }
        return t.text;
    }
    data = f.read();
    if n.kind == "pdf" {
        found = pdf_text(data);
        if len(found.strip()) >= 40 {
            return found;
        }
        t = transcribe_notes(f, n.title);
        if not t.readable or t.text.strip() == "" {
            raise ValueError("No readable text was found in this PDF.");
        }
        return t.text;
    }
    return text_of_bytes(data);
}

impl friendly(e: Exception) -> str {
    if isinstance(e, ByError) {
        return "The AI service could not finish reading this note ("
            + ai_reason(e)
            + "). Check your connection and retry.";
    }
    return "Something went wrong while reading this note: " + str(e);
}

impl process_note(course_id: str, note_id: str) -> Iterator[ProgressStep] {
    c = my_course(course_id);
    n = note_of(c, note_id);
    if n.status == "processing" and now() - n.touched < STALE_SECONDS {
        yield ProgressStep(
            stage="busy", message="This note is already being processed.", percent=n.percent
        );
        return;
    }
    n.status = "processing";
    n.error = "";
    yield mark(
        n, "Reading the handwriting with AI" if n.kind == "image" else "Reading the file", 10
    );
    try {
        text = read_into_text(n).strip();
        if len(text) < 20 {
            raise ValueError("No readable text was found in this file.");
        }
        n.text = text;
        parts = chunks_of(text);
        touched: list[Concept] = [];
        i = 0;
        for part in parts {
            i += 1;
            label = "Extracting concepts"
                if len(parts) == 1
                else f"Extracting concepts (part {i} of {len(parts)})";
            yield mark(n, label, 25 + int(45 * (i - 1) / len(parts)));
            got = extract_concepts(n.title, part, known_names(c));
            touched = touched + ingest_concepts(c, n, got.concepts);
            commit();
        }
        yield mark(n, f"Found {len(touched)} concepts. Finding how they relate", 75);
        made = relate_note(c, n, touched);
        yield mark(n, f"Linked {made} pairs of concepts. Saving", 92);
        n.status = "ready";
        n.stage = "Done";
        n.percent = 100;
        commit();
        yield ProgressStep(
            stage="Done",
            message=f"Done: {len(touched)} concepts from this note.",
            percent=100,
            done=True,
            note=note_view(n),
        );
    } except Exception as e {
        n.status = "failed";
        n.error = friendly(e);
        n.stage = "";
        n.percent = 0;
        commit();
        yield ProgressStep(
            stage="failed", message=n.error, percent=0, failed=True, note=note_view(n)
        );
    }
}

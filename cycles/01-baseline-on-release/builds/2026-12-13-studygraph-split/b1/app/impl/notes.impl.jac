impl kind_of(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl add_note(course_id: str, title: str, upload: File) -> NoteInfo {
    c = find_course(course_id);
    name = " ".join(title.split())[:120];
    if name == "" {
        name = "Untitled notes";
    }
    n = Note(title=name, kind=kind_of(upload.ctype), file=upload, created=now());
    c +>:HasNote:+> n;
    mark_active_day();
    return note_info(n);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    c = find_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="The note is empty.");
    }
    name = " ".join(title.split())[:120];
    if name == "" {
        name = clip(body, 40);
    }
    n = Note(title=name, kind="text", text=body[:MAX_TEXT], created=now());
    c +>:HasNote:+> n;
    mark_active_day();
    return note_info(n);
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = find_course(course_id);
    notes = sorted([c ->:HasNote:->], key=lambda (n: Note) -> float { -n.created });
    return [note_info(n) for n in notes];
}

impl get_note(note_id: str) -> NoteText {
    n = find_note(note_id);
    url = n.file.url() if n.file is not None else "";
    return NoteText(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        text=n.text,
        file_url=url,
        concepts=sorted([k.name for k in [n <-:FromNote:<-]]),
    );
}

impl delete_note(note_id: str) -> bool {
    n = find_note(note_id);
    for k in [n <-:FromNote:<-] {
        if len([k ->:FromNote:->]) <= 1 {
            remove(k);
        }
    }
    remove(n);
    return True;
}

impl read_text(n: Note) -> str {
    if n.text != "" {
        return n.text;
    }
    if n.file is None {
        return "";
    }
    f = n.file;
    if n.kind == "text" {
        return f.read().decode("utf-8", errors="replace").strip()[:MAX_TEXT];
    }
    got = transcribe(f, n.title);
    if not got.readable or got.text.strip() == "" {
        return "";
    }
    return got.text.strip()[:MAX_TEXT];
}

impl fail_note(n: Note, message: str) -> Progress {
    n.status = "error";
    n.error = message;
    n.stage = "";
    return Progress(stage="error", message=message, error=message, note=note_info(n));
}

impl process_note(note_id: str) -> Iterator[Progress] {
    n = find_note(note_id);
    key = jid(n);
    if key in active_notes {
        yield Progress(
            stage="busy",
            message="These notes are already being processed.",
            percent=0,
            note=note_info(n),
        );
        return;
    }
    active_notes.add(key);
    try {
        n.status = "processing";
        n.error = "";
        n.stage = "reading";
        commit();
        label = "Reading the PDF"
            if n.kind == "pdf"
            else ("Reading the image" if n.kind == "image" else "Reading the text");
        yield Progress(stage="reading", message=label + "…", percent=10, note=note_info(n));
        text = "";
        try {
            text = read_text(n);
        } except ByError as e {
            yield fail_note(n, "The AI could not read these notes: " + ai_error(e));
            return;
        }
        if text == "" {
            yield fail_note(n, "No readable text was found in these notes.");
            return;
        }
        n.text = text;
        n.stage = "read";
        commit();
        yield Progress(
            stage="read", message=f"Read {len(text.split())} words.", percent=30, note=note_info(n)
        );
        c = course_of_note(n);
        if c is None {
            yield fail_note(n, "This note no longer belongs to a course.");
            return;
        }
        parts = chunk_text(text, 12000);
        mine: list[Concept] = [];
        for (i, part) in enumerate(parts) {
            n.stage = "extracting";
            yield Progress(
                stage="extracting",
                message="Finding key concepts"
                    + (f" (part {i + 1} of {len(parts)})" if len(parts) > 1 else "")
                    + "…",
                percent=35 + int(35 * i / len(parts)),
                note=note_info(n),
            );
            known = [k.name for k in course_concepts(c)][:200];
            found: ConceptBatch | None = None;
            try {
                found = extract_concepts(n.title, part, known);
            } except ByError as e {
                yield fail_note(n, "The AI could not extract concepts: " + ai_error(e));
                return;
            }
            if found is not None {
                for k in merge_found(c, n, found.concepts) {
                    if k not in mine {
                        mine.append(k);
                    }
                }
            }
            commit();
        }
        if len(mine) == 0 {
            yield fail_note(n, "No study concepts were found in these notes.");
            return;
        }
        n.stage = "linking";
        yield Progress(
            stage="linking",
            message=f"Found {len(mine)} concepts. Linking them into the concept map…",
            percent=75,
            note=note_info(n),
        );
        made = 0;
        try {
            made = link_found(c, mine, text);
        } except ByError as e {
            yield fail_note(n, "The AI could not link the concepts: " + ai_error(e));
            return;
        }
        n.status = "done";
        n.stage = "";
        commit();
        yield Progress(
            stage="done",
            message=f"Done: {len(mine)} concepts, {made} new links.",
            percent=100,
            note=note_info(n),
        );
    } except Exception as e {
        yield fail_note(n, "Something went wrong while processing: " + ai_error(e));
    } finally {
        active_notes.discard(key);
    }
}

impl merge_found(c: Course, n: Note, found: list[ExtractedConcept]) -> list[Concept] {
    by_key: dict[str, Concept] = {};
    for k in course_concepts(c) {
        if k.key == "" {
            k.key = concept_key(k.name);
        }
        by_key[k.key] = k;
    }
    result: list[Concept] = [];
    for f in found {
        name = " ".join(f.name.split())[:80];
        if name == "" {
            continue;
        }
        key = concept_key(name);
        if key == "" {
            continue;
        }
        k: Concept | None = by_key.get(key);
        if k is None {
            made = Concept(
                name=name,
                key=key,
                definition=f.definition.strip(),
                difficulty=norm_difficulty(f.difficulty),
                created=now(),
            );
            c +>:HasConcept:+> made;
            by_key[key] = made;
            k = made;
        } elif k.definition == "" {
            k.definition = f.definition.strip();
        }
        if n not in [k ->:FromNote:->] {
            k +>:FromNote:+> n;
        }
        if k not in result {
            result.append(k);
        }
    }
    return result;
}

impl link_found(c: Course, mine: list[Concept], text: str) -> int {
    names = [k.name for k in mine];
    for k in course_concepts(c) {
        if k not in mine and len(names) < 60 {
            names.append(k.name);
        }
    }
    by_key: dict[str, Concept] = {};
    for k in course_concepts(c) {
        by_key[concept_key(k.name)] = k;
    }
    got = find_links(names, clip(text, 14000));
    made = 0;
    for l in got.links {
        a = by_key.get(concept_key(l.source));
        b = by_key.get(concept_key(l.target));
        if a is not None and b is not None {
            if add_relation(a, b, l.relation, "ai") {
                made += 1;
            }
        }
    }
    return made;
}

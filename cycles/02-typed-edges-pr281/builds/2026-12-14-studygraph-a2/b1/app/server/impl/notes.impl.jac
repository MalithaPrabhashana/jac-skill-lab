impl kind_of(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl is_busy(id: str) -> bool {
    with working_lock {
        return id in working;
    }
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = owned_course(course_id);
    return [note_info(n, is_busy(jid(n))) for n in notes_of(c)];
}

impl note_text(course_id: str, note_id: str) -> str {
    return owned_note(owned_course(course_id), note_id).text;
}

impl upload_note(course_id: str, title: str, upload: File) -> NoteInfo {
    c = owned_course(course_id);
    name = clean_name(title, 120) or "Untitled notes";
    kind = kind_of(upload.ctype);
    made = Note(title=name, kind=kind, created=now(), file=upload);
    if kind == "text" {
        made.text = upload.read().decode("utf-8", errors="replace").strip();
        if made.text == "" {
            raise RemoteRejected(detail="That text file is empty.");
        }
        made.file = None;
    }
    c ++> made;
    return note_info(made);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    c = owned_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="Paste some notes first.");
    }
    if len(body) > 400000 {
        raise RemoteRejected(detail="That is too much text for one note: split it into parts.");
    }
    made = Note(
        title=clean_name(title, 120) or "Pasted notes", kind="text", created=now(), text=body
    );
    c ++> made;
    return note_info(made);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = owned_course(course_id);
    n = owned_note(c, note_id);
    if is_busy(note_id) {
        raise RemoteRejected(detail="That note is still being processed.");
    }
    forget_note(c, n);
    remove(n);
    return True;
}

impl forget_note(c: Course, n: Note) {
    forget_source(c, jid(n));
}

impl chunks_of(text: str, most: int) -> list[str] {
    out: list[str] = [];
    current = "";
    for para in text.split("\n\n") {
        if len(current) + len(para) + 2 > most and current != "" {
            out.append(current);
            current = "";
        }
        while len(para) > most {
            out.append(para[:most]);
            para = para[most:];
        }
        current = (current + "\n\n" + para) if current != "" else para;
    }
    if current.strip() != "" {
        out.append(current);
    }
    return out;
}

impl merge_found(c: Course, n: Note, found: FoundSet, keys: dict[str, Concept]) -> int {
    nid = jid(n);
    by_key: dict[str, Concept] = {};
    for x in concepts_of(c) {
        by_key[x.key] = x;
    }
    added = 0;
    for f in found.concepts {
        name = clean_name(f.name, 80);
        k = name_key(name);
        if k == "" {
            continue;
        }
        if k in by_key {
            x = by_key[k];
            if nid not in x.sources {
                x.sources = x.sources + [nid];
            }
            if len(x.definition) < 20 and f.definition.strip() != "" {
                x.definition = f.definition.strip();
            }
            keys[k] = x;
        } else {
            made = Concept(
                name=name,
                key=k,
                definition=f.definition.strip(),
                difficulty=level_name(f.difficulty),
                sources=[nid],
                created=now(),
            );
            c ++> made;
            by_key[k] = made;
            keys[k] = made;
            added += 1;
        }
    }
    return added;
}

impl link_found(c: Course, links: FoundLinks) -> int {
    by_key: dict[str, Concept] = {};
    for x in concepts_of(c) {
        by_key[x.key] = x;
    }
    made = 0;
    for l in links.links {
        a = by_key.get(name_key(l.source), None);
        b = by_key.get(name_key(l.target), None);
        if a is not None and b is not None {
            if connect(a, b, kind_name(l.kind)) {
                made += 1;
            }
        }
    }
    return made;
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = owned_course(course_id);
    n = owned_note(c, note_id);
    with working_lock {
        if note_id in working {
            yield Progress(
                stage="busy",
                message="These notes are already being processed.",
                error="These notes are already being processed.",
            );
            return;
        }
        working.add(note_id);
    }
    try {
        n.status = "processing";
        n.error = "";
        commit();
        if n.text == "" and n.file is not None {
            yield Progress(stage="reading", message="Reading your notes…", pct=8);
            doc: File = n.file;
            text = read_document(doc, n.title).strip();
            if text == "" {
                n.status = "failed";
                n.error = "No readable text was found in this file. Try a clearer photo or a "
                    "different file.";
                yield Progress(stage="failed", message=n.error, error=n.error, note=note_info(n));
                return;
            }
            n.text = text;
            commit();
        }
        yield Progress(stage="read", message=f"Read {len(n.text):,} characters.", pct=20);
        parts = chunks_of(n.text, 14000);
        keys: dict[str, Concept] = {};
        added = 0;
        for (i, part) in enumerate(parts) {
            label = f" (part {i + 1} of {len(parts)})" if len(parts) > 1 else "";
            yield Progress(
                stage="extracting",
                message=f"Finding key concepts{label}…",
                pct=20 + int(45 * i / len(parts)),
            );
            known = [x.name for x in concepts_of(c)][:200];
            found = extract_concepts(n.title, part, known);
            added += merge_found(c, n, found, keys);
            commit();
        }
        n.concept_count = len(keys);
        yield Progress(
            stage="merging",
            message=f"Found {len(keys)} concepts ({added} new, {len(keys) - added} already in the "
                f"course).",
            pct=68,
        );
        if len(keys) > 0 {
            yield Progress(stage="linking", message="Linking related concepts…", pct=75);
            fresh = [x.name for x in keys.values()];
            others = [x.name for x in concepts_of(c) if x.key not in keys][:150];
            links = relate_concepts(n.text[:14000], fresh, others);
            linked_count = link_found(c, links);
            yield Progress(stage="linked", message=f"Added {linked_count} links.", pct=95);
        }
        n.status = "ready";
        yield Progress(
            stage="done",
            message=f"Done: {len(keys)} concepts from these notes.",
            pct=100,
            done=True,
            note=note_info(n),
        );
    } except ByError as e {
        n.status = "failed";
        n.error = ai_failure(e, "process these notes");
        yield Progress(stage="failed", message=n.error, error=n.error, note=note_info(n));
    } finally {
        with working_lock {
            working.discard(note_id);
        }
    }
}

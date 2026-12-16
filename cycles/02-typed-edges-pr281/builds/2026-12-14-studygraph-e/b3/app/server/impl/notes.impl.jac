impl kind_of(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl clean_title(title: str) -> str {
    t = " ".join(title.split());
    if t == "" {
        t = "Untitled notes";
    }
    return t[:120];
}

impl upload_note(course_id: str, title: str, doc: File) -> NoteInfo {
    c = my_course(course_id);
    kind = kind_of(doc.ctype);
    text = "";
    if kind == "text" {
        text = doc.read().decode("utf-8", errors="replace").strip();
        if text == "" {
            raise RemoteRejected(detail="That text file is empty.");
        }
    }
    n = c +>:HasNote:+> Note(
        title=clean_title(title), kind=kind, doc=doc, text=text, made=now_stamp()
    );
    touch_activity();
    return note_info(n);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    c = my_course(course_id);
    body = text.strip();
    if len(body) < 20 {
        raise RemoteRejected(detail="Paste at least a few sentences of notes.");
    }
    n = c +>:HasNote:+> Note(title=clean_title(title), kind="text", text=body, made=now_stamp());
    touch_activity();
    return note_info(n);
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = my_course(course_id);
    shown: list[NoteInfo] = [];
    for n in course_notes(c) {
        info = note_info(n);
        if n.status == "processing" and jid(n) not in running {
            info.status = "interrupted";
        }
        shown.append(info);
    }
    return shown;
}

impl note_detail(course_id: str, note_id: str) -> NoteDetail {
    c = my_course(course_id);
    n = find_note(c, note_id);
    doc = n.doc;
    return NoteDetail(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        text=n.text,
        url=doc.url() if doc is not None else "",
        concepts=sorted([k.name for k in [n <-:FromNote:<-]]),
    );
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = my_course(course_id);
    n = find_note(c, note_id);
    if jid(n) in running {
        raise RemoteRejected(
            detail="This note is still being processed. Wait for it to finish first."
        );
    }
    for k in [n <-:FromNote:<-] {
        if len([k ->:FromNote:->]) <= 1 {
            remove(k);
        }
    }
    remove(n);
    return True;
}

impl step(kind: str, message: str, percent: int) -> Step {
    return Step(kind=kind, message=message, percent=percent, added=0, merged=0, links=0);
}

impl process_note(course_id: str, note_id: str) -> Iterator[Step] {
    c = my_course(course_id);
    n = find_note(c, note_id);
    key = jid(n);
    with running_lock {
        if key in running {
            yield step("error", "This note is already being processed.", 0);
            return;
        }
        running.add(key);
    }
    finished = False;
    try {
        n.status = "processing";
        n.error = "";
        n.stage = "Reading your notes";
        commit();
        yield step("stage", "Reading your notes", 3);
        if n.text == "" {
            doc = n.doc;
            if doc is None {
                raise ByError("This note has no file to read.");
            }
            read = "";
            shown_at = 0;
            for ev in read_document(n.title, doc) {
                if ev.kind == ByEventKind.TEXT {
                    read += ev.text;
                    if len(read) - shown_at >= 600 {
                        shown_at = len(read);
                        pct = 5 + int(30 * (1.0 - 1.0 / (1.0 + len(read) / 4000.0)));
                        yield step(
                            "stage", f"Reading your notes: {len(read):,} characters so far", pct
                        );
                    }
                }
            }
            if len(read.strip()) < 20 {
                raise ByError("No readable text was found in this file.");
            }
            clean = read.strip();
            if clean.startswith("```") {
                cut = clean.find("\n");
                clean = clean[cut + 1:] if cut > 0 else "";
                if clean.rstrip().endswith("```") {
                    clean = clean.rstrip()[:-3];
                }
            }
            n.text = clean.strip();
            commit();
        }
        yield step("stage", f"Read {len(n.text):,} characters", 40);
        parts = split_parts(n.text);
        found: list[FoundConcept] = [];
        for (i, part) in enumerate(parts) {
            label = "Finding key concepts";
            if len(parts) > 1 {
                label = f"Finding key concepts (part {i + 1} of {len(parts)})";
            }
            n.stage = label;
            yield step("stage", label, 42 + int(30 * i / len(parts)));
            got = extract_concepts(n.title, part);
            found.extend(got.concepts);
        }
        n.stage = "Merging duplicate concepts";
        yield step("stage", f"Merging {len(found)} concepts with the ones you already have", 74);
        aliases = find_aliases(c, found);
        merged = merge_found(c, n, found, aliases);
        commit();
        linked = 0;
        if len(merged.names) > 0 {
            n.stage = "Linking concepts";
            yield step("stage", f"Linking {len(merged.names)} concepts into your map", 80);
            links = find_links(n.text[:24000], briefs(c, merged.names), merged.names);
            linked = save_links(c, links.links);
        }
        n.status = "ready";
        n.stage = "";
        finished = True;
        message = f"Found {len(merged.names)} concepts ({merged.added} new, {merged.merged} merged "
            f"with existing) and {linked} new links";
        yield Step(
            kind="done",
            message=message,
            percent=100,
            added=merged.added,
            merged=merged.merged,
            links=linked,
        );
    } except ByError as e {
        n.status = "failed";
        n.stage = "";
        n.error = friendly_error(e);
        finished = True;
        yield step("error", n.error, 0);
    } finally {
        running.discard(key);
        if not finished {
            n.status = "interrupted";
            n.stage = "";
        }
    }
}

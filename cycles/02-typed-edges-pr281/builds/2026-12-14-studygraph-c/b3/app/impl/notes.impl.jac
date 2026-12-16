impl kind_of(ctype: str) -> str {
    if ctype in TEXT_KINDS {
        return "text";
    }
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype in IMAGE_KINDS {
        return "image";
    }
    return "";
}

impl title_from(filename: str) -> str {
    base = filename.rsplit("/", 1)[-1];
    if "." in base {
        base = base.rsplit(".", 1)[0];
    }
    base = base.replace("_", " ").replace("-", " ").strip();
    return base[:80] if base != "" else "Untitled notes";
}

impl generic_title(title: str) -> bool {
    low = title.lower();
    letters = len([ch for ch in low if ch.isalpha()]);
    if letters < 3 {
        return True;
    }
    for p in [
        "img",
        "image",
        "scan",
        "photo",
        "screenshot",
        "pxl",
        "dsc",
        "whatsapp",
        "untitled",
        "document",
    ] {
        if low.startswith(p) {
            return True;
        }
    }
    return False;
}

impl failure_text(e: Exception) -> str {
    return "Could not process this note: " + explain(e);
}

impl save_concepts(c: Course, n: Note, found: list[NewConcept]) -> list[Concept] {
    by_key: dict[str, Concept] = {};
    for k in course_concepts(c) {
        by_key[k.key] = k;
    }
    mine: list[Concept] = [];
    for f in found {
        name = f.name.strip();
        if name == "" {
            continue;
        }
        key = concept_key(name);
        if key == "" {
            continue;
        }
        if key in by_key {
            k = by_key[key];
            if len(k.definition) < 12 and len(f.definition) > len(k.definition) {
                k.definition = f.definition;
            }
        } else {
            k = Concept(
                id=new_id(),
                name=name[:80],
                key=key,
                definition=f.definition.strip(),
                difficulty=f.difficulty.name.lower(),
                created=now(),
            );
            c +>:HasConcept:+> k;
            by_key[key] = k;
        }
        if n not in concept_notes(k) {
            k +>:FromNote:+> n;
        }
        if k not in mine {
            mine.append(k);
        }
    }
    return mine;
}

impl linked(a: Concept, b: Concept) -> bool {
    return len([edge a ->:Relates:-> b]) > 0 or len([edge b ->:Relates:-> a]) > 0;
}

impl relation_text(r: Relation) -> str {
    if r == Relation.PREREQUISITE_OF {
        return "prerequisite of";
    }
    if r == Relation.PART_OF {
        return "part of";
    }
    return "related to";
}

impl add_link(c: Course, source: str, target: str, r: Relation) -> bool {
    by_key: dict[str, Concept] = {};
    for k in course_concepts(c) {
        by_key[k.key] = k;
    }
    a = by_key.get(concept_key(source), None);
    b = by_key.get(concept_key(target), None);
    if a is None or b is None or a is b {
        return False;
    }
    if linked(a, b) {
        return False;
    }
    a +>:Relates(kind=relation_text(r)):+> b;
    return True;
}

impl brief(k: Concept) -> ConceptBrief {
    return ConceptBrief(name=k.name, definition=k.definition);
}

impl pipeline(c: Course, n: Note, filename: str) -> Iterator[Progress] {
    try {
        if n.text.strip() == "" {
            n.stage = "reading";
            n.status = "processing";
            n.error = "";
            yield Progress(
                stage="reading", pct=10, message="Reading your notes...", note=note_info(c, n)
            );
            if n.file is None {
                raise ValueError("The uploaded file is missing. Please upload it again.");
            }
            if n.kind == "text" {
                n.text = n.file.read().decode("utf-8", errors="replace");
            } else {
                r = read_notes(n.file, filename);
                if not r.readable or r.text.strip() == "" {
                    raise ValueError(
                        "No readable text was found in this file. Try a clearer photo or another "
                        "file.",
                    );
                }
                n.text = r.text;
                if generic_title(n.title) and r.title.strip() != "" {
                    n.title = r.title.strip()[:80];
                }
            }
            if n.text.strip() == "" {
                raise ValueError("This file has no text in it.");
            }
            commit();
        }
        n.stage = "extracting";
        yield Progress(
            stage="extracting", pct=35, message="Finding the key concepts...", note=note_info(c, n)
        );
        known = [k.name for k in course_concepts(c)];
        found = extract_concepts(n.title, n.text[:60000], known[:400]);
        n.stage = "merging";
        yield Progress(
            stage="merging",
            pct=60,
            message=f"Saving {len(found)} concepts and merging duplicates...",
            note=note_info(c, n),
        );
        mine = save_concepts(c, n, found);
        commit();
        n.stage = "linking";
        yield Progress(
            stage="linking",
            pct=72,
            message="Working out how the concepts relate...",
            note=note_info(c, n),
        );
        everyone = course_concepts(c);
        others = [k for k in everyone if k not in mine][:200];
        links = relate_concepts(
            [brief(k) for k in mine], [brief(k) for k in mine + others], n.text[:30000]
        );
        made = 0;
        for l in links {
            if add_link(c, l.source, l.target, l.relation) {
                made += 1;
            }
        }
        n.status = "ready";
        n.stage = "";
        n.error = "";
        log_activity();
        yield Progress(
            stage="done",
            pct=100,
            message=f"Done: {len(mine)} concepts, {made} new links.",
            note=note_info(c, n),
        );
    } except ByError as e {
        n.status = "failed";
        n.error = failure_text(e);
        yield Progress(
            stage="failed", pct=0, message="Processing failed.", note=note_info(c, n), error=n.error
        );
    } except Exception as e {
        n.status = "failed";
        n.error = str(e)[:300];
        yield Progress(
            stage="failed", pct=0, message="Processing failed.", note=note_info(c, n), error=n.error
        );
    }
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = find_course(course_id);
    notes = sorted(course_notes(c), key=lambda (n: Note) -> float { -n.created });
    return [note_info(c, n) for n in notes];
}

impl get_note(course_id: str, note_id: str) -> NoteDetail {
    c = find_course(course_id);
    n = find_note(c, note_id);
    return NoteDetail(
        info=note_info(c, n),
        text=n.text,
        concepts=[NoteRef(id=k.id, title=k.name) for k in note_concepts(n)],
    );
}

impl upload_note(course_id: str, document: File, filename: str) -> Iterator[Progress] {
    c = find_course(course_id);
    kind = kind_of(document.ctype);
    if kind == "" {
        yield Progress(
            stage="failed",
            pct=0,
            message="Unsupported file.",
            error="Upload a PDF, a text file, or a PNG, JPEG, WebP or GIF image.",
        );
        return;
    }
    n = Note(
        id=new_id(),
        title=title_from(filename),
        kind=kind,
        ctype=document.ctype,
        status="processing",
        stage="saving",
        created=now(),
        file=document,
    );
    c +>:HasNote:+> n;
    commit();
    yield Progress(
        stage="saving", pct=5, message="Saved. Starting to read...", note=note_info(c, n)
    );
    yield from pipeline(c, n, filename);
}

impl add_text_note(course_id: str, title: str, text: str) -> Iterator[Progress] {
    c = find_course(course_id);
    if text.strip() == "" {
        yield Progress(
            stage="failed", pct=0, message="Nothing to save.", error="Paste some text first."
        );
        return;
    }
    n = Note(
        id=new_id(),
        title=title.strip()[:80] if title.strip() != "" else "Pasted notes",
        kind="text",
        ctype="text/plain",
        status="processing",
        stage="saving",
        created=now(),
        text=text,
    );
    c +>:HasNote:+> n;
    commit();
    yield Progress(stage="saving", pct=5, message="Saved.", note=note_info(c, n));
    yield from pipeline(c, n, n.title);
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = find_course(course_id);
    n = find_note(c, note_id);
    n.status = "processing";
    n.error = "";
    yield Progress(stage="retrying", pct=3, message="Trying again...", note=note_info(c, n));
    yield from pipeline(c, n, n.title);
}

impl rename_note(course_id: str, note_id: str, title: str) -> NoteInfo {
    c = find_course(course_id);
    n = find_note(c, note_id);
    if title.strip() != "" {
        n.title = title.strip()[:80];
    }
    return note_info(c, n);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = find_course(course_id);
    n = find_note(c, note_id);
    for k in note_concepts(n) {
        k del ->:FromNote:-> n;
        if len(concept_notes(k)) == 0 {
            del k;
        }
    }
    del n;
    return True;
}

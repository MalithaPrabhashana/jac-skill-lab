impl is_running(note: Note) -> bool {
    with guard {
        return jid(note) in running;
    }
}

impl settle_interrupted(note: Note) {
    if note.status == "processing" and not is_running(note) {
        note.status = "failed";
        note.error = "Processing was interrupted (the server restarted). Retry to finish reading "
            "this note.";
    }
}

impl start_processing(course: Course, note: Note) {
    with guard {
        running.add(jid(note));
    }
    note.status = "processing";
    note.stage = "Queued";
    note.percent = 2;
    note.error = "";
    commit();
    worker = threading.Thread(target=process, args=(course, note));
    worker.start();
}

impl stage(note: Note, label: str, percent: int) {
    note.stage = label;
    note.percent = percent;
    commit();
}

impl process(course: Course, note: Note) {
    try {
        stage(note, "Reading your notes", 8);
        text = read_text(note);
        if len(text.strip()) < 20 {
            raise ValueError("No readable text was found in this file.");
        }
        note.text = text[:300000];
        stage(note, "Finding key concepts", 25);
        pieces = chunks_of(note.text, 12000)[:6];
        found: list[FoundConcept] = [];
        for (i, piece) in enumerate(pieces) {
            got = extract_concepts(note.title, piece);
            found.extend(got.concepts);
            stage(
                note,
                f"Finding key concepts ({i + 1} of {len(pieces)})",
                25 + int(30 * (i + 1) / len(pieces)),
            );
        }
        if not found {
            raise ValueError("The AI found no concepts in these notes.");
        }
        stage(note, "Merging duplicate concepts", 60);
        added = merge_concepts(course, note, found);
        stage(note, "Linking related concepts", 75);
        link_concepts(course, added, note.text[:4000]);
        note.status = "ready";
        note.stage = "Done";
        note.percent = 100;
        today_activity().notes += 1;
    } except Exception as e {
        note.status = "failed";
        note.error = friendly_error(e);
    }
    with guard {
        running.discard(jid(note));
    }
    commit();
}

impl friendly_error(e: Exception) -> str {
    if isinstance(e, ByError) {
        return "The AI service couldn't process this note right now ("
            + ai_reason(e)
            + "). Please retry.";
    }
    if isinstance(e, ValueError) {
        return str(e);
    }
    return "Something went wrong while reading this note. Please retry.";
}

impl read_text(note: Note) -> str {
    if note.kind == "text" {
        if note.text != "" {
            return note.text;
        }
        if note.source is not None {
            return note.source.read().decode("utf-8", errors="replace");
        }
        return "";
    }
    doc = note.source;
    if doc is None {
        return note.text;
    }
    if note.kind == "pdf" {
        text = pdf_text(doc);
        if len(text.strip()) >= 200 {
            return text;
        }
        stage(note, "Reading scanned pages with AI", 14);
        return transcribe_pdf(doc).text;
    }
    got = transcribe_image(doc);
    if note.title.startswith("Untitled") and got.title.strip() != "" {
        note.title = got.title.strip()[:120];
    }
    return got.text;
}

impl pdf_text(doc: File) -> str {
    try {
        reader = PdfReader(io.BytesIO(doc.read()));
        parts: list[str] = [];
        for page in reader.pages {
            parts.append(str(page.extract_text() or ""));
        }
        return "\n\n".join(parts);
    } except Exception as e {
        return "";
    }
}

impl chunks_of(text: str, size: int) -> list[str] {
    if len(text) <= size {
        return [text];
    }
    out: list[str] = [];
    current = "";
    for para in text.split("\n") {
        if len(current) + len(para) + 1 > size and current != "" {
            out.append(current);
            current = "";
        }
        current = current + para[:size] + "\n";
    }
    if current.strip() != "" {
        out.append(current);
    }
    return out;
}

impl brief(c: Concept) -> ConceptBrief {
    return ConceptBrief(name=c.name, definition=c.definition[:240]);
}

impl merge_concepts(course: Course, note: Note, found: list[FoundConcept]) -> list[Concept] {
    existing = concepts_of(course);
    by_key: dict[str, Concept] = {};
    for c in existing {
        by_key[c.key] = c;
    }
    fresh: dict[str, FoundConcept] = {};
    matched: dict[str, Concept] = {};
    for f in found {
        key = concept_key(f.name);
        if key == "" or key in fresh or key in matched {
            continue;
        }
        if key in by_key {
            matched[key] = by_key[key];
        } else {
            fresh[key] = f;
        }
    }
    if fresh and existing {
        try {
            dupes = find_duplicates(
                [ConceptBrief(name=f.name, definition=f.definition[:200]) for f in fresh.values()],
                [brief(c) for c in existing][:150],
            );
            by_name: dict[str, Concept] = {};
            for c in existing {
                by_name[c.name.lower()] = c;
            }
            taken: set[str] = set([jid(c) for c in matched.values()]);
            for m in dupes.matches {
                new_key = concept_key(m.new_name);
                target = by_name.get(m.existing_name.lower());
                if not m.same_meaning
                    or new_key not in fresh
                    or target is None
                    or jid(target) in taken
                {
                    continue;
                }
                del fresh[new_key];
                matched[new_key] = target;
                taken.add(jid(target));
            }
        } except ByError as e {
            print("duplicate check skipped:", e);
        }
    }
    added: list[Concept] = [];
    for c in matched.values() {
        if jid(note) not in [jid(n) for n in [c ->:FromNote:->]] {
            c +>:FromNote:+> note;
        }
        added.append(c);
    }
    for (key, f) in fresh.items() {
        c = course ++> Concept(
            name=f.name.strip()[:80],
            key=key,
            definition=f.definition.strip()[:600],
            difficulty=f.difficulty.name.lower(),
            created=now(),
            next_review=now(),
        );
        c +>:FromNote:+> note;
        added.append(c);
    }
    return added;
}

impl relation_kind(kind: RelationKind) -> str {
    if kind == RelationKind.PREREQUISITE_OF {
        return "prerequisite_of";
    }
    if kind == RelationKind.PART_OF {
        return "part_of";
    }
    return "related_to";
}

impl add_relation(a: Concept, b: Concept, kind: str) -> bool {
    if jid(a) == jid(b) {
        return False;
    }
    if jid(b) in [jid(x) for x in [a ->:Relates:->]]
        or jid(a) in [jid(x) for x in [b ->:Relates:->]]
    {
        return False;
    }
    a +>:Relates(kind=kind):+> b;
    return True;
}

impl link_concepts(course: Course, added: list[Concept], excerpt: str) -> int {
    everything = concepts_of(course);
    if len(everything) < 2 or not added {
        return 0;
    }
    by_key: dict[str, Concept] = {};
    for c in everything {
        by_key[c.key] = c;
    }
    found = find_relations([brief(c) for c in everything][:120], [c.name for c in added], excerpt);
    made = 0;
    for r in found.relations {
        a = by_key.get(concept_key(r.source));
        b = by_key.get(concept_key(r.target));
        if a is not None and b is not None and add_relation(a, b, relation_kind(r.kind)) {
            made += 1;
        }
    }
    return made;
}

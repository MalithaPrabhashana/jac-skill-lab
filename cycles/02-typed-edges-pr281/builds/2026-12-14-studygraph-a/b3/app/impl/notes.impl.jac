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
    cleaned = " ".join(title.split());
    if cleaned == "" {
        return "Untitled notes";
    }
    return cleaned[:120];
}

impl upload_note(course_id: str, title: str, file: File) -> NoteView {
    c = my_course(course_id);
    made = Note(title=clean_title(title), kind=kind_of(file.ctype), created=now_iso(), file=file);
    c ++> made;
    return note_view(made);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteView {
    c = my_course(course_id);
    if text.strip() == "" {
        raise RemoteRejected(detail="The note is empty. Paste some text first.");
    }
    made = Note(title=clean_title(title), kind="text", created=now_iso(), text=text.strip());
    c ++> made;
    return note_view(made);
}

impl list_notes(course_id: str) -> list[NoteView] {
    return [note_view(n) for n in course_notes(my_course(course_id))];
}

impl read_note(course_id: str, note_id: str) -> NoteText {
    n = my_note(my_course(course_id), note_id);
    return NoteText(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        text=n.text,
        image_url=n.file.url() if n.file is not None and n.kind == "image" else "",
    );
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = my_course(course_id);
    n = my_note(c, note_id);
    for k in [n <-:FoundIn:<-] {
        if len([k ->:FoundIn:->]) <= 1 {
            remove(k);
        }
    }
    remove(n);
    return True;
}

impl read_text(n: Note) -> str {
    f = n.file;
    if f is None {
        return n.text;
    }
    if n.kind == "text" {
        return f.read().decode("utf-8", errors="replace").strip();
    }
    raw = transcribe(f, n.title).text;
    raw = raw.replace("\\rightarrow", "->").replace("\\to ", "-> ");
    return "".join([ch for ch in raw if ch in "\n\t" or ord(ch) >= 32]).strip();
}

impl step(n: Note, stage: str, progress: int) -> NoteView {
    n.status = "processing";
    n.stage = stage;
    n.progress = progress;
    commit();
    return note_view(n);
}

impl split_text(text: str, size: int) -> list[str] {
    parts: list[str] = [];
    current = "";
    for para in text.split("\n\n") {
        if len(current) + len(para) > size and current != "" {
            parts.append(current);
            current = "";
        }
        while len(para) > size {
            parts.append(para[:size]);
            para = para[size:];
        }
        current = current + "\n\n" + para if current != "" else para;
    }
    if current.strip() != "" {
        parts.append(current);
    }
    return parts;
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = my_course(course_id);
    n = my_note(c, note_id);
    finished = False;
    try {
        n.error = "";
        yield Progress(note=step(n, "reading", 5), message="Reading your notes…");
        if n.text == "" {
            n.text = read_text(n);
        }
        if n.text == "" {
            raise ValueError("No text could be read from this file.");
        }
        yield Progress(
            note=step(n, "extracting", 30),
            message=f"Read {len(n.text)} characters. Finding the key concepts…",
        );
        before = len(course_concepts(c));
        parts = split_text(n.text, 9000);
        added: list[str] = [];
        for (i, part) in enumerate(parts) {
            known = [k.name for k in course_concepts(c)];
            found = extract_concepts(n.title, part, known[:300]);
            for d in found.concepts {
                if d.name.strip() != "" {
                    k = merge_concept(
                        c, n, d.name, d.definition, difficulty_text(d.difficulty), d.same_as
                    );
                    if k.name not in added {
                        added.append(k.name);
                    }
                }
            }
            yield Progress(
                note=step(n, "extracting", 30 + int(45 * (i + 1) / len(parts))),
                message=f"Found {len(added)} concepts so far (part {i + 1} of {len(parts)})…",
            );
        }
        fresh = len(course_concepts(c)) - before;
        merged = len(added) - fresh;
        made = 0;
        if len(added) > 0 {
            yield Progress(
                note=step(n, "linking", 80),
                message=f"Linking {len(added)} concepts into the course's map…",
            );
            briefs = [
                ConceptBrief(name=k.name, definition=k.definition[:240])
                for k in course_concepts(c)
            ];
            relations = find_relations(briefs[:150], added, link_lines(c), n.text[:12000]);
            for r in relations.links {
                if link_by_name(c, r.first, r.second, kind_text(r.relation), r.reason) {
                    made += 1;
                }
            }
        }
        n.status = "done";
        n.stage = "done";
        n.progress = 100;
        finished = True;
        summary = f"Done: {fresh} new concepts"
            + (f", {merged} merged with existing ones" if merged > 0 else "")
            + f", {made} new links.";
        yield Progress(note=note_view(n), message=summary, done=True);
    } except ByError as e {
        n.status = "failed";
        n.error = "The AI could not process this note: " + str(e);
        finished = True;
        yield Progress(note=note_view(n), message=n.error, failed=True);
    } except ValueError as e {
        n.status = "failed";
        n.error = str(e);
        finished = True;
        yield Progress(note=note_view(n), message=n.error, failed=True);
    } finally {
        if not finished {
            n.status = "interrupted";
            n.error = "Processing stopped before it finished.";
        }
    }
}

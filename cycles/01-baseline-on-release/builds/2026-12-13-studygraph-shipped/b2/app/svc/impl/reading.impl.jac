impl is_running(n: Note) -> bool {
    return jid(n) in running;
}

impl stop_course(c: Course) {
    gone.add(jid(c));
}

impl step(c: Course, n: Note, stage: str, progress: float) {
    if jid(c) in gone {
        raise Stopped("the course was deleted");
    }
    n.stage = stage;
    n.progress = progress;
    commit();
}

impl fail(n: Note, why: str) {
    n.status = NoteStatus.FAILED;
    n.error = why;
    n.stage = "";
    commit();
}

impl read_source(c: Course, n: Note) -> str {
    source = n.source;
    if source is None {
        return n.text;
    }
    if source.ctype == "application/pdf" {
        data = source.read();
        text = pdf_text(
            data,
            lambda (page: int, total: int) {
                step(c, n, f"Reading page {page} of {total}", 0.05 + 0.2 * page / total);
            },
        );
        return text if len(text.strip()) >= 40 else read_scan(c, n, data);
    }
    if source.ctype.startswith("image/") {
        step(c, n, "Reading the photo", 0.15);
        return transcribe(source).text;
    }
    return source.read().decode("utf-8", "replace");
}

impl learn(c: Course, n: Note) {
    parts = pieces(n.text, 9000);
    while n.parts_done < len(parts) {
        at = n.parts_done;
        label = "Finding concepts"
            if len(parts) == 1
            else f"Finding concepts, part {at + 1} of {len(parts)}";
        step(c, n, label, 0.35 + 0.45 * at / len(parts));
        found = extract_concepts(c.name, n.title, parts[at], [k.name for k in concepts_of(c)]);
        step(c, n, label, 0.35 + 0.45 * (at + 1) / len(parts));
        for f in found.concepts {
            keep_concept(c, n, f);
        }
        n.parts_done = at + 1;
        commit();
    }
    step(c, n, "Linking concepts", 0.85);
    link_note(c, n);
}

impl work(c: Course, n: Note) {
    try {
        if n.text == "" or n.parts_done == 0 {
            step(c, n, "Opening the file", 0.05);
            text = read_source(c, n).replace("\x00", "").strip();
            if text == "" {
                fail(
                    n,
                    "No readable writing was found here. Try a sharper photo in better light."
                        if n.kind == "image"
                        else "There is no readable text in this file.",
                );
                return;
            }
            n.text = text;
        }
        turn = turns.setdefault(jid(c), threading.Lock());
        step(
            c, n, "Waiting for another note to finish" if turn.locked() else "Finding concepts", 0.3
        );
        with turn {
            learn(c, n);
        }
        n.status = NoteStatus.READY;
        step(c, n, "", 1.0);
    } except Stopped {
        print("reading: stopped, its course was deleted");
    } except PdfProblem as e {
        fail(n, str(e));
    } except ByError as e {
        fail(n, trouble(e));
    } except Exception as e {
        print("reading:", type(e).__name__, e);
        fail(n, "Something went wrong while reading this note.");
    } finally {
        running.discard(jid(n));
    }
}

impl start_reading(c: Course, n: Note) {
    if is_running(n) {
        return;
    }
    running.add(jid(n));
    n.status = NoteStatus.WORKING;
    n.error = "";
    n.stage = "Waiting to start";
    n.progress = 0.0;
    commit();
    threading.Thread(target=work, args=(c, n), daemon=True).start();
}

impl read_scan(c: Course, n: Note, data: bytes) -> str {
    parts = pdf_parts(data, 3);
    read: list[str] = [];
    for (i, part) in enumerate(parts) {
        step(
            c, n, f"Reading scanned pages, part {i + 1} of {len(parts)}", 0.1 + 0.2 * i / len(parts)
        );
        read.append(transcribe(File(part, "application/pdf")).text);
    }
    return "\n\n".join(read);
}

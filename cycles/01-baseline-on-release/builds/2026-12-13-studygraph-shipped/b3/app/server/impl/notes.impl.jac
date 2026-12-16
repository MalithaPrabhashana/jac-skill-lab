impl claim(course_id: str, note_id: str) -> bool {
    with gate {
        if course_id in at_work {
            return False;
        }
        at_work[course_id] = note_id;
        return True;
    }
}

impl release(course_id: str) {
    with gate {
        at_work.pop(course_id, None);
    }
}

impl reading(course_id: str) -> str {
    return at_work.get(course_id, "");
}

impl note_card(n: Note) -> NoteCard {
    return NoteCard(
        id=jid(n),
        title=n.title,
        status=n.status,
        problem=n.problem,
        concepts=len([n ->:Mentions:->]),
        added=n.added,
        file=n.file,
    );
}

impl add_note(course_id: str, title: str, file: File) -> NoteCard {
    course = my_course(course_id);
    if file.size == 0 {
        raise RemoteRejected(detail="That file is empty.");
    }
    note = Note(
        title=" ".join(title.split())[:120] or "Untitled notes", file=file, added=time.time()
    );
    course +>:HasNote:+> note;
    return note_card(note);
}

impl list_notes(course_id: str) -> list[NoteCard] {
    return [note_card(n) for n in [my_course(course_id) ->:HasNote:->]];
}

impl open_note(course_id: str, note_id: str) -> NoteText {
    n = note_in(my_course(course_id), note_id);
    return NoteText(title=n.title, text=n.text, file=n.file);
}

impl delete_note(course_id: str, note_id: str) {
    note = note_in(my_course(course_id), note_id);
    if reading(course_id) == note_id {
        raise RemoteRejected(detail="This note is still being read. Delete it once that's done.");
    }
    forget_note(note);
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    course = my_course(course_id);
    note_in(course, note_id);
    while not claim(course_id, note_id) {
        yield Progress(
            note_id=note_id, stage=Stage.QUEUED, detail="Waiting for another note to finish"
        );
        time.sleep(1.0);
    }
    try {
        note = note_in(course, note_id);
        if note.status != NoteStatus.READY {
            for step in study(course, note) {
                yield step;
            }
        }
        yield Progress(note_id=note_id, stage=Stage.DONE, share=1.0);
    } except ByError as e {
        note.status = NoteStatus.FAILED;
        note.problem = excuse(e);
        commit();
        yield Progress(note_id=note_id, stage=Stage.FAILED, detail=note.problem);
    } finally {
        release(course_id);
    }
}

impl study(course: Course, note: Note) -> Iterator[Progress] {
    id = jid(note);
    note.problem = "";
    yield Progress(note_id=id, stage=Stage.READING, detail="Reading your notes", share=0.05);
    if not note.text {
        if note.file.ctype.startswith("text/") {
            note.text = note.file.read().decode("utf-8", errors="replace").strip();
        } else {
            for step in read_pages(note) {
                yield step;
            }
        }
        if not note.text {
            raise ByError(UNREADABLE);
        }
        commit();
    }
    parts = pieces(note.text, PART);
    while note.parts_done < len(parts) {
        n = note.parts_done;
        where = f" (part {n + 1} of {len(parts)})" if len(parts) > 1 else "";
        yield Progress(
            note_id=id,
            stage=Stage.CONCEPTS,
            detail="Finding the key concepts" + where,
            share=0.4 + 0.4 * n / len(parts),
        );
        known = [c.name for c in [course ->:HasConcept:->]];
        for f in find_concepts(parts[n], known) {
            if keys(f.name) {
                merge(course, note, f.name, f.definition, f.difficulty, f.passage, f.same_as);
            }
        }
        note.parts_done = n + 1;
        commit();
    }
    yield Progress(
        note_id=id, stage=Stage.LINKS, detail="Linking the concepts together", share=0.85
    );
    weave(course, note);
    note.status = NoteStatus.READY;
    commit();
}

impl read_pages(note: Note) -> Iterator[Progress] {
    written = "";
    shown = 0;
    for turn in range(ROUNDS) {
        cut = False;
        for event in transcribe(note.file, written[-1500:]) {
            if event.kind == ByEventKind.TEXT {
                written += event.text;
                if len(written) - shown > 300 {
                    shown = len(written);
                    yield Progress(
                        note_id=jid(note),
                        stage=Stage.READING,
                        detail=f"Read {len(written.split())} words so far",
                        share=0.05 + 0.35 * shown / (shown + 6000.0),
                    );
                }
            } elif event.kind == ByEventKind.DONE {
                cut = event.ended == ByEnd.CUT;
            }
        }
        if not cut {
            break;
        }
        if turn == ROUNDS - 1 {
            note.problem = "This file is very long, so only its first part was read. Split it to "
                "add the rest.";
        }
    }
    note.text = "" if NOTHING in written[:80] else written.strip();
}

impl weave(course: Course, note: Note) {
    fresh = [c for c in [note ->:Mentions:->]];
    rest = [c for c in [course ->:HasConcept:->] if c not in fresh];
    asked = (fresh + rest)[:200];
    if len(asked) < 2 {
        return;
    }
    names = {c.name: c for c in asked};
    for r in relate(
        [Brief(name=c.name, definition=c.definition) for c in asked], [c.name for c in fresh]
    ) {
        if r.source in names and r.target in names {
            link(names[r.source], names[r.target], r.kind);
        }
    }
}

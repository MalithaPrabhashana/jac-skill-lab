impl note_card(note: Note) -> NoteCard {
    busy = note.stage not in [Stage.READY, Stage.FAILED];
    stopped = busy and jid(note) not in working;
    return NoteCard(
        id=jid(note),
        title=note.title,
        file=note.file,
        stage=Stage.FAILED if stopped else note.stage,
        progress=note.progress,
        added=note.added,
        concepts=len([note ->:Mentions:->]),
        error=INTERRUPTED if stopped else note.error,
    );
}

impl note_cards(course: Course) -> list[NoteCard] {
    return [note_card(note) for note in reversed([course ->:HasNote:->])];
}

impl advance(note: Note, stage: Stage, progress: float) {
    note.stage = stage;
    note.progress = progress;
    commit();
}

impl study(course: Course, note: Note) {
    try {
        if note.text == "" {
            advance(note, Stage.READING, 0.05);
            written = read_note_file(note.file);
            if len(written) > MOST_TEXT {
                raise UnreadableNote(
                    "This note is too long to read in one go. Split it by lecture or chapter and "
                    "upload the parts.",
                );
            }
            note.text = written;
        }
        advance(note, Stage.WAITING, 0.3);
        with course_lock(course) {
            map_note(course, note);
        }
        advance(note, Stage.READY, 1.0);
    } except UnreadableNote as e {
        fail(note, str(e));
    } except ByError as e {
        fail(note, explain_ai_error(e));
    } except Exception as e {
        print("study:", type(e).__name__, e, file=sys.stderr);
        fail(note, "Something went wrong while reading this note. Try again.");
    } finally {
        working.discard(jid(note));
    }
}

impl course_lock(course: Course) -> threading.Lock {
    return course_locks.setdefault(jid(course), threading.Lock());
}

impl map_note(course: Course, note: Note) {
    parts = split_text(note.text, 12000);
    focus: list[str] = [];
    for (n, part) in enumerate(parts) {
        advance(note, Stage.EXTRACTING, 0.3 + 0.5 * n / len(parts));
        found = extract_concepts(note.title, part, known_concepts(course));
        if course not in my_courses() {
            return;
        }
        for f in found {
            concept = merge_concept(course, note, f);
            if concept is not None and concept.name not in focus {
                focus.append(concept.name);
            }
        }
    }
    if focus and len(concepts_of(course)) > 1 {
        advance(note, Stage.LINKING, 0.85);
        found_links = link_concepts(known_concepts(course), focus, linked_pairs(course));
        if course in my_courses() {
            apply_links(course, found_links);
        }
    }
}

impl fail(note: Note, why: str) {
    note.stage = Stage.FAILED;
    note.error = why;
    commit();
}

impl begin(course: Course, note: Note) {
    if jid(note) in working {
        return;
    }
    working.add(jid(note));
    note.stage = Stage.WAITING;
    note.progress = 0.0;
    note.error = "";
    commit();
    flow study(course, note);
}

impl list_notes(course_id: str) -> list[NoteCard] {
    return note_cards(my_course(course_id));
}

impl add_note(course_id: str, title: str, file: File) -> NoteCard {
    course = my_course(course_id);
    note = Note(title=required(title, "A note's title", 200), file=file, added=time.time());
    course +>:HasNote:+> note;
    begin(course, note);
    return note_card(note);
}

impl retry_note(course_id: str, note_id: str) -> NoteCard {
    course = my_course(course_id);
    note = note_in(course, note_id);
    begin(course, note);
    return note_card(note);
}

impl watch_notes(course_id: str) -> Iterator[list[NoteCard]] {
    course = my_course(course_id);
    shown: list[tuple[str, Stage, float]] = [];
    forever {
        cards = note_cards(course);
        now = [(c.id, c.stage, c.progress) for c in cards];
        if now != shown {
            shown = now;
            yield cards;
        }
        if all([c.stage in [Stage.READY, Stage.FAILED] for c in cards]) {
            return;
        }
        time.sleep(0.4);
    }
}

impl open_note(course_id: str, note_id: str) -> NotePage {
    note = note_in(my_course(course_id), note_id);
    return NotePage(title=note.title, text=note.text, file=note.file);
}

impl delete_note(course_id: str, note_id: str) {
    course = my_course(course_id);
    note = note_in(course, note_id);
    if jid(note) in working {
        raise RemoteRejected(
            detail="This note is still being read. Wait for it to finish, then delete it."
        );
    }
    forget_note(note);
}

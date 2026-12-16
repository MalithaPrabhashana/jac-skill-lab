impl use_desk(course_id: str, onChange: Callable[[], Coroutine[any, any, None]]) -> Desk {
    has notes: list[NoteCard] | None = None;
    has steps: dict[str, Progress] = {};
    has sending: str = "";
    has problems: list[str] = [];
    has load_problem: str = "";
    has running: Ref[bool] = Ref(False);
    has queue: Ref[list[str]] = Ref(None);
    has known: Ref[dict[str, Progress]] = Ref(None);

    async def load {
        load_problem = "";
        try {
            fresh: list[NoteCard] = await list_notes(course_id);
            notes = fresh;
            await work([n.id for n in fresh if n.status == NoteStatus.UNREAD]);
        } except RemoteError as e {
            load_problem = said(e);
        }
    }

    def mark_steps(fresh: list[Progress]) {
        all: dict[str, Progress] = {**(known.current or {}), **{p.note_id: p for p in fresh}};
        known.current = all;
        steps = all;
    }

    async def work(ids: list[str]) {
        mark_steps([
            Progress(note_id=id, stage=Stage.QUEUED, detail="Waiting its turn")
            for id in ids
        ]);
        queue.current = (queue.current or []) + ids;
        if running.current {
            return;
        }
        running.current = True;
        while queue.current {
            waiting: list[str] = queue.current or [];
            id = waiting[0];
            queue.current = waiting[1:];
            try {
                async for step in process_note(course_id, id) {
                    p: Progress = step;
                    mark_steps([p]);
                }
            } except RemoteError as e {
                mark_steps([Progress(note_id=id, stage=Stage.FAILED, detail=said(e))]);
            }
            try {
                notes = await list_notes(course_id);
                await onChange();
            } except RemoteError as e {
                print(e.detail);
            }
        }
        running.current = False;
    }

    async def add(picks: list[Pick], refused: list[str]) {
        wrong = list(refused);
        problems = wrong;
        made: list[str] = [];
        shown: list[NoteCard] = list(notes or []);
        for pick in picks {
            sending = pick.title;
            try {
                card: NoteCard = await add_note(course_id, pick.title, pick.file);
                shown = shown + [card];
                notes = shown;
                made.append(card.id);
            } except RemoteError as e {
                wrong = wrong + [f"{pick.title}: {said(e)}"];
                problems = wrong;
            }
        }
        sending = "";
        await work(made);
    }

    async def retry(id: str) {
        await work([id]);
    }

    async def drop(id: str) {
        await delete_note(course_id, id);
        notes = await list_notes(course_id);
        await onChange();
    }

    async can with entry {
        await load();
    }

    return Desk(
        notes=notes,
        steps=steps,
        sending=sending,
        problems=problems,
        load_problem=load_problem,
        load=load,
        add=add,
        retry=retry,
        drop=drop,
    );
}

impl NotesTab(desk: Desk, onOpen: Callable[[str], None]) -> JsxElement {
    has over: bool = False;
    has pasting: bool = False;
    has doomed: NoteCard | None = None;
    has picker: Ref[any] = Ref(None);

    async def take(files: any) {
        picks: list[Pick] = [];
        refused: list[str] = [];
        for i in range(int(files.length)) {
            f: any = files.item(i);
            name: str = f.name;
            ending = name.split(".")[-1].lower() if "." in name else "";
            if ending not in TYPES {
                refused.append(f"{name}: use a PDF, text, PNG, JPEG, WebP or GIF file.");
            } elif f.size > LARGEST {
                refused.append(f"{name}: files can be up to 20 MB.");
            } elif f.size == 0 {
                refused.append(f"{name}: this file is empty.");
            } else {
                picks.append(
                    Pick(
                        title=name[:len(name) - len(ending) - 1] or name,
                        file=File(f, TYPES[ending]),
                    ),
                );
            }
        }
        await desk.add(picks, refused);
    }

    async def picked(e: any) {
        field: any = e.target;
        await take(field.files);
        field.value = "";
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        await take(e.dataTransfer.files);
    }

    async def drop_doomed {
        if doomed is not None {
            await desk.drop(doomed.id);
            doomed = None;
        }
    }

    if desk.load_problem and desk.notes is None {
        return <Problem text={desk.load_problem} onRetry={desk.load} />;
    }
    if desk.notes is None {
        return <Busy label="Loading notes" />;
    }
    return <div className="stack">
        <div
            className={"drop over" if over else "drop"}
            onDrop={dropped}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda { over = False; }}
        >
            {<>
                <h2>Upload your first notes to get started</h2>
                <p>StudyGraph reads them, finds the key concepts and links them into a map.</p>
            </>
                if not desk.notes
                else None}
            <div className="actions">
                <button
                    type="button"
                    className="button"
                    onClick={lambda { picker.current.click() }}
                ><Icon name="upload" />Upload notes</button>
                <button
                    type="button"
                    className="button plain"
                    onClick={lambda { pasting = True; }}
                >Paste text</button>
            </div>
            <p
                className="hint"
            >Drop files here too: PDF, text, or photos of handwriting or a whiteboard, up to 20 MB each.</p>
            <input
                ref={picker}
                type="file"
                multiple
                hidden
                accept={",".join(["." + k for k in TYPES])}
                onChange={picked}
            />
        </div>
        {<Busy label={f"Uploading {desk.sending}"} /> if desk.sending else None}
        {[<Problem key={p} text={p} /> for p in desk.problems]}
        <ul className="rows">
            {[
                <NoteRow
                    key={n.id}
                    note={n}
                    step={desk.steps.get(n.id)}
                    onOpen={lambda { onOpen(n.id); }}
                    onRetry={lambda { desk.retry(n.id) }}
                    onDrop={lambda { doomed = n; }}
                />
                for n in reversed(desk.notes)
            ]}
        </ul>
        {<PasteSheet
            onClose={lambda { pasting = False; }}
            onAdd={lambda (p: Pick) { desk.add([p], []) }}
        />
            if pasting
            else None}
        {<Confirm
            title={f"Delete {doomed.title}?"}
            action="Delete note"
            text="Concepts that come only from this note go with it, along with their mastery. Concepts other notes share stay."
            onYes={drop_doomed}
            onClose={lambda { doomed = None; }}
        />
            if doomed is not None
            else None}
    </div>;
}

impl NoteRow(
    note: NoteCard,
    step: Progress | None,
    onOpen: Callable[[], None],
    onRetry: Callable[[], any],
    onDrop: Callable[[], None],
) -> JsxElement {
    going = step is not None and step.stage not in [Stage.DONE, Stage.FAILED];
    failed = not going and note.status == NoteStatus.FAILED
        or (step is not None and step.stage == Stage.FAILED);
    why = step.detail if step is not None and step.stage == Stage.FAILED else note.problem;

    return <li className="row">
        <Icon name="file" />
        <div className="row-main">
            <button type="button" className="row-title" onClick={onOpen}>{note.title}</button>
            {
                if going and step is not None {
                    <div
                        className="progress"
                        role="progressbar"
                        aria-label={f"Reading {note.title}"}
                        aria-valuenow={round(step.share * 100)}
                        aria-valuemin={0}
                        aria-valuemax={100}
                    ><span style={{"width": percent(step.share)}} /></div>
                    <p className="hint" role="status">{step.detail}</p>
                } elif failed {
                    <Problem text={why} onRetry={onRetry} />
                } elif note.status == NoteStatus.UNREAD {
                    <p className="hint">Waiting to be read</p>
                } else {
                    <p className="hint">
                        {f"{plural(note.concepts, 'concept')}, added {date_of(note.added)}"}
                    </p>
                    if note.problem {
                        <p className="hint">{note.problem}</p>
                    }
                }
            }
        </div>
        {<button
            type="button"
            className="quiet"
            aria-label={f"Delete {note.title}"}
            onClick={onDrop}
        ><Icon name="trash" /></button>
            if not going
            else None}
    </li>;
}

impl PasteSheet(onAdd: Callable[[Pick], any], onClose: Callable[[], None]) -> JsxElement {
    has title: str = "";
    has text: str = "";

    async def save(e: any) {
        e.preventDefault();
        onAdd(
            Pick(title=title.strip() or "Pasted notes", file=File(new(Blob, [text]), "text/plain"))
        );
        onClose();
    }

    return <Sheet title="Paste notes" onClose={onClose}>
        <form className="stack" onSubmit={save}>
            <label>Title<input
                    value={title}
                    maxLength={120}
                    placeholder="Lecture 5"
                    onInput={lambda (e: any) { title = e.target.value; }}
                /></label>
            <label>Notes<textarea
                    rows={10}
                    required
                    value={text}
                    onInput={lambda (e: any) { text = e.target.value; }}
                /></label>
            <div className="actions">
                <button
                    type="submit"
                    className="button"
                    disabled={not text.strip()}
                >Add notes</button>
            </div>
        </form>
    </Sheet>;
}

impl NoteSheet(course_id: str, note_id: str, onClose: Callable[[], None]) -> JsxElement {
    has note: NoteText | None = None;
    has problem: str = "";

    async def load {
        problem = "";
        try {
            note = await open_note(course_id, note_id);
        } except RemoteError as e {
            problem = said(e);
        }
    }

    async can with entry {
        await load();
    }

    return <Sheet title={note.title if note is not None else "Note"} onClose={onClose} wide={True}>
        {
            if problem {
                <Problem text={problem} onRetry={load} />
            } elif note is None {
                <Busy label="Opening note" />
            } else {
                <p>
                    <a
                        href={note.file.url()}
                        target="_blank"
                        rel="noreferrer"
                    >Open the original file</a>
                </p>
                if note.file.ctype.startswith("image/") {
                    <img
                        className="note-image"
                        src={note.file.url()}
                        alt={f"The uploaded image of {note.title}"}
                    />
                }
                <div className="note-text">{note.text or "This note hasn't been read yet."}</div>
            }
        }
    </Sheet>;
}

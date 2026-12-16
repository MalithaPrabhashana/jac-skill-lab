impl settled(note: NoteCard) -> bool {
    return note.stage == Stage.READY or note.stage == Stage.FAILED;
}

impl NotesTab(course_id: str) -> JsxElement {
    has notes: list[NoteCard] | None = None;
    has uploads: list[Upload] = [];
    has problem: str = "";
    has over: bool = False;
    has reading: NoteCard | None = None;
    has deleting: NoteCard | None = None;
    has following: Ref[bool] = Ref(False);
    has made: Ref[int] = Ref(0);

    async def load {
        problem = "";
        try {
            fresh: list[NoteCard] = await list_notes(course_id);
            notes = fresh;
            if not all([settled(n) for n in fresh]) {
                await follow();
            }
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async def follow {
        if following.current {
            return;
        }
        following.current = True;
        try {
            going = True;
            while going {
                async for cards in watch_notes(course_id) {
                    notes = cards;
                }
                fresh: list[NoteCard] = await list_notes(course_id);
                notes = fresh;
                going = not all([settled(n) for n in fresh]);
            }
        } except RemoteError as e {
            problem = told(e);
        } finally {
            courses_changed();
            following.current = False;
        }
    }

    async def send(source: any, up: Upload) {
        name = up.name;
        kind = TYPES.get(name.split(".")[-1].lower(), "");
        wrong = "";
        if kind == "" {
            wrong = "This file type can't be read. Use PDF, TXT, MD, PNG, JPG, WEBP or GIF.";
        } elif source.size > 20000000 {
            wrong = "This file is over 20 MB. Split it or save a smaller copy.";
        } elif source.size == 0 {
            wrong = "This file is empty.";
        }
        if wrong == "" {
            try {
                await add_note(course_id, ".".join(name.split(".")[:-1])[:200], File(source, kind));
            } except RemoteError as e {
                wrong = told(e);
            }
        }
        if wrong == "" {
            uploads = [u for u in uploads if u.key != up.key];
            notes = await list_notes(course_id);
            await follow();
        } else {
            uploads = [
                (Upload(key=u.key, name=u.name, error=wrong) if u.key == up.key else u)
                for u in uploads
            ];
        }
    }

    def take(files: any) {
        added: list[Upload] = [];
        for i in range(files.length) {
            source: any = files[i];
            made.current = (made.current or 0) + 1;
            up = Upload(key=made.current or 0, name=source.name);
            added.append(up);
            asyncio.create_task(send(source, up));
        }
        uploads = uploads + added;
    }

    def dropped(e: any) {
        e.preventDefault();
        over = False;
        take(e.dataTransfer.files);
    }

    def hovering(e: any) {
        e.preventDefault();
        over = True;
    }

    def picked(e: any) {
        take(e.target.files);
        e.target.value = "";
    }

    async def again(note: NoteCard) {
        try {
            await retry_note(course_id, note.id);
            notes = await list_notes(course_id);
            await follow();
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async def drop {
        if deleting is not None {
            await delete_note(course_id, deleting.id);
            deleting = None;
            courses_changed();
            await load();
        }
    }

    async can with entry {
        await load();
    }

    return <section className="tab-body">
        <label
            className={"dropzone" + (" over" if over else "") + (" first" if notes == [] else "")}
            onDrop={dropped}
            onDragOver={hovering}
            onDragLeave={lambda { over = False; }}
        >
            <input
                type="file"
                multiple
                accept=".pdf,.txt,.md,.png,.jpg,.jpeg,.webp,.gif"
                onChange={picked}
            />
            <Icon name="upload" />
            <strong>
                {"Upload your first notes to get started" if notes == [] else "Upload notes"}
            </strong>
            <span
            >Drop files here or choose them. PDF, text, or a photo of handwriting or a whiteboard, up to 20 MB.</span>
        </label>
        {[
            <div className="note-row" key={u.key}>
                <span className="note-kind"><Icon name="upload" /></span>
                <div className="note-main">
                    <strong>{u.name}</strong>
                    {<Busy label="Uploading" /> if u.error == "" else <Problem message={u.error} />}
                </div>
                {(
                    <button
                        className="quiet square"
                        aria-label={f"Dismiss {u.name}"}
                        onClick={lambda { uploads = [x for x in uploads if x.key != u.key]; }}
                    ><Icon name="close" /></button>
                        if u.error != ""
                        else None
                )}
            </div>
            for u in uploads
        ]}
        {<Problem message={problem} onRetry={load} /> if problem != "" else None}
        {<Busy label="Loading your notes" /> if notes is None and problem == "" else None}
        {[
            <NoteRow
                key={n.id}
                note={n}
                onOpen={lambda { reading = n; }}
                onRetry={lambda { again(n) }}
                onDelete={lambda { deleting = n; }}
            />
            for n in notes or []
        ]}
        {(
            <NoteReader
                course_id={course_id}
                note_id={reading.id}
                title={reading.title}
                onClose={lambda { reading = None; }}
            />
                if reading is not None
                else None
        )}
        {(
            <Confirm
                title={f"Delete {deleting.title}?"}
                text="Concepts that only this note mentions go with it, along with their mastery."
                action="Delete note"
                onConfirm={drop}
                onClose={lambda { deleting = None; }}
            />
                if deleting is not None
                else None
        )}
    </section>;
}

impl NoteRow(
    note: NoteCard,
    onOpen: Callable[[], any],
    onRetry: Callable[[], any],
    onDelete: Callable[[], any],
) -> JsxElement {
    ready = note.stage == Stage.READY;
    failed = note.stage == Stage.FAILED;
    made = count(note.concepts, "concept", "concepts");

    return <article className="note-row">
        <span className="note-kind">
            <Icon name={"image" if note.file.ctype.startswith("image/") else "notes"} />
        </span>
        <div className="note-main">
            {(
                <button className="note-title" onClick={onOpen}>{note.title}</button>
                    if ready
                    else <strong>{note.title}</strong>
            )}
            {<p className="hint">{f"{made} · added {day(note.added)}"}</p> if ready else None}
            {<Problem message={note.error} onRetry={onRetry} /> if failed else None}
            {(
                <div className="note-progress">
                    <progress
                        value={note.progress}
                        max={1}
                        aria-label={f"Progress of {note.title}"}
                    />
                    <span role="status">{STAGES[note.stage.name]}</span>
                </div>
                    if not ready and not failed
                    else None
            )}
        </div>
        {(
            <button className="quiet square" aria-label={f"Delete {note.title}"} onClick={onDelete}>
                <Icon name="trash" />
            </button>
                if ready or failed
                else None
        )}
    </article>;
}

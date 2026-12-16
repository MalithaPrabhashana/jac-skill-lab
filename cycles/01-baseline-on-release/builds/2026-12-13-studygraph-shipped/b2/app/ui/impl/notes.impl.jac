impl NotesTab(course: str) -> JsxElement {
    has notes: list[NoteView] | None = None;
    has error: str = "";
    has problems: list[str] = [];
    has sending: int = 0;
    has over: bool = False;
    has writing: bool = False;
    has opened: str = "";
    has timer: Ref[any] = Ref(None);
    has picker: Ref[any] = Ref(None);

    async def load {
        try {
            notes = await list_notes(course);
            error = "";
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with [course] entry {
        await load();
    }

    can with [notes] entry {
        if notes is not None and len([n for n in notes if n.status == NoteStatus.WORKING]) > 0 {
            timer.current = setTimeout(lambda { asyncio.create_task(load()); }, 1200);
        } else {
            courses_changed();
        }
    }

    can with [notes] exit {
        clearTimeout(timer.current);
    }

    async def send(files: list[any]) {
        problems = [];
        failed: list[str] = [];
        for f in files {
            name = str(f.name);
            kind = KINDS.get(name.rsplit(".", 1)[-1].lower(), "");
            if kind == "" {
                failed = failed + [
                    f"{name}: StudyGraph reads PDF, text, Markdown, PNG, JPEG, WebP and GIF files.",
                ];
                continue;
            }
            if f.size > MOST_BYTES {
                failed = failed + [f"{name}: files can be up to 20 MB."];
                continue;
            }
            if f.size == 0 {
                failed = failed + [f"{name}: this file is empty."];
                continue;
            }
            sending = sending + 1;
            try {
                await add_file_note(course, name.rsplit(".", 1)[0] or name, File(f, kind));
            } except RemoteError as e {
                why = "this file is damaged, or is not the type its name says."
                    if "its bytes are not" in e.detail
                    else said(e);
                failed = failed + [f"{name}: {why}"];
            }
            sending = sending - 1;
            await load();
        }
        problems = failed;
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        files: list[any] = Array.from(e.dataTransfer.files);
        await send(files);
    }

    async def picked(e: any) {
        files: list[any] = Array.from(e.target.files);
        e.target.value = "";
        await send(files);
    }

    async def again(id: str) {
        try {
            await retry_note(course, id);
        } except RemoteError as e {
            problems = [said(e)];
        }
        await load();
    }

    async def drop_note(n: NoteView) {
        if not window.confirm(f"Delete “{n.title}”? Concepts found only in this note go with it.") {
            return;
        }
        try {
            await delete_note(course, n.id);
        } except RemoteError as e {
            problems = [said(e)];
        }
        await load();
    }

    if notes is None {
        return <Problem text={error} again={load} />
            if error != ""
            else <Spinner label="Opening your notes" />;
    }

    return <div className="stack">
        <div
            className={"drop" + (" over" if over else "")}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda { over = False; }}
            onDrop={dropped}
        >
            <Icon name="upload" />
            <div>
                <strong>
                    {"Upload your first notes to get started"
                        if len(notes) == 0
                        else "Add more notes"}
                </strong>
                <p
                >Drop files here: PDF, text, or photos of handwriting or a whiteboard. Up to 20 MB each.</p>
            </div>
            <div className="row">
                <button
                    className="btn primary"
                    onClick={lambda { picker.current.click(); }}
                >Choose files</button>
                <button className="btn" onClick={lambda { writing = True; }}>Paste text</button>
            </div>
            <input
                ref={picker}
                type="file"
                multiple
                hidden
                aria-label="Note files"
                accept=".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif"
                onChange={picked}
            />
        </div>
        {<Spinner label="Uploading" /> if sending > 0 else None}
        {[<Problem key={p} text={p} /> for p in problems]}
        {<Problem text={error} again={load} /> if error != "" else None}
        <ul className="notes">
            {[
                <NoteRow
                    key={n.id}
                    note={n}
                    on_open={lambda { opened = n.id; }}
                    on_retry={lambda { again(n.id) }}
                    on_delete={lambda { drop_note(n) }}
                />
                for n in notes
            ]}
        </ul>
        {<WriteNote course={course} on_close={lambda { writing = False; }} on_added={load} />
            if writing
            else None}
        {<NoteDialog course={course} id={opened} on_close={lambda { opened = ""; }} />
            if opened != ""
            else None}
    </div>;
}

impl NoteRow(note: NoteView, on_open: any, on_retry: any, on_delete: any) -> JsxElement {
    working = note.status == NoteStatus.WORKING;
    failed = note.status == NoteStatus.FAILED;
    return <li className="note card">
        <span className="note-icon">
            <Icon name={"image" if note.kind == "image" else "note"} />
        </span>
        <div className="note-main">
            <button className="note-title" onClick={on_open} disabled={working}>
                {note.title}
            </button>
            {<p className="hint">
                {f"{note.concepts} {'concept' if note.concepts == 1 else 'concepts'} · "
                    f"{day_text(note.created)}"}
            </p>
                if note.status == NoteStatus.READY
                else None}
            {<div className="progress-wrap">
                <div
                    className="progress"
                    role="progressbar"
                    aria-label={f"Reading {note.title}"}
                    aria-valuemin={0}
                    aria-valuemax={100}
                    aria-valuenow={round(note.progress * 100)}
                ><span style={{"width": percent(note.progress)}} /></div>
                <p className="hint">{note.stage}</p>
            </div>
                if working
                else None}
            {<Problem text={note.error} again={on_retry} /> if failed else None}
        </div>
        {<button className="icon-btn" aria-label={f"Delete {note.title}"} onClick={on_delete}>
            <Icon name="trash" />
        </button>
            if not working
            else None}
    </li>;
}

impl WriteNote(
    course: str, on_close: Callable[[], None], on_added: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    has title: str = "";
    has text: str = "";
    has busy: bool = False;
    has error: str = "";

    async def save(e: any) {
        e.preventDefault();
        busy = True;
        error = "";
        try {
            await add_text_note(course, title, text);
            on_close();
            await on_added();
        } except RemoteError as err {
            error = said(err);
            busy = False;
        }
    }

    return <Dialog title="Paste notes" on_close={on_close}>
        <form className="stack" onSubmit={save}>
            <label>Title<input
                    value={title}
                    placeholder="Lecture 3: Cell membranes"
                    onInput={lambda (e: any) { title = e.target.value; }}
                /></label>
            <label>Notes<textarea
                    rows={12}
                    value={text}
                    onInput={lambda (e: any) { text = e.target.value; }}
                /></label>
            {<Problem text={error} /> if error != "" else None}
            <div className="row end">
                <button className="btn primary" type="submit" disabled={busy}>
                    {"Saving…" if busy else "Add note"}
                </button>
            </div>
        </form>
    </Dialog>;
}

impl NoteDialog(course: str, id: str, on_close: Callable[[], None]) -> JsxElement {
    has detail: NoteDetail | None = None;
    has error: str = "";

    async def load {
        error = "";
        try {
            detail = await read_note(course, id);
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with [id] entry {
        await load();
    }

    if detail is None {
        return <Dialog title="Note" on_close={on_close}>
            {<Problem text={error} again={load} /> if error != "" else <Spinner />}
        </Dialog>;
    }
    file = detail.note.file;
    return <Dialog title={detail.note.title} on_close={on_close}>
        {<a
            className="link"
            href={file.url()}
            target="_blank"
            rel="noreferrer"
        >Open the original file</a>
            if file is not None
            else None}
        {<img className="note-photo" src={file.url()} alt={f"Photo of {detail.note.title}"} />
            if file is not None and detail.note.kind == "image"
            else None}
        {<div className="note-text">{detail.text}</div>
            if detail.text != ""
            else <p className="hint">No text has been read from this note yet.</p>}
    </Dialog>;
}

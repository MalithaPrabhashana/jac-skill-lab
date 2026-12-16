impl NotesTab(course_id: str, on_change: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has mode: str = "file";
    has title: str = "";
    has text: str = "";
    has picked: any = None;
    has picked_name: str = "";
    has over: bool = False;
    has sending: bool = False;
    has send_error: str = "";
    has open_id: str = "";
    has watching: Ref[any] = Ref(None);
    has picker: Ref[any] = Ref(None);

    async def load {
        try {
            got = await list_notes(course_id);
            notes = got;
            error = "";
            for n in got {
                if n.status == "processing" {
                    asyncio.create_task(watch(n.id));
                }
            }
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def watch(note_id: str) {
        if watching.current is None {
            fresh: dict[str, bool] = {};
            watching.current = fresh;
        }
        seen: any = watching.current;
        if seen.get(note_id, False) {
            return;
        }
        seen[note_id] = True;
        try {
            async for p in watch_note(course_id, note_id) {
                step: Progress = p;
                got = await list_notes(course_id);
                notes = got;
            }
        } except RemoteError as e {
            print("watch stopped", e.detail);
        }
        seen[note_id] = False;
        got = await list_notes(course_id);
        notes = got;
        courses_changed();
        await on_change();
    }

    def choose(f: any) {
        if f is None {
            return;
        }
        allowed = [
            "application/pdf",
            "text/plain",
            "text/markdown",
            "image/png",
            "image/jpeg",
            "image/webp",
            "image/gif",
        ];
        name: str = f.name;
        kind: str = f.type;
        if kind == "" and (name.endswith(".md") or name.endswith(".txt")) {
            kind = "text/plain";
        }
        if kind not in allowed {
            send_error = "That file type isn't supported. Upload a PDF, a .txt/.md file, or a "
                "photo (PNG, JPEG, WebP).";
            return;
        }
        if f.size > 25000000 {
            send_error = "That file is larger than 25 MB.";
            return;
        }
        send_error = "";
        picked = f;
        picked_name = name;
        if title.strip() == "" and not kind.startswith("image/") {
            stem = name.rsplit(".", 1)[0] if "." in name else name;
            title = stem.replace("_", " ").replace("-", " ");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        sending = True;
        send_error = "";
        try {
            made: NoteInfo | None = None;
            if mode == "text" {
                made = await add_text_note(course_id, title, text);
            } else {
                if picked is None {
                    send_error = "Choose a file first.";
                    sending = False;
                    return;
                }
                kind: str = picked.type;
                if kind == "" {
                    kind = "text/plain";
                }
                made = await upload_note(course_id, title, File(picked, kind));
            }
            title = "";
            text = "";
            picked = None;
            picked_name = "";
            got = await list_notes(course_id);
            notes = got;
            courses_changed();
            if made is not None {
                asyncio.create_task(watch(made.id));
            }
        } except RemoteError as err {
            send_error = err.detail or "The upload failed. Check your connection and try again.";
        }
        sending = False;
    }

    async def retry(note_id: str) {
        try {
            await retry_note(course_id, note_id);
            got = await list_notes(course_id);
            notes = got;
            asyncio.create_task(watch(note_id));
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def remove(note_id: str) {
        if not window.confirm(
            "Delete this note? Concepts that only came from it are removed too."
        ) {
            return;
        }
        try {
            await delete_note(course_id, note_id);
            got = await list_notes(course_id);
            notes = got;
            courses_changed();
            await on_change();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    icons = {"pdf": "📕", "text": "📝", "image": "🖼️"};
    can_send = (mode == "text" and len(text.strip()) >= 20)
        or (mode == "file" and picked is not None);

    upload_card = <form className="card stack" onSubmit={submit}>
        <div className="row between">
            <h3 style={{"margin": "0"}}>Add notes</h3>
            <div className="segmented" role="tablist">
                <button
                    type="button"
                    className={"on" if mode == "file" else ""}
                    onClick={lambda { mode = "file"; }}
                >Upload file</button>
                <button
                    type="button"
                    className={"on" if mode == "text" else ""}
                    onClick={lambda { mode = "text"; }}
                >Paste text</button>
            </div>
        </div>
        <label className="field">Title (optional)<input
                value={title}
                placeholder="e.g. Lecture 3: Photosynthesis"
                onInput={lambda (e: any) { title = e.target.value; }}
            /></label>
        {<label className="field">Notes
            <textarea
                value={text}
                rows={8}
                placeholder="Paste your lecture notes here…"
                onInput={lambda (e: any) { text = e.target.value; }}
            /></label>
            if mode == "text"
            else <div
                className={"drop over" if over else "drop"}
                role="button"
                tabIndex={0}
                onClick={lambda { picker.current.click(); }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" or e.key == " " {
                        picker.current.click();
                    }
                }}
                onDragOver={lambda (e: any) {
                    e.preventDefault();
                    over = True;
                }}
                onDragLeave={lambda { over = False; }}
                onDrop={lambda (e: any) {
                    e.preventDefault();
                    over = False;
                    choose(e.dataTransfer.files[0]);
                }}
            >
                <div style={{"fontSize": "2rem"}} aria-hidden="true">⬆️</div>
                {<b>{picked_name}</b>
                    if picked_name != ""
                    else <b>Drop a file here, or click to choose</b>}
                <div
                    className="muted small"
                >PDF, text (.txt, .md), or a photo of handwritten notes or a whiteboard · up to 25 MB</div>
                <input
                    ref={picker}
                    type="file"
                    className="sr-only"
                    accept=".pdf,.txt,.md,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif"
                    onChange={lambda (e: any) {
                        choose(e.target.files[0]);
                        e.target.value = "";
                    }}
                />
            </div>}
        {<ErrorBox message={send_error} /> if send_error != "" else None}
        <div className="row">
            <button className="btn primary" type="submit" disabled={sending or not can_send}>
                {<><Spinner />Uploading…</> if sending else "Add & process notes"}
            </button>
            <span
                className="muted small"
            >The AI reads your notes, extracts key concepts and links them into your concept map.</span>
        </div>
    </form>;

    list_body = <Loading text="Loading notes…" />;
    if not loading {
        if error != "" {
            list_body = <ErrorBox message={error} on_retry={load} />;
        } elif not notes {
            list_body = <EmptyState
                icon="🗂️"
                title="Upload your first notes to get started"
                text="Add a PDF, paste text, or snap a photo of handwritten notes. StudyGraph will turn them into concepts you can study."
            />;
        } else {
            list_body = <div className="note-list">
                {[
                    <div key={n.id} className="card note-row">
                        <div className="note-icon" aria-hidden="true">{icons.get(n.kind, "📄")}</div>
                        <div className="grow">
                            <div className="note-title">{n.title}</div>
                            {<div className="stack" style={{"gap": "5px", "marginTop": "5px"}}>
                                <div className="row small">
                                    <Spinner />
                                    <span>{n.stage or "Processing"}…</span>
                                    <span className="muted">{n.percent}%</span>
                                </div>
                                <Meter value={n.percent / 100} />
                            </div>
                                if n.status == "processing"
                                else (
                                    <div
                                        className="small"
                                        style={{"color": "var(--danger)", "marginTop": "3px"}}
                                    >⚠️ {n.error or "Processing failed."}</div>
                                        if n.status == "failed"
                                        else <div
                                            className="small muted"
                                        >{n.kind.upper()} · {n.concept_count} concepts · added {fmt_ago(
                                                n.created
                                            )}</div>
                                )}
                        </div>
                        <div className="row">
                            {<button
                                className="btn small"
                                onClick={lambda { retry(n.id) }}
                            >Retry</button>
                                if n.status == "failed"
                                else None}
                            {<button
                                className="btn small"
                                onClick={lambda { open_id = n.id; }}
                            >Open</button>
                                if n.status != "processing"
                                else None}
                            {<button
                                className="btn small ghost danger"
                                onClick={lambda { remove(n.id) }}
                                aria-label={"Delete " + n.title}
                            >🗑</button>
                                if n.status != "processing"
                                else None}
                        </div>
                    </div>
                    for n in notes
                ]}
            </div>;
        }
    }

    return <div className="stack" style={{"gap": "20px"}}>
        {upload_card}
        <div>
            <h3>Your notes <span className="muted small">({len(notes)})</span></h3>
            {list_body}
        </div>
        {<NoteViewer course_id={course_id} note_id={open_id} on_close={lambda { open_id = ""; }} />
            if open_id != ""
            else None}
    </div>;
}

impl NoteViewer(course_id: str, note_id: str, on_close: Callable[[], None]) -> JsxElement {
    has detail: NoteDetail | None = None;
    has error: str = "";

    async def load {
        try {
            got = await get_note(course_id, note_id);
            detail = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        await load();
    }

    if error != "" {
        return <Modal title="Note" on_close={on_close}>
            <ErrorBox message={error} on_retry={load} />
        </Modal>;
    }
    if detail is None {
        return <Modal title="Note" on_close={on_close}><Loading /></Modal>;
    }
    d: NoteDetail = detail;
    src = d.note.source;
    return <Modal title={d.note.title} on_close={on_close}>
        <div className="stack">
            <div className="row small muted">
                <span>{d.note.kind.upper()}</span>
                <span>·</span>
                <span>added {fmt_date(d.note.created)}</span>
                {<a href={src.url()} target="_blank" rel="noreferrer">Open original file ↗</a>
                    if src is not None
                    else None}
            </div>
            {<img
                src={src.url()}
                alt={d.note.title}
                style={{"maxWidth": "100%", "borderRadius": "10px"}}
            />
                if src is not None and d.note.kind == "image"
                else None}
            {<div>
                <h4>Concepts from this note</h4>
                <div className="row">
                    {[<span key={c} className="pill accent">{c}</span> for c in d.concepts]}
                </div>
            </div>
                if d.concepts
                else None}
            <div>
                <h4>{"Transcribed text" if d.note.kind == "image" else "Text"}</h4>
                <div className="note-text">
                    {d.text or "No text has been read from this note yet."}
                </div>
            </div>
        </div>
    </Modal>;
}

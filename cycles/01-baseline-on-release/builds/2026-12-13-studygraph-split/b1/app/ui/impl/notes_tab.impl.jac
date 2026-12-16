impl guess_type(name: str, given: str) -> str {
    low = name.lower();
    if low.endswith(".pdf") {
        return "application/pdf";
    }
    if low.endswith(".md") or low.endswith(".markdown") {
        return "text/markdown";
    }
    if low.endswith(".txt") {
        return "text/plain";
    }
    if low.endswith(".png") {
        return "image/png";
    }
    if low.endswith(".jpg") or low.endswith(".jpeg") {
        return "image/jpeg";
    }
    if low.endswith(".webp") {
        return "image/webp";
    }
    if low.endswith(".gif") {
        return "image/gif";
    }
    if given in [
        "application/pdf",
        "text/plain",
        "text/markdown",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ]
    {
        return given;
    }
    return "";
}

impl title_of(name: str) -> str {
    dot = name.rfind(".");
    base = name[:dot] if dot > 0 else name;
    return base.replace("_", " ").replace("-", " ").strip();
}

impl kind_icon(kind: str) -> str {
    if kind == "pdf" {
        return "📄";
    }
    if kind == "image" {
        return "🖼️";
    }
    return "📝";
}

impl size_text(n: int) -> str {
    if n >= 1000000 {
        return str(round(n / 1000000, 1)) + " MB";
    }
    if n >= 1000 {
        return str(round(n / 1000)) + " KB";
    }
    return str(n) + " B";
}

impl NoteViewer(note: NoteText, onClose: any) -> JsxElement {
    return <div className="modal-back" onClick={onClose}>
        <div className="modal" onClick={lambda (e: any) { e.stopPropagation(); }}>
            <div className="modal-head">
                <span>{kind_icon(note.kind)}</span>
                <h3>{note.title}</h3>
                {<a
                    className="btn small"
                    href={note.file_url}
                    target="_blank"
                    rel="noreferrer"
                >Open original</a>
                    if note.file_url != ""
                    else None}
                <button className="btn ghost icon" aria-label="Close" onClick={onClose}>✕</button>
            </div>
            <div className="modal-body">
                {<img className="note-image" src={note.file_url} alt={note.title} />
                    if note.kind == "image" and note.file_url != ""
                    else None}
                {<div className="detail-sec" style={{"marginTop": "0", "marginBottom": "14px"}}>
                    <h4>Concepts from these notes</h4>
                    <div className="chip-list">
                        {[<span key={k} className="chip">{k}</span> for k in note.concepts]}
                    </div>
                </div>
                    if len(note.concepts) > 0
                    else None}
                {<div className="note-text">{note.text}</div>
                    if note.text != ""
                    else <p className="muted">These notes have not been read yet.</p>}
            </div>
        </div>
    </div>;
}

impl NotesTab(course_id: str) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has progress: dict[str, Progress] = {};
    has live: Ref[dict[str, Progress]] = Ref(None);
    has over: bool = False;
    has uploading: bool = False;
    has upload_note: str = "";
    has upload_errors: list[str] = [];
    has show_paste: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has viewing: NoteText | None = None;
    has view_error: str = "";
    has picker: Ref[any] = Ref(None);
    has poll: Ref[any] = Ref(None);

    async def load {
        try {
            notes = await list_notes(course_id);
            load_error = "";
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        live.current = None;
        progress = {};
        await load();
    }

    can with [notes, progress] entry {
        waiting = False;
        for n in notes {
            if n.active and n.id not in progress {
                waiting = True;
            }
        }
        if waiting {
            poll.current = setTimeout(lambda { asyncio.create_task(load()); }, 3000);
        }
    }

    can with [notes, progress] exit {
        if poll.current is not None {
            clearTimeout(poll.current);
        }
    }

    def set_progress(note_id: str, p: Progress | None) {
        d: dict[str, Progress] = {};
        cur = live.current;
        if cur is not None {
            for (k, v) in cur.items() {
                if k != note_id {
                    d[k] = v;
                }
            }
        }
        if p is not None {
            d[note_id] = p;
        }
        live.current = d;
        progress = d;
    }

    async def run(note_id: str) {
        set_progress(note_id, Progress(stage="starting", message="Starting…", percent=3));
        failed = "";
        try {
            async for item in process_note(note_id) {
                p: Progress = item;
                set_progress(note_id, p);
                if p.error != "" {
                    failed = p.error;
                }
            }
        } except RemoteError as e {
            failed = e.detail;
        }
        set_progress(note_id, None);
        await load();
        notify_courses();
    }

    async def run_all(ids: list[str]) {
        for i in ids {
            await run(i);
        }
    }

    async def upload_files(files: any) {
        count: int = files.length;
        if count == 0 {
            return;
        }
        uploading = True;
        errors: list[str] = [];
        started: list[str] = [];
        for i in range(count) {
            f: any = files[i];
            name: str = f.name;
            ctype = guess_type(name, f.type);
            if ctype == "" {
                errors.append(
                    name
                        + ": this file type isn't supported. Use PDF, TXT, MD, PNG, JPG, WEBP or "
                            "GIF.",
                );
                continue;
            }
            size: int = f.size;
            if size > 20000000 {
                errors.append(name + ": the file is larger than 20 MB.");
                continue;
            }
            upload_note = "Uploading " + name + "…";
            try {
                info = await add_note(course_id, title_of(name), File(f, ctype));
                started.append(info.id);
            } except RemoteError as e {
                errors.append(name + ": " + e.detail);
            }
        }
        upload_errors = errors;
        uploading = False;
        upload_note = "";
        await load();
        notify_courses();
        if len(started) > 0 {
            await run_all(started);
        }
    }

    async def on_pick(e: any) {
        files: any = Array.from(e.target.files);
        e.target.value = "";
        await upload_files(files);
    }

    async def on_drop(e: any) {
        e.preventDefault();
        over = False;
        files: any = Array.from(e.dataTransfer.files);
        await upload_files(files);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        if paste_text.strip() == "" {
            return;
        }
        uploading = True;
        try {
            info = await add_text_note(course_id, paste_title, paste_text);
            paste_title = "";
            paste_text = "";
            show_paste = False;
            uploading = False;
            await load();
            notify_courses();
            await run(info.id);
        } except RemoteError as err {
            upload_errors = [err.detail];
            uploading = False;
        }
    }

    async def open_note(note_id: str) {
        view_error = "";
        try {
            viewing = await get_note(note_id);
        } except RemoteError as e {
            view_error = e.detail;
        }
    }

    async def remove_note(n: NoteInfo) {
        if not window.confirm(
            "Delete \"" + n.title + "\"? Concepts that only came from these notes are removed too."
        ) {
            return;
        }
        try {
            await delete_note(n.id);
            await load();
            notify_courses();
        } except RemoteError as e {
            window.alert(e.detail);
        }
    }

    def status_badge(n: NoteInfo) -> JsxElement {
        if n.id in progress {
            return <span className="badge accent">Processing…</span>;
        }
        if n.status == "done" {
            return <span className="badge green">✓ {n.concept_count} concepts</span>;
        }
        if n.status == "error" {
            return <span className="badge red">Failed</span>;
        }
        if n.status == "processing" and n.active {
            return <span className="badge accent">Processing…</span>;
        }
        if n.status == "processing" {
            return <span className="badge yellow">Interrupted</span>;
        }
        return <span className="badge">Not processed</span>;
    }

    def note_row(n: NoteInfo) -> JsxElement {
        p = progress.get(n.id);
        working = p is not None or n.active;
        needs_run = not working and n.status != "done";
        return <li key={n.id} className="note-item">
            <div className="note-icon">{kind_icon(n.kind)}</div>
            <div className="note-body">
                <div className="row" style={{"gap": "8px"}}>
                    <span className="note-title">{n.title}</span>
                    {status_badge(n)}
                </div>
                <div className="small faint">{n.kind.upper()} · {size_text(
                        n.size
                    )} · added {short_date(n.created)}</div>
                {<div className="note-excerpt">{n.excerpt}</div>
                    if n.excerpt != "" and p is None
                    else None}
                {<div className="note-progress">
                    <div className="progress"><div style={{"width": str(p.percent) + "%"}} /></div>
                    <div className="small muted">{p.message}</div>
                </div>
                    if p is not None
                    else None}
                {<ErrorBox
                    message={n.error}
                    title="Processing failed"
                    onRetry={lambda { run(n.id) }}
                />
                    if n.status == "error" and p is None and n.error != ""
                    else None}
            </div>
            <div className="note-actions">
                {<button className="btn small primary" onClick={lambda { run(n.id) }}>
                    {"Process" if n.status == "queued" else "Retry"}
                </button>
                    if needs_run and n.status != "error"
                    else None}
                <button className="btn small" onClick={lambda { open_note(n.id) }}>View</button>
                <button
                    className="btn small danger"
                    disabled={working}
                    onClick={lambda { remove_note(n) }}
                >Delete</button>
            </div>
        </li>;
    }

    if loading {
        return <Spinner label="Loading notes…" />;
    }
    if load_error != "" {
        return <ErrorBox message={load_error} onRetry={load} title="Couldn't load notes" />;
    }
    return <div className="stack">
        <input
            type="file"
            multiple
            accept={ACCEPT}
            ref={picker}
            style={{"display": "none"}}
            onChange={on_pick}
        />
        <div
            className={"dropzone over" if over else "dropzone"}
            onClick={lambda { picker.current.click(); }}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda (e: any) { over = False; }}
            onDrop={on_drop}
            role="button"
            tabIndex={0}
        >
            <div className="big-icon">⬆️</div>
            <div>
                <strong>
                    {"Uploading…" if uploading else "Drop notes here or click to upload"}
                </strong>
            </div>
            <div className="small muted">
                {upload_note
                    if upload_note != ""
                    else "PDF, plain text, Markdown, or photos of handwritten notes and "
                        "whiteboards (PNG, JPG, WEBP) · up to 20 MB"}
            </div>
        </div>
        <div className="row">
            <button className="btn small" onClick={lambda { show_paste = not show_paste; }}>
                {"Cancel" if show_paste else "✍️ Paste text instead"}
            </button>
        </div>
        {<form className="card" onSubmit={save_paste}>
            <label className="field">
                <span>Title</span>
                <input
                    className="input"
                    placeholder="e.g. Lecture 3 – Cell membranes"
                    value={paste_title}
                    onInput={lambda (e: any) { paste_title = e.target.value; }}
                />
            </label>
            <label className="field">
                <span>Notes</span>
                <textarea
                    className="textarea"
                    placeholder="Paste or type your notes…"
                    value={paste_text}
                    onInput={lambda (e: any) { paste_text = e.target.value; }}
                />
            </label>
            <button
                className="btn primary"
                type="submit"
                disabled={uploading or paste_text.strip() == ""}
            >Save and process</button>
        </form>
            if show_paste
            else None}
        {[<ErrorBox key={m} message={m} title="Upload problem" /> for m in upload_errors]}
        {<ErrorBox message={view_error} title="Couldn't open the note" />
            if view_error != ""
            else None}
        {<EmptyState
            icon="📚"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file or a photo of your notes. StudyGraph reads them, pulls out the key concepts and links them into a concept map."
        />
            if len(notes) == 0
            else <div className="card">
                <div className="card-title"><h3>Notes ({len(notes)})</h3></div>
                <ul className="note-list">{[note_row(n) for n in notes]}</ul>
            </div>}
        {<NoteViewer note={viewing} onClose={lambda { viewing = None; }} />
            if viewing is not None
            else None}
    </div>;
}

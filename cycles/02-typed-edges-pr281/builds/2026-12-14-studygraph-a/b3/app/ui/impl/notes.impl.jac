impl kinds -> list[str] {
    return [
        "application/pdf",
        "text/plain",
        "text/markdown",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ];
}

impl ctype_for(name: str, given: str) -> str {
    lower = name.lower();
    if lower.endswith(".pdf") {
        return "application/pdf";
    }
    if lower.endswith(".md") or lower.endswith(".markdown") {
        return "text/markdown";
    }
    if lower.endswith(".txt") {
        return "text/plain";
    }
    if lower.endswith(".png") {
        return "image/png";
    }
    if lower.endswith(".jpg") or lower.endswith(".jpeg") {
        return "image/jpeg";
    }
    if lower.endswith(".webp") {
        return "image/webp";
    }
    if lower.endswith(".gif") {
        return "image/gif";
    }
    return given;
}

impl title_for(name: str) -> str {
    dot = name.rfind(".");
    base = name[:dot] if dot > 0 else name;
    return " ".join(base.replace("_", " ").replace("-", " ").split());
}

impl kind_icon(kind: str) -> str {
    if kind == "pdf" {
        return "PDF";
    }
    if kind == "image" {
        return "IMG";
    }
    return "TXT";
}

impl status_label(n: NoteView) -> str {
    if n.status == "done" {
        return "Ready";
    }
    if n.status == "failed" {
        return "Failed";
    }
    if n.status == "interrupted" {
        return "Stopped";
    }
    if n.status == "queued" {
        return "Waiting";
    }
    return "Processing";
}

impl failed_note(n: NoteView, why: str) -> NoteView {
    return NoteView(
        id=n.id,
        title=n.title,
        kind=n.kind,
        created=n.created,
        status="failed",
        stage=n.stage,
        progress=n.progress,
        error=why,
        chars=n.chars,
        concepts=n.concepts,
    );
}

impl NotesTab(courseId: str) -> JsxElement {
    has version: int = 0;
    has live: Ref[list[NoteView]] = Ref();
    has counter: Ref[int] = Ref(0);
    has said: Ref[dict[str, str]] = Ref();
    has active: Ref[list[str]] = Ref();
    has loading: bool = True;
    has error: str = "";
    has upload_error: str = "";
    has uploading: int = 0;
    has dragging: bool = False;
    has pasting: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has viewing: NoteText | None = None;
    has view_error: str = "";
    has picker: Ref[any] = Ref(None);

    notes: list[NoteView] = (live.current or []) if version >= 0 else [];
    messages: dict[str, str] = said.current or {};

    def publish(items: list[NoteView]) {
        live.current = items;
        counter.current = (counter.current or 0) + 1;
        version = counter.current or 0;
    }

    def put(n: NoteView) {
        current = live.current or [];
        if len([x for x in current if x.id == n.id]) > 0 {
            publish([n if x.id == n.id else x for x in current]);
        } else {
            publish([n] + current);
        }
    }

    def say(id: str, text: str) {
        table: dict[str, str] = {};
        for (k, v) in (said.current or {}).items() {
            table[k] = v;
        }
        table[id] = text;
        said.current = table;
    }

    async def load {
        try {
            publish(await list_notes(courseId));
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def process(id: str) {
        running = active.current or [];
        if id in running {
            return;
        }
        active.current = running + [id];
        say(id, "Starting…");
        try {
            async for item in process_note(courseId, id) {
                p: Progress = item;
                say(id, p.message);
                put(p.note);
            }
        } except RemoteError as e {
            say(id, e.detail);
            for x in live.current or [] {
                if x.id == id {
                    put(failed_note(x, e.detail));
                }
            }
        }
        active.current = [a for a in active.current or [] if a != id];
        emit("sg:courses");
    }

    async def upload_files(files: list[any]) {
        upload_error = "";
        left = len(files);
        uploading = left;
        for f in files {
            name: str = f.name;
            ctype = ctype_for(name, f.type);
            size: int = f.size;
            if ctype not in kinds() {
                upload_error = f"{name}: that file type is not supported. Upload a PDF, a .txt or "
                    f".md file, or an image (PNG, JPEG, WebP, GIF).";
            } elif size > 20000000 {
                upload_error = f"{name}: the file is larger than 20 MB.";
            } else {
                try {
                    made = await upload_note(courseId, title_for(name), File(f, ctype));
                    put(made);
                    asyncio.create_task(process(made.id));
                } except RemoteError as e {
                    upload_error = f"{name}: {e.detail}";
                }
            }
            left = left - 1;
            uploading = left;
        }
        emit("sg:courses");
    }

    async def picked(e: any) {
        chosen: list[any] = [e.target.files[i] for i in range(e.target.files.length)];
        e.target.value = "";
        await upload_files(chosen);
    }

    async def dropped(e: any) {
        e.preventDefault();
        dragging = False;
        chosen: list[any] = [e.dataTransfer.files[i] for i in range(e.dataTransfer.files.length)];
        await upload_files(chosen);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        upload_error = "";
        try {
            made = await add_text_note(courseId, paste_title, paste_text);
            put(made);
            pasting = False;
            paste_title = "";
            paste_text = "";
            emit("sg:courses");
            asyncio.create_task(process(made.id));
        } except RemoteError as err {
            upload_error = err.detail;
        }
    }

    async def open_note(id: str) {
        view_error = "";
        try {
            viewing = await read_note(courseId, id);
        } except RemoteError as e {
            view_error = e.detail;
        }
    }

    async def drop_note(n: NoteView) {
        if not window.confirm(
            f"Delete \"{n.title}\"? Concepts found only in this note are removed too."
        ) {
            return;
        }
        try {
            await delete_note(courseId, n.id);
            publish([x for x in live.current or [] if x.id != n.id]);
            emit("sg:courses");
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with [courseId] entry {
        loading = True;
        publish([]);
        await load();
    }

    def note_card(n: NoteView) -> JsxElement {
        busy = n.status == "processing" or n.id in (active.current or []);
        stuck = n.status in ["failed", "interrupted", "queued"] and not busy;
        return <li key={n.id} className={"note-card status-" + n.status}>
            <div className={"note-kind kind-" + n.kind}>{kind_icon(n.kind)}</div>
            <div className="note-main">
                <button
                    className="note-title linkish"
                    onClick={lambda { asyncio.create_task(open_note(n.id)); }}
                    disabled={n.status != "done"}
                >{n.title}</button>
                <div className="note-meta">
                    <span className={"chip chip-" + n.status}>{status_label(n)}</span>
                    <span>{timeago(n.created)}</span>
                    {<span>{n.concepts} concepts</span> if n.status == "done" else None}
                    {<span>{n.chars} characters</span> if n.chars > 0 else None}
                </div>
                {<div className="note-progress">
                    <div className="bar">
                        <div className="bar-fill" style={{"width": f"{max(n.progress, 3)}%"}}></div>
                    </div>
                    <div className="note-msg"><Spinner />{messages.get(n.id, "Working…")}</div>
                </div>
                    if busy
                    else None}
                {<div className="note-error">
                    {n.error if n.error != "" else "This note has not been processed yet."}
                </div>
                    if stuck
                    else None}
            </div>
            <div className="note-actions">
                {<button
                    className="btn btn-small"
                    onClick={lambda { asyncio.create_task(process(n.id)); }}
                >{"Process" if n.status == "queued" else "Retry"}</button>
                    if stuck
                    else None}
                <button
                    className="icon-btn"
                    title="Delete note"
                    aria-label={f"Delete {n.title}"}
                    onClick={lambda { asyncio.create_task(drop_note(n)); }}
                    disabled={busy}
                >✕</button>
            </div>
        </li>;
    }

    return <div className="notes-tab">
        <div
            className={"dropzone" + (" over" if dragging else "")}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                dragging = True;
            }}
            onDragLeave={lambda (e: any) { dragging = False; }}
            onDrop={dropped}
        >
            <input
                type="file"
                multiple
                hidden
                ref={picker}
                accept=".pdf,.txt,.md,.markdown,image/png,image/jpeg,image/webp,image/gif"
                onChange={picked}
            />
            <div className="dropzone-icon" aria-hidden="true">⇪</div>
            <div className="dropzone-text">
                <b>Drop lecture notes here</b>
                <span
                >PDF, text or Markdown, or photos of handwritten notes and whiteboards · up to 20 MB</span>
            </div>
            <div className="row">
                <button
                    className="btn btn-primary"
                    onClick={lambda { picker.current.click(); }}
                >Choose files</button>
                <button
                    className="btn"
                    onClick={lambda { pasting = not pasting; }}
                >Paste text</button>
            </div>
        </div>
        {<div className="uploading"><Spinner label={f"Uploading {uploading} file(s)…"} /></div>
            if uploading > 0
            else None}
        {<ErrorBox message={upload_error} /> if upload_error != "" else None}
        {<form className="card paste-form" onSubmit={save_paste}>
            <input
                value={paste_title}
                placeholder="Title, e.g. Lecture 3: Cell membranes"
                maxLength={120}
                onInput={lambda (e: any) { paste_title = e.target.value; }}
            />
            <textarea
                rows={8}
                value={paste_text}
                placeholder="Paste your notes here…"
                onInput={lambda (e: any) { paste_text = e.target.value; }}
            ></textarea>
            <div className="row">
                <button
                    className="btn btn-primary"
                    type="submit"
                    disabled={paste_text.strip() == ""}
                >Add note</button>
                <button
                    className="btn btn-ghost"
                    type="button"
                    onClick={lambda { pasting = False; }}
                >Cancel</button>
            </div>
        </form>
            if pasting
            else None}
        {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
        {<Spinner label="Loading notes…" /> if loading else None}
        {<EmptyState
            icon="📝"
            title="Upload your first notes to get started"
            text="StudyGraph reads your notes, pulls out the key concepts and links them into a map you can study from."
        />
            if not loading and error == "" and len(notes) == 0
            else None}
        {<ul className="note-list">{[note_card(n) for n in notes]}</ul> if len(notes) > 0 else None}
        {<ErrorBox message={view_error} /> if view_error != "" else None}
        {<div className="modal-back" onClick={lambda { viewing = None; }}>
            <div
                className="modal"
                role="dialog"
                aria-modal="true"
                onClick={lambda (e: any) { e.stopPropagation(); }}
            >
                <div className="modal-head">
                    <h2>{viewing.title}</h2>
                    <button
                        className="icon-btn"
                        aria-label="Close"
                        onClick={lambda { viewing = None; }}
                    >✕</button>
                </div>
                <div className="modal-body">
                    {<img
                        className="note-image"
                        src={viewing.image_url}
                        alt={"Photo of " + viewing.title}
                    />
                        if viewing.image_url != ""
                        else None}
                    {<div className="muted small">What the AI read from the photo:</div>
                        if viewing.image_url != ""
                        else None}
                    <pre className="note-text">{viewing.text}</pre>
                </div>
            </div>
        </div>
            if viewing is not None
            else None}
    </div>;
}

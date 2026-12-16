impl file_type(name: str, given: str) -> str {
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

impl kind_icon(kind: str) -> str {
    if kind == "pdf" {
        return "PDF";
    }
    if kind == "image" {
        return "IMG";
    }
    return "TXT";
}

impl status_label(status: str) -> str {
    if status == "ready" {
        return "Ready";
    }
    if status == "processing" {
        return "Processing";
    }
    if status == "failed" {
        return "Failed";
    }
    if status == "interrupted" {
        return "Interrupted";
    }
    return "Waiting";
}

impl no_jobs -> dict[str, Progress] {
    return {};
}

impl NoteViewer(note_id: str, on_close: any) -> JsxElement {
    has detail: NoteDetail | None = None;
    has error: str = "";

    async def load {
        error = "";
        try {
            got: NoteDetail = await get_note(note_id);
            detail = got;
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async can with entry {
        await load();
    }

    body: any = <Spinner label="Opening note…" />;
    title = "Note";
    if error != "" {
        body = <ErrorBox message={error} on_retry={load} />;
    } elif detail is not None {
        title = detail.note.title;
        body = <div className="note-view">
            <div className="note-meta">
                <span className={"kind-chip " + detail.note.kind}>
                    {kind_icon(detail.note.kind)}
                </span>
                <span>{when(detail.note.created)}</span>
                <span>{str(detail.note.chars)} characters</span>
                {<a
                    className="link-btn"
                    href={detail.note.file.url()}
                    target="_blank"
                    rel="noreferrer"
                >Open original</a>
                    if detail.note.file is not None
                    else None}
            </div>
            {<div className="chips">
                {[<span key={c} className="chip">{c}</span> for c in detail.concepts]}
            </div>
                if len(detail.concepts) > 0
                else None}
            {<img className="note-image" src={detail.note.file.url()} alt={detail.note.title} />
                if detail.note.kind == "image" and detail.note.file is not None
                else None}
            <pre className="note-text">
                {detail.text if detail.text != "" else "This note has not been read yet."}
            </pre>
        </div>;
    }

    return <div className="modal-backdrop" onClick={on_close}>
        <div className="modal modal-wide card" onClick={lambda (e: any) { e.stopPropagation(); }}>
            <div className="modal-head">
                <h2>{title}</h2>
                <button className="icon-btn" onClick={on_close} aria-label="Close">✕</button>
            </div>
            {body}
        </div>
    </div>;
}

impl NotesTab(course_id: str, on_changed: any) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has upload_error: str = "";
    has dragging: bool = False;
    has pasting: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has paste_busy: bool = False;
    has viewing: str = "";
    has tick: float = 0.0;
    has jobs: Ref[dict[str, Progress]] = Ref(no_jobs());
    has input_ref: Ref[any] = Ref(None);

    async def load {
        try {
            got: list[NoteInfo] = await list_notes(course_id);
            notes = got;
            error = "";
        } except RemoteError as err {
            error = error_text(err);
        }
        loading = False;
    }

    def set_job(note_id: str, p: Progress | None) {
        table: dict[str, Progress] | None = jobs.current;
        if table is None {
            table = no_jobs();
            jobs.current = table;
        }
        if p is None {
            table.pop(note_id, None);
        } else {
            table[note_id] = p;
        }
        tick = performance.now();
    }

    async def run(note_id: str) {
        set_job(note_id, Progress(stage="start", percent=3, message="Starting…"));
        failed = "";
        try {
            async for item in process_note(note_id) {
                p: Progress = item;
                set_job(note_id, p);
                if p.error != "" {
                    failed = p.error;
                }
                if p.done or p.stage == "concepts" or p.stage == "links" {
                    await load();
                }
            }
        } except RemoteError as err {
            failed = error_text(err);
        }
        set_job(note_id, None);
        await load();
        await on_changed();
    }

    async def send_files(files: any) {
        upload_error = "";
        count: int = files.length;
        started: list[str] = [];
        for i in range(count) {
            f: any = files[i];
            name = str(f.name);
            kind = file_type(name, str(f.type));
            if kind not in [
                "application/pdf",
                "text/plain",
                "text/markdown",
                "image/png",
                "image/jpeg",
                "image/webp",
                "image/gif",
            ]
            {
                upload_error = f"{name}: this file type is not supported. Use PDF, text, Markdown, "
                    f"PNG, JPEG, WebP or GIF.";
                continue;
            }
            if f.size > 20000000 {
                upload_error = f"{name} is larger than 20 MB.";
                continue;
            }
            title = name.rsplit(".", 1)[0].replace("_", " ").replace("-", " ").strip();
            try {
                made: NoteInfo = await add_note(course_id, File(f, kind), title);
                started.append(made.id);
                set_job(
                    made.id,
                    Progress(stage="queued", percent=2, message="Uploaded. Waiting to be read…"),
                );
                await load();
            } except RemoteError as err {
                upload_error = f"{name}: " + error_text(err);
            }
        }
        for note_id in started {
            await run(note_id);
        }
    }

    async def picked(e: any) {
        files: any = e.target.files;
        await send_files(files);
        e.target.value = "";
    }

    async def dropped(e: any) {
        e.preventDefault();
        dragging = False;
        await send_files(e.dataTransfer.files);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        if paste_text.strip() == "" {
            upload_error = "Paste some text first.";
            return;
        }
        paste_busy = True;
        upload_error = "";
        try {
            made: NoteInfo = await add_text_note(course_id, paste_title, paste_text);
            paste_busy = False;
            pasting = False;
            paste_title = "";
            paste_text = "";
            await load();
            await run(made.id);
        } except RemoteError as err {
            paste_busy = False;
            upload_error = error_text(err);
        }
    }

    async def remove(n: NoteInfo) {
        if not window.confirm(
            f"Delete “{n.title}”? Concepts that only came from this note are removed too."
        ) {
            return;
        }
        try {
            await delete_note(n.id);
            await load();
            await on_changed();
        } except RemoteError as err {
            upload_error = error_text(err);
        }
    }

    async can with [course_id] entry {
        loading = True;
        notes = [];
        await load();
    }

    table: dict[str, Progress] = jobs.current if jobs.current is not None else no_jobs();
    seen = tick;

    upload = <div
        className={"dropzone" + (" dragging" if dragging else "")}
        onDragOver={lambda (e: any) {
            e.preventDefault();
            dragging = True;
        }}
        onDragLeave={lambda (e: any) { dragging = False; }}
        onDrop={dropped}
    >
        <div className="dz-icon" aria-hidden="true">⬆</div>
        <div className="dz-text">
            <strong>Drop lecture notes here</strong>
            <span
            >PDF, text, Markdown, or photos of handwritten notes and whiteboards (PNG, JPEG, WebP) · up to 20 MB</span>
        </div>
        <div className="dz-actions">
            <button
                className="btn btn-primary"
                onClick={lambda { input_ref.current.click(); }}
            >Choose files</button>
            <button className="btn btn-secondary" onClick={lambda { pasting = not pasting; }}>
                {"Close" if pasting else "Paste text"}
            </button>
        </div>
        <input
            ref={input_ref}
            type="file"
            multiple={True}
            accept={ACCEPTED}
            className="hidden-input"
            onChange={picked}
        />
    </div>;

    paste = <form className="card paste-card" onSubmit={save_paste}>
        <label className="field">
            <span>Title</span>
            <input
                value={paste_title}
                maxLength={120}
                onInput={lambda (e: any) { paste_title = e.target.value; }}
                placeholder="e.g. Lecture 4 – Enzymes"
            />
        </label>
        <label className="field">
            <span>Notes</span>
            <textarea
                rows={8}
                value={paste_text}
                onInput={lambda (e: any) { paste_text = e.target.value; }}
                placeholder="Paste your notes here…"
            ></textarea>
        </label>
        <div className="row-end">
            <button className="btn btn-primary" type="submit" disabled={paste_busy}>
                {"Saving…" if paste_busy else "Save and process"}
            </button>
        </div>
    </form>;

    rows: list[any] = [];
    for n in notes {
        job: Progress | None = table.get(n.id);
        status = "processing" if job is not None else n.status;
        rows.append(
            <li key={n.id} className="note-row card">
                <div className={"kind-chip " + n.kind}>{kind_icon(n.kind)}</div>
                <div className="note-main">
                    <div className="note-title-row">
                        <button
                            className="note-title link-btn"
                            onClick={lambda { viewing = n.id; }}
                        >{n.title}</button>
                        <span className={"status " + status}>{status_label(status)}</span>
                    </div>
                    <div className="note-sub muted small">
                        <span>{when(n.created)}</span>
                        {<span>· {str(n.concept_count)} concepts</span>
                            if n.status == "ready"
                            else None}
                        {<span>· {str(n.chars)} characters</span> if n.chars > 0 else None}
                    </div>
                    {<ProgressBar percent={job.percent} label={job.message} />
                        if job is not None
                        else None}
                    {<p className="note-excerpt">{n.excerpt}…</p>
                        if job is None and n.excerpt != "" and n.status == "ready"
                        else None}
                    {<div className="inline-error" role="alert">
                        {n.error if n.error != "" else "Processing stopped before it finished."}
                    </div>
                        if job is None and (n.status == "failed" or n.status == "interrupted")
                        else None}
                </div>
                <div className="note-actions">
                    {<button className="btn btn-secondary small" onClick={lambda { run(n.id) }}>
                        {(
                            "Extract concepts"
                                if n.status == "ready"
                                else ("Retry" if n.status != "uploaded" else "Process")
                        )}
                    </button>
                        if job is None and (n.status != "ready" or n.concept_count == 0)
                        else None}
                    <button
                        className="btn btn-ghost small"
                        onClick={lambda { viewing = n.id; }}
                    >View</button>
                    <button
                        className="btn btn-ghost small danger"
                        disabled={job is not None}
                        onClick={lambda { remove(n) }}
                    >Delete</button>
                </div>
            </li>,
        );
    }

    content: any = None;
    if loading {
        content = <Spinner label="Loading notes…" />;
    } elif error != "" {
        content = <ErrorBox message={error} on_retry={load} />;
    } elif len(notes) == 0 {
        content = <EmptyState
            icon="📄"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file or a photo of your notes. StudyGraph reads them, finds the key concepts and builds your concept map."
        />;
    } else {
        content = <ul className="note-list">{rows}</ul>;
    }

    return <section className="tab-panel" data-tick={seen}>
        {upload}
        {paste if pasting else None}
        {<div className="inline-error" role="alert">{upload_error}</div>
            if upload_error != ""
            else None}
        <div className="section-head">
            <h2>Notes</h2>
            <span className="muted small">{str(len(notes))} total</span>
        </div>
        {content}
        {<NoteViewer note_id={viewing} on_close={lambda { viewing = ""; }} />
            if viewing != ""
            else None}
    </section>;
}

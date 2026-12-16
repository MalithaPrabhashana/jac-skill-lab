impl title_from(filename: str) -> str {
    base = filename;
    dot = base.rfind(".");
    if dot > 0 {
        base = base[0:dot];
    }
    return base.replace("_", " ").replace("-", " ").strip();
}

impl ctype_for(name: str, given: str) -> str {
    lower = name.lower();
    if lower.endswith(".md") or lower.endswith(".markdown") {
        return "text/markdown";
    }
    if lower.endswith(".txt") {
        return "text/plain";
    }
    if lower.endswith(".pdf") {
        return "application/pdf";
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

impl StatusBadge(status: str) -> JsxElement {
    labels = {
        "uploaded": "Waiting",
        "processing": "Processing",
        "ready": "Ready",
        "failed": "Failed",
    };
    return <span className={"badge badge-" + status}>{labels.get(status, status)}</span>;
}

impl NotesTab(courseId: str) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has flash: str = "";
    has uploading: bool = False;
    has dragging: bool = False;
    has processingId: str = "";
    has progress: Progress | None = None;
    has pasteOpen: bool = False;
    has pasteTitle: str = "";
    has pasteText: str = "";
    has viewing: NoteDetail | None = None;
    has viewError: str = "";
    has viewLoading: bool = False;

    async def load {
        error = "";
        try {
            notes = await list_notes(courseId);
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        viewing = None;
        await load();
    }

    async def run_processing(nid: str) {
        processingId = nid;
        progress = Progress(stage="start", message="Starting...", percent=3);
        try {
            async for p in process_note(courseId, nid) {
                step: Progress = p;
                progress = step;
                if step.failed {
                    flash = step.message;
                }
            }
        } except RemoteError as e {
            flash = "Processing stopped: " + error_text(e) + " Use Retry to try again.";
        }
        processingId = "";
        progress = None;
        await load();
        announce_change();
    }

    async def send_files(files: any) {
        count = int(files.length);
        if count == 0 {
            return;
        }
        uploading = True;
        flash = "";
        made: list[str] = [];
        for i in range(count) {
            picked: any = files[i];
            name = str(picked.name);
            try {
                f = File(picked, ctype_for(name, str(picked.type)));
                info: NoteInfo = await upload_note(
                    courseId, title_from(name) or "Untitled notes", f
                );
                made = made + [info.id];
            } except RemoteError as e {
                flash = f"Could not upload {name}: " + error_text(e);
            }
        }
        uploading = False;
        await load();
        for nid in made {
            await run_processing(nid);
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
        if pasteText.strip() == "" {
            flash = "Paste or type some text first.";
            return;
        }
        uploading = True;
        flash = "";
        nid = "";
        try {
            info: NoteInfo = await add_text_note(
                courseId, pasteTitle.strip() or "Pasted notes", pasteText
            );
            nid = info.id;
            pasteText = "";
            pasteTitle = "";
            pasteOpen = False;
        } except RemoteError as err {
            flash = error_text(err);
        }
        uploading = False;
        await load();
        if nid != "" {
            await run_processing(nid);
        }
    }

    async def open_note(nid: str) {
        viewLoading = True;
        viewError = "";
        try {
            viewing = await get_note(courseId, nid);
        } except RemoteError as e {
            viewError = error_text(e);
        }
        viewLoading = False;
    }

    async def remove_note(nid: str) {
        if not window.confirm(
            "Delete this note? Concepts that only came from it will be removed too."
        ) {
            return;
        }
        try {
            await delete_note(courseId, nid);
            viewing = None;
        } except RemoteError as e {
            flash = error_text(e);
        }
        await load();
        announce_change();
    }

    busy = uploading or processingId != "";

    return <div className="notes-tab">
        <div
            className={"dropzone" + (" dragging" if dragging else "")}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                dragging = True;
            }}
            onDragLeave={lambda { dragging = False; }}
            onDrop={dropped}
        >
            <div className="dropzone-icon" aria-hidden="true">⇪</div>
            <div className="dropzone-text">
                <strong>Drop lecture notes here</strong>
                <span
                    className="muted"
                >PDFs, text files or photos of notes (PNG, JPG, WebP), up to 20 MB each.</span>
            </div>
            <div className="row gap-s wrap">
                <label className={"btn btn-primary" + (" disabled" if busy else "")}>
                    {"Uploading..." if uploading else "Choose files"}
                    <input
                        className="visually-hidden"
                        type="file"
                        multiple
                        accept={ACCEPTED}
                        disabled={busy}
                        onChange={picked}
                    />
                </label>
                <button
                    className="btn"
                    disabled={busy}
                    onClick={lambda { pasteOpen = not pasteOpen; }}
                >Paste text</button>
            </div>
        </div>
        {<form className="card paste-card" onSubmit={save_paste}>
            <label className="field">
                <span>Title</span>
                <input
                    value={pasteTitle}
                    maxLength={120}
                    placeholder="e.g. Lecture 3: Cell membranes"
                    onInput={lambda (e: any) { pasteTitle = e.target.value; }}
                />
            </label>
            <label className="field">
                <span>Notes</span>
                <textarea
                    rows={10}
                    value={pasteText}
                    placeholder="Paste your lecture notes here..."
                    onInput={lambda (e: any) { pasteText = e.target.value; }}
                ></textarea>
            </label>
            <div className="row gap-s">
                <button
                    className="btn btn-primary"
                    type="submit"
                    disabled={busy}
                >Save and process</button>
                <button
                    className="btn btn-ghost"
                    type="button"
                    onClick={lambda { pasteOpen = False; }}
                >Cancel</button>
            </div>
        </form>
            if pasteOpen
            else None}
        <ErrorBox message={flash} />
        {<div className="card progress-card" aria-live="polite">
            <div className="row space-between">
                <strong>Processing notes</strong>
                <span className="muted">{f"{progress.percent}%"}</span>
            </div>
            <div className="progress-track">
                <div className="progress-fill" style={{"width": f"{progress.percent}%"}}></div>
            </div>
            <div className="muted small"><Spinner label={progress.message} /></div>
        </div>
            if progress is not None
            else None}
        <ErrorBox message={error} onRetry={load} />
        {<div className="center pad"><Spinner label="Loading notes" /></div> if loading else None}
        {<EmptyState
            icon="📄"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file, a photo of your notes, or paste them. StudyGraph will read them, pull out the key concepts and link them into a map."
        />
            if not loading and len(notes) == 0 and error == ""
            else None}
        <ul className="note-list">
            {[
                <li key={n.id} className="note-row card">
                    <button className="note-main" onClick={lambda { open_note(n.id) }}>
                        <span className={"note-kind kind-" + n.kind} aria-hidden="true">
                            {n.kind.upper()}
                        </span>
                        <span className="note-text">
                            <span className="note-title">{n.title}</span>
                            <span className="muted small">
                                {fmt_date(n.created)}
                                {f" · {n.chars:,} characters" if n.chars > 0 else ""}
                                {f" · {n.concepts} concepts" if n.concepts > 0 else ""}
                            </span>
                        </span>
                    </button>
                    <div className="note-side">
                        {<StatusBadge
                            status={"processing" if processingId == n.id else n.status}
                        />}
                        {<button
                            className="btn btn-small"
                            disabled={busy}
                            onClick={lambda { run_processing(n.id) }}
                        >{"Process" if n.status == "uploaded" else "Retry"}</button>
                            if processingId != n.id and n.status != "ready"
                            else None}
                    </div>
                    {<p className="note-error small">{n.error}</p>
                        if n.status == "failed" and n.error != "" and processingId != n.id
                        else None}
                </li>
                for n in notes
            ]}
        </ul>
        {<div className="center pad"><Spinner label="Opening note" /></div>
            if viewLoading
            else None}
        <ErrorBox message={viewError} />
        {<div className="modal-backdrop" onClick={lambda { viewing = None; }}>
            <article className="modal card" onClick={lambda (e: any) { e.stopPropagation(); }}>
                <header className="modal-head">
                    <div>
                        <h2>{viewing.info.title}</h2>
                        <span className="muted small">{viewing.info.kind.upper()} · {fmt_date(
                                viewing.info.created
                            )}</span>
                    </div>
                    <button
                        className="icon-btn"
                        aria-label="Close"
                        onClick={lambda { viewing = None; }}
                    >✕</button>
                </header>
                {<div className="chips">
                    {[<span key={c} className="chip">{c}</span> for c in viewing.concept_names]}
                </div>
                    if len(viewing.concept_names) > 0
                    else None}
                {<img className="note-image" src={viewing.info.file_url} alt={viewing.info.title} />
                    if viewing.info.kind == "image" and viewing.info.file_url != ""
                    else None}
                {<pre className="note-body">{viewing.text}</pre>
                    if viewing.text != ""
                    else <p
                        className="muted"
                    >This note has not been read yet. Process it to see its text.</p>}
                <footer className="row gap-s">
                    {<a
                        className="btn btn-small"
                        href={viewing.info.file_url}
                        target="_blank"
                        rel="noreferrer"
                    >Open original</a>
                        if viewing.info.file_url != ""
                        else None}
                    <button
                        className="btn btn-small danger"
                        onClick={lambda { remove_note(viewing.info.id) }}
                    >Delete note</button>
                </footer>
            </article>
        </div>
            if viewing is not None
            else None}
    </div>;
}

impl ctype_for(name: str, given: str) -> str {
    low = name.lower();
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
    if low.endswith(".pdf") {
        return "application/pdf";
    }
    if low.endswith(".md") or low.endswith(".markdown") {
        return "text/markdown";
    }
    if low.endswith(".txt") or given.startswith("text/") {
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
    return "";
}

impl title_for(name: str) -> str {
    dot = name.rfind(".");
    base = name[:dot] if dot > 0 else name;
    return " ".join(base.replace("_", " ").replace("-", " ").split());
}

impl kind_icon(kind: str) -> str {
    if kind == "pdf" {
        return "📄";
    }
    if kind == "image" {
        return "🖼";
    }
    return "📝";
}

impl when(iso: str) -> str {
    if iso == "" {
        return "";
    }
    d: any = new(Date, iso);
    return str(d.toLocaleDateString([], {"month": "short", "day": "numeric"}))
        + ", "
        + str(d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"}));
}

impl NoteRow(courseId: str, note: NoteView, onChanged: any, onOpen: any) -> JsxElement {
    has prog: Progress | None = None;
    has running: bool = False;
    has removing: bool = False;
    has confirmDelete: bool = False;
    has rowError: str = "";

    async def run {
        running = True;
        rowError = "";
        prog = Progress(stage="start", percent=2, message="Starting...");
        try {
            async for p in process_note(courseId, note.id) {
                step: Progress = p;
                prog = step;
            }
        } except RemoteError as e {
            prog = Progress(stage="failed", percent=100, message=error_text(e), failed=True);
        }
        running = False;
        await onChanged();
    }

    async can with entry {
        if note.status == "pending" {
            await run();
        }
    }

    async def remove {
        removing = True;
        try {
            await delete_note(courseId, note.id);
            await onChanged();
        } except RemoteError as e {
            rowError = error_text(e);
            removing = False;
        }
    }

    status = note.status;
    if running {
        status = "processing";
    }
    p: Progress | None = prog;
    failedMsg = "";
    if not running and note.status == "failed" {
        failedMsg = note.error if note.error != "" else "Processing failed.";
    }
    return <li className={"note-row status-" + status}>
        <div className="note-main">
            <span className="note-icon" aria-hidden="true">{kind_icon(note.kind)}</span>
            <div className="note-info">
                <button
                    className="link-btn note-title"
                    onClick={lambda { onOpen(note.id); }}
                    disabled={status != "ready"}
                >{note.title}</button>
                <div className="note-meta">
                    <span>{when(note.created)}</span>
                    {<span>{note.concept_count} concepts</span> if status == "ready" else None}
                    {<span>{round(note.chars / 1000, 1)}k characters</span>
                        if note.chars > 0
                        else None}
                </div>
            </div>
            <div className="note-side">
                {<span className="chip chip-ok">Ready</span> if status == "ready" else None}
                {<span className="chip chip-warn">Processing</span>
                    if status == "processing"
                    else None}
                {<span className="chip">Waiting</span> if status == "pending" else None}
                {<span className="chip chip-bad">Failed</span> if status == "failed" else None}
                {(<button
                    className="icon-btn"
                    title="Delete note"
                    aria-label={"Delete " + note.title}
                    disabled={removing or running}
                    onClick={lambda { confirmDelete = True; }}
                >🗑</button>)
                    if not confirmDelete
                    else None}
            </div>
        </div>
        {(<div className="confirm-bar">
            <span>Delete these notes and the concepts only they mention?</span>
            <div className="row-gap">
                <button className="btn btn-danger btn-small" disabled={removing} onClick={remove}>
                    {"Deleting..." if removing else "Delete"}
                </button>
                <button
                    className="btn btn-ghost btn-small"
                    onClick={lambda { confirmDelete = False; }}
                >Cancel</button>
            </div>
        </div>)
            if confirmDelete
            else None}
        {(<div className="progress-block">
            <div className="progress-bar">
                <span style={{"width": str(p.percent if p is not None else 2) + "%"}} />
            </div>
            <div className="progress-msg">
                <span className="spinner spinner-small" />
                {p.message if p is not None else "Working..."}
            </div>
        </div>)
            if running
            else None}
        {<ErrorBox message={failedMsg} onRetry={run} retryLabel="Retry" />
            if failedMsg != ""
            else None}
        {<ErrorBox message={rowError} /> if rowError != "" else None}
        {<p className="note-preview">{note.preview}...</p>
            if status == "ready" and note.preview != ""
            else None}
    </li>;
}

impl NoteReader(courseId: str, noteId: str, onClose: any) -> JsxElement {
    has data: NoteText | None = None;
    has error: str = "";

    async def load {
        error = "";
        try {
            found: NoteText = await get_note(courseId, noteId);
            data = found;
        } except RemoteError as e {
            error = error_text(e);
        }
    }

    async can with [noteId] entry {
        data = None;
        await load();
    }

    d: NoteText | None = data;
    return <div className="modal-wrap" onClick={lambda { onClose(); }}>
        <div
            className="modal"
            role="dialog"
            aria-modal="true"
            onClick={lambda (e: any) { e.stopPropagation(); }}
        >
            <div className="modal-head">
                <h2>{d.title if d is not None else "Notes"}</h2>
                <button
                    className="icon-btn"
                    aria-label="Close"
                    onClick={lambda { onClose(); }}
                >✕</button>
            </div>
            <div className="modal-body">
                {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
                {<Spinner label="Opening the notes" /> if d is None and error == "" else None}
                {(<div>
                    {<a
                        className="btn btn-small btn-ghost"
                        href={d.doc.url()}
                        target="_blank"
                        rel="noreferrer"
                    >Open the original file</a>
                        if d.doc is not None
                        else None}
                    {<img className="note-image" src={d.doc.url()} alt={d.title} />
                        if d.doc is not None and d.kind == "image"
                        else None}
                    <pre className="note-text">{d.text}</pre>
                </div>)
                    if d is not None
                    else None}
            </div>
        </div>
    </div>;
}

impl NotesTab(courseId: str) -> JsxElement {
    has notes: list[NoteView] = [];
    has loading: bool = True;
    has error: str = "";
    has uploading: int = 0;
    has uploadError: str = "";
    has dragging: bool = False;
    has pasting: bool = False;
    has pasteTitle: str = "";
    has pasteText: str = "";
    has opened: str = "";
    has picker: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            found: list[NoteView] = await list_notes(courseId);
            notes = found;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        notes = [];
        await load();
    }

    async def changed {
        await load();
        courses_changed();
    }

    async def send_files(files: any) {
        count = int(files.length);
        if count == 0 {
            return;
        }
        uploadError = "";
        problems: list[str] = [];
        uploading = count;
        for i in range(count) {
            f: any = files[i];
            name = str(f.name);
            ctype = ctype_for(name, str(f.type));
            if ctype == "" {
                problems.append(
                    f"{name}: upload a PDF, a text file or a PNG, JPEG, WebP or GIF photo."
                );
                continue;
            }
            if int(f.size) > 20000000 {
                problems.append(f"{name}: files must be under 20 MB.");
                continue;
            }
            try {
                await upload_note(courseId, title_for(name), File(f, ctype));
                await load();
            } except RemoteError as e {
                problems.append(f"{name}: {error_text(e)}");
            }
        }
        uploading = 0;
        uploadError = " ".join(problems);
        courses_changed();
    }

    async def picked(e: any) {
        files: any = e.target.files;
        await send_files(files);
        e.target.value = "";
    }

    async def dropped(e: any) {
        e.preventDefault();
        dragging = False;
        files: any = e.dataTransfer.files;
        await send_files(files);
    }

    async def paste(e: any) {
        e.preventDefault();
        if pasteText.strip() == "" {
            uploadError = "Paste some notes first.";
            return;
        }
        uploading = 1;
        uploadError = "";
        try {
            await add_text_note(courseId, pasteTitle, pasteText);
            pasteText = "";
            pasteTitle = "";
            pasting = False;
            await load();
        } except RemoteError as err {
            uploadError = error_text(err);
        }
        uploading = 0;
    }

    zone = <div
        className={"drop-zone" + (" dragging" if dragging else "")}
        onDragOver={lambda (e: any) {
            e.preventDefault();
            dragging = True;
        }}
        onDragLeave={lambda { dragging = False; }}
        onDrop={dropped}
        onClick={lambda { picker.current.click(); }}
        role="button"
        tabIndex={0}
    >
        <input
            ref={picker}
            type="file"
            multiple
            accept={ACCEPT}
            className="hidden-input"
            onChange={picked}
        />
        <div className="drop-icon">⇪</div>
        <div className="drop-title">
            {f"Uploading {uploading} file(s)..."
                if uploading > 0
                else "Drop notes here or click to upload"}
        </div>
        <div
            className="drop-sub"
        >PDF, plain text or Markdown, or photos of handwritten notes and whiteboards (PNG, JPEG, WebP, GIF)</div>
    </div>;

    return <div className="notes-tab">
        {zone}
        <div className="row-gap paste-toggle">
            <button className="btn btn-ghost btn-small" onClick={lambda { pasting = not pasting; }}>
                {"Hide the text box" if pasting else "Or paste text"}
            </button>
        </div>
        {(<form className="panel paste-form" onSubmit={paste}>
            <input
                value={pasteTitle}
                placeholder="Title, e.g. Lecture 3: Cell membranes"
                aria-label="Title"
                onInput={lambda (e: any) { pasteTitle = e.target.value; }}
            />
            <textarea
                rows={8}
                value={pasteText}
                placeholder="Paste your notes here"
                aria-label="Notes"
                onInput={lambda (e: any) { pasteText = e.target.value; }}
            />
            <div className="row-gap">
                <button
                    className="btn btn-primary"
                    type="submit"
                    disabled={uploading > 0}
                >Add notes</button>
            </div>
        </form>)
            if pasting
            else None}
        {<ErrorBox message={uploadError} /> if uploadError != "" else None}
        {<Spinner label="Loading notes" /> if loading else None}
        {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
        {<EmptyState
            icon="🗒"
            title="Upload your first notes to get started"
            text="StudyGraph reads them, pulls out the key concepts and links them into a map you can study from."
        />
            if not loading and error == "" and len(notes) == 0
            else None}
        <ul className="note-list">
            {[
                <NoteRow
                    key={n.id}
                    courseId={courseId}
                    note={n}
                    onChanged={changed}
                    onOpen={lambda (nid: str) { opened = nid; }}
                />
                for n in notes
            ]}
        </ul>
        {<NoteReader courseId={courseId} noteId={opened} onClose={lambda { opened = ""; }} />
            if opened != ""
            else None}
    </div>;
}

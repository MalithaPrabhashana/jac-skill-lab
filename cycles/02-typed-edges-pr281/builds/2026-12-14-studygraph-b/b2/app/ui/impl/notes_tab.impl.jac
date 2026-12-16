impl note_icon(kind: str) -> str {
    if kind == "pdf" {
        return "📕";
    }
    if kind == "image" {
        return "🖼️";
    }
    return "📝";
}

impl title_of(filename: str) -> str {
    dot = filename.rfind(".");
    base = filename[:dot] if dot > 0 else filename;
    cleaned = " ".join(base.replace("_", " ").replace("-", " ").split());
    return cleaned[:80] if cleaned != "" else "Untitled notes";
}

impl kind_of(filename: str, ctype: str) -> str {
    lower = filename.lower();
    if lower.endswith(".pdf") or ctype == "application/pdf" {
        return "pdf";
    }
    if lower.endswith(".txt")
        or lower.endswith(".md")
        or lower.endswith(".markdown")
        or ctype.startswith("text/")
    {
        return "text";
    }
    for ext in [".png", ".jpg", ".jpeg", ".webp", ".gif"] {
        if lower.endswith(ext) {
            return "image";
        }
    }
    if ctype in ["image/png", "image/jpeg", "image/webp", "image/gif"] {
        return "image";
    }
    return "";
}

impl NotesTab(courseId: str) -> JsxElement {
    has notes: list[NoteView] = [];
    has loading: bool = True;
    has error: str = "";
    has busyId: str = "";
    has busyMsg: str = "";
    has busyPct: int = 0;
    has uploadErr: str = "";
    has queue: list[str] = [];
    has over: bool = False;
    has pasting: bool = False;
    has pasteTitle: str = "";
    has pasteText: str = "";
    has viewing: NoteBody | None = None;
    has picker: Ref[any] = Ref(None);
    has camera: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            got = await list_notes(courseId);
            notes = got;
        } except RemoteError as err {
            error = err.detail;
        }
        loading = False;
    }

    async def run_process(noteId: str) {
        busyId = noteId;
        busyMsg = "Starting…";
        busyPct = 3;
        await load();
        try {
            async for p in process_note(courseId, noteId) {
                step: Progress = p;
                busyMsg = step.message;
                busyPct = step.percent;
            }
        } except RemoteError as err {
            uploadErr = "Processing failed: " + err.detail;
        }
        busyId = "";
        await load();
        announce("studygraph:courses");
    }

    async def upload(files: list[any]) {
        names: list[str] = [str(f.name) for f in files];
        uploadErr = "";
        for (i, f) in enumerate(files) {
            queue = names[i + 1:];
            name = names[i];
            kind = kind_of(name, str(f.type));
            try {
                if kind == "text" {
                    text: str = await f.text();
                    made = await add_text_note(courseId, title_of(name), text);
                    await run_process(made.id);
                } elif kind == "pdf" or kind == "image" {
                    if f.size > 20000000 {
                        uploadErr = f"{name}: that file is over 20 MB. Try a smaller file or a "
                            f"lower-resolution photo.";
                        continue;
                    }
                    made = await add_note(courseId, title_of(name), File(f));
                    await run_process(made.id);
                } elif name.lower().endswith(".heic") or name.lower().endswith(".heif") {
                    uploadErr = f"{name}: HEIC photos are not supported. Export the photo as JPEG "
                        f"or PNG (on iPhone: Settings › Camera › Formats › Most Compatible) and "
                        f"upload it again.";
                } else {
                    uploadErr = f"{name}: StudyGraph reads PDF, plain text (.txt, .md) and images "
                        f"(.png, .jpg, .webp, .gif).";
                }
            } except RemoteError as err {
                uploadErr = f"{name}: {err.detail}";
            }
        }
        queue = [];
    }

    def picked(e: any) {
        chosen: list[any] = [e.target.files.item(i) for i in range(e.target.files.length)];
        e.target.value = "";
        asyncio.create_task(upload(chosen));
    }

    def dropped(e: any) {
        e.preventDefault();
        over = False;
        chosen: list[any] = [
            e.dataTransfer.files.item(i)
            for i in range(e.dataTransfer.files.length)
        ];
        asyncio.create_task(upload(chosen));
    }

    async def save_paste(e: any) {
        e.preventDefault();
        title = pasteTitle.strip() if pasteTitle.strip() != "" else "Pasted notes";
        try {
            made = await add_text_note(courseId, title, pasteText);
            pasting = False;
            pasteTitle = "";
            pasteText = "";
            await run_process(made.id);
        } except RemoteError as err {
            uploadErr = err.detail;
        }
    }

    async def open_note(noteId: str) {
        try {
            got = await read_note(courseId, noteId);
            viewing = got;
        } except RemoteError as err {
            uploadErr = err.detail;
        }
    }

    async def remove_note(n: NoteView) {
        if not window.confirm(
            f"Delete \"{n.title}\"? Concepts that only came from this note are removed too."
        ) {
            return;
        }
        try {
            await delete_note(courseId, n.id);
            await load();
            announce("studygraph:courses");
        } except RemoteError as err {
            uploadErr = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    def status_part(n: NoteView) -> any {
        if n.id == busyId {
            return <div style={{"marginTop": "0.5rem"}}>
                <div className="row small">
                    <span className="spinner"></span>
                    <span>{busyMsg}</span>
                </div>
                <div className="progress-bar" style={{"marginTop": "0.4rem"}}>
                    <span style={{"width": f"{busyPct}%"}}></span>
                </div>
            </div>;
        }
        if n.status == "failed" {
            return <ErrorBox
                message={n.error}
                title="Could not process these notes."
                onRetry={lambda { asyncio.create_task(run_process(n.id)); }}
            />;
        }
        if n.status == "new" or n.status == "processing" {
            return <div className="row small" style={{"marginTop": "0.4rem"}}>
                <span className="pill warn">Not processed yet</span>
                <button
                    className="btn small"
                    onClick={lambda { asyncio.create_task(run_process(n.id)); }}
                    disabled={busyId != ""}
                >Process now</button>
            </div>;
        }
        return None;
    }

    def status_pill(n: NoteView) -> any {
        if n.id == busyId {
            return <span className="pill info">Processing</span>;
        }
        if n.status == "ready" {
            return <span className="pill ok">✓ Ready</span>;
        }
        if n.status == "failed" {
            return <span className="pill bad">Failed</span>;
        }
        return <span className="pill warn">Waiting</span>;
    }

    items = [
        <div key={n.id} className="card note-item">
            <div className="note-icon">{note_icon(n.kind)}</div>
            <div className="note-body">
                <div className="row">
                    <span
                        className="note-title"
                        onClick={lambda { asyncio.create_task(open_note(n.id)); }}
                    >{n.title}</span>
                    {status_pill(n)}
                    {<span className="pill">{n.concepts} concepts</span>
                        if n.status == "ready"
                        else None}
                </div>
                <div className="muted small">{when(
                        n.created
                    )} · {n.kind.upper()}{f" · {n.chars:,} characters" if n.chars > 0 else ""}</div>
                {<div className="note-preview">{n.preview}</div> if n.preview != "" else None}
                {status_part(n)}
            </div>
            <div className="note-actions">
                <button
                    className="btn small ghost"
                    onClick={lambda { asyncio.create_task(open_note(n.id)); }}
                    title="Open"
                >👁</button>
                <button
                    className="btn small ghost danger"
                    onClick={lambda { asyncio.create_task(remove_note(n)); }}
                    disabled={n.id == busyId}
                    title="Delete"
                >🗑</button>
            </div>
        </div>
        for n in reversed(notes)
    ];

    viewer: any = None;
    if viewing is not None {
        shown: NoteBody = viewing;
        viewer = <div className="overlay" onClick={lambda { viewing = None; }}>
            <div className="drawer" onClick={lambda (e: any) { e.stopPropagation(); }}>
                <div className="row">
                    <h2 style={{"margin": "0"}}>{shown.title}</h2>
                    <span className="spacer"></span>
                    <button
                        className="btn small"
                        onClick={lambda { viewing = None; }}
                    >Close</button>
                </div>
                {<a
                    className="btn small"
                    style={{"margin": "0.6rem 0"}}
                    href={shown.file_url}
                    target="_blank"
                    rel="noreferrer"
                >Open original file ↗</a>
                    if shown.file_url != "" and shown.kind == "pdf"
                    else None}
                {<img
                    className="preview-img"
                    src={shown.file_url}
                    alt={shown.title}
                    style={{"marginTop": "0.8rem"}}
                />
                    if shown.file_url != "" and shown.kind == "image"
                    else None}
                <div className="prose" style={{"marginTop": "0.8rem"}}>
                    {shown.text if shown.text != "" else "This note has not been read yet."}
                </div>
            </div>
        </div>;
    }

    paster: any = None;
    if pasting {
        paster = <div className="overlay center" onClick={lambda { pasting = False; }}>
            <form
                className="modal"
                onClick={lambda (e: any) { e.stopPropagation(); }}
                onSubmit={save_paste}
            >
                <h2>Paste notes</h2>
                <label className="field">Title<input
                        className="input"
                        value={pasteTitle}
                        placeholder="e.g. Lecture 3: Photosynthesis"
                        onInput={lambda (e: any) { pasteTitle = e.target.value; }}
                    /></label>
                <label className="field">Notes<textarea
                        className="textarea"
                        value={pasteText}
                        placeholder="Paste your lecture notes here…"
                        onInput={lambda (e: any) { pasteText = e.target.value; }}
                    ></textarea></label>
                <div className="row">
                    <span className="spacer"></span>
                    <button
                        className="btn"
                        type="button"
                        onClick={lambda { pasting = False; }}
                    >Cancel</button>
                    <button
                        className="btn primary"
                        type="submit"
                        disabled={pasteText.strip() == ""}
                    >Add notes</button>
                </div>
            </form>
        </div>;
    }

    busy = busyId != "";
    zone = <div
        className={"dropzone over" if over else "dropzone"}
        onDragOver={lambda (e: any) {
            e.preventDefault();
            over = True;
        }}
        onDragLeave={lambda { over = False; }}
        onDrop={dropped}
    >
        <div className="big">⬆️</div>
        <div><strong>Drop lecture notes here</strong> or choose files</div>
        <div
            className="muted small"
            style={{"margin": "0.3rem 0 0.8rem"}}
        >PDF, plain text (.txt, .md), or photos of handwritten notes and whiteboards (.jpg, .png, .webp)</div>
        <div className="row" style={{"justifyContent": "center"}}>
            <button
                className="btn primary"
                disabled={busy}
                onClick={lambda { picker.current.click(); }}
            >Choose files</button>
            <button
                className="btn"
                disabled={busy}
                onClick={lambda { pasting = True; }}
            >Paste text</button>
            <button
                className="btn"
                disabled={busy}
                onClick={lambda { camera.current.click(); }}
            >📷 Photo</button>
        </div>
        <input
            ref={camera}
            type="file"
            accept="image/*"
            capture="environment"
            style={{"display": "none"}}
            onChange={picked}
        />
        <input
            ref={picker}
            type="file"
            multiple={True}
            accept=".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif"
            style={{"display": "none"}}
            onChange={picked}
        />
        {<div className="muted small" style={{"marginTop": "0.6rem"}}>Waiting: {", ".join(
                queue
            )}</div>
            if len(queue) > 0
            else None}
    </div>;

    if loading {
        return <Spinner label="Loading notes…" />;
    }
    if error != "" {
        return <ErrorBox
            message={error}
            onRetry={lambda { asyncio.create_task(load()); }}
            title="Could not load notes."
        />;
    }
    return <div>
        {zone}
        {<ErrorBox message={uploadErr} title="Upload problem." /> if uploadErr != "" else None}
        {<div style={{"marginTop": "1rem"}}>
            <EmptyState
                icon="🗒️"
                title="Upload your first notes to get started"
                text="StudyGraph reads your notes, pulls out the key concepts and links them into a knowledge graph you can quiz yourself on."
            />
        </div>
            if len(notes) == 0
            else <div className="note-list">{items}</div>}
        {viewer}
        {paster}
    </div>;
}

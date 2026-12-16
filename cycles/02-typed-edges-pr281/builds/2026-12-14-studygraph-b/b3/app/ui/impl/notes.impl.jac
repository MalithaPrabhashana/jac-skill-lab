impl guess_type(name: str, given: str) -> str {
    lower = name.lower();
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
    if lower.endswith(".md") or lower.endswith(".markdown") {
        return "text/markdown";
    }
    if lower.endswith(".txt") or lower.endswith(".text") {
        return "text/plain";
    }
    if given in [
        "application/pdf",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
        "text/plain",
        "text/markdown",
    ]
    {
        return given;
    }
    return "";
}

impl title_of(name: str) -> str {
    dot = name.rfind(".");
    base = name[:dot] if dot > 0 else name;
    return base.replace("_", " ").replace("-", " ").strip() or "Untitled note";
}

impl kind_icon(kind: str) -> str {
    if kind == "pdf" {
        return "📕";
    }
    if kind == "image" {
        return "🖼️";
    }
    return "📝";
}

impl kind_label(kind: str) -> str {
    if kind == "pdf" {
        return "PDF";
    }
    if kind == "image" {
        return "Photo";
    }
    return "Text";
}

impl NotesTab(courseId: str, onChanged: any) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loaded: bool = False;
    has error: str = "";
    has over: bool = False;
    has uploading: int = 0;
    has upload_error: str = "";
    has progress: dict[str, Progress] = {};
    has live: Ref[dict[str, Progress]] = Ref(empty_progress());
    has show_paste: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has saving: bool = False;
    has viewing: NoteDetail | None = None;
    has view_busy: bool = False;
    has view_error: str = "";
    has picker: Ref[any] = Ref(None);

    async def load {
        try {
            found: list[NoteInfo] = await list_notes(courseId);
            notes = found;
            error = "";
        } except RemoteError as err {
            error = error_text(err);
        }
        loaded = True;
    }

    async can with [courseId] entry {
        loaded = False;
        notes = [];
        live.current = empty_progress();
        progress = {};
        await load();
    }

    def set_progress(nid: str, p: Progress) {
        current: dict[str, Progress] = live.current or {};
        changed = dict(current);
        changed[nid] = p;
        live.current = changed;
        progress = changed;
    }

    async def process(nid: str) {
        set_progress(nid, Progress(stage="queued", label="Starting…", percent=5));
        try {
            async for item in process_note(nid) {
                p: Progress = item;
                set_progress(nid, p);
            }
        } except RemoteError as err {
            set_progress(
                nid,
                Progress(
                    stage="error", label="Processing failed", percent=100, error=error_text(err)
                ),
            );
        }
        await load();
        onChanged();
    }

    async def upload_files(files: any) {
        upload_error = "";
        count: int = files.length;
        made: list[str] = [];
        problems: list[str] = [];
        uploading = count;
        for i in range(count) {
            f: any = files[i];
            name: str = f.name;
            size: int = f.size;
            ctype = guess_type(name, str(f.type));
            if ctype == "" {
                problems.append(
                    name
                        + ": only PDF, text (.txt, .md) and image files (PNG, JPEG, WebP, GIF) can "
                            "be uploaded",
                );
                continue;
            }
            if size > 20000000 {
                problems.append(name + ": the file is larger than 20 MB");
                continue;
            }
            try {
                info: NoteInfo = await add_file_note(courseId, title_of(name), File(f, ctype));
                made.append(info.id);
                set_progress(
                    info.id,
                    Progress(stage="queued", label="Uploaded. Waiting to be read…", percent=5),
                );
            } except RemoteError as err {
                problems.append(name + ": " + error_text(err));
            }
        }
        uploading = 0;
        if problems {
            upload_error = "; ".join(problems);
        }
        await load();
        onChanged();
        for nid in made {
            await process(nid);
        }
    }

    async def picked(e: any) {
        files: any = e.target.files;
        if files is not None and files.length > 0 {
            await upload_files(files);
        }
        e.target.value = "";
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        files: any = e.dataTransfer.files;
        if files is not None and files.length > 0 {
            await upload_files(files);
        }
    }

    async def save_paste(e: any) {
        e.preventDefault();
        if paste_text.strip() == "" {
            upload_error = "Paste or type some notes first.";
            return;
        }
        saving = True;
        upload_error = "";
        try {
            info: NoteInfo = await add_text_note(
                courseId, paste_title.strip() or "Pasted notes", paste_text
            );
            paste_title = "";
            paste_text = "";
            show_paste = False;
            saving = False;
            await load();
            onChanged();
            await process(info.id);
        } except RemoteError as err {
            saving = False;
            upload_error = error_text(err);
        }
    }

    async def open_note(nid: str) {
        view_busy = True;
        view_error = "";
        try {
            detail: NoteDetail = await get_note(nid);
            viewing = detail;
        } except RemoteError as err {
            view_error = error_text(err);
        }
        view_busy = False;
    }

    async def remove_note(nid: str, title: str) {
        if not window.confirm(
            "Delete “" + title + "”? Concepts that only this note taught are removed too."
        ) {
            return;
        }
        try {
            await delete_note(nid);
            viewing = None;
            await load();
            onChanged();
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    def status_part(n: NoteInfo) -> JsxElement {
        p: Progress | None = progress.get(n.id);
        if p is not None and p.stage not in ["done", "error", "busy"] {
            return <div className="progress-line">
                <div className="row small muted">
                    <span className="spinner" />
                    {p.label}
                    <span className="spacer" />
                    {str(p.percent) + "%"}
                </div>
                <div className="bar" style={{"marginTop": "6px"}}>
                    <span style={{"width": str(p.percent) + "%", "background": "var(--accent)"}} />
                </div>
            </div>;
        }
        if n.status == "ready" {
            return <div className="row wrap small" style={{"marginTop": "6px"}}>
                <span className="badge strong">✓ Ready</span>
                <span className="muted">
                    {str(n.concepts) + " concepts · " + str(n.chars) + " characters"}
                </span>
                {<span className="muted tiny">{"⚠️ " + n.error}</span> if n.error != "" else None}
            </div>;
        }
        if n.running {
            return <div className="row small muted" style={{"marginTop": "6px"}}><span
                    className="spinner"
                />Being processed…</div>;
        }
        if n.status == "failed" {
            return <div className="progress-line">
                <ErrorBox
                    message={n.error}
                    onRetry={lambda { process(n.id) }}
                    title="Could not process these notes"
                />
            </div>;
        }
        if n.status == "uploaded" {
            return <div className="row small" style={{"marginTop": "6px"}}>
                <span className="badge">Not processed yet</span>
                <button className="btn sm" onClick={lambda { process(n.id) }}>Process now</button>
            </div>;
        }
        return <div className="row small" style={{"marginTop": "6px"}}>
            <span className="badge learning">Interrupted</span>
            <span className="muted">Processing stopped before it finished.</span>
            <button className="btn sm" onClick={lambda { process(n.id) }}>Retry</button>
        </div>;
    }

    modal: JsxElement | None = None;
    if viewing is not None {
        v: NoteDetail = viewing;
        modal = <div className="modal-back" onClick={lambda { viewing = None; }}>
            <div className="modal" onClick={lambda (e: any) { e.stopPropagation(); }}>
                <div className="modal-head">
                    <span style={{"fontSize": "22px"}}>{kind_icon(v.info.kind)}</span>
                    <div style={{"flex": "1", "minWidth": "0"}}>
                        <h3>{v.info.title}</h3>
                        <div className="muted tiny">
                            {kind_label(v.info.kind) + " · added " + ago(v.info.created)}
                        </div>
                    </div>
                    {<a
                        className="btn sm"
                        href={v.info.file_url}
                        target="_blank"
                        rel="noreferrer"
                    >Open original</a>
                        if v.info.file_url != ""
                        else None}
                    <button
                        className="btn ghost icon"
                        title="Close"
                        onClick={lambda { viewing = None; }}
                    >✕</button>
                </div>
                <div className="modal-body stack">
                    {<div>
                        <h4 className="muted small" style={{"marginBottom": "8px"}}>
                            {"Concepts from this note (" + str(len(v.concepts)) + ")"}
                        </h4>
                        <div className="chips">
                            {[<span key={c} className="chip">{c}</span> for c in v.concepts]}
                        </div>
                    </div>
                        if v.concepts
                        else None}
                    <div>
                        <h4 className="muted small" style={{"marginBottom": "8px"}}>
                            {"Text read from the note" if v.info.kind != "text" else "Note text"}
                        </h4>
                        {<div className="note-text">{v.text}</div>
                            if v.text != ""
                            else <div
                                className="muted small"
                            >No text has been read from this note yet.</div>}
                    </div>
                    {<img
                        src={v.info.file_url}
                        alt={v.info.title}
                        style={{"maxWidth": "100%", "borderRadius": "8px", "border": "1px solid var(--border)"}}
                    />
                        if v.info.kind == "image" and v.info.file_url != ""
                        else None}
                </div>
            </div>
        </div>;
    }

    upload_card = <div className="grid-2">
        <div
            className={"dropzone" + (" over" if over else "")}
            onClick={lambda { picker.current.click(); }}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda { over = False; }}
            onDrop={dropped}
            role="button"
            tabIndex={0}
        >
            <div className="big">⬆️</div>
            <div style={{"fontWeight": "650"}}>
                {"Uploading…" if uploading > 0 else "Drop files here or click to upload"}
            </div>
            <div
                className="muted small"
            >PDF, text (.txt, .md) or photos of handwritten notes and whiteboards · up to 20 MB</div>
            <input
                ref={picker}
                type="file"
                multiple={True}
                accept=".pdf,.txt,.md,.markdown,image/png,image/jpeg,image/webp,image/gif"
                style={{"display": "none"}}
                onChange={picked}
            />
        </div>
        {<form className="card stack" onSubmit={save_paste}>
            <input
                className="input"
                placeholder="Title, e.g. Lecture 3: Enzymes"
                value={paste_title}
                onInput={lambda (e: any) { paste_title = e.target.value; }}
            />
            <textarea
                className="textarea"
                rows={6}
                placeholder="Paste or type your notes here…"
                value={paste_text}
                onInput={lambda (e: any) { paste_text = e.target.value; }}
            />
            <div className="row">
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Add notes"}
                </button>
                <button
                    className="btn ghost"
                    type="button"
                    onClick={lambda { show_paste = False; }}
                >Cancel</button>
            </div>
        </form>
            if show_paste
            else <button
                className="dropzone"
                style={{"font": "inherit", "color": "inherit"}}
                onClick={lambda { show_paste = True; }}
            >
                <div className="big">✍️</div>
                <div style={{"fontWeight": "650"}}>Paste or type notes</div>
                <div className="muted small">Add notes as plain text</div>
            </button>}
    </div>;

    listing: JsxElement = <Spinner label="Loading notes…" center={True} />;
    if loaded and error != "" {
        listing = <ErrorBox message={error} onRetry={load} title="Could not load notes" />;
    } elif loaded and not notes {
        listing = <Empty
            icon="📄"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file, a photo of your handwritten notes or the whiteboard. StudyGraph reads them, pulls out the key concepts and links them into a map."
        />;
    } elif loaded {
        listing = <div className="note-list">
            {[
                <div key={n.id} className="card note-card">
                    <div className="note-icon">{kind_icon(n.kind)}</div>
                    <div className="note-body">
                        <div className="row">
                            <div className="note-title">{n.title}</div>
                            <span className="badge">{kind_label(n.kind)}</span>
                        </div>
                        <div className="muted tiny">{"Added " + ago(n.created)}</div>
                        {status_part(n)}
                    </div>
                    <div className="row">
                        <button
                            className="btn sm"
                            onClick={lambda { open_note(n.id) }}
                            disabled={view_busy}
                        >View</button>
                        <button
                            className="btn ghost icon danger"
                            title="Delete note"
                            onClick={lambda { remove_note(n.id, n.title) }}
                        >🗑️</button>
                    </div>
                </div>
                for n in notes
            ]}
        </div>;
    }

    return <div className="stack" style={{"maxWidth": "980px", "margin": "0 auto"}}>
        {upload_card}
        {<ErrorBox message={upload_error} title="Some notes were not added" />
            if upload_error != ""
            else None}
        {<ErrorBox message={view_error} title="Could not open the note" />
            if view_error != ""
            else None}
        <div className="row" style={{"marginTop": "8px"}}>
            <h3 style={{"fontSize": "16px"}}>Your notes</h3>
            <span className="muted small">{"(" + str(len(notes)) + ")" if loaded else ""}</span>
        </div>
        {listing}
        {modal}
    </div>;
}

impl empty_progress -> dict[str, Progress] {
    nothing: dict[str, Progress] = {};
    return nothing;
}

impl ctype_for(name: str, given: str) -> str {
    lower = name.lower();
    if lower.endswith(".pdf") {
        return "application/pdf";
    }
    if lower.endswith(".txt") or lower.endswith(".md") or lower.endswith(".markdown") {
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

impl stem(name: str) -> str {
    dot = name.rfind(".");
    return name[:dot] if dot > 0 else name;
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

impl NotesTab(courseId: str) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has mode: str = "file";
    has picked: list[any] = [];
    has title: str = "";
    has pasted: str = "";
    has uploading: bool = False;
    has uploadError: str = "";
    has running: dict[str, Progress] = {};
    has viewing: NoteInfo | None = None;
    has viewText: str = "";
    has viewLoading: bool = False;
    has dragging: bool = False;
    has inputRef: Ref[any] = Ref(None);

    async def load {
        try {
            found: list[NoteInfo] = await list_notes(courseId);
            notes = found;
            error = "";
        } except Exception as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def set_running(id: str, p: Progress | None) {
        nxt: dict[str, Progress] = {};
        for (k, v) in running.items() {
            if k != id {
                nxt[k] = v;
            }
        }
        if p is not None {
            nxt[id] = p;
        }
        running = nxt;
    }

    def replace_note(n: NoteInfo) {
        found = False;
        out: list[NoteInfo] = [];
        for x in notes {
            if x.id == n.id {
                out.append(n);
                found = True;
            } else {
                out.append(x);
            }
        }
        if not found {
            out = [n] + out;
        }
        notes = out;
    }

    async def run(id: str) {
        set_running(id, Progress(stage="start", message="Starting…", pct=2));
        last: Progress | None = None;
        try {
            async for step in process_note(courseId, id) {
                p: Progress = step;
                last = p;
                set_running(id, p);
                if p.note is not None {
                    replace_note(p.note);
                }
            }
        } except Exception as e {
            set_running(id, Progress(stage="failed", message=error_text(e), error=error_text(e)));
        }
        if last is not None and last.error == "" {
            set_running(id, None);
        }
        await load();
        if last is not None and last.error != "" {
            set_running(id, None);
        }
        courses_changed();
    }

    def pick(files: any) {
        chosen: list[any] = [];
        for i in range(files.length) {
            chosen.append(files[i]);
        }
        picked = chosen;
        if len(chosen) == 1 and title.strip() == "" {
            title = stem(str(chosen[0].name));
        }
        uploadError = "";
    }

    async def upload {
        if uploading {
            return;
        }
        uploadError = "";
        if mode == "paste" {
            if pasted.strip() == "" {
                uploadError = "Paste some notes first.";
                return;
            }
            uploading = True;
            try {
                made: NoteInfo = await add_text_note(courseId, title, pasted);
                replace_note(made);
                pasted = "";
                title = "";
                uploading = False;
                await run(made.id);
            } except Exception as e {
                uploadError = error_text(e);
                uploading = False;
            }
            return;
        }
        if len(picked) == 0 {
            uploadError = "Choose a PDF, text file or photo first.";
            return;
        }
        uploading = True;
        made_ids: list[str] = [];
        for f in picked {
            ctype = ctype_for(str(f.name), str(f.type));
            if ctype not in [
                "application/pdf",
                "text/plain",
                "image/png",
                "image/jpeg",
                "image/webp",
                "image/gif",
            ]
            {
                uploadError = f"“{f.name}” is not a PDF, text file or PNG/JPEG/WebP/GIF image.";
                continue;
            }
            if f.size > 20000000 {
                uploadError = f"“{f.name}” is larger than 20 MB.";
                continue;
            }
            try {
                name = title.strip()
                    if len(picked) == 1 and title.strip() != ""
                    else stem(str(f.name));
                made: NoteInfo = await upload_note(courseId, name, File(f, ctype));
                replace_note(made);
                made_ids.append(made.id);
            } except Exception as e {
                uploadError = f"“{f.name}”: {error_text(e)}";
            }
        }
        picked = [];
        title = "";
        if inputRef.current is not None {
            inputRef.current.value = "";
        }
        uploading = False;
        for id in made_ids {
            await run(id);
        }
    }

    async def remove_note(n: NoteInfo) {
        if not window.confirm(
            f"Delete “{n.title}”? Concepts found only in this note are removed too."
        ) {
            return;
        }
        try {
            await delete_note(courseId, n.id);
            notes = [x for x in notes if x.id != n.id];
            courses_changed();
        } except Exception as e {
            error = error_text(e);
        }
    }

    async def view(n: NoteInfo) {
        viewing = n;
        viewText = "";
        viewLoading = True;
        try {
            text: str = await note_text(courseId, n.id);
            viewText = text;
        } except Exception as e {
            viewText = "Could not load the text: " + error_text(e);
        }
        viewLoading = False;
    }

    def on_drop(e: any) {
        e.preventDefault();
        dragging = False;
        mode = "file";
        pick(e.dataTransfer.files);
    }

    def status_badge(n: NoteInfo) -> JsxElement {
        if n.id in running {
            return <span className="badge badge-blue">Processing</span>;
        }
        if n.status == "ready" {
            return <span className="badge badge-green">Ready</span>;
        }
        if n.status == "failed" {
            return <span className="badge badge-red">Failed</span>;
        }
        if n.status == "processing" and n.busy {
            return <span className="badge badge-blue">Processing</span>;
        }
        if n.status == "processing" {
            return <span className="badge badge-yellow">Interrupted</span>;
        }
        return <span className="badge">Not processed</span>;
    }

    def note_card(n: NoteInfo) -> JsxElement {
        p = running.get(n.id, None);
        stuck = n.id not in running and not n.busy and n.status != "ready";
        return <article key={n.id} className="card note-card">
            <div className="note-top">
                {<img className="note-thumb" src={n.file.url()} alt="" />
                    if n.kind == "image" and n.file is not None
                    else <span className="note-icon" aria-hidden="true">{kind_icon(n.kind)}</span>}
                <div className="note-main">
                    <div className="note-title">{n.title}</div>
                    <div className="note-meta muted small">
                        <span>{n.kind.upper()}</span>
                        <span>{when(n.created)}</span>
                        {<span>{f"{n.chars:,}"} chars</span> if n.chars > 0 else None}
                        {<span>{n.concepts} concepts</span> if n.status == "ready" else None}
                    </div>
                </div>
                {status_badge(n)}
            </div>
            {<div className="progress-block">
                <div className="progress">
                    <div className="progress-fill" style={{"width": f"{p.pct}%"}}></div>
                </div>
                <div className="small muted">{p.message}</div>
            </div>
                if p is not None and p.error == ""
                else None}
            {<ErrorBox message={p.error} /> if p is not None and p.error != "" else None}
            {<ErrorBox message={n.error} onRetry={lambda { run(n.id) }} retryLabel="Retry" />
                if p is None and n.status == "failed" and n.error != ""
                else None}
            {<div className="warn-box">Processing stopped before it finished. <button
                    className="btn btn-small"
                    onClick={lambda { run(n.id) }}
                >Resume</button></div>
                if p is None and stuck and n.status != "failed"
                else None}
            {<p className="note-preview">{n.preview}{"…" if n.chars > len(n.preview) else ""}</p>
                if n.preview != "" and p is None
                else None}
            <div className="note-actions">
                <button
                    className="btn btn-ghost btn-small"
                    disabled={n.chars == 0}
                    onClick={lambda { view(n) }}
                >View text</button>
                {<button
                    className="btn btn-ghost btn-small"
                    onClick={lambda { run(n.id) }}
                >Process again</button>
                    if n.status == "ready" and p is None
                    else None}
                <button
                    className="btn btn-ghost btn-small danger"
                    disabled={p is not None}
                    onClick={lambda { remove_note(n) }}
                >Delete</button>
            </div>
        </article>;
    }

    return <div className="notes-tab">
        <div className="card upload-card">
            <div className="seg">
                <button
                    className={"seg-btn" + (" active" if mode == "file" else "")}
                    onClick={lambda { mode = "file"; }}
                >Upload files</button>
                <button
                    className={"seg-btn" + (" active" if mode == "paste" else "")}
                    onClick={lambda { mode = "paste"; }}
                >Paste text</button>
            </div>
            {<label
                className={"dropzone" + (" dragging" if dragging else "")}
                onDragOver={lambda (e: any) {
                    e.preventDefault();
                    dragging = True;
                }}
                onDragLeave={lambda { dragging = False; }}
                onDrop={on_drop}
            >
                <input
                    ref={inputRef}
                    type="file"
                    multiple
                    accept=".pdf,.txt,.md,image/png,image/jpeg,image/webp,image/gif"
                    onChange={lambda (e: any) { pick(e.target.files); }}
                />
                <span className="dz-icon" aria-hidden="true">⬆</span>
                <span><strong>Choose files</strong> or drop them here</span>
                <span
                    className="muted small"
                >PDF, text, or a photo of handwritten notes or a whiteboard (PNG, JPEG, WebP), up to 20 MB</span>
                {<span className="dz-picked">{", ".join([str(f.name) for f in picked])}</span>
                    if len(picked) > 0
                    else None}
            </label>
                if mode == "file"
                else <textarea
                    className="paste"
                    rows={8}
                    value={pasted}
                    placeholder="Paste your lecture notes here…"
                    onInput={lambda (e: any) { pasted = e.target.value; }}
                ></textarea>}
            <div className="upload-row">
                {<input
                    className="title-input"
                    value={title}
                    maxLength={120}
                    placeholder="Title (optional), e.g. Lecture 3: Cell membranes"
                    onInput={lambda (e: any) { title = e.target.value; }}
                />
                    if mode == "paste" or len(picked) <= 1
                    else None}
                <button className="btn btn-primary" disabled={uploading} onClick={upload}>
                    {<Spinner /> if uploading else None}
                    {" Uploading…" if uploading else "Upload & process"}
                </button>
            </div>
            {<div className="form-error" role="alert">{uploadError}</div>
                if uploadError != ""
                else None}
        </div>
        {<Spinner label="Loading notes…" /> if loading else None}
        {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
        {<EmptyState
            icon="🗒"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file, a photo of your handwritten notes, or paste text. StudyGraph reads them and pulls out the key concepts."
        />
            if not loading and error == "" and len(notes) == 0
            else None}
        <div className="note-list">{[note_card(n) for n in notes]}</div>
        {<div className="modal-back" onClick={lambda { viewing = None; }}>
            <div
                className="modal"
                role="dialog"
                aria-label={viewing.title}
                onClick={lambda (e: any) { e.stopPropagation(); }}
            >
                <div className="modal-head">
                    <h3>{viewing.title}</h3>
                    <button
                        className="icon-btn"
                        aria-label="Close"
                        onClick={lambda { viewing = None; }}
                    >✕</button>
                </div>
                {<Spinner label="Loading…" />
                    if viewLoading
                    else <pre className="note-text">{viewText}</pre>}
            </div>
        </div>
            if viewing is not None
            else None}
    </div>;
}

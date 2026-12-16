impl NotesTab(courseId: str, onChange: Callable[[], None]) -> JsxElement {
    has notes: list[NoteView] = [];
    has loading: bool = True;
    has error: str = "";
    has steps: dict[str, Step] = {};
    has over: bool = False;
    has pasting: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has upload_error: str = "";
    has busy: bool = False;
    has opened: NoteDetail | None = None;
    has opening: bool = False;
    has picker: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            got: list[NoteView] = await list_notes(courseId);
            notes = got;
        } except Exception as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        notes = [];
        await load();
    }

    def set_step(note_id: str, step: Step) {
        table = dict(steps);
        table[note_id] = step;
        steps = table;
    }

    async def run(note_id: str) {
        set_step(note_id, Step(stage="queued", label="Starting…", percent=3));
        try {
            async for got in process_note(courseId, note_id) {
                step: Step = got;
                set_step(note_id, step);
            }
        } except RemoteError as err {
            set_step(
                note_id,
                Step(stage="error", label="Failed", percent=100, done=True, error=error_text(err)),
            );
        }
        await load();
        onChange();
    }

    async def send(title: str, text: str, chosen: any) {
        made: NoteView = await add_note(courseId, title, text, chosen);
        notes = [made] + notes;
        await run(made.id);
    }

    async def take_files(files: any) {
        upload_error = "";
        count = int(files.length);
        if count == 0 {
            return;
        }
        busy = True;
        for i in range(count) {
            blob: any = files[i];
            name = str(blob.name);
            ctype = str(blob.type).lower();
            lower = name.lower();
            base = name.rsplit(".", 1)[0] if "." in name else name;
            try {
                if ctype.startswith("text/")
                    or lower.endswith(".txt")
                    or lower.endswith(".md")
                    or lower.endswith(".markdown")
                {
                    content: str = await blob.text();
                    await send(base, content, None);
                } elif ctype == "application/pdf" or lower.endswith(".pdf") {
                    await send(base, "", File(blob, "application/pdf"));
                } elif ctype in ["image/png", "image/jpeg", "image/webp", "image/gif"] {
                    await send(base, "", File(blob, ctype));
                } elif ctype.startswith("image/") {
                    upload_error = f"“{name}” is a {ctype} image, which can't be read. Use a PNG, "
                        f"JPEG or WebP photo.";
                } else {
                    upload_error = f"“{name}” isn't a supported file. Upload a PDF, a .txt/.md "
                        f"text file, or a photo (PNG, JPEG, WebP).";
                }
            } except Exception as err {
                upload_error = f"Could not upload “{name}”: " + error_text(err);
            }
        }
        busy = False;
    }

    async def picked(e: any) {
        files: any = e.target.files;
        await take_files(files);
        e.target.value = "";
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        files: any = e.dataTransfer.files;
        await take_files(files);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        if paste_text.strip() == "" {
            upload_error = "Paste or type some notes first.";
            return;
        }
        busy = True;
        upload_error = "";
        title = paste_title.strip() or "Typed notes";
        text = paste_text;
        try {
            pasting = False;
            paste_title = "";
            paste_text = "";
            await send(title, text, None);
        } except Exception as err {
            upload_error = error_text(err);
        }
        busy = False;
    }

    async def remove(note_id: str) {
        if not window.confirm(
            "Delete this note? Concepts that only came from it are removed too."
        ) {
            return;
        }
        try {
            await delete_note(courseId, note_id);
            notes = [n for n in notes if n.id != note_id];
            onChange();
        } except Exception as err {
            error = error_text(err);
        }
    }

    async def open_note(note_id: str) {
        opening = True;
        try {
            got: NoteDetail = await get_note(courseId, note_id);
            opened = got;
        } except Exception as err {
            error = error_text(err);
        }
        opening = False;
    }

    def kind_icon(kind: str) -> str {
        if kind == "pdf" {
            return "📄";
        }
        if kind == "image" {
            return "🖼️";
        }
        return "📝";
    }

    def status_part(n: NoteView) -> any {
        live = steps.get(n.id, None);
        if live is not None and not live.done {
            return <div className="stack" style={{"gap": "0.3rem"}}>
                <div className="row small">
                    <span className="spinner" />
                    <span>{live.label}</span>
                    <span className="spacer" />
                    <span className="muted">{live.percent}%</span>
                </div>
                <div className="progress"><div style={{"width": str(live.percent) + "%"}} /></div>
            </div>;
        }
        if n.status == "failed" {
            return <ErrorBox
                message={n.error or "Processing failed."}
                onRetry={lambda { run(n.id) }}
            />;
        }
        if n.status == "processing" {
            return <div className="row small muted">
                <span>⏸ Processing was interrupted.</span>
                <span className="spacer" />
                <button className="btn sm" onClick={lambda { run(n.id) }}>Resume</button>
            </div>;
        }
        return <div className="row small muted">
            <span>✅ Ready</span>
            <span>· {n.concepts} concepts</span>
            <span>· {n.chars} characters</span>
        </div>;
    }

    cards = [
        <div key={n.id} className="card note-card">
            <div className="row" style={{"alignItems": "flex-start", "flexWrap": "nowrap"}}>
                <span style={{"fontSize": "1.3rem"}}>{kind_icon(n.kind)}</span>
                <span className="title spacer">{n.title}</span>
                <button
                    className="btn ghost sm danger"
                    aria-label="Delete note"
                    title="Delete note"
                    onClick={lambda { remove(n.id) }}
                >🗑</button>
            </div>
            {<img className="thumb" src={n.file.url()} alt={n.title} />
                if n.file is not None and n.kind == "image"
                else None}
            {<p className="preview">{n.preview}</p> if n.preview != "" else None}
            {status_part(n)}
            <div className="row">
                <button
                    className="btn sm"
                    onClick={lambda { open_note(n.id) }}
                    disabled={n.status != "ready"}
                >Open</button>
                {<a
                    className="btn sm ghost"
                    href={n.file.url()}
                    target="_blank"
                    rel="noreferrer"
                >Original file</a>
                    if n.file is not None
                    else None}
                <span className="spacer" />
                <span className="muted small">
                    {new(Date, n.created * 1000).toLocaleDateString()}
                </span>
            </div>
        </div>
        for n in notes
    ];

    viewer: any = None;
    if opened is not None {
        viewer = <div className="modal-back" onClick={lambda { opened = None; }}>
            <div className="card modal stack" onClick={lambda (e: any) { e.stopPropagation(); }}>
                <div className="row">
                    <h2 style={{"margin": "0"}} className="spacer">{opened.note.title}</h2>
                    <button className="btn ghost sm" onClick={lambda { opened = None; }}>✕</button>
                </div>
                {<div className="chips">
                    {[<span key={c} className="chip">{c}</span> for c in opened.concept_names]}
                </div>
                    if len(opened.concept_names) > 0
                    else None}
                <div className="note-text">{opened.text}</div>
            </div>
        </div>;
    }

    return <div className="stack" style={{"gap": "1rem"}}>
        <div
            className={"dropzone over" if over else "dropzone"}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda { over = False; }}
            onDrop={dropped}
            onClick={lambda { picker.current.click(); }}
        >
            <div style={{"fontSize": "1.8rem"}}>⬆️</div>
            <b>Drop lecture notes here, or click to choose files</b>
            <p
                className="muted small"
                style={{"margin": "0.3rem 0 0"}}
            >PDF, plain text / Markdown, or photos of handwritten notes and whiteboards (PNG, JPEG, WebP). Up to 20 MB each.</p>
            <input
                ref={picker}
                type="file"
                multiple={True}
                accept=".pdf,.txt,.md,.markdown,text/plain,application/pdf,image/png,image/jpeg,image/webp"
                style={{"display": "none"}}
                onChange={picked}
                onClick={lambda (e: any) { e.stopPropagation(); }}
            />
        </div>
        <div className="row">
            <button className="btn sm" onClick={lambda { pasting = not pasting; }}>
                {"Close" if pasting else "✍️ Type or paste notes"}
            </button>
            {<span className="row muted small"><span className="spinner" />Uploading…</span>
                if busy
                else None}
        </div>
        {<form className="card stack" onSubmit={save_paste}>
            <input
                className="input"
                placeholder="Title (optional)"
                value={paste_title}
                maxLength={120}
                onInput={lambda (e: any) { paste_title = e.target.value; }}
            />
            <textarea
                className="input"
                rows={8}
                placeholder="Paste your lecture notes here…"
                value={paste_text}
                onInput={lambda (e: any) { paste_text = e.target.value; }}
            />
            <div className="row">
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy}
                >Save and process</button>
            </div>
        </form>
            if pasting
            else None}
        <ErrorBox message={upload_error} />
        <ErrorBox message={error} onRetry={load} />
        {<Spinner label="Loading notes…" /> if loading else None}
        {<EmptyState
            icon="📝"
            title="Upload your first notes to get started"
            text="StudyGraph reads your notes, pulls out the key concepts and links them into a map you can quiz yourself on."
        />
            if not loading and error == "" and len(notes) == 0
            else <div className="note-grid">{cards}</div>}
        {<Spinner label="Opening note…" /> if opening else None}
        {viewer}
    </div>;
}

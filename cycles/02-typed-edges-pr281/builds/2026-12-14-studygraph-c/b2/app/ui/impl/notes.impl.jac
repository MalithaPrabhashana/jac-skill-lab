impl type_of(name: str, given: str) -> str {
    lower = name.lower();
    if given != "" and given != "application/octet-stream" {
        if given == "image/jpg" {
            return "image/jpeg";
        }
        return given;
    }
    if lower.endswith(".pdf") {
        return "application/pdf";
    }
    if lower.endswith(".md") or lower.endswith(".markdown") {
        return "text/markdown";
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
    return "text/plain";
}

impl title_of(name: str) -> str {
    dot = name.rfind(".");
    base = name[:dot] if dot > 0 else name;
    return base.replace("_", " ").replace("-", " ");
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

impl NoteViewer(courseId: str, noteId: str, onClose: any) -> JsxElement {
    has loading: bool = True;
    has error: str = "";
    has data: NoteText | None = None;

    async def load {
        loading = True;
        error = "";
        try {
            got: NoteText = await note_text(courseId, noteId);
            data = got;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    inner: any = None;
    if loading {
        inner = <Spinner label="Opening note" />;
    } elif error != "" {
        inner = <ErrorBox message={error} onRetry={load} />;
    } elif data is not None {
        inner = <div>
            <h2 className="modal-title">{data.title}</h2>
            {<div className="chips">
                {[<span key={c} className="chip">{c}</span> for c in data.concepts]}
            </div>
                if len(data.concepts) > 0
                else None}
            {<a href={data.file_url} target="_blank" rel="noreferrer" className="note-image">
                <img src={data.file_url} alt={"Photo of " + data.title} />
            </a>
                if data.file_url != ""
                else None}
            <pre className="note-text">
                {data.text if data.text != "" else "This note has not been read yet."}
            </pre>
        </div>;
    }
    return <div className="modal-back" onClick={onClose}>
        <div
            className="modal"
            role="dialog"
            aria-modal="true"
            onClick={lambda (e: any) { e.stopPropagation(); }}
        >
            <button className="icon-btn modal-close" onClick={onClose} aria-label="Close">✕</button>
            {inner}
        </div>
    </div>;
}

impl NotesTab(courseId: str, onChanged: any, onGo: any) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has mode: str = "file";
    has title: str = "";
    has pasted: str = "";
    has busy: bool = False;
    has formError: str = "";
    has dragging: bool = False;
    has steps: dict[str, ProcessStep] = {};
    has live: Ref[dict[str, ProcessStep]] = Ref(None);
    has viewing: str = "";
    has picker: Ref[any] = Ref(None);

    async def load {
        loading = True;
        error = "";
        try {
            got: list[NoteInfo] = await list_notes(courseId);
            notes = got;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async def reload_quietly {
        try {
            got: list[NoteInfo] = await list_notes(courseId);
            notes = got;
        } except RemoteError as e {
            print("reload failed", e);
        }
        await onChanged();
    }

    async can with entry {
        await load();
    }

    def set_step(nid: str, step: ProcessStep) {
        d: dict[str, ProcessStep] = {};
        held = live.current;
        if held is not None {
            for (k, v) in held.items() {
                d[k] = v;
            }
        }
        d[nid] = step;
        live.current = d;
        steps = d;
    }

    async def process(nid: str) {
        set_step(nid, ProcessStep(stage="start", message="Starting", percent=3));
        try {
            async for s in process_note(courseId, nid) {
                step: ProcessStep = s;
                set_step(nid, step);
            }
        } except RemoteError as e {
            set_step(
                nid,
                ProcessStep(
                    stage="failed",
                    message=f"Processing stopped: {error_text(e)}",
                    percent=100,
                    failed=True,
                ),
            );
        }
        await reload_quietly();
    }

    async def upload_files(files: any) {
        count = files.length;
        if count == 0 {
            return;
        }
        busy = True;
        formError = "";
        made: list[NoteInfo] = [];
        for i in range(count) {
            f = files[i];
            if f.size > 20000000 {
                formError = f"“{f.name}” is larger than 20 MB.";
                continue;
            }
            given_title = title.strip() if count == 1 and title.strip() != "" else title_of(f.name);
            try {
                info: NoteInfo = await add_note(
                    courseId, given_title, File(f, type_of(f.name, f.type))
                );
                made = made + [info];
            } except RemoteError as e {
                formError = f"Could not upload “{f.name}”: {error_text(e)}";
            }
        }
        title = "";
        busy = False;
        if picker.current is not None {
            picker.current.value = "";
        }
        notes = notes + made;
        await onChanged();
        for info in made {
            await process(info.id);
        }
    }

    async def picked(e: any) {
        await upload_files(e.target.files);
    }

    async def dropped(e: any) {
        e.preventDefault();
        dragging = False;
        await upload_files(e.dataTransfer.files);
    }

    async def save_text(e: any) {
        e.preventDefault();
        if pasted.strip() == "" {
            formError = "Paste or type some notes first.";
            return;
        }
        busy = True;
        formError = "";
        try {
            info: NoteInfo = await add_text_note(courseId, title, pasted);
            notes = notes + [info];
            pasted = "";
            title = "";
            busy = False;
            await onChanged();
            await process(info.id);
        } except RemoteError as err {
            formError = error_text(err);
            busy = False;
        }
    }

    async def remove_note(nid: str, ntitle: str) {
        if not window.confirm(
            f"Delete “{ntitle}”? Concepts that only came from this note are removed too."
        ) {
            return;
        }
        try {
            await delete_note(courseId, nid);
            notes = [n for n in notes if n.id != nid];
            await onChanged();
        } except RemoteError as err {
            window.alert(error_text(err));
        }
    }

    def card(n: NoteInfo) -> JsxElement {
        step = steps.get(n.id, None);
        running = step is not None and not step.done and not step.failed;
        failed_now = step is not None and step.failed;
        status = "processing" if running else n.status;
        badge_class = "badge-"
            + ("weak" if status == "failed" else ("strong" if status == "ready" else "learning"));
        status_label = {
            "ready": "Ready",
            "failed": "Failed",
            "processing": "Processing",
            "queued": "Waiting",
        }.get(status, status);
        return <article key={n.id} className="note-card">
            <div className="note-top">
                {<img className="note-thumb" src={n.file_url} alt="" />
                    if n.file_url != ""
                    else <span className="note-icon" aria-hidden="true">{kind_icon(n.kind)}</span>}
                <div className="note-main">
                    <h3 className="note-title">{n.title}</h3>
                    <div className="muted small">{n.kind.upper()} · {short_date(
                            n.created
                        )}{f" · {n.chars:,} characters"
                            if n.chars > 0
                            else ""}{f" · {n.concepts} concepts" if n.concepts > 0 else ""}</div>
                </div>
                <span className={"badge " + badge_class}>{status_label}</span>
            </div>
            {<div className="note-progress">
                <ProgressBar percent={step.percent} failed={step.failed} />
                <div className="small muted">{step.message}</div>
            </div>
                if running
                else None}
            {<div className="form-error small">{step.message if failed_now else n.error}</div>
                if (failed_now or (status == "failed" and n.error != ""))
                else None}
            {<p className="note-preview">{n.preview}{"…" if n.chars > len(n.preview) else ""}</p>
                if n.preview != "" and not running
                else None}
            <div className="note-actions">
                <button
                    className="btn btn-ghost btn-small"
                    onClick={lambda { viewing = n.id; }}
                >View text</button>
                {<button className="btn btn-small" onClick={lambda { process(n.id) }}>
                    {"Retry" if status == "failed" else "Process"}
                </button>
                    if (status != "ready" and not running)
                    else None}
                <button
                    className="btn btn-ghost btn-small danger"
                    onClick={lambda { remove_note(n.id, n.title) }}
                    disabled={running}
                >Delete</button>
            </div>
        </article>;
    }

    uploader = <section className="panel upload-panel">
        <div className="seg">
            <button
                type="button"
                className={"seg-btn" + (" on" if mode == "file" else "")}
                onClick={lambda { mode = "file"; }}
            >Upload files</button>
            <button
                type="button"
                className={"seg-btn" + (" on" if mode == "text" else "")}
                onClick={lambda { mode = "text"; }}
            >Paste text</button>
        </div>
        <label className="field">
            <span>Title <em className="muted">(optional)</em></span>
            <input
                value={title}
                placeholder="e.g. Lecture 3 – Cell membranes"
                onInput={lambda (e: any) { title = e.target.value; }}
                maxLength={120}
            />
        </label>
        {<div
            className={"dropzone" + (" drag" if dragging else "")}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                dragging = True;
            }}
            onDragLeave={lambda { dragging = False; }}
            onDrop={dropped}
        >
            <div className="drop-icon" aria-hidden="true">⇪</div>
            <p><strong>Drop files here</strong> or choose them</p>
            <p
                className="muted small"
            >PDF, plain text or Markdown, and photos of handwritten notes or a whiteboard (PNG, JPEG, WebP). Up to 20 MB each.</p>
            <label className={"btn btn-primary" + (" disabled" if busy else "")}>
                {"Uploading…" if busy else "Choose files"}
                <input
                    ref={picker}
                    className="visually-hidden"
                    type="file"
                    multiple={True}
                    accept={ACCEPT}
                    onChange={picked}
                    disabled={busy}
                />
            </label>
        </div>
            if mode == "file"
            else <form className="paste-form" onSubmit={save_text}>
                <textarea
                    rows={8}
                    placeholder="Paste your lecture notes here…"
                    value={pasted}
                    onInput={lambda (e: any) { pasted = e.target.value; }}
                ></textarea>
                <button className="btn btn-primary" type="submit" disabled={busy}>
                    {"Saving…" if busy else "Add notes"}
                </button>
            </form>}
        {<div className="form-error" role="alert">{formError}</div> if formError != "" else None}
    </section>;

    listing: any = None;
    if loading {
        listing = <Spinner label="Loading notes" />;
    } elif error != "" {
        listing = <ErrorBox message={error} onRetry={load} />;
    } elif len(notes) == 0 {
        listing = <EmptyState
            icon="📝"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file, a photo of your handwritten notes or a whiteboard, or paste text. StudyGraph reads them and pulls out the key concepts."
        />;
    } else {
        ordered = sorted(notes, key=lambda (n: NoteInfo) -> float { -n.created });
        listing = <div className="note-grid">{[card(n) for n in ordered]}</div>;
    }

    return <div className="notes-tab">
        {uploader}
        <div className="section-head">
            <h2>Notes</h2>
            <span className="muted">{len(notes)} in this course</span>
        </div>
        {listing}
        {<NoteViewer courseId={courseId} noteId={viewing} onClose={lambda { viewing = ""; }} />
            if viewing != ""
            else None}
    </div>;
}

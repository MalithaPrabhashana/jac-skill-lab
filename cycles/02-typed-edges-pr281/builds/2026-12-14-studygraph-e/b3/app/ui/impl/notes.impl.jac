impl type_for(name: str, given: str) -> str {
    lower = name.lower();
    if given == "application/pdf" or lower.endswith(".pdf") {
        return "application/pdf";
    }
    if lower.endswith(".md") or lower.endswith(".markdown") {
        return "text/markdown";
    }
    if given == "text/plain" or lower.endswith(".txt") {
        return "text/plain";
    }
    if given == "image/png" or lower.endswith(".png") {
        return "image/png";
    }
    if given == "image/jpeg" or lower.endswith(".jpg") or lower.endswith(".jpeg") {
        return "image/jpeg";
    }
    if given == "image/webp" or lower.endswith(".webp") {
        return "image/webp";
    }
    if given == "image/gif" or lower.endswith(".gif") {
        return "image/gif";
    }
    return "";
}

impl strip_ext(name: str) -> str {
    dot = name.rfind(".");
    return name[:dot] if dot > 0 else name;
}

impl note_icon(kind: str) -> str {
    if kind == "pdf" {
        return "📄";
    }
    if kind == "image" {
        return "🖼️";
    }
    return "📝";
}

impl NoteStatus(note: NoteInfo, step: Step | None, onRun: any) -> JsxElement {
    if step is not None {
        return <div className="stack" style={{"marginTop": "0.5rem"}}>
            <div className="row small">
                <span className="spinner"></span>
                <span>{step.message}</span>
                <span className="spacer"></span>
                <span className="muted">{str(step.percent) + "%"}</span>
            </div>
            <div className="bar"><div style={{"width": str(step.percent) + "%"}}></div></div>
        </div>;
    }
    if note.status == "ready" {
        return <div className="row small wrap">
            <span className="badge ok">✓ Ready</span>
            <span className="muted">
                {str(note.concepts) + " concepts · " + str(note.chars) + " characters"}
            </span>
        </div>;
    }
    if note.status == "failed" {
        return <div className="error-box small" style={{"marginTop": "0.5rem"}}>
            <div className="msg"><strong>Processing failed</strong><div>{note.error}</div></div>
            <button className="btn small" onClick={onRun}>Retry</button>
        </div>;
    }
    if note.status == "processing" {
        return <div className="row small">
            <span className="spinner"></span>
            <span className="muted">Processing in another tab or window…</span>
        </div>;
    }
    return <div className="row small wrap">
        <span className="badge warn">
            {"Interrupted" if note.status == "interrupted" else "Not processed yet"}
        </span>
        <button className="btn small" onClick={onRun}>
            {"Resume" if note.status == "interrupted" else "Process now"}
        </button>
    </div>;
}

impl NotesTab(course_id: str, onChanged: any) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has notice: str = "";
    has success: str = "";
    has busy_id: str = "";
    has busy_step: Step | None = None;
    has uploading: str = "";
    has over: bool = False;
    has pasting: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has viewing: NoteDetail | None = None;
    has view_error: str = "";
    has view_loading: bool = False;

    async def load {
        try {
            ns: list[NoteInfo] = await list_notes(course_id);
            notes = ns;
            error = "";
        } except RemoteError as ex {
            error = ex.detail;
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        await load();
    }

    async def process(note_id: str) {
        busy_id = note_id;
        busy_step = Step(kind="stage", message="Starting…", percent=1, added=0, merged=0, links=0);
        last_kind = "";
        last_message = "";
        try {
            async for item in process_note(course_id, note_id) {
                s: Step = item;
                busy_step = s;
                last_kind = s.kind;
                last_message = s.message;
            }
            if last_kind == "done" {
                success = last_message;
            } elif last_kind == "error" {
                notice = "";
            }
        } except RemoteError as ex {
            notice = "Processing stopped: " + ex.detail;
        }
        busy_id = "";
        busy_step = None;
        await load();
        await onChanged();
    }

    async def send(files: list[any]) {
        made: list[str] = [];
        problems: list[str] = [];
        for f in files {
            ctype = type_for(str(f.name), str(f.type));
            if ctype == "" {
                heic = str(f.name).lower().endswith(".heic")
                    or str(f.name).lower().endswith(".heif");
                problems.append(
                    str(f.name)
                        + (
                            ": HEIC photos aren't supported. Export the photo as JPEG or PNG and "
                            "upload that."
                                if heic
                                else ": that file type isn't supported. Upload PDF, text, or a "
                                    "photo (JPEG, PNG, WebP)."
                        ),
                );
                continue;
            }
            if f.size > 20000000 {
                problems.append(str(f.name) + ": files are at most 20 MB.");
                continue;
            }
            uploading = "Uploading " + str(f.name) + "…";
            try {
                info: NoteInfo = await upload_note(
                    course_id, strip_ext(str(f.name)), File(f, ctype)
                );
                made.append(info.id);
            } except RemoteError as ex {
                problems.append(str(f.name) + ": " + ex.detail);
            }
        }
        uploading = "";
        notice = " ".join(problems);
        await load();
        for nid in made {
            await process(nid);
        }
    }

    async def picked(e: any) {
        box = e.target;
        files = [box.files[i] for i in range(box.files.length)];
        box.value = "";
        await send(files);
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        dt = e.dataTransfer;
        files = [dt.files[i] for i in range(dt.files.length)];
        await send(files);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        try {
            info: NoteInfo = await add_text_note(course_id, paste_title, paste_text);
            pasting = False;
            paste_title = "";
            paste_text = "";
            await load();
            await process(info.id);
        } except RemoteError as ex {
            notice = ex.detail;
        }
    }

    async def view(note_id: str) {
        view_loading = True;
        view_error = "";
        try {
            d: NoteDetail = await note_detail(course_id, note_id);
            viewing = d;
        } except RemoteError as ex {
            view_error = ex.detail;
        }
        view_loading = False;
    }

    async def drop_note(note: NoteInfo) {
        if not window.confirm(
            "Delete \"" + note.title + "\"? Concepts that only came from this note are deleted too."
        ) {
            return;
        }
        try {
            await delete_note(course_id, note.id);
            await load();
            await onChanged();
        } except RemoteError as ex {
            notice = ex.detail;
        }
    }

    busy = busy_id != "" or uploading != "";

    return <div className="stack">
        <label
            className={"dropzone" + (" over" if over else "")}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda { over = False; }}
            onDrop={dropped}
        >
            <input type="file" multiple accept={ACCEPTED} onChange={picked} disabled={busy} />
            <div className="big">
                {"⏳ " + uploading
                    if uploading != ""
                    else "⬆️ Drop lecture notes here, or click to choose files"}
            </div>
            <div
                className="muted small"
            >PDF, plain text, or photos of handwritten notes and whiteboards (JPEG, PNG, WebP), up to 20 MB each. StudyGraph reads them and pulls out the key concepts.</div>
        </label>
        <div className="row wrap">
            <button
                className="btn small"
                onClick={lambda { pasting = not pasting; }}
                disabled={busy}
            >{"Cancel" if pasting else "📋 Paste text instead"}</button>
            <span className="spacer"></span>
            {<span className="muted small">
                {str(len(notes)) + " note" + ("" if len(notes) == 1 else "s")}
            </span>
                if len(notes) > 0
                else None}
        </div>
        {<form className="card stack" onSubmit={save_paste}>
            <input
                className="input"
                placeholder="Title, e.g. Lecture 3: Cell membranes"
                value={paste_title}
                onInput={lambda (e: any) { paste_title = e.target.value; }}
            />
            <textarea
                className="textarea"
                placeholder="Paste your notes here…"
                value={paste_text}
                onInput={lambda (e: any) { paste_text = e.target.value; }}
            ></textarea>
            <div className="row">
                <span className="spacer"></span>
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy}
                >Save and process</button>
            </div>
        </form>
            if pasting
            else None}
        {<div className="error-box small">
            <div className="msg">{notice}</div>
            <button className="btn small ghost" onClick={lambda { notice = ""; }}>Dismiss</button>
        </div>
            if notice != ""
            else None}
        {<div className="row wrap">
            <span className="badge ok">{"✓ " + success}</span>
            <Link
                className="small"
                to={"/course/" + course_id + "/map"}
            >Open the concept map →</Link>
            <button className="btn small ghost" onClick={lambda { success = ""; }}>Dismiss</button>
        </div>
            if success != ""
            else None}
        {<ErrorBox message={error} onRetry={load} title="Couldn't load your notes" />
            if error != ""
            else None}
        {<Spinner label="Loading notes…" /> if loading and error == "" else None}
        {<EmptyState
            icon="📚"
            title="Upload your first notes to get started"
            text="Add a PDF or text file of your lecture notes, or paste them in. StudyGraph will find the key concepts and link them into a map."
        />
            if not loading and error == "" and len(notes) == 0
            else None}
        <div className="note-list">
            {[
                <div className="card note-item" key={n.id}>
                    <div className="note-icon">{note_icon(n.kind)}</div>
                    <div className="note-body">
                        <div className="note-title">{n.title}</div>
                        <div className="muted small">
                            {n.kind.upper() + " · added " + nice_date(n.made)}
                        </div>
                        <NoteStatus
                            note={n}
                            step={busy_step if n.id == busy_id else None}
                            onRun={lambda { process(n.id) }}
                        />
                    </div>
                    <div className="note-actions">
                        <button
                            className="btn small ghost"
                            onClick={lambda { view(n.id) }}
                            disabled={n.status != "ready"}
                        >View</button>
                        <button
                            className="btn small ghost danger"
                            onClick={lambda { drop_note(n) }}
                            disabled={n.id == busy_id}
                            aria-label={"Delete " + n.title}
                        >Delete</button>
                    </div>
                </div>
                for n in notes
            ]}
        </div>
        {<div className="modal-back" onClick={lambda { viewing = None; }}>
            <div className="card modal" onClick={lambda (e: any) { e.stopPropagation(); }}>
                <div className="row">
                    <h3 style={{"margin": "0"}}>{viewing.title if viewing else ""}</h3>
                    <span className="spacer"></span>
                    <button
                        className="btn small ghost"
                        onClick={lambda { viewing = None; }}
                        aria-label="Close"
                    >✕</button>
                </div>
                <div className="modal-body stack">
                    {<div className="chips">
                        {[
                            <span className="chip" key={c}>{c}</span>
                            for c in (viewing.concepts if viewing else [])
                        ]}
                    </div>
                        if viewing and len(viewing.concepts) > 0
                        else None}
                    {<a
                        href={viewing.url}
                        target="_blank"
                        rel="noreferrer"
                        className="small"
                    >Open the original file ↗</a>
                        if viewing and viewing.url != ""
                        else None}
                    {<img
                        src={viewing.url}
                        alt={"Photo of " + viewing.title}
                        style={{"maxWidth": "100%", "maxHeight": "360px", "borderRadius": "10px", "objectFit": "contain"}}
                    />
                        if viewing and viewing.kind == "image" and viewing.url != ""
                        else None}
                    {<h4 style={{"margin": "0"}}>What StudyGraph read from the photo</h4>
                        if viewing and viewing.kind == "image"
                        else None}
                    <div className="note-text">{viewing.text if viewing else ""}</div>
                </div>
            </div>
        </div>
            if viewing is not None
            else None}
        {<Spinner label="Opening note…" /> if view_loading else None}
        {<ErrorBox message={view_error} title="Couldn't open the note" />
            if view_error != ""
            else None}
    </div>;
}

impl ctype_for(name: str) -> str {
    lower = name.lower();
    kinds = {
        ".pdf": "application/pdf",
        ".txt": "text/plain",
        ".md": "text/markdown",
        ".markdown": "text/markdown",
        ".png": "image/png",
        ".jpg": "image/jpeg",
        ".jpeg": "image/jpeg",
        ".webp": "image/webp",
        ".gif": "image/gif",
    };
    for (ext, ct) in kinds.items() {
        if lower.endswith(ext) {
            return ct;
        }
    }
    return "";
}

impl source_icon(source: str) -> str {
    if source == "pdf" {
        return "📄";
    }
    if source == "image" {
        return "🖼️";
    }
    return "📝";
}

impl StatusBadge(note: NoteView, step: Step | None) -> JsxElement {
    if step is not None and not step.done and not step.failed {
        return <span className="badge info"><span
                className="spinner"
                style={{"width": "10px", "height": "10px"}}
            ></span>Processing</span>;
    }
    if note.status == "ready" {
        return <span className="badge ok">✓ Ready{f" · {note.concept_count} concepts"
                if note.concept_count > 0
                else ""}</span>;
    }
    if note.status == "failed" {
        return <span className="badge bad">Failed</span>;
    }
    if note.status == "processing" {
        return <span className="badge warn">Interrupted</span>;
    }
    return <span className="badge">Not processed</span>;
}

impl NoteRow(
    note: NoteView,
    step: Step | None,
    isOpen: bool,
    body: str,
    onProcess: any,
    onToggle: any,
    onDelete: any,
) -> JsxElement {
    n = note;
    st = step;
    working = st is not None and not st.done and not st.failed;
    can_retry = not working
        and (n.status == "failed" or n.status == "new" or n.status == "processing");
    message = st.message if st is not None else "";
    pct = st.percent if st is not None else 0;
    failed_text = st.message if st is not None and st.failed else n.error;
    return <div className="note">
        <div className="note-head">
            <span className="note-icon">{source_icon(n.source)}</span>
            <div style={{"flex": "1", "minWidth": "0"}}>
                <div className="note-title">{n.title}</div>
                <div className="small muted">
                    {n.created.replace("T", " ")[0:16]}
                    {f" · {n.chars} characters" if n.chars > 0 else ""}
                </div>
            </div>
            <StatusBadge note={n} step={st} />
            <div className="row wrap">
                {<button className="btn small" onClick={lambda { onProcess(n.id) }}>
                    {"Resume" if n.status == "processing" else "Process"}
                </button>
                    if can_retry and n.status != "failed"
                    else None}
                {<button
                    className="btn small"
                    onClick={lambda { onProcess(n.id) }}
                >Re-process</button>
                    if n.status == "ready" and not working
                    else None}
                <button className="btn ghost small" onClick={lambda { onToggle(n.id) }}>
                    {"Hide" if isOpen else "View"}
                </button>
                {<a
                    className="btn ghost small"
                    href={n.file_url}
                    target="_blank"
                    rel="noreferrer"
                >Original</a>
                    if n.file_url != ""
                    else None}
                <button
                    className="btn ghost small danger"
                    disabled={working}
                    onClick={lambda { onDelete(n.id) }}
                >Delete</button>
            </div>
        </div>
        {<div className="note-step">
            <div className="row small">
                <span className="spacer">{message}</span>
                <span className="muted">{pct}%</span>
            </div>
            <ProgressBar percent={pct} />
        </div>
            if working
            else None}
        {<div className="error-box" style={{"marginTop": "0.7rem", "marginBottom": "0"}}>
            <span className="msg">{failed_text}</span>
            <button className="btn small" onClick={lambda { onProcess(n.id) }}>Retry</button>
        </div>
            if not working and n.status == "failed"
            else None}
        {<img className="note-photo" src={n.file_url} alt={f"Photo: {n.title}"} />
            if isOpen and n.source == "image" and n.file_url != ""
            else None}
        {<div className="note-body">{body}</div> if isOpen else None}
    </div>;
}

impl NotesTab(courseId: str) -> JsxElement {
    has notes: list[NoteView] = [];
    has loading: bool = True;
    has problem: str = "";
    has tries: int = 0;
    has steps: dict[str, Step] = {};
    has live: Ref[dict[str, Step]] = Ref(empty_steps());
    has over: bool = False;
    has pasting: bool = False;
    has pasteTitle: str = "";
    has pasteText: str = "";
    has uploadProblem: str = "";
    has busy: bool = False;
    has openId: str = "";
    has openBody: str = "";
    has picker: Ref[any] = Ref(None);

    async def load {
        try {
            got = await list_notes(courseId);
            notes = got;
            problem = "";
        } except RemoteError as err {
            problem = error_text(err);
        }
        loading = False;
    }

    async can with [courseId, tries] entry {
        loading = True;
        await load();
    }

    def set_step(nid: str, st: Step) {
        nxt: dict[str, Step] = {};
        cur = live.current;
        if cur is not None {
            for (k, v) in cur.items() {
                nxt[k] = v;
            }
        }
        nxt[nid] = st;
        live.current = nxt;
        steps = nxt;
    }

    async def process(nid: str) {
        set_step(nid, Step(stage="queued", message="Starting...", percent=3));
        try {
            async for got in process_note(courseId, nid) {
                st: Step = got;
                set_step(nid, st);
            }
        } except RemoteError as err {
            set_step(nid, Step(stage="failed", message=error_text(err), percent=100, failed=True));
        }
        await load();
        window.dispatchEvent(new(CustomEvent, "sg-courses"));
    }

    async def upload_all(chosen: list[any]) {
        uploadProblem = "";
        busy = True;
        made_ids: list[str] = [];
        skipped: list[str] = [];
        for f in chosen {
            name = str(f.name);
            ct = ctype_for(name);
            if name.lower().endswith(".heic") or name.lower().endswith(".heif") {
                skipped.append(name + " (HEIC photos are not supported: export it as JPEG or PNG)");
                continue;
            }
            if ct == "" {
                skipped.append(name);
                continue;
            }
            if f.size > 20000000 {
                skipped.append(name + " (over 20 MB)");
                continue;
            }
            try {
                made: NoteView = await upload_note(courseId, name, File(f, ct));
                made_ids.append(made.id);
                set_step(made.id, Step(stage="queued", message="Waiting to be read...", percent=2));
            } except RemoteError as err {
                skipped.append(name + ": " + error_text(err));
            }
        }
        if len(skipped) > 0 {
            uploadProblem = "Some files were not added: "
                + "; ".join(skipped)
                + ". Supported: PDF, plain text, Markdown and photos (PNG, JPEG, WebP, GIF).";
        }
        await load();
        busy = False;
        for nid in made_ids {
            await process(nid);
        }
    }

    async def picked(e: any) {
        files = e.target.files;
        chosen = [files[i] for i in range(files.length)];
        e.target.value = "";
        await upload_all(chosen);
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        files = e.dataTransfer.files;
        chosen = [files[i] for i in range(files.length)];
        await upload_all(chosen);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        uploadProblem = "";
        title = pasteTitle.strip() or "Pasted notes";
        if pasteText.strip() == "" {
            uploadProblem = "Paste some text first.";
            return;
        }
        busy = True;
        try {
            made: NoteView = await add_text_note(courseId, title, pasteText);
            pasteText = "";
            pasteTitle = "";
            pasting = False;
            await load();
            busy = False;
            await process(made.id);
        } except RemoteError as err {
            uploadProblem = error_text(err);
            busy = False;
        }
    }

    async def toggle_open(nid: str) {
        if openId == nid {
            openId = "";
            return;
        }
        openId = nid;
        openBody = "Loading...";
        try {
            body: NoteBody = await note_body(courseId, nid);
            openBody = body.text if body.text != "" else "(This note has not been read yet.)";
        } except RemoteError as err {
            openBody = error_text(err);
        }
    }

    async def remove_note(nid: str) {
        if not window.confirm(
            "Delete this note? Concepts that only came from it are removed too."
        ) {
            return;
        }
        try {
            await delete_note(courseId, nid);
            await load();
            window.dispatchEvent(new(CustomEvent, "sg-courses"));
        } except RemoteError as err {
            problem = error_text(err);
        }
    }

    upload = <div
        className={"drop over" if over else "drop"}
        onDragOver={lambda (e: any) {
            e.preventDefault();
            over = True;
        }}
        onDragLeave={lambda (e: any) { over = False; }}
        onDrop={dropped}
    >
        <div className="icon">⬆</div>
        <h3>Upload lecture notes</h3>
        <p
            className="muted small"
        >Drop files here, or choose them. PDF, plain text, Markdown or photos of handwritten notes and whiteboards (PNG, JPEG, WebP), up to 20 MB each.</p>
        <input
            ref={picker}
            type="file"
            multiple={True}
            accept={ACCEPT}
            style={{"display": "none"}}
            onChange={picked}
        />
        <div className="row wrap" style={{"justifyContent": "center"}}>
            <button
                className="btn primary"
                disabled={busy}
                onClick={lambda { picker.current.click(); }}
            >{<span className="spinner"></span> if busy else None}Choose files
            </button>
            <button className="btn" onClick={lambda { pasting = not pasting; }}>Paste text</button>
        </div>
    </div>;

    paste = <form className="card stack" onSubmit={save_paste}>
        <h3>Paste notes</h3>
        <input
            className="input"
            placeholder="Title, e.g. Lecture 3: Enzymes"
            value={pasteTitle}
            onInput={lambda (e: any) { pasteTitle = e.target.value; }}
        />
        <textarea
            className="textarea"
            placeholder="Paste or type your notes here..."
            value={pasteText}
            onInput={lambda (e: any) { pasteText = e.target.value; }}
        ></textarea>
        <div className="row">
            <button className="btn primary" type="submit" disabled={busy}>Add note</button>
            <button
                className="btn ghost"
                type="button"
                onClick={lambda { pasting = False; }}
            >Cancel</button>
        </div>
    </form>;

    return <div className="stack">
        <ErrorBox message={problem} onRetry={lambda { tries = tries + 1; }} />
        {upload}
        {paste if pasting else None}
        <ErrorBox message={uploadProblem} />
        {<Spinner label="Loading notes..." />
            if loading
            else (
                <EmptyState
                    icon="🗒️"
                    title="Upload your first notes to get started"
                    text="Add a PDF, a text file, a photo of handwritten notes or a whiteboard, or paste your notes. StudyGraph reads them and pulls out the key concepts for your concept map and quizzes."
                />
                    if len(notes) == 0
                    else <div className="note-list">
                        {[
                            <NoteRow
                                key={n.id}
                                note={n}
                                step={steps.get(n.id, None)}
                                isOpen={openId == n.id}
                                body={openBody}
                                onProcess={process}
                                onToggle={toggle_open}
                                onDelete={remove_note}
                            />
                            for n in notes
                        ]}
                    </div>
            )}
    </div>;
}

impl empty_steps -> dict[str, Step] {
    made: dict[str, Step] = {};
    return made;
}

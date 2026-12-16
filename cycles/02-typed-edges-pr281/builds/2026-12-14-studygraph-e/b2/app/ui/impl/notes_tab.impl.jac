impl ctype_for(name: str, given: str) -> str {
    lower = name.lower();
    if lower.endswith(".pdf") or given == "application/pdf" {
        return "application/pdf";
    }
    if lower.endswith(".md") or lower.endswith(".markdown") {
        return "text/markdown";
    }
    if lower.endswith(".txt") or given == "text/plain" {
        return "text/plain";
    }
    if lower.endswith(".png") or given == "image/png" {
        return "image/png";
    }
    if lower.endswith(".jpg") or lower.endswith(".jpeg") or given == "image/jpeg" {
        return "image/jpeg";
    }
    if lower.endswith(".webp") or given == "image/webp" {
        return "image/webp";
    }
    if lower.endswith(".gif") or given == "image/gif" {
        return "image/gif";
    }
    return "";
}

impl title_from(name: str) -> str {
    dot = name.rfind(".");
    base = name[:dot] if dot > 0 else name;
    return base.replace("_", " ").replace("-", " ").strip();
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

impl NotesTab(course_id: str, onChanged: Callable[[], any]) -> JsxElement {
    has notes: list[NoteView] = [];
    has loading: bool = True;
    has error: str = "";
    has uploadError: str = "";
    has procId: str = "";
    has procTitle: str = "";
    has procStep: str = "";
    has procPercent: int = 0;
    has showPaste: bool = False;
    has pasteTitle: str = "";
    has pasteText: str = "";
    has openId: str = "";
    has openText: str = "";
    has dragging: bool = False;

    async def load {
        error = "";
        try {
            got: list[NoteView] = await list_notes(course_id);
            notes = got;
        } except Exception as e {
            error = message_of(e);
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        await load();
    }

    async def process(note_id: str, title: str) {
        procId = note_id;
        procTitle = title;
        procStep = "Starting…";
        procPercent = 2;
        try {
            async for step in process_note(course_id, note_id) {
                s: ProgressStep = step;
                procStep = s.message if s.message != "" else s.stage;
                procPercent = s.percent;
                if s.failed {
                    uploadError = s.message;
                }
            }
        } except Exception as e {
            uploadError = "Lost the connection while reading the note: "
                + message_of(e)
                + " Use Retry on the note to finish it.";
        }
        procId = "";
        await load();
        onChanged();
    }

    async def upload_files(files: any) {
        uploadError = "";
        count: int = files.length;
        i = 0;
        while i < count {
            f: any = files[i];
            i += 1;
            name: str = f.name;
            ctype = ctype_for(name, f.type);
            if ctype == "" {
                uploadError = "\""
                    + name
                    + "\" is not a supported file. Upload a PDF, a .txt or .md file, or a JPG, PNG "
                        "or WebP photo (iPhone HEIC photos: export as JPG first).";
                continue;
            }
            size: int = f.size;
            if size > 20000000 {
                uploadError = "\"" + name + "\" is larger than 20 MB.";
                continue;
            }
            try {
                procId = "uploading";
                procTitle = name;
                procStep = "Uploading…";
                procPercent = 1;
                made: NoteView = await add_note(course_id, title_from(name), File(f, ctype));
                notes = [made] + notes;
                await process(made.id, made.title);
            } except Exception as e {
                procId = "";
                uploadError = "Upload of \"" + name + "\" failed: " + message_of(e);
            }
        }
    }

    async def on_pick(e: any) {
        files: any = e.target.files;
        await upload_files(files);
        e.target.value = "";
    }

    async def on_drop(e: any) {
        e.preventDefault();
        dragging = False;
        await upload_files(e.dataTransfer.files);
    }

    async def paste(e: any) {
        e.preventDefault();
        uploadError = "";
        try {
            made: NoteView = await add_text_note(course_id, pasteTitle, pasteText);
            pasteText = "";
            pasteTitle = "";
            showPaste = False;
            notes = [made] + notes;
            await process(made.id, made.title);
        } except Exception as err {
            uploadError = message_of(err);
        }
    }

    async def remove_note(n: NoteView) {
        if not window.confirm(
            "Delete \"" + n.title + "\"? Concepts that only came from this note are removed too."
        ) {
            return;
        }
        try {
            await delete_note(course_id, n.id);
            await load();
            onChanged();
        } except Exception as err {
            uploadError = message_of(err);
        }
    }

    async def toggle(n: NoteView) {
        if openId == n.id {
            openId = "";
            return;
        }
        openId = n.id;
        openText = "Loading…";
        try {
            t: str = await note_text(course_id, n.id);
            openText = t;
        } except Exception as err {
            openText = "Could not load the text: " + message_of(err);
        }
    }

    busy = procId != "";

    return <div className="notes-tab">
        <div
            className={"dropzone" + (" drag" if dragging else "")}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                dragging = True;
            }}
            onDragLeave={lambda { dragging = False; }}
            onDrop={on_drop}
        >
            <div className="dz-icon" aria-hidden="true">⇪</div>
            <div className="dz-text">
                <strong>Upload lecture notes</strong>
                <span
                    className="muted"
                >Drop PDFs, text files, or photos of handwritten notes or a whiteboard here, or</span>
            </div>
            <div className="dz-actions">
                <label className={"btn btn-primary" + (" disabled" if busy else "")}>
                    Choose files
                    <input
                        type="file"
                        multiple={True}
                        accept={ACCEPT}
                        onChange={on_pick}
                        disabled={busy}
                        className="visually-hidden"
                    /></label>
                <button
                    className="btn"
                    onClick={lambda { showPaste = not showPaste; }}
                    disabled={busy}
                >Paste text</button>
            </div>
        </div>
        {<form className="paste-form card" onSubmit={paste}>
            <input
                placeholder="Title, e.g. Lecture 3: Cell membranes"
                value={pasteTitle}
                onInput={lambda (e: any) { pasteTitle = e.target.value; }}
                maxLength={120}
            />
            <textarea
                rows={8}
                placeholder="Paste your notes here…"
                value={pasteText}
                onInput={lambda (e: any) { pasteText = e.target.value; }}
            />
            <div className="row-end">
                <button
                    className="btn btn-ghost"
                    type="button"
                    onClick={lambda { showPaste = False; }}
                >Cancel</button>
                <button className="btn btn-primary" type="submit" disabled={busy}>Add notes</button>
            </div>
        </form>
            if showPaste
            else None}
        {<div className="progress-card card" role="status" aria-live="polite">
            <div className="row-between">
                <strong>{procTitle}</strong>
                <span className="muted">{procPercent}%</span>
            </div>
            <div className="bar">
                <div className="bar-fill" style={{"width": str(max(procPercent, 3)) + "%"}} />
            </div>
            <div className="muted small">{procStep}</div>
        </div>
            if busy
            else None}
        {<ErrorBox message={uploadError} /> if uploadError != "" else None}
        {<Spinner label="Loading notes…" /> if loading else None}
        {<ErrorBox message={error} onRetry={lambda { load() }} /> if error != "" else None}
        {<EmptyState
            icon="📚"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file, a photo of handwritten notes or a whiteboard, or paste your notes. StudyGraph reads them, pulls out the key concepts and links them into a map."
        />
            if not loading and error == "" and len(notes) == 0 and not busy
            else None}
        <ul className="note-list">
            {[
                <li key={n.id} className={"note-card card status-" + n.status}>
                    <div className="note-main">
                        <span className="note-icon" aria-hidden="true">{kind_icon(n.kind)}</span>
                        <div className="note-info">
                            <button className="link-btn note-title" onClick={lambda { toggle(n) }}>
                                {n.title}
                            </button>
                            <div className="muted small">{n.kind.upper()} · {ago(n.created)}{" · "
                                    + count(n.concept_count, "concept")
                                    if n.status == "ready"
                                    else ""}{" · " + str(n.chars) + " characters"
                                    if n.status == "ready"
                                    else ""}</div>
                        </div>
                        <span className={"pill pill-" + n.status}>
                            {"ready"
                                if n.status == "ready"
                                else (
                                    "failed"
                                        if n.status == "failed"
                                        else ("reading…" if n.status == "processing" else "waiting")
                                )}
                        </span>
                        <div className="note-actions">
                            {<button
                                className="btn btn-small"
                                disabled={busy}
                                onClick={lambda { process(n.id, n.title) }}
                            >Retry</button>
                                if n.status in ["failed", "pending"] and n.id != procId
                                else None}
                            {<a
                                className="btn btn-ghost btn-small"
                                href={n.file_url}
                                target="_blank"
                                rel="noreferrer"
                            >File</a>
                                if n.file_url != ""
                                else None}
                            <button
                                className="btn btn-ghost btn-small danger"
                                aria-label={"Delete " + n.title}
                                onClick={lambda { remove_note(n) }}
                            >Delete</button>
                        </div>
                    </div>
                    {<div className="note-error small">{n.error}</div>
                        if n.status == "failed" and n.error != ""
                        else None}
                    {<pre className="note-text">{openText}</pre> if openId == n.id else None}
                </li>
                for n in notes
            ]}
        </ul>
    </div>;
}

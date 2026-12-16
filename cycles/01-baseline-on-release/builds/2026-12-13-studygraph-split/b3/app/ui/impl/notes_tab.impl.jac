impl note_icon(kind: str) -> str {
    if kind == "pdf" {
        return "📄";
    }
    if kind == "image" {
        return "🖼️";
    }
    return "📝";
}

impl title_from(filename: str) -> str {
    base = filename;
    dot = base.rfind(".");
    if dot > 0 {
        base = base[:dot];
    }
    return base.replace("_", " ").replace("-", " ").strip() or "Untitled notes";
}

impl type_for(filename: str, given: str) -> str {
    low = filename.lower();
    if low.endswith(".md") or low.endswith(".markdown") {
        return "text/markdown";
    }
    if low.endswith(".txt") {
        return "text/plain";
    }
    if low.endswith(".pdf") {
        return "application/pdf";
    }
    if low.endswith(".jpg") or low.endswith(".jpeg") {
        return "image/jpeg";
    }
    if low.endswith(".png") {
        return "image/png";
    }
    if low.endswith(".webp") {
        return "image/webp";
    }
    if low.endswith(".gif") {
        return "image/gif";
    }
    return given;
}

impl StatusBadge(status: str) -> JsxElement {
    if status == "ready" {
        return <span className="badge ok">Processed</span>;
    }
    if status == "error" {
        return <span className="badge bad">Failed</span>;
    }
    if status == "processing" {
        return <span className="badge warn">Interrupted</span>;
    }
    return <span className="badge">Waiting</span>;
}

impl NotesTab(course_id: str) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has uploading: str = "";
    has upload_error: str = "";
    has active_id: str = "";
    has active: Progress | None = None;
    has stream_error: str = "";
    has over: bool = False;
    has pasting: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has open_id: str = "";
    has detail: NoteDetail | None = None;
    has detail_loading: bool = False;
    has detail_error: str = "";

    async def load {
        error = "";
        try {
            notes = await list_notes(course_id);
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def run_processing(nid: str) {
        active_id = nid;
        stream_error = "";
        active = Progress(stage="start", message="Starting...", percent=3);
        try {
            async for item in process_note(course_id, nid) {
                p: Progress = item;
                active = p;
            }
        } except RemoteError as e {
            stream_error = e.detail;
        }
        active_id = "";
        active = None;
        await load();
        emit_courses_changed();
    }

    async def handle_files(files: any) {
        count: int = files.length;
        picked: list[any] = [];
        for i in range(count) {
            picked.append(files[i]);
        }
        upload_error = "";
        queue: list[str] = [];
        for f in picked {
            fname: str = f.name;
            given: str = f.type;
            uploading = fname;
            try {
                info = await upload_note(
                    course_id, title_from(fname), File(f, type_for(fname, given))
                );
                queue.append(info.id);
            } except RemoteError as e {
                upload_error = f"{fname}: {e.detail}";
            }
        }
        uploading = "";
        await load();
        emit_courses_changed();
        for nid in queue {
            await run_processing(nid);
        }
    }

    async def picked(e: any) {
        files: any = e.target.files;
        await handle_files(files);
        e.target.value = "";
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        await handle_files(e.dataTransfer.files);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        if paste_text.strip() == "" {
            return;
        }
        upload_error = "";
        try {
            info = await add_text_note(course_id, paste_title, paste_text);
            paste_title = "";
            paste_text = "";
            pasting = False;
            await load();
            await run_processing(info.id);
        } except RemoteError as err {
            upload_error = err.detail;
        }
    }

    async def open_note(nid: str) {
        if open_id == nid {
            open_id = "";
            detail = None;
            return;
        }
        open_id = nid;
        detail = None;
        detail_error = "";
        detail_loading = True;
        try {
            detail = await get_note(course_id, nid);
        } except RemoteError as e {
            detail_error = e.detail;
        }
        detail_loading = False;
    }

    async def remove_note(nid: str) {
        if not window.confirm(
            "Delete this note? Concepts that only came from it are removed too."
        ) {
            return;
        }
        try {
            await delete_note(course_id, nid);
            if open_id == nid {
                open_id = "";
                detail = None;
            }
            await load();
            emit_courses_changed();
        } except RemoteError as e {
            error = e.detail;
        }
    }

    busy = uploading != "" or active_id != "";

    return <div className="stack" style={{"gap": "18px"}}>
        <label
            className={"dropzone over" if over else "dropzone"}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda { over = False; }}
            onDrop={dropped}
        >
            <input
                type="file"
                multiple
                accept=".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif"
                onChange={picked}
                disabled={busy}
            />
            <div style={{"fontSize": "1.8rem"}}>⬆️</div>
            <strong>
                {"Uploading " + uploading + "..."
                    if uploading != ""
                    else "Drop lecture notes here or click to upload"}
            </strong>
            <p
                className="muted small"
                style={{"margin": "4px 0 0"}}
            >PDF, plain text (.txt, .md) or photos of handwritten notes and whiteboards (PNG, JPG, WebP), up to 20 MB each.</p>
        </label>
        <div className="row">
            <button
                className="btn small"
                onClick={lambda { pasting = not pasting; }}
                disabled={busy}
            >{"Cancel" if pasting else "✍️ Paste text instead"}</button>
            <label className="btn small" style={{"opacity": "0.55" if busy else "1"}}>
                📷 Take a photo
                <input
                    type="file"
                    accept="image/*"
                    capture="environment"
                    style={{"display": "none"}}
                    onChange={picked}
                    disabled={busy}
                /></label>
        </div>
        {<form className="card stack" onSubmit={save_paste}>
            <input
                className="input"
                placeholder="Title (optional)"
                value={paste_title}
                onInput={lambda (e: any) { paste_title = e.target.value; }}
            />
            <textarea
                className="textarea"
                placeholder="Paste your notes here..."
                value={paste_text}
                onInput={lambda (e: any) { paste_text = e.target.value; }}
            ></textarea>
            <div>
                <button
                    className="btn primary"
                    type="submit"
                    disabled={paste_text.strip() == ""}
                >Add notes</button>
            </div>
        </form>
            if pasting
            else None}
        {<ErrorBox message={upload_error} /> if upload_error != "" else None}
        {<ErrorBox message={stream_error} /> if stream_error != "" else None}
        {<div className="card stack" style={{"gap": "8px"}}>
            <div className="row spread">
                <strong>Processing notes</strong>
                <span className="muted small">{f"{active.percent}%"}</span>
            </div>
            <ProgressBar percent={active.percent} />
            <span className="muted small">{active.message}</span>
        </div>
            if active is not None
            else None}
        {<Spinner label="Loading notes..." /> if loading else None}
        {<ErrorBox message={error} retry={load} /> if error != "" else None}
        {<EmptyState
            icon="🗂️"
            title="No notes yet"
            text="Upload your first notes to get started. StudyGraph will read them, pull out the key concepts and link them into a map."
        />
            if not loading and error == "" and len(notes) == 0
            else None}
        <div className="note-list">
            {[
                <div key={n.id} className="card" style={{"padding": "0"}}>
                    <div className="note-item">
                        <div className="note-icon">{note_icon(n.kind)}</div>
                        <div className="note-body">
                            <div className="note-title">{n.title}</div>
                            <div className="row small muted" style={{"gap": "8px"}}>
                                {<StatusBadge status={n.status} />
                                    if n.id != active_id
                                    else <span className="badge info">Processing...</span>}
                                <span>{n.created[:10]}</span>
                                {<span>{n.concept_count} concepts</span>
                                    if n.status == "ready"
                                    else None}
                            </div>
                            {<p
                                className="small"
                                style={{"color": "var(--danger)", "margin": "6px 0 0"}}
                            >{n.error}</p>
                                if n.status == "error" and n.id != active_id
                                else None}
                        </div>
                        <div className="row" style={{"gap": "6px"}}>
                            {<button
                                className="btn small"
                                disabled={busy}
                                onClick={lambda { run_processing(n.id) }}
                            >{"Retry" if n.status == "error" else "Resume"}</button>
                                if n.status != "ready" and n.id != active_id
                                else None}
                            <button
                                className="btn ghost small"
                                onClick={lambda { open_note(n.id) }}
                            >{"Hide" if open_id == n.id else "View"}</button>
                            <button
                                className="btn ghost small danger"
                                disabled={n.id == active_id}
                                onClick={lambda { remove_note(n.id) }}
                                aria-label="Delete note"
                            >🗑</button>
                        </div>
                    </div>
                    {<div style={{"padding": "0 16px 16px"}} className="stack">
                        {<Spinner label="Loading note..." /> if detail_loading else None}
                        {<ErrorBox message={detail_error} /> if detail_error != "" else None}
                        {<div className="stack">
                            {<a
                                href={detail.info.file_url}
                                target="_blank"
                                rel="noreferrer"
                                className="small"
                            >Open original file</a>
                                if detail.info.file_url != ""
                                else None}
                            {<div>
                                <div
                                    className="side-label"
                                    style={{"padding": "0 0 4px"}}
                                >Concepts from this note</div>
                                <div className="chip-list">
                                    {[
                                        <span key={c} className="chip">{c}</span>
                                        for c in detail.concepts
                                    ]}
                                </div>
                            </div>
                                if len(detail.concepts) > 0
                                else None}
                            <div
                                className="side-label"
                                style={{"padding": "0"}}
                            >Text read from the note</div>
                            <div className="note-text">{detail.text or "Not read yet."}</div>
                        </div>
                            if detail is not None
                            else None}
                    </div>
                        if open_id == n.id
                        else None}
                </div>
                for n in notes
            ]}
        </div>
    </div>;
}

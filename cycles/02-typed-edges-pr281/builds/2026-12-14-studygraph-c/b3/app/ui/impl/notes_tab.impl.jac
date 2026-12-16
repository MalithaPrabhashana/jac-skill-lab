impl guess_type(name: str, given: str) -> str {
    low = name.lower();
    if low.endswith(".pdf") {
        return "application/pdf";
    }
    if low.endswith(".md") or low.endswith(".markdown") {
        return "text/markdown";
    }
    if low.endswith(".txt") or low.endswith(".text") {
        return "text/plain";
    }
    if low.endswith(".csv") {
        return "text/csv";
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
    if given in [
        "application/pdf",
        "text/plain",
        "text/markdown",
        "text/csv",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ]
    {
        return given;
    }
    return "";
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

impl status_label(n: NoteInfo) -> str {
    if n.status == "ready" {
        return "Ready";
    }
    if n.status == "failed" {
        return "Failed";
    }
    return "Processing";
}

impl NotesTab(course: CourseInfo, on_changed: Callable[[], None]) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has jobs: list[Job] = [];
    has over: bool = False;
    has pasting: bool = False;
    has paste_title: str = "";
    has paste_text: str = "";
    has open_id: str = "";
    has detail: NoteDetail | None = None;
    has detail_error: str = "";
    has detail_loading: bool = False;
    has busy: bool = False;
    has picker: Ref[any] = Ref(None);

    async def load {
        load_error = "";
        try {
            got: list[NoteInfo] = await list_notes(course.id);
            notes = got;
        } except RemoteError as e {
            load_error = error_text(e);
        }
        loading = False;
    }

    async can with [course.id] entry {
        loading = True;
        notes = [];
        jobs = [];
        open_id = "";
        detail = None;
        await load();
    }

    async def follow(rows: list[Job], index: int, stream: any) -> list[Job] {
        current = rows;
        try {
            async for item in stream {
                p: Progress = item;
                j = current[index];
                nid = p.note.id if p.note is not None else j.note_id;
                updated = Job(
                    key=j.key,
                    label=(p.note.title if p.note is not None else j.label),
                    pct=p.pct,
                    message=p.message,
                    error=p.error,
                    note_id=nid,
                    finished=(p.stage == "done" or p.stage == "failed"),
                );
                current = [updated if k == index else r for (k, r) in enumerate(current)];
                jobs = current;
                if p.stage == "saving"
                    or p.stage == "extracting"
                    or p.stage == "done"
                    or p.stage == "failed"
                {
                    got: list[NoteInfo] = await list_notes(course.id);
                    notes = got;
                }
            }
        } except RemoteError as e {
            j = current[index];
            failed = Job(
                key=j.key,
                label=j.label,
                pct=0,
                message="Processing failed.",
                error=error_text(e),
                note_id=j.note_id,
                finished=True,
            );
            current = [failed if k == index else r for (k, r) in enumerate(current)];
            jobs = current;
        }
        return current;
    }

    async def upload_list(files: list[any]) {
        if busy {
            return;
        }
        busy = True;
        rows: list[Job] = [];
        start = len(rows);
        stamp = str(Date.now());
        accepted: list[any] = [];
        for (i, f) in enumerate(files) {
            ctype = guess_type(str(f.name), str(f.type));
            if ctype == "" {
                rows = rows + [
                    Job(
                        key=stamp + str(i),
                        label=str(f.name),
                        error="This file type is not supported. Upload a PDF, a .txt/.md file, or "
                            "a PNG, JPEG, WebP or GIF image.",
                        finished=True,
                    ),
                ];
            } elif f.size > 20000000 {
                rows = rows + [
                    Job(
                        key=stamp + str(i),
                        label=str(f.name),
                        error="This file is larger than 20 MB.",
                        finished=True,
                    ),
                ];
            } else {
                rows = rows + [
                    Job(key=stamp + str(i), label=str(f.name), pct=1, message="Uploading..."),
                ];
                accepted = accepted + [f];
            }
        }
        jobs = rows;
        index = start;
        for f in files {
            if rows[index].finished {
                index += 1;
                continue;
            }
            doc = File(f, guess_type(str(f.name), str(f.type)));
            rows = await follow(rows, index, upload_note(course.id, doc, str(f.name)));
            index += 1;
        }
        busy = False;
        await load();
        on_changed();
    }

    async def picked(e: any) {
        files: list[any] = [f for f in e.target.files];
        e.target.value = "";
        await upload_list(files);
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        files: list[any] = [f for f in e.dataTransfer.files];
        await upload_list(files);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        if busy or paste_text.strip() == "" {
            return;
        }
        busy = True;
        title = paste_title.strip() or "Pasted notes";
        rows: list[Job] = [Job(key=str(Date.now()), label=title, pct=1, message="Saving...")];
        jobs = rows;
        text = paste_text;
        paste_text = "";
        paste_title = "";
        pasting = False;
        await follow(rows, 0, add_text_note(course.id, title, text));
        busy = False;
        await load();
        on_changed();
    }

    async def retry(nid: str, label: str) {
        if busy {
            return;
        }
        busy = True;
        rows: list[Job] = [
            Job(key=str(Date.now()), label=label, pct=2, message="Trying again...", note_id=nid),
        ];
        jobs = rows;
        await follow(rows, 0, process_note(course.id, nid));
        busy = False;
        await load();
        on_changed();
        if open_id == nid {
            await open_note(nid, True);
        }
    }

    async def open_note(nid: str, force: bool = False) {
        if open_id == nid and not force {
            open_id = "";
            detail = None;
            return;
        }
        open_id = nid;
        detail = None;
        detail_error = "";
        detail_loading = True;
        try {
            got: NoteDetail = await get_note(course.id, nid);
            detail = got;
        } except RemoteError as e {
            detail_error = error_text(e);
        }
        detail_loading = False;
    }

    async def remove(nid: str, title: str) {
        if not window.confirm(
            f"Delete \"{title}\"? Concepts that only came from this note are removed too."
        ) {
            return;
        }
        try {
            await delete_note(course.id, nid);
            if open_id == nid {
                open_id = "";
                detail = None;
            }
            await load();
            on_changed();
        } except RemoteError as e {
            load_error = error_text(e);
        }
    }

    def browse {
        if picker.current is not None {
            picker.current.click();
        }
    }

    active = [j for j in jobs if not j.finished or j.error != ""];

    return <div className="stack" style={{"maxWidth": "900px", "margin": "0 auto", "gap": "18px"}}>
        <div
            className={"dropzone over" if over else "dropzone"}
            onClick={lambda { browse(); }}
            onDragOver={lambda (e: any) {
                e.preventDefault();
                over = True;
            }}
            onDragLeave={lambda { over = False; }}
            onDrop={dropped}
        >
            <div style={{"fontSize": "30px"}}>📤</div>
            <div
                style={{"fontWeight": "600"}}
            >Drop lecture notes here, or click to choose files</div>
            <div
                className="small muted"
            >PDF, plain text or Markdown, or photos of handwritten notes and whiteboards (PNG, JPEG, WebP). Up to 20 MB each.</div>
            <input
                ref={picker}
                type="file"
                multiple
                accept=".pdf,.txt,.md,.markdown,.csv,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif"
                style={{"display": "none"}}
                onChange={picked}
            />
        </div>
        <div className="row wrap">
            <button className="btn sm" onClick={lambda { pasting = not pasting; }}>
                {"Close" if pasting else "✍️ Paste text instead"}
            </button>
            {<span className="row small muted"><div
                    className="spinner"
                />Processing your notes; you can keep using the app.</span>
                if busy
                else None}
        </div>
        {<form className="card stack" onSubmit={save_paste}>
            <input
                className="input"
                placeholder="Title (e.g. Lecture 3: Cell membranes)"
                value={paste_title}
                onInput={lambda (e: any) { paste_title = e.target.value; }}
            />
            <textarea
                className="input"
                placeholder="Paste or type your notes here..."
                value={paste_text}
                onInput={lambda (e: any) { paste_text = e.target.value; }}
            />
            <div className="row">
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy or paste_text.strip() == ""}
                >Save and process</button>
            </div>
        </form>
            if pasting
            else None}
        {[
            <div key={j.key} className="card stack" style={{"gap": "8px"}}>
                <div className="row">
                    <strong className="note-title">{j.label}</strong>
                    <span className="spacer" />
                    {<span className="small muted">{j.pct}%</span>
                        if j.error == ""
                        else <span className="badge failed">Failed</span>}
                </div>
                {<div className="progress"><div style={{"width": str(j.pct) + "%"}} /></div>
                    if j.error == ""
                    else None}
                {<div className="small muted">{j.message}</div> if j.error == "" else None}
                {<ErrorBox
                    message={j.error}
                    on_retry={(lambda { asyncio.create_task(retry(j.note_id, j.label)); }) if j.note_id != "" and not busy else None}
                />
                    if j.error != ""
                    else None}
            </div>
            for j in active
        ]}
        {<ErrorBox message={load_error} on_retry={lambda { asyncio.create_task(load()); }} />
            if load_error != ""
            else None}
        {<Spinner label="Loading notes..." /> if loading else None}
        {<Empty
            icon="📚"
            title="Upload your first notes to get started"
            text="Add a PDF, a text file or a photo of your notes. StudyGraph will read them, pull out the key concepts and link them into a map."
        />
            if not loading and load_error == "" and len(notes) == 0 and len(jobs) == 0
            else None}
        <div className="note-list">
            {[
                <div key={n.id} className="card" style={{"padding": "14px"}}>
                    <div className="note-row">
                        <div className="note-icon">{kind_icon(n.kind)}</div>
                        <div
                            style={{"flex": "1", "minWidth": "0", "cursor": "pointer"}}
                            onClick={lambda { asyncio.create_task(open_note(n.id)); }}
                        >
                            <div className="note-title">{n.title}</div>
                            <div className="small muted">{n.kind.upper()} · {fmt_date(n.created)}{(
                                    " · " + str(n.concepts) + " concepts"
                                )
                                    if n.status == "ready"
                                    else ""}</div>
                        </div>
                        <span className={"badge " + n.status}>{status_label(n)}</span>
                        {<button
                            className="btn sm"
                            disabled={busy}
                            onClick={lambda { asyncio.create_task(retry(n.id, n.title)); }}
                        >Retry</button>
                            if n.status != "ready" and not busy
                            else None}
                        <button
                            className="btn ghost sm icon"
                            title="Delete note"
                            onClick={lambda { asyncio.create_task(remove(n.id, n.title)); }}
                        >🗑️</button>
                    </div>
                    {<div className="small" style={{"color": "var(--danger)", "marginTop": "8px"}}>
                        {n.error}
                    </div>
                        if n.status == "failed" and n.error != ""
                        else None}
                    {(<div className="stack" style={{"marginTop": "12px"}}>
                        {<Spinner label="Opening note..." /> if detail_loading else None}
                        {<ErrorBox
                            message={detail_error}
                            on_retry={lambda { asyncio.create_task(open_note(n.id, True)); }}
                        />
                            if detail_error != ""
                            else None}
                        {(<div className="stack">
                            {<div className="chips">
                                {[
                                    <span key={k.id} className="chip">{k.title}</span>
                                    for k in detail.concepts
                                ]}
                            </div>
                                if len(detail.concepts) > 0
                                else <span
                                    className="small muted"
                                >No concepts extracted yet.</span>}
                            {<a
                                className="small"
                                href={detail.info.file_url}
                                target="_blank"
                                rel="noreferrer"
                            >Open the original file ↗</a>
                                if detail.info.file_url != ""
                                else None}
                            {<div className="note-text">{detail.text}</div>
                                if detail.text != ""
                                else <span
                                    className="small muted"
                                >This note has not been read yet.</span>}
                        </div>)
                            if detail is not None
                            else None}
                    </div>)
                        if open_id == n.id
                        else None}
                </div>
                for n in notes
            ]}
        </div>
    </div>;
}

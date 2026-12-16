impl ctype_for(name: str, given: str) -> str {
    if given in TYPES.values() {
        return given;
    }
    ext = name.split(".")[-1].lower() if "." in name else "";
    return TYPES.get(ext, "");
}

impl title_for(name: str) -> str {
    base = name.rsplit(".", 1)[0] if "." in name else name;
    return base.replace("_", " ").replace("-", " ").strip()[:120];
}

impl size_text(n: int) -> str {
    if n >= 1000000 {
        return str(round(n / 1000000, 1)) + " MB";
    }
    if n >= 1000 {
        return str(int(n / 1000)) + " KB";
    }
    return str(n) + " B";
}

impl kind_label(kind: str) -> str {
    if kind == "pdf" {
        return "PDF";
    }
    if kind == "image" {
        return "Image";
    }
    return "Text";
}

impl kind_icon(kind: str) -> str {
    if kind == "pdf" {
        return "pdf";
    }
    if kind == "image" {
        return "image";
    }
    return "text";
}

impl NoteCard(
    note: NoteInfo,
    live: Progress | None,
    onView: any,
    onRetry: Callable[[str], Coroutine[any, any, None]],
    onDelete: any,
) -> JsxElement {
    status = live.status if live is not None else note.status;
    progress = live.progress if live is not None else note.progress;
    stage = live.message if live is not None else note.stage;
    error = live.error if live is not None and live.error != "" else note.error;
    working = status not in ["ready", "error"];
    return <article className="note-card">
        <div className="row">
            <div className={"note-kind " + note.kind}><Icon name={kind_icon(note.kind)} /></div>
            <div style={{"minWidth": "0", "flex": "1"}}>
                <div className="title" title={note.title}>{note.title}</div>
                <div className="muted small">{kind_label(note.kind)} · {fmt_date(
                        note.created
                    )}{" · " + size_text(note.size) if note.size > 0 else ""}</div>
            </div>
        </div>
        {<img className="thumb" src={note.file_url} alt={"Photo of " + note.title} loading="lazy" />
            if note.kind == "image" and note.file_url != ""
            else None}
        {<div className="progress-line" aria-live="polite">
            <div className="row small">
                <div className="spinner" />
                <span>{stage if stage != "" else "Waiting..."}</span>
                <span className="spacer" />
                <span className="muted">{progress}%</span>
            </div>
            <Meter value={progress / 100} />
        </div>
            if working
            else None}
        {<div className="error-box" style={{"marginBottom": "0"}}>
            <Icon name="alert" />
            <div className="msg small">{error if error != "" else "Processing failed."}</div>
            <button
                className="btn small"
                onClick={lambda { asyncio.create_task(onRetry(note.id)); }}
            ><Icon name="refresh" size={14} />Retry</button>
        </div>
            if status == "error"
            else None}
        {<div className="note-excerpt">
            {note.excerpt if note.excerpt != "" else "No text yet."}
        </div>
            if status == "ready"
            else None}
        <div className="row">
            {<span className="badge accent">{note.concept_count} concepts</span>
                if status == "ready"
                else None}
            <span className="spacer" />
            <button
                className="btn small ghost"
                onClick={lambda { onView(note.id); }}
                disabled={working and note.excerpt == ""}
            ><Icon name="eye" size={14} />View</button>
            <button
                className="btn small ghost danger"
                aria-label={"Delete " + note.title}
                onClick={lambda { onDelete(note.id); }}
                disabled={working}
            ><Icon name="trash" size={14} /></button>
        </div>
    </article>;
}

impl NoteViewer(courseId: str, noteId: str, onClose: any) -> JsxElement {
    has detail: NoteDetail | None = None;
    has problem: str = "";

    async def load {
        problem = "";
        try {
            detail = await get_note(courseId, noteId);
        } except Exception as e {
            problem = err_text(e);
        }
    }

    async can with entry {
        await load();
    }

    title = detail.info.title if detail is not None else "Note";
    return <Modal title={title} onClose={onClose} wide={True}>
        <ErrorBox message={problem} onRetry={load} />
        {<Spinner label="Loading note..." /> if detail is None and problem == "" else None}
        {<div className="stack">
            {<div className="row wrap">
                {<img
                    src={detail.info.file_url}
                    alt={detail.info.title}
                    style={{"maxWidth": "100%", "maxHeight": "360px", "borderRadius": "12px", "border": "1px solid var(--border)"}}
                />
                    if detail.info.kind == "image" and detail.info.file_url != ""
                    else None}
                {<a
                    className="btn small"
                    href={detail.info.file_url}
                    target="_blank"
                    rel="noreferrer"
                ><Icon name="pdf" size={14} />Open original PDF</a>
                    if detail.info.kind == "pdf" and detail.info.file_url != ""
                    else None}
            </div>
                if detail.info.file_url != ""
                else None}
            {<div>
                <div className="section-label">Concepts from this note</div>
                <div className="chips">
                    {[<span key={c.id} className="chip">{c.title}</span> for c in detail.concepts]}
                </div>
            </div>
                if len(detail.concepts) > 0
                else None}
            <div>
                <div className="section-label">
                    {"Text read from your file" if detail.info.kind != "text" else "Text"}
                </div>
                <div className="note-text">
                    {detail.text
                        if detail.text != ""
                        else "No text has been read from this note yet."}
                </div>
            </div>
        </div>
            if detail is not None
            else None}
    </Modal>;
}

impl NotesTab(courseId: str, onChanged: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has notes: list[NoteInfo] = [];
    has loading: bool = True;
    has problem: str = "";
    has version: int = 0;
    has over: bool = False;
    has uploading: str = "";
    has pasteOpen: bool = False;
    has pasteTitle: str = "";
    has pasteText: str = "";
    has viewing: str = "";
    has deleting: str = "";
    has picker: Ref[any] = Ref(None);

    async def load -> list[NoteInfo] {
        problem = "";
        got: list[NoteInfo] = [];
        try {
            got = await list_notes(courseId);
            notes = got;
        } except Exception as e {
            problem = err_text(e);
        }
        loading = False;
        return got;
    }

    async def process(nid: str) {
        if nid in RUNNING {
            return;
        }
        RUNNING.add(nid);
        LIVE[nid] = Progress(note_id=nid, status="queued", progress=2, message="Starting...");
        version = bump();
        try {
            async for p in process_note(courseId, nid) {
                LIVE[nid] = p;
                version = bump();
            }
        } except Exception as e {
            LIVE[nid] = Progress(
                note_id=nid,
                status="error",
                progress=0,
                message="Failed",
                done=True,
                error=err_text(e),
            );
            version = bump();
        }
        RUNNING.discard(nid);
        await load();
        if nid in LIVE {
            del LIVE[nid];
        }
        version = bump();
        await onChanged();
    }

    async def upload_files(files: any) {
        count = int(files.length);
        if count == 0 {
            return;
        }
        problem = "";
        made: list[str] = [];
        for i in range(count) {
            blob: any = files.item(i);
            name = str(blob.name);
            ct = ctype_for(name, str(blob.type));
            if ct == "" {
                problem = f"\"{name}\" isn't supported. Upload a PDF, a .txt or .md file, or a "
                    f"PNG, JPG, WebP or GIF image.";
                continue;
            }
            if int(blob.size) > 20000000 {
                problem = f"\"{name}\" is larger than 20 MB. Try splitting it into smaller files.";
                continue;
            }
            uploading = f"Uploading {name}...";
            try {
                info: NoteInfo = await add_note(courseId, title_for(name), File(blob, ct));
                made.append(info.id);
                await load();
            } except Exception as e {
                problem = f"Couldn't upload \"{name}\": " + err_text(e);
            }
        }
        uploading = "";
        if picker.current is not None {
            picker.current.value = "";
        }
        await onChanged();
        for nid in made {
            await process(nid);
        }
    }

    async def picked(e: any) {
        await upload_files(e.target.files);
    }

    async def dropped(e: any) {
        e.preventDefault();
        over = False;
        await upload_files(e.dataTransfer.files);
    }

    async def save_paste(e: any) {
        e.preventDefault();
        if pasteText.strip() == "" {
            problem = "Paste some notes first.";
            return;
        }
        problem = "";
        uploading = "Saving your notes...";
        try {
            info: NoteInfo = await add_text_note(courseId, pasteTitle, pasteText);
            await load();
            pasteText = "";
            pasteTitle = "";
            pasteOpen = False;
            uploading = "";
            await onChanged();
            await process(info.id);
        } except Exception as err {
            problem = err_text(err);
            uploading = "";
        }
    }

    async def retry(nid: str) {
        await process(nid);
    }

    async def confirm_delete {
        nid = deleting;
        deleting = "";
        try {
            await delete_note(courseId, nid);
            await load();
            await onChanged();
        } except Exception as e {
            problem = err_text(e);
        }
    }

    async can with entry {
        got = await load();
        for n in got {
            if n.status not in ["ready", "error"] {
                asyncio.create_task(process(n.id));
            }
        }
    }

    working = len([n for n in notes if n.status not in ["ready", "error"]])
        + len([
            k
            for k in LIVE.keys()
            if k not in [n.id for n in notes if n.status not in ["ready", "error"]]
        ]);
    return <div data-v={version}>
        <div className="upload-grid">
            <div
                className={"dropzone over" if over else "dropzone"}
                role="button"
                tabIndex={0}
                aria-label="Upload notes: drop files here or click to choose"
                onClick={lambda { picker.current.click(); }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" or e.key == " " {
                        e.preventDefault();
                        picker.current.click();
                    }
                }}
                onDragOver={lambda (e: any) {
                    e.preventDefault();
                    over = True;
                }}
                onDragLeave={lambda { over = False; }}
                onDrop={dropped}
            >
                <div className="dz-icon"><Icon name="upload" size={24} /></div>
                <strong>Drop lecture notes here, or click to browse</strong>
                <p
                    className="muted small"
                    style={{"margin": "6px 0 0"}}
                >PDF, text or Markdown, or photos of handwritten notes and whiteboards (PNG, JPG, WebP). Up to 20 MB each.</p>
                <input
                    ref={picker}
                    type="file"
                    multiple={True}
                    accept=".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif"
                    style={{"display": "none"}}
                    onChange={picked}
                />
            </div>
            <div
                className="card"
                style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}
            >
                <div className="row"><Icon name="paste" /><strong>Paste notes as text</strong></div>
                {<form className="stack" style={{"gap": "8px"}} onSubmit={save_paste}>
                    <input
                        className="input"
                        placeholder="Title (optional)"
                        value={pasteTitle}
                        aria-label="Note title"
                        onInput={lambda (e: any) { pasteTitle = e.target.value; }}
                    />
                    <textarea
                        className="textarea"
                        rows={5}
                        placeholder="Paste or type your notes..."
                        value={pasteText}
                        aria-label="Note text"
                        onInput={lambda (e: any) { pasteText = e.target.value; }}
                    />
                    <div className="row">
                        <button
                            className="btn primary small"
                            type="submit"
                            disabled={uploading != ""}
                        >Save and process</button>
                        <button
                            className="btn small"
                            type="button"
                            onClick={lambda { pasteOpen = False; }}
                        >Cancel</button>
                    </div>
                </form>
                    if pasteOpen
                    else <div>
                        <p
                            className="muted small"
                            style={{"margin": "0 0 10px"}}
                        >Typed notes or copied slides work too.</p>
                        <button className="btn small" onClick={lambda { pasteOpen = True; }}><Icon
                                name="plus"
                                size={14}
                            />Paste text</button>
                    </div>}
            </div>
        </div>
        <ErrorBox message={problem} />
        {<div className="loading"><div className="spinner" /><span>{uploading}</span></div>
            if uploading != ""
            else None}
        {<div className="row" style={{"marginBottom": "14px"}}>
            <h3 style={{"fontSize": "16px"}}>Your notes</h3>
            <span className="badge">{len(notes)}</span>
            <span className="spacer" />
            {<span className="badge accent"><span
                    className="spinner"
                    style={{"width": "12px", "height": "12px", "borderWidth": "2px"}}
                />Processing {working}</span>
                if working > 0
                else None}
        </div>
            if len(notes) > 0
            else None}
        {<Spinner label="Loading notes..." /> if loading else None}
        {<EmptyState
            icon="notes"
            title="Upload your first notes to get started"
            text="Drop a PDF, a text file or a photo of your notes above. StudyGraph will read it, pull out the key concepts and build your concept map."
        />
            if not loading and len(notes) == 0 and problem == ""
            else None}
        <div className="note-list">
            {[
                <NoteCard
                    key={n.id}
                    note={n}
                    live={LIVE.get(n.id, None)}
                    onView={lambda (nid: str) { viewing = nid; }}
                    onRetry={retry}
                    onDelete={lambda (nid: str) { deleting = nid; }}
                />
                for n in notes
            ]}
        </div>
        {<NoteViewer courseId={courseId} noteId={viewing} onClose={lambda { viewing = ""; }} />
            if viewing != ""
            else None}
        {<Modal title="Delete this note?" onClose={lambda { deleting = ""; }}>
            <p
            >The note is removed, and so are concepts that came only from it. Concepts also found in other notes are kept.</p>
            <div className="row" style={{"justifyContent": "flex-end"}}>
                <button className="btn" onClick={lambda { deleting = ""; }}>Cancel</button>
                <button
                    className="btn primary"
                    style={{"background": "var(--danger)", "borderColor": "var(--danger)"}}
                    onClick={confirm_delete}
                >Delete note</button>
            </div>
        </Modal>
            if deleting != ""
            else None}
    </div>;
}

impl bump -> int {
    VERSION += 1;
    return VERSION;
}

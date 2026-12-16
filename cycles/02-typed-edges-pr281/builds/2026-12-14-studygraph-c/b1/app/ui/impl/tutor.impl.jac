impl inline_parts(text: str, refs: list[NoteRef], on_cite: any) -> list[any] {
    out: list[any] = [];
    bold_parts = text.split("**");
    for (bi, chunk) in enumerate(bold_parts) {
        pieces: list[any] = [];
        rest = chunk;
        while True {
            start = rest.find("[");
            if start < 0 {
                break;
            }
            end = rest.find("]", start);
            if end < 0 {
                break;
            }
            label = rest[start + 1:end];
            if label.isdigit() and len(label) <= 2 {
                if start > 0 {
                    pieces.append(rest[:start]);
                }
                num = int(label);
                title = refs[num - 1].title if num >= 1 and num <= len(refs) else "";
                note_id = refs[num - 1].id if num >= 1 and num <= len(refs) else "";
                pieces.append(
                    <button
                        key={f"c{bi}-{len(pieces)}"}
                        className="cite"
                        title={("From " + title) if title != "" else "Source"}
                        onClick={lambda { on_cite(note_id); }}
                    >{label}</button>,
                );
                rest = rest[end + 1:];
            } else {
                pieces.append(rest[:end + 1]);
                rest = rest[end + 1:];
            }
        }
        if rest != "" {
            pieces.append(rest);
        }
        if bi % 2 == 1 {
            out.append(<strong key={f"b{bi}"}>{pieces}</strong>);
        } else {
            for p in pieces {
                out.append(p);
            }
        }
    }
    return out;
}

impl RichText(text: str, refs: list[NoteRef], on_cite: any) -> JsxElement {
    blocks: list[any] = [];
    items: list[any] = [];
    ordered = False;
    para: list[str] = [];
    lines = text.split("\n");
    n = 0;
    for raw in lines + [""] {
        line = raw.strip();
        is_item = line.startswith("- ") or line.startswith("* ") or line.startswith("• ");
        is_num = len(line) > 2
            and line[0].isdigit()
            and (line[1:3] == ". " or (len(line) > 3 and line[1].isdigit() and line[2:4] == ". "));
        if (is_item or is_num) {
            if len(para) > 0 {
                blocks.append(
                    <p key={"p" + str(n)}>{inline_parts(" ".join(para), refs, on_cite)}</p>
                );
                n += 1;
                para = [];
            }
            body = line[2:] if is_item else line[line.find(". ") + 2:];
            ordered = is_num;
            items.append(<li key={"i" + str(len(items))}>{inline_parts(body, refs, on_cite)}</li>);
            continue;
        }
        if len(items) > 0 {
            blocks.append(
                <ol key={"l" + str(n)}>{items}</ol>
                    if ordered
                    else <ul key={"l" + str(n)}>{items}</ul>,
            );
            n += 1;
            items = [];
        }
        if line == "" {
            if len(para) > 0 {
                blocks.append(
                    <p key={"p" + str(n)}>{inline_parts(" ".join(para), refs, on_cite)}</p>
                );
                n += 1;
                para = [];
            }
        } elif line.startswith("#") {
            if len(para) > 0 {
                blocks.append(
                    <p key={"p" + str(n)}>{inline_parts(" ".join(para), refs, on_cite)}</p>
                );
                n += 1;
                para = [];
            }
            blocks.append(
                <h4 key={"h" + str(n)}>{inline_parts(line.lstrip("#").strip(), refs, on_cite)}</h4>
            );
            n += 1;
        } else {
            para.append(line);
        }
    }
    return <div className="rich">{blocks}</div>;
}

impl TutorTab(course_id: str) -> JsxElement {
    has turns: list[ChatTurn] = [];
    has suggestions: list[str] = [];
    has note_count: int = 0;
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has pending: str = "";
    has streaming: str = "";
    has busy: bool = False;
    has send_error: str = "";
    has viewing_note: str = "";
    has bottom: Ref[any] = Ref(None);

    async def load {
        try {
            got: TutorState = await tutor_state(course_id);
            turns = got.turns;
            suggestions = got.suggestions;
            note_count = got.note_count;
            error = "";
        } except RemoteError as err {
            error = error_text(err);
        }
        loading = False;
    }

    async def ask(question: str, retry: bool) {
        q = question.strip();
        if (q == "" and not retry) or busy {
            return;
        }
        busy = True;
        send_error = "";
        draft = "";
        pending = q;
        streaming = "";
        acc = "";
        base = [t for t in turns];
        if retry {
            while len(base) > 0 and base[-1].role == "assistant" and base[-1].error != "" {
                base = base[:-1];
            }
            if len(base) > 0 and base[-1].role == "user" {
                pending = base[-1].text;
                base = base[:-1];
            }
            turns = base;
        }
        try {
            async for item in ask_tutor(course_id, q, retry) {
                piece: ChatPiece = item;
                if piece.kind == "start" and piece.turn is not None {
                    base = base + [piece.turn];
                    turns = base;
                    pending = "";
                } elif piece.kind == "text" {
                    acc = acc + piece.text;
                    streaming = acc;
                } elif piece.kind == "done" and piece.turn is not None {
                    base = base + [piece.turn];
                    turns = base;
                    streaming = "";
                } elif piece.kind == "error" {
                    if piece.turn is not None {
                        base = base + [piece.turn];
                        turns = base;
                    } else {
                        send_error = piece.text;
                    }
                    streaming = "";
                }
            }
        } except RemoteError as err {
            send_error = error_text(err);
            streaming = "";
            await load();
        }
        pending = "";
        busy = False;
    }

    async def send(e: any) {
        e.preventDefault();
        await ask(draft, False);
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(course_id);
            turns = [];
        } except RemoteError as err {
            send_error = error_text(err);
        }
    }

    def open_note(note_id: str) {
        if note_id != "" {
            viewing_note = note_id;
        }
    }

    async can with [course_id] entry {
        loading = True;
        turns = [];
        await load();
    }

    can with [turns, streaming, pending] entry {
        if bottom.current is not None {
            bottom.current.scrollIntoView({"block": "end", "behavior": "smooth"});
        }
    }

    if loading {
        return <section className="tab-panel"><Spinner label="Opening your tutor…" /></section>;
    }
    if error != "" {
        return <section className="tab-panel">
            <ErrorBox message={error} on_retry={load} />
        </section>;
    }

    last_failed = len(turns) > 0 and turns[-1].role == "assistant" and turns[-1].error != "";
    bubbles: list[any] = [];
    for t in turns {
        if t.role == "user" {
            bubbles.append(
                <div key={t.id} className="msg user"><div className="bubble">{t.text}</div></div>
            );
        } else {
            bubbles.append(
                <div key={t.id} className="msg tutor">
                    <div className="avatar-t" aria-hidden="true">✦</div>
                    <div className={"bubble" + (" failed" if t.error != "" else "")}>
                        {<RichText text={t.text} refs={t.citations} on_cite={open_note} />
                            if t.text != ""
                            else None}
                        {<div className="msg-error">{t.error}</div> if t.error != "" else None}
                        {<div className="sources">
                            <span className="muted small">Sources:</span>
                            {[
                                <button
                                    key={r.id}
                                    className="source-chip"
                                    onClick={lambda { open_note(r.id); }}
                                >📄 {r.title}</button>
                                for r in t.citations
                            ]}
                        </div>
                            if len(t.citations) > 0
                            else None}
                        {<div className="muted small not-covered">Not found in your notes</div>
                            if t.error == "" and len(t.citations) == 0
                            else None}
                    </div>
                </div>,
            );
        }
    }

    empty = <div className="chat-empty">
        <div className="empty-icon">✦</div>
        <h3>Ask your notes anything</h3>
        <p
            className="muted"
        >The tutor answers only from this course's notes and shows which note each answer came from. If your notes don't cover something, it will tell you.</p>
        <div className="starter-list">
            {[
                <button
                    key={s}
                    className="starter"
                    onClick={lambda { ask(s, False) }}
                    disabled={note_count == 0}
                >{s}</button>
                for s in suggestions
            ]}
        </div>
        {<p
            className="muted small"
        >Upload notes in the Notes tab first, so the tutor has something to answer from.</p>
            if note_count == 0
            else None}
    </div>;

    return <section className="tab-panel chat-panel card">
        <div className="chat-head">
            <div><strong>Tutor</strong> <span
                    className="muted small"
                >· answers from your notes only</span></div>
            {<button
                className="btn btn-ghost small"
                onClick={clear}
                disabled={busy}
            >Clear chat</button>
                if len(turns) > 0
                else None}
        </div>
        <div className="chat-log" aria-live="polite">
            {empty if len(turns) == 0 and pending == "" else None}
            {bubbles}
            {<div className="msg user"><div className="bubble">{pending}</div></div>
                if pending != ""
                else None}
            {<div className="msg tutor">
                <div className="avatar-t" aria-hidden="true">✦</div>
                <div className="bubble">
                    {<RichText text={streaming} refs={[]} on_cite={open_note} />
                        if streaming != ""
                        else <span className="typing"><i></i><i></i><i></i></span>}
                    <span className="caret"></span>
                </div>
            </div>
                if busy and (streaming != "" or pending == "")
                else None}
            {<ErrorBox
                message={send_error}
                on_retry={lambda { ask("", True) }}
                retry_label="Retry"
            />
                if send_error != ""
                else None}
            {<div className="retry-row">
                <button
                    className="btn btn-secondary small"
                    onClick={lambda { ask("", True) }}
                    disabled={busy}
                >↻ Retry last question</button>
            </div>
                if last_failed and not busy
                else None}
            <div ref={bottom}></div>
        </div>
        <form className="chat-input" onSubmit={send}>
            <textarea
                rows={1}
                value={draft}
                placeholder="Ask a question about your notes…"
                disabled={busy}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" and not e.shiftKey {
                        e.preventDefault();
                        asyncio.create_task(ask(draft, False));
                    }
                }}
            ></textarea>
            <button
                className="btn btn-primary"
                type="submit"
                disabled={busy or draft.strip() == ""}
            >{"…" if busy else "Send"}</button>
        </form>
        {<NoteViewer note_id={viewing_note} on_close={lambda { viewing_note = ""; }} />
            if viewing_note != ""
            else None}
    </section>;
}

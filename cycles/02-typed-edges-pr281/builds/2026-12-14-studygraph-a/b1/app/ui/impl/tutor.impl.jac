impl rich_parts(text: str) -> list[list[str]] {
    out: list[list[str]] = [];
    buf = "";
    i = 0;
    n = len(text);
    while i < n {
        if text[i:i + 2] == "**" {
            end = text.find("**", i + 2);
            if end > i + 2 and "\n" not in text[i + 2:end] {
                if buf != "" {
                    out.append(["t", buf]);
                    buf = "";
                }
                out.append(["b", text[i + 2:end]]);
                i = end + 2;
                continue;
            }
        }
        if text[i] == "[" {
            end = text.find("]", i + 1);
            if end > i + 2 and end - i < 300 and "\n" not in text[i + 1:end] {
                if buf != "" {
                    out.append(["t", buf]);
                    buf = "";
                }
                out.append(["c", text[i + 1:end]]);
                i = end + 1;
                continue;
            }
        }
        buf += text[i];
        i += 1;
    }
    if buf != "" {
        out.append(["t", buf]);
    }
    return out;
}

impl RichText(text: str) -> JsxElement {
    out: list[JsxElement] = [];
    for (i, part) in enumerate(rich_parts(text)) {
        if part[0] == "b" {
            out.append(<b key={str(i)}>{part[1]}</b>);
        } elif part[0] == "c" {
            out.append(<span key={str(i)} className="cite">📄 {part[1]}</span>);
        } else {
            out.append(<span key={str(i)}>{part[1]}</span>);
        }
    }
    return <>{out}</>;
}

impl TutorTab(courseId: str) -> JsxElement {
    has entries: list[ChatEntry] = [];
    has loading: bool = True;
    has loadError: str = "";
    has draft: str = "";
    has busy: bool = False;
    has streaming: str = "";
    has failed: str = "";
    has pending: str = "";
    has clearing: bool = False;
    has bottom: Ref[any] = Ref(None);

    async def load {
        loadError = "";
        try {
            found: list[ChatEntry] = await chat_history(courseId);
            entries = found;
        } except RemoteError as e {
            loadError = error_text(e);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        entries = [];
        streaming = "";
        failed = "";
        await load();
    }

    can with [entries, streaming, busy, failed] entry {
        el: any = bottom.current;
        if el is not None {
            el.scrollIntoView({"block": "end"});
        }
    }

    async def ask(question: str, retry: bool) {
        q = question.strip();
        if q == "" or busy {
            return;
        }
        busy = True;
        failed = "";
        pending = q;
        draft = "";
        stamp = str(new(Date).toISOString());
        log: list[ChatEntry] = list(entries);
        if not (retry and len(log) > 0 and log[-1].role == "user" and log[-1].text == q) {
            log.append(ChatEntry(id="local-" + stamp, role="user", text=q, at=stamp));
        }
        entries = log;
        acc = "";
        cites: list[str] = [];
        grounded = True;
        problem = "";
        try {
            async for piece in ask_tutor(courseId, q, retry) {
                p: ChatPiece = piece;
                if p.kind == "text" {
                    acc = acc + p.text;
                    streaming = acc;
                } elif p.kind == "done" {
                    cites = p.citations;
                    grounded = p.grounded;
                } elif p.kind == "error" {
                    problem = p.text;
                }
            }
        } except RemoteError as e {
            problem = error_text(e);
        }
        if problem != "" {
            failed = problem;
            if acc != "" {
                entries = log + [
                    ChatEntry(
                        id="local-a-" + stamp,
                        role="assistant",
                        text=acc + " …",
                        at=stamp,
                        grounded=False,
                    ),
                ];
            }
        } else {
            entries = log + [
                ChatEntry(
                    id="local-a-" + stamp,
                    role="assistant",
                    text=acc,
                    at=stamp,
                    citations=cites,
                    grounded=grounded,
                ),
            ];
            pending = "";
        }
        streaming = "";
        busy = False;
    }

    async def send(e: any) {
        e.preventDefault();
        await ask(draft, False);
    }

    async def retry {
        await ask(pending, True);
    }

    async def clear {
        clearing = True;
        try {
            await clear_chat(courseId);
            entries = [];
            failed = "";
        } except RemoteError as e {
            failed = error_text(e);
        }
        clearing = False;
    }

    async def key_down(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            await ask(draft, False);
        }
    }

    if loading {
        return <Spinner label="Loading your chat" />;
    }
    if loadError != "" {
        return <ErrorBox message={loadError} onRetry={load} />;
    }
    starters = [
        "Summarise my notes in five bullet points",
        "What are the most important concepts to know?",
        "Explain the hardest idea in my notes simply",
        "Quiz me with one question",
    ];
    bubbles: list[JsxElement] = [];
    for m in entries {
        bubbles.append(
            <div key={m.id} className={"msg " + m.role}>
                {<RichText text={m.text} /> if m.role == "assistant" else m.text}
                {(<div className="cites">
                    <span
                        className="cite"
                        style={{"border": "none", "background": "transparent"}}
                    >Sources:</span>
                    {[<span key={t} className="cite">📄 {t}</span> for t in m.citations]}
                </div>)
                    if m.role == "assistant" and len(m.citations) > 0
                    else None}
                {<div className="cites"><span className="cite">Not found in your notes</span></div>
                    if m.role == "assistant" and not m.grounded and len(m.citations) == 0
                    else None}
            </div>,
        );
    }
    return <div className="tutor-tab">
        <div className="section-title" style={{"marginBottom": "0.6rem"}}>
            <p
                className="muted"
                style={{"margin": "0"}}
            >Answers come only from your notes in this course, with the notes they use. If your notes don't cover something, the tutor says so.</p>
            {<button
                className="btn btn-ghost btn-small"
                disabled={clearing or busy}
                onClick={clear}
            >{"Clearing..." if clearing else "Clear chat"}</button>
                if len(entries) > 0
                else None}
        </div>
        <div className="chat">
            <div className="chat-log" aria-live="polite">
                {(<div className="empty-state" style={{"border": "none"}}>
                    <div className="empty-icon">💬</div>
                    <h3>Ask about your notes</h3>
                    <p>Ask anything about this course. Try one of these:</p>
                    <div className="starter-list">
                        {[
                            <button
                                key={s}
                                className="btn btn-small"
                                onClick={lambda { ask(s, False) }}
                            >{s}</button>
                            for s in starters
                        ]}
                    </div>
                </div>)
                    if len(entries) == 0 and not busy
                    else None}
                {bubbles}
                {(<div className="msg assistant">
                    {<RichText text={streaming} />
                        if streaming != ""
                        else <span className="typing"><span /><span /><span /></span>}
                </div>)
                    if busy
                    else None}
                {(<div className="msg error">
                    <ErrorBox message={failed} onRetry={retry if pending != "" else None} />
                </div>)
                    if failed != ""
                    else None}
                <div ref={bottom} />
            </div>
            <form className="chat-form" onSubmit={send}>
                <textarea
                    rows={1}
                    value={draft}
                    placeholder="Ask a question about your notes..."
                    aria-label="Your question"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={key_down}
                />
                <button
                    className="btn btn-primary"
                    type="submit"
                    disabled={busy or draft.strip() == ""}
                >{"..." if busy else "Send"}</button>
            </form>
        </div>
    </div>;
}

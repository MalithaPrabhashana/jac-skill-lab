impl render_answer(text: str) -> list[JsxElement] {
    out: list[JsxElement] = [];
    for (li, line) in enumerate(text.split("\n")) {
        body = line;
        bullet = False;
        stripped = line.lstrip();
        if stripped.startswith("- ") or stripped.startswith("* ") {
            body = stripped[2:];
            bullet = True;
        }
        parts: list[JsxElement] = [];
        rest = body;
        k = 0;
        while rest != "" {
            at = rest.find("[Note:");
            if at < 0 {
                break;
            }
            end = rest.find("]", at);
            if end < 0 {
                break;
            }
            parts.append(<span key={str(k)}>{render_bold(rest[:at], str(k))}</span>);
            title = rest[at + 6:end].strip();
            parts.append(
                <span
                    key={str(k) + "c"}
                    className="cite"
                    title={"From your note: " + title}
                >📄 {title}</span>,
            );
            rest = rest[end + 1:];
            k += 1;
        }
        parts.append(<span key="tail">{render_bold(rest, "t")}</span>);
        out.append(
            <div
                key={str(li)}
                style={{"paddingLeft": "1.1em", "textIndent": "-0.8em"} if bullet else {"minHeight": "0.6em"}}
            >{"• " if bullet else ""}{parts}</div>,
        );
    }
    return out;
}

impl render_bold(text: str, prefix: str) -> list[JsxElement] {
    pieces = text.split("**");
    return [
        <b key={prefix + str(i)}>{p}</b> if i % 2 == 1 else <span key={prefix + str(i)}>{p}</span>
        for (i, p) in enumerate(pieces)
    ];
}

impl TutorTab(course_id: str, course_name: str) -> JsxElement {
    has entries: list[ChatEntryView] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has asking: str = "";
    has streamed: str = "";
    has sources: list[str] = [];
    has busy: bool = False;
    has failed_question: str = "";
    has fail_message: str = "";
    has log: Ref[any] = Ref(None);

    async def load {
        try {
            got = await chat_history(course_id);
            entries = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def send(text: str) {
        question = text.strip();
        if question == "" or busy {
            return;
        }
        busy = True;
        asking = question;
        streamed = "";
        sources = [];
        failed_question = "";
        fail_message = "";
        draft = "";
        acc = "";
        try {
            async for p in ask_tutor(course_id, question) {
                piece: ChatPiece = p;
                if piece.kind == "text" {
                    acc = acc + piece.text;
                    streamed = acc;
                } elif piece.kind == "sources" {
                    sources = piece.citations;
                } elif piece.kind == "error" {
                    failed_question = question;
                    fail_message = piece.text;
                }
            }
        } except RemoteError as e {
            failed_question = question;
            fail_message = e.detail or "The connection was interrupted. Please retry.";
        }
        try {
            got = await chat_history(course_id);
            entries = got;
        } except RemoteError as e {
            error = e.detail;
        }
        asking = "";
        streamed = "";
        busy = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await send(draft);
    }

    async def retry {
        await send(failed_question);
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(course_id);
            entries = [];
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        await load();
    }

    can with [entries, streamed, asking, loading] entry {
        el: any = log.current;
        if el is not None {
            el.scrollTop = el.scrollHeight;
        }
    }

    starters = [
        "Summarize the key ideas in my notes",
        "What are the most important concepts to remember?",
        "Explain the hardest idea in my notes simply",
        "Ask me a question to test my understanding",
    ];

    if loading {
        return <Loading text="Loading your chat…" />;
    }
    if error != "" {
        return <ErrorBox message={error} on_retry={load} />;
    }

    bubbles = [
        <div key={m.id} className={"bubble " + m.role + (" failed" if m.failed else "")}>
            {render_answer(m.text) if m.role == "assistant" else m.text}
            {<div className="row small" style={{"marginTop": "8px", "gap": "6px"}}>
                <span className="muted">Sources:</span>
                {[<span key={c} className="cite">📄 {c}</span> for c in m.citations]}
            </div>
                if m.role == "assistant" and m.citations
                else None}
            {<div
                className="small muted"
                style={{"marginTop": "6px"}}
            >This answer was cut off.</div>
                if m.failed
                else None}
        </div>
        for m in entries
    ];

    return <div className="card chat">
        <div
            className="row between"
            style={{"padding": "12px 16px", "borderBottom": "1px solid var(--border)"}}
        >
            <div>
                <b>Tutor</b>
                <div
                    className="small muted"
                >Answers only from your {course_name} notes, with sources.</div>
            </div>
            {<button className="btn small ghost" onClick={clear} disabled={busy}>Clear chat</button>
                if entries
                else None}
        </div>
        <div className="chat-log" ref={log} aria-live="polite">
            {<div className="empty" style={{"padding": "24px 8px"}}>
                <div className="icon" aria-hidden="true">💬</div>
                <h3>Ask anything about your notes</h3>
                <p
                >The tutor only uses what you uploaded, cites the note it used, and tells you when your notes don't cover something.</p>
                <div className="suggest">
                    {[
                        <button key={s} className="btn small" onClick={lambda { send(s) }}>
                            {s}
                        </button>
                        for s in starters
                    ]}
                </div>
            </div>
                if not entries and asking == ""
                else None}
            {bubbles}
            {<div className="bubble user">{asking}</div> if asking != "" else None}
            {<div className="bubble assistant">
                {render_answer(streamed)
                    if streamed != ""
                    else <span className="row small muted">
                        <Spinner />
                        {"Reading " + ", ".join(sources) + "…"
                            if sources
                            else "Searching your notes…"}
                    </span>}
                {<span className="caret" /> if streamed != "" else None}
            </div>
                if asking != "" and failed_question == ""
                else None}
            {<ErrorBox message={fail_message} on_retry={retry} />
                if failed_question != ""
                else None}
        </div>
        <form className="chat-input" onSubmit={submit}>
            <textarea
                value={draft}
                rows={1}
                placeholder="Ask a question about your notes…"
                aria-label="Your question"
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" and not e.shiftKey {
                        e.preventDefault();
                        asyncio.create_task(send(e.target.value));
                    }
                }}
            />
            <button className="btn primary" type="submit" disabled={busy or draft.strip() == ""}>
                {"…" if busy else "Send"}
            </button>
        </form>
    </div>;
}

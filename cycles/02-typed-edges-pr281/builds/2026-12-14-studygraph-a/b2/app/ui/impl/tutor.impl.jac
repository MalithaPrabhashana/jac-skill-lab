impl inline_parts(text: str, keyBase: str) -> list[any] {
    out: list[any] = [];
    plain = "";
    i = 0;
    n = len(text);
    while i < n {
        if text[i:i + 2] == "**" {
            close = text.find("**", i + 2);
            if close > i + 2 {
                if plain != "" {
                    out.append(plain);
                    plain = "";
                }
                out.append(<strong key={f"{keyBase}-{i}"}>{text[i + 2:close]}</strong>);
                i = close + 2;
                continue;
            }
        }
        if text[i] == "[" {
            close = text.find("]", i + 1);
            inner = text[i + 1:close] if close > i + 1 else "";
            if inner != "" and len(inner) <= 3 and inner.isdigit() {
                plain = plain.rstrip();
                if plain != "" {
                    out.append(plain);
                    plain = "";
                }
                out.append(<sup key={f"{keyBase}-{i}"} className="cite">{inner}</sup>);
                i = close + 1;
                continue;
            }
        }
        plain = plain + text[i];
        i += 1;
    }
    if plain != "" {
        out.append(plain);
    }
    return out;
}

impl Rich(text: str) -> JsxElement {
    blocks: list[any] = [];
    bullets: list[any] = [];
    lines: list[str] = text.split("\n");
    for (i, raw) in enumerate(lines) {
        line = raw.strip();
        is_bullet = line.startswith("- ") or line.startswith("* ") or line.startswith("• ");
        if is_bullet {
            bullets.append(<li key={f"b{i}"}>{inline_parts(line[2:], f"b{i}")}</li>);
            continue;
        }
        if len(bullets) > 0 {
            blocks.append(<ul key={f"u{i}"}>{bullets}</ul>);
            bullets = [];
        }
        if line != "" {
            blocks.append(<p key={f"p{i}"}>{inline_parts(line, f"p{i}")}</p>);
        }
    }
    if len(bullets) > 0 {
        blocks.append(<ul key="u-end">{bullets}</ul>);
    }
    return <div className="rich">{blocks}</div>;
}

impl Sources(cites: list[NoteRef]) -> JsxElement | None {
    if len(cites) == 0 {
        return None;
    }
    return <div className="sources">
        <span className="muted small">Sources:</span>
        {[
            <span key={c.id} className="source-chip"><b>{i + 1}</b> {c.title}</span>
            for (i, c) in enumerate(cites)
        ]}
    </div>;
}

impl TutorTab(courseId: str) -> JsxElement {
    has messages: list[ChatMessage] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has sending: bool = False;
    has asking: str = "";
    has streamed: str = "";
    has sendError: str = "";
    has starters: list[str] = [];
    has bottom: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            messages = await chat_history(courseId);
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        messages = [];
        streamed = "";
        asking = "";
        await load();
        try {
            g: ConceptGraph = await get_graph(courseId);
            ranked = sorted(g.concepts, key=lambda (k: ConceptInfo) -> float { k.mastery });
            starters = [f"Explain {k.name} in simple terms." for k in ranked[0:2]]
                + (
                    [f"How are {ranked[0].name} and {ranked[1].name} connected?"]
                        if len(ranked) > 1
                        else []
                );
        } except RemoteError as e {
            starters = [];
        }
    }

    can with [messages, streamed, asking] entry {
        if bottom.current is not None {
            bottom.current.scrollIntoView({"block": "end", "behavior": "smooth"});
        }
    }

    async def send_text(text: str, retry: bool) {
        question = text.strip();
        if question == "" or sending {
            return;
        }
        sending = True;
        sendError = "";
        asking = question;
        streamed = "";
        draft = "";
        acc = "";
        failed = "";
        try {
            async for piece in ask_tutor(courseId, question, retry) {
                p: ChatPiece = piece;
                if p.kind == "text" {
                    acc = acc + p.text;
                    streamed = acc;
                } elif p.kind == "error" {
                    failed = p.text;
                }
            }
        } except RemoteError as e {
            failed = error_text(e);
        }
        try {
            messages = await chat_history(courseId);
        } except RemoteError as e {
            error = error_text(e);
        }
        if failed != "" {
            sendError = failed;
        }
        asking = "";
        streamed = "";
        sending = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await send_text(draft, False);
    }

    async def on_key(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            await send_text(draft, False);
        }
    }

    async def retry_last {
        users = [m for m in messages if m.role == "user"];
        if len(users) > 0 {
            await send_text(users[-1].text, True);
        }
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(courseId);
            messages = [];
            sendError = "";
        } except RemoteError as e {
            error = error_text(e);
        }
    }

    if loading {
        return <div className="center pad"><Spinner label="Loading the chat" /></div>;
    }
    last_failed = len(messages) > 0 and messages[-1].failed and not sending;

    return <div className="tutor">
        <div className="tutor-head">
            <div>
                <strong>Tutor</strong>
                <span
                    className="muted small"
                > · answers only from this course's notes, with sources</span>
            </div>
            {<button
                className="btn btn-ghost btn-small"
                disabled={sending}
                onClick={clear}
            >Clear chat</button>
                if len(messages) > 0
                else None}
        </div>
        <ErrorBox message={error} onRetry={load} />
        <div className="chat card">
            {<EmptyState
                icon="💬"
                title="Ask anything about your notes"
                text="The tutor answers using only what your notes say, and tells you which note each answer came from. If your notes don't cover something, it will say so."
            >
                <div className="starters">
                    {[
                        <button key={s} className="chip" onClick={lambda { send_text(s, False) }}>
                            {s}
                        </button>
                        for s in starters
                    ]}
                </div>
            </EmptyState>
                if len(messages) == 0 and asking == ""
                else None}
            {[
                <div
                    key={f"m{i}"}
                    className={"msg msg-" + m.role + (" msg-failed" if m.failed else "")}
                >
                    <div className="bubble">
                        {<Rich text={m.text} /> if m.role == "assistant" else <p>{m.text}</p>}
                        {<Sources cites={m.citations} /> if m.role == "assistant" else None}
                    </div>
                </div>
                for (i, m) in enumerate(messages)
            ]}
            {<div className="msg msg-user"><div className="bubble"><p>{asking}</p></div></div>
                if asking != "" and (len(messages) == 0 or messages[-1].text != asking)
                else None}
            {<div className="msg msg-assistant">
                <div className="bubble">
                    {<Rich text={streamed} />
                        if streamed != ""
                        else <Spinner label="Looking through your notes..." />}
                    {<span className="caret" aria-hidden="true"></span> if streamed != "" else None}
                </div>
            </div>
                if asking != ""
                else None}
            <div ref={bottom}></div>
        </div>
        {<div className="error-box" role="alert">
            <span className="error-icon" aria-hidden="true">!</span>
            <span className="error-text">{sendError or "The last answer did not finish."}</span>
            <button className="btn btn-small" onClick={retry_last}>Retry</button>
        </div>
            if (sendError != "" or last_failed) and not sending
            else None}
        <form className="composer card" onSubmit={submit}>
            <textarea
                rows={2}
                value={draft}
                disabled={sending}
                placeholder="Ask about your notes... (Enter to send, Shift+Enter for a new line)"
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={on_key}
            ></textarea>
            <button
                className="btn btn-primary"
                type="submit"
                disabled={sending or draft.strip() == ""}
            >{<Spinner /> if sending else "Send"}</button>
        </form>
    </div>;
}

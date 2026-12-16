impl pieces_of(text: str) -> list[list[str]] {
    out: list[list[str]] = [];
    rest = text;
    while rest != "" {
        a = rest.find("[");
        b = rest.find("]", a + 1) if a >= 0 else -1;
        if a < 0 or b < 0 {
            out.append(["t", rest]);
            break;
        }
        if a > 0 {
            out.append(["t", rest[:a]]);
        }
        out.append(["c", rest[a + 1:b]]);
        rest = rest[b + 1:];
    }
    return out;
}

impl Rich(text: str) -> JsxElement {
    parts = pieces_of(text);
    return <div className="msg-text">
        {[
            <span key={i} className={"cite-inline" if parts[i][0] == "c" else ""}>
                {parts[i][1]}
            </span>
            for i in range(len(parts))
        ]}
    </div>;
}

impl TutorTab(course_id: str) -> JsxElement {
    has messages: list[ChatView] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has asking: str = "";
    has streamed: str = "";
    has busy: bool = False;
    has sendError: str = "";
    has bottom: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            got: list[ChatView] = await chat_history(course_id);
            messages = got;
        } except Exception as e {
            error = message_of(e);
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        await load();
    }

    can with [messages, streamed, asking] entry {
        if bottom.current {
            bottom.current.scrollIntoView({"block": "end"});
        }
    }

    async def run(question: str, retry: bool) {
        busy = True;
        sendError = "";
        streamed = "";
        asking = "" if retry else question;
        text = "";
        added: list[ChatView] = [];
        try {
            async for piece in ask_tutor(course_id, question, retry) {
                p: ChatPiece = piece;
                if p.kind == "text" {
                    text = text + p.text;
                    streamed = text;
                } elif p.message is not None {
                    added = added + [p.message];
                    if p.kind == "error" {
                        sendError = p.text;
                    }
                }
            }
        } except Exception as e {
            sendError = "The tutor could not answer: " + message_of(e);
        }
        streamed = "";
        asking = "";
        busy = False;
        await load();
    }

    async def send(e: any) {
        e.preventDefault();
        q = draft.strip();
        if q == "" or busy {
            return;
        }
        draft = "";
        await run(q, False);
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(course_id);
            messages = [];
        } except Exception as e {
            sendError = message_of(e);
        }
    }

    def on_key(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            form: any = e.target.form;
            if form {
                form.requestSubmit();
            }
        }
    }

    if loading {
        return <Spinner label="Loading the chat…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={lambda { load() }} />;
    }

    last_failed = len(messages) > 0 and messages[-1].failed;

    return <div className="tutor">
        <div className="tutor-head">
            <div
                className="muted small"
            >Answers use only your notes in this course, and cite the note they came from.</div>
            {<button
                className="btn btn-ghost btn-small"
                onClick={clear}
                disabled={busy}
            >Clear chat</button>
                if len(messages) > 0
                else None}
        </div>
        <div className="chat card" aria-live="polite">
            {<div className="chat-empty">
                <EmptyState
                    icon="💬"
                    title="Ask your tutor anything about this course"
                    text="The tutor answers from your own notes only. If your notes don't cover something, it will tell you instead of guessing."
                />
                <div className="starters">
                    {[
                        <button
                            key={s}
                            className="btn btn-small"
                            onClick={lambda { run(s, False) }}
                            disabled={busy}
                        >{s}</button>
                        for s in STARTERS
                    ]}
                </div>
            </div>
                if len(messages) == 0 and asking == ""
                else None}
            {[
                <div key={m.id} className={"msg " + m.role + (" failed" if m.failed else "")}>
                    <div className="bubble">
                        {<Rich text={m.text} />
                            if m.role == "assistant"
                            else <div className="msg-text">{m.text}</div>}
                        {<div className="cites">
                            {[
                                <span key={n.id} className="cite-chip">📝 {n.title}</span>
                                for n in m.cites
                            ]}
                        </div>
                            if len(m.cites) > 0
                            else None}
                    </div>
                </div>
                for m in messages
            ]}
            {<div className="msg user">
                <div className="bubble"><div className="msg-text">{asking}</div></div>
            </div>
                if asking != ""
                else None}
            {<div className="msg assistant streaming">
                <div className="bubble">
                    {<Rich text={streamed} />
                        if streamed != ""
                        else <div className="typing"><span /><span /><span /></div>}
                </div>
            </div>
                if busy
                else None}
            <div ref={bottom} />
        </div>
        {<ErrorBox
            message={sendError if sendError != "" else "The last answer failed."}
            onRetry={lambda { run("", True) }}
        />
            if (sendError != "" or last_failed) and not busy
            else None}
        <form className="composer" onSubmit={send}>
            <textarea
                rows={2}
                placeholder="Ask about your notes…  (Enter to send, Shift+Enter for a new line)"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={on_key}
                aria-label="Your question"
            />
            <button
                className="btn btn-primary"
                type="submit"
                disabled={busy or draft.strip() == ""}
            >{"Answering…" if busy else "Send"}</button>
        </form>
    </div>;
}

impl label_cites(text: str, labels: list[str]) -> str {
    out = "";
    pos = 0;
    while True {
        start = text.find("[", pos);
        if start < 0 {
            break;
        }
        end = text.find("]", start);
        if end < 0 {
            break;
        }
        tokens = text[start + 1:end].replace(",", " ").replace(";", " ").split(" ");
        names: list[str] = [];
        ok = False;
        for tok in tokens {
            if len(tok) >= 2 and (tok[0] == "S" or tok[0] == "s") and tok[1:].isdigit() {
                k = int(tok[1:]) - 1;
                if 0 <= k and k < len(labels) {
                    ok = True;
                    if labels[k] not in names {
                        names.append(labels[k]);
                    }
                }
            }
        }
        if ok {
            out += text[pos:start] + "[" + "; ".join(names) + "]";
        } else {
            out += text[pos:end + 1];
        }
        pos = end + 1;
    }
    return out + text[pos:];
}

impl Rich(text: str, titles: list[str]) -> JsxElement {
    parts: list[any] = [];
    bold = text.split("**");
    for (i, chunk) in enumerate(bold) {
        pieces: list[any] = [];
        pos = 0;
        while True {
            start = chunk.find("[", pos);
            end = chunk.find("]", start) if start >= 0 else -1;
            if start < 0 or end < 0 {
                break;
            }
            inner = chunk[start + 1:end];
            hit = len([t for t in titles if t in inner]) > 0;
            if hit {
                pieces.append(chunk[pos:start]);
                pieces.append(
                    <span key={"c" + str(start)} className="cite-tag">{"📄 " + inner}</span>
                );
            } else {
                pieces.append(chunk[pos:end + 1]);
            }
            pos = end + 1;
        }
        pieces.append(chunk[pos:]);
        if i % 2 == 1 and i < len(bold) - 1 {
            parts.append(<strong key={"b" + str(i)}>{pieces}</strong>);
        } else {
            parts.append(<span key={"s" + str(i)}>{pieces}</span>);
        }
    }
    return <span>{parts}</span>;
}

impl TutorTab(course_id: str) -> JsxElement {
    has turns: list[ChatTurn] = [];
    has phase: str = "loading";
    has error: str = "";
    has draft: str = "";
    has busy: bool = False;
    has live: str = "";
    has labels: list[str] = [];
    has ideas: list[str] = [];
    has log: Ref[any] = Ref(None);

    async def load {
        phase = "loading";
        error = "";
        try {
            h: list[ChatTurn] = await chat_history(course_id);
            turns = h;
            phase = "ready";
        } except RemoteError as ex {
            error = ex.detail;
            phase = "error";
        }
        try {
            m: ConceptMap = await concept_map(course_id);
            names = [
                k.name
                for k in sorted(m.concepts, key=lambda (k: ConceptNode) -> float { k.mastery })
            ];
            ideas = ["Explain " + n + " simply" for n in names[:2]]
                + (
                    ["How are " + names[2] + " and " + names[3] + " connected?"]
                        if len(names) > 3
                        else []
                );
        } except RemoteError as ex {
            ideas = [];
        }
    }

    async can with [course_id] entry {
        draft = "";
        live = "";
        busy = False;
        await load();
    }

    can with [turns, live, busy] entry {
        el = log.current;
        if el {
            el.scrollTop = el.scrollHeight;
        }
    }

    async def send(question: str) {
        q = question.strip();
        if q == "" or busy {
            return;
        }
        base = list(turns);
        if len(base) >= 2 and base[-1].failed and base[-2].role == "user" and base[-2].text == q {
            base = base[:-2];
        }
        base = base + [ChatTurn(role="user", text=q, sources=[], made="", failed=False)];
        turns = base;
        draft = "";
        busy = True;
        live = "";
        labels = [];
        got = "";
        names: list[str] = [];
        reply: ChatTurn | None = None;
        try {
            async for item in ask_tutor(course_id, q) {
                p: ChatPiece = item;
                if p.kind == "sources" {
                    names = [s.title for s in p.sources];
                    labels = names;
                } elif p.kind == "text" {
                    got = got + p.text;
                    live = got;
                } elif p.kind == "done" {
                    reply = ChatTurn(
                        role="assistant", text=p.text, sources=p.sources, made="", failed=False
                    );
                } elif p.kind == "error" {
                    reply = ChatTurn(
                        role="assistant", text=p.text, sources=[], made="", failed=True
                    );
                }
            }
            if reply is None {
                reply = ChatTurn(
                    role="assistant",
                    text="The answer stopped before it finished.",
                    sources=[],
                    made="",
                    failed=True,
                );
            }
        } except RemoteError as ex {
            reply = ChatTurn(role="assistant", text=ex.detail, sources=[], made="", failed=True);
        }
        turns = base + [reply];
        live = "";
        busy = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await send(draft);
    }

    async def keydown(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            await send(draft);
        }
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(course_id);
            turns = [];
        } except RemoteError as ex {
            error = ex.detail;
        }
    }

    if phase == "loading" {
        return <Spinner label="Loading the chat…" />;
    }
    if phase == "error" {
        return <ErrorBox message={error} onRetry={load} title="Couldn't load the chat" />;
    }
    last_user = [t.text for t in turns if t.role == "user"];
    return <div className="card chat">
        <div
            className="row"
            style={{"padding": "0.6rem 1rem", "borderBottom": "1px solid var(--border)"}}
        >
            <b>Tutor</b>
            <span className="muted small">Answers only from your notes in this course</span>
            <span className="spacer"></span>
            {<button className="btn small ghost" onClick={clear} disabled={busy}>Clear chat</button>
                if len(turns) > 0
                else None}
        </div>
        <div className="chat-log" ref={log}>
            {<div className="empty" style={{"margin": "auto"}}>
                <div className="icon">💬</div>
                <h3>Ask about your notes</h3>
                <p
                    className="muted"
                >The tutor answers from the notes you uploaded to this course and shows which note each part came from. If your notes don't cover something, it will say so.</p>
                <div className="chips" style={{"justifyContent": "center"}}>
                    {[
                        <button key={i} className="chip" onClick={lambda { send(i) }}>{i}</button>
                        for i in ideas
                    ]}
                </div>
            </div>
                if len(turns) == 0 and not busy
                else None}
            {[
                <div key={str(n)} className={"msg " + t.role + (" failed" if t.failed else "")}>
                    {<Rich text={t.text} titles={[s.title for s in t.sources]} />
                        if t.role == "assistant" and not t.failed
                        else t.text}
                    {<div className="sources">
                        <span className="muted small">From your notes:</span>
                        {[
                            <span key={s.id} className="chip">{"📄 " + s.title}</span>
                            for s in t.sources
                        ]}
                    </div>
                        if len(t.sources) > 0
                        else None}
                    {<div className="sources">
                        <button
                            className="btn small"
                            onClick={lambda { send(last_user[-1] if len(last_user) > 0 else "") }}
                            disabled={busy}
                        >↻ Retry</button>
                    </div>
                        if t.failed and n == len(turns) - 1
                        else None}
                </div>
                for (n, t) in enumerate(turns)
            ]}
            {<div className="msg assistant">
                {<span className="typing">
                    <Rich text={label_cites(live, labels)} titles={labels} />
                </span>
                    if live != ""
                    else <span className="muted"><span
                            className="spinner"
                        ></span> Looking through your notes…</span>}
            </div>
                if busy
                else None}
        </div>
        <form className="chat-form" onSubmit={submit}>
            <textarea
                className="textarea"
                placeholder="Ask a question about this course… (Enter to send, Shift+Enter for a new line)"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={keydown}
                maxLength={2000}
                aria-label="Your question"
            ></textarea>
            <button className="btn primary" type="submit" disabled={busy or draft.strip() == ""}>
                {"Sending…" if busy else "Send"}
            </button>
        </form>
    </div>;
}

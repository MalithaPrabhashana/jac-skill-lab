impl inline_parts(text: str) -> list[any] {
    out: list[any] = [];
    buf = "";
    i = 0;
    n = len(text);
    while i < n {
        if text[i:i + 2] == "**" {
            end = text.find("**", i + 2);
            if end > i + 2 {
                if buf != "" {
                    out.append(buf);
                    buf = "";
                }
                out.append(<strong key={f"b{i}"}>{text[i + 2:end]}</strong>);
                i = end + 2;
                continue;
            }
        }
        if text[i] == "[" {
            end = text.find("]", i + 1);
            inner = text[i + 1:end] if end > i else "";
            if end > i and len(inner) > 0 and len(inner) <= 3 and inner.isdigit() {
                if buf != "" {
                    out.append(buf);
                    buf = "";
                }
                out.append(
                    <sup
                        key={f"c{i}"}
                        className="muted"
                        style={{"fontSize": "0.7em", "marginLeft": "1px"}}
                    >[{inner}]</sup>,
                );
                i = end + 1;
                continue;
            }
        }
        buf = buf + text[i];
        i += 1;
    }
    if buf != "" {
        out.append(buf);
    }
    return out;
}

impl is_bullet(line: str) -> bool {
    s = line.strip();
    return s.startswith("- ") or s.startswith("* ") or s.startswith("• ");
}

impl is_numbered(line: str) -> bool {
    s = line.strip();
    dot = s.find(". ");
    return dot > 0 and dot <= 3 and s[0:dot].isdigit();
}

impl render_md(text: str) -> list[any] {
    blocks: list[any] = [];
    lines = text.split("\n");
    i = 0;
    while i < len(lines) {
        line = lines[i];
        if line.strip() == "" {
            i += 1;
            continue;
        }
        if is_bullet(line) or is_numbered(line) {
            numbered = is_numbered(line);
            items: list[any] = [];
            while i < len(lines) and (is_bullet(lines[i]) or is_numbered(lines[i])) {
                s = lines[i].strip();
                body = s[s.find(". ") + 2:] if is_numbered(s) else s[2:];
                items.append(<li key={f"li{i}"}>{inline_parts(body)}</li>);
                i += 1;
            }
            blocks.append(
                <ol key={f"l{i}"}>{items}</ol> if numbered else <ul key={f"l{i}"}>{items}</ul>
            );
            continue;
        }
        s = line.strip();
        if s.startswith("#") {
            blocks.append(<p key={f"h{i}"}><strong>{s.lstrip("# ")}</strong></p>);
        } else {
            blocks.append(<p key={f"p{i}"}>{inline_parts(s)}</p>);
        }
        i += 1;
    }
    return blocks;
}

impl Bubble(turn: ChatTurnView, courseId: str) -> JsxElement {
    if turn.role == "user" {
        return <div className="msg user">{turn.text}</div>;
    }
    return <div className={"msg assistant" if turn.covered else "msg assistant nocover"}>
        {render_md(turn.text)}
        {<div className="cites">
            {[
                <Link
                    key={c.id}
                    className="chip"
                    to={f"/course/{courseId}/notes"}
                >📄 {c.title}</Link>
                for c in turn.cites
            ]}
        </div>
            if len(turn.cites) > 0
            else None}
        {<div
            className="small muted"
            style={{"marginTop": "0.4rem"}}
        >Not covered by your notes: nothing was guessed.</div>
            if not turn.covered
            else None}
    </div>;
}

impl TutorTab(courseId: str) -> JsxElement {
    has turns: list[ChatTurnView] = [];
    has loading: bool = True;
    has problem: str = "";
    has tries: int = 0;
    has draft: str = "";
    has streaming: bool = False;
    has partial: str = "";
    has pending: str = "";
    has askProblem: str = "";
    has lastQuestion: str = "";
    has logRef: Ref[any] = Ref(None);

    async can with [courseId, tries] entry {
        loading = True;
        try {
            got = await chat_history(courseId);
            turns = got;
            problem = "";
        } except RemoteError as err {
            problem = error_text(err);
        }
        loading = False;
    }

    can with [turns, partial, pending] entry {
        el = logRef.current;
        if el is not None {
            el.scrollTop = el.scrollHeight;
        }
    }

    async def send_text(text: str) {
        question = text.strip();
        if question == "" or streaming {
            return;
        }
        streaming = True;
        askProblem = "";
        lastQuestion = question;
        pending = question;
        partial = "";
        draft = "";
        acc = "";
        try {
            async for got in ask_tutor(courseId, question) {
                piece: ChatPiece = got;
                if piece.kind == "text" {
                    acc = acc + piece.text;
                    partial = acc;
                } elif piece.kind == "error" {
                    askProblem = piece.text;
                } elif piece.kind == "done" {
                    turns = turns + [
                        ChatTurnView(role="user", text=question, cites=[], covered=True, at=""),
                        ChatTurnView(
                            role="assistant",
                            text=piece.text,
                            cites=piece.cites,
                            covered=piece.covered,
                            at="",
                        ),
                    ];
                }
            }
        } except RemoteError as err {
            askProblem = error_text(err);
        }
        pending = "";
        partial = "";
        streaming = False;
    }

    async def send(e: any) {
        e.preventDefault();
        await send_text(draft);
    }

    async def retry {
        await send_text(lastQuestion);
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(courseId);
            turns = [];
        } except RemoteError as err {
            askProblem = error_text(err);
        }
    }

    def key_down(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            e.target.form.requestSubmit();
        }
    }

    starters = [
        "Summarize the main ideas of my notes",
        "What are the most important concepts to know?",
        "Quiz me with one question and explain the answer",
    ];

    if loading and len(turns) == 0 {
        return <Spinner label="Loading your chat..." />;
    }
    if problem != "" and len(turns) == 0 {
        return <ErrorBox message={problem} onRetry={lambda { tries = tries + 1; }} />;
    }
    return <div className="stack">
        <div className="card chat">
            <div className="chat-log" ref={logRef}>
                {<div className="empty" style={{"border": "none"}}>
                    <div className="icon">💬</div>
                    <h2>Ask your notes anything</h2>
                    <p
                    >The tutor answers only from the notes in this course and shows which note each answer came from. If your notes don't cover something, it will say so.</p>
                    <div className="row wrap" style={{"justifyContent": "center"}}>
                        {[
                            <button key={s} className="chip" onClick={lambda { send_text(s) }}>
                                {s}
                            </button>
                            for s in starters
                        ]}
                    </div>
                </div>
                    if len(turns) == 0 and pending == ""
                    else None}
                {[
                    <Bubble key={f"t{i}"} turn={t} courseId={courseId} />
                    for (i, t) in enumerate(turns)
                ]}
                {<div className="msg user">{pending}</div> if pending != "" else None}
                {<div className="msg assistant">
                    {render_md(partial)
                        if partial != ""
                        else <span className="muted">Searching your notes...</span>}
                    <span className="cursor"></span>
                </div>
                    if streaming
                    else None}
                {<div className="error-box">
                    <span className="msg">{askProblem}</span>
                    <button className="btn small" onClick={retry}>Retry</button>
                </div>
                    if askProblem != ""
                    else None}
            </div>
            <form className="chat-input" onSubmit={send}>
                <textarea
                    className="textarea"
                    rows={1}
                    placeholder="Ask a question about your notes... (Enter to send, Shift+Enter for a new line)"
                    value={draft}
                    onKeyDown={key_down}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                ></textarea>
                <button
                    className="btn primary"
                    type="submit"
                    disabled={streaming or draft.strip() == ""}
                >{<span className="spinner"></span> if streaming else None}Send</button>
            </form>
        </div>
        {<div className="row">
            <span className="spacer"></span>
            <button className="btn ghost small" onClick={clear}>Clear chat</button>
        </div>
            if len(turns) > 0
            else None}
    </div>;
}

impl split_cites(text: str) -> list[list[str]] {
    parts: list[list[str]] = [];
    buf = "";
    i = 0;
    n = len(text);
    while i < n {
        ch = text[i];
        if ch == "[" {
            j = i + 1;
            digits = "";
            while j < n and text[j] >= "0" and text[j] <= "9" and len(digits) < 3 {
                digits = digits + text[j];
                j += 1;
            }
            if digits != "" and j < n and text[j] == "]" {
                if buf != "" {
                    parts.append(["t", buf]);
                    buf = "";
                }
                parts.append(["c", digits]);
                i = j + 1;
                continue;
            }
        }
        buf = buf + ch;
        i += 1;
    }
    if buf != "" {
        parts.append(["t", buf]);
    }
    return parts;
}

impl MessageText(text: str, cites: list[Citation], onOpen: any) -> JsxElement {
    names: dict[str, str] = {};
    for c in cites {
        names[str(c.number)] = c.title;
    }
    return <span>
        {[
            <span key={str(i)}>{p[1]}</span>
                if p[0] == "t"
                else <sup
                    key={str(i)}
                    className="cite-num"
                    title={names.get(p[1], "Note " + p[1])}
                >[{p[1]}]</sup>
            for (i, p) in enumerate(split_cites(text))
        ]}
    </span>;
}

impl TutorTab(course_id: str) -> JsxElement {
    has turns: list[ChatTurn] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has asking: str = "";
    has streaming: str = "";
    has busy: bool = False;
    has failed: str = "";
    has failed_question: str = "";
    has starters: list[str] = [];
    has viewing: NoteText | None = None;
    has log_ref: Ref[any] = Ref(None);

    async def load {
        try {
            turns = await chat_history(course_id);
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
        try {
            m = await concept_map(course_id);
            names = [
                c.name
                for c in sorted(
                    m.concepts,
                    key=lambda (c: ConceptInfo) -> float {
                        (c.mastery - 0.6) if c.reviews > 0 else -0.5
                    },
                )
            ];
            picks: list[str] = [];
            if len(names) > 0 {
                picks.append("Explain " + names[0] + " in simple terms.");
            }
            if len(names) > 1 {
                picks.append("How does " + names[0] + " relate to " + names[1] + "?");
            }
            if len(names) > 2 {
                picks.append("What should I know about " + names[2] + " for an exam?");
            }
            starters = picks;
        } except RemoteError as e {
            starters = [];
        }
    }

    async can with [course_id] entry {
        loading = True;
        await load();
    }

    can with [turns, streaming, asking, failed] entry {
        el = log_ref.current;
        if el is not None {
            el.scrollTop = el.scrollHeight;
        }
    }

    async def send(text: str) {
        q = text.strip();
        if q == "" or busy {
            return;
        }
        busy = True;
        asking = q;
        streaming = "";
        failed = "";
        failed_question = "";
        draft = "";
        acc = "";
        ok = False;
        try {
            async for item in ask_tutor(course_id, q) {
                piece: ChatPiece = item;
                if piece.kind == "text" {
                    acc = acc + piece.text;
                    streaming = acc;
                } elif piece.kind == "error" {
                    failed = piece.text;
                } elif piece.kind == "done" {
                    ok = True;
                }
            }
        } except RemoteError as e {
            failed = e.detail;
        }
        if ok {
            try {
                turns = await chat_history(course_id);
            } except RemoteError as e {
                failed = e.detail;
            }
            asking = "";
            streaming = "";
        } else {
            if failed == "" {
                failed = "The answer was cut off. Please try again.";
            }
            failed_question = q;
        }
        busy = False;
    }

    async def on_submit(e: any) {
        e.preventDefault();
        await send(draft);
    }

    async def on_key(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            await send(draft);
        }
    }

    async def retry {
        q = failed_question;
        failed = "";
        asking = "";
        streaming = "";
        await send(q);
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(course_id);
            turns = [];
            failed = "";
            asking = "";
        } except RemoteError as e {
            window.alert(e.detail);
        }
    }

    async def open_note(note_id: str) {
        try {
            viewing = await get_note(note_id);
        } except RemoteError as e {
            window.alert(e.detail);
        }
    }

    if loading {
        return <Spinner label="Loading the chat…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} title="Couldn't load the chat" />;
    }
    empty = len(turns) == 0 and asking == "";
    return <div>
        <div className="chat">
            <div className="chat-log" ref={log_ref}>
                {<div className="empty" style={{"border": "none", "margin": "auto"}}>
                    <div className="empty-icon">💬</div>
                    <h3>Ask your notes anything</h3>
                    <p
                    >The tutor answers only from the notes in this course and tells you which note each answer came from. If your notes don't cover something, it will say so.</p>
                    <div className="chat-suggest">
                        {[
                            <button key={s} className="chip" onClick={lambda { send(s) }}>
                                {s}
                            </button>
                            for s in starters
                        ]}
                    </div>
                </div>
                    if empty
                    else None}
                {[
                    <div key={str(i)} className={"msg " + t.role}>
                        {<MessageText text={t.text} cites={t.citations} onOpen={open_note} />
                            if t.role == "assistant"
                            else t.text}
                        {<div className="cites">
                            {[
                                <button
                                    key={c.id + str(c.number)}
                                    className="cite"
                                    onClick={lambda { open_note(c.id) }}
                                >[{c.number}] 📄 {c.title}</button>
                                for c in t.citations
                            ]}
                        </div>
                            if t.role == "assistant" and len(t.citations) > 0
                            else None}
                    </div>
                    for (i, t) in enumerate(turns)
                ]}
                {<div className="msg user">{asking}</div> if asking != "" else None}
                {<div className="msg assistant">
                    {<MessageText text={streaming} cites={[]} onOpen={open_note} />
                        if streaming != ""
                        else <span className="muted">Searching your notes…</span>}
                    <span className="typing" />
                </div>
                    if busy
                    else None}
                {<div className="msg assistant failed">
                    {<div style={{"marginBottom": "8px"}}>
                        <MessageText text={streaming} cites={[]} onOpen={open_note} />
                    </div>
                        if streaming != ""
                        else None}
                    <ErrorBox
                        message={failed}
                        onRetry={retry if failed_question != "" else None}
                        title="No answer"
                    />
                </div>
                    if failed != "" and not busy
                    else None}
            </div>
            <form className="chat-input" onSubmit={on_submit}>
                <textarea
                    className="textarea"
                    rows={1}
                    placeholder="Ask a question about your notes…  (Enter to send, Shift+Enter for a new line)"
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={on_key}
                    disabled={busy}
                />
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy or draft.strip() == ""}
                >{"…" if busy else "Send"}</button>
            </form>
        </div>
        <div className="row" style={{"marginTop": "10px", "justifyContent": "space-between"}}>
            <span className="small muted">Answers use only your notes in this course.</span>
            {<button className="btn small ghost" onClick={clear}>Clear chat</button>
                if len(turns) > 0
                else None}
        </div>
        {<NoteViewer note={viewing} onClose={lambda { viewing = None; }} />
            if viewing is not None
            else None}
    </div>;
}

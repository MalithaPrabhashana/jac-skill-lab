impl segments(text: str) -> list[Segment] {
    out: list[Segment] = [];
    for (n, chunk) in enumerate(text.split("**")) {
        bold = n % 2 == 1;
        rest = chunk;
        while True {
            at = rest.find("[N");
            if at < 0 {
                break;
            }
            close = rest.find("]", at);
            inner = rest[at + 1:close] if close > at else "";
            if close < 0 or len(inner) < 2 or not inner[1:].isdigit() {
                out.append(Segment(text=rest[:at + 2], bold=bold));
                rest = rest[at + 2:];
                continue;
            }
            if at > 0 {
                out.append(Segment(text=rest[:at], bold=bold));
            }
            out.append(Segment(text="", label=inner));
            rest = rest[close + 1:];
        }
        if rest != "" {
            out.append(Segment(text=rest, bold=bold));
        }
    }
    return out;
}

impl title_for(label: str, refs: list[NoteRef]) -> str {
    for r in refs {
        if r.label == label {
            return r.title;
        }
    }
    return label;
}

impl Rich(text: str, refs: list[NoteRef]) -> JsxElement {
    return <span>
        {[
            (<span key={str(i)} className="cite" title={title_for(s.label, refs)}>📄 {title_for(
                    s.label, refs
                )}</span>)
                if s.label != ""
                else (
                    <strong key={str(i)}>{s.text}</strong>
                        if s.bold
                        else <span key={str(i)}>{s.text}</span>
                )
            for (i, s) in enumerate(segments(text))
        ]}
    </span>;
}

impl TutorTab(course: CourseInfo) -> JsxElement {
    has entries: list[ChatEntry] = [];
    has loading: bool = True;
    has load_error: str = "";
    has draft: str = "";
    has streaming: bool = False;
    has live: str = "";
    has live_sources: list[NoteRef] = [];
    has failed: str = "";
    has failed_question: str = "";
    has log_box: Ref[any] = Ref(None);

    async def load {
        load_error = "";
        try {
            got: list[ChatEntry] = await chat_history(course.id);
            entries = got;
        } except RemoteError as e {
            load_error = error_text(e);
        }
        loading = False;
    }

    async can with [course.id] entry {
        loading = True;
        entries = [];
        await load();
    }

    can with [entries, live, failed] entry {
        if log_box.current is not None {
            log_box.current.scrollTop = log_box.current.scrollHeight;
        }
    }

    async def send(text: str, again: bool) {
        question = text.strip();
        if question == "" or streaming {
            return;
        }
        streaming = True;
        failed = "";
        failed_question = "";
        live = "";
        live_sources = [];
        shown = entries
            if again
            else entries + [ChatEntry(role="user", text=question, at=Date.now() / 1000.0)];
        entries = shown;
        draft = "";
        acc = "";
        refs: list[NoteRef] = [];
        cites: list[NoteRef] = [];
        problem = "";
        try {
            async for item in ask_tutor(course.id, question, again) {
                piece: ChatPiece = item;
                if piece.kind == "text" {
                    acc = acc + piece.text;
                    live = acc;
                } elif piece.kind == "source" and piece.ref is not None {
                    refs = refs + [piece.ref];
                    live_sources = refs;
                } elif piece.kind == "cite" and piece.ref is not None {
                    cites = cites + [piece.ref];
                } elif piece.kind == "error" {
                    problem = piece.text;
                }
            }
        } except RemoteError as e {
            problem = error_text(e);
        }
        if problem != "" {
            failed = problem;
            failed_question = question;
        } else {
            entries = shown + [
                ChatEntry(
                    role="assistant",
                    text=acc,
                    at=Date.now() / 1000.0,
                    citations=cites,
                    sources=refs,
                ),
            ];
        }
        live = "";
        streaming = False;
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(course.id);
            entries = [];
            failed = "";
        } except RemoteError as e {
            load_error = error_text(e);
        }
    }

    def submit(e: any) {
        e.preventDefault();
        asyncio.create_task(send(draft, False));
    }

    def key(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            asyncio.create_task(send(draft, False));
        }
    }

    examples = [
        "Summarise the main ideas of my notes",
        "Explain the hardest concept simply",
        "How are these topics connected?",
    ];

    return <div className="chat">
        <div className="chat-log" ref={log_box}>
            {<Spinner label="Loading chat..." /> if loading else None}
            {<ErrorBox message={load_error} on_retry={lambda { asyncio.create_task(load()); }} />
                if load_error != ""
                else None}
            {(<Empty
                icon="💬"
                title="Ask your notes anything"
                text={"Upload your first notes to get started. The tutor answers only from them." if course.notes == 0 else "The tutor answers only from your notes for this course, and shows which note each answer came from. If your notes don't cover something, it will say so."}
            >
                {<div className="chips" style={{"justifyContent": "center"}}>
                    {[
                        <button
                            key={x}
                            className="chip"
                            onClick={lambda { asyncio.create_task(send(x, False)); }}
                        >{x}</button>
                        for x in examples
                    ]}
                </div>
                    if course.notes > 0
                    else None}
            </Empty>)
                if not loading and load_error == "" and len(entries) == 0 and not streaming
                else None}
            {[
                <div key={str(i)} className={"msg " + m.role}>
                    {<Rich text={m.text} refs={m.sources + m.citations} />
                        if m.role == "assistant"
                        else m.text}
                    {(<div className="chips" style={{"marginTop": "8px"}}>
                        <span className="small muted">Sources:</span>
                        {[
                            <span key={r.id} className="chip">📄 {r.title}</span>
                            for r in m.citations
                        ]}
                    </div>)
                        if m.role == "assistant" and len(m.citations) > 0
                        else None}
                </div>
                for (i, m) in enumerate(entries)
            ]}
            {(<div className="msg assistant">
                {<span className="typing"><Rich text={live} refs={live_sources} /></span>
                    if live != ""
                    else <span className="row muted small"><span
                            className="spinner"
                        />Searching your notes...</span>}
            </div>)
                if streaming
                else None}
            {(<div className="msg assistant failed">
                <ErrorBox
                    message={failed}
                    on_retry={lambda { asyncio.create_task(send(failed_question, True)); }}
                />
            </div>)
                if failed != ""
                else None}
        </div>
        <div className="chat-input">
            <form onSubmit={submit}>
                <textarea
                    className="input"
                    rows={1}
                    placeholder="Ask about your notes... (Enter to send, Shift+Enter for a new line)"
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={key}
                    disabled={streaming}
                />
                <button
                    className="btn primary"
                    type="submit"
                    disabled={streaming or draft.strip() == ""}
                >{"..." if streaming else "Send"}</button>
            </form>
            <div className="row" style={{"marginTop": "6px"}}>
                <span className="small muted">Answers use only this course's notes.</span>
                <span className="spacer" />
                {<button className="btn ghost sm" onClick={clear}>Clear chat</button>
                    if len(entries) > 0 and not streaming
                    else None}
            </div>
        </div>
    </div>;
}

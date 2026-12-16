impl inline(text: str, key: str) -> list[any] {
    out: list[any] = [];
    chunks = text.split("[[");
    for (i, chunk) in enumerate(chunks) {
        plain = chunk;
        if i > 0 and "]]" in chunk {
            cut = chunk.index("]]");
            out.append(<span key={key + "c" + str(i)} className="cite">📝 {chunk[:cut]}</span>);
            plain = chunk[cut + 2:];
        } elif i > 0 {
            plain = "[[" + chunk;
        }
        bits = plain.split("**");
        for (j, bit) in enumerate(bits) {
            if bit == "" {
                continue;
            }
            if j % 2 == 1 and j < len(bits) - 1 {
                out.append(<b key={key + "b" + str(i) + "_" + str(j)}>{bit}</b>);
            } else {
                out.append(<span key={key + "t" + str(i) + "_" + str(j)}>{bit}</span>);
            }
        }
    }
    return out;
}

impl rich(text: str) -> list[any] {
    blocks: list[any] = [];
    items: list[any] = [];
    ordered = False;
    lines = text.split("\n");
    def flush(at: int) {
        if len(items) > 0 {
            blocks.append(
                <ol key={"l" + str(at)}>{items}</ol>
                    if ordered
                    else <ul key={"l" + str(at)}>{items}</ul>,
            );
            items = [];
        }
    }
    for (n, raw) in enumerate(lines) {
        line = raw.strip();
        if line.startswith("- ") or line.startswith("* ") or line.startswith("• ") {
            if ordered {
                flush(n);
            }
            ordered = False;
            items.append(<li key={str(n)}>{inline(line[2:], str(n))}</li>);
            continue;
        }
        dot = line.find(". ");
        if dot > 0 and dot <= 3 and line[:dot].isdigit() {
            if not ordered {
                flush(n);
            }
            ordered = True;
            items.append(<li key={str(n)}>{inline(line[dot + 2:], str(n))}</li>);
            continue;
        }
        flush(n);
        if line == "" {
            continue;
        }
        if line.startswith("#") {
            blocks.append(<h4 key={str(n)}>{inline(line.lstrip("#").strip(), str(n))}</h4>);
        } else {
            blocks.append(<p key={str(n)}>{inline(line, str(n))}</p>);
        }
    }
    flush(len(lines));
    return blocks;
}

impl TutorTab(courseId: str, goTab: Callable[[str], None]) -> JsxElement {
    has turns: list[ChatTurnView] = [];
    has starters: list[str] = [];
    has notes: int = 0;
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has asking: bool = False;
    has pending: str = "";
    has streamed: str = "";
    has looking: list[str] = [];
    has failed: str = "";
    has ask_error: str = "";
    has bottom: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            got: TutorHome = await tutor_home(courseId);
            turns = got.turns;
            starters = got.starters;
            notes = got.notes;
        } except Exception as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        turns = [];
        await load();
    }

    can with [turns, streamed, asking] entry {
        if bottom.current is not None {
            bottom.current.scrollIntoView({"block": "end", "behavior": "smooth"});
        }
    }

    async def ask(text: str) {
        question = text.strip();
        if question == "" or asking {
            return;
        }
        asking = True;
        pending = question;
        streamed = "";
        looking = [];
        failed = "";
        ask_error = "";
        draft = "";
        answer = "";
        cites: list[str] = [];
        ok = False;
        try {
            async for got in ask_tutor(courseId, question) {
                piece: ChatPiece = got;
                if piece.kind == "text" {
                    answer = answer + piece.text;
                    streamed = answer;
                } elif piece.kind == "sources" {
                    looking = piece.citations;
                } elif piece.kind == "done" {
                    cites = piece.citations;
                    ok = True;
                } elif piece.kind == "error" {
                    ask_error = piece.text;
                }
            }
        } except RemoteError as err {
            ask_error = error_text(err);
        }
        if ok {
            turns = turns + [
                ChatTurnView(role="user", text=question),
                ChatTurnView(role="assistant", text=answer, citations=cites),
            ];
        } else {
            if answer.strip() != "" {
                turns = turns + [
                    ChatTurnView(role="user", text=question),
                    ChatTurnView(role="assistant", text=answer + " …", citations=[]),
                ];
            } else {
                failed = question;
            }
            if ask_error == "" {
                ask_error = "The answer was cut off. Please try again.";
            }
        }
        pending = "";
        streamed = "";
        asking = False;
    }

    async def send(e: any) {
        e.preventDefault();
        await ask(draft);
    }

    async def keydown(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            await ask(draft);
        }
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(courseId);
            turns = [];
        } except Exception as err {
            ask_error = error_text(err);
        }
    }

    if loading {
        return <Spinner label="Loading chat…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }
    if notes == 0 {
        return <EmptyState
            icon="💬"
            title="Your tutor needs notes"
            text="Upload your first notes to get started. The tutor answers only from your own notes and shows which note it used."
        >
            <button
                className="btn primary"
                onClick={lambda { goTab("notes"); }}
            >Go to Notes</button>
        </EmptyState>;
    }

    bubbles = [
        <div key={str(i)} className={"bubble " + t.role}>
            {<div className="rich">{rich(t.text)}</div>
                if t.role == "assistant"
                else <p>{t.text}</p>}
            {<div className="chips" style={{"marginTop": "0.4rem"}}>
                <span className="muted small">Sources:</span>
                {[<span key={c} className="chip">📝 {c}</span> for c in t.citations]}
            </div>
                if t.role == "assistant" and len(t.citations) > 0
                else None}
        </div>
        for (i, t) in enumerate(turns)
    ];

    live: any = None;
    if asking {
        live = <>
            <div className="bubble user"><p>{pending}</p></div>
            <div className="bubble assistant">
                {<div className="rich">{rich(streamed + " ▍")}</div>
                    if streamed != ""
                    else <div className="row muted small">
                        <span className="spinner" />
                        {("Reading " + ", ".join(looking) + "…")
                            if len(looking) > 0
                            else "Searching your notes…"}
                    </div>}
            </div>
        </>;
    }

    return <div className="chat card">
        <div className="chat-head row">
            <b>💬 Tutor</b>
            <span className="muted small spacer">Answers only from your notes, with sources.</span>
            {<button className="btn ghost sm" onClick={clear} disabled={asking}>Clear chat</button>
                if len(turns) > 0
                else None}
        </div>
        <div className="chat-log">
            {<div className="chat-empty">
                <div style={{"fontSize": "2rem"}}>🎓</div>
                <h3>Ask anything about your notes</h3>
                <p
                    className="muted small"
                >The tutor searches your uploaded notes, answers from them only, and tells you when your notes don't cover something.</p>
                <div className="stack" style={{"gap": "0.4rem", "alignItems": "stretch"}}>
                    {[
                        <button key={s} className="btn sm starter" onClick={lambda { ask(s) }}>
                            {s}
                        </button>
                        for s in starters
                    ]}
                </div>
            </div>
                if len(turns) == 0 and not asking
                else None}
            {bubbles}
            {live}
            {<div className="bubble assistant">
                <ErrorBox
                    message={ask_error}
                    onRetry={(lambda { ask(failed) }) if failed != "" else None}
                />
            </div>
                if ask_error != "" and not asking
                else None}
            <div ref={bottom} />
        </div>
        <form className="chat-input" onSubmit={send}>
            <textarea
                className="input"
                rows={2}
                placeholder="Ask a question about your notes…  (Enter to send, Shift+Enter for a new line)"
                value={draft}
                maxLength={2000}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={keydown}
            />
            <button className="btn primary" type="submit" disabled={asking or draft.strip() == ""}>
                {"…" if asking else "Send"}
            </button>
        </form>
    </div>;
}

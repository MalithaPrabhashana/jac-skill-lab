impl inline(text: str, key: str) -> list[JsxElement] {
    out: list[JsxElement] = [];
    rest = text;
    n = 0;
    while len(rest) > 0 {
        b = rest.find("**");
        c = rest.find("[");
        if b < 0 and c < 0 {
            out.append(<span key={key + "-" + str(n)}>{rest}</span>);
            break;
        }
        if c < 0 or (b >= 0 and b < c) {
            end = rest.find("**", b + 2);
            if end < 0 {
                out.append(<span key={key + "-" + str(n)}>{rest}</span>);
                break;
            }
            out.append(<span key={key + "-" + str(n)}>{rest[:b]}</span>);
            out.append(<strong key={key + "-b" + str(n)}>{rest[b + 2:end]}</strong>);
            rest = rest[end + 2:];
        } else {
            end = rest.find("]", c + 1);
            if end < 0 or end - c > 120 {
                out.append(<span key={key + "-" + str(n)}>{rest[:c + 1]}</span>);
                rest = rest[c + 1:];
            } else {
                out.append(<span key={key + "-" + str(n)}>{rest[:c]}</span>);
                out.append(
                    <span key={key + "-c" + str(n)} className="cite-mark">
                        {"📄 " + rest[c + 1:end]}
                    </span>,
                );
                rest = rest[end + 1:];
            }
        }
        n += 1;
    }
    return out;
}

impl TutorTab(courseId: str) -> JsxElement {
    has turns: list[ChatTurnView] = [];
    has loading: bool = True;
    has loadError: str = "";
    has draft: str = "";
    has live: str = "";
    has streaming: bool = False;
    has failed: str = "";
    has failedQuestion: str = "";

    has logRef: Ref[any] = Ref(None);

    async def load {
        loading = True;
        loadError = "";
        try {
            got: list[ChatTurnView] = await chat_history(courseId);
            turns = got;
        } except RemoteError as err {
            loadError = err.detail;
        }
        loading = False;
    }

    can with [courseId] entry {
        turns = [];
        live = "";
        failed = "";
        asyncio.create_task(load());
    }

    can with [turns, live, streaming, failed] entry {
        box = logRef.current;
        if box {
            box.scrollTop = box.scrollHeight;
        }
    }

    async def send(text: str) {
        question = text.strip();
        if question == "" or streaming {
            return;
        }
        draft = "";
        failed = "";
        failedQuestion = "";
        streaming = True;
        live = "";
        log: list[ChatTurnView] = list(turns);
        pending = ChatTurnView(id="pending", role="user", text=question);
        log = log + [pending];
        turns = log;
        answer = "";
        ok = False;
        try {
            async for piece in ask_tutor(courseId, question) {
                if piece.kind == "asked" and piece.turn is not None {
                    log = [t for t in log if t.id != "pending"] + [piece.turn];
                    turns = log;
                } elif piece.kind == "text" {
                    answer = answer + piece.text;
                    live = answer;
                } elif piece.kind == "done" and piece.turn is not None {
                    log = log + [piece.turn];
                    turns = log;
                    ok = True;
                } elif piece.kind == "error" {
                    failed = piece.text;
                }
            }
        } except RemoteError as err {
            failed = err.detail;
        }
        if not ok {
            if failed == "" {
                failed = "The answer was cut off. Try again.";
            }
            failedQuestion = question;
            if answer.strip() == "" and len(log) > 0 and log[len(log) - 1].role == "user" {
                log = log[:len(log) - 1];
                turns = log;
            } elif answer.strip() != "" {
                live = "";
                streaming = False;
                await load();
                return;
            }
        }
        live = "";
        streaming = False;
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(courseId);
            turns = [];
            failed = "";
        } except RemoteError as err {
            failed = err.detail;
        }
    }

    def keydown(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            asyncio.create_task(send(draft));
        }
    }

    def bubble(t: ChatTurnView) -> JsxElement {
        if t.role == "user" {
            return <div key={t.id} className="bubble user">{t.text}</div>;
        }
        return <div key={t.id} className="bubble assistant">
            <div>{inline(t.text, t.id)}</div>
            {len(t.citations) > 0
                and <div className="cites">
                    <span className="muted small">From your notes:</span>
                    {[
                        <Link key={c} className="pill" to={"/course/" + courseId + "/notes"}>
                            {"📄 " + c}
                        </Link>
                        for c in t.citations
                    ]}
                </div>}
            {len(t.citations) == 0
                and <div className="cites"><span className="muted small">No note cited</span></div>}
        </div>;
    }

    if loading and len(turns) == 0 {
        return <div className="card"><Spinner label="Loading your chat…" /></div>;
    }
    if loadError != "" {
        return <ErrorBox
            title="Could not load the chat"
            message={loadError}
            onRetry={lambda { asyncio.create_task(load()); }}
        />;
    }

    return <div className="card chat">
        <div className="chat-head">
            <div>
                <strong>Tutor</strong>
                <span className="muted small">{" · answers only from this course's notes"}</span>
            </div>
            {len(turns) > 0
                and <button
                    className="btn ghost small"
                    disabled={streaming}
                    onClick={lambda { asyncio.create_task(clear()); }}
                >Clear chat</button>}
        </div>
        <div className="chat-log" ref={logRef}>
            {len(turns) == 0
                and not streaming
                and <EmptyState
                    icon="💬"
                    title="Ask about your notes"
                    text="Every answer comes only from the notes in this course, and says which note it used. If your notes don't cover something, the tutor will tell you."
                >
                    <div className="starters">
                        {[
                            <button
                                key={s}
                                className="btn ghost small"
                                onClick={lambda { asyncio.create_task(send(s)); }}
                            >{s}</button>
                            for s in STARTERS
                        ]}
                    </div>
                </EmptyState>}
            {[bubble(t) for t in turns]}
            {streaming
                and <div className="bubble assistant">
                    {live == "" and <span className="muted">Reading your notes…</span>}
                    {inline(live, "live")}
                    <span className="cursor" />
                </div>}
            {failed != ""
                and <div className="bubble assistant error">
                    <div>{"⚠️ " + failed}</div>
                    {failedQuestion != ""
                        and <div className="muted small">{"Your question: " + failedQuestion}</div>}
                    {failedQuestion != ""
                        and <button
                            className="btn small"
                            onClick={lambda { asyncio.create_task(send(failedQuestion)); }}
                        >Retry</button>}
                </div>}
        </div>
        <div className="chat-input">
            <textarea
                className="textarea"
                placeholder="Ask a question about your notes…  (Enter to send, Shift+Enter for a new line)"
                value={draft}
                disabled={streaming}
                onChange={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={keydown}
            />
            <button
                className="btn primary"
                disabled={streaming or draft.strip() == ""}
                onClick={lambda { asyncio.create_task(send(draft)); }}
            >{"Send" if not streaming else "…"}</button>
        </div>
    </div>;
}

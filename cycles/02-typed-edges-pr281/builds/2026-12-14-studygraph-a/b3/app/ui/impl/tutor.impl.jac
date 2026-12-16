impl TutorTab(courseId: str) -> JsxElement {
    has turns: list[ChatTurn] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has asking: bool = False;
    has live: str = "";
    has live_covered: bool = True;
    has ask_error: str = "";
    has failed_question: str = "";
    has log: Ref[any] = Ref();

    async def load {
        try {
            turns = await chat_history(courseId);
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def ask(question: str) {
        text = question.strip();
        if text == "" or asking {
            return;
        }
        asking = True;
        ask_error = "";
        failed_question = "";
        draft = "";
        start = [t for t in turns];
        mine = ChatTurn(role="user", text=text, at=new(Date).toISOString());
        turns = start + [mine];
        written = "";
        covered = True;
        cites: list[Citation] = [];
        failure = "";
        try {
            async for item in ask_tutor(courseId, text) {
                p: ChatPiece = item;
                if p.kind == "text" {
                    written = written + p.text;
                    covered = p.covered;
                    live = written;
                    live_covered = covered;
                } elif p.kind == "done" {
                    cites = p.citations;
                    covered = p.covered;
                } elif p.kind == "error" {
                    failure = p.text;
                }
            }
        } except RemoteError as e {
            failure = e.detail;
        }
        if failure != "" {
            turns = start;
            ask_error = failure;
            failed_question = text;
            draft = text;
        } else {
            turns = start + [
                mine,
                ChatTurn(
                    role="assistant",
                    text=written.strip(),
                    at=new(Date).toISOString(),
                    citations=cites,
                    covered=covered,
                ),
            ];
        }
        live = "";
        asking = False;
    }

    async def send(e: any) {
        e.preventDefault();
        await ask(draft);
    }

    async def retry {
        await ask(failed_question);
    }

    async def wipe {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(courseId);
            turns = [];
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with [courseId] entry {
        loading = True;
        turns = [];
        await load();
    }

    can with [turns, live, asking] entry {
        el: any = log.current;
        if el is not None and el is not JsNull {
            el.scrollTop = el.scrollHeight;
        }
    }

    def bubble(t: ChatTurn, i: int) -> JsxElement {
        return <div
            key={f"t{i}"}
            className={"msg " + ("msg-user" if t.role == "user" else "msg-ai") + ("" if t.covered else " uncovered")}
        >
            <div className="bubble">{t.text}</div>
            {<div className="cites">
                {[
                    <span
                        key={f"c{c.n}"}
                        className="cite"
                        title={f"Source {c.n}"}
                    >[{c.n}] {c.note_title}</span>
                    for c in t.citations
                ]}
            </div>
                if len(t.citations) > 0
                else None}
            {<div className="cites">
                <span className="cite cite-warn">Not covered by your notes</span>
            </div>
                if t.role == "assistant" and not t.covered
                else None}
        </div>;
    }

    starters = [
        "Summarise the main ideas of my notes.",
        "What are the most important concepts to know?",
        "Explain the hardest concept in simple words.",
    ];

    if loading {
        return <Spinner label="Loading the chat…" />;
    }
    return <div className="tutor">
        <div className="tutor-head">
            <div><b>Tutor</b> <small
                >answers only from this course's notes, and cites them</small></div>
            {<button
                className="btn btn-ghost btn-small"
                onClick={wipe}
                disabled={asking}
            >Clear chat</button>
                if len(turns) > 0
                else None}
        </div>
        <div className="chat-log" ref={log}>
            {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
            {<div className="chat-empty">
                <EmptyState
                    icon="💬"
                    title="Ask about your notes"
                    text="The tutor answers using only what you uploaded and tells you when your notes don't cover something."
                />
                <div className="suggestions">
                    {[
                        <button
                            key={s}
                            className="btn btn-small"
                            onClick={lambda { asyncio.create_task(ask(s)); }}
                        >{s}</button>
                        for s in starters
                    ]}
                </div>
            </div>
                if len(turns) == 0 and error == ""
                else None}
            {[bubble(t, i) for (i, t) in enumerate(turns)]}
            {<div className={"msg msg-ai" + ("" if live_covered else " uncovered")}>
                <div className="bubble">
                    {live if live != "" else <span className="typing"><i></i><i></i><i></i></span>}
                </div>
            </div>
                if asking
                else None}
            {<ErrorBox message={ask_error} onRetry={retry} /> if ask_error != "" else None}
        </div>
        <form className="chat-form" onSubmit={send}>
            <textarea
                rows={1}
                value={draft}
                placeholder="Ask a question about your notes…"
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" and not e.shiftKey {
                        e.preventDefault();
                        asyncio.create_task(ask(e.target.value));
                    }
                }}
            ></textarea>
            <button
                className="btn btn-primary"
                type="submit"
                disabled={asking or draft.strip() == ""}
            >{"…" if asking else "Send"}</button>
        </form>
    </div>;
}

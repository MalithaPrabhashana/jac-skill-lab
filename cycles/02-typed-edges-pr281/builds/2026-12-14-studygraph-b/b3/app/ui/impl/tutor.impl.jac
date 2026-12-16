impl Bubble(turn: ChatTurn) -> JsxElement {
    if turn.role == "user" {
        return <div className="msg user"><div className="bubble">{turn.text}</div></div>;
    }
    return <div className="msg bot">
        <div className="bot-avatar">◆</div>
        <div className="bubble">
            <RichText text={turn.text} />
            {<div className="sources">From your notes: {[
                    <span key={s.id} className="cite">📄 {s.title}</span>
                    for s in turn.sources
                ]}</div>
                if turn.sources
                else None}
        </div>
    </div>;
}

impl TutorTab(courseId: str) -> JsxElement {
    has turns: list[ChatTurn] = [];
    has loaded: bool = False;
    has error: str = "";
    has draft: str = "";
    has streaming: bool = False;
    has pending: str = "";
    has partial: str = "";
    has ask_error: str = "";
    has failed_question: str = "";
    has ideas: list[str] = [];
    has log: Ref[any] = Ref(None);

    async def load {
        try {
            got: list[ChatTurn] = await chat_history(courseId);
            turns = got;
            error = "";
            found: ConceptMap = await concept_map(courseId);
            names = [c.name for c in found.concepts if c.level != "strong"][:3];
            if not names {
                names = [c.name for c in found.concepts][:3];
            }
            ideas = ["Explain " + n + " in simple terms." for n in names[:2]]
                + (
                    ["How does " + names[0] + " relate to " + names[2] + "?"]
                        if len(names) >= 3
                        else []
                )
                + ["Summarise my notes in five bullet points."];
        } except RemoteError as err {
            error = error_text(err);
        }
        loaded = True;
    }

    async can with [courseId] entry {
        loaded = False;
        turns = [];
        ask_error = "";
        await load();
    }

    can with [turns, partial, pending, ask_error] entry {
        box: any = log.current;
        if box is not None {
            box.scrollTop = box.scrollHeight;
        }
    }

    async def ask(question: str) {
        q = question.strip();
        if q == "" or streaming {
            return;
        }
        base = list(turns);
        draft = "";
        pending = q;
        partial = "";
        ask_error = "";
        failed_question = "";
        streaming = True;
        acc = "";
        finished = False;
        sources: list[NoteRef] = [];
        try {
            async for item in ask_tutor(courseId, q) {
                piece: ChatPiece = item;
                if piece.kind == "text" {
                    acc = acc + piece.text;
                    partial = acc;
                } elif piece.kind == "done" {
                    sources = piece.sources;
                    finished = True;
                } elif piece.kind == "error" {
                    ask_error = piece.text;
                }
            }
        } except RemoteError as err {
            ask_error = error_text(err);
        }
        if finished {
            stamp = now_seconds();
            turns = base + [
                ChatTurn(role="user", text=q, at=stamp),
                ChatTurn(role="assistant", text=acc, sources=sources, at=stamp),
            ];
        } else {
            failed_question = q;
            if ask_error == "" {
                ask_error = "The answer was cut off before it finished.";
            }
        }
        pending = "";
        partial = "";
        streaming = False;
    }

    async def send(e: any) {
        e.preventDefault();
        await ask(draft);
    }

    def key_down(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            asyncio.create_task(ask(draft));
        }
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        try {
            await clear_chat(courseId);
            turns = [];
            ask_error = "";
            failed_question = "";
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    if not loaded {
        return <Spinner label="Loading your chat…" center={True} />;
    }
    if error != "" and not turns {
        return <div className="content">
            <ErrorBox message={error} onRetry={load} title="Could not load the chat" />
        </div>;
    }

    intro: JsxElement | None = None;
    if not turns and pending == "" and failed_question == "" {
        intro = <div className="empty" style={{"maxWidth": "620px"}}>
            <div className="big">💬</div>
            <h2>Ask your notes anything</h2>
            <p
            >I answer only from the notes in this course and show which note each answer came from. If your notes don't cover something, I'll tell you instead of guessing.</p>
            <div className="prompts">
                {[
                    <button key={idea} className="prompt-card" onClick={lambda { ask(idea) }}>
                        {idea}
                    </button>
                    for idea in ideas
                ]}
            </div>
        </div>;
    }

    live: list[JsxElement] = [];
    if pending != "" {
        live.append(
            <div key="pending-q" className="msg user"><div className="bubble">{pending}</div></div>
        );
        live.append(
            <div key="pending-a" className="msg bot">
                <div className="bot-avatar">◆</div>
                <div className="bubble">
                    {<RichText text={partial} />
                        if partial != ""
                        else <div className="typing"><span /><span /><span /></div>}
                </div>
            </div>,
        );
    } elif failed_question != "" {
        live.append(
            <div key="failed-q" className="msg user">
                <div className="bubble">{failed_question}</div>
            </div>,
        );
        live.append(
            <div key="failed-a" style={{"maxWidth": "560px"}}>
                <ErrorBox
                    message={ask_error}
                    onRetry={lambda { ask(failed_question) }}
                    title="The tutor could not answer"
                />
            </div>,
        );
    }

    return <div className="chat">
        <div className="chat-log" ref={log}>
            {intro}
            {[<Bubble key={str(i)} turn={t} /> for (i, t) in enumerate(turns)]}
            {live}
        </div>
        <form className="composer" onSubmit={send}>
            <div className="composer-box">
                <textarea
                    rows={1}
                    placeholder="Ask a question about your notes…"
                    value={draft}
                    disabled={streaming}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={key_down}
                />
                <button
                    className="btn primary"
                    type="submit"
                    disabled={streaming or draft.strip() == ""}
                >{"…" if streaming else "Send"}</button>
            </div>
            <div className="row tiny muted" style={{"marginTop": "6px"}}>
                <span
                >Answers come only from this course's notes. Enter to send, Shift+Enter for a new line.</span>
                <span className="spacer" />
                {<button
                    type="button"
                    className="btn ghost sm"
                    onClick={clear}
                    disabled={streaming}
                >Clear chat</button>
                    if turns
                    else None}
            </div>
        </form>
    </div>;
}

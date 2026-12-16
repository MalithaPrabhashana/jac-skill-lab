impl RichText(text: str) -> JsxElement {
    lines = text.split("\n");
    return <div>
        {[
            <div
                key={str(i)}
                style={{"minHeight": "0.7em", "paddingLeft": "1.1em" if line.strip().startswith("- ") or line.strip().startswith("* ") else "0", "textIndent": "-0.9em" if line.strip().startswith("- ") or line.strip().startswith("* ") else "0"}}
            >
                {"• " if line.strip().startswith("- ") or line.strip().startswith("* ") else ""}
                {[
                    <strong key={str(j)}>{part}</strong>
                        if j % 2 == 1
                        else <span key={str(j)}>{part}</span>
                    for (j, part) in enumerate(
                        (
                            line.strip()[2:]
                                if line.strip().startswith("- ") or line.strip().startswith("* ")
                                else line
                        ).replace("### ", "").replace("## ", "").replace("# ", "").split("**"),
                    )
                ]}
            </div>
            for (i, line) in enumerate(lines)
        ]}
    </div>;
}

impl TutorTab(course_id: str) -> JsxElement {
    has messages: list[ChatMsg] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has streaming: bool = False;
    has partial: str = "";
    has stream_error: str = "";
    has failed_question: str = "";
    has starters: list[str] = [];
    has log_ref: Ref[any] = Ref(None);

    async def load {
        loading = True;
        error = "";
        try {
            messages = await chat_history(course_id);
            m = await concept_map(course_id);
            names = [c.name for c in m.concepts];
            picks: list[str] = [];
            if len(names) > 0 {
                picks.append(f"Explain {names[0]} in simple terms.");
            }
            if len(names) > 2 {
                picks.append(f"How is {names[1]} related to {names[2]}?");
            }
            if len(names) > 0 {
                picks.append("Summarise the main ideas of my notes.");
            }
            starters = picks;
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    can with [messages, partial, streaming] entry {
        el: any = log_ref.current;
        if el is not None {
            el.scrollTop = el.scrollHeight;
        }
    }

    async def send_text(question: str, base: list[ChatMsg]) {
        text = question.strip();
        if text == "" or streaming {
            return;
        }
        shown = base;
        if len(base) == 0 or base[-1].role != "user" or base[-1].text != text {
            shown = base + [ChatMsg(role="user", text=text, sources=[], created="", failed=False)];
        }
        messages = shown;
        draft = "";
        streaming = True;
        partial = "";
        stream_error = "";
        failed_question = "";
        acc = "";
        srcs: list[str] = [];
        problem = "";
        try {
            async for item in ask_tutor(course_id, text) {
                p: ChatPiece = item;
                if p.kind == "text" {
                    acc = acc + p.text;
                    partial = acc;
                } elif p.kind == "sources" {
                    srcs = p.sources;
                } elif p.kind == "error" {
                    problem = p.text;
                }
            }
        } except RemoteError as e {
            problem = e.detail;
        }
        if problem != "" {
            stream_error = problem;
            failed_question = text;
        } else {
            messages = shown + [
                ChatMsg(role="assistant", text=acc, sources=srcs, created="", failed=False),
            ];
        }
        partial = "";
        streaming = False;
    }

    async def send {
        await send_text(draft, messages);
    }

    async def submit(e: any) {
        e.preventDefault();
        await send();
    }

    def on_key(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            asyncio.create_task(send_text(draft, messages));
        }
    }

    async def retry {
        await send_text(failed_question, messages);
    }

    async def clear {
        if not window.confirm("Clear the whole chat history for this course?") {
            return;
        }
        try {
            await clear_chat(course_id);
            messages = [];
        } except RemoteError as e {
            error = e.detail;
        }
    }

    if loading {
        return <Spinner label="Loading chat..." />;
    }
    if error != "" {
        return <ErrorBox message={error} retry={load} />;
    }

    return <div className="stack">
        <div className="row spread">
            <p
                className="muted small"
                style={{"margin": "0"}}
            >Answers come only from your notes in this course, with the notes they used.</p>
            {<button
                className="btn ghost small"
                onClick={clear}
                disabled={streaming}
            >Clear chat</button>
                if len(messages) > 0
                else None}
        </div>
        <div className="card chat">
            <div className="chat-log" ref={log_ref}>
                {<div className="empty" style={{"border": "0", "background": "transparent"}}>
                    <div className="emoji">🎓</div>
                    <h2>Ask your tutor</h2>
                    <p
                    >Ask anything about your notes. If your notes don't cover it, the tutor will tell you instead of guessing.</p>
                    {<div className="chip-list" style={{"justifyContent": "center"}}>
                        {[
                            <button
                                key={s}
                                className="chip"
                                onClick={lambda { send_text(s, messages) }}
                            >{s}</button>
                            for s in starters
                        ]}
                    </div>
                        if len(starters) > 0
                        else <Link
                            className="btn primary"
                            to={f"/course/{course_id}/notes"}
                        >Upload notes first</Link>}
                </div>
                    if len(messages) == 0 and not streaming
                    else None}
                {[
                    <div key={str(i)} className={"msg " + m.role + (" error" if m.failed else "")}>
                        {<RichText text={m.text} /> if m.role == "assistant" else m.text}
                        {<div className="cites">
                            {[<span key={s} className="badge info">📄 {s}</span> for s in m.sources]}
                        </div>
                            if len(m.sources) > 0
                            else None}
                    </div>
                    for (i, m) in enumerate(messages)
                ]}
                {<div className="msg assistant">
                    {<span className="typing"><RichText text={partial} /></span>
                        if partial != ""
                        else <span className="loading" style={{"padding": "0"}}><span
                                className="spinner"
                            ></span>Reading your notes...</span>}
                </div>
                    if streaming
                    else None}
                {<div className="msg assistant error">
                    <div><strong>The tutor couldn't answer. </strong>{stream_error}</div>
                    <div style={{"marginTop": "8px"}}>
                        <button className="btn small" onClick={retry}>Retry</button>
                    </div>
                </div>
                    if stream_error != "" and not streaming
                    else None}
            </div>
            <form className="chat-input" onSubmit={submit}>
                <textarea
                    className="textarea"
                    placeholder="Ask about your notes... (Enter to send, Shift+Enter for a new line)"
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={on_key}
                    rows={1}
                    aria-label="Message"
                ></textarea>
                <button
                    className="btn primary"
                    type="submit"
                    disabled={streaming or draft.strip() == ""}
                >{"..." if streaming else "Send"}</button>
            </form>
        </div>
    </div>;
}

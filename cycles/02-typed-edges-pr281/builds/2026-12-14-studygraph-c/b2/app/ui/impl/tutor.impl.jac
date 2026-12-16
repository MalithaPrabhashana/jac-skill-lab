impl inline(text: str, titles: dict[str, str], onCite: any, keyBase: str) -> list[any] {
    out: list[any] = [];
    bold = False;
    n = 0;
    for seg in text.split("**") {
        rest = seg;
        while rest != "" {
            at = rest.find("[N");
            if at < 0 {
                out.append(
                    <strong key={f"{keyBase}-{n}"}>{rest}</strong>
                        if bold
                        else <span key={f"{keyBase}-{n}"}>{rest}</span>,
                );
                n += 1;
                rest = "";
            } else {
                close = rest.find("]", at);
                if close < 0 {
                    out.append(<span key={f"{keyBase}-{n}"}>{rest}</span>);
                    n += 1;
                    rest = "";
                } else {
                    if at > 0 {
                        before = rest[:at];
                        out.append(
                            <strong key={f"{keyBase}-{n}"}>{before}</strong>
                                if bold
                                else <span key={f"{keyBase}-{n}"}>{before}</span>,
                        );
                        n += 1;
                    }
                    for raw in rest[at + 1:close].split(",") {
                        m = raw.strip();
                        out.append(
                            <button
                                key={f"{keyBase}-c{n}"}
                                className="cite"
                                title={titles.get(m, "a note")}
                                onClick={lambda { onCite(m); }}
                            >{titles.get(m, m)}</button>,
                        );
                        n += 1;
                    }
                    rest = rest[close + 1:];
                }
            }
        }
        bold = not bold;
    }
    return out;
}

impl Markdown(text: str, titles: dict[str, str], onCite: any) -> JsxElement {
    blocks: list[any] = [];
    items: list[any] = [];
    ordered = False;
    for (i, raw) in enumerate(text.split("\n")) {
        line = raw.strip();
        bullet = line.startswith("- ") or line.startswith("* ") or line.startswith("• ");
        dot = line.find(". ");
        numbered = dot > 0 and dot <= 3 and line[:dot].isdigit();
        if bullet or numbered {
            body = line[2:] if bullet else line[dot + 2:];
            if len(items) == 0 {
                ordered = numbered;
            }
            items.append(<li key={f"li{i}"}>{inline(body, titles, onCite, f"l{i}")}</li>);
            continue;
        }
        if len(items) > 0 {
            blocks.append(
                <ol key={f"ol{i}"}>{items}</ol> if ordered else <ul key={f"ul{i}"}>{items}</ul>
            );
            items = [];
        }
        if line == "" {
            continue;
        }
        if line.startswith("#") {
            blocks.append(
                <p key={f"h{i}"} className="md-h">
                    {inline(line.lstrip("#").strip(), titles, onCite, f"h{i}")}
                </p>,
            );
        } else {
            blocks.append(<p key={f"p{i}"}>{inline(line, titles, onCite, f"p{i}")}</p>);
        }
    }
    if len(items) > 0 {
        blocks.append(<ol key="ol-end">{items}</ol> if ordered else <ul key="ul-end">{items}</ul>);
    }
    return <div className="md">{blocks}</div>;
}

impl TutorTab(courseId: str, onGo: any) -> JsxElement {
    has turns: list[ChatTurn] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has streaming: bool = False;
    has partial: str = "";
    has pendingQuestion: str = "";
    has askError: str = "";
    has failedQuestion: str = "";
    has noteOpen: str = "";
    has endRef: Ref[any] = Ref(None);

    async def load {
        loading = True;
        error = "";
        try {
            got: list[ChatTurn] = await chat_history(courseId);
            turns = got;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    can with [turns, partial, streaming] entry {
        if endRef.current is not None {
            endRef.current.scrollIntoView({"block": "end", "behavior": "smooth"});
        }
    }

    async def ask(question: str) {
        q = question.strip();
        if q == "" or streaming {
            return;
        }
        before = turns;
        streaming = True;
        askError = "";
        failedQuestion = "";
        pendingQuestion = q;
        partial = "";
        draft = "";
        acc = "";
        user_id = "";
        failed = "";
        cites: list[Citation] = [];
        reply_id = "";
        try {
            async for piece in ask_tutor(courseId, q) {
                p: ChatPiece = piece;
                if p.kind == "start" {
                    user_id = p.turn_id;
                } elif p.kind == "text" {
                    acc = acc + p.text;
                    partial = acc;
                } elif p.kind == "done" {
                    cites = p.citations;
                    reply_id = p.turn_id;
                } elif p.kind == "error" {
                    failed = p.text;
                }
            }
        } except RemoteError as e {
            failed = f"The tutor could not answer: {error_text(e)}";
        }
        if failed != "" {
            askError = failed;
            failedQuestion = q;
            draft = q;
        } else {
            now_s = Date.now() / 1000;
            turns = before + [
                ChatTurn(
                    id=user_id if user_id != "" else f"u{now_s}", role="user", text=q, created=now_s
                ),
                ChatTurn(
                    id=reply_id if reply_id != "" else f"a{now_s}",
                    role="assistant",
                    text=acc,
                    citations=cites,
                    created=now_s,
                ),
            ];
        }
        partial = "";
        pendingQuestion = "";
        streaming = False;
    }

    async def send(e: any) {
        e.preventDefault();
        await ask(draft);
    }

    async def key_down(e: any) {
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
        } except RemoteError as e {
            error = error_text(e);
        }
    }

    def open_cite(title_map: dict[str, str], ids: dict[str, str], marker: str) {
        nid = ids.get(marker, "");
        if nid != "" {
            noteOpen = nid;
        }
    }

    if loading {
        return <Spinner label="Loading chat" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }

    titles: dict[str, str] = {};
    ids: dict[str, str] = {};
    for t in turns {
        for c in t.citations {
            titles[c.marker] = c.title;
            ids[c.marker] = c.note_id;
        }
    }

    bubbles: list[any] = [];
    for t in turns {
        if t.role == "user" {
            bubbles.append(
                <div key={t.id} className="msg msg-user">
                    <div className="bubble">{t.text}</div>
                </div>,
            );
        } else {
            local_titles: dict[str, str] = {c.marker: c.title for c in t.citations};
            local_ids: dict[str, str] = {c.marker: c.note_id for c in t.citations};
            bubbles.append(
                <div key={t.id} className="msg msg-ai">
                    <div className="avatar ai-avatar" aria-hidden="true">◆</div>
                    <div className="bubble">
                        <Markdown
                            text={t.text}
                            titles={local_titles}
                            onCite={lambda (m: str) { open_cite(local_titles, local_ids, m); }}
                        />
                        {<div className="sources">
                            <span className="muted small">Sources:</span>
                            {[
                                <button
                                    key={c.marker}
                                    className="chip chip-note"
                                    onClick={lambda { noteOpen = c.note_id; }}
                                >📄 {c.title}</button>
                                for c in t.citations
                            ]}
                        </div>
                            if len(t.citations) > 0
                            else None}
                    </div>
                </div>,
            );
        }
    }
    if streaming {
        bubbles.append(
            <div key="pending-q" className="msg msg-user">
                <div className="bubble">{pendingQuestion}</div>
            </div>,
        );
        bubbles.append(
            <div key="pending-a" className="msg msg-ai">
                <div className="avatar ai-avatar" aria-hidden="true">◆</div>
                <div className="bubble">
                    {<Markdown
                        text={partial}
                        titles={titles}
                        onCite={lambda (m: str) { open_cite(titles, ids, m); }}
                    />
                        if partial != ""
                        else <Spinner label="Reading your notes…" />}
                    <span className="caret" aria-hidden="true"></span>
                </div>
            </div>,
        );
    }

    return <div className="tutor">
        <div className="tutor-head">
            <p
                className="muted small"
            >Answers come only from this course's notes, with the notes they used. If your notes don't cover something, the tutor says so.</p>
            {<button
                className="btn btn-ghost btn-small"
                onClick={clear}
                disabled={streaming}
            >Clear chat</button>
                if len(turns) > 0
                else None}
        </div>
        <div className="chat-log" aria-live="polite">
            {<EmptyState
                icon="💬"
                title="Ask your notes anything"
                text="The tutor answers from your uploaded notes and tells you which note each answer came from."
            >
                <div className="starters">
                    {[
                        <button key={s} className="chip" onClick={lambda { ask(s) }}>{s}</button>
                        for s in STARTERS
                    ]}
                </div>
            </EmptyState>
                if len(turns) == 0 and not streaming
                else None}
            {bubbles}
            {<ErrorBox message={askError} onRetry={lambda { ask(failedQuestion) }} />
                if askError != ""
                else None}
            <div ref={endRef}></div>
        </div>
        <form className="chat-input" onSubmit={send}>
            <textarea
                rows={2}
                placeholder="Ask a question about your notes…  (Enter to send, Shift+Enter for a new line)"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={key_down}
                disabled={streaming}
                aria-label="Your question"
            ></textarea>
            <button
                className="btn btn-primary"
                type="submit"
                disabled={streaming or draft.strip() == ""}
            >{"…" if streaming else "Send"}</button>
        </form>
        {<NoteViewer courseId={courseId} noteId={noteOpen} onClose={lambda { noteOpen = ""; }} />
            if noteOpen != ""
            else None}
    </div>;
}

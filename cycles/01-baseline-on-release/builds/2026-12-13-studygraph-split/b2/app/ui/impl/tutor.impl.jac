impl cite_label(label: str, sources: list[NoteRef]) -> str {
    parts = [p.strip() for p in label.split(",")];
    names: list[str] = [];
    for p in parts {
        if len(p) > 1 and p[0] == "S" and p[1:].isdigit() {
            k = int(p[1:]) - 1;
            if k >= 0 and k < len(sources) {
                if sources[k].title not in names {
                    names.append(sources[k].title);
                }
                continue;
            }
            return "";
        }
        known = False;
        for s in sources {
            if s.title == p {
                known = True;
            }
        }
        if not known {
            return "";
        }
        if p not in names {
            names.append(p);
        }
    }
    return ", ".join(names);
}

impl inline(text: str, sources: list[NoteRef]) -> list[any] {
    out: list[any] = [];
    buf = "";
    i = 0;
    n = len(text);
    while i < n {
        if text[i:i + 2] == "**" {
            j = text.find("**", i + 2);
            if j > i + 2 {
                if buf != "" {
                    out.append(buf);
                    buf = "";
                }
                out.append(<strong key={"b" + str(i)}>{text[i + 2:j]}</strong>);
                i = j + 2;
                continue;
            }
        }
        if text[i] == "[" {
            j = text.find("]", i + 1);
            if j > i + 1 {
                shown = cite_label(text[i + 1:j], sources);
                if shown != "" {
                    if buf != "" {
                        out.append(buf);
                        buf = "";
                    }
                    out.append(
                        <span key={"c" + str(i)} className="cite" title="Source note">{shown}</span>
                    );
                    i = j + 1;
                    continue;
                }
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

impl is_item(line: str) -> bool {
    t = line.strip();
    if t[:2] == "- " or t[:2] == "* " or t[:2] == "• " {
        return True;
    }
    dot = t.find(". ");
    return dot > 0 and dot < 4 and t[:dot].isdigit();
}

impl item_text(line: str) -> str {
    t = line.strip();
    if t[:2] == "- " or t[:2] == "* " or t[:2] == "• " {
        return t[2:];
    }
    dot = t.find(". ");
    return t[dot + 2:];
}

impl Rich(text: str, sources: list[NoteRef]) -> JsxElement {
    blocks: list[any] = [];
    lines = text.replace("\r", "").split("\n");
    para: list[str] = [];
    items: list[str] = [];
    k = 0;
    for line in lines + [""] {
        t = line.strip();
        if t != "" and is_item(t) {
            if len(para) > 0 {
                blocks.append(<p key={"p" + str(k)}>{inline(" ".join(para), sources)}</p>);
                k += 1;
                para = [];
            }
            items.append(item_text(t));
            continue;
        }
        if len(items) > 0 {
            blocks.append(
                <ul key={"u" + str(k)}>
                    {[<li key={str(m)}>{inline(it, sources)}</li> for (m, it) in enumerate(items)]}
                </ul>,
            );
            k += 1;
            items = [];
        }
        if t == "" {
            if len(para) > 0 {
                blocks.append(<p key={"p" + str(k)}>{inline(" ".join(para), sources)}</p>);
                k += 1;
                para = [];
            }
        } else {
            clean = t.lstrip("#").strip() if t[:1] == "#" else t;
            para.append(clean);
        }
    }
    return <div>{blocks}</div>;
}

impl TutorTab(courseId: str, courseName: str) -> JsxElement {
    has entries: list[ChatEntry] = [];
    has loading: bool = True;
    has problem: str = "";
    has draft: str = "";
    has streaming: bool = False;
    has pending: str = "";
    has streamText: str = "";
    has streamSources: list[NoteRef] = [];
    has streamError: str = "";
    has ideas: list[str] = [];
    has confirmClear: bool = False;
    has log: Ref[any] = Ref(None);

    async def load {
        problem = "";
        try {
            entries = await get_chat(courseId);
        } except Exception as e {
            problem = err_text(e);
        }
        loading = False;
    }

    async def load_ideas {
        try {
            g: GraphData = await get_graph(courseId);
            names = [
                c.name
                for c in sorted(g.concepts, key=lambda (c: ConceptInfo) -> float { c.mastery })
            ][:3];
            if len(names) > 0 {
                ideas = ["Summarise my notes in five bullet points"]
                    + ["Explain " + nm + " in simple terms" for nm in names[:2]]
                    + ["How is " + names[0] + " connected to other topics?"];
            }
        } except Exception as e {
            ideas = [];
        }
    }

    async def send(text: str, retry: bool) {
        if streaming {
            return;
        }
        msg = text.strip();
        if msg == "" and not retry {
            return;
        }
        streaming = True;
        streamError = "";
        streamText = "";
        streamSources = [];
        pending = msg;
        draft = "";
        acc = "";
        srcs: list[NoteRef] = [];
        try {
            async for piece in ask_tutor(courseId, msg, retry) {
                if piece.kind == "sources" {
                    srcs = piece.citations;
                    streamSources = srcs;
                } elif piece.kind == "text" {
                    acc = acc + piece.text;
                    streamText = acc;
                } elif piece.kind == "final" {
                    streamText = piece.text;
                } elif piece.kind == "error" {
                    streamError = piece.text;
                }
            }
        } except Exception as e {
            streamError = err_text(e);
        }
        try {
            entries = await get_chat(courseId);
        } except Exception as e {
            problem = err_text(e);
        }
        streaming = False;
        pending = "";
        streamText = "";
    }

    async def submit(e: any) {
        e.preventDefault();
        await send(draft, False);
    }

    async def clear {
        confirmClear = False;
        try {
            await clear_chat(courseId);
            entries = [];
        } except Exception as e {
            problem = err_text(e);
        }
    }

    async can with entry {
        await load();
        await load_ideas();
    }

    can with [entries, streamText, streaming] entry {
        if log.current is not None {
            log.current.scrollTop = log.current.scrollHeight;
        }
    }

    last_failed = len(entries) > 0 and entries[-1].role == "assistant" and entries[-1].failed;
    return <div className="stack">
        <ErrorBox message={problem} onRetry={load} />
        <div className="chat">
            <div
                className="row"
                style={{"padding": "12px 16px", "borderBottom": "1px solid var(--border)"}}
            >
                <Icon name="chat" />
                <div style={{"flex": "1", "minWidth": "0"}}>
                    <strong>Tutor</strong>
                    <div
                        className="muted small"
                    >Answers only from your {courseName} notes, with sources.</div>
                </div>
                {<button
                    className="btn small ghost"
                    onClick={lambda { confirmClear = True; }}
                    disabled={streaming}
                ><Icon name="trash" size={14} />Clear chat</button>
                    if len(entries) > 0
                    else None}
            </div>
            <div className="chat-log" ref={log} aria-live="polite">
                {<Spinner label="Loading conversation..." /> if loading else None}
                {<div style={{"margin": "auto", "textAlign": "center", "maxWidth": "460px"}}>
                    <div
                        className="empty-icon"
                        style={{"width": "56px", "height": "56px", "borderRadius": "16px", "margin": "0 auto 14px", "display": "grid", "placeItems": "center", "background": "var(--accent-soft)", "color": "var(--accent)"}}
                    ><Icon name="chat" size={26} /></div>
                    <h3>Ask anything about your notes</h3>
                    <p
                        className="muted"
                    >I answer using only what you've uploaded to this course, and I'll tell you which note each answer came from. If your notes don't cover something, I'll say so.</p>
                    <div className="suggest-qs">
                        {[
                            <button
                                key={q}
                                className="chip link"
                                onClick={lambda { asyncio.create_task(send(q, False)); }}
                            >{q}</button>
                            for q in ideas
                        ]}
                    </div>
                </div>
                    if not loading and len(entries) == 0 and not streaming
                    else None}
                {[
                    <div key={m.id} className={"msg " + m.role + (" failed" if m.failed else "")}>
                        {m.text
                            if m.role == "user"
                            else <Rich text={m.text} sources={m.citations} />}
                        {<div className="sources">
                            <Icon name="notes" size={12} />
                            <span className="muted">From your notes:</span>
                            {[
                                <span key={c.id} className="cite">{c.title}</span>
                                for c in m.citations
                            ]}
                        </div>
                            if m.role == "assistant" and len(m.citations) > 0
                            else None}
                        {<div className="sources">
                            <button
                                className="btn small"
                                onClick={lambda { asyncio.create_task(send("", True)); }}
                                disabled={streaming}
                            ><Icon name="refresh" size={14} />Retry</button>
                        </div>
                            if m.failed and last_failed and m.id == entries[-1].id
                            else None}
                    </div>
                    for m in entries
                ]}
                {<div className="msg user">{pending}</div> if streaming and pending != "" else None}
                {<div className="msg assistant">
                    {<span className="typing" aria-label="Tutor is thinking"><i /><i /><i /></span>
                        if streamText == "" and streamError == ""
                        else <Rich text={streamText} sources={streamSources} />}
                    {<div className="error-box" style={{"margin": "8px 0 0"}}>
                        <Icon name="alert" />
                        <div className="msg small" style={{"maxWidth": "none", "padding": "0"}}>
                            {streamError}
                        </div>
                    </div>
                        if streamError != ""
                        else None}
                </div>
                    if streaming
                    else None}
            </div>
            <form className="chat-input" onSubmit={submit}>
                <textarea
                    className="textarea"
                    rows={1}
                    placeholder={"Ask about your " + courseName + " notes..."}
                    aria-label="Message the tutor"
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={lambda (e: any) {
                        if e.key == "Enter" and not e.shiftKey {
                            e.preventDefault();
                            asyncio.create_task(send(draft, False));
                        }
                    }}
                />
                <button
                    className="btn primary"
                    type="submit"
                    aria-label="Send"
                    disabled={streaming or draft.strip() == ""}
                ><Icon name="send" size={16} /></button>
            </form>
        </div>
        {<Modal title="Clear this conversation?" onClose={lambda { confirmClear = False; }}>
            <p
            >The tutor chat history for this course will be deleted. Your notes are not affected.</p>
            <div className="row" style={{"justifyContent": "flex-end"}}>
                <button className="btn" onClick={lambda { confirmClear = False; }}>Cancel</button>
                <button className="btn primary" onClick={clear}>Clear chat</button>
            </div>
        </Modal>
            if confirmClear
            else None}
    </div>;
}

impl inline_parts(text: str, keyp: str) -> list[any] {
    out: list[any] = [];
    rest = text;
    n = 0;
    while rest != "" {
        cite = rest.find("[Note: ");
        bold = rest.find("**");
        if cite < 0 and bold < 0 {
            out.append(rest);
            break;
        }
        if bold >= 0 and (cite < 0 or bold < cite) {
            close = rest.find("**", bold + 2);
            if close < 0 {
                out.append(rest);
                break;
            }
            out.append(rest[:bold]);
            out.append(<strong key={keyp + "b" + str(n)}>{rest[bold + 2:close]}</strong>);
            rest = rest[close + 2:];
        } else {
            close = rest.find("]", cite);
            if close < 0 {
                out.append(rest);
                break;
            }
            out.append(rest[:cite]);
            out.append(
                <span key={keyp + "c" + str(n)} className="cite" title="From this note">
                    {rest[cite + 7:close]}
                </span>,
            );
            rest = rest[close + 1:];
        }
        n += 1;
    }
    return out;
}

impl RichText(text: str) -> JsxElement {
    blocks: list[any] = [];
    items: list[any] = [];
    ordered = False;
    for (i, raw) in enumerate(text.split("\n")) {
        line = raw.strip();
        bullet = line.startswith("- ") or line.startswith("* ") or line.startswith("• ");
        numbered = len(line) > 2
            and line[0].isdigit()
            and (line[1:3] == ". " or (len(line) > 3 and line[1].isdigit() and line[2:4] == ". "));
        if bullet or numbered {
            body = line[2:] if bullet else line[line.find(". ") + 2:];
            if len(items) > 0 and ordered != numbered {
                blocks.append(
                    <ol key={"l" + str(i)}>{items}</ol>
                        if ordered
                        else <ul key={"l" + str(i)}>{items}</ul>,
                );
                items = [];
            }
            ordered = numbered;
            items.append(<li key={"i" + str(i)}>{inline_parts(body, str(i))}</li>);
            continue;
        }
        if len(items) > 0 {
            blocks.append(
                <ol key={"l" + str(i)}>{items}</ol>
                    if ordered
                    else <ul key={"l" + str(i)}>{items}</ul>,
            );
            items = [];
        }
        if line == "" {
            continue;
        }
        if line.startswith("#") {
            blocks.append(
                <p key={"h" + str(i)} className="rt-head">
                    {inline_parts(line.lstrip("#").strip(), str(i))}
                </p>,
            );
        } else {
            blocks.append(<p key={"p" + str(i)}>{inline_parts(line, str(i))}</p>);
        }
    }
    if len(items) > 0 {
        blocks.append(<ol key="lend">{items}</ol> if ordered else <ul key="lend">{items}</ul>);
    }
    return <div className="rich">{blocks}</div>;
}

impl TutorTab(courseId: str) -> JsxElement {
    has entries: list[ChatEntry] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has streaming: bool = False;
    has partial: str = "";
    has starters: list[str] = [];
    has clearing: bool = False;
    has endRef: Ref[any] = Ref(None);

    async def load {
        try {
            found: list[ChatEntry] = await chat_history(courseId);
            entries = found;
            error = "";
            if len(found) == 0 {
                ideas: list[str] = await tutor_starters(courseId);
                starters = ideas;
            }
        } except Exception as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    can with [entries, partial, streaming] entry {
        if endRef.current is not None {
            endRef.current.scrollIntoView({"block": "end", "behavior": "smooth"});
        }
    }

    async def send(question: str, retry: bool = False) {
        q = question.strip();
        if q == "" or streaming {
            return;
        }
        base = list(entries);
        if retry and len(base) > 0 and base[-1].role == "assistant" and base[-1].failed {
            base = base[:-1];
            if len(base) > 0 and base[-1].role == "user" {
                base = base[:-1];
            }
        }
        entries = base + [ChatEntry(role="user", text=q, ts=Date.now() / 1000)];
        draft = "";
        streaming = True;
        partial = "";
        text = "";
        refs: list[str] = [];
        failed = "";
        try {
            async for piece in ask_tutor(courseId, q, retry) {
                p: ChatPiece = piece;
                if p.kind == "text" {
                    text = text + p.text;
                    partial = text;
                } elif p.kind == "done" {
                    refs = p.citations;
                } elif p.kind == "error" {
                    failed = p.text;
                }
            }
        } except Exception as e {
            failed = error_text(e);
        }
        if failed != "" {
            entries = entries + [
                ChatEntry(role="assistant", text=failed, ts=Date.now() / 1000, failed=True),
            ];
        } else {
            entries = entries + [
                ChatEntry(role="assistant", text=text, citations=refs, ts=Date.now() / 1000),
            ];
        }
        partial = "";
        streaming = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await send(draft);
    }

    def on_key(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            asyncio.create_task(send(draft));
        }
    }

    async def retry_last {
        q = "";
        for x in entries {
            if x.role == "user" {
                q = x.text;
            }
        }
        await send(q, True);
    }

    async def clear {
        if not window.confirm("Clear this course's chat history?") {
            return;
        }
        clearing = True;
        try {
            await clear_chat(courseId);
            entries = [];
            ideas: list[str] = await tutor_starters(courseId);
            starters = ideas;
        } except Exception as e {
            error = error_text(e);
        }
        clearing = False;
    }

    if loading {
        return <Spinner label="Loading chat…" />;
    }

    def bubble(x: ChatEntry, i: int, last: bool) -> JsxElement {
        if x.role == "user" {
            return <div key={i} className="msg msg-user">
                <div className="bubble">{x.text}</div>
            </div>;
        }
        if x.failed {
            return <div key={i} className="msg msg-bot">
                <div className="bubble bubble-error">
                    <ErrorBox
                        message={x.text}
                        onRetry={retry_last if last and not streaming else None}
                    />
                </div>
            </div>;
        }
        return <div key={i} className="msg msg-bot">
            <div className="avatar" aria-hidden="true">◈</div>
            <div className="bubble">
                <RichText text={x.text} />
                {<div className="sources">
                    <span className="small muted">From your notes:</span>
                    {[<span key={t} className="source-chip">📄 {t}</span> for t in x.citations]}
                </div>
                    if len(x.citations) > 0
                    else <div className="sources">
                        <span className="small muted">No note cited</span>
                    </div>}
            </div>
        </div>;
    }

    return <div className="tutor">
        <div className="tutor-head">
            <p
                className="small muted"
            >The tutor answers only from this course's notes and cites the notes it used. If your notes don't cover something, it will say so.</p>
            {<button
                className="btn btn-ghost btn-small"
                disabled={clearing or streaming}
                onClick={clear}
            >Clear chat</button>
                if len(entries) > 0
                else None}
        </div>
        {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
        <div className="chat card" aria-live="polite">
            {<div className="chat-empty">
                <div className="empty-icon" aria-hidden="true">💬</div>
                <h3>Ask your tutor anything about your notes</h3>
                <p className="muted">Try one of these:</p>
                <div className="starters">
                    {[
                        <button key={s} className="starter" onClick={lambda { send(s) }}>
                            {s}
                        </button>
                        for s in starters
                    ]}
                </div>
            </div>
                if len(entries) == 0 and not streaming
                else None}
            {[bubble(x, i, i == len(entries) - 1) for (i, x) in enumerate(entries)]}
            {<div className="msg msg-bot">
                <div className="avatar" aria-hidden="true">◈</div>
                <div className="bubble">
                    {<RichText text={partial} />
                        if partial != ""
                        else <Spinner label="Looking through your notes…" />}
                    <span className="caret" aria-hidden="true"></span>
                </div>
            </div>
                if streaming
                else None}
            <div ref={endRef}></div>
        </div>
        <form className="composer" onSubmit={submit}>
            <textarea
                rows={2}
                value={draft}
                placeholder="Ask a question about your notes… (Enter to send, Shift+Enter for a new line)"
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={on_key}
            ></textarea>
            <button
                className="btn btn-primary"
                type="submit"
                disabled={streaming or draft.strip() == ""}
            >{"…" if streaming else "Send"}</button>
        </form>
    </div>;
}

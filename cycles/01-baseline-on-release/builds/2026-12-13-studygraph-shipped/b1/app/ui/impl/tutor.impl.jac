impl linked_citations(view: ExchangeView) -> str {
    text = view.answer;
    for c in view.citations {
        text = text.replace(f"[{c.number}]", f"[{c.number}](#cite-{c.number})");
    }
    return text;
}

impl AnswerLink(href: str = "", children: any = None, **rest: any) -> JsxElement {
    if href.startswith("#cite-") {
        return <button
            type="button"
            className="cite"
            data-cite={href[6:]}
            aria-label={f"Open note {href[6:]}"}
        >{children}</button>;
    }
    return <a href={href} target="_blank" rel="noreferrer">{children}</a>;
}

impl TutorTab(course_id: str) -> JsxElement {
    has chat: ChatView | None = None;
    has draft: str = "";
    has live: str | None = None;
    has waiting: str = "";
    has problem: str = "";
    has opening: str = "";
    has reading: Citation | None = None;
    has clearing: bool = False;
    has scroller: Ref[HTMLDivElement] = Ref();

    async def load {
        opening = "";
        try {
            fresh: ChatView = await open_chat(course_id);
            chat = fresh;
        } except RemoteError as e {
            opening = told(e);
        }
    }

    def keep(view: ExchangeView) {
        if chat is None {
            return;
        }
        others = [e for e in chat.exchanges if e.id != view.id];
        chat = ChatView(notes=chat.notes, starters=chat.starters, exchanges=others + [view]);
    }

    async def ask(question: str, retry_id: str = "") {
        problem = "";
        live = "";
        waiting = question;
        written = "";
        try {
            async for item in ask_tutor(course_id, question, retry_id) {
                piece: Piece = item;
                if piece.kind == PieceKind.TEXT {
                    written += piece.text;
                    live = written;
                } elif piece.kind == PieceKind.PROBLEM {
                    problem = piece.text;
                } elif piece.exchange is not None {
                    waiting = "";
                    keep(piece.exchange);
                }
            }
        } except RemoteError as e {
            problem = told(e);
        }
        live = None;
    }

    async def send {
        question = draft.strip();
        if question == "" or live is not None {
            return;
        }
        draft = "";
        await ask(question);
    }

    def submit(e: any) {
        e.preventDefault();
        asyncio.create_task(send());
    }

    def keyed(e: any) {
        if e.key == "Enter" and not e.shiftKey and not e.nativeEvent.isComposing {
            e.preventDefault();
            asyncio.create_task(send());
        }
    }

    async def clear {
        await clear_chat(course_id);
        clearing = False;
        problem = "";
        await load();
    }

    async can with entry {
        await load();
    }

    can with [chat, live] entry {
        box: any = scroller.current;
        if box is not None
            and box is not JsNull
            and (
                live == ""
                or live is None
                or box.scrollHeight - box.scrollTop - box.clientHeight < 160
            )
        {
            box.scrollTop = box.scrollHeight;
        }
    }

    if chat is None {
        return <section className="tab-body">
            {<Problem message={opening} onRetry={load} />
                if opening != ""
                else <Busy label="Opening your chat" />}
        </section>;
    }
    if chat.notes == 0 and not chat.exchanges {
        return <section className="tab-body">
            <Empty
                icon="tutor"
                title="The tutor needs something to read"
                text="It answers only from your own notes, and shows which note each answer came from. Upload some notes first."
            ><Link className="button" to={f"/course/{course_id}/notes"}>Upload notes</Link></Empty>
        </section>;
    }
    busy = live is not None;
    last_id = chat.exchanges[-1].id if chat.exchanges else "";

    return <section className="tutor">
        <div className="talk" ref={scroller}>
            <div className="talk-inner">
                {(
                    <Empty
                        icon="tutor"
                        title="Ask about your notes"
                        text="The tutor answers only from what you've uploaded, and shows which note each answer came from."
                    >
                        <div className="actions">
                            {[
                                <button key={s} onClick={lambda { ask(s) }}>{s}</button>
                                for s in chat.starters
                            ]}
                        </div>
                    </Empty>
                        if not chat.exchanges and waiting == ""
                        else None
                )}
                {[
                    <ExchangeRow
                        key={x.id}
                        view={x}
                        live={live if x.id == last_id and x.answer == "" else None}
                        problem={problem if x.id == last_id else ""}
                        busy={busy}
                        onRetry={lambda { ask(x.question, x.id) }}
                        onOpen={lambda (c: Citation) { reading = c; }}
                    />
                    for x in chat.exchanges
                ]}
                {(
                    <article className="exchange">
                        <p className="asked">{waiting}</p>
                        {<Problem message={problem} onRetry={lambda { ask(waiting) }} />
                            if problem != ""
                            else <Busy label="Reading your notes" />}
                    </article>
                        if waiting != ""
                        else None
                )}
            </div>
        </div>
        <form className="composer" onSubmit={submit}>
            <textarea
                rows={1}
                value={draft}
                placeholder="Ask a question about your notes"
                aria-label="Your question"
                maxLength={4000}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={keyed}
            />
            <button type="submit" className="primary" disabled={busy or draft.strip() == ""}><Icon
                    name="send"
                />Ask</button>
            {(
                <button
                    type="button"
                    className="quiet square"
                    aria-label="Clear chat"
                    disabled={busy}
                    onClick={lambda { clearing = True; }}
                ><Icon name="trash" /></button>
                    if chat.exchanges
                    else None
            )}
        </form>
        {(
            <NoteReader
                course_id={course_id}
                note_id={reading.note_id}
                title={reading.title}
                onClose={lambda { reading = None; }}
            />
                if reading is not None
                else None
        )}
        {(
            <Confirm
                title="Clear this chat?"
                text="Every question and answer in this course's chat is deleted. Your notes stay."
                action="Clear chat"
                onConfirm={clear}
                onClose={lambda { clearing = False; }}
            />
                if clearing
                else None
        )}
    </section>;
}

impl ExchangeRow(
    view: ExchangeView,
    live: str | None,
    problem: str,
    busy: bool,
    onRetry: Callable[[], any],
    onOpen: Callable[[Citation], None],
) -> JsxElement {
    def clicked(e: any) {
        chip: any = e.target.closest("[data-cite]");
        if chip is JsNull {
            return;
        }
        for c in view.citations {
            if str(c.number) == chip.dataset.cite {
                onOpen(c);
            }
        }
    }

    stuck = problem or "This answer was interrupted.";

    return <article className="exchange">
        <p className="asked">{view.question}</p>
        {(
            <div className="answered" onClick={clicked}>
                <Markdown components={{"a": AnswerLink}}>{linked_citations(view)}</Markdown>
                {(
                    <p className="cited">
                        <span>From your notes</span>
                        {[
                            <button
                                key={c.number}
                                className="small"
                                onClick={lambda { onOpen(c); }}
                            >{f"{c.number}. {c.title}"}</button>
                            for c in view.citations
                        ]}
                    </p>
                        if view.citations
                        else <p className="cited"><span>No note was cited for this answer</span></p>
                )}
            </div>
                if view.answer != ""
                else (
                    <div className="answered live" aria-live="polite">
                        <Markdown>{live}</Markdown>
                    </div>
                        if live is not None and live != ""
                        else (
                            <Busy label="Reading your notes" />
                                if live is not None
                                else (
                                    <Problem message={stuck} onRetry={onRetry} />
                                        if not busy
                                        else <Problem message={stuck} />
                                )
                        )
                )
        )}
    </article>;
}

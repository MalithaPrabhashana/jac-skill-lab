impl TutorTab(course_id: str, readable: bool, onOpen: Callable[[str], None]) -> JsxElement {
    has turns: list[TurnCard] | None = None;
    has draft: str = "";
    has live: str = "";
    has busy: str = "";
    has problem: str = "";
    has ask_problem: str = "";
    has foot: Ref[any] = Ref(None);

    async def load {
        problem = "";
        try {
            turns = await chat(course_id);
        } except RemoteError as e {
            problem = said(e);
        }
    }

    async def answer(id: str) {
        busy = id;
        live = "";
        written = "";
        ask_problem = "";
        try {
            async for piece in answer_turn(course_id, id) {
                p: Piece = piece;
                if p.kind == PieceKind.TEXT {
                    written += p.text;
                    live = written;
                } elif p.kind == PieceKind.PROBLEM {
                    ask_problem = p.text;
                } elif p.turn is not None {
                    done: TurnCard = p.turn;
                    turns = [done if t.id == done.id else t for t in (turns or [])];
                }
            }
        } except RemoteError as e {
            ask_problem = said(e);
        }
        busy = "";
        live = "";
    }

    async def send(e: any) {
        e.preventDefault();
        await put(draft);
    }

    async def put(text: str) {
        if not text.strip() or busy {
            return;
        }
        busy = "asking";
        ask_problem = "";
        try {
            made: TurnCard = await ask(course_id, text);
            turns = (turns or []) + [made];
            draft = "";
            await answer(made.id);
        } except RemoteError as err {
            ask_problem = said(err);
            busy = "";
        }
    }

    async can with entry {
        await load();
    }

    can with [turns, live, ask_problem] entry {
        if foot.current is not None and (turns or live or ask_problem) {
            foot.current.scrollIntoView({"block": "end"});
        }
    }

    if turns is None {
        return <Problem text={problem} onRetry={load} />
            if problem
            else <Busy label="Opening your chat" />;
    }
    if not readable and not turns {
        return <Empty
            title="Your tutor reads only your notes"
            text="Upload notes in the Notes tab, then ask anything about them here. Every answer shows which note it came from."
        />;
    }
    return <div className="chat">
        <div className="turns" aria-live="polite">
            {<div className="starters">
                <h2>Ask about your notes</h2>
                <p
                    className="hint"
                >Answers come only from what you uploaded, and say which note they used.</p>
                <ul className="chips">
                    {[
                        <li key={s}>
                            <button type="button" className="chip" onClick={lambda { put(s) }}>
                                {s}
                            </button>
                        </li>
                        for s in [
                            "Summarize my notes in five points",
                            "What are the hardest ideas here?",
                            "How do the main concepts connect?",
                        ]
                    ]}
                </ul>
            </div>
                if not turns
                else None}
            {[
                <article key={t.id} className="turn">
                    <p className="asked">{t.question}</p>
                    {
                        if t.answer {
                            <Answer text={t.answer} cites={t.cites} onOpen={onOpen} />
                        } elif busy == t.id and live {
                            <Answer text={live} cites={[]} onOpen={onOpen} />
                        } elif busy == t.id {
                            <Busy label="Looking through your notes" />
                        } else {
                            <Problem
                                text={ask_problem or "This question wasn't answered."}
                                action="Try again"
                                onRetry={lambda { answer(t.id) }}
                            />
                        }
                    }
                </article>
                for t in turns
            ]}
            <div ref={foot} />
        </div>
        {<Problem text={ask_problem} />
            if ask_problem and not busy and not [t for t in turns if not t.answer]
            else None}
        <form className="composer" onSubmit={send}>
            <textarea
                rows={1}
                aria-label="Your question"
                placeholder="Ask about your notes"
                maxLength={2000}
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={lambda (e: any) { e.target.form.requestSubmit() if e.key == "Enter" and not e.shiftKey and not e.nativeEvent.isComposing and not e.preventDefault() else None }}
            />
            <button
                type="submit"
                className="button"
                aria-label="Send"
                disabled={busy != "" or not draft.strip()}
            ><Icon name="send" /></button>
        </form>
    </div>;
}

impl Answer(text: str, cites: list[Cite], onOpen: Callable[[str], None]) -> JsxElement {
    blocks: list[list[str]] = [];
    for line in text.split("\n") {
        bare = line.strip();
        if not bare {
            continue;
        }
        item = bare[:2] in ["- ", "* "];
        if item and blocks and blocks[-1][0] == "ul" {
            blocks[-1].append(bare[2:]);
        } else {
            blocks.append(["ul", bare[2:]] if item else ["p", bare]);
        }
    }
    return <div className="answer">
        {[
            <ul key={i}>
                {[
                    <li key={j}><Rich text={x} cites={cites} onOpen={onOpen} /></li>
                    for (j, x) in enumerate(b[1:])
                ]}
            </ul>
                if b[0] == "ul"
                else <p key={i}><Rich text={b[1]} cites={cites} onOpen={onOpen} /></p>
            for (i, b) in enumerate(blocks)
        ]}
        {<p className="sources">
            <span>From</span>
            {[
                <button
                    key={c.number}
                    type="button"
                    className="chip"
                    onClick={lambda { onOpen(c.note_id); }}
                ><b>{c.number}</b>{c.title}</button>
                for c in cites
            ]}
        </p>
            if cites
            else None}
    </div>;
}

impl Rich(text: str, cites: list[Cite], onOpen: Callable[[str], None]) -> JsxElement {
    by_number = {f"[{c.number}]": c for c in cites};
    parts = spans(text);

    return <>
        {[
            <b key={i}>{p[2:len(p) - 2]}</b>
                if p.startswith("**") and len(p) > 4
                else (
                    <button
                        key={i}
                        type="button"
                        className="cite"
                        title={by_number[p].title}
                        aria-label={f"Source: {by_number[p].title}"}
                        onClick={lambda { onOpen(by_number[p].note_id); }}
                    >{by_number[p].number}</button>
                        if p in by_number
                        else <span key={i}>{p}</span>
                )
            for (i, p) in enumerate(parts)
        ]}
    </>;
}

impl TutorTab(course: str) -> JsxElement {
    has turns: list[TurnView] | None = None;
    has ready: bool = True;
    has draft: str = "";
    has busy: bool = False;
    has error: str = "";
    has trouble: str = "";
    has opened: str = "";
    has timer: Ref[any] = Ref(None);
    has foot: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            notes: list[NoteView] = await list_notes(course);
            ready = len([n for n in notes if n.chars > 0]) > 0;
            turns = await list_turns(course);
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with [course] entry {
        await load();
    }

    can with [turns, busy] entry {
        if turns is not None
            and not busy
            and len([t for t in turns if t.state == TurnState.WRITING]) > 0
        {
            timer.current = setTimeout(lambda { asyncio.create_task(load()); }, 1500);
        }
    }

    can with [turns, busy] exit {
        clearTimeout(timer.current);
    }

    can with [turns] entry {
        if foot.current is not None and turns is not None and len(turns) > 0 {
            foot.current.scrollIntoView({"block": "nearest"});
        }
    }

    async def ask(question: str, again: str) {
        if busy or question.strip() == "" {
            return;
        }
        busy = True;
        trouble = "";
        before = [t for t in turns or [] if t.id != again];
        live: TurnView | None = None;
        answer = "";
        try {
            async for p in ask_tutor(course, question.strip(), again) {
                piece: TutorPiece = p;
                if piece.turn is not None {
                    live = piece.turn;
                    draft = "";
                    turns = before + [piece.turn];
                } elif live is not None {
                    answer = answer + piece.text;
                    turns = before + [
                        TurnView(
                            id=live.id,
                            question=live.question,
                            answer=answer,
                            cites=[],
                            covered=True,
                            state=TurnState.WRITING,
                            error="",
                            created=live.created,
                        ),
                    ];
                }
            }
        } except RemoteError as e {
            if live is None {
                trouble = said(e);
            } else {
                turns = before + [
                    TurnView(
                        id=live.id,
                        question=live.question,
                        answer=answer,
                        cites=[],
                        covered=True,
                        state=TurnState.FAILED,
                        error=said(e),
                        created=live.created,
                    ),
                ];
            }
        } finally {
            busy = False;
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        await ask(draft, "");
    }

    if turns is None {
        return <Problem text={error} again={load} />
            if error != ""
            else <Spinner label="Opening the chat" />;
    }
    if not ready and len(turns) == 0 {
        return <Empty
            title="Your tutor reads your notes first"
            text="Upload a note, then ask anything about it. Answers come only from what you uploaded."
        ><Link className="btn primary" to={f"/course/{course}/notes"}>Go to notes</Link></Empty>;
    }
    return <div className="chat">
        <div className="turns" aria-live="polite" aria-busy={busy}>
            {<Empty
                title="Ask about your notes"
                text="Try “Explain the hardest idea in simple words” or “How do these two concepts connect?” Every answer says which note it came from."
            />
                if len(turns) == 0
                else None}
            {[
                <TurnBlock
                    key={t.id}
                    turn={t}
                    on_note={lambda (id: str) { opened = id; }}
                    on_retry={lambda { ask(t.question, t.id) }}
                />
                for t in turns
            ]}
            <div ref={foot} className="chat-foot" />
        </div>
        <form className="composer card" onSubmit={submit}>
            {<Problem text={trouble} again={lambda { ask(draft, "") }} />
                if trouble != ""
                else None}
            <div className="row nowrap">
                <textarea
                    rows={1}
                    aria-label="Your question"
                    placeholder="Ask a question about your notes"
                    maxLength={2000}
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={lambda (e: any) {
                        if e.key == "Enter" and not e.shiftKey and not e.nativeEvent.isComposing {
                            e.preventDefault();
                            e.currentTarget.form.requestSubmit();
                        }
                    }}
                />
                <button
                    className="btn primary"
                    type="submit"
                    aria-label="Send"
                    disabled={busy or draft.strip() == ""}
                ><Icon name="send" /></button>
            </div>
        </form>
        {<NoteDialog course={course} id={opened} on_close={lambda { opened = ""; }} />
            if opened != ""
            else None}
    </div>;
}

impl TurnBlock(turn: TurnView, on_note: Callable[[str], None], on_retry: any) -> JsxElement {
    waiting = turn.state == TurnState.WRITING;
    return <article className="turn">
        <p className="asked">{turn.question}</p>
        <div className="answer">
            {<p className="notice">Not in your notes</p>
                if not turn.covered and turn.state == TurnState.DONE
                else None}
            {<Spinner label="Reading your notes" /> if waiting and turn.answer == "" else None}
            <Rich text={turn.answer} cites={turn.cites} on_note={on_note} />
            {<div className="sources">
                <span className="hint">From</span>
                {[
                    <button key={c.number} className="chip" onClick={lambda { on_note(c.id); }}>
                        <b>{c.number}</b>
                        {c.title}
                    </button>
                    for c in turn.cites
                ]}
            </div>
                if len(turn.cites) > 0
                else None}
            {<Problem text={turn.error} again={on_retry} />
                if turn.state == TurnState.FAILED
                else None}
        </div>
    </article>;
}

impl Rich(text: str, cites: list[CiteView], on_note: Callable[[str], None]) -> JsxElement {
    blocks = blocks_of(text);
    return <>
        {[
            <ul key={n} className="bullets">
                {[
                    <li key={i}><Inline text={line} cites={cites} on_note={on_note} /></li>
                    for (i, line) in enumerate(b.lines)
                ]}
            </ul>
                if b.bullets
                else <p key={n}>
                    <Inline text={" ".join(b.lines)} cites={cites} on_note={on_note} />
                </p>
            for (n, b) in enumerate(blocks)
        ]}
    </>;
}

impl blocks_of(text: str) -> list[Block] {
    made: list[Block] = [];
    fresh = True;
    for raw in text.split("\n") {
        line = raw.strip();
        if line == "" {
            fresh = True;
            continue;
        }
        bullet = line.startswith("- ") or line.startswith("* ") or line.startswith("• ");
        words = line[2:].strip() if bullet else line;
        if len(made) > 0 and made[-1].bullets == bullet and (bullet or not fresh) {
            made[-1].lines.append(words);
        } else {
            made.append(Block(bullets=bullet, lines=[words]));
        }
        fresh = False;
    }
    return made;
}

impl spans_of(text: str) -> list[Span] {
    made: list[Span] = [];
    for (i, part) in enumerate(text.split("**")) {
        bold = i % 2 == 1;
        left = part;
        while "[" in left {
            (before, _, after) = left.partition("[");
            (inside, closed, rest) = after.partition("]");
            numbers = [x.strip() for x in inside.split(",")];
            if closed == "" or not all([x.isdigit() for x in numbers]) {
                made.append(Span(text=before + "[", bold=bold));
                left = after;
                continue;
            }
            made.append(Span(text=before, bold=bold));
            for x in numbers {
                made.append(Span(text=x, cite=int(x)));
            }
            left = rest;
        }
        made.append(Span(text=left, bold=bold));
    }
    return [s for s in made if s.text != ""];
}

impl Inline(text: str, cites: list[CiteView], on_note: Callable[[str], None]) -> JsxElement {
    by_number = {c.number: c for c in cites};
    return <>
        {[
            (
                <button
                    key={n}
                    className="cite"
                    title={by_number[s.cite].title}
                    aria-label={f"Source: {by_number[s.cite].title}"}
                    onClick={lambda { on_note(by_number[s.cite].id); }}
                >{s.text}</button>
                    if s.cite in by_number
                    else <span key={n} className="cite">{s.text}</span>
            )
                if s.cite > 0
                else (
                    <strong key={n}>{s.text}</strong> if s.bold else <span key={n}>{s.text}</span>
                )
            for (n, s) in enumerate(spans_of(text))
        ]}
    </>;
}

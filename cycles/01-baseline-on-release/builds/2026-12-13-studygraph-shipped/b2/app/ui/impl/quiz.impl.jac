impl QuizTab(course: str) -> JsxElement {
    has home: QuizHome | None = None;
    has quiz: QuizView | None = None;
    has error: str = "";
    has trouble: str = "";
    has writing: bool = False;
    has ahead: bool = False;

    async def load {
        error = "";
        try {
            home = await quiz_home(course, tz());
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with [course] entry {
        await load();
    }

    async def begin(early: bool) {
        writing = True;
        trouble = "";
        ahead = early;
        try {
            quiz = await start_quiz(course, tz(), early);
        } except RemoteError as e {
            trouble = said(e);
        } finally {
            writing = False;
        }
    }

    async def discard(id: str) {
        if not window.confirm(
            "Discard this quiz? Answers you already gave still count toward mastery."
        ) {
            return;
        }
        try {
            await drop_quiz(course, id);
        } except RemoteError as e {
            trouble = said(e);
        }
        await load();
    }

    async def review(id: str) {
        trouble = "";
        try {
            quiz = await open_quiz(course, id);
        } except RemoteError as e {
            trouble = said(e);
        }
    }

    async def leave {
        quiz = None;
        courses_changed();
        await load();
    }

    if writing {
        return <div className="empty">
            <Spinner label="Writing questions from your notes" />
            <p>This usually takes a few seconds.</p>
        </div>;
    }
    if quiz is not None {
        return <QuizRun key={quiz.id} course={course} first={quiz} on_leave={leave} />;
    }
    if home is None {
        return <Problem text={error} again={load} />
            if error != ""
            else <Spinner label="Checking what is due" />;
    }
    if home.total == 0 {
        return <Empty
            title="Nothing to quiz you on yet"
            text="Upload a note first. Every question is written from your own notes."
        ><Link className="btn primary" to={f"/course/{course}/notes"}>Go to notes</Link></Empty>;
    }
    active = home.active;
    return <div className="stack">
        {<Problem text={trouble} again={lambda { begin(ahead) }} /> if trouble != "" else None}
        {<section className="card pad start">
            <div>
                <h2>You have a quiz in progress</h2>
                <p className="hint">
                    {f"{len([x for x in active.questions if x.answered])} of "
                        f"{len(active.questions)} questions answered"}
                </p>
            </div>
            <div className="row">
                <button
                    className="btn primary"
                    onClick={lambda { quiz = active; }}
                >Continue quiz</button>
                <button className="btn" onClick={lambda { discard(active.id) }}>Discard</button>
            </div>
        </section>
            if active is not None
            else (
                <section className="card pad start">
                    <div>
                        <h2>{f"{home.due} of {home.total} concepts due for review"}</h2>
                        <p className="hint">
                            {f"The next quiz takes the {min(home.due, 10)} weakest of them, with "
                                f"multiple-choice and short-answer questions."
                                if home.due > 1
                                else "One question, on the concept that needs it most."}
                        </p>
                    </div>
                    <button
                        className="btn primary"
                        onClick={lambda { begin(False) }}
                    >Start quiz</button>
                </section>
                    if home.due > 0
                    else <section className="card pad start">
                        <div>
                            <h2>You're all caught up</h2>
                            <p className="hint">
                                {f"Your next review is on {day_text(home.next_due)}. You can "
                                    f"practice early on your weakest concepts."}
                            </p>
                        </div>
                        <button
                            className="btn"
                            onClick={lambda { begin(True) }}
                        >Practice early</button>
                    </section>
            )}
        <h2>Past quizzes</h2>
        {<p className="hint">Finished quizzes show up here with every answer.</p>
            if len(home.past) == 0
            else None}
        <ul className="past">
            {[
                <li key={p.id}>
                    <button className="card past-row" onClick={lambda { review(p.id) }}>
                        <span>{day_text(p.created)}</span>
                        <span className="hint">
                            {f"{p.count} {'question' if p.count == 1 else 'questions'}"}
                        </span>
                        <strong className={"tag " + band_of(p.score).name}>
                            {percent(p.score)}
                        </strong>
                    </button>
                </li>
                for p in home.past
            ]}
        </ul>
    </div>;
}

impl QuizRun(
    course: str, first: QuizView, on_leave: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    has quiz: QuizView = first;
    has at: int = ([n for (n, x) in enumerate(first.questions) if not x.answered] + [0])[0];
    has given: str = "";
    has busy: bool = False;
    has error: str = "";
    has results: bool = first.finished;

    async def send(text: str) {
        busy = True;
        error = "";
        given = text;
        try {
            quiz = await answer_question(course, quiz.id, at, text);
        } except RemoteError as e {
            error = said(e);
        } finally {
            busy = False;
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        await send(given);
    }

    def forward {
        left = [n for (n, x) in enumerate(quiz.questions) if not x.answered];
        given = "";
        if len(left) == 0 {
            results = True;
            window.scrollTo(0, 0);
        } else {
            at = left[0];
        }
    }

    if results {
        return <Results course={course} quiz={quiz} on_leave={on_leave} />;
    }
    x = quiz.questions[at];
    done = len([y for y in quiz.questions if y.answered]);
    return <section className="quiz stack">
        <div className="row between">
            <span className="hint">{f"Question {at + 1} of {len(quiz.questions)}"}</span>
            <button className="btn small" onClick={on_leave}>Save and leave</button>
        </div>
        <div
            className="progress"
            role="progressbar"
            aria-label="Quiz progress"
            aria-valuemin={0}
            aria-valuemax={len(quiz.questions)}
            aria-valuenow={done}
        ><span style={{"width": percent(done / len(quiz.questions))}} /></div>
        <div className="card pad stack">
            <p className="hint">{x.name}</p>
            <h2 className="prompt">{x.prompt}</h2>
            {<div className="choices">
                {[
                    <button
                        key={c}
                        disabled={x.answered or busy}
                        className={"choice" + (" right" if x.answered and c == x.answer else "") + (" wrong" if x.answered and c == x.given and c != x.answer else "")}
                        onClick={lambda { send(c) }}
                    >
                        <span>{c}</span>
                        {<Icon name={"check" if c == x.answer else "close"} />
                            if x.answered and c in [x.answer, x.given]
                            else None}
                    </button>
                    for c in x.choices
                ]}
            </div>
                if x.kind == QuestionKind.CHOICE
                else None}
            {<form className="stack" onSubmit={submit}>
                <label>Your answer<textarea
                        rows={4}
                        value={given}
                        maxLength={4000}
                        disabled={busy}
                        placeholder="One to three sentences"
                        onInput={lambda (e: any) { given = e.target.value; }}
                    /></label>
                <div className="row">
                    <button
                        className="btn primary"
                        type="submit"
                        disabled={busy or given.strip() == ""}
                    >{"Grading…" if busy else "Check answer"}</button>
                </div>
            </form>
                if x.kind == QuestionKind.SHORT and not x.answered
                else None}
            {<Problem text={error} again={lambda { send(given) }} /> if error != "" else None}
            {<button
                className="link skip"
                disabled={busy}
                onClick={lambda { send("") }}
            >I don't know this one</button>
                if not x.answered
                else None}
            {<Verdict x={x} /> if x.answered else None}
            {<div className="row end">
                <button className="btn primary" autoFocus onClick={forward}>
                    {"See results" if done == len(quiz.questions) else "Next question"}
                </button>
            </div>
                if x.answered
                else None}
        </div>
    </section>;
}

impl Verdict(x: QuestionView) -> JsxElement {
    return <div className="verdict" role="status">
        <p><strong className={"tag " + band_of(x.score).name}>{f"Score {x.score:.2f}"}</strong></p>
        {<p><span className="hint">You wrote: </span>{x.given}</p>
            if x.kind == QuestionKind.SHORT and x.given != ""
            else None}
        <p>{x.feedback}</p>
        {<p><span className="hint">Full answer: </span>{x.answer}</p>
            if x.kind == QuestionKind.SHORT or x.score < 1.0
            else None}
    </div>;
}

impl Results(
    course: str, quiz: QuizView, on_leave: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    return <div className="stack">
        <section className="card pad result">
            <p className={"big " + band_of(quiz.score).name}>{percent(quiz.score)}</p>
            <div>
                <h2>{"Quiz complete"}</h2>
                <p className="hint">
                    {f"{len([x for x in quiz.questions if x.score >= 0.8])} of "
                        f"{len(quiz.questions)} answered well on {day_text(quiz.created)}"}
                </p>
            </div>
            <button className="btn primary" onClick={on_leave}>Done</button>
        </section>
        <section className="stack tight">
            <h2>Review next</h2>
            {<p className="hint">Nothing needs another look right away. Nice work.</p>
                if len(quiz.next_up) == 0
                else None}
            <ul className="stack tight">
                {[
                    <li key={k.id} className="card pad">
                        <div className="row between">
                            <strong>{k.name}</strong>
                            <span className={"tag " + k.band.name}>{percent(k.mastery)}</span>
                        </div>
                        <p>{k.definition}</p>
                        <p className="hint">{f"In {', '.join([s.title for s in k.sources])}"}</p>
                    </li>
                    for k in quiz.next_up
                ]}
            </ul>
        </section>
        <section className="stack tight">
            <h2>Every answer</h2>
            <ul className="stack tight">
                {[
                    <li key={n} className="card pad stack tight">
                        <p className="hint">{x.name}</p>
                        <strong>{x.prompt}</strong>
                        {<p><span className="hint">You chose: </span>{x.given or "nothing"}</p>
                            if x.kind == QuestionKind.CHOICE
                            else None}
                        <Verdict x={x} />
                    </li>
                    for (n, x) in enumerate(quiz.questions)
                ]}
            </ul>
        </section>
    </div>;
}

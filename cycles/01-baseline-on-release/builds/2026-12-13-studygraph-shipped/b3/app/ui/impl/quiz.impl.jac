impl QuizTab(
    course_id: str, version: int, onChange: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    has desk: QuizDesk | None = None;
    has quiz: QuizCard | None = None;
    has at: int = 0;
    has problem: str = "";
    has starting: str = "";
    has start_problem: str = "";
    has last_ahead: bool = False;

    async def load {
        problem = "";
        try {
            desk = await quiz_desk(course_id);
        } except RemoteError as e {
            problem = said(e);
        }
    }

    def show(card: QuizCard) {
        open = [i for (i, q) in enumerate(card.questions) if not q.answered];
        at = open[0] if open else len(card.questions);
        quiz = card;
    }

    async def start(ahead: bool) {
        last_ahead = ahead;
        starting = "Writing questions from your notes";
        start_problem = "";
        try {
            got: QuizReply = await start_quiz(course_id, ahead);
            start_problem = got.problem;
            if got.quiz is not None {
                show(got.quiz);
            }
        } except RemoteError as e {
            start_problem = said(e);
        }
        starting = "";
    }

    async def look(id: str) {
        start_problem = "";
        try {
            show(await see_quiz(course_id, id));
        } except RemoteError as e {
            start_problem = said(e);
        }
    }

    async def leave {
        quiz = None;
        await load();
        await onChange();
    }

    async def finish {
        if quiz is None {
            return;
        }
        try {
            got: QuizReply = await end_quiz(course_id, quiz.id);
            await onChange();
            if got.quiz is not None {
                show(got.quiz);
                at = len(got.quiz.questions);
            } else {
                await leave();
            }
        } except RemoteError as e {
            start_problem = said(e);
        }
    }

    def advance {
        if quiz is not None {
            show(quiz);
        }
    }

    async can with [version] entry {
        await load();
    }

    if quiz is not None {
        if at < len(quiz.questions) {
            return <Asking
                key={quiz.questions[at].id}
                course_id={course_id}
                quiz={quiz}
                at={at}
                onNext={advance}
                onEnd={finish}
                onGraded={lambda (card: QuizCard) { quiz = card; }}
                onSaved={onChange}
            />;
        }
        return <Results quiz={quiz} course_id={course_id} onDone={leave} />;
    }
    if desk is None {
        return <Problem text={problem} onRetry={load} />
            if problem
            else <Busy label="Checking what's due" />;
    }
    if desk.concepts == 0 {
        return <Empty
            title="Nothing to quiz you on yet"
            text="Upload notes in the Notes tab first. Questions are written only from what your notes say."
        />;
    }
    return <div className="stack">
        <section className="card quiz-start">
            {
                if desk.current is not None {
                    <h2>You have a quiz in progress</h2>
                    <p>
                        {f"{len([q for q in desk.current.questions if q.answered])} of "
                            f"{len(desk.current.questions)} answered."}
                    </p>
                } elif desk.due > 0 {
                    <h2>{f"{plural(desk.due, 'concept')} due for review"}</h2>
                    <p>
                        {f"The next quiz covers {min(10, desk.due)}, weakest first, with "
                            f"multiple-choice and short-answer questions."}
                    </p>
                } else {
                    <h2>Nothing is due right now</h2>
                    <p>
                        {f"The next review is {when_due(desk.next_due).lower()}. You can practice "
                            f"early if you like."}
                    </p>
                }
            }
            <div className="actions">
                {
                    if desk.current is not None {
                        <button
                            type="button"
                            className="button"
                            onClick={lambda { start(False) }}
                        >Continue quiz</button>
                    } elif desk.due > 0 {
                        <button
                            type="button"
                            className="button"
                            disabled={starting != ""}
                            onClick={lambda { start(False) }}
                        >Start quiz</button>
                    } else {
                        <button
                            type="button"
                            className="button"
                            disabled={starting != ""}
                            onClick={lambda { start(True) }}
                        >Practice early</button>
                    }
                }
            </div>
            {<Busy label={starting} /> if starting else None}
            {<Problem text={start_problem} onRetry={lambda { start(last_ahead) }} />
                if start_problem
                else None}
        </section>
        {<section>
            <h2>Past quizzes</h2>
            <ul className="rows">
                {[
                    <li key={q.id} className="row">
                        <Ring mastery={q.score} size={24} />
                        <div className="row-main">
                            <button
                                type="button"
                                className="row-title"
                                onClick={lambda { look(q.id) }}
                            >{f"{percent(q.score)} on {date_of(q.finished)}"}</button>
                            <p className="hint">{plural(q.questions, "question")}</p>
                        </div>
                    </li>
                    for q in desk.past
                ]}
            </ul>
        </section>
            if desk.past
            else None}
    </div>;
}

impl Asking(
    course_id: str,
    quiz: QuizCard,
    at: int,
    onGraded: Callable[[QuizCard], None],
    onNext: Callable[[], None],
    onEnd: Callable[[], Coroutine[any, any, None]],
    onSaved: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    has choice: int = -1;
    has reply: str = "";
    has busy: bool = False;
    has problem: str = "";
    q = quiz.questions[at];

    async def send {
        busy = True;
        problem = "";
        try {
            got: QuizReply = await answer_question(course_id, quiz.id, q.id, choice, reply);
            problem = got.problem;
            if got.quiz is not None {
                onGraded(got.quiz);
                await onSaved();
            }
        } except RemoteError as e {
            problem = said(e);
        }
        busy = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await send();
    }

    return <section className="card question">
        <header className="split">
            <span className="hint">{f"Question {at + 1} of {len(quiz.questions)}"}</span>
            <button type="button" className="link" onClick={onEnd}>End quiz</button>
        </header>
        <div className="steps" aria-hidden="true">
            {[
                <i
                    key={x.id}
                    className={(band_class(x.score) if x.answered else "") + (" now" if i == at else "")}
                />
                for (i, x) in enumerate(quiz.questions)
            ]}
        </div>
        <h2>{q.prompt}</h2>
        {
            if q.answered {
                <Marked q={q} />
                <div className="actions">
                    <button type="button" className="button" autoFocus onClick={onNext}>
                        {"See results" if quiz.finished else "Next question"}
                    </button>
                </div>
            } else {
                <form className="stack" onSubmit={submit}>
                    {
                        if q.kind == QuestionKind.CHOICE {
                            <fieldset disabled={busy}>
                                <legend className="sr">Choose one answer</legend>
                                {[
                                    <label
                                        key={i}
                                        className={"option on" if choice == i else "option"}
                                    >
                                        <input
                                            type="radio"
                                            name="choice"
                                            checked={choice == i}
                                            onChange={lambda { choice = i; }}
                                        />
                                        {text}
                                    </label>
                                    for (i, text) in enumerate(q.options)
                                ]}
                            </fieldset>
                        } else {
                            <label>Your answer<textarea
                                    rows={4}
                                    maxLength={4000}
                                    disabled={busy}
                                    value={reply}
                                    placeholder="One to three sentences, in your own words"
                                    onInput={lambda (e: any) { reply = e.target.value; }}
                                /></label>
                        }
                    }
                    {<Problem text={problem} onRetry={send} /> if problem else None}
                    <div className="actions">
                        <button
                            type="submit"
                            className="button"
                            disabled={busy or (choice < 0 if q.kind == QuestionKind.CHOICE else not reply.strip())}
                        >Check answer</button>
                        {<button
                            type="button"
                            className="button plain"
                            disabled={busy}
                            onClick={send}
                        >I don't know</button>
                            if q.kind == QuestionKind.SHORT and not reply.strip()
                            else None}
                    </div>
                    {<Busy label="Marking your answer" />
                        if busy and q.kind == QuestionKind.SHORT
                        else None}
                </form>
            }
        }
    </section>;
}

impl Marked(q: QuestionCard) -> JsxElement {
    return <div className="stack" role="status">
        {
            if q.kind == QuestionKind.CHOICE {
                <ul className="marked-options">
                    {[
                        <li
                            key={i}
                            className={"option right" if i == q.correct else ("option wrong" if i == q.choice else "option")}
                        >
                            {<Icon name={"check" if i == q.correct else "close"} />
                                if i == q.correct or i == q.choice
                                else None}
                            <span>{text}{<b>{" Your answer"}</b> if i == q.choice else None}</span>
                        </li>
                        for (i, text) in enumerate(q.options)
                    ]}
                </ul>
                <p><b>{"Right. " if q.score >= 1 else "Not quite. "}</b>{q.expected}</p>
            } else {
                <p className="score">
                    <Ring mastery={q.score} size={30} />
                    <b>{f"Score {q.score} out of 1"}</b>
                </p>
                <dl>
                    {<><dt>Your answer</dt><dd>{q.reply}</dd></> if q.reply else None}
                    {<><dt>What was right</dt><dd>{q.went_right}</dd></> if q.went_right else None}
                    {<><dt>What was missing</dt><dd>{q.went_missing}</dd></>
                        if q.went_missing
                        else None}
                    <dt>Model answer</dt>
                    <dd>{q.expected}</dd>
                </dl>
            }
        }
    </div>;
}

impl Results(
    quiz: QuizCard, course_id: str, onDone: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    good = len([q for q in quiz.questions if q.score >= 0.6]);

    return <div className="stack">
        <section className="card results">
            <Ring mastery={quiz.score} size={88} />
            <div>
                <h2>{f"{percent(quiz.score)} on this quiz"}</h2>
                <p>
                    {f"You passed {good} of {plural(len(quiz.questions), 'question')}. Every "
                        f"answer has updated that concept's mastery and next review."}
                </p>
                <div className="actions">
                    <button type="button" className="button" onClick={onDone}>Done</button>
                </div>
            </div>
        </section>
        <section>
            <h2>Review next</h2>
            {<p className="hint">Nothing from this quiz needs extra review. Nicely done.</p>
                if not quiz.review_next
                else None}
            <ul className="rows">
                {[
                    <li key={c.id} className="row">
                        <Ring mastery={c.mastery} size={24} />
                        <div className="row-main">
                            <p><b>{c.name}</b></p>
                            <p className="hint">{c.definition}</p>
                        </div>
                        <span className="hint">{when_due(c.due)}</span>
                    </li>
                    for c in quiz.review_next
                ]}
            </ul>
            {<p><Link to={f"/course/{course_id}/tutor"}>Ask the tutor about these</Link></p>
                if quiz.review_next
                else None}
        </section>
        <section>
            <h2>Your answers</h2>
            {[
                <details key={q.id} className="card">
                    <summary><Ring mastery={q.score} />{q.prompt}</summary>
                    <Marked q={q} />
                </details>
                for q in quiz.questions
            ]}
        </section>
    </div>;
}

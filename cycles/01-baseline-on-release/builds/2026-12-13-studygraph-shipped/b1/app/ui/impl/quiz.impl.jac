impl QuizTab(course_id: str) -> JsxElement {
    has home: QuizHome | None = None;
    has quiz: QuizView | None = None;
    has problem: str = "";
    has starting: bool = False;
    has ahead: bool = False;

    async def load {
        problem = "";
        quiz = None;
        try {
            fresh: QuizHome = await quiz_home(course_id);
            home = fresh;
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async def start(early: bool) {
        ahead = early;
        problem = "";
        starting = True;
        try {
            made: QuizView = await start_quiz(course_id, early);
            quiz = made;
        } except RemoteError as e {
            problem = told(e);
        }
        starting = False;
    }

    async def look(id: str) {
        problem = "";
        try {
            opened: QuizView = await open_quiz(course_id, id);
            quiz = opened;
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async can with entry {
        await load();
    }

    if quiz is not None and quiz.finished > 0.0 {
        return <QuizResults course_id={course_id} quiz={quiz} onDone={load} />;
    }
    if quiz is not None {
        return <QuizPlay
            course_id={course_id}
            quiz={quiz}
            onFinished={lambda (q: QuizView) {
                quiz = q;
                courses_changed();
            }}
            onLeft={load}
        />;
    }
    if starting {
        return <section className="tab-body">
            <div className="card quiz-start">
                <h2>Writing your quiz</h2>
                <Busy
                    label="Picking your weakest concepts and writing questions from your notes. This takes about 10 seconds."
                />
            </div>
        </section>;
    }
    if home is None {
        return <section className="tab-body">
            {<Problem message={problem} onRetry={load} />
                if problem != ""
                else <Busy label="Checking what's due" />}
        </section>;
    }
    if home.concepts == 0 {
        return <section className="tab-body">
            <Empty
                icon="quiz"
                title="Nothing to quiz yet"
                text="Quizzes are written from the concepts in your notes. Upload some notes first."
            ><Link className="button" to={f"/course/{course_id}/notes"}>Upload notes</Link></Empty>
        </section>;
    }
    size = min(10, home.due);
    again = min(10, home.concepts);
    current = home.current;

    return <section className="tab-body">
        <div className="card quiz-start">
            {(
                <>
                    <h2>You have a quiz in progress</h2>
                    <p>
                        {f"{len([q for q in current.questions if q.answered])} of "
                            f"{len(current.questions)} questions answered."}
                    </p>
                    <div className="actions">
                        <button
                            className="primary"
                            onClick={lambda { quiz = current; }}
                        >Continue quiz</button>
                    </div>
                </>
                    if current is not None
                    else (
                        <>
                            <h2>{count(home.due, "concept is", "concepts are")} due for review</h2>
                            <p>
                                {f"This quiz asks {count(size, 'question', 'questions')}, starting "
                                    f"with your weakest concepts."}
                            </p>
                            <div className="actions">
                                <button
                                    className="primary"
                                    onClick={lambda { start(False) }}
                                >Start quiz</button>
                            </div>
                        </>
                            if home.due > 0
                            else <>
                                <h2>You're up to date</h2>
                                <p>
                                    {f"Nothing is due until {day(home.next_due)}. Reviewing on "
                                        f"schedule helps it stick, but you can practice your "
                                        f"weakest concepts now."}
                                </p>
                                <div className="actions">
                                    <button onClick={lambda { start(True) }}>
                                        {f"Practice {count(again, 'concept', 'concepts')} anyway"}
                                    </button>
                                </div>
                            </>
                    )
            )}
            {<Problem message={problem} onRetry={lambda { start(ahead) }} />
                if problem != ""
                else None}
        </div>
        {<h2>Past quizzes</h2> if home.past else None}
        <ul className="past">
            {[
                <li key={p.id}>
                    <button onClick={lambda { look(p.id) }}>
                        <span>{day(p.finished)}</span>
                        <span className="hint">{count(p.questions, "question", "questions")}</span>
                        <strong className={"score " + level_class(p.score)}>
                            {percent(p.score)}
                        </strong>
                    </button>
                </li>
                for p in home.past
            ]}
        </ul>
    </section>;
}

impl first_open(quiz: QuizView) -> int {
    for (i, q) in enumerate(quiz.questions) {
        if not q.answered {
            return i;
        }
    }
    return 0;
}

impl QuizPlay(
    course_id: str,
    quiz: QuizView,
    onFinished: Callable[[QuizView], None],
    onLeft: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    has now: QuizView = quiz;
    has at: int = first_open(quiz);
    has given: str = quiz.questions[first_open(quiz)].given;
    has checking: bool = False;
    has problem: str = "";
    has retrying: str = "";

    question = now.questions[at];
    total = len(now.questions);
    last = now.finished > 0.0;

    async def check(answer: str) {
        retrying = answer;
        checking = True;
        problem = "";
        try {
            marked: QuizView = await answer_question(course_id, now.id, question.id, answer);
            now = marked;
        } except RemoteError as e {
            problem = told(e);
        }
        checking = False;
    }

    def submit(e: any) {
        e.preventDefault();
        asyncio.create_task(check(given));
    }

    def onward {
        if last {
            onFinished(now);
            return;
        }
        next_at = first_open(now);
        at = next_at;
        given = now.questions[next_at].given;
        problem = "";
    }

    async def stop {
        problem = "";
        try {
            ended: QuizView | None = await end_quiz(course_id, now.id);
            if ended is None {
                await onLeft();
            } else {
                onFinished(ended);
            }
        } except RemoteError as e {
            problem = told(e);
        }
    }

    return <section className="tab-body quiz">
        <div className="quiz-head">
            <progress
                value={len([q for q in now.questions if q.answered])}
                max={total}
                aria-label="Quiz progress"
            />
            <span>{f"Question {at + 1} of {total}"}</span>
            <button className="quiet small" onClick={stop} disabled={checking}>End quiz</button>
        </div>
        <form className="card question" key={question.id} onSubmit={submit}>
            <p className="hint">{question.concept}</p>
            <h2>{question.prompt}</h2>
            {(
                <fieldset className="choices" disabled={question.answered or checking}>
                    <legend className="hidden">Choices</legend>
                    {[
                        <label
                            key={c}
                            className={"choice" + (" right" if question.answered and c == question.answer else "") + (" wrong" if question.answered and c == question.given and c != question.answer else "")}
                        >
                            <input
                                type="radio"
                                name="choice"
                                checked={given == c}
                                onChange={lambda { given = c; }}
                            />
                            <span>{c}</span>
                            {<em>Right answer</em>
                                if question.answered and c == question.answer
                                else None}
                            {<em>Your answer</em>
                                if question.answered
                                    and c == question.given
                                    and c != question.answer
                                else None}
                        </label>
                        for c in question.choices
                    ]}
                </fieldset>
                    if question.choices
                    else <label>Your answer<textarea
                            rows={4}
                            value={given}
                            readOnly={question.answered or checking}
                            maxLength={4000}
                            placeholder="A sentence or two in your own words"
                            onInput={lambda (e: any) { given = e.target.value; }}
                        /></label>
            )}
            {<Problem message={problem} onRetry={lambda { check(retrying) }} />
                if problem != ""
                else None}
            {(
                <>
                    <Feedback question={question} />
                    <div className="actions">
                        <button type="button" className="primary" onClick={onward} autoFocus>
                            {"See results" if last else "Next question"}
                        </button>
                    </div>
                </>
                    if question.answered
                    else (
                        <Busy label="Grading your answer" />
                            if checking
                            else <div className="actions">
                                <button
                                    type="submit"
                                    className="primary"
                                    disabled={given.strip() == ""}
                                >Check answer</button>
                                <button
                                    type="button"
                                    className="quiet"
                                    onClick={lambda { check("") }}
                                >I don't know</button>
                            </div>
                    )
            )}
        </form>
    </section>;
}

impl Feedback(question: QuestionView) -> JsxElement {
    word = "Right"
        if question.score >= 0.8
        else "Partly right" if question.score >= 0.5 else "Not quite";

    return <div className={"feedback " + level_class(question.score)} role="status">
        <strong>{f"{word} · {percent(question.score)}"}</strong>
        {<p>{question.right}</p> if question.right != "" else None}
        {<p>{question.missing}</p> if question.missing != "" else None}
        {<p><b>A full answer:</b> {question.answer}</p>
            if not question.choices and question.score < 1.0
            else None}
    </div>;
}

impl QuizResults(
    course_id: str, quiz: QuizView, onDone: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    good = len([q for q in quiz.questions if q.score >= 0.8]);

    return <section className="tab-body">
        <div className="card results">
            <p className="hint">{day(quiz.finished)}</p>
            <strong className={"total score " + level_class(quiz.score)}>
                {percent(quiz.score)}
            </strong>
            <p>
                {f"You answered {good} of {count(len(quiz.questions), 'question', 'questions')} "
                    f"well."}
            </p>
            <div className="actions">
                <button className="primary" onClick={onDone}>Back to quizzes</button>
                <Link className="button" to={f"/course/{course_id}/map"}>See your concept map</Link>
            </div>
        </div>
        <h2>Review next</h2>
        {(
            <ul className="review">
                {[
                    <li key={r.name} className="card">
                        <div>
                            <strong>{r.name}</strong>
                            <span className="hint">{due_word(r.due)}</span>
                        </div>
                        <MasteryBar mastery={r.mastery} label={f"Mastery of {r.name}"} />
                    </li>
                    for r in quiz.review_next
                ]}
            </ul>
                if quiz.review_next
                else <p
                    className="hint"
                >Every concept in this quiz is strong. They'll come back when they're due.</p>
        )}
        <h2>Your answers</h2>
        {[
            <details key={q.id} className="card answer">
                <summary>
                    <span>{q.prompt}</span>
                    <strong className={"score " + level_class(q.score)}>{percent(q.score)}</strong>
                </summary>
                <p><b>You said:</b> {q.given or "Nothing"}</p>
                {<p><b>Answer:</b> {q.answer}</p> if q.choices else None}
                <Feedback question={q} />
            </details>
            for q in quiz.questions
        ]}
    </section>;
}

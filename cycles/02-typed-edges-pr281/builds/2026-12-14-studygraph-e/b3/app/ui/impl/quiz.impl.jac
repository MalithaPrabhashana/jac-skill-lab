impl score_class(score: float) -> str {
    if score >= 0.75 {
        return "good";
    }
    if score >= 0.4 {
        return "mid";
    }
    return "bad";
}

impl first_open(q: QuizView) -> int {
    for (i, x) in enumerate(q.questions) {
        if not x.answered {
            return i;
        }
    }
    return len(q.questions) - 1;
}

impl QuizTab(course_id: str, onChanged: any) -> JsxElement {
    has phase: str = "loading";
    has quiz: QuizView | None = None;
    has idx: int = 0;
    has draft: str = "";
    has picked: int = -1;
    has grading: bool = False;
    has answer_error: str = "";
    has last: AnswerResult | None = None;
    has result: QuizResult | None = None;
    has history: list[QuizResult] = [];
    has info: CourseInfo | None = None;
    has error: str = "";
    has gen_error: str = "";

    async def load {
        phase = "loading";
        error = "";
        try {
            q: QuizView | None = await current_quiz(course_id);
            if q is not None {
                quiz = q;
                idx = first_open(q);
                last = None;
                phase = "active";
                return;
            }
            h: list[QuizResult] = await quiz_history(course_id);
            history = h;
            c: CourseInfo = await get_course(course_id);
            info = c;
            phase = "idle";
        } except RemoteError as ex {
            error = ex.detail;
            phase = "error";
        }
    }

    async can with [course_id] entry {
        result = None;
        await load();
    }

    async def start {
        phase = "generating";
        gen_error = "";
        try {
            s: QuizStart = await start_quiz(course_id);
            if s.ok and s.quiz is not None {
                quiz = s.quiz;
                idx = first_open(s.quiz);
                last = None;
                draft = "";
                picked = -1;
                phase = "active";
            } else {
                gen_error = s.error;
                phase = "idle";
            }
        } except RemoteError as ex {
            gen_error = ex.detail;
            phase = "idle";
        }
    }

    async def submit(answer: str) {
        if quiz is None {
            return;
        }
        x = quiz.questions[idx];
        grading = True;
        answer_error = "";
        try {
            r: AnswerResult = await answer_question(course_id, quiz.id, x.id, answer);
            if r.ok and r.question is not None {
                updated = r.question;
                quiz = QuizView(
                    id=quiz.id,
                    made=quiz.made,
                    status=quiz.status,
                    questions=[updated if y.id == updated.id else y for y in quiz.questions],
                );
                last = r;
            } else {
                answer_error = r.error;
            }
        } except RemoteError as ex {
            answer_error = ex.detail;
        }
        grading = False;
    }

    async def choose(i: int) {
        picked = i;
        await submit(str(i));
    }

    async def send_text(e: any) {
        e.preventDefault();
        await submit(draft);
    }

    async def finish {
        if quiz is None {
            return;
        }
        try {
            r: QuizResult = await finish_quiz(course_id, quiz.id);
            result = r;
            quiz = None;
            phase = "results";
            await onChanged();
        } except RemoteError as ex {
            answer_error = ex.detail;
        }
    }

    def next_question {
        if quiz is None {
            return;
        }
        idx = min(idx + 1, len(quiz.questions) - 1);
        last = None;
        draft = "";
        picked = -1;
        answer_error = "";
    }

    async def quit {
        if quiz is None {
            return;
        }
        if not window.confirm("Stop this quiz? Answers you already gave are kept.") {
            return;
        }
        try {
            await discard_quiz(course_id, quiz.id);
            quiz = None;
            await load();
            await onChanged();
        } except RemoteError as ex {
            answer_error = ex.detail;
        }
    }

    async def open_result(qid: str) {
        try {
            r: QuizResult = await quiz_result(course_id, qid);
            result = r;
            phase = "results";
        } except RemoteError as ex {
            error = ex.detail;
        }
    }

    if phase == "loading" {
        return <Spinner label="Loading quizzes…" />;
    }
    if phase == "error" {
        return <ErrorBox message={error} onRetry={load} title="Couldn't load quizzes" />;
    }
    if phase == "generating" {
        return <div className="card quiz-wrap">
            <Spinner
                label="Picking your weakest due concepts and writing questions from your notes…"
                big={True}
            />
        </div>;
    }
    if phase == "results" and result is not None {
        return <QuizResults result={result} course_id={course_id} onAgain={start} onBack={load} />;
    }
    if phase == "active" and quiz is not None {
        x = quiz.questions[idx];
        answered = len([y for y in quiz.questions if y.answered]);
        is_last = idx >= len(quiz.questions) - 1;
        return <div className="quiz-wrap stack">
            <div className="q-head">
                <b>{"Question " + str(idx + 1) + " of " + str(len(quiz.questions))}</b>
                <span className="spacer"></span>
                <button className="btn small ghost" onClick={quit}>Stop quiz</button>
            </div>
            <div className="dots">
                {[
                    <span
                        key={y.id}
                        className={"done" if y.answered else ("cur" if i == idx else "")}
                    ></span>
                    for (i, y) in enumerate(quiz.questions)
                ]}
            </div>
            <div className="card">
                <div className="row wrap">
                    <span className="badge info">{x.concept}</span>
                    <span className="badge">
                        {"Multiple choice" if x.kind == "mcq" else "Short answer"}
                    </span>
                </div>
                <div className="q-prompt">{x.prompt}</div>
                {<div className="options">
                    {[
                        <button
                            key={str(i)}
                            className={"option" + (" right" if x.answered and i == x.correct_index else "") + (" wrong" if x.answered and o == x.given and i != x.correct_index else "") + (" picked" if not x.answered and i == picked else "")}
                            disabled={x.answered or grading}
                            onClick={lambda { choose(i) }}
                        >
                            <span className="letter">
                                {LETTERS[i] if i < len(LETTERS) else "•"}
                            </span>
                            <span>{o}</span>
                        </button>
                        for (i, o) in enumerate(x.options)
                    ]}
                </div>
                    if x.kind == "mcq"
                    else None}
                {<form className="stack" onSubmit={send_text}>
                    <textarea
                        className="textarea"
                        placeholder="Write your answer in your own words…"
                        value={draft}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                        disabled={grading}
                    ></textarea>
                    <div className="row">
                        <span
                            className="muted small"
                        >The AI grades your answer against your notes.</span>
                        <span className="spacer"></span>
                        <button className="btn primary" type="submit" disabled={grading}>
                            {<span className="spinner"></span> if grading else None}
                            {"Grading…" if grading else "Submit answer"}
                        </button>
                    </div>
                </form>
                    if x.kind == "short" and not x.answered
                    else None}
                {<div className="feedback"><b>Your answer:</b> {x.given
                        if x.given != ""
                        else "(blank)"}</div>
                    if x.kind == "short" and x.answered
                    else None}
                {<Spinner label="Checking…" /> if grading and x.kind == "mcq" else None}
                {<ErrorBox
                    message={answer_error}
                    onRetry={lambda { submit(draft if x.kind == "short" else str(picked)) }}
                    title="Couldn't grade that answer"
                />
                    if answer_error != ""
                    else None}
                {<div className={"feedback " + score_class(x.score)}>
                    <div className="row wrap">
                        <b>{"Score " + pct(x.score)}</b>
                        <span className="spacer"></span>
                        {<span className="muted small">
                            {"Mastery now "
                                + pct(last.mastery)
                                + " · next review "
                                + nice_date(last.due)}
                        </span>
                            if last is not None
                            else None}
                    </div>
                    <p style={{"margin": "0.4rem 0"}}>{x.feedback}</p>
                    {<p className="small" style={{"margin": "0.3rem 0"}}><b
                        >Model answer:</b> {x.ideal}</p>
                        if x.kind == "short"
                        else None}
                    {<p className="small muted" style={{"margin": "0"}}>{x.explanation}</p>
                        if x.explanation != ""
                        else None}
                </div>
                    if x.answered
                    else None}
            </div>
            <div className="row">
                <span className="muted small">{str(answered) + " answered"}</span>
                <span className="spacer"></span>
                {<button className="btn" onClick={next_question}>Next question →</button>
                    if x.answered and not is_last
                    else None}
                {<button className="btn primary" onClick={finish}>See results</button>
                    if (x.answered and is_last) or answered == len(quiz.questions)
                    else None}
            </div>
        </div>;
    }
    due = info.due if info is not None else 0;
    total = info.concepts if info is not None else 0;
    return <div className="quiz-wrap stack">
        {<EmptyState
            icon="🧠"
            title="No concepts to quiz yet"
            text="Upload your lecture notes first. StudyGraph pulls out the concepts and builds quizzes from them."
        >
            <Link className="btn primary" to={"/course/" + course_id + "/notes"}>Upload notes</Link>
        </EmptyState>
            if total == 0
            else None}
        {<div className="card stack">
            <h2>Ready for a quiz?</h2>
            <p className="muted" style={{"margin": "0"}}>
                {str(due)
                    + " of "
                    + str(total)
                    + " concepts are due for review. A quiz picks up to 10 of them, weakest first, "
                        "and mixes multiple-choice and short-answer questions written from your "
                        "own notes."}
            </p>
            <p
                className="muted small"
                style={{"margin": "0"}}
            >Spaced repetition: a good answer pushes the next review further out (1 day, 3 days, then longer each time); a weak answer brings the concept back tomorrow.</p>
            {<ErrorBox message={gen_error} onRetry={start} title="Couldn't create the quiz" />
                if gen_error != ""
                else None}
            <div><button className="btn primary" onClick={start}>▶ Start quiz</button></div>
        </div>
            if total > 0
            else None}
        {<div className="card">
            <h3>Past quizzes</h3>
            <ul className="result-list">
                {[
                    <li key={h.id}>
                        <span>{nice_date(h.made)}</span>
                        <span className="muted small">{str(h.answered) + " questions"}</span>
                        <span className="spacer"></span>
                        <span
                            className={"badge " + ("ok" if h.score >= 0.75 else ("warn" if h.score >= 0.4 else "bad"))}
                        >{pct(h.score)}</span>
                        <button
                            className="btn small ghost"
                            onClick={lambda { open_result(h.id) }}
                        >View</button>
                    </li>
                    for h in history
                ]}
            </ul>
        </div>
            if len(history) > 0
            else None}
    </div>;
}

impl QuizResults(result: QuizResult, course_id: str, onAgain: any, onBack: any) -> JsxElement {
    return <div className="quiz-wrap stack">
        <div className="card stack" style={{"textAlign": "center"}}>
            <div className="muted">{"Quiz of " + nice_date(result.made)}</div>
            <div
                className="score-ring"
                style={{"color": "var(--strong)" if result.score >= 0.75 else ("var(--learning)" if result.score >= 0.4 else "var(--weak)")}}
            >{pct(result.score)}</div>
            <div className="muted">
                {str(result.answered) + " of " + str(result.total) + " questions answered"}
            </div>
            <div className="row" style={{"justifyContent": "center"}}>
                <button className="btn primary" onClick={onAgain}>Start another quiz</button>
                <button className="btn" onClick={onBack}>Done</button>
            </div>
        </div>
        {<div className="card">
            <h3>Review these next</h3>
            <ul className="result-list">
                {[
                    <li key={r.id}>
                        <span
                            className="course-dot"
                            style={{"background": level_color(mastery_level(r.mastery, 1))}}
                        ></span>
                        <b>{r.name}</b>
                        <span className="spacer"></span>
                        <span className="muted small">
                            {"mastery " + pct(r.mastery) + " · review " + nice_date(r.due)}
                        </span>
                    </li>
                    for r in result.review_next
                ]}
            </ul>
            <p className="small">
                <Link to={"/course/" + course_id + "/tutor"}>Ask the tutor about them →</Link>
            </p>
        </div>
            if len(result.review_next) > 0
            else None}
        <div className="card">
            <h3>Every question</h3>
            <ul className="result-list">
                {[
                    <li key={r.id + str(i)}>
                        <span>{r.name}</span>
                        <span className="spacer"></span>
                        <span
                            className={"badge " + ("ok" if r.score >= 0.75 else ("warn" if r.score >= 0.4 else "bad"))}
                        >{pct(r.score)}</span>
                        <span className="muted small">{"next " + nice_date(r.due)}</span>
                    </li>
                    for (i, r) in enumerate(result.items)
                ]}
            </ul>
        </div>
    </div>;
}

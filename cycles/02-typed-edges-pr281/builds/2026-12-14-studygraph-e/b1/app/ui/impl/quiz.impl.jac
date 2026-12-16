impl score_band(score: float) -> str {
    if score >= 0.75 {
        return "strong";
    }
    if score >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl first_open(questions: list[QuestionView]) -> int {
    for (i, q) in enumerate(questions) {
        if not q.answered {
            return i;
        }
    }
    return max(len(questions) - 1, 0);
}

impl choice_class(q: QuestionView, i: int, picked: int) -> str {
    if q.answered {
        if i == q.answer_index {
            return "choice right";
        }
        if str(i) == q.response {
            return "choice wrong";
        }
        return "choice";
    }
    return "choice picked" if i == picked else "choice";
}

impl Feedback(q: QuestionView) -> JsxElement {
    good = q.score >= 0.6;
    return <div className={"feedback good" if good else "feedback bad"}>
        <div className="row">
            <strong style={{"flex": "1"}}>{"✓ " if good else "✗ "}{q.feedback}</strong>
            <span
                className="badge"
                style={{"background": band_color(score_band(q.score)), "color": "#fff"}}
            >{percent(q.score)}</span>
        </div>
        {<div className="small" style={{"marginTop": "0.5rem"}}>
            <strong>You got right:</strong>
            <ul className="summary-list">{[<li key={p}>{p}</li> for p in q.got_right]}</ul>
        </div>
            if len(q.got_right) > 0
            else None}
        {<div className="small" style={{"marginTop": "0.5rem"}}>
            <strong>Missing or wrong:</strong>
            <ul className="summary-list">{[<li key={p}>{p}</li> for p in q.missing]}</ul>
        </div>
            if len(q.missing) > 0
            else None}
        {<p className="small" style={{"marginTop": "0.5rem"}}><strong
            >From your notes:</strong> {q.model_answer}</p>
            if q.kind == "short" and q.model_answer != ""
            else None}
        {<p className="small muted" style={{"marginTop": "0.5rem", "marginBottom": "0"}}>
            {q.explanation}
        </p>
            if q.explanation != ""
            else None}
    </div>;
}

impl Results(result: QuizResult, courseId: str, onAgain: any, onBack: any) -> JsxElement {
    band = score_band(result.score);
    return <div className="quiz-card stack">
        <div className="card" style={{"textAlign": "center"}}>
            <div
                className="score-ring"
                style={{"background": f"conic-gradient({band_color(band)} {round(result.score * 360)}deg, var(--surface-2) 0deg)"}}
            >
                <div
                    style={{"background": "var(--surface)", "width": "92px", "height": "92px", "borderRadius": "50%", "display": "grid", "placeItems": "center"}}
                >{percent(result.score)}</div>
            </div>
            <h2>
                {"Great work!"
                    if band == "strong"
                    else ("Good progress" if band == "learning" else "Keep practising")}
            </h2>
            <p
                className="muted"
            >You answered {result.answered} of {result.total} questions. Your mastery scores and review dates are updated.</p>
            <div className="row" style={{"justifyContent": "center"}}>
                <button className="btn primary" onClick={onAgain}>Start another quiz</button>
                <button className="btn" onClick={onBack}>Back to quizzes</button>
            </div>
        </div>
        <div className="card">
            <h3>Concept by concept</h3>
            {[
                <div key={it.concept_id} className="result-row">
                    <span
                        className="course-dot"
                        style={{"background": band_color(mastery_band(it.mastery, it.reviews))}}
                    ></span>
                    <span style={{"flex": "1"}}>{it.concept}</span>
                    <span className="small muted">
                        {f"next review {it.due}" if it.due != "" else ""}
                    </span>
                    <span className="badge">{percent(it.score) if it.answered else "skipped"}</span>
                </div>
                for it in result.items
            ]}
        </div>
        {<div className="card">
            <h3>Review these next</h3>
            <p className="small muted">Your weakest concepts and the ones due soonest.</p>
            <div>
                {[
                    <Link key={k.id} className="chip" to={f"/course/{courseId}/map"}>
                        <span
                            className="swatch"
                            style={{"background": band_color(mastery_band(k.mastery, k.reviews))}}
                        ></span>
                        {k.name}
                        <span className="muted">{percent(k.mastery)}</span>
                    </Link>
                    for k in result.review_next
                ]}
            </div>
        </div>
            if len(result.review_next) > 0
            else None}
    </div>;
}

impl QuizTab(courseId: str) -> JsxElement {
    has home: QuizHome | None = None;
    has loading: bool = True;
    has problem: str = "";
    has tries: int = 0;
    has quizId: str = "";
    has quizNote: str = "";
    has questions: list[QuestionView] = [];
    has current: int = 0;
    has picked: int = -1;
    has written: str = "";
    has submitting: bool = False;
    has answerProblem: str = "";
    has starting: bool = False;
    has startProblem: str = "";
    has result: QuizResult | None = None;
    has finishing: bool = False;

    async def load {
        try {
            got: QuizHome = await quiz_home(courseId);
            home = got;
            active = got.active;
            if active is not None {
                quizId = active.id;
                quizNote = active.note;
                questions = active.questions;
                current = first_open(active.questions);
            } else {
                quizId = "";
                questions = [];
            }
            problem = "";
        } except RemoteError as err {
            problem = error_text(err);
        }
        loading = False;
    }

    async can with [courseId, tries] entry {
        loading = True;
        result = None;
        await load();
    }

    async def start {
        starting = True;
        startProblem = "";
        result = None;
        try {
            got: QuizView = await start_quiz(courseId);
            quizId = got.id;
            quizNote = got.note;
            questions = got.questions;
            current = first_open(got.questions);
            picked = -1;
            written = "";
        } except RemoteError as err {
            startProblem = error_text(err);
        }
        starting = False;
    }

    async def submit {
        if current >= len(questions) {
            return;
        }
        q = questions[current];
        response = str(picked) if q.kind == "mcq" else written;
        if q.kind == "mcq" and picked < 0 {
            answerProblem = "Pick an option first.";
            return;
        }
        submitting = True;
        answerProblem = "";
        try {
            done: QuestionView = await answer_question(courseId, quizId, q.id, response);
            questions = [done if x.id == done.id else x for x in questions];
        } except RemoteError as err {
            answerProblem = error_text(err);
        }
        submitting = False;
    }

    def go_next {
        picked = -1;
        written = "";
        answerProblem = "";
        current = current + 1;
    }

    async def finish {
        finishing = True;
        answerProblem = "";
        try {
            got: QuizResult = await finish_quiz(courseId, quizId);
            result = got;
            quizId = "";
            questions = [];
            window.dispatchEvent(new(CustomEvent, "sg-courses"));
        } except RemoteError as err {
            answerProblem = error_text(err);
            if "discarded" in answerProblem {
                quizId = "";
                questions = [];
                tries = tries + 1;
            }
        }
        finishing = False;
    }

    async def show_past(id: str) {
        try {
            got: QuizResult = await quiz_result(courseId, id);
            result = got;
        } except RemoteError as err {
            problem = error_text(err);
        }
    }

    async def again {
        result = None;
        await start();
    }

    if loading and home is None {
        return <Spinner label="Loading quizzes..." />;
    }
    if problem != "" and home is None {
        return <ErrorBox message={problem} onRetry={lambda { tries = tries + 1; }} />;
    }
    if result is not None {
        return <Results
            result={result}
            courseId={courseId}
            onAgain={again}
            onBack={lambda {
                result = None;
                tries = tries + 1;
            }}
        />;
    }
    if starting {
        return <div className="quiz-card card">
            <Spinner label="Writing your quiz from your notes... this takes a few seconds." />
        </div>;
    }
    if quizId != "" and len(questions) > 0 {
        q = questions[min(current, len(questions) - 1)];
        answered_n = len([x for x in questions if x.answered]);
        last = current >= len(questions) - 1;
        return <div className="quiz-card stack">
            <div className="row small muted">
                <span style={{"flex": "1"}}>Question {current + 1} of {len(questions)}</span>
                <span>{answered_n} answered</span>
                <button
                    className="btn ghost small"
                    disabled={finishing}
                    onClick={finish}
                >End quiz</button>
            </div>
            <ProgressBar percent={int(answered_n * 100 / len(questions))} />
            {<p className="small muted">{quizNote}</p> if quizNote != "" and current == 0 else None}
            <div className="card stack">
                <div className="row wrap">
                    <span className="badge info">{q.concept}</span>
                    <span className="badge">
                        {"Multiple choice" if q.kind == "mcq" else "Short answer"}
                    </span>
                </div>
                <h2 style={{"marginTop": "0.3rem"}}>{q.prompt}</h2>
                {<div>
                    {[
                        <button
                            key={f"{q.id}-{i}"}
                            className={choice_class(q, i, picked)}
                            disabled={q.answered or submitting}
                            onClick={lambda { picked = i; }}
                        ><span className="letter">{LETTERS[i]}</span><span>{opt}</span></button>
                        for (i, opt) in enumerate(q.options)
                    ]}
                </div>
                    if q.kind == "mcq"
                    else (
                        <div className="note-body" style={{"marginTop": "0"}}><strong
                            >Your answer:</strong> {q.response
                                if q.response != ""
                                else "(no answer)"}</div>
                            if q.answered
                            else <textarea
                                className="textarea"
                                placeholder="Write your answer in a sentence or two..."
                                value={written}
                                disabled={submitting}
                                onInput={lambda (e: any) { written = e.target.value; }}
                            ></textarea>
                    )}
                <ErrorBox
                    message={answerProblem}
                    onRetry={submit if not q.answered and answerProblem != "Pick an option first." else None}
                />
                {<Feedback q={q} /> if q.answered else None}
                <div className="row">
                    <span className="spacer"></span>
                    {<button className="btn primary" disabled={submitting} onClick={submit}>
                        {<span className="spinner"></span> if submitting else None}
                        {"Grading..." if submitting and q.kind == "short" else "Check answer"}
                    </button>
                        if not q.answered
                        else None}
                    {<button
                        className="btn primary"
                        onClick={lambda { go_next(); }}
                    >Next question →</button>
                        if q.answered and not last
                        else None}
                    {<button className="btn primary" disabled={finishing} onClick={finish}>{<span
                            className="spinner"
                        ></span>
                            if finishing
                            else None}See results</button>
                        if q.answered and last
                        else None}
                </div>
            </div>
        </div>;
    }
    if home is not None and home.concept_count == 0 {
        return <EmptyState
            icon="📝"
            title="Nothing to quiz yet"
            text="Upload your first notes to get started. Once StudyGraph has found the key concepts, you can quiz yourself here."
        >
            <Link className="btn primary" to={f"/course/{courseId}/notes"}>Upload notes</Link>
        </EmptyState>;
    }
    return <div className="quiz-card stack">
        <div className="card stack" style={{"textAlign": "center"}}>
            <div style={{"fontSize": "2.4rem"}}>🎯</div>
            <h2>
                {f"{home.due_count} concepts due for review"
                    if home is not None and home.due_count > 0
                    else "You're all caught up"}
            </h2>
            <p
                className="muted"
            >A quiz picks 10 concepts that are due for review, weakest first, and mixes multiple-choice and short-answer questions written from your notes.</p>
            <ErrorBox message={startProblem} onRetry={start} />
            <div>
                <button className="btn primary" onClick={start}>
                    {"Start quiz" if home is not None and home.due_count > 0 else "Practice anyway"}
                </button>
            </div>
        </div>
        {<div className="card">
            <h3>Recent quizzes</h3>
            {[
                <div key={s.id} className="result-row">
                    <span
                        className="course-dot"
                        style={{"background": band_color(score_band(s.score))}}
                    ></span>
                    <span style={{"flex": "1"}}>{s.created.replace("T", " ")[0:16]}</span>
                    <span className="small muted">{s.answered}/{s.total} answered</span>
                    <span className="badge">{percent(s.score)}</span>
                    <button
                        className="btn ghost small"
                        onClick={lambda { show_past(s.id) }}
                    >View</button>
                </div>
                for s in home.recent
            ]}
        </div>
            if home is not None and len(home.recent) > 0
            else None}
    </div>;
}

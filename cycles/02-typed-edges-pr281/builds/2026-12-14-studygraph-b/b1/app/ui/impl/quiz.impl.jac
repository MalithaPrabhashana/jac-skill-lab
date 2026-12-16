impl when_text(ts: float) -> str {
    now_s: float = Date.now() / 1000.0;
    diff = ts - now_s;
    if diff <= 60.0 {
        return "now";
    }
    if diff < 3600.0 {
        return "in " + str(round(diff / 60.0)) + " min";
    }
    if diff < 86400.0 {
        hours = round(diff / 3600.0);
        return "in " + str(hours) + (" hour" if hours == 1 else " hours");
    }
    days = round(diff / 86400.0);
    return "in " + str(days) + (" day" if days == 1 else " days");
}

impl score_class(score: float) -> str {
    if score >= 0.8 {
        return "strong";
    }
    if score >= 0.5 {
        return "learning";
    }
    return "weak";
}

impl Feedback(r: AnswerResult, kind: str) -> JsxElement {
    tone = score_class(r.score);
    title = "Correct!"
        if r.score >= 0.8
        else (
            "Partly right"
                if r.score >= 0.5
                else ("Skipped" if r.your_answer == "" else "Not quite")
        );
    return <div className={"feedback " + tone}>
        <div className="row">
            <b className="spacer">
                {("✅ " if r.score >= 0.8 else ("🟡 " if r.score >= 0.5 else "❌ ")) + title}
            </b>
            <span className={"badge " + tone}>Score {round(r.score * 100)}%</span>
        </div>
        {<p className="small" style={{"margin": "0.4rem 0 0"}}><span
                className="muted"
            >Your answer:</span> {r.your_answer}</p>
            if r.your_answer != "" and kind == "short"
            else None}
        {<p className="small" style={{"margin": "0.4rem 0 0"}}><span className="muted">
                {"Correct answer:" if kind == "mcq" else "Model answer:"}
            </span> <b>{r.correct_answer}</b></p>
            if r.score < 1.0 or kind == "short"
            else None}
        {<p className="small" style={{"margin": "0.4rem 0 0"}}>👍 {r.right}</p>
            if r.right != ""
            else None}
        {<p className="small" style={{"margin": "0.4rem 0 0"}}>🧩 {r.missing}</p>
            if r.missing != ""
            else None}
        {<p className="small" style={{"margin": "0.4rem 0 0"}}>{r.feedback}</p>
            if r.feedback != "" and kind == "short"
            else None}
        {<p className="small muted" style={{"margin": "0.4rem 0 0"}}>💡 {r.explanation}</p>
            if r.explanation != ""
            else None}
        <p className="small muted" style={{"margin": "0.4rem 0 0"}}>Mastery now {round(
                r.mastery * 100
            )}% · next review {when_text(r.next_review)}</p>
    </div>;
}

impl QuizTab(
    courseId: str, goTab: Callable[[str], None], onChange: Callable[[], None]
) -> JsxElement {
    has home: QuizHome | None = None;
    has loading: bool = True;
    has error: str = "";
    has quiz: QuizView | None = None;
    has results: dict[int, AnswerResult] = {};
    has current: int = 0;
    has starting: bool = False;
    has start_error: str = "";
    has picked: int = -1;
    has draft: str = "";
    has grading: bool = False;
    has answer_error: str = "";
    has outcome: QuizResult | None = None;
    has finishing: bool = False;
    has finish_error: str = "";

    def take(q: QuizView) {
        table: dict[int, AnswerResult] = {};
        first = -1;
        for qv in q.questions {
            if qv.result is not None {
                table[qv.index] = qv.result;
            } elif first < 0 {
                first = qv.index;
            }
        }
        results = table;
        current = first if first >= 0 else len(q.questions) - 1;
        picked = -1;
        draft = "";
        quiz = q;
    }

    async def load {
        error = "";
        try {
            got: QuizHome = await quiz_home(courseId);
            home = got;
            if got.active is not None {
                take(got.active);
            }
        } except Exception as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        quiz = None;
        outcome = None;
        await load();
    }

    async def start {
        starting = True;
        start_error = "";
        outcome = None;
        try {
            got: QuizView = await start_quiz(courseId);
            take(got);
        } except Exception as err {
            start_error = error_text(err);
        }
        starting = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        if quiz is None {
            return;
        }
        qv = quiz.questions[current];
        if qv.kind == "mcq" and picked < 0 {
            answer_error = "Pick an option first.";
            return;
        }
        if qv.kind == "short" and draft.strip() == "" {
            answer_error = "Write your answer first (or skip).";
            return;
        }
        grading = True;
        answer_error = "";
        try {
            r: AnswerResult = await answer_question(courseId, quiz.id, current, picked, draft);
            table = dict(results);
            table[current] = r;
            results = table;
        } except Exception as err {
            answer_error = error_text(err);
        }
        grading = False;
    }

    async def pass_question {
        if quiz is None {
            return;
        }
        grading = True;
        answer_error = "";
        try {
            r: AnswerResult = await skip_question(courseId, quiz.id, current);
            table = dict(results);
            table[current] = r;
            results = table;
        } except Exception as err {
            answer_error = error_text(err);
        }
        grading = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        finishing = True;
        finish_error = "";
        try {
            got: QuizResult = await finish_quiz(courseId, quiz.id);
            outcome = got;
            quiz = None;
            onChange();
            fresh: QuizHome = await quiz_home(courseId);
            home = fresh;
        } except Exception as err {
            finish_error = error_text(err);
        }
        finishing = False;
    }

    async def next_question {
        if quiz is None {
            return;
        }
        if current + 1 >= len(quiz.questions) {
            await finish();
        } else {
            current = current + 1;
            picked = -1;
            draft = "";
            answer_error = "";
        }
    }

    if loading {
        return <Spinner label="Loading quizzes…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }
    if starting {
        return <div className="card quiz-card stack">
            <Spinner label="Writing your quiz from your notes…" />
            <p
                className="muted small"
            >Picking the concepts due for review, weakest first, and writing questions based only on your notes. This takes a few seconds.</p>
        </div>;
    }

    if outcome is not None {
        res = outcome;
        return <div className="stack" style={{"gap": "1rem"}}>
            <div
                className="card quiz-card stack"
                style={{"alignItems": "center", "textAlign": "center"}}
            >
                <div className={"score-ring " + score_class(res.score)}>{round(
                        res.score * 100
                    )}%</div>
                <h2 style={{"margin": "0"}}>
                    {"Great work!"
                        if res.score >= 0.8
                        else (
                            "Good progress!"
                                if res.score >= 0.5
                                else "Keep going — practice makes it stick!"
                        )}
                </h2>
                <p
                    className="muted"
                >{res.correct} of {res.total} questions answered well. Your mastery scores and review dates have been updated.</p>
                <div className="row" style={{"justifyContent": "center"}}>
                    <button className="btn primary" onClick={start}>Start another quiz</button>
                    <button
                        className="btn"
                        onClick={lambda { goTab("map"); }}
                    >View concept map</button>
                    <button className="btn ghost" onClick={lambda { outcome = None; }}>Done</button>
                </div>
            </div>
            <div className="quiz-results">
                <div className="card stack">
                    <h3>Concepts to review next</h3>
                    {[
                        <div key={k.id} className="row review-row">
                            <span className={"dot " + mastery_level(k.mastery, k.reviews)} />
                            <span className="spacer">
                                <b>{k.name}</b>
                                <div className="muted small">
                                    {"Not quizzed yet"
                                        if k.reviews == 0
                                        else "Mastery " + percent(k.mastery)}
                                </div>
                            </span>
                            <span className="muted small">
                                {"due " + when_text(k.due)
                                    if k.due * 1000 > Date.now()
                                    else "due now"}
                            </span>
                        </div>
                        for k in res.review_next
                    ]}
                </div>
                <div className="card stack">
                    <h3>Your answers</h3>
                    {[
                        <div
                            key={str(qv.index)}
                            className="row review-row"
                            style={{"alignItems": "flex-start"}}
                        >
                            <span
                                className={"dot " + score_class(qv.result.score if qv.result is not None else 0.0)}
                                style={{"marginTop": "0.4rem"}}
                            />
                            <span className="spacer">
                                <b>{qv.concept_name}</b>
                                <div className="muted small">{qv.prompt}</div>
                            </span>
                            <span className="small">
                                {str(
                                    round((qv.result.score if qv.result is not None else 0.0) * 100)
                                )
                                    + "%"}
                            </span>
                        </div>
                        for qv in res.questions
                    ]}
                </div>
            </div>
        </div>;
    }

    if quiz is not None and len(quiz.questions) > 0 {
        qz = quiz;
        qv = qz.questions[current];
        done = results.get(current, None);
        answered_count = len(results);
        total = len(qz.questions);
        opts = [
            <button
                key={str(i)}
                type="button"
                className={"option" + (" picked" if picked == i else "") + (" right" if done is not None and o == done.correct_answer else "") + (" wrong" if done is not None and o == done.your_answer and done.score < 1.0 else "")}
                disabled={done is not None or grading}
                onClick={lambda {
                    picked = i;
                    answer_error = "";
                }}
            ><span className="letter">{"ABCDEFGH"[i]}</span><span>{o}</span></button>
            for (i, o) in enumerate(qv.options)
        ];
        return <div className="stack" style={{"gap": "1rem"}}>
            <div className="row">
                <span className="muted small">Question {current + 1} of {total}</span>
                <span className="spacer" />
                <span className="muted small">{answered_count} answered</span>
            </div>
            <div className="progress">
                <div style={{"width": str(round(answered_count / total * 100)) + "%"}} />
            </div>
            <form className="card quiz-card stack" onSubmit={submit}>
                <div className="row">
                    <span className="badge">
                        {"Multiple choice" if qv.kind == "mcq" else "Short answer"}
                    </span>
                    <span className="badge">{qv.concept_name}</span>
                </div>
                <h2 style={{"margin": "0.2rem 0"}}>{qv.prompt}</h2>
                {<div className="stack" style={{"gap": "0.5rem"}}>{opts}</div>
                    if qv.kind == "mcq"
                    else <textarea
                        className="input"
                        rows={4}
                        placeholder="Explain in your own words…"
                        value={done.your_answer if done is not None else draft}
                        disabled={done is not None or grading}
                        onInput={lambda (e: any) {
                            draft = e.target.value;
                            answer_error = "";
                        }}
                    />}
                <ErrorBox
                    message={answer_error}
                    onRetry={submit if answer_error.startswith("The AI") else None}
                />
                {<Feedback r={done} kind={qv.kind} /> if done is not None else None}
                <div className="row">
                    {<button className="btn primary" type="submit" disabled={grading}>
                        {<span className="spinner" /> if grading else None}
                        {("Grading…" if qv.kind == "short" else "Checking…")
                            if grading
                            else "Check answer"}
                    </button>
                        if done is None
                        else <button
                            className="btn primary"
                            type="button"
                            onClick={next_question}
                            disabled={finishing}
                        >
                            {"Finishing…"
                                if finishing
                                else ("See results" if current + 1 >= total else "Next question →")}
                        </button>}
                    {<button
                        className="btn ghost"
                        type="button"
                        onClick={pass_question}
                        disabled={grading}
                    >Skip</button>
                        if done is None
                        else None}
                    <span className="spacer" />
                    {<button
                        className="btn ghost sm"
                        type="button"
                        onClick={lambda {
                            current = current - 1;
                            picked = -1;
                            draft = "";
                            answer_error = "";
                        }}
                    >← Back</button>
                        if current > 0
                        else None}
                    {<button
                        className="btn ghost sm"
                        type="button"
                        onClick={finish}
                        disabled={finishing}
                    >End quiz</button>
                        if answered_count > 0 and answered_count < total
                        else None}
                </div>
                <ErrorBox message={finish_error} onRetry={finish} />
            </form>
        </div>;
    }

    h = home;
    if h is None or h.concepts == 0 {
        return <EmptyState
            icon="🎯"
            title="Nothing to quiz yet"
            text="Upload your first notes to get started. Once concepts are extracted you can quiz yourself on them."
        >
            <button
                className="btn primary"
                onClick={lambda { goTab("notes"); }}
            >Go to Notes</button>
        </EmptyState>;
    }
    return <div className="stack" style={{"gap": "1rem"}}>
        <div className="card quiz-card stack">
            <h2 style={{"margin": "0"}}>Ready for a review?</h2>
            <p
                className="muted"
                style={{"margin": "0"}}
            >{h.due} of {h.concepts} concepts are due for review. A quiz picks up to 10 of them, weakest first, and mixes multiple-choice and short-answer questions written from your notes.</p>
            <div className="row">
                <button className="btn primary" onClick={start}>🎯 Start quiz</button>
                {<span
                    className="muted small"
                >Nothing is due — you'll practice the concepts coming up next.</span>
                    if h.due == 0
                    else None}
            </div>
            <ErrorBox message={start_error} onRetry={start} />
        </div>
        <div className="card stack">
            <h3>Recent quizzes</h3>
            {<p className="muted small">No quizzes yet. Your first one will show up here.</p>
                if len(h.recent) == 0
                else <div className="stack" style={{"gap": "0.3rem"}}>
                    {[
                        <div key={s.id} className="row review-row">
                            <span className={"dot " + score_class(s.score)} />
                            <span className="spacer">
                                {new(Date, s.finished * 1000).toLocaleString()}
                            </span>
                            <span className="muted small">{s.total} questions</span>
                            <b>{round(s.score * 100)}%</b>
                        </div>
                        for s in h.recent
                    ]}
                </div>}
        </div>
    </div>;
}

impl pct(x: float) -> str {
    return f"{int(round(x * 100.0))}%";
}

impl first_open(q: QuizView) -> int {
    for v in q.questions {
        if not v.answered {
            return v.index;
        }
    }
    return len(q.questions);
}

impl score_class(s: float) -> str {
    if s >= 0.85 {
        return "good";
    }
    if s >= 0.4 {
        return "partial";
    }
    return "bad";
}

impl ReviewList(items: list[ReviewItem], showNext: bool = True) -> JsxElement {
    return <ul className="review-list">
        {[
            <li key={r.concept_id} className="review-row">
                <span className={"dot band-" + r.band}></span>
                <span className="review-name">{r.name}</span>
                <span className="review-bar">
                    <span
                        className={"review-fill band-" + r.band}
                        style={{"width": pct(r.mastery)}}
                    ></span>
                </span>
                <span className="muted small review-meta">
                    {pct(r.mastery)}
                    {(" · next " + fmt_when(r.next_review))
                        if showNext and r.next_review > 0.0
                        else ""}
                </span>
            </li>
            for r in items
        ]}
    </ul>;
}

impl QuizTab(courseId: str) -> JsxElement {
    has status: QuizStatus | None = None;
    has history: list[QuizSummary] = [];
    has loading: bool = True;
    has error: str = "";
    has quiz: QuizView | None = None;
    has current: int = 0;
    has starting: bool = False;
    has startError: str = "";
    has lastPractice: bool = False;
    has draft: str = "";
    has picked: int = -1;
    has submitting: bool = False;
    has answerError: str = "";
    has finishing: bool = False;
    has result: QuizResult | None = None;

    async def load {
        error = "";
        try {
            s: QuizStatus = await quiz_status(courseId);
            status = s;
            history = await quiz_history(courseId);
            if s.active is not None {
                quiz = s.active;
                current = first_open(s.active);
            }
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        quiz = None;
        result = None;
        await load();
    }

    async def begin(practice: bool) {
        starting = True;
        startError = "";
        lastPractice = practice;
        result = None;
        try {
            made: QuizView = await start_quiz(courseId, practice);
            quiz = made;
            current = first_open(made);
            draft = "";
            picked = -1;
        } except RemoteError as e {
            startError = error_text(e);
        }
        starting = False;
    }

    def replace_question(v: QuestionView) {
        if quiz is None {
            return;
        }
        quiz = QuizView(
            id=quiz.id,
            created=quiz.created,
            finished=quiz.finished,
            questions=[v if x.index == v.index else x for x in quiz.questions],
        );
    }

    async def submit(e: any) {
        e.preventDefault();
        if quiz is None {
            return;
        }
        v = quiz.questions[current];
        if v.kind == "mcq" and picked < 0 {
            answerError = "Pick an option first.";
            return;
        }
        if v.kind == "short" and draft.strip() == "" {
            answerError = "Write an answer first, or skip the question.";
            return;
        }
        submitting = True;
        answerError = "";
        try {
            got: QuestionView = await answer_question(courseId, quiz.id, current, draft, picked);
            replace_question(got);
        } except RemoteError as err {
            answerError = error_text(err);
        }
        submitting = False;
    }

    async def pass_question {
        if quiz is None {
            return;
        }
        submitting = True;
        answerError = "";
        try {
            got: QuestionView = await skip_question(courseId, quiz.id, current);
            replace_question(got);
        } except RemoteError as err {
            answerError = error_text(err);
        }
        submitting = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        finishing = True;
        answerError = "";
        try {
            result = await finish_quiz(courseId, quiz.id);
            quiz = None;
            status = await quiz_status(courseId);
            history = await quiz_history(courseId);
            announce_change();
        } except RemoteError as err {
            answerError = error_text(err);
        }
        finishing = False;
    }

    def next_question {
        draft = "";
        picked = -1;
        answerError = "";
        current = current + 1;
    }

    async def quit_quiz {
        if quiz is None {
            return;
        }
        if not window.confirm(
            "Stop this quiz? Answers you gave are kept; unanswered questions are dropped."
        ) {
            return;
        }
        try {
            await abandon_quiz(courseId, quiz.id);
            quiz = None;
            loading = True;
            await load();
        } except RemoteError as err {
            answerError = error_text(err);
        }
    }

    if loading {
        return <div className="center pad"><Spinner label="Loading quizzes" /></div>;
    }
    if status is None {
        return <ErrorBox message={error or "Could not load quizzes."} onRetry={load} />;
    }

    if result is not None {
        r = result;
        return <div className="quiz-results">
            <div className="card results-hero">
                <div className={"score-ring ring-" + score_class(r.score)}>
                    <span>{pct(r.score)}</span>
                </div>
                <div>
                    <h2>Quiz complete</h2>
                    <p className="muted">{r.correct} of {len(
                            r.quiz.questions
                        )} answers were right (60% or more).
                        Each concept's mastery and next review date have been updated.
                    </p>
                    <div className="row gap-s wrap">
                        <button
                            className="btn btn-primary"
                            disabled={starting}
                            onClick={lambda { begin(False) }}
                        >
                            {<Spinner label="Writing quiz..." />
                                if starting
                                else "Start another quiz"}
                        </button>
                        <Link className="btn" to={f"/course/{courseId}/map"}>See concept map</Link>
                        <button
                            className="btn btn-ghost"
                            onClick={lambda { result = None; }}
                        >Back</button>
                    </div>
                    <ErrorBox message={startError} />
                </div>
            </div>
            <div className="results-grid">
                <section className="card pad-m">
                    <h3>Concepts to review next</h3>
                    {<p className="muted small">Nothing weak right now. Great work!</p>
                        if len(r.review_next) == 0
                        else <ReviewList items={r.review_next} />}
                </section>
                <section className="card pad-m">
                    <h3>Your answers</h3>
                    <ul className="answer-list">
                        {[
                            <li key={v.index} className="answer-row">
                                <span className={"mark mark-" + score_class(v.score)}>
                                    {"✓" if v.score >= 0.85 else ("~" if v.score >= 0.4 else "✗")}
                                </span>
                                <div>
                                    <div className="answer-q">{v.prompt}</div>
                                    <div className="muted small">{v.concept_name} · {pct(
                                            v.score
                                        )}</div>
                                </div>
                            </li>
                            for v in r.quiz.questions
                        ]}
                    </ul>
                </section>
            </div>
            <section className="card pad-m">
                <h3>Concepts you just reviewed</h3>
                <ReviewList items={r.reviewed} />
            </section>
        </div>;
    }

    if quiz is not None {
        qz = quiz;
        total = len(qz.questions);
        if current >= total {
            return <div className="card quiz-card center-col">
                <h2>All questions answered</h2>
                <p className="muted">See your score and what to review next.</p>
                <ErrorBox message={answerError} onRetry={finish} />
                <button className="btn btn-primary" disabled={finishing} onClick={finish}>
                    {<Spinner label="Saving results..." /> if finishing else "See results"}
                </button>
            </div>;
        }
        v = qz.questions[current];
        return <div className="quiz-run">
            <div className="quiz-top">
                <span className="muted">Question {current + 1} of {total}</span>
                <div className="quiz-dots">
                    {[
                        <span
                            key={x.index}
                            className={"qdot" + (" now" if x.index == current else "") + ((" done-" + score_class(x.score)) if x.answered else "")}
                        ></span>
                        for x in qz.questions
                    ]}
                </div>
                <button className="btn btn-ghost btn-small" onClick={quit_quiz}>Stop quiz</button>
            </div>
            <form className="card quiz-card" onSubmit={submit}>
                <div className="row gap-s wrap">
                    <span className="chip">{v.concept_name}</span>
                    <span className="badge">
                        {"Multiple choice" if v.kind == "mcq" else "Short answer"}
                    </span>
                </div>
                <h2 className="quiz-prompt">{v.prompt}</h2>
                {<div className="options" role="radiogroup">
                    {[
                        <button
                            key={i}
                            type="button"
                            role="radio"
                            aria-checked={(v.chosen if v.answered else picked) == i}
                            disabled={v.answered or submitting}
                            className={"option" + (" picked" if (v.chosen if v.answered else picked) == i else "") + (" right" if v.answered and i == v.correct_index else "") + (" wrong" if v.answered and i == v.chosen and v.chosen != v.correct_index else "")}
                            onClick={lambda { picked = i; }}
                        >
                            <span className="option-letter">{"ABCDEFGH"[i]}</span>
                            <span>{opt}</span>
                        </button>
                        for (i, opt) in enumerate(v.options)
                    ]}
                </div>
                    if v.kind == "mcq"
                    else <textarea
                        rows={4}
                        value={v.answer if v.answered else draft}
                        disabled={v.answered or submitting}
                        placeholder="Type your answer in a sentence or two..."
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    ></textarea>}
                <ErrorBox message={answerError} />
                {<div className={"feedback fb-" + score_class(v.score)}>
                    <div className="feedback-head">
                        <strong>
                            {"Correct!"
                                if v.score >= 0.85
                                else ("Partly right" if v.score >= 0.4 else "Not quite")}
                        </strong>
                        <span className="feedback-score">{f"Score {v.score:.2f} / 1"}</span>
                    </div>
                    {<p>{v.feedback}</p> if v.feedback != "" else None}
                    {<p className="feedback-missing"><strong>Missing: </strong>{v.missing}</p>
                        if v.missing != "" and v.kind == "short"
                        else None}
                    {<p className="feedback-missing">{v.missing}</p>
                        if v.missing != "" and v.kind == "mcq"
                        else None}
                    {<p className="muted small"><strong>Model answer: </strong>{v.model_answer}</p>
                        if v.kind == "short" and v.model_answer != ""
                        else None}
                </div>
                    if v.answered
                    else None}
                <div className="row gap-s quiz-actions">
                    {<button className="btn btn-primary" type="submit" disabled={submitting}>
                        {<Spinner label={"Grading..." if v.kind == "short" else "Checking..."} />
                            if submitting
                            else "Check answer"}
                    </button>
                        if not v.answered
                        else None}
                    {<button
                        className="btn btn-ghost"
                        type="button"
                        disabled={submitting}
                        onClick={pass_question}
                    >Skip</button>
                        if not v.answered
                        else None}
                    {<button className="btn btn-primary" type="button" onClick={next_question}>
                        {"Next question →" if current + 1 < total else "Finish quiz"}
                    </button>
                        if v.answered
                        else None}
                </div>
            </form>
        </div>;
    }

    st = status;
    if st.total == 0 {
        return <EmptyState
            icon="📝"
            title="Nothing to quiz yet"
            text="Upload your first notes to get started. Once concepts are extracted, quizzes pick the ones you need to review."
        >
            <Link className="btn btn-primary" to={f"/course/{courseId}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }
    return <div className="quiz-home">
        <div className="card quiz-start">
            <div>
                <h2>{f"{st.due} concept" + ("" if st.due == 1 else "s") + " due for review"}</h2>
                <p className="muted">
                    {"A quiz picks up to 10 due concepts, weakest first, with a mix of "
                        "multiple-choice and short-answer questions written from your notes."
                        if st.due > 0
                        else (
                            "You're all caught up. Next review "
                            + fmt_when(st.next_due)
                            + ". You can still practise your weakest concepts."
                        )}
                </p>
            </div>
            <div className="row gap-s wrap">
                {<button
                    className="btn btn-primary"
                    disabled={starting}
                    onClick={lambda { begin(False) }}
                >
                    {<Spinner label="Writing your quiz from your notes..." />
                        if starting and not lastPractice
                        else "Start quiz"}
                </button>
                    if st.due > 0
                    else None}
                <button
                    className={"btn" + (" btn-primary" if st.due == 0 else "")}
                    disabled={starting}
                    onClick={lambda { begin(True) }}
                >
                    {<Spinner label="Writing your quiz..." />
                        if starting and lastPractice
                        else "Practise weakest"}
                </button>
            </div>
        </div>
        <ErrorBox message={startError} onRetry={lambda { begin(lastPractice) }} />
        <ErrorBox message={error} onRetry={load} />
        <details className="card pad-m rule">
            <summary>How reviews are scheduled</summary>
            <p className="muted small">
                Each answer scores 0 to 1. Mastery moves 40% of the way toward that score. A score of 0.6 or more schedules the next review 1 day out the first time, then 1.6× longer (2.5× for a score of 0.85+), up to 60 days. A lower score brings the concept back in 10 minutes. Red is under 40% mastery, yellow under 75%, green above.
            </p>
        </details>
        <section className="card pad-m">
            <h3>Recent quizzes</h3>
            {<p className="muted small">No quizzes yet. Your results will show up here.</p>
                if len(history) == 0
                else None}
            <ul className="history-list">
                {[
                    <li key={h.id}>
                        <span>{fmt_when(h.finished_at)}</span>
                        <span className="muted">{h.count} questions</span>
                        <span className={"score-pill sp-" + score_class(h.score)}>
                            {pct(h.score)}
                        </span>
                    </li>
                    for h in history[0:8]
                ]}
            </ul>
        </section>
    </div>;
}

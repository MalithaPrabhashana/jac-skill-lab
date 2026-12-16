impl first_open(quiz: QuizView) -> int {
    for (i, q) in enumerate(quiz.questions) {
        if not q.answered {
            return i;
        }
    }
    return max(0, len(quiz.questions) - 1);
}

impl score_band(score: float) -> str {
    if score >= 0.8 {
        return "strong";
    }
    if score >= 0.5 {
        return "learning";
    }
    return "weak";
}

impl due_text(ts: float) -> str {
    d: any = new(Date);
    left = ts - float(d.getTime()) / 1000.0;
    if left <= 60.0 {
        return "due now";
    }
    if left < 3600.0 {
        return f"in {int(left // 60.0)} min";
    }
    if left < 86400.0 {
        return f"in {int(left // 3600.0)} h";
    }
    days = int(round(left / 86400.0));
    return "tomorrow" if days <= 1 else f"in {days} days";
}

impl QuizResults(summary: QuizSummary, on_again: any, on_home: any) -> JsxElement {
    quiz = summary.quiz;
    answered = [q for q in quiz.questions if q.answered];
    right = len([q for q in answered if q.score >= 0.8]);
    partial = len([q for q in answered if q.score >= 0.5 and q.score < 0.8]);
    band = score_band(quiz.score);
    return <div className="quiz-results">
        <div className="card results-hero">
            <div className={"score-ring " + band} style={{"--p": str(round(quiz.score * 100))}}>
                <span>{pct(quiz.score)}</span>
            </div>
            <div>
                <h2>
                    {"Great work!"
                        if quiz.score >= 0.8
                        else ("Good progress" if quiz.score >= 0.5 else "Keep practicing")}
                </h2>
                <p className="muted">
                    {f"{right} correct, {partial} partly correct, "
                        f"{len(answered) - right - partial} to revisit · {len(answered)} of "
                        f"{len(quiz.questions)} answered"}
                </p>
                <p
                    className="muted small"
                >Mastery and review dates were updated: concepts you got right come back later, the ones you missed come back soon.</p>
                <div className="row-start">
                    <button
                        className="btn btn-primary"
                        onClick={on_again}
                    >Start another quiz</button>
                    <button className="btn btn-ghost" onClick={on_home}>Back to quiz home</button>
                </div>
            </div>
        </div>
        <div className="results-grid">
            <div className="card results-card">
                <h3>Review next</h3>
                {<p className="muted small">Nothing urgent. Everything you studied is on track.</p>
                    if len(summary.review_next) == 0
                    else None}
                <ul className="review-list">
                    {[
                        <li key={c.id}>
                            <span className={"dot " + mastery_band(c.mastery, c.reviews)}></span>
                            <div className="review-main">
                                <strong>{c.name}</strong>
                                <span className="muted small">{mastery_label(
                                        c.mastery, c.reviews
                                    )} · {pct(c.mastery)} · {due_text(c.next_review)}</span>
                            </div>
                        </li>
                        for c in summary.review_next
                    ]}
                </ul>
            </div>
            <div className="card results-card">
                <h3>Your answers</h3>
                <ul className="answer-list">
                    {[
                        <li key={q.id}>
                            <span
                                className={"score-chip " + (score_band(q.score) if q.answered else "")}
                            >{pct(q.score) if q.answered else "—"}</span>
                            <div className="review-main">
                                <strong>{q.concept_name}</strong>
                                <span className="muted small">{q.prompt}</span>
                            </div>
                        </li>
                        for q in quiz.questions
                    ]}
                </ul>
            </div>
        </div>
    </div>;
}

impl QuizTab(course_id: str, on_changed: any) -> JsxElement {
    has home: QuizHome | None = None;
    has error: str = "";
    has phase: str = "home";
    has quiz: QuizView | None = None;
    has index: int = 0;
    has choice: int = -1;
    has draft: str = "";
    has grading: bool = False;
    has answer_error: str = "";
    has start_error: str = "";
    has summary: QuizSummary | None = None;
    has finishing: bool = False;

    async def load {
        try {
            got: QuizHome = await quiz_home(course_id);
            home = got;
            error = "";
            if got.active is not None and phase == "home" {
                quiz = got.active;
                index = first_open(got.active);
                choice = -1;
                draft = "";
                phase = "active";
            }
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async def begin {
        phase = "generating";
        start_error = "";
        try {
            got: QuizStart = await start_quiz(course_id);
            if got.quiz is None {
                start_error = got.error or "The quiz could not be started.";
                phase = "home";
                return;
            }
            quiz = got.quiz;
            index = first_open(got.quiz);
            choice = -1;
            draft = "";
            answer_error = "";
            phase = "active";
        } except RemoteError as err {
            start_error = error_text(err);
            phase = "home";
        }
    }

    async def submit {
        if quiz is None {
            return;
        }
        q = quiz.questions[index];
        if q.kind == "mcq" and choice < 0 {
            answer_error = "Pick an answer first.";
            return;
        }
        grading = True;
        answer_error = "";
        try {
            graded: QuizQuestion = await answer_question(quiz.id, q.id, choice, draft);
            if graded.error != "" {
                answer_error = graded.error;
            } else {
                items = list(quiz.questions);
                items[index] = graded;
                quiz = QuizView(
                    id=quiz.id,
                    status=quiz.status,
                    practice=quiz.practice,
                    created=quiz.created,
                    finished=quiz.finished,
                    score=quiz.score,
                    questions=items,
                );
                await on_changed();
            }
        } except RemoteError as err {
            answer_error = error_text(err);
        }
        grading = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        finishing = True;
        answer_error = "";
        try {
            answered = len([q for q in quiz.questions if q.answered]);
            if answered == 0 {
                await abandon_quiz(quiz.id);
                quiz = None;
                phase = "home";
                finishing = False;
                await load();
                return;
            }
            got: QuizSummary = await finish_quiz(quiz.id);
            summary = got;
            phase = "results";
            await on_changed();
        } except RemoteError as err {
            answer_error = error_text(err);
        }
        finishing = False;
    }

    async def open_past(quiz_id: str) {
        try {
            got: QuizSummary = await quiz_summary(quiz_id);
            summary = got;
            phase = "results";
        } except RemoteError as err {
            start_error = error_text(err);
        }
    }

    async def go_home {
        phase = "home";
        quiz = None;
        summary = None;
        await load();
    }

    async def again {
        summary = None;
        quiz = None;
        await begin();
    }

    def next_question {
        if quiz is None {
            return;
        }
        index = min(index + 1, len(quiz.questions) - 1);
        choice = -1;
        draft = "";
        answer_error = "";
    }

    async can with [course_id] entry {
        home = None;
        phase = "home";
        quiz = None;
        summary = None;
        await load();
    }

    if phase == "generating" {
        return <section className="tab-panel">
            <div className="card quiz-wait">
                <Spinner label="Writing your quiz from your notes…" />
                <p
                    className="muted small"
                >Picking the concepts due for review, weakest first, and writing questions about them.</p>
            </div>
        </section>;
    }

    if phase == "results" and summary is not None {
        return <section className="tab-panel">
            <QuizResults summary={summary} on_again={again} on_home={go_home} />
        </section>;
    }

    if phase == "active" and quiz is not None and len(quiz.questions) > 0 {
        q = quiz.questions[index];
        all_done = len([x for x in quiz.questions if not x.answered]) == 0;
        options: list[any] = [];
        for (i, opt) in enumerate(q.options) {
            state = "";
            if q.answered {
                if opt == q.correct_answer {
                    state = " correct";
                } elif i == q.choice {
                    state = " wrong";
                }
            } elif i == choice {
                state = " chosen";
            }
            options.append(
                <button
                    key={str(i)}
                    className={"option" + state}
                    disabled={q.answered or grading}
                    onClick={lambda { choice = i; }}
                >
                    <span className="option-letter">
                        {LETTERS[i] if i < len(LETTERS) else str(i + 1)}
                    </span>
                    <span>{opt}</span>
                </button>,
            );
        }
        feedback: any = None;
        if q.answered {
            band = score_band(q.score);
            feedback = <div className={"feedback " + band}>
                <div className="feedback-head">
                    <span className={"score-chip " + band}>{pct(q.score)}</span>
                    <strong>
                        {"Correct"
                            if q.score >= 0.8
                            else ("Partly correct" if q.score >= 0.5 else "Not quite")}
                    </strong>
                </div>
                <p>{q.feedback}</p>
                {<ul className="points good">
                    {[<li key={p}>✓ {p}</li> for p in q.correct_points]}
                </ul>
                    if len(q.correct_points) > 0
                    else None}
                {<ul className="points bad">
                    {[<li key={p}>✗ {p}</li> for p in q.missing_points]}
                </ul>
                    if len(q.missing_points) > 0
                    else None}
                {<p className="model-answer"><span>Model answer:</span> {q.correct_answer}</p>
                    if q.kind == "short" and q.correct_answer != ""
                    else None}
            </div>;
        }
        return <section className="tab-panel">
            <div className="quiz-top">
                <div className="quiz-dots" aria-label="Quiz progress">
                    {[
                        <button
                            key={x.id}
                            className={"qdot" + (" current" if i == index else "") + ((" " + score_band(x.score)) if x.answered else "")}
                            onClick={lambda {
                                index = i;
                                choice = -1;
                                draft = "";
                                answer_error = "";
                            }}
                            aria-label={f"Question {i + 1}"}
                        >{str(i + 1)}</button>
                        for (i, x) in enumerate(quiz.questions)
                    ]}
                </div>
                <button className="btn btn-ghost small" onClick={finish} disabled={finishing}>
                    {"Finishing…" if finishing else "End quiz"}
                </button>
            </div>
            {<p
                className="muted small practice-note"
            >No concepts are due right now, so this is a practice quiz on your weakest concepts.</p>
                if quiz.practice
                else None}
            <div className="card question-card">
                <div className="question-meta">
                    <span>Question {index + 1} of {len(quiz.questions)}</span>
                    <span className="chip">{q.concept_name}</span>
                    <span className="muted small">
                        {"Multiple choice" if q.kind == "mcq" else "Short answer"}
                    </span>
                </div>
                <h2 className="question-text">{q.prompt}</h2>
                {<div className="options">{options}</div>
                    if q.kind == "mcq"
                    else <textarea
                        className="answer-box"
                        rows={4}
                        value={q.response if q.answered else draft}
                        disabled={q.answered or grading}
                        placeholder="Type your answer in your own words…"
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    ></textarea>}
                {<Spinner label={"Grading your answer…" if q.kind == "short" else "Checking…"} />
                    if grading
                    else None}
                {<ErrorBox message={answer_error} on_retry={submit} retry_label="Retry" />
                    if answer_error != "" and answer_error != "Pick an answer first."
                    else None}
                {<p className="form-error">{answer_error}</p>
                    if answer_error == "Pick an answer first."
                    else None}
                {feedback}
                <div className="question-actions">
                    {<button
                        className="btn btn-primary"
                        onClick={submit}
                        disabled={grading or (q.kind == "mcq" and choice < 0) or (q.kind == "short" and draft.strip() == "")}
                    >{"Check answer" if q.kind == "mcq" else "Submit answer"}</button>
                        if not q.answered
                        else None}
                    {<button
                        className="btn btn-ghost"
                        onClick={next_question}
                        disabled={grading}
                    >Skip</button>
                        if not q.answered and index < len(quiz.questions) - 1
                        else None}
                    {<button
                        className="btn btn-primary"
                        onClick={next_question}
                    >Next question →</button>
                        if q.answered and index < len(quiz.questions) - 1 and not all_done
                        else None}
                    {<button className="btn btn-primary" onClick={finish} disabled={finishing}>
                        {"Finishing…" if finishing else "See results"}
                    </button>
                        if all_done or (q.answered and index == len(quiz.questions) - 1)
                        else None}
                </div>
            </div>
        </section>;
    }

    if error != "" and home is None {
        return <section className="tab-panel">
            <ErrorBox message={error} on_retry={load} />
        </section>;
    }
    if home is None {
        return <section className="tab-panel"><Spinner label="Loading quizzes…" /></section>;
    }
    if home.concept_count == 0 {
        return <section className="tab-panel">
            <EmptyState
                icon="🧠"
                title="Nothing to quiz yet"
                text="Upload notes first. Once StudyGraph has found concepts, you can take quizzes on the ones that need review."
            />
        </section>;
    }

    return <section className="tab-panel">
        <div className="card quiz-hero">
            <div>
                <h2>
                    {f"{home.due_count} concepts due for review"
                        if home.due_count > 0
                        else "You're all caught up"}
                </h2>
                <p className="muted">
                    {"A quiz picks up to 10 concepts that are due, weakest first, and mixes "
                        "multiple-choice and short-answer questions written from your notes."
                        if home.due_count > 0
                        else "Nothing is due right now. You can still take a practice quiz on your "
                            "weakest concepts."}
                </p>
            </div>
            <button className="btn btn-primary btn-lg" onClick={begin}>
                {"Start quiz" if home.due_count > 0 else "Practice quiz"}
            </button>
        </div>
        {<ErrorBox message={start_error} on_retry={begin} /> if start_error != "" else None}
        <div className="how-card card">
            <h3>How review scheduling works</h3>
            <ul className="muted small">
                <li
                >Each answer is scored from 0 to 1. Mastery moves halfway toward your latest score.</li>
                <li
                >Score 0.8 or more: the gap before the next review grows (1 day, then ×2.5 each time).</li>
                <li
                >Score 0.5 to 0.8: it grows slowly. Below 0.5: the concept comes back in 10 minutes.</li>
            </ul>
        </div>
        <div className="section-head"><h2>Recent quizzes</h2></div>
        {<p className="muted">No quizzes yet. Your results will show up here.</p>
            if len(home.recent) == 0
            else None}
        <ul className="recent-list">
            {[
                <li key={b.id} className="card recent-row" onClick={lambda { open_past(b.id) }}>
                    <span className={"score-chip " + score_band(b.score)}>{pct(b.score)}</span>
                    <div className="review-main">
                        <strong>{when(b.finished or b.created)}</strong>
                        <span className="muted small">{str(b.count)} questions{" · practice"
                                if b.practice
                                else ""}</span>
                    </div>
                    <span className="muted">›</span>
                </li>
                for b in home.recent
            ]}
        </ul>
    </section>;
}

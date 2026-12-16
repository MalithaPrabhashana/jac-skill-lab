impl ReviewList(items: list[ConceptInfo]) -> JsxElement {
    return <ul className="review-list">
        {[
            <li key={c.id}>
                <span
                    className="course-dot"
                    style={{"background": mastery_color(c.mastery)}}
                ></span>
                <span className="review-name">{c.name}</span>
                <span className="muted small">{when_due(c.next_review)}</span>
                <MasteryBadge m={c.mastery} />
            </li>
            for c in items
        ]}
    </ul>;
}

impl QuizTab(courseId: str, onGo: any, onChanged: any) -> JsxElement {
    has overview: QuizOverview | None = None;
    has loading: bool = True;
    has error: str = "";
    has quiz: QuizView | None = None;
    has starting: bool = False;
    has startError: str = "";
    has current: int = 0;
    has choice: int = -1;
    has written: str = "";
    has grades: dict[int, GradeView] = {};
    has grading: bool = False;
    has gradeError: str = "";
    has finishing: bool = False;
    has finishError: str = "";
    has result: QuizResult | None = None;

    async def load(resume: bool = False) {
        loading = True;
        error = "";
        try {
            got: QuizOverview = await quiz_overview(courseId);
            overview = got;
            if resume and got.open is not None {
                open_quiz(got.open);
            }
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    def open_quiz(q: QuizView) {
        g: dict[int, GradeView] = {};
        for gv in q.grades {
            g[gv.index] = gv;
        }
        first = 0;
        for qq in q.questions {
            if qq.answered and first == qq.index {
                first = qq.index + 1;
            }
        }
        quiz = q;
        grades = g;
        current = min(first, len(q.questions) - 1);
        choice = -1;
        written = "";
        result = None;
    }

    async def begin {
        starting = True;
        startError = "";
        result = None;
        try {
            got: QuizView = await start_quiz(courseId);
            if got.error != "" {
                startError = got.error;
            } else {
                open_quiz(got);
            }
        } except RemoteError as e {
            startError = error_text(e);
        }
        starting = False;
    }

    async def submit {
        if quiz is None {
            return;
        }
        q = quiz.questions[current];
        response = str(choice) if q.kind == "mcq" else written;
        if q.kind == "mcq" and choice < 0 {
            gradeError = "Pick an answer first.";
            return;
        }
        grading = True;
        gradeError = "";
        try {
            got: GradeView = await answer_question(courseId, quiz.id, current, response);
            if got.error != "" {
                gradeError = got.error;
            } else {
                g = dict(grades);
                g[current] = got;
                grades = g;
            }
        } except RemoteError as e {
            gradeError = error_text(e);
        }
        grading = False;
    }

    def next_question {
        if quiz is None {
            return;
        }
        current = min(current + 1, len(quiz.questions) - 1);
        choice = -1;
        written = "";
        gradeError = "";
    }

    async def finish {
        if quiz is None {
            return;
        }
        finishing = True;
        finishError = "";
        try {
            got: QuizResult = await finish_quiz(courseId, quiz.id);
            result = got;
            quiz = None;
            await onChanged();
        } except RemoteError as e {
            finishError = error_text(e);
        }
        finishing = False;
    }

    async def back_to_start {
        result = None;
        quiz = None;
        await load();
    }

    async can with entry {
        await load(True);
    }

    if loading {
        return <Spinner label="Loading quizzes" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={lambda { load(False) }} />;
    }

    if result is not None {
        r = result;
        tone = "strong" if r.score >= 0.75 else ("learning" if r.score >= 0.4 else "weak");
        return <div className="quiz-results">
            <section className="panel result-hero">
                <div className={"score-ring ring-" + tone}><span>{pct(r.score)}</span></div>
                <div>
                    <h2>Quiz complete</h2>
                    <p
                        className="muted"
                    >You answered {r.answered} of {r.total} questions. Your mastery scores and review dates have been updated.</p>
                    <div className="row">
                        <button className="btn btn-primary" onClick={begin} disabled={starting}>
                            {"Writing quiz…" if starting else "Start another quiz"}
                        </button>
                        <button
                            className="btn"
                            onClick={lambda { onGo("map"); }}
                        >Open concept map</button>
                        <button className="btn btn-ghost" onClick={back_to_start}>Done</button>
                    </div>
                    {<ErrorBox message={startError} onRetry={begin} />
                        if startError != ""
                        else None}
                </div>
            </section>
            <div className="two-col">
                <section className="panel">
                    <h3>How each concept went</h3>
                    <ul className="result-list">
                        {[
                            <li key={c.concept_id + str(i)}>
                                <span
                                    className={"result-mark " + ("ok" if c.score >= 0.6 else "bad")}
                                >{"✓" if c.score >= 0.6 else "✗"}</span>
                                <span className="review-name">{c.name}</span>
                                <span className="muted small">{pct(c.before)} → <strong
                                        style={{"color": mastery_color(c.after)}}
                                    >{pct(c.after)}</strong></span>
                                <span className="muted small">{when_due(c.next_review)}</span>
                            </li>
                            for (i, c) in enumerate(r.results)
                        ]}
                    </ul>
                </section>
                <section className="panel">
                    <h3>Review these next</h3>
                    <p className="muted small">Your weakest concepts and the ones due soonest.</p>
                    <ReviewList items={r.review_next} />
                </section>
            </div>
        </div>;
    }

    if quiz is not None {
        qz = quiz;
        total = len(qz.questions);
        q = qz.questions[current];
        g = grades.get(current, None);
        answered_count = len(grades);
        all_done = answered_count >= total;
        body: any = None;
        if q.kind == "mcq" {
            body = <div className="options" role="radiogroup">
                {[
                    <button
                        key={str(i)}
                        role="radio"
                        aria-checked={choice == i}
                        disabled={g is not None or grading}
                        className={"option" + (" picked" if (choice == i or (g is not None and q.response == str(i))) else "") + (" right" if (g is not None and g.correct_answer == opt) else "") + (" wrong" if (g is not None and q.response == str(i) and g.correct_answer != opt and not g.correct) else "")}
                        onClick={lambda { choice = i; }}
                    >
                        <span className="option-letter">{"ABCDEFGH"[i]}</span>
                        <span>{opt}</span>
                    </button>
                    for (i, opt) in enumerate(q.options)
                ]}
            </div>;
        } else {
            body = <div className="short-answer">
                <textarea
                    rows={4}
                    placeholder="Write your answer in your own words…"
                    value={q.response if g is not None and written == "" else written}
                    disabled={g is not None or grading}
                    onInput={lambda (e: any) { written = e.target.value; }}
                ></textarea>
            </div>;
        }
        feedback: any = None;
        if g is not None {
            feedback = <div
                className={"feedback " + ("fb-good" if g.correct else ("fb-part" if g.score > 0 else "fb-bad"))}
                role="status"
            >
                <div className="fb-head">
                    <strong>
                        {"Correct"
                            if g.score >= 0.95
                            else (
                                "Mostly right"
                                    if g.correct
                                    else ("Partly right" if g.score > 0 else "Not quite")
                            )}
                    </strong>
                    <span className="badge badge-neutral">score {round(g.score, 2)}</span>
                </div>
                {<p><strong>Answer:</strong> {g.correct_answer}</p>
                    if g.correct_answer != ""
                    else None}
                {<div className="fb-points">
                    <span className="fb-label">What you got right</span>
                    <ul>{[<li key={p}>{p}</li> for p in g.right_points]}</ul>
                </div>
                    if len(g.right_points) > 0
                    else None}
                {<div className="fb-points">
                    <span className="fb-label">Missing or wrong</span>
                    <ul>{[<li key={p}>{p}</li> for p in g.missing_points]}</ul>
                </div>
                    if len(g.missing_points) > 0
                    else None}
                {<p className="fb-text">{g.feedback}</p> if g.feedback != "" else None}
            </div>;
        }
        return <div className="quiz-run">
            <div className="quiz-top">
                <span className="muted">Question {current + 1} of {total}</span>
                <div className="dots">
                    {[
                        <button
                            key={str(qq.index)}
                            className={"qdot" + (" on" if qq.index == current else "") + (" done" if qq.index in grades else "")}
                            style={{"background": (mastery_color(grades[qq.index].score) if qq.index in grades else None)}}
                            onClick={lambda {
                                current = qq.index;
                                choice = -1;
                                written = "";
                                gradeError = "";
                            }}
                            aria-label={f"Go to question {qq.index + 1}"}
                        ></button>
                        for qq in qz.questions
                    ]}
                </div>
            </div>
            <section className="panel question">
                <div className="row">
                    <span className="chip">{q.concept_name}</span>
                    <span className="muted small">
                        {"Multiple choice" if q.kind == "mcq" else "Short answer · graded by AI"}
                    </span>
                </div>
                <h2 className="prompt">{q.prompt}</h2>
                {body}
                {<Spinner label={"Grading your answer…" if q.kind == "short" else "Checking…"} />
                    if grading
                    else None}
                {<ErrorBox
                    message={gradeError}
                    onRetry={submit if gradeError.startswith("The AI") else None}
                />
                    if gradeError != ""
                    else None}
                {feedback}
                <div className="quiz-actions">
                    {<button
                        className="btn btn-primary"
                        onClick={submit}
                        disabled={grading or (q.kind == "mcq" and choice < 0)}
                    >Submit answer</button>
                        if g is None
                        else None}
                    {<button
                        className="btn btn-ghost"
                        onClick={next_question}
                        disabled={grading}
                    >Skip</button>
                        if (g is None and current < total - 1)
                        else None}
                    {<button
                        className="btn btn-primary"
                        onClick={next_question}
                    >Next question →</button>
                        if (g is not None and current < total - 1)
                        else None}
                    <span className="spacer"></span>
                    {<button
                        className={"btn " + ("btn-primary" if all_done else "btn-ghost")}
                        onClick={finish}
                        disabled={finishing or answered_count == 0}
                    >
                        {"Finishing…"
                            if finishing
                            else ("See results" if all_done else "Finish early")}
                    </button>
                        if (all_done or answered_count > 0)
                        else None}
                </div>
                {<ErrorBox message={finishError} onRetry={finish} /> if finishError != "" else None}
            </section>
            {<p
                className="muted small"
            >Fewer than 10 concepts were due, so this quiz also includes your weakest concepts that are not due yet.</p>
                if qz.extra
                else None}
        </div>;
    }

    ov = overview;
    if ov is None or ov.total == 0 {
        return <EmptyState
            icon="🧠"
            title="Nothing to quiz yet"
            text="Upload notes first. Once StudyGraph has found concepts in them, quizzes will target the ones you know least."
        >
            <button
                className="btn btn-primary"
                onClick={lambda { onGo("notes"); }}
            >Go to Notes</button>
        </EmptyState>;
    }
    return <div className="quiz-start">
        <section className="panel start-hero">
            <div>
                <h2>Ready to practise?</h2>
                <p className="muted">{f"{ov.due} of {ov.total} concepts are due for review."
                        if ov.due > 0
                        else f"Nothing is due right now — a quiz will cover your "
                            f"{min(10, ov.total)} weakest "
                            f"concepts."} Each quiz has up to 10 questions, weakest first, mixing multiple choice and short answers written from your notes.</p>
            </div>
            <button className="btn btn-primary btn-big" onClick={begin} disabled={starting}>
                {"Writing your quiz…" if starting else "Start quiz"}
            </button>
        </section>
        {<Spinner label="The AI is writing questions from your notes. This takes a few seconds…" />
            if starting
            else None}
        {<ErrorBox message={startError} onRetry={begin} /> if startError != "" else None}
        <div className="two-col">
            <section className="panel">
                <h3>Up next</h3>
                <ReviewList items={ov.review_next} />
            </section>
            <section className="panel">
                <h3>Past quizzes</h3>
                {<ul className="history">
                    {[
                        <li key={h.id}>
                            <span>{short_date(h.created)}</span>
                            <span className="muted small">{h.total} questions</span>
                            <span className={"badge badge-" + mastery_level(h.score)}>
                                {pct(h.score)}
                            </span>
                        </li>
                        for h in ov.history
                    ]}
                </ul>
                    if len(ov.history) > 0
                    else <p className="muted">No quizzes yet. Your results will appear here.</p>}
            </section>
        </div>
    </div>;
}

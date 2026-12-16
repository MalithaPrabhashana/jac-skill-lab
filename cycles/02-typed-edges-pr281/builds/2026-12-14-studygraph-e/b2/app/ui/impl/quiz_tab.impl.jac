impl pct(x: float) -> str {
    return str(int(round(x * 100.0))) + "%";
}

impl when_label(due: float, reviews: int) -> str {
    if reviews == 0 {
        return "not reviewed yet";
    }
    secs = due - Date.now() / 1000.0;
    if secs <= 0.0 {
        return "due now";
    }
    if secs < 3600.0 {
        return "in " + str(int(secs / 60.0) + 1) + " min";
    }
    if secs < 86400.0 {
        return "in " + str(int(secs / 3600.0) + 1) + " h";
    }
    return "in " + str(int(secs / 86400.0 + 0.5)) + " days";
}

impl day_label(t: float) -> str {
    d: any = new(Date, t * 1000.0);
    return str(d.toLocaleDateString(None, {"month": "short", "day": "numeric"}))
        + ", "
        + str(d.toLocaleTimeString(None, {"hour": "2-digit", "minute": "2-digit"}));
}

impl score_tone(s: float) -> str {
    if s >= 0.85 {
        return "strong";
    }
    if s >= 0.6 {
        return "learning";
    }
    return "weak";
}

impl QuizTab(course_id: str, onChanged: Callable[[], any]) -> JsxElement {
    has overview: QuizOverview | None = None;
    has quiz: QuizView | None = None;
    has result: QuizResult | None = None;
    has loading: bool = True;
    has error: str = "";
    has starting: bool = False;
    has startError: str = "";
    has current: int = 0;
    has choice: int = -1;
    has draft: str = "";
    has grading: bool = False;
    has gradeError: str = "";
    has finishing: bool = False;

    async def load {
        error = "";
        try {
            ov: QuizOverview = await quiz_overview(course_id);
            overview = ov;
            active: QuizView | None = await get_active_quiz(course_id);
            quiz = active;
            if active is not None {
                first_open = len(active.questions);
                for q in active.questions {
                    if not q.answered and q.position < first_open {
                        first_open = q.position;
                    }
                }
                current = min(first_open, len(active.questions) - 1);
            }
        } except Exception as e {
            error = message_of(e);
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        result = None;
        await load();
    }

    async def start {
        starting = True;
        startError = "";
        result = None;
        try {
            made: QuizView = await start_quiz(course_id);
            quiz = made;
            current = 0;
            choice = -1;
            draft = "";
        } except Exception as e {
            startError = message_of(e);
        }
        starting = False;
    }

    async def submit {
        if quiz is None {
            return;
        }
        q = quiz.questions[current];
        given = str(choice) if q.kind == "multiple_choice" else draft;
        if q.kind == "multiple_choice" and choice < 0 {
            gradeError = "Pick one of the options.";
            return;
        }
        if q.kind != "multiple_choice" and draft.strip() == "" {
            gradeError = "Write your answer first.";
            return;
        }
        grading = True;
        gradeError = "";
        try {
            graded: QuestionView = await answer_question(course_id, quiz.id, q.position, given);
            updated = [graded if x.position == graded.position else x for x in quiz.questions];
            quiz = QuizView(
                id=quiz.id,
                status=quiz.status,
                created=quiz.created,
                finished=quiz.finished,
                practice=quiz.practice,
                score=quiz.score,
                answered=quiz.answered + 1,
                questions=updated,
            );
        } except Exception as e {
            gradeError = message_of(e);
        }
        grading = False;
    }

    def next_question {
        if quiz is not None and current + 1 < len(quiz.questions) {
            current = current + 1;
            choice = -1;
            draft = "";
            gradeError = "";
        }
    }

    async def finish {
        if quiz is None {
            return;
        }
        finishing = True;
        gradeError = "";
        try {
            got: QuizResult = await finish_quiz(course_id, quiz.id);
            result = got;
            quiz = None;
            onChanged();
            ov: QuizOverview = await quiz_overview(course_id);
            overview = ov;
        } except Exception as e {
            gradeError = message_of(e);
        }
        finishing = False;
    }

    async def quit {
        if quiz is None {
            return;
        }
        if not window.confirm("Stop this quiz? Answers you already gave still count.") {
            return;
        }
        try {
            await abandon_quiz(course_id, quiz.id);
            quiz = None;
            onChanged();
            await load();
        } except Exception as e {
            gradeError = message_of(e);
        }
    }

    if loading {
        return <Spinner label="Loading quizzes…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={lambda { load() }} />;
    }

    if result is not None {
        return <QuizResults
            result={result}
            course_id={course_id}
            onAgain={lambda { start() }}
            starting={starting}
        />;
    }

    if quiz is not None and len(quiz.questions) > 0 {
        q = quiz.questions[current];
        total = len(quiz.questions);
        done_count = len([x for x in quiz.questions if x.answered]);
        all_done = done_count == total;
        return <div className="quiz">
            <div className="quiz-head">
                <div>
                    <div className="muted small">
                        {"Practice quiz: nothing was due, so these are your weakest concepts"
                            if quiz.practice
                            else "Review quiz: concepts due for review, weakest first"}
                    </div>
                    <strong>Question {current + 1} of {total}</strong>
                </div>
                <button className="btn btn-ghost btn-small" onClick={quit}>Stop quiz</button>
            </div>
            <div className="quiz-steps" aria-hidden="true">
                {[
                    <span
                        key={x.position}
                        className={"step" + (" cur" if x.position == q.position else "") + (" " + score_tone(x.score) if x.answered else "")}
                    />
                    for x in quiz.questions
                ]}
            </div>
            <div className="question card">
                <div className="q-meta">
                    <span className="pill">{q.concept}</span>
                    <span className="muted small cap">{q.difficulty} · {"multiple choice"
                            if q.kind == "multiple_choice"
                            else "short answer"}</span>
                </div>
                <h2 className="q-prompt">{q.prompt}</h2>
                {<div className="options" role="radiogroup">
                    {[
                        <button
                            key={i}
                            role="radio"
                            aria-checked={choice == i or (q.answered and q.user_answer == str(i))}
                            disabled={q.answered or grading}
                            className={"option" + (" picked" if (choice == i and not q.answered) or (q.answered and q.user_answer == str(i)) else "") + (" right" if q.answered and i == q.correct_option else "") + (" wrong" if q.answered and q.user_answer == str(i) and i != q.correct_option else "")}
                            onClick={lambda { choice = i; }}
                        >
                            <span className="letter">
                                {LETTERS[i] if i < len(LETTERS) else str(i + 1)}
                            </span>
                            <span>{q.options[i]}</span>
                        </button>
                        for i in range(len(q.options))
                    ]}
                </div>
                    if q.kind == "multiple_choice"
                    else None}
                {<textarea
                    className="answer-box"
                    rows={4}
                    placeholder="Type your answer in a sentence or two…"
                    value={q.user_answer if q.answered else draft}
                    disabled={q.answered or grading}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                    if q.kind != "multiple_choice"
                    else None}
                {<ErrorBox message={gradeError} onRetry={lambda { submit() }} />
                    if gradeError != "" and not q.answered
                    else None}
                {<div className="q-actions">
                    <button className="btn btn-primary" onClick={submit} disabled={grading}>
                        {("Grading…" if q.kind != "multiple_choice" else "Checking…")
                            if grading
                            else "Check answer"}
                    </button>
                </div>
                    if not q.answered
                    else None}
                {<div className={"feedback " + score_tone(q.score)} role="status">
                    <div className="feedback-head">
                        <strong>
                            {"Correct"
                                if q.score >= 0.85
                                else ("Partly right" if q.score >= 0.4 else "Not quite")}
                        </strong>
                        <span className="score">Score {pct(q.score)}</span>
                    </div>
                    <p className="pre">{q.feedback}</p>
                    {<p className="model-answer">
                        <span className="muted small">Model answer from your notes</span>
                        <br />
                        {q.model_answer}
                    </p>
                        if q.kind != "multiple_choice" and q.model_answer != ""
                        else None}
                    <div className="muted small">Mastery of {q.concept}: {pct(
                            q.mastery_before
                        )} → <strong>{pct(q.mastery_after)}</strong></div>
                </div>
                    if q.answered
                    else None}
                {<div className="q-actions">
                    {<button
                        className="btn btn-primary"
                        onClick={lambda { next_question(); }}
                    >Next question →</button>
                        if current + 1 < total
                        else None}
                    {<button className="btn btn-primary" onClick={finish} disabled={finishing}>
                        {"Saving…" if finishing else "See results"}
                    </button>
                        if all_done
                        else None}
                    {<button
                        className="btn btn-ghost"
                        onClick={finish}
                        disabled={finishing}
                    >Finish early</button>
                        if not all_done and current + 1 >= total
                        else None}
                </div>
                    if q.answered
                    else None}
            </div>
        </div>;
    }

    due = overview.due_count if overview is not None else 0;
    count = overview.concept_count if overview is not None else 0;
    recent = overview.recent if overview is not None else [];

    if count == 0 {
        return <EmptyState
            icon="🧠"
            title="Nothing to quiz yet"
            text="Upload your first notes in the Notes tab. Once concepts are extracted, quizzes target the ones you know least."
        >
            <Link
                to={"/course/" + course_id + "/notes"}
                className="btn btn-primary"
            >Go to Notes</Link>
        </EmptyState>;
    }

    return <div className="quiz-start">
        <div className="start-card card">
            <div className="start-icon" aria-hidden="true">🎯</div>
            <div className="start-text">
                <h2>{"Ready for review" if due > 0 else "You're all caught up"}</h2>
                <p className="muted">
                    {(
                        str(due)
                        + " of "
                        + str(count)
                        + " concepts are due. A quiz picks up to 10 due concepts, weakest first, "
                            "with a mix of multiple-choice and short-answer questions written from "
                            "your notes."
                    )
                        if due > 0
                        else "No concepts are due right now. You can still take a practice quiz on "
                            "your weakest concepts."}
                </p>
            </div>
            <button className="btn btn-primary" onClick={start} disabled={starting}>
                {"Writing your quiz…"
                    if starting
                    else ("Start quiz" if due > 0 else "Practice anyway")}
            </button>
        </div>
        {<div className="card writing">
            <Spinner
                label="The AI is writing questions from your notes. This takes a few seconds…"
            />
        </div>
            if starting
            else None}
        {<ErrorBox message={startError} onRetry={lambda { start() }} />
            if startError != ""
            else None}
        <h3 className="section-title">How reviews are scheduled</h3>
        <p
            className="muted small"
        >Each answer scores 0 to 1. Mastery moves halfway toward your latest score. Below 0.6 the concept comes back in 10 minutes; 0.6 to 0.85 waits 1.5× longer than last time (at least a day); 0.85 or more waits 2.5× longer.</p>
        <h3 className="section-title">Recent quizzes</h3>
        {<p className="muted small">No quizzes yet.</p> if len(recent) == 0 else None}
        <ul className="recent-list">
            {[
                <li key={r.id} className="card">
                    <span>{day_label(r.finished)}</span>
                    <span className="muted small">{r.questions} questions</span>
                    <span className={"score-chip " + score_tone(r.score)}>{pct(r.score)}</span>
                </li>
                for r in recent
            ]}
        </ul>
    </div>;
}

impl QuizResults(
    result: QuizResult, course_id: str, onAgain: Callable[[], any], starting: bool
) -> JsxElement {
    s = result.quiz.score;
    return <div className="results">
        <div className="results-hero card">
            <div className={"big-score " + score_tone(s)}>{pct(s)}</div>
            <div>
                <h2>
                    {"Great work!"
                        if s >= 0.85
                        else ("Good progress" if s >= 0.6 else "Keep going")}
                </h2>
                <p
                    className="muted"
                >{result.correct} of {result.total} answers were correct or mostly correct. Your mastery scores and review dates have been updated.</p>
            </div>
        </div>
        <div className="results-grid">
            <div className="card pad-card">
                <h3>Mastery changes</h3>
                <ul className="change-list">
                    {[
                        <li key={m.concept_id}>
                            <span className="name">{m.name}</span>
                            <span className={"score-chip " + score_tone(m.score)}>
                                {pct(m.score)}
                            </span>
                            <span className="muted small">{pct(m.before)} → <strong>
                                    {pct(m.after)}
                                </strong></span>
                        </li>
                        for m in result.changes
                    ]}
                </ul>
            </div>
            <div className="card pad-card">
                <h3>Review next</h3>
                <p className="muted small">The concepts that are due soonest and weakest.</p>
                <ul className="change-list">
                    {[
                        <li key={r.id}>
                            <span className="name">{r.name}</span>
                            <span className="muted small">{pct(r.mastery)} · {when_label(
                                    r.due, r.reviews
                                )}</span>
                        </li>
                        for r in result.review_next
                    ]}
                </ul>
            </div>
        </div>
        <div className="row-end">
            <Link to={"/course/" + course_id + "/map"} className="btn">Open concept map</Link>
            <button className="btn btn-primary" onClick={lambda { onAgain(); }} disabled={starting}>
                {"Writing…" if starting else "Start another quiz"}
            </button>
        </div>
    </div>;
}

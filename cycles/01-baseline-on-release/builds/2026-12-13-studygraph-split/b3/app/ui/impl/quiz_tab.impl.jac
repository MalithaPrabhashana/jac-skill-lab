impl first_open(q: QuizView) -> int {
    for x in q.questions {
        if not x.answered {
            return x.index;
        }
    }
    return max(len(q.questions) - 1, 0);
}

impl score_class(score: float) -> str {
    if score >= 0.75 {
        return "good";
    }
    if score >= 0.4 {
        return "mid";
    }
    return "bad";
}

impl nice_date(d: str) -> str {
    if d == "" {
        return "";
    }
    return d[:10];
}

impl QuizTab(course_id: str) -> JsxElement {
    has phase: str = "loading";
    has home: QuizHome | None = None;
    has quiz: QuizView | None = None;
    has result: QuizResult | None = None;
    has error: str = "";
    has starting: bool = False;
    has start_error: str = "";
    has current: int = 0;
    has picked: int = -1;
    has draft: str = "";
    has grading: bool = False;
    has grade_error: str = "";
    has finishing: bool = False;
    has finish_error: str = "";

    async def load_home {
        phase = "loading";
        error = "";
        try {
            got = await quiz_home(course_id);
            home = got;
            if got.active is not None {
                quiz = got.active;
                current = first_open(got.active);
                picked = -1;
                draft = "";
                phase = "quiz";
            } else {
                phase = "home";
            }
        } except RemoteError as e {
            error = e.detail;
            phase = "error";
        }
    }

    async can with entry {
        await load_home();
    }

    async def start(practice: bool) {
        starting = True;
        start_error = "";
        try {
            made = await start_quiz(course_id, practice);
            quiz = made;
            current = first_open(made);
            picked = -1;
            draft = "";
            phase = "quiz";
        } except RemoteError as e {
            start_error = e.detail;
        }
        starting = False;
    }

    async def submit(answer: str) {
        if quiz is None {
            return;
        }
        grading = True;
        grade_error = "";
        try {
            qv = await answer_question(course_id, quiz.id, current, answer);
            quiz = QuizView(
                id=quiz.id,
                created=quiz.created,
                finished=quiz.finished,
                questions=[qv if q.index == qv.index else q for q in quiz.questions],
            );
        } except RemoteError as e {
            grade_error = e.detail;
        }
        grading = False;
    }

    async def submit_current {
        if quiz is None {
            return;
        }
        q = quiz.questions[current];
        if q.kind == "mcq" {
            if picked < 0 {
                return;
            }
            await submit(str(picked));
        } else {
            await submit(draft);
        }
    }

    def go_next {
        current = current + 1;
        picked = -1;
        draft = "";
        grade_error = "";
    }

    async def finish {
        if quiz is None {
            return;
        }
        finishing = True;
        finish_error = "";
        try {
            result = await finish_quiz(course_id, quiz.id);
            quiz = None;
            phase = "results";
        } except RemoteError as e {
            finish_error = e.detail;
        }
        finishing = False;
    }

    async def quit {
        if quiz is None {
            return;
        }
        if not window.confirm(
            "Quit this quiz? Answers so far are thrown away and nothing is scheduled."
        ) {
            return;
        }
        try {
            await abandon_quiz(course_id, quiz.id);
            quiz = None;
            await load_home();
        } except RemoteError as e {
            finish_error = e.detail;
        }
    }

    async def open_result(qid: str) {
        try {
            result = await quiz_result(course_id, qid);
            phase = "results";
        } except RemoteError as e {
            error = e.detail;
            phase = "error";
        }
    }

    if phase == "loading" {
        return <Spinner label="Loading quizzes..." />;
    }
    if phase == "error" {
        return <ErrorBox message={error} retry={load_home} />;
    }
    if phase == "results" and result is not None {
        return <ResultsView result={result} course_id={course_id} back={load_home} />;
    }
    if phase == "quiz" and quiz is not None {
        q = quiz.questions[current];
        answered_count = len([x for x in quiz.questions if x.answered]);
        is_last = current >= len(quiz.questions) - 1;
        return <div className="quiz-wrap stack">
            <div className="row spread">
                <span className="muted small">Question {current + 1} of {len(
                        quiz.questions
                    )} · {q.concept}</span>
                <button className="btn ghost small" onClick={quit}>Quit quiz</button>
            </div>
            <ProgressBar percent={int(answered_count * 100 / max(len(quiz.questions), 1))} />
            <div className="card stack">
                <div className="row" style={{"gap": "6px"}}>
                    <span className="badge info">
                        {"Multiple choice" if q.kind == "mcq" else "Short answer"}
                    </span>
                </div>
                <h2 style={{"margin": "0"}}>{q.prompt}</h2>
                {<div>
                    {[
                        <button
                            key={str(i)}
                            className={"choice" + (" right" if q.answered and i == q.correct_index else (" wrong" if q.answered and str(i) == q.answer else (" picked" if not q.answered and i == picked else "")))}
                            disabled={q.answered or grading}
                            onClick={lambda { picked = i; }}
                        >{"ABCDEFGH"[i]}. {choice}</button>
                        for (i, choice) in enumerate(q.choices)
                    ]}
                </div>
                    if q.kind == "mcq"
                    else None}
                {<div className="stack" style={{"gap": "6px"}}>
                    <textarea
                        className="textarea"
                        placeholder="Write your answer in a sentence or two..."
                        value={draft}
                        disabled={grading}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                        aria-label="Your answer"
                    ></textarea>
                </div>
                    if q.kind == "short" and not q.answered
                    else None}
                {<div className="note-text" style={{"maxHeight": "none"}}>
                    <strong>Your answer: </strong>
                    {q.answer or "(no answer)"}
                </div>
                    if q.kind == "short" and q.answered
                    else None}
                {<ErrorBox message={grade_error} retry={submit_current} />
                    if grade_error != ""
                    else None}
                {<Spinner
                    label={"Grading your answer..." if q.kind == "short" else "Checking..."}
                />
                    if grading
                    else None}
                {<div className={"feedback " + score_class(q.score)}>
                    <div className="row spread">
                        <strong>
                            {"Correct!"
                                if q.score >= 0.75
                                else ("Partly right" if q.score >= 0.4 else "Not quite")}
                        </strong>
                        <span className="badge">{f"Score {q.score:.2f}"}</span>
                    </div>
                    {<p style={{"margin": "6px 0 0"}}>✅ {q.right_points}</p>
                        if q.right_points != ""
                        else None}
                    {<p style={{"margin": "6px 0 0"}}>➕ {q.missing_points}</p>
                        if q.missing_points != ""
                        else None}
                    {<p style={{"margin": "6px 0 0"}}>{q.feedback}</p>
                        if q.feedback != ""
                        else None}
                    {<p
                        className="muted small"
                        style={{"margin": "6px 0 0"}}
                    >Model answer: {q.expected}</p>
                        if q.kind == "short" and q.expected != ""
                        else None}
                </div>
                    if q.answered
                    else None}
                <div className="row spread">
                    <div className="row">
                        {<button
                            className="btn ghost small"
                            disabled={current == 0}
                            onClick={lambda {
                                current = current - 1;
                                picked = -1;
                                draft = "";
                            }}
                        >← Previous</button>
                            if current > 0
                            else None}
                    </div>
                    <div className="row">
                        {<button
                            className="btn"
                            disabled={grading}
                            onClick={lambda { submit("") }}
                        >I don't know</button>
                            if not q.answered and q.kind == "short"
                            else None}
                        {<button
                            className="btn primary"
                            disabled={grading or (q.kind == "mcq" and picked < 0) or (q.kind == "short" and draft.strip() == "")}
                            onClick={submit_current}
                        >Check answer</button>
                            if not q.answered
                            else None}
                        {<button className="btn primary" onClick={go_next}>Next question →</button>
                            if q.answered and not is_last
                            else None}
                        {<button className="btn primary" disabled={finishing} onClick={finish}>
                            {"Saving results..." if finishing else "See results"}
                        </button>
                            if q.answered and is_last
                            else None}
                    </div>
                </div>
                {<ErrorBox message={finish_error} retry={finish} /> if finish_error != "" else None}
            </div>
            {<p className="muted small" style={{"textAlign": "center"}}>{answered_count} of {len(
                    quiz.questions
                )} answered. <button
                    className="btn ghost small"
                    disabled={finishing}
                    onClick={finish}
                >Finish early</button></p>
                if answered_count > 0 and answered_count < len(quiz.questions)
                else None}
        </div>;
    }
    if home is None {
        return <Spinner />;
    }
    if home.concept_count == 0 {
        return <EmptyState
            icon="📝"
            title="Nothing to quiz yet"
            text="Upload your first notes to get started. Once StudyGraph has found the concepts in them, you can quiz yourself here."
        >
            <Link className="btn primary" to={f"/course/{course_id}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }
    return <div className="quiz-wrap stack">
        <div className="card stack" style={{"textAlign": "center", "alignItems": "center"}}>
            <div style={{"fontSize": "2.4rem"}}>🎯</div>
            <h2>
                {f"{home.due_count} concepts due for review"
                    if home.due_count > 0
                    else "You're all caught up!"}
            </h2>
            <p className="muted" style={{"maxWidth": "460px"}}>
                {"Start a quiz of up to 10 concepts that are due, weakest first. Questions mix "
                    "multiple choice and short answers, written only from your notes."
                    if home.due_count > 0
                    else f"Nothing is due right "
                        f"now{' — next review ' + home.next_due if home.next_due != '' else ''}. "
                        f"You can still practise your weakest concepts."}
            </p>
            {<ErrorBox message={start_error} retry={lambda { start(home.due_count == 0) }} />
                if start_error != ""
                else None}
            <button
                className="btn primary"
                disabled={starting}
                onClick={lambda { start(home.due_count == 0) }}
            >
                {<span className="spinner"></span> if starting else None}
                {"Writing your quiz..."
                    if starting
                    else ("Start quiz" if home.due_count > 0 else "Practise anyway")}
            </button>
            {<p
                className="muted small"
                style={{"margin": "0"}}
            >The AI is writing questions from your notes. This takes about 15 seconds.</p>
                if starting
                else None}
        </div>
        <div className="card">
            <h3>Recent quizzes</h3>
            {<p className="muted small" style={{"margin": "0"}}>No quizzes taken yet.</p>
                if len(home.recent) == 0
                else None}
            {[
                <div key={r.id} className="result-row">
                    <div style={{"flex": "1"}}>
                        <div>{nice_date(r.finished_at)}</div>
                        <div className="muted small">{r.count} questions answered</div>
                    </div>
                    <span
                        className={"badge " + ("ok" if r.score >= 0.75 else ("warn" if r.score >= 0.4 else "bad"))}
                    >{pct(r.score)}</span>
                    <button
                        className="btn ghost small"
                        onClick={lambda { open_result(r.id) }}
                    >View</button>
                </div>
                for r in home.recent
            ]}
        </div>
    </div>;
}

impl ResultsView(
    result: QuizResult, course_id: str, back: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    return <div className="quiz-wrap stack">
        <div className="card stack" style={{"textAlign": "center", "alignItems": "center"}}>
            <span className="muted small">Quiz results · {nice_date(result.finished_at)}</span>
            <div className="score-ring">{pct(result.score)}</div>
            <p className="muted" style={{"margin": "0"}}>
                {"Excellent work!"
                    if result.score >= 0.8
                    else (
                        "Good progress — keep going."
                            if result.score >= 0.5
                            else "Keep at it — these concepts will come back soon."
                    )}
            </p>
        </div>
        <div className="card">
            <h3>How each concept went</h3>
            {[
                <div key={it.concept_id} className="result-row">
                    <span
                        className="dot"
                        style={{"background": mastery_color(mastery_level(it.mastery, 1))}}
                    ></span>
                    <div style={{"flex": "1", "minWidth": "0"}}>
                        <div>{it.name}</div>
                        <div className="muted small">Mastery {pct(it.mastery_before)} → {pct(
                                it.mastery
                            )} · next review {it.next_due} ({it.interval_days} {"day"
                                if it.interval_days == 1
                                else "days"})</div>
                    </div>
                    <span
                        className={"badge " + ("ok" if it.score >= 0.75 else ("warn" if it.score >= 0.4 else "bad"))}
                    >{f"{it.score:.2f}"}</span>
                </div>
                for it in result.items
            ]}
            <p className="muted small" style={{"margin": "10px 0 0"}}>
                Spaced repetition: mastery moves halfway towards each score. A score of 0.6 or more pushes the next review further out (1 day, then 3, then about 2–2.5× longer each time); a lower score brings the concept back tomorrow.
            </p>
        </div>
        <div className="card">
            <h3>Review these next</h3>
            {<p className="muted small" style={{"margin": "0"}}>Nothing weak left — great job!</p>
                if len(result.review_next) == 0
                else None}
            <div className="stack" style={{"gap": "8px"}}>
                {[
                    <div key={c.id} className="row" style={{"flexWrap": "nowrap"}}>
                        <span
                            className="dot"
                            style={{"background": mastery_color(mastery_level(c.mastery, c.reviews))}}
                        ></span>
                        <div style={{"flex": "1", "minWidth": "0"}}><strong>{c.name}</strong> <span
                                className="muted small"
                            >· {pct(c.mastery)} mastery · due {c.due}</span><div
                                className="muted small"
                            >{c.definition}</div></div>
                    </div>
                    for c in result.review_next
                ]}
            </div>
        </div>
        <div className="row" style={{"justifyContent": "center"}}>
            <button className="btn primary" onClick={back}>Back to quizzes</button>
            <Link className="btn" to={f"/course/{course_id}/map"}>See concept map</Link>
            <Link className="btn" to={f"/course/{course_id}/tutor"}>Ask the tutor</Link>
        </div>
    </div>;
}

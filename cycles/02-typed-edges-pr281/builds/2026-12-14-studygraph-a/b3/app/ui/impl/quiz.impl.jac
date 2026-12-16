impl score_class(score: float) -> str {
    if score >= 0.75 {
        return "score-strong";
    }
    if score >= 0.4 {
        return "score-learning";
    }
    return "score-weak";
}

impl pct(value: float) -> str {
    return f"{int(round(value * 100))}%";
}

impl when(iso: str) -> str {
    if iso == "" {
        return "now";
    }
    return iso[:10];
}

impl QuizTab(courseId: str) -> JsxElement {
    has overview: QuizOverview | None = None;
    has loading: bool = True;
    has error: str = "";
    has quiz: QuizStart | None = None;
    has starting: bool = False;
    has start_error: str = "";
    has current: int = 0;
    has answers: list[AnswerResult] = [];
    has choice: int = -1;
    has draft: str = "";
    has grading: bool = False;
    has answer_error: str = "";
    has summary: QuizSummary | None = None;
    has finishing: bool = False;
    has finish_error: str = "";

    def first_open(q: QuizStart) -> int {
        done = [a.index for a in q.answers];
        for item in q.questions {
            if item.index not in done {
                return item.index;
            }
        }
        return max(len(q.questions) - 1, 0);
    }

    async def load {
        loading = True;
        try {
            overview = await quiz_overview(courseId);
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    def resume {
        if overview is not None and overview.open_quiz is not None {
            open_quiz(overview.open_quiz);
        }
    }

    def open_quiz(q: QuizStart) {
        quiz = q;
        answers = q.answers;
        current = first_open(q);
        choice = -1;
        draft = "";
        summary = None;
    }

    async def begin {
        starting = True;
        start_error = "";
        try {
            open_quiz(await start_quiz(courseId));
        } except RemoteError as e {
            start_error = e.detail;
        }
        starting = False;
    }

    async def submit {
        if quiz is None {
            return;
        }
        item = quiz.questions[current];
        given = str(choice) if item.kind == "mcq" else draft;
        if item.kind == "mcq" and choice < 0 {
            return;
        }
        grading = True;
        answer_error = "";
        try {
            result = await answer_question(courseId, quiz.id, item.index, given);
            answers = [a for a in answers if a.index != result.index] + [result];
        } except RemoteError as e {
            answer_error = e.detail;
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
            summary = await finish_quiz(courseId, quiz.id);
            quiz = None;
            emit("sg:courses");
        } except RemoteError as e {
            finish_error = e.detail;
        }
        finishing = False;
    }

    async def show_past(id: str) {
        try {
            summary = await quiz_summary(courseId, id);
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async def again {
        summary = None;
        await load();
    }

    async can with [courseId] entry {
        quiz = None;
        summary = None;
        await load();
    }

    if summary is not None {
        s: QuizSummary = summary;
        return <div className="quiz-card">
            <div className="card">
                <div className="results-head">
                    <div className="muted">Quiz results</div>
                    <div
                        className={"results-score " + score_class(s.score).replace("score-", "text-")}
                    >{pct(s.score)}</div>
                    <div className="muted">{s.answered} of {s.total} questions answered</div>
                </div>
                <h3>How each concept went</h3>
                {<p className="muted">No questions were answered in this quiz.</p>
                    if len(s.results) == 0
                    else None}
                <ul className="result-list">
                    {[
                        <li key={r.concept_id} className="result-item">
                            <span className={"score-badge " + score_class(r.score)}>
                                {pct(r.score)}
                            </span>
                            <div className="grow">
                                <b>{r.concept_name}</b>
                                <br />
                                <small>Mastery now {pct(r.mastery)} · next review {when(
                                        r.next_due
                                    )}</small>
                            </div>
                        </li>
                        for r in s.results
                    ]}
                </ul>
                <h3 className="section-gap">Review next</h3>
                {<p className="muted">Nothing urgent. Great work!</p>
                    if len(s.review_next) == 0
                    else None}
                <ul className="result-list">
                    {[
                        <li key={"r" + r.concept_id} className="result-item">
                            <span
                                className={"dot " + ("dot-weak" if r.mastery < 0.4 else ("dot-learning" if r.mastery < 0.75 else "dot-strong"))}
                            ></span>
                            <div className="grow">
                                <b>{r.concept_name}</b>
                                <br />
                                <small>{r.reason} · mastery {pct(r.mastery)}</small>
                            </div>
                        </li>
                        for r in s.review_next
                    ]}
                </ul>
                <div className="quiz-actions">
                    <Link to={f"/course/{courseId}/map"} className="btn">Open concept map</Link>
                    <button className="btn btn-primary" onClick={again}>Back to quizzes</button>
                </div>
            </div>
        </div>;
    }

    if quiz is not None {
        q: QuizStart = quiz;
        item = q.questions[current];
        found = [a for a in answers if a.index == item.index];
        result: AnswerResult | None = found[0] if len(found) > 0 else None;
        answered_count = len(answers);
        last = current >= len(q.questions) - 1;
        letters = ["A", "B", "C", "D", "E", "F"];

        def choice_class(i: int) -> str {
            if result is None {
                return "choice" + (" picked" if i == choice else "");
            }
            if i == result.correct_index {
                return "choice right";
            }
            if str(item.choices[i]) == result.given {
                return "choice wrong";
            }
            return "choice";
        }

        return <div className="quiz-card">
            <div className="quiz-progress">
                <span>Question {current + 1} of {len(q.questions)}</span>
                <div className="bar">
                    <div
                        className="bar-fill"
                        style={{"width": f"{int(100 * answered_count / max(len(q.questions), 1))}%"}}
                    ></div>
                </div>
                <span>{answered_count} answered</span>
            </div>
            <div className="card">
                <div className="q-concept">{item.concept_name} · {"Multiple choice"
                        if item.kind == "mcq"
                        else "Short answer"}</div>
                <div className="q-text">{item.question}</div>
                {<div className="choices">
                    {[
                        <button
                            key={f"c{i}"}
                            className={choice_class(i)}
                            disabled={result is not None or grading}
                            onClick={lambda { choice = i; }}
                        >
                            <span className="choice-letter">
                                {letters[i] if i < len(letters) else str(i + 1)}
                            </span>
                            <span>{c}</span>
                        </button>
                        for (i, c) in enumerate(item.choices)
                    ]}
                </div>
                    if item.kind == "mcq"
                    else <textarea
                        rows={4}
                        value={result.given if result is not None else draft}
                        disabled={result is not None or grading}
                        placeholder="Write your answer in your own words…"
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    ></textarea>}
                {<div className="feedback-wait"><Spinner label="Grading your answer…" /></div>
                    if grading
                    else None}
                {<ErrorBox message={answer_error} onRetry={submit} />
                    if answer_error != ""
                    else None}
                {<div className={"feedback " + ("good" if result.correct else "bad")}>
                    <h4>
                        <span className={"score-badge " + score_class(result.score)}>
                            {pct(result.score)}
                        </span>
                        {"Correct"
                            if result.score >= 0.95
                            else (
                                "Mostly right"
                                    if result.correct
                                    else ("Partly right" if result.score > 0.0 else "Not quite")
                            )}
                    </h4>
                    <p>{result.explanation}</p>
                    {<div>
                        <b>What you got right</b>
                        <ul>
                            {[
                                <li key={f"r{i}"}>{p}</li>
                                for (i, p) in enumerate(result.right_points)
                            ]}
                        </ul>
                    </div>
                        if len(result.right_points) > 0
                        else None}
                    {<div>
                        <b>What was missing</b>
                        <ul>
                            {[
                                <li key={f"m{i}"}>{p}</li>
                                for (i, p) in enumerate(result.missing_points)
                            ]}
                        </ul>
                    </div>
                        if len(result.missing_points) > 0
                        else None}
                    {<p className="muted"><b>Model answer:</b> {result.correct_answer}</p>
                        if item.kind == "short" and result.correct_answer != ""
                        else None}
                    <small className="muted">Mastery of {item.concept_name} is now {pct(
                            result.mastery
                        )}; next review {when(result.next_due)}.</small>
                </div>
                    if result is not None
                    else None}
                {<ErrorBox message={finish_error} onRetry={finish} />
                    if finish_error != ""
                    else None}
                <div className="quiz-actions">
                    {<button
                        className="btn btn-ghost"
                        onClick={lambda {
                            current = current - 1;
                            choice = -1;
                            draft = "";
                        }}
                    >Back</button>
                        if current > 0
                        else None}
                    <button
                        className="btn btn-ghost"
                        onClick={finish}
                        disabled={finishing}
                    >End quiz</button>
                    {<button
                        className="btn btn-primary"
                        onClick={submit}
                        disabled={grading or (item.kind == "mcq" and choice < 0) or (item.kind == "short" and draft.strip() == "")}
                    >Check answer</button>
                        if result is None
                        else None}
                    {<button
                        className="btn btn-primary"
                        onClick={lambda {
                            current = current + 1;
                            choice = -1;
                            draft = "";
                        }}
                    >Next question</button>
                        if result is not None and not last
                        else None}
                    {<button className="btn btn-primary" onClick={finish} disabled={finishing}>
                        {"Saving…" if finishing else "See results"}
                    </button>
                        if result is not None and last
                        else None}
                </div>
            </div>
        </div>;
    }

    if loading {
        return <Spinner label="Loading quizzes…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }
    o: QuizOverview = overview
        if overview is not None
        else QuizOverview(total=0, due_now=0, unreviewed=0, next_due="");
    if o.total == 0 {
        return <EmptyState
            icon="🧠"
            title="Nothing to quiz yet"
            text="Upload your first notes. Once their concepts are extracted, quizzes will test you on the weakest ones first."
        >
            <Link to={f"/course/{courseId}/notes"} className="btn btn-primary">Upload notes</Link>
        </EmptyState>;
    }
    return <div>
        <div className="card quiz-start">
            <h2>{"Time to review" if o.due_now > 0 else "You are all caught up"}</h2>
            <div className="quiz-stats">
                <div><b>{o.due_now}</b>due now</div>
                <div><b>{o.unreviewed}</b>never quizzed</div>
                <div><b>{o.total}</b>concepts</div>
                <div><b>{when(o.next_due) if o.next_due != "" else "—"}</b>next due</div>
            </div>
            <p
                className="muted"
            >A quiz picks 10 concepts that are due for review, weakest first, and asks a mix of multiple-choice and short-answer questions written from your notes.{" "
                    "Nothing is due, so this quiz will be extra practice."
                    if o.due_now == 0
                    else ""}</p>
            {<div className="row">
                <button
                    className="btn btn-primary"
                    onClick={lambda { resume(); }}
                >Resume unfinished quiz</button>
                <button
                    className="btn"
                    onClick={begin}
                    disabled={starting}
                >Start a new quiz</button>
            </div>
                if o.open_quiz is not None
                else <button
                    className="btn btn-primary btn-big"
                    onClick={begin}
                    disabled={starting}
                >{"Writing your quiz…" if starting else "Start quiz"}</button>}
            {<Spinner label="The AI is writing 10 questions from your notes…" />
                if starting
                else None}
            {<ErrorBox message={start_error} onRetry={begin} /> if start_error != "" else None}
        </div>
        {<div className="card section-gap">
            <h3>Past quizzes</h3>
            <ul className="history-list">
                {[
                    <li key={h.id}>
                        <button
                            className="linkish"
                            onClick={lambda { asyncio.create_task(show_past(h.id)); }}
                        >{local_day(h.finished)} · {h.answered} answered</button>
                        <span className={"score-badge " + score_class(h.score)}>
                            {pct(h.score)}
                        </span>
                    </li>
                    for h in o.history
                ]}
            </ul>
        </div>
            if len(o.history) > 0
            else None}
    </div>;
}

impl local_day(iso: str) -> str {
    d: any = new(Date, iso);
    return str(
        d.toLocaleDateString(
            None, {"month": "short", "day": "numeric", "hour": "2-digit", "minute": "2-digit"}
        ),
    );
}

impl score_class(score: float) -> str {
    if score >= 0.8 {
        return "good";
    }
    if score >= 0.4 {
        return "part";
    }
    return "bad";
}

impl score_word(score: float) -> str {
    if score >= 0.8 {
        return "Correct";
    }
    if score >= 0.4 {
        return "Partly right";
    }
    return "Not quite";
}

impl ScoreRing(score: float) -> JsxElement {
    r = 52.0;
    full = 2.0 * 3.14159 * r;
    return <svg className="score-ring" viewBox="0 0 130 130">
        <circle
            cx="65"
            cy="65"
            r={r}
            style={{"fill": "none", "stroke": "var(--panel-3)", "strokeWidth": "12"}}
        />
        <circle
            cx="65"
            cy="65"
            r={r}
            transform="rotate(-90 65 65)"
            style={{"fill": "none", "stroke": level_color(level_of(score)), "strokeWidth": "12", "strokeLinecap": "round", "strokeDasharray": str(full * score) + " " + str(full)}}
        />
        <text
            x="65"
            y="72"
            textAnchor="middle"
            style={{"fontSize": "26px", "fontWeight": "750", "fill": "var(--text)"}}
        >{pct(score)}</text>
    </svg>;
}

impl QuizTab(courseId: str, onChanged: any) -> JsxElement {
    has status: QuizStatus | None = None;
    has status_error: str = "";
    has mode: str = "idle";
    has start_error: str = "";
    has quiz: QuizStart | None = None;
    has idx: int = 0;
    has choice: int = -1;
    has text: str = "";
    has grading: bool = False;
    has grade: GradeView | None = None;
    has grade_error: str = "";
    has result: QuizResult | None = None;
    has result_error: str = "";

    async def load_status {
        status_error = "";
        try {
            got: QuizStatus = await quiz_status(courseId);
            status = got;
        } except RemoteError as err {
            status_error = error_text(err);
        }
    }

    async can with [courseId] entry {
        mode = "idle";
        status = None;
        quiz = None;
        result = None;
        await load_status();
    }

    def open_quiz(q: QuizStart) {
        first = 0;
        for (i, item) in enumerate(q.questions) {
            if item.answered and first == i {
                first = i + 1;
            }
        }
        quiz = q;
        idx = min(first, max(0, len(q.questions) - 1));
        choice = -1;
        text = "";
        grade = None;
        grade_error = "";
        mode = "active";
    }

    async def begin {
        mode = "starting";
        start_error = "";
        try {
            got: QuizStart = await start_quiz(courseId);
            if got.error != "" {
                start_error = got.error;
                mode = "idle";
            } else {
                open_quiz(got);
            }
        } except RemoteError as err {
            start_error = error_text(err);
            mode = "idle";
        }
    }

    async def submit {
        if quiz is None {
            return;
        }
        q: QuizStart = quiz;
        item = q.questions[idx];
        answer = str(choice) if item.kind == "multiple_choice" else text;
        if item.kind == "multiple_choice" and choice < 0 {
            grade_error = "Pick one of the answers first.";
            return;
        }
        grading = True;
        grade_error = "";
        try {
            got: GradeView = await answer_question(q.quiz_id, idx, answer);
            if got.error != "" {
                grade_error = got.error;
            } else {
                grade = got;
                updated = [
                    QuestionView(
                        index=x.index,
                        concept=x.concept,
                        kind=x.kind,
                        prompt=x.prompt,
                        choices=x.choices,
                        answered=True,
                        answer=answer,
                        score=got.score,
                    )
                        if x.index == idx
                        else x
                    for x in q.questions
                ];
                quiz = QuizStart(quiz_id=q.quiz_id, questions=updated, practice=q.practice);
            }
        } except RemoteError as err {
            grade_error = error_text(err);
        }
        grading = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        q: QuizStart = quiz;
        mode = "finishing";
        result_error = "";
        try {
            got: QuizResult = await finish_quiz(q.quiz_id);
            result = got;
            mode = "results";
            onChanged();
            await load_status();
        } except RemoteError as err {
            result_error = error_text(err);
            mode = "active";
        }
    }

    async def view_past(qid: str) {
        mode = "finishing";
        result_error = "";
        try {
            got: QuizResult = await finish_quiz(qid);
            result = got;
            mode = "results";
        } except RemoteError as err {
            result_error = error_text(err);
            mode = "idle";
        }
    }

    def next_question {
        if quiz is None {
            return;
        }
        q: QuizStart = quiz;
        if idx + 1 >= len(q.questions) {
            asyncio.create_task(finish());
            return;
        }
        idx = idx + 1;
        choice = -1;
        text = "";
        grade = None;
        grade_error = "";
    }

    def key_down(e: any) {
        if e.key == "Enter" and (e.metaKey or e.ctrlKey) {
            e.preventDefault();
            asyncio.create_task(submit());
        }
    }

    if mode == "starting" {
        return <div className="quiz-wrap card quiz-hero">
            <Spinner
                label="Writing your quiz from your notes… this takes a few seconds."
                center={True}
            />
        </div>;
    }
    if mode == "finishing" {
        return <div className="quiz-wrap">
            <Spinner label="Adding up your results…" center={True} />
        </div>;
    }

    if mode == "results" and result is not None {
        r: QuizResult = result;
        return <div className="quiz-wrap stack">
            <div className="card quiz-hero">
                <ScoreRing score={r.score} />
                <h2>
                    {"Great work!"
                        if r.score >= 0.8
                        else (
                            "Good progress!"
                                if r.score >= 0.5
                                else "Keep going, every review counts!"
                        )}
                </h2>
                <p className="muted">
                    {"You answered "
                        + str(r.answered)
                        + " of "
                        + str(r.total)
                        + " questions. Your mastery scores and review dates are updated."}
                </p>
                <div className="row" style={{"justifyContent": "center"}}>
                    <button className="btn primary" onClick={begin}>Take another quiz</button>
                    <button
                        className="btn"
                        onClick={lambda { navigate("/course/" + courseId + "/map"); }}
                    >Open concept map</button>
                    <button className="btn ghost" onClick={lambda { mode = "idle"; }}>Done</button>
                </div>
            </div>
            <div className="card">
                <h3>📌 Review these next</h3>
                {<div className="stack">
                    {[
                        <div key={x.id} className="row">
                            <span className={"dot " + x.level} />
                            <strong>{x.name}</strong>
                            <span className="spacer" />
                            <span className="muted small">{due_text(x.due)}</span>
                            <div style={{"width": "120px"}}><MasteryBar value={x.mastery} /></div>
                            <span className="small" style={{"width": "40px", "textAlign": "right"}}>
                                {pct(x.mastery)}
                            </span>
                        </div>
                        for x in r.review_next
                    ]}
                </div>
                    if r.review_next
                    else <p
                        className="muted"
                    >Nothing urgent: every concept in this quiz is strong. 🎉</p>}
            </div>
            <div className="card">
                <h3>Your answers</h3>
                {[
                    <div key={str(g.index)} className="result-row">
                        <span className={"badge " + level_of(g.score)}>{pct(g.score)}</span>
                        <div style={{"flex": "1", "minWidth": "0"}}>
                            <div style={{"fontWeight": "600"}}>{r.questions[g.index].prompt}</div>
                            <div className="small">
                                <span className="muted">Your answer: </span>
                                {r.questions[g.index].answer or "—"}
                            </div>
                            {<div className="small">
                                <span className="muted">Expected: </span>
                                {g.expected}
                            </div>
                                if g.score < 0.8
                                else None}
                            {<div className="small muted">{g.feedback}</div>
                                if g.feedback != ""
                                else None}
                        </div>
                    </div>
                    for g in r.grades
                ]}
                {<p className="muted">No questions were answered.</p> if not r.grades else None}
            </div>
        </div>;
    }

    if mode == "active" and quiz is not None {
        q: QuizStart = quiz;
        item = q.questions[idx];
        done = grade is not None;
        g: GradeView | None = grade;
        answered_count = len([x for x in q.questions if x.answered]);
        options = [];
        for (i, c) in enumerate(item.choices) {
            cls = "choice";
            if g is not None and c == g.expected {
                cls = cls + " right";
            } elif g is not None and i == choice {
                cls = cls + " wrong";
            } elif i == choice {
                cls = cls + " picked";
            }
            options.append(
                <button
                    key={str(i)}
                    className={cls}
                    disabled={done or grading}
                    onClick={lambda { choice = i; }}
                ><span className="letter">{LETTERS[i]}</span>{c}</button>,
            );
        }
        feedback: JsxElement | None = None;
        if g is not None {
            feedback = <div className={"feedback " + score_class(g.score)}>
                <div className="row">
                    <strong>{score_word(g.score)}</strong>
                    <span className="spacer" />
                    <span className={"badge " + level_of(g.score)}>{"Score " + pct(g.score)}</span>
                </div>
                {<div><strong>✓ </strong>{g.right}</div> if g.right != "" else None}
                {<div><strong>✗ </strong>{g.missing}</div> if g.missing != "" else None}
                {<div className="muted">{g.feedback}</div> if g.feedback != "" else None}
                {<div className="small">
                    <span className="muted">From your notes: </span>
                    {g.expected}
                </div>
                    if item.kind == "short_answer"
                    else None}
                <div className="small muted">
                    {"Mastery of " + item.concept + " is now " + pct(g.mastery) + "."}
                </div>
            </div>;
        }
        return <div className="quiz-wrap stack">
            <div className="row small muted">
                <span>{"Question " + str(idx + 1) + " of " + str(len(q.questions))}</span>
                <span className="spacer" />
                {<span className="badge learning">Practice: nothing was due</span>
                    if q.practice
                    else <span className="badge accent">Due for review</span>}
                <button className="btn ghost sm" onClick={finish}>
                    {"Finish now" if answered_count > 0 else "Quit"}
                </button>
            </div>
            <div className="bar">
                <span
                    style={{"width": str(int(100 * (idx + (1 if done else 0)) / max(1, len(q.questions)))) + "%", "background": "var(--accent)"}}
                />
            </div>
            <div className="card">
                <div className="q-head">
                    <span className="badge accent">{"🧠 " + item.concept}</span>
                    <span className="badge">
                        {"Multiple choice" if item.kind == "multiple_choice" else "Short answer"}
                    </span>
                </div>
                <div className="q-prompt">{item.prompt}</div>
                {<div>{options}</div>
                    if item.kind == "multiple_choice"
                    else <textarea
                        className="textarea"
                        rows={4}
                        disabled={done or grading}
                        placeholder="Write your answer in your own words… (Ctrl/⌘ + Enter to submit)"
                        value={text}
                        onInput={lambda (e: any) { text = e.target.value; }}
                        onKeyDown={key_down}
                    />}
                {<div style={{"marginTop": "12px"}}>
                    <ErrorBox
                        message={grade_error}
                        onRetry={submit if grade_error.find("Pick") < 0 else None}
                        title="Could not grade this answer"
                    />
                </div>
                    if grade_error != ""
                    else None}
                {<div style={{"marginTop": "12px"}}>
                    <ErrorBox
                        message={result_error}
                        onRetry={finish}
                        title="Could not finish the quiz"
                    />
                </div>
                    if result_error != ""
                    else None}
                {feedback}
                <div className="row" style={{"marginTop": "16px"}}>
                    <span className="spacer" />
                    {<button className="btn primary" onClick={next_question}>
                        {"See results" if idx + 1 >= len(q.questions) else "Next question →"}
                    </button>
                        if done
                        else <button
                            className="btn primary"
                            disabled={grading or (item.kind == "multiple_choice" and choice < 0)}
                            onClick={submit}
                        >{"Grading…" if grading else "Submit answer"}</button>}
                </div>
            </div>
        </div>;
    }

    if status is None {
        if status_error != "" {
            return <div className="quiz-wrap">
                <ErrorBox
                    message={status_error}
                    onRetry={load_status}
                    title="Could not load your quizzes"
                />
            </div>;
        }
        return <Spinner label="Loading…" center={True} />;
    }
    s: QuizStatus = status;
    if s.total == 0 {
        return <Empty
            icon="🎯"
            title="No concepts to quiz yet"
            text="Upload your notes first. Once StudyGraph has found the key concepts, quizzes on your weak spots appear here."
        >
            <button
                className="btn primary"
                onClick={lambda { navigate("/course/" + courseId + "/notes"); }}
            >Go to Notes</button>
        </Empty>;
    }
    resume: JsxElement | None = None;
    if s.open is not None {
        o: QuizStart = s.open;
        resume = <div className="notice row wrap">
            <span>
                {"📝 You have an unfinished quiz ("
                    + str(s.open_answered)
                    + " of "
                    + str(len(o.questions))
                    + " answered)."}
            </span>
            <span className="spacer" />
            <button
                className="btn sm primary"
                onClick={lambda { open_quiz(o); }}
            >Resume quiz</button>
        </div>;
    }
    return <div className="quiz-wrap stack">
        {resume}
        <div className="card quiz-hero">
            <div className="big">🎯</div>
            <h2>{"Time to review!" if s.due > 0 else "You're all caught up"}</h2>
            <p className="muted">
                {(
                    "Ten questions on the concepts due for review, weakest first. Multiple choice "
                    "and short answers, written only from your notes."
                        if s.due > 0
                        else "Nothing is due right now. You can still practise your weakest "
                            "concepts."
                )}
            </p>
            <div className="stat-row">
                <div className="stat">
                    <div className="num">{str(s.due)}</div>
                    <div className="lbl">due now</div>
                </div>
                <div className="stat">
                    <div className="num">{str(s.total)}</div>
                    <div className="lbl">concepts</div>
                </div>
                <div className="stat">
                    <div className="num">
                        {due_text(s.next_due).replace("due in ", "") if s.next_due > 0.0 else "—"}
                    </div>
                    <div className="lbl">next review</div>
                </div>
            </div>
            {<div style={{"marginBottom": "14px", "textAlign": "left"}}>
                <ErrorBox message={start_error} onRetry={begin} title="Could not start the quiz" />
            </div>
                if start_error != ""
                else None}
            {<div style={{"marginBottom": "14px", "textAlign": "left"}}>
                <ErrorBox message={result_error} title="Could not open that quiz" />
            </div>
                if result_error != ""
                else None}
            <button
                className="btn primary"
                style={{"padding": "12px 26px", "fontSize": "16px"}}
                onClick={begin}
            >{"Start quiz" if s.due > 0 else "Practise anyway"}</button>
        </div>
        {<div className="card">
            <h3>Recent quizzes</h3>
            {[
                <div key={x.id} className="result-row" style={{"alignItems": "center"}}>
                    <span className={"badge " + level_of(x.score)}>{pct(x.score)}</span>
                    <span>{str(x.answered) + " of " + str(x.total) + " answered"}</span>
                    <span className="spacer" />
                    <span className="muted small">{ago(x.finished)}</span>
                    <button className="btn sm" onClick={lambda { view_past(x.id) }}>View</button>
                </div>
                for x in s.recent
            ]}
        </div>
            if s.recent
            else None}
    </div>;
}

impl score_tone(s: float) -> str {
    if s >= 0.75 {
        return "green";
    }
    if s >= 0.4 {
        return "yellow";
    }
    return "red";
}

impl ResultsView(result: QuizResult, course_id: str, onDone: any) -> JsxElement {
    return <div className="quiz-wrap stack">
        <div className="card" style={{"textAlign": "center"}}>
            <div className="muted">Quiz complete 🎉</div>
            <div
                className="score-ring"
                style={{"color": "var(--" + score_tone(result.score) + ")"}}
            >{pct(result.score)}</div>
            <div className="muted">average score over {len(result.items)} questions</div>
        </div>
        <div className="card">
            <h3>How each concept went</h3>
            {[
                <div key={it.concept_id + str(i)} className="result-row">
                    <span className={"badge " + score_tone(it.score)}>{pct(it.score)}</span>
                    <div className="grow">
                        <div><strong>{it.concept_name}</strong></div>
                        <div className="small muted">Mastery now {pct(
                                it.mastery
                            )} · next review {short_date(it.next_review)}</div>
                    </div>
                </div>
                for (i, it) in enumerate(result.items)
            ]}
        </div>
        <div className="card">
            <h3>Concepts to review next</h3>
            <p className="small muted">Your weakest concepts in this course right now.</p>
            {[
                <div key={c.id} className="result-row">
                    <span
                        className="legend-dot"
                        style={{"background": mastery_color(c.mastery, c.reviews)}}
                    />
                    <div className="grow">
                        <div><strong>{c.name}</strong> <span className="small muted">{mastery_label(
                                    c.mastery, c.reviews
                                )} {pct(c.mastery) if c.reviews > 0 else ""}</span></div>
                        <div className="small muted">{c.definition}</div>
                    </div>
                </div>
                for c in result.review_next
            ]}
        </div>
        <div className="row" style={{"justifyContent": "center"}}>
            <button className="btn primary" onClick={onDone}>Back to quizzes</button>
            <Link className="btn" to={"/course/" + course_id + "/map"}>Open concept map</Link>
            <Link className="btn" to={"/course/" + course_id + "/tutor"}>Ask the tutor</Link>
        </div>
    </div>;
}

impl QuizTab(course_id: str) -> JsxElement {
    has home: QuizHome | None = None;
    has loading: bool = True;
    has error: str = "";
    has quiz: QuizState | None = None;
    has starting: bool = False;
    has start_error: str = "";
    has picked: int = -1;
    has written: str = "";
    has grading: bool = False;
    has grade_error: str = "";
    has showing: GradeResult | None = None;
    has result: QuizResult | None = None;
    has finishing: bool = False;
    has finish_error: str = "";

    async def load {
        try {
            got = await quiz_home(course_id);
            home = got;
            quiz = got.current;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        result = None;
        showing = None;
        await load();
    }

    async def start(practice: bool) {
        starting = True;
        start_error = "";
        result = None;
        try {
            got = await start_quiz(course_id, practice);
            if got.error != "" {
                start_error = got.error;
            } else {
                quiz = got.quiz;
                picked = -1;
                written = "";
                showing = None;
            }
        } except RemoteError as e {
            start_error = e.detail;
        }
        starting = False;
    }

    async def submit(q: QuestionView) {
        if quiz is None {
            return;
        }
        qz: QuizState = quiz;
        grading = True;
        grade_error = "";
        try {
            g = await answer_question(qz.id, q.id, written, picked);
            if g.error != "" {
                grade_error = g.error;
            } else {
                showing = g;
                quiz = QuizState(
                    id=qz.id,
                    created=qz.created,
                    practice=qz.practice,
                    questions=qz.questions,
                    grades=qz.grades + [g],
                );
            }
        } except RemoteError as e {
            grade_error = e.detail;
        }
        grading = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        qz: QuizState = quiz;
        finishing = True;
        finish_error = "";
        try {
            result = await finish_quiz(qz.id);
            quiz = None;
            showing = None;
            notify_courses();
        } except RemoteError as e {
            finish_error = e.detail;
        }
        finishing = False;
    }

    async def view_past(quiz_id: str) {
        try {
            result = await quiz_result(quiz_id);
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async def back_home {
        result = None;
        loading = True;
        await load();
    }

    def next_question {
        showing = None;
        picked = -1;
        written = "";
    }

    if loading {
        return <Spinner label="Loading quizzes…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} title="Couldn't load quizzes" />;
    }
    if result is not None {
        return <ResultsView result={result} course_id={course_id} onDone={back_home} />;
    }
    if starting {
        return <div className="quiz-wrap card" style={{"textAlign": "center", "padding": "40px"}}>
            <div style={{"display": "flex", "justifyContent": "center"}}>
                <Spinner label="Writing questions from your notes…" big={True} />
            </div>
            <p className="small muted">Picking the concepts due for review, weakest first.</p>
        </div>;
    }
    if quiz is not None {
        qz: QuizState = quiz;
        answered: dict[str, GradeResult] = {};
        for g in qz.grades {
            answered[g.question_id] = g;
        }
        current: QuestionView | None = None;
        index = 0;
        if showing is not None {
            for (i, q) in enumerate(qz.questions) {
                if q.id == showing.question_id {
                    current = q;
                    index = i;
                }
            }
        } else {
            for (i, q) in enumerate(qz.questions) {
                if current is None and q.id not in answered {
                    current = q;
                    index = i;
                }
            }
        }
        total = len(qz.questions);
        done = len(qz.grades);
        if current is None {
            return <div
                className="quiz-wrap card"
                style={{"textAlign": "center", "padding": "36px"}}
            >
                <h2>All {total} questions answered</h2>
                <p className="muted">See your score and what to review next.</p>
                {<ErrorBox
                    message={finish_error}
                    onRetry={finish}
                    title="Couldn't finish the quiz"
                />
                    if finish_error != ""
                    else None}
                <button className="btn primary" disabled={finishing} onClick={finish}>
                    {"Saving…" if finishing else "See results"}
                </button>
            </div>;
        }
        q: QuestionView = current;
        g = showing;
        is_last = done >= total;
        choice_buttons = [
            <button
                key={str(i)}
                className={"choice" + (" right" if g is not None and i == g.correct_index else (" wrong" if g is not None and i == g.choice else (" picked" if g is None and i == picked else "")))}
                disabled={g is not None or grading}
                onClick={lambda { picked = i; }}
            >
                <span className="choice-letter">
                    {LETTERS[i] if i < len(LETTERS) else str(i + 1)}
                </span>
                <span>{ch}</span>
            </button>
            for (i, ch) in enumerate(q.choices)
        ];
        feedback: JsxElement | None = None;
        if g is not None {
            gr: GradeResult = g;
            tone = "good" if gr.score >= 0.75 else ("mid" if gr.score >= 0.4 else "bad");
            feedback = <div className={"feedback " + tone}>
                <div className="row between">
                    <strong>
                        {"✅ Correct"
                            if gr.score >= 0.75
                            else ("🟡 Partly right" if gr.score >= 0.4 else "❌ Not quite")}
                    </strong>
                    <span className={"badge " + score_tone(gr.score)}>Score {str(
                            round(gr.score, 2)
                        )}</span>
                </div>
                {<p style={{"marginTop": "8px"}}>{gr.feedback}</p> if gr.feedback != "" else None}
                {<div>
                    <div
                        className="small"
                        style={{"color": "var(--green)", "fontWeight": "600"}}
                    >What you got right</div>
                    <ul>{[<li key={x}>{x}</li> for x in gr.right]}</ul>
                </div>
                    if len(gr.right) > 0
                    else None}
                {<div style={{"marginTop": "6px"}}>
                    <div
                        className="small"
                        style={{"color": "var(--red)", "fontWeight": "600"}}
                    >What was missing</div>
                    <ul>{[<li key={x}>{x}</li> for x in gr.missing]}</ul>
                </div>
                    if len(gr.missing) > 0
                    else None}
                {<p
                    className="small muted"
                    style={{"marginTop": "8px", "marginBottom": "0"}}
                ><strong>From your notes:</strong> {gr.correct_answer}</p>
                    if q.kind == "short_answer" and gr.correct_answer != ""
                    else None}
            </div>;
        }
        return <div className="quiz-wrap">
            <div className="quiz-progress">
                <span className="small muted">Question {index + 1} of {total}</span>
                <div className="progress">
                    <div style={{"width": str(round(100 * done / total)) + "%"}} />
                </div>
                <button
                    className="btn small ghost"
                    onClick={finish}
                    disabled={finishing or done == 0}
                    title="End the quiz now and save the answers so far"
                >End quiz</button>
            </div>
            <div className="card">
                <div className="row">
                    <span className="badge accent">{q.concept_name}</span>
                    <span className="badge">
                        {"Multiple choice" if q.kind == "multiple_choice" else "Short answer"}
                    </span>
                    {<span className="badge yellow">Practice</span> if qz.practice else None}
                </div>
                <div className="question-prompt">{q.prompt}</div>
                {<div className="choices">{choice_buttons}</div>
                    if q.kind == "multiple_choice"
                    else <textarea
                        className="textarea"
                        placeholder="Write your answer in your own words…"
                        value={written if g is None else gr_answer(g)}
                        disabled={g is not None or grading}
                        onInput={lambda (e: any) { written = e.target.value; }}
                    />}
                {<ErrorBox
                    message={grade_error}
                    onRetry={lambda { submit(q) }}
                    title="Grading failed"
                />
                    if grade_error != ""
                    else None}
                {feedback}
                <div className="row" style={{"marginTop": "16px", "justifyContent": "flex-end"}}>
                    {<span className="row muted small">
                        <span className="spinner" />
                        {"Grading your answer…" if q.kind == "short_answer" else "Checking…"}
                    </span>
                        if grading
                        else None}
                    {<button
                        className="btn primary"
                        disabled={grading or (q.kind == "multiple_choice" and picked < 0) or (q.kind == "short_answer" and written.strip() == "")}
                        onClick={lambda { submit(q) }}
                    >{"Check answer" if q.kind == "multiple_choice" else "Submit answer"}</button>
                        if g is None
                        else None}
                    {<button
                        className="btn"
                        disabled={grading}
                        onClick={lambda { submit(q) }}
                        title="Skip and count it as not known"
                    >Skip</button>
                        if g is None and q.kind == "short_answer" and written.strip() == ""
                        else None}
                    {<button
                        className="btn primary"
                        onClick={next_question}
                    >Next question →</button>
                        if g is not None and not is_last
                        else None}
                    {<button className="btn primary" disabled={finishing} onClick={finish}>
                        {"Saving…" if finishing else "See results"}
                    </button>
                        if g is not None and is_last
                        else None}
                </div>
                {<ErrorBox
                    message={finish_error}
                    onRetry={finish}
                    title="Couldn't finish the quiz"
                />
                    if finish_error != ""
                    else None}
            </div>
        </div>;
    }
    h: QuizHome | None = home;
    if h is None {
        return <Spinner />;
    }
    hh: QuizHome = h;
    if hh.concept_count == 0 {
        return <EmptyState
            icon="📝"
            title="Nothing to quiz yet"
            text="Upload notes first. Once concepts are extracted, quizzes test you on the ones due for review, weakest first."
        >
            <Link to={"/course/" + course_id + "/notes"} className="btn primary">Go to Notes</Link>
        </EmptyState>;
    }
    return <div className="quiz-wrap stack">
        <div className="card" style={{"textAlign": "center", "padding": "32px 20px"}}>
            <div style={{"fontSize": "2.4rem"}}>📝</div>
            {<div>
                <h2>{hh.due_count} concepts due for review</h2>
                <p
                    className="muted"
                >A quiz picks up to 10 due concepts, weakest first, with a mix of multiple-choice and short-answer questions written from your notes.</p>
                <button
                    className="btn primary"
                    onClick={lambda { start(False) }}
                >Start quiz</button>
            </div>
                if hh.due_count > 0
                else <div>
                    <h2>You're all caught up ✨</h2>
                    <p className="muted">Nothing is due right now{(
                            ". Next review " + short_date(hh.next_due)
                        )
                            if hh.next_due != ""
                            else ""}. You can still practise your weakest concepts; your answers update their mastery as usual.</p>
                    <button
                        className="btn primary"
                        onClick={lambda { start(True) }}
                    >Practice anyway</button>
                </div>}
            {<ErrorBox
                message={start_error}
                onRetry={lambda { start(hh.due_count == 0) }}
                title="Couldn't start the quiz"
            />
                if start_error != ""
                else None}
        </div>
        <div className="card">
            <h3>Past quizzes</h3>
            {<p className="small muted">No quizzes yet. Your results will show up here.</p>
                if len(hh.history) == 0
                else None}
            {[
                <div key={s.id} className="result-row">
                    <span className={"badge " + score_tone(s.score)}>{pct(s.score)}</span>
                    <div className="grow">
                        <div>{date_time(s.finished)}</div>
                        <div className="small muted">{s.count} questions</div>
                    </div>
                    <button
                        className="btn small"
                        onClick={lambda { view_past(s.id) }}
                    >Results</button>
                </div>
                for s in hh.history
            ]}
        </div>
    </div>;
}

impl gr_answer(g: GradeResult) -> str {
    return g.answer;
}

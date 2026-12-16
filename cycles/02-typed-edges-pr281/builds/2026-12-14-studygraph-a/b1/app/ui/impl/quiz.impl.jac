impl day_label(iso: str) -> str {
    if iso == "" {
        return "now";
    }
    d: any = new(Date, iso);
    if float(d.getTime()) <= float(Date.now()) {
        return "now";
    }
    today: any = new(Date);
    today.setHours(0, 0, 0, 0);
    that: any = new(Date, iso);
    that.setHours(0, 0, 0, 0);
    days = round((float(that.getTime()) - float(today.getTime())) / 86400000.0);
    if days <= 0 {
        return "later today";
    }
    if days == 1 {
        return "tomorrow";
    }
    return "in " + str(days) + " days";
}

impl score_class(s: float) -> str {
    if s >= 0.75 {
        return "good";
    }
    if s >= 0.4 {
        return "mid";
    }
    return "bad";
}

impl QuizTab(courseId: str) -> JsxElement {
    has mode: str = "overview";
    has overview: QuizOverview | None = None;
    has loadError: str = "";
    has startError: str = "";
    has quiz: QuizState | None = None;
    has answers: list[AnswerResult] = [];
    has current: int = 0;
    has choice: int = -1;
    has text: str = "";
    has grading: bool = False;
    has gradeError: str = "";
    has summary: QuizSummary | None = None;
    has summaryError: str = "";
    has wantPractice: bool = False;

    async def load_overview {
        loadError = "";
        try {
            found: QuizOverview = await quiz_overview(courseId);
            overview = found;
        } except RemoteError as e {
            loadError = error_text(e);
        }
    }

    async can with [courseId] entry {
        mode = "overview";
        overview = None;
        quiz = None;
        summary = None;
        await load_overview();
    }

    def first_open(q: QuizState, done: list[AnswerResult]) -> int {
        taken = [a.index for a in done];
        for qq in q.questions {
            if qq.index not in taken {
                return qq.index;
            }
        }
        return -1;
    }

    async def show_results(qid: str) {
        mode = "results";
        summaryError = "";
        summary = None;
        try {
            found: QuizSummary = await finish_quiz(courseId, qid);
            summary = found;
            courses_changed();
        } except RemoteError as e {
            summaryError = error_text(e);
        }
    }

    def open_quiz(q: QuizState) {
        quiz = q;
        answers = q.answers;
        choice = -1;
        text = "";
        gradeError = "";
        nxt = first_open(q, q.answers);
        current = nxt if nxt >= 0 else 0;
        mode = "question";
    }

    async def start(practice: bool) {
        mode = "loading";
        startError = "";
        wantPractice = practice;
        try {
            found: QuizState = await start_quiz(courseId, practice);
            open_quiz(found);
        } except RemoteError as e {
            startError = error_text(e);
            mode = "overview";
        }
    }

    async def retry_start {
        await start(wantPractice);
    }

    async def resume(qid: str) {
        mode = "loading";
        startError = "";
        try {
            found: QuizState = await get_quiz(courseId, qid);
            if found.finished or len(found.answers) == len(found.questions) {
                await show_results(qid);
            } else {
                open_quiz(found);
            }
        } except RemoteError as e {
            startError = error_text(e);
            mode = "overview";
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        q: QuizState | None = quiz;
        if q is None {
            return;
        }
        qs: QuizState = q;
        item = qs.questions[current];
        response = str(choice) if item.kind == "mcq" else text;
        if item.kind == "mcq" and choice < 0 {
            gradeError = "Pick an answer first.";
            return;
        }
        if item.kind != "mcq" and text.strip() == "" {
            gradeError = "Write an answer first, or skip with an empty answer below.";
            return;
        }
        grading = True;
        gradeError = "";
        try {
            res: AnswerResult = await answer_question(courseId, qs.id, current, response);
            answers = answers + [res];
        } except RemoteError as err {
            gradeError = error_text(err);
        }
        grading = False;
    }

    async def pass_question {
        q: QuizState | None = quiz;
        if q is None {
            return;
        }
        qs: QuizState = q;
        grading = True;
        gradeError = "";
        try {
            res: AnswerResult = await answer_question(courseId, qs.id, current, "");
            answers = answers + [res];
        } except RemoteError as err {
            gradeError = error_text(err);
        }
        grading = False;
    }

    async def next_question {
        q: QuizState | None = quiz;
        if q is None {
            return;
        }
        qs: QuizState = q;
        nxt = first_open(qs, answers);
        if nxt < 0 {
            await show_results(qs.id);
            return;
        }
        current = nxt;
        choice = -1;
        text = "";
        gradeError = "";
    }

    async def end_early {
        q: QuizState | None = quiz;
        if q is not None {
            await show_results(q.id);
        }
    }

    async def back {
        mode = "overview";
        quiz = None;
        summary = None;
        await load_overview();
    }

    async def retry_summary {
        q: QuizState | None = quiz;
        if q is not None {
            await show_results(q.id);
        }
    }

    if mode == "loading" {
        return <div className="quiz-card">
            <Spinner label="Writing your quiz from your notes. This takes a few seconds..." />
        </div>;
    }

    if mode == "results" {
        if summaryError != "" {
            return <ErrorBox message={summaryError} onRetry={retry_summary} />;
        }
        s: QuizSummary | None = summary;
        if s is None {
            return <Spinner label="Adding up your results" />;
        }
        sm: QuizSummary = s;
        return <div className="quiz-results">
            <div className="quiz-card">
                <div className="quiz-meta">
                    <span>Quiz complete</span>
                    <span>{sm.total} questions</span>
                </div>
                <div className="score-big" style={{"color": mastery_color(sm.score)}}>
                    {pct(sm.score)}
                </div>
                <p className="muted">
                    {"Great work! Keep the streak going."
                        if sm.score >= 0.75
                        else (
                            "Good effort: the concepts below need another look."
                                if sm.score >= 0.4
                                else "These concepts need more study. Review them and try again "
                                    "tomorrow."
                        )}
                </p>
                <div className="row-gap">
                    <button className="btn btn-primary" onClick={back}>Back to quizzes</button>
                    <Link className="btn" to={f"/course/{courseId}/map"}>Open the concept map</Link>
                    <Link
                        className="btn btn-ghost"
                        to={f"/course/{courseId}/tutor"}
                    >Ask the tutor</Link>
                </div>
            </div>
            <div className="two-col" style={{"marginTop": "1rem"}}>
                <div className="panel">
                    <h3>Review next</h3>
                    {<p className="muted">Nothing needs review soon. Nice!</p>
                        if len(sm.review_next) == 0
                        else None}
                    <ul className="result-list">
                        {[
                            <li key={r.concept_id}>
                                <span
                                    className="dot"
                                    style={{"background": mastery_color(r.mastery), "marginTop": "6px"}}
                                />
                                <div style={{"flex": "1"}}>
                                    <b>{r.name}</b>
                                    <div
                                        className="muted"
                                        style={{"fontSize": "0.84rem"}}
                                    >Mastery {pct(r.mastery)} · next review {day_label(
                                            r.next_review
                                        )}</div>
                                </div>
                            </li>
                            for r in sm.review_next
                        ]}
                    </ul>
                </div>
                <div className="panel">
                    <h3>Your answers</h3>
                    <ul className="result-list">
                        {[
                            <li key={str(a.index)}>
                                <span
                                    className="result-score"
                                    style={{"color": mastery_color(a.score)}}
                                >{pct(a.score)}</span>
                                <div style={{"flex": "1"}}>
                                    <div><b>{a.concept}</b></div>
                                    <div style={{"fontSize": "0.86rem"}}>{a.question}</div>
                                    <div
                                        className="muted"
                                        style={{"fontSize": "0.82rem"}}
                                    >Answer: {a.right_answer}</div>
                                </div>
                            </li>
                            for a in sm.answers
                        ]}
                    </ul>
                </div>
            </div>
        </div>;
    }

    if mode == "question" {
        q: QuizState | None = quiz;
        if q is None {
            return <Spinner />;
        }
        qs: QuizState = q;
        item = qs.questions[current];
        done: AnswerResult | None = None;
        for a in answers {
            if a.index == current {
                done = a;
            }
        }
        remaining = first_open(qs, answers);
        number = len(answers) if done is not None else len(answers) + 1;
        fb: JsxElement | None = None;
        if done is not None {
            dn: AnswerResult = done;
            fb = <div className={"feedback " + score_class(dn.score)} role="status">
                <div className="section-title">
                    <b>
                        {"Correct"
                            if dn.score >= 0.75
                            else ("Partly right" if dn.score >= 0.4 else "Not quite")}
                    </b>
                    <span>Score {round(dn.score, 2)} / 1</span>
                </div>
                <p>{dn.feedback}</p>
                {<p><b>What you got right:</b> {", ".join(dn.correct_points)}</p>
                    if len(dn.correct_points) > 0
                    else None}
                {<p><b>Missing:</b> {", ".join(dn.missing_points)}</p>
                    if len(dn.missing_points) > 0
                    else None}
                {<p><b>Model answer:</b> {dn.right_answer}</p> if dn.kind != "mcq" else None}
                <p className="muted" style={{"fontSize": "0.84rem"}}>Mastery of {dn.concept}: {pct(
                        dn.mastery_before
                    )} → {pct(dn.mastery_after)}</p>
            </div>;
        }
        choices: list[JsxElement] = [];
        for (i, ch) in enumerate(item.choices) {
            cls = "choice";
            if done is not None {
                dn2: AnswerResult = done;
                if ch == dn2.right_answer {
                    cls = "choice right";
                } elif ch == dn2.response {
                    cls = "choice wrong";
                }
            } elif i == choice {
                cls = "choice picked";
            }
            choices.append(
                <button
                    key={str(i)}
                    type="button"
                    className={cls}
                    disabled={done is not None or grading}
                    onClick={lambda { choice = i; }}
                ><b>{"ABCDEFG"[i] + ". "}</b>{ch}</button>,
            );
        }
        return <div className="quiz-card">
            <div className="quiz-meta">
                <span>Question {number} of {len(qs.questions)}{" · practice"
                        if qs.practice
                        else ""}</span>
                <span className="chip chip-accent">{item.concept}</span>
            </div>
            <div className="progress-bar">
                <span style={{"width": str(round(100 * len(answers) / len(qs.questions))) + "%"}} />
            </div>
            <div className="quiz-q">{item.question}</div>
            <form onSubmit={submit}>
                {(<div className="choice-list">{choices}</div>)
                    if item.kind == "mcq"
                    else (<textarea
                        rows={4}
                        value={text if done is None else done.response}
                        disabled={done is not None or grading}
                        placeholder="Write your answer in a sentence or two"
                        aria-label="Your answer"
                        onInput={lambda (e: any) { text = e.target.value; }}
                    />)}
                {<ErrorBox
                    message={gradeError}
                    onRetry={submit if (item.kind == "mcq" and choice >= 0) or (item.kind != "mcq" and text.strip() != "") else None}
                />
                    if gradeError != ""
                    else None}
                {fb}
                <div
                    className="row-gap"
                    style={{"marginTop": "1rem", "justifyContent": "space-between"}}
                >
                    <button
                        type="button"
                        className="btn btn-ghost btn-small"
                        onClick={end_early}
                    >End quiz</button>
                    <div className="row-gap">
                        {<button
                            type="button"
                            className="btn btn-ghost"
                            disabled={grading}
                            onClick={pass_question}
                        >I don't know</button>
                            if done is None and item.kind != "mcq"
                            else None}
                        {<button type="submit" className="btn btn-primary" disabled={grading}>
                            {("Grading..." if item.kind != "mcq" else "Checking...")
                                if grading
                                else "Check answer"}
                        </button>
                            if done is None
                            else None}
                        {<button type="button" className="btn btn-primary" onClick={next_question}>
                            {"See results" if remaining < 0 else "Next question"}
                        </button>
                            if done is not None
                            else None}
                    </div>
                </div>
            </form>
        </div>;
    }

    if loadError != "" {
        return <ErrorBox message={loadError} onRetry={load_overview} />;
    }
    ov: QuizOverview | None = overview;
    if ov is None {
        return <Spinner label="Loading your quizzes" />;
    }
    o: QuizOverview = ov;
    if o.concept_count == 0 {
        return <EmptyState
            icon="✎"
            title="No concepts to quiz yet"
            text="Upload your first notes to get started. Quizzes are written from your own notes."
        >
            <Link className="btn btn-primary" to={f"/course/{courseId}/notes"}>Upload notes</Link>
        </EmptyState>;
    }
    return <div className="quiz-overview">
        <div className="quiz-card">
            <h2>
                {f"{o.due_count} concepts due for review"
                    if o.due_count > 0
                    else "You're all caught up"}
            </h2>
            <p className="muted">
                {"Each quiz picks up to 10 due concepts, weakest first, with a mix of "
                    "multiple-choice and short-answer questions written only from your notes."
                    if o.due_count > 0
                    else "Nothing is due right now. You can still practise your weakest concepts."}
            </p>
            {<ErrorBox message={startError} onRetry={retry_start} /> if startError != "" else None}
            <div className="row-gap">
                {<button
                    className="btn btn-primary"
                    onClick={lambda { start(False) }}
                >Start quiz</button>
                    if o.due_count > 0
                    else <button
                        className="btn btn-primary"
                        onClick={lambda { start(True) }}
                    >Practice anyway</button>}
                {<button
                    className="btn"
                    onClick={lambda { resume(o.active) }}
                >Resume your last quiz</button>
                    if o.active != ""
                    else None}
            </div>
            {(<div style={{"marginTop": "1rem"}}>
                <div className="side-label" style={{"padding": "0"}}>Up next</div>
                <div className="row-gap" style={{"marginTop": "0.4rem"}}>
                    {[
                        <span key={r.concept_id} className="chip">
                            <span
                                className="dot"
                                style={{"background": mastery_color(r.mastery), "display": "inline-block", "marginRight": "5px", "width": "8px", "height": "8px"}}
                            />
                            {r.name}
                        </span>
                        for r in o.due
                    ]}
                </div>
            </div>)
                if len(o.due) > 0
                else None}
        </div>
        <div className="panel">
            <h3>Past quizzes</h3>
            {<p className="muted">No quizzes yet. Your results will show up here.</p>
                if len(o.history) == 0
                else None}
            <ul className="history-list">
                {[
                    <li key={h.id}>
                        <span>
                            {new(Date, h.created).toLocaleString(
                                [],
                                {
                                    "month": "short",
                                    "day": "numeric",
                                    "hour": "numeric",
                                    "minute": "2-digit",
                                },
                            )}
                        </span>
                        <span>
                            {(pct(h.score) + " · " + str(h.total) + " questions")
                                if h.finished
                                else "Unfinished"}
                        </span>
                    </li>
                    for h in o.history
                ]}
            </ul>
        </div>
    </div>;
}

impl first_open(q: QuizView) -> int {
    for x in q.questions {
        if not x.answered {
            return x.index;
        }
    }
    return max(0, len(q.questions) - 1);
}

impl tone(score: float) -> str {
    if score >= 0.85 {
        return "good";
    }
    if score >= 0.4 {
        return "mid";
    }
    return "bad";
}

impl QuizTab(course: CourseInfo, on_changed: Callable[[], None]) -> JsxElement {
    has phase: str = "loading";
    has quiz: QuizView | None = None;
    has current: int = 0;
    has picked: int = -1;
    has draft: str = "";
    has busy: bool = False;
    has error: str = "";
    has grade_error: str = "";
    has result: QuizResult | None = None;

    async def resume {
        error = "";
        phase = "loading";
        try {
            got: QuizView | None = await get_active_quiz(course.id);
            if got is not None {
                quiz = got;
                current = first_open(got);
                phase = "active";
            } else {
                phase = "idle";
            }
        } except RemoteError as e {
            error = error_text(e);
            phase = "idle";
        }
    }

    async can with [course.id] entry {
        quiz = None;
        result = None;
        await resume();
    }

    async def start {
        busy = True;
        error = "";
        phase = "starting";
        try {
            got: QuizStart = await start_quiz(course.id);
            if got.quiz is not None {
                quiz = got.quiz;
                current = first_open(got.quiz);
                picked = -1;
                draft = "";
                phase = "active";
            } else {
                error = got.error;
                phase = "idle";
            }
        } except RemoteError as e {
            error = error_text(e);
            phase = "idle";
        }
        busy = False;
    }

    async def submit(answer: str) {
        if quiz is None or busy {
            return;
        }
        q = quiz;
        busy = True;
        grade_error = "";
        try {
            got: AnswerOutcome = await answer_question(course.id, q.id, current, answer);
            if got.question is not None {
                updated: QuestionView = got.question;
                quiz = QuizView(
                    id=q.id,
                    course_id=q.course_id,
                    created=q.created,
                    finished=q.finished,
                    questions=[updated if x.index == updated.index else x for x in q.questions],
                );
            } else {
                grade_error = got.error;
            }
        } except RemoteError as e {
            grade_error = error_text(e);
        }
        busy = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        busy = True;
        error = "";
        try {
            got: QuizResult = await finish_quiz(course.id, quiz.id);
            result = got;
            phase = "results";
            on_changed();
        } except RemoteError as e {
            error = error_text(e);
        }
        busy = False;
    }

    def next_question {
        picked = -1;
        draft = "";
        grade_error = "";
        current = current + 1;
    }

    if phase == "loading" {
        return <Spinner label="Loading quiz..." />;
    }

    if phase == "starting" {
        return <div
            className="quiz card stack"
            style={{"alignItems": "center", "textAlign": "center", "padding": "40px"}}
        >
            <div className="spinner" style={{"width": "32px", "height": "32px"}} />
            <h2>Writing your quiz...</h2>
            <p
                className="muted"
            >Picking the concepts due for review, weakest first, and writing questions from your own notes.</p>
        </div>;
    }

    if phase == "results" and result is not None {
        r = result;
        return <div className="quiz stack" style={{"gap": "16px"}}>
            <div className="card stack" style={{"alignItems": "center", "textAlign": "center"}}>
                <div className="score-ring" style={{"color": mastery_color(r.score, 1)}}>
                    {pct(r.score)}
                </div>
                <h2>Quiz complete</h2>
                <p
                    className="muted"
                    style={{"margin": "0"}}
                >You answered {r.answered} of {r.total} questions. Mastery and review dates have been updated.</p>
                <div className="row wrap" style={{"justifyContent": "center"}}>
                    <button
                        className="btn primary"
                        onClick={lambda {
                            result = None;
                            asyncio.create_task(start());
                        }}
                    >Start another quiz</button>
                    <button
                        className="btn"
                        onClick={lambda {
                            result = None;
                            phase = "idle";
                        }}
                    >Done</button>
                </div>
            </div>
            <div className="card">
                <h3>How each concept went</h3>
                {[
                    <div key={it.concept_id} className="concept-row">
                        <div style={{"minWidth": "0"}}>
                            <div style={{"fontWeight": "600"}}>{it.concept}</div>
                            <div className="small muted">Mastery {pct(it.mastery_before)} → {pct(
                                    it.mastery_after
                                )} · next review {fmt_due(it.next_review)}</div>
                        </div>
                        <div className="mastery-bar">
                            <div
                                style={{"width": pct(it.score), "background": mastery_color(it.score, 1)}}
                            />
                        </div>
                        <span className="small" style={{"textAlign": "right"}}>
                            {pct(it.score)}
                        </span>
                    </div>
                    for it in r.items
                ]}
            </div>
            <div className="card">
                <h3>Review these next</h3>
                <p
                    className="small muted"
                    style={{"marginTop": "0"}}
                >Your weakest concepts in this course right now.</p>
                {[
                    <div key={k.id} className="concept-row">
                        <div style={{"minWidth": "0"}}>
                            <div style={{"fontWeight": "600"}}>{k.name}</div>
                            <div className="small muted">{k.definition}</div>
                        </div>
                        <div className="mastery-bar">
                            <div
                                style={{"width": pct(k.mastery), "background": mastery_color(k.mastery, k.reviews)}}
                            />
                        </div>
                        <span className={"badge " + mastery_band(k.mastery, k.reviews)}>
                            {mastery_band(k.mastery, k.reviews)}
                        </span>
                    </div>
                    for k in r.review_next
                ]}
            </div>
        </div>;
    }

    if phase == "active" and quiz is not None {
        q = quiz;
        total = len(q.questions);
        at = min(current, total - 1);
        x = q.questions[at];
        answered_count = len([y for y in q.questions if y.answered]);
        last = at >= total - 1;
        return <div className="quiz stack" style={{"gap": "16px"}}>
            <div className="row">
                <strong>Question {at + 1} of {total}</strong>
                <span className="spacer" />
                <button className="btn ghost sm" disabled={busy} onClick={finish}>End quiz</button>
            </div>
            <div className="qdots">
                {[
                    <span
                        key={y.index}
                        className={"qdot cur" if y.index == at else ("qdot done" if y.answered else "qdot")}
                    />
                    for y in q.questions
                ]}
            </div>
            <div className="card stack">
                <div className="row wrap">
                    <span className="badge">
                        {"Multiple choice" if x.kind == "mc" else "Short answer"}
                    </span>
                    {<span className="badge">Concept: {x.concept}</span> if x.answered else None}
                </div>
                <h2 style={{"margin": "0", "fontWeight": "600"}}>{x.prompt}</h2>
                {(<div>
                    {[
                        <button
                            key={str(i)}
                            className={"option right" if x.answered and o == x.correct_answer else ("option wrong" if x.answered and o == x.given and not x.correct else ("option picked" if picked == i and not x.answered else "option"))}
                            disabled={x.answered or busy}
                            onClick={lambda { picked = i; }}
                        >{chr(65 + i)}. {o}</button>
                        for (i, o) in enumerate(x.options)
                    ]}
                </div>)
                    if x.kind == "mc"
                    else None}
                {<textarea
                    className="input"
                    placeholder="Type your answer in your own words..."
                    value={draft}
                    disabled={busy}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                    if x.kind != "mc" and not x.answered
                    else None}
                {(<div className="feedback">
                    <div className="small muted">Your answer</div>
                    <div>{x.given if x.given != "" else "(no answer)"}</div>
                </div>)
                    if x.kind != "mc" and x.answered
                    else None}
                {<ErrorBox
                    message={grade_error}
                    on_retry={lambda { asyncio.create_task(submit(str(picked) if x.kind == "mc" else draft)); }}
                />
                    if grade_error != ""
                    else None}
                {<Spinner label={"Grading your answer..." if x.kind != "mc" else "Checking..."} />
                    if busy
                    else None}
                {(<div className={"feedback " + tone(x.score)}>
                    <div className="row">
                        <strong>
                            {"✅ Correct"
                                if x.score >= 0.85
                                else ("🟡 Partly right" if x.score >= 0.4 else "❌ Not quite")}
                        </strong>
                        <span className="spacer" />
                        <span className="badge">Score {round(x.score, 2)}</span>
                    </div>
                    <p style={{"margin": "6px 0"}}>{x.feedback}</p>
                    {<div className="small">
                        <span className="muted">Model answer: </span>
                        {x.correct_answer}
                    </div>
                        if x.kind != "mc"
                        else None}
                </div>)
                    if x.answered
                    else None}
                <div className="row">
                    <span className="small muted">{answered_count} answered</span>
                    <span className="spacer" />
                    {<button
                        className="btn primary"
                        disabled={busy or (x.kind == "mc" and picked < 0) or (x.kind != "mc" and draft.strip() == "")}
                        onClick={lambda { asyncio.create_task(submit(str(picked) if x.kind == "mc" else draft)); }}
                    >Check answer</button>
                        if not x.answered
                        else None}
                    {<button
                        className="btn primary"
                        onClick={next_question}
                    >Next question →</button>
                        if x.answered and not last
                        else None}
                    {<button
                        className="btn primary"
                        disabled={busy}
                        onClick={finish}
                    >See results</button>
                        if x.answered and last
                        else None}
                </div>
            </div>
            {<ErrorBox message={error} on_retry={lambda { asyncio.create_task(finish()); }} />
                if error != ""
                else None}
        </div>;
    }

    if course.concepts == 0 {
        return <Empty
            icon="🎯"
            title="Nothing to quiz yet"
            text="Upload your first notes to get started. Once concepts are extracted you can quiz yourself on them here."
        />;
    }
    return <div className="quiz stack" style={{"gap": "16px"}}>
        <div
            className="card stack"
            style={{"alignItems": "center", "textAlign": "center", "padding": "36px 24px"}}
        >
            <div style={{"fontSize": "42px"}}>🎯</div>
            <h2>Ready for a quiz?</h2>
            <p
                className="muted"
                style={{"margin": "0", "maxWidth": "460px"}}
            >{course.due} of {course.concepts} concepts are due for review. A quiz picks up to 10 of them, weakest first, with a mix of multiple-choice and short-answer questions written from your notes.
            </p>
            <button className="btn primary" disabled={busy} onClick={start}>Start quiz</button>
        </div>
        {<ErrorBox message={error} on_retry={lambda { asyncio.create_task(start()); }} />
            if error != ""
            else None}
    </div>;
}

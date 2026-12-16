impl QuizTab(course_id: str, on_change: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has quiz: QuizView | None = None;
    has history: list[QuizSummary] = [];
    has course: CourseInfo | None = None;
    has loading: bool = True;
    has error: str = "";
    has starting: bool = False;
    has start_error: str = "";
    has viewing: int = 0;
    has picked: str = "";
    has draft: str = "";
    has grading: bool = False;
    has answer_error: str = "";

    async def load {
        try {
            active = await active_quiz(course_id);
            hist = await quiz_history(course_id);
            info = await get_course(course_id);
            history = hist;
            course = info;
            quiz = active;
            if active is not None {
                viewing = min(active.current, len(active.questions) - 1);
            }
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def start {
        starting = True;
        start_error = "";
        try {
            reply = await start_quiz(course_id);
            if reply.error != "" {
                start_error = reply.error;
            } elif reply.quiz is not None {
                got: QuizView = reply.quiz;
                quiz = got;
                viewing = min(got.current, len(got.questions) - 1);
                picked = "";
                draft = "";
            }
        } except RemoteError as e {
            start_error = e.detail or "Couldn't reach the server. Check your connection and retry.";
        }
        starting = False;
    }

    async def submit {
        if quiz is None {
            return;
        }
        current: QuizView = quiz;
        q = current.questions[viewing];
        given = picked if q.kind == "mcq" else draft;
        grading = True;
        answer_error = "";
        try {
            reply = await answer_question(course_id, current.id, viewing, given);
            if reply.quiz is not None {
                quiz = reply.quiz;
            }
            if reply.error != "" {
                answer_error = reply.error;
            } else {
                courses_changed();
                await on_change();
            }
        } except RemoteError as e {
            answer_error = e.detail
                or "Couldn't reach the server. Your answer is still here: retry.";
        }
        grading = False;
    }

    def next_question {
        if quiz is None {
            return;
        }
        current: QuizView = quiz;
        picked = "";
        draft = "";
        answer_error = "";
        viewing = min(current.current, len(current.questions) - 1);
    }

    async def stop_quiz {
        if quiz is None {
            return;
        }
        current: QuizView = quiz;
        if not window.confirm("End this quiz now? Answered questions still count.") {
            return;
        }
        try {
            await abandon_quiz(course_id, current.id);
            quiz = None;
            await load();
        } except RemoteError as e {
            answer_error = e.detail;
        }
    }

    async def show_past(quiz_id: str) {
        try {
            got = await get_quiz(course_id, quiz_id);
            quiz = got;
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async def back_to_start {
        quiz = None;
        loading = True;
        await load();
    }

    async can with entry {
        await load();
    }

    if loading {
        return <Loading text="Loading quizzes…" />;
    }
    if error != "" {
        return <ErrorBox message={error} on_retry={load} />;
    }

    if starting {
        return <div className="card quiz-card">
            <Loading
                text="The AI is writing your questions from your notes… this can take up to half a minute."
            />
        </div>;
    }

    if quiz is None {
        info = course;
        due = info.due_count if info is not None else 0;
        total = info.concept_count if info is not None else 0;
        if total == 0 {
            return <EmptyState
                icon="🎯"
                title="Nothing to quiz yet"
                text="Upload your first notes in the Notes tab. Once concepts are extracted you can quiz yourself on them."
            />;
        }
        return <div className="stack" style={{"gap": "20px"}}>
            <div
                className="card quiz-card stack"
                style={{"textAlign": "center", "alignItems": "center", "width": "100%"}}
            >
                <div style={{"fontSize": "2.4rem"}} aria-hidden="true">🎯</div>
                <h2 style={{"margin": "0"}}>Ready for a quiz?</h2>
                <p
                    className="muted"
                    style={{"maxWidth": "520px"}}
                >{f"{due} of {total} concepts are due for review. "
                        if due > 0
                        else f"Nothing is due right now, so you'll practise your {min(total, 10)} "
                            f"weakest concepts. "}
                    You'll get up to 10 questions, weakest concepts first: a mix of multiple choice and short answers written only from your notes.
                </p>
                {<ErrorBox message={start_error} on_retry={start} /> if start_error != "" else None}
                <button className="btn primary" onClick={start}>Start quiz</button>
            </div>
            {<div>
                <h3>Past quizzes</h3>
                <div className="card" style={{"padding": "6px 16px"}}>
                    {[
                        <div
                            key={h.id}
                            className="row between"
                            style={{"padding": "10px 0", "borderBottom": "1px solid var(--border)"}}
                        >
                            <span>{fmt_date(h.created)} · {h.questions} questions</span>
                            <span className="row">
                                <span className={"pill " + level_of(h.score)}>{pct(h.score)}</span>
                                <button
                                    className="btn small ghost"
                                    onClick={lambda { show_past(h.id) }}
                                >View</button>
                            </span>
                        </div>
                        for h in history[:8]
                    ]}
                </div>
            </div>
                if history
                else None}
        </div>;
    }

    current: QuizView = quiz;
    if current.status == "done" {
        return <QuizResults course_id={course_id} quiz={current} on_again={back_to_start} />;
    }

    q = current.questions[viewing];
    letters = ["A", "B", "C", "D", "E", "F"];
    feedback_class = "good" if q.score >= 0.75 else ("mid" if q.score >= 0.4 else "bad");
    can_submit = (q.kind == "mcq" and picked != "") or (q.kind == "short" and draft.strip() != "");
    is_last = current.current >= len(current.questions);

    choices = [
        <button
            key={str(i)}
            className={"choice" + ((" correct" if ch == q.correct_answer else (" wrong" if ch == q.answer else "")) if q.answered else (" picked" if ch == picked else ""))}
            disabled={q.answered or grading}
            onClick={lambda { picked = ch; }}
        >
            <span className="key">{letters[i] if i < len(letters) else str(i + 1)}</span>
            <span>{ch}</span>
        </button>
        for (i, ch) in enumerate(q.choices)
    ];

    return <div className="card quiz-card stack">
        <div className="steps" aria-hidden="true">
            {[
                <span
                    key={str(x.index)}
                    className={"done" if x.answered else ("now" if x.index == viewing else "")}
                />
                for x in current.questions
            ]}
        </div>
        <div className="row between">
            <span className="muted small">Question {viewing + 1} of {len(
                    current.questions
                )} · {"Multiple choice" if q.kind == "mcq" else "Short answer"}</span>
            <span className="pill accent">{q.concept}</span>
        </div>
        <h2 style={{"fontWeight": "650"}}>{q.prompt}</h2>
        {<div>{choices}</div>
            if q.kind == "mcq"
            else (
                <div className="note-text" style={{"maxHeight": "none"}}>
                    {q.answer or "(no answer)"}
                </div>
                    if q.answered
                    else <textarea
                        value={draft}
                        rows={4}
                        disabled={grading}
                        placeholder="Write your answer in a sentence or two…"
                        aria-label="Your answer"
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    />
            )}
        {<ErrorBox message={answer_error} on_retry={submit} /> if answer_error != "" else None}
        {<div className={"feedback " + feedback_class}>
            <div className="row between">
                <b>{q.verdict}</b>
                <span className={"pill " + level_of(q.score)}>Score {f"{q.score:.2f}"}</span>
            </div>
            {<p className="small" style={{"marginTop": "8px", "marginBottom": "4px"}}>
                <b>What was right: </b>
                {q.right}
            </p>
                if q.right != "" and q.kind == "short"
                else None}
            {<p className="small" style={{"marginTop": "8px", "marginBottom": "4px"}}>
                <b>{"What was missing: " if q.kind == "short" else "Why: "}</b>
                {q.missing}
            </p>
                if q.missing != ""
                else None}
            {<p className="small" style={{"marginBottom": "0"}}>
                <b>Model answer: </b>
                {q.correct_answer}
            </p>
                if q.kind == "short"
                else None}
        </div>
            if q.answered
            else None}
        <div className="row between">
            <button className="btn ghost small" onClick={stop_quiz}>End quiz</button>
            {<button className="btn primary" onClick={next_question}>
                {"See results" if is_last else "Next question →"}
            </button>
                if q.answered
                else <button
                    className="btn primary"
                    onClick={submit}
                    disabled={not can_submit or grading}
                >{<><Spinner />Grading…</> if grading else "Check answer"}</button>}
        </div>
    </div>;
}

impl QuizResults(
    course_id: str, quiz: QuizView, on_again: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    level = level_of(quiz.score);
    correct = len([q for q in quiz.questions if q.score >= 0.6]);
    return <div className="stack quiz-card" style={{"gap": "18px"}}>
        <div className="card" style={{"textAlign": "center"}}>
            <div className="muted small">Quiz finished · {fmt_date(quiz.created)}</div>
            <div className="score-ring" style={{"color": f"var(--{level})"}}>{pct(quiz.score)}</div>
            <p className="muted">{correct} of {len(quiz.questions)} answered well. {"Great work!"
                    if quiz.score >= 0.75
                    else (
                        "Good progress — keep reviewing."
                            if quiz.score >= 0.4
                            else "These concepts need more practice."
                    )}</p>
            <div className="row" style={{"justifyContent": "center"}}>
                <button className="btn primary" onClick={on_again}>Back to quizzes</button>
                <Link className="btn" to={f"/course/{course_id}/map"}>Open concept map</Link>
            </div>
        </div>
        {<div className="card">
            <h3>Review these next</h3>
            {[
                <div
                    key={c.id}
                    className="row between"
                    style={{"padding": "8px 0", "borderBottom": "1px solid var(--border)"}}
                >
                    <div className="grow">
                        <b>{c.name}</b>
                        <div className="small muted">{c.definition}</div>
                    </div>
                    <div className="stack" style={{"gap": "4px", "alignItems": "flex-end"}}>
                        <LevelPill level={c.level} mastery={c.mastery} />
                        <span className="small muted">review {fmt_due(c.next_review)}</span>
                    </div>
                </div>
                for c in quiz.review_next
            ]}
        </div>
            if quiz.review_next
            else None}
        <div className="card">
            <h3>Mastery changes</h3>
            {[
                <div key={ch.concept_id + str(i)} className="concept-row">
                    <span>{ch.concept}</span>
                    <Meter value={ch.after} level={ch.level} />
                    <span className="small" style={{"textAlign": "right"}}>{pct(ch.before)} → <b>
                            {pct(ch.after)}
                        </b></span>
                </div>
                for (i, ch) in enumerate(quiz.changes)
            ]}
        </div>
        <div className="card">
            <h3>Your answers</h3>
            {[
                <details
                    key={str(q.index)}
                    style={{"padding": "8px 0", "borderBottom": "1px solid var(--border)"}}
                >
                    <summary className="row between" style={{"cursor": "pointer"}}>
                        <span className="grow">{"✅" if q.score >= 0.6 else "❌"} {q.prompt}</span>
                        <span className={"pill " + level_of(q.score)}>{f"{q.score:.2f}"}</span>
                    </summary>
                    <div className="small" style={{"marginTop": "8px"}}>
                        <p><b>Your answer: </b>{q.answer or "(none)"}</p>
                        <p>
                            <b>{"Correct answer" if q.kind == "mcq" else "Model answer"}: </b>
                            {q.correct_answer}
                        </p>
                        <p className="muted">{q.verdict} {q.missing}</p>
                    </div>
                </details>
                for q in quiz.questions
                if q.answered
            ]}
        </div>
    </div>;
}

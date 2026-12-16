impl score_tone(score: float) -> str {
    if score >= 0.8 {
        return "green";
    }
    if score >= 0.5 {
        return "yellow";
    }
    return "red";
}

impl score_word(score: float) -> str {
    if score >= 0.8 {
        return "Correct";
    }
    if score >= 0.5 {
        return "Partly right";
    }
    if score > 0 {
        return "Mostly missed";
    }
    return "Incorrect";
}

impl QuizTab(courseId: str) -> JsxElement {
    has phase: str = "loading";
    has overview: QuizOverview | None = None;
    has quiz: QuizView | None = None;
    has current: int = 0;
    has choice: int = -1;
    has text: str = "";
    has grading: bool = False;
    has error: str = "";
    has answerError: str = "";
    has results: QuizResults | None = None;
    has finishing: bool = False;

    def first_open(q: QuizView) -> int {
        for qv in q.questions {
            if not qv.answered {
                return qv.index;
            }
        }
        return max(len(q.questions) - 1, 0);
    }

    async def load {
        error = "";
        try {
            ov: QuizOverview = await quiz_overview(courseId);
            overview = ov;
            if ov.active is not None {
                quiz = ov.active;
                current = first_open(ov.active);
                choice = -1;
                text = "";
                phase = "question";
            } else {
                phase = "start";
            }
        } except Exception as e {
            error = error_text(e);
            phase = "start";
        }
    }

    async can with entry {
        await load();
    }

    async def start {
        phase = "writing";
        error = "";
        try {
            r: QuizStart = await start_quiz(courseId);
            if r.error != "" or r.quiz is None {
                error = r.error or "Could not start a quiz.";
                phase = "start";
                return;
            }
            quiz = r.quiz;
            current = first_open(r.quiz);
            choice = -1;
            text = "";
            results = None;
            phase = "question";
        } except Exception as e {
            error = error_text(e);
            phase = "start";
        }
    }

    def set_question(qv: QuestionView) {
        if quiz is None {
            return;
        }
        qs = [qv if x.index == qv.index else x for x in quiz.questions];
        quiz = QuizView(
            id=quiz.id, created=quiz.created, questions=qs, finished=quiz.finished, extra=quiz.extra
        );
    }

    async def submit {
        if quiz is None or grading {
            return;
        }
        qv = quiz.questions[current];
        given = str(choice) if qv.kind == "mcq" else text;
        if qv.kind == "mcq" and choice < 0 {
            answerError = "Pick an answer first.";
            return;
        }
        grading = True;
        answerError = "";
        try {
            r: AnswerResult = await answer_question(courseId, quiz.id, current, given);
            if r.error != "" or r.question is None {
                answerError = r.error or "Could not grade that answer.";
            } else {
                set_question(r.question);
            }
        } except Exception as e {
            answerError = error_text(e);
        }
        grading = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        finishing = True;
        error = "";
        try {
            r: QuizResults = await finish_quiz(courseId, quiz.id);
            results = r;
            phase = "results";
        } except Exception as e {
            error = error_text(e);
        }
        finishing = False;
    }

    async def next_question {
        if quiz is None {
            return;
        }
        if current + 1 >= len(quiz.questions) {
            await finish();
            return;
        }
        current = current + 1;
        choice = -1;
        text = "";
        answerError = "";
    }

    async def quit {
        if quiz is None {
            return;
        }
        if not window.confirm("Stop this quiz? Answers you already gave still count.") {
            return;
        }
        try {
            await abandon_quiz(courseId, quiz.id);
        } except Exception as e {
            error = error_text(e);
        }
        quiz = None;
        phase = "loading";
        await load();
    }

    if phase == "loading" {
        return <Spinner label="Loading quiz…" />;
    }

    if phase == "writing" {
        return <div className="card quiz-wait">
            <Spinner />
            <h3>Writing your quiz…</h3>
            <p
                className="muted"
            >The AI is writing questions from your notes for the concepts that are due, weakest first. This takes a few seconds.</p>
        </div>;
    }

    if phase == "results" and results is not None {
        r = results;
        pct = int(r.score * 100);
        return <div className="quiz-results">
            <div className="card results-head">
                <div
                    className={"score-ring tone-" + score_tone(r.score)}
                    style={{"--pct": f"{pct}"}}
                ><span>{pct}%</span></div>
                <div>
                    <h2>Quiz complete</h2>
                    <p
                        className="muted"
                    >You answered {r.answered} of {r.total} questions. Mastery scores and review dates are updated.</p>
                    <div className="row">
                        <button
                            className="btn btn-primary"
                            onClick={start}
                        >Start another quiz</button>
                        <Link className="btn" to={f"/course/{courseId}/map"}>Open concept map</Link>
                    </div>
                </div>
            </div>
            <div className="two-col">
                <div className="card">
                    <h3>This quiz</h3>
                    <ul className="result-list">
                        {[
                            <li key={str(i) + it.concept_id}>
                                <span className={"badge badge-" + score_tone(it.score)}>{int(
                                        it.score * 100
                                    )}%</span>
                                <span className="result-name">{it.name}</span>
                                <span className="small muted">now {int(
                                        it.mastery * 100
                                    )}% · next {due_text(it.next_review)}</span>
                            </li>
                            for (i, it) in enumerate(r.items)
                        ]}
                    </ul>
                </div>
                <div className="card">
                    <h3>Review these next</h3>
                    <p className="small muted">Your weakest concepts and the ones due soonest.</p>
                    <ul className="result-list">
                        {[
                            <li key={it.concept_id}>
                                <span
                                    className="dot"
                                    style={{"background": band_color(it.mastery, it.reviews)}}
                                ></span>
                                <span className="result-name">{it.name}</span>
                                <span className="small muted">{int(it.mastery * 100)}% · {"due "
                                        + due_text(it.next_review)
                                        if it.reviews > 0
                                        else "not quizzed yet"}</span>
                            </li>
                            for it in r.review_next
                        ]}
                    </ul>
                </div>
            </div>
        </div>;
    }

    if phase == "question" and quiz is not None and len(quiz.questions) > 0 {
        qv = quiz.questions[min(current, len(quiz.questions) - 1)];
        total = len(quiz.questions);
        answered = len([x for x in quiz.questions if x.answered]);
        last = current + 1 >= total;
        return <div className="quiz-run">
            <div className="quiz-top">
                <span className="small muted">Question {current + 1} of {total}</span>
                <div className="quiz-dots">
                    {[
                        <span
                            key={x.index}
                            className={"qdot" + (" now" if x.index == current else "") + (" tone-" + score_tone(x.score) if x.answered else "")}
                        ></span>
                        for x in quiz.questions
                    ]}
                </div>
                <button className="btn btn-ghost btn-small" onClick={quit}>Stop quiz</button>
            </div>
            {<ErrorBox message={error} /> if error != "" else None}
            <div className="card question-card">
                <div className="row">
                    <span className="badge badge-blue">{qv.concept}</span>
                    <span className="badge">
                        {"Multiple choice" if qv.kind == "mcq" else "Short answer"}
                    </span>
                </div>
                <h2 className="question">{qv.prompt}</h2>
                {<div className="choices" role="radiogroup">
                    {[
                        <button
                            key={i}
                            role="radio"
                            aria-checked={choice == i or (qv.answered and qv.answer == ch)}
                            disabled={qv.answered or grading}
                            className={"choice" + (" picked" if (choice == i and not qv.answered) or (qv.answered and qv.answer == ch) else "") + (" right" if qv.answered and qv.correct == ch else "") + (" wrong" if qv.answered and qv.answer == ch and qv.correct != ch else "")}
                            onClick={lambda { choice = i; }}
                        >
                            <span className="choice-key">
                                {"ABCDEF"[i] if i < 6 else str(i + 1)}
                            </span>
                            <span>{ch}</span>
                        </button>
                        for (i, ch) in enumerate(qv.choices)
                    ]}
                </div>
                    if qv.kind == "mcq"
                    else <textarea
                        className="answer-box"
                        rows={4}
                        disabled={qv.answered or grading}
                        value={qv.answer if qv.answered else text}
                        placeholder="Type your answer in your own words…"
                        onInput={lambda (e: any) { text = e.target.value; }}
                    ></textarea>}
                {<ErrorBox
                    message={answerError}
                    onRetry={submit if answerError != "Pick an answer first." else None}
                />
                    if answerError != ""
                    else None}
                {<div className={"feedback tone-" + score_tone(qv.score)}>
                    <div className="feedback-head">
                        <strong>{score_word(qv.score)}</strong>
                        <span className={"badge badge-" + score_tone(qv.score)}>{int(
                                qv.score * 100
                            )}%</span>
                    </div>
                    <p>{qv.feedback}</p>
                    {<p className="small"><strong>Model answer:</strong> {qv.correct}</p>
                        if qv.kind != "mcq"
                        else None}
                    {<p className="small"><strong>Right answer:</strong> {qv.correct}</p>
                        if qv.kind == "mcq" and qv.score < 1
                        else None}
                </div>
                    if qv.answered
                    else None}
                <div className="quiz-actions">
                    {<button className="btn btn-primary" disabled={grading} onClick={submit}>
                        {<Spinner /> if grading else None}
                        {" Grading…" if grading else "Check answer"}
                    </button>
                        if not qv.answered
                        else <button
                            className="btn btn-primary"
                            disabled={finishing}
                            onClick={next_question}
                        >
                            {("Finishing…" if finishing else "See results")
                                if last
                                else "Next question"}
                        </button>}
                    {<button
                        className="btn btn-ghost"
                        disabled={grading}
                        onClick={submit}
                    >I don't know</button>
                        if not qv.answered and qv.kind != "mcq" and text.strip() == ""
                        else None}
                    <span className="small muted">{answered} answered</span>
                </div>
            </div>
        </div>;
    }

    ov = overview;
    if ov is not None and ov.total == 0 {
        return <EmptyState
            icon="❓"
            title="Nothing to quiz yet"
            text="Upload notes first. Once StudyGraph has found concepts, quizzes pick the ones that are due, weakest first."
        >
            <Link className="btn btn-primary" to={f"/course/{courseId}/notes"}>Upload notes</Link>
        </EmptyState>;
    }
    return <div className="quiz-start">
        {<ErrorBox message={error} onRetry={start if ov is not None else load} />
            if error != ""
            else None}
        <div className="card start-card">
            <h2>Ready for a quiz?</h2>
            <p
                className="muted"
            >Each quiz picks up to 10 concepts that are due for review, weakest first, and mixes multiple-choice and short-answer questions written only from your notes.</p>
            {<div className="stat-row">
                <div className="stat">
                    <span className="stat-num">{ov.due}</span>
                    <span className="stat-label">due now</span>
                </div>
                <div className="stat">
                    <span className="stat-num">{ov.total}</span>
                    <span className="stat-label">concepts</span>
                </div>
                <div className="stat">
                    <span className="stat-num">{ov.taken}</span>
                    <span className="stat-label">quizzes taken</span>
                </div>
            </div>
                if ov is not None
                else None}
            {<p
                className="small muted"
            >Nothing is due right now, so this quiz will practise your weakest concepts.</p>
                if ov is not None and ov.due == 0
                else None}
            <button className="btn btn-primary" onClick={start}>Start quiz</button>
        </div>
        {<div className="card">
            <h3>Last quiz: {int(ov.last.score * 100)}%</h3>
            <p className="small muted">{when(
                    ov.last.created
                )} · {ov.last.answered} of {ov.last.total} answered · review these next</p>
            <ul className="result-list">
                {[
                    <li key={it.concept_id}>
                        <span
                            className="dot"
                            style={{"background": band_color(it.mastery, it.reviews)}}
                        ></span>
                        <span className="result-name">{it.name}</span>
                        <span className="small muted">{int(it.mastery * 100)}% · {"due "
                                + due_text(it.next_review)
                                if it.reviews > 0
                                else "not quizzed yet"}</span>
                    </li>
                    for it in ov.last.review_next
                ]}
            </ul>
        </div>
            if ov is not None and ov.last is not None
            else None}
    </div>;
}

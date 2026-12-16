impl score_class(score: float) -> str {
    if score >= 0.8 {
        return "good";
    }
    if score >= 0.4 {
        return "mid";
    }
    return "bad";
}

impl QuizTab(courseId: str) -> JsxElement {
    has overview: QuizOverview | None = None;
    has loadError: str = "";
    has quiz: QuizView | None = None;
    has graded: dict[str, QuestionView] = {};
    has index: int = 0;
    has picked: int = -1;
    has draft: str = "";
    has busy: str = "";
    has actionError: str = "";
    has retry: str = "";
    has result: QuizResult | None = None;

    async def load {
        loadError = "";
        try {
            got: QuizOverview = await quiz_overview(courseId);
            overview = got;
            active = got.active;
            if active is not None and quiz is None {
                first = 0;
                for (i, q) in enumerate(active.questions) {
                    if q.answered and i == first {
                        first = i + 1;
                    }
                }
                quiz = active;
                graded = {};
                index = min(first, len(active.questions) - 1);
            }
        } except RemoteError as err {
            loadError = err.detail;
        }
    }

    async def start {
        busy = "starting";
        actionError = "";
        result = None;
        try {
            got: QuizView = await start_quiz(courseId);
            quiz = got;
            graded = {};
            index = 0;
            picked = -1;
            draft = "";
        } except RemoteError as err {
            actionError = err.detail;
            retry = "start";
        }
        busy = "";
    }

    def shown(q: QuestionView) -> QuestionView {
        return graded[q.id] if q.id in graded else q;
    }

    async def submit {
        if quiz is None {
            return;
        }
        q = shown(quiz.questions[index]);
        response = str(picked) if q.kind == "mc" else draft;
        if response.strip() == "" or response == "-1" {
            return;
        }
        busy = "grading";
        actionError = "";
        try {
            updated: QuestionView = await answer_question(courseId, quiz.id, q.id, response);
            next = dict(graded);
            next[updated.id] = updated;
            graded = next;
        } except RemoteError as err {
            actionError = err.detail;
            retry = "submit";
        }
        busy = "";
    }

    def advance {
        index = index + 1;
        picked = -1;
        draft = "";
        actionError = "";
    }

    async def finish {
        if quiz is None {
            return;
        }
        busy = "finishing";
        actionError = "";
        try {
            got: QuizResult = await finish_quiz(courseId, quiz.id);
            result = got;
            quiz = None;
            graded = {};
            announce("studygraph:courses");
            await load();
        } except RemoteError as err {
            actionError = err.detail;
            retry = "finish";
        }
        busy = "";
    }

    async def quit {
        if quiz is None {
            return;
        }
        if not window.confirm("Stop this quiz? Answers you gave so far still count.") {
            return;
        }
        try {
            await abandon_quiz(courseId, quiz.id);
        } except RemoteError as err {
            actionError = err.detail;
        }
        quiz = None;
        graded = {};
        await load();
    }

    def again {
        if retry == "start" {
            asyncio.create_task(start());
        } elif retry == "submit" {
            asyncio.create_task(submit());
        } elif retry == "finish" {
            asyncio.create_task(finish());
        }
    }

    async can with entry {
        await load();
    }

    problem = <ErrorBox message={actionError} onRetry={again} title="That did not work." />
        if actionError != ""
        else None;

    if loadError != "" {
        return <ErrorBox
            message={loadError}
            onRetry={lambda { asyncio.create_task(load()); }}
            title="Could not load quizzes."
        />;
    }
    if overview is None {
        return <Spinner label="Loading quizzes…" />;
    }
    info: QuizOverview = overview;

    if result is not None {
        res: QuizResult = result;
        rows = [
            <div key={str(i) + r.concept} className="result-row">
                <span
                    className="legend-dot"
                    style={{"background": mastery_color(r.mastery, 1)}}
                ></span>
                <span style={{"flex": "1"}}>{r.concept}</span>
                <span
                    className={"pill " + ("ok" if r.score >= 0.8 else ("warn" if r.score >= 0.4 else "bad"))}
                >{pct(r.score)}</span>
                <span
                    className="muted small"
                    style={{"width": "130px", "textAlign": "right"}}
                >mastery {pct(r.mastery)}</span>
            </div>
            for (i, r) in enumerate(res.rows)
        ];
        upcoming = [
            <div key={c.id} className="result-row">
                <span
                    className="legend-dot"
                    style={{"background": mastery_color(c.mastery, c.reviews)}}
                ></span>
                <span style={{"flex": "1"}}>{c.name}</span>
                <span className="muted small">{mastery_label(c.mastery, c.reviews)} · {"due now"
                        if c.reviews == 0 or c.due <= Date.now() / 1000
                        else "due " + when(c.due)}</span>
            </div>
            for c in res.review_next
        ];
        return <div className="quiz-card">
            <div className="card" style={{"textAlign": "center"}}>
                <div className="muted">Quiz complete</div>
                <div className="score-big">{pct(res.score)}</div>
                <div className="muted">You answered {res.answered} of {res.total} questions.</div>
                <div className="row" style={{"justifyContent": "center", "marginTop": "1rem"}}>
                    <button className="btn primary" onClick={start} disabled={busy != ""}>
                        {"Writing your quiz…" if busy == "starting" else "Start another quiz"}
                    </button>
                    <Link className="btn" to={f"/course/{courseId}/map"}>See the concept map</Link>
                </div>
                {problem}
            </div>
            <div className="grid cols-2" style={{"marginTop": "1rem"}}>
                <div className="card">
                    <h3>How you did</h3>
                    {rows if len(rows) > 0 else <p className="muted">No questions answered.</p>}
                </div>
                <div className="card">
                    <h3>Review next</h3>
                    <p
                        className="muted small"
                    >The concepts due soonest, weakest first. Your next quiz starts with these.</p>
                    {upcoming}
                </div>
            </div>
        </div>;
    }

    if quiz is not None and len(quiz.questions) > 0 {
        run: QuizView = quiz;
        q = shown(run.questions[min(index, len(run.questions) - 1)]);
        last = index >= len(run.questions) - 1;
        answered_count = len([x for x in run.questions if shown(x).answered]);
        choices = [
            <button
                key={str(i)}
                className={"choice" + (" right" if q.answered and i == q.answer_index else (" wrong" if q.answered and str(i) == q.response else (" picked" if not q.answered and picked == i else "")))}
                disabled={q.answered or busy != ""}
                onClick={lambda { picked = i; }}
            ><strong>{"ABCDEF"[i]}.</strong> {c}</button>
            for (i, c) in enumerate(q.choices)
        ];
        answer_area: any = <div>{choices}</div>;
        if q.kind != "mc" {
            answer_area = <textarea
                className="textarea"
                placeholder="Write your answer in a sentence or two…"
                value={q.response if q.answered else draft}
                disabled={q.answered or busy != ""}
                onInput={lambda (e: any) { draft = e.target.value; }}
            ></textarea>;
        }
        ready = picked >= 0 if q.kind == "mc" else draft.strip() != "";
        feedback: any = None;
        if q.answered {
            feedback = <div className={"feedback " + score_class(q.score)}>
                <div className="row">
                    <strong>
                        {"Great!"
                            if q.score >= 0.8
                            else ("Partly right" if q.score >= 0.4 else "Not quite")}
                    </strong>
                    <span className="spacer"></span>
                    <span
                        className={"pill " + ("ok" if q.score >= 0.8 else ("warn" if q.score >= 0.4 else "bad"))}
                    >Score {pct(q.score)}</span>
                </div>
                <div className="prose" style={{"marginTop": "0.4rem"}}>{q.feedback}</div>
                {<div className="small" style={{"marginTop": "0.5rem"}}><strong
                    >Model answer:</strong> {q.correct}</div>
                    if q.kind != "mc"
                    else None}
            </div>;
        }
        action: any = <button
            className="btn primary"
            disabled={not ready or busy != ""}
            onClick={submit}
        >{"Grading…" if busy == "grading" else "Check answer"}</button>;
        if q.answered and not last {
            action = <button className="btn primary" onClick={advance}>Next question →</button>;
        } elif q.answered and last {
            action = <button className="btn primary" disabled={busy != ""} onClick={finish}>
                {"Saving…" if busy == "finishing" else "See results"}
            </button>;
        }
        return <div className="quiz-card">
            <div className="card">
                <div className="row">
                    <span className="muted small">Question {index + 1} of {len(
                            run.questions
                        )}</span>
                    <span className="pill info">{q.concept}</span>
                    <span className="pill">
                        {"Multiple choice" if q.kind == "mc" else "Short answer"}
                    </span>
                    <span className="spacer"></span>
                    <button className="btn small ghost" onClick={quit}>Stop quiz</button>
                </div>
                <div className="progress-bar" style={{"marginTop": "0.6rem"}}>
                    <span
                        style={{"width": f"{round(answered_count * 100 / len(run.questions))}%"}}
                    ></span>
                </div>
                <div className="quiz-q">{q.question}</div>
                {answer_area}
                {<Spinner label="The AI is grading your answer…" /> if busy == "grading" else None}
                {problem}
                {feedback}
                <div className="row" style={{"marginTop": "1rem"}}>
                    {<button
                        className="btn ghost"
                        onClick={lambda {
                            index = index - 1;
                            picked = -1;
                            draft = "";
                        }}
                        disabled={busy != ""}
                    >← Back</button>
                        if index > 0
                        else None}
                    <span className="spacer"></span>
                    {<button
                        className="btn ghost"
                        onClick={finish}
                        disabled={busy != ""}
                    >Finish early</button>
                        if not q.answered and answered_count > 0
                        else None}
                    {action}
                </div>
            </div>
        </div>;
    }

    if info.concepts == 0 {
        return <EmptyState
            icon="🎯"
            title="Nothing to quiz yet"
            text="Upload your first notes to get started. Once StudyGraph has found some concepts, you can quiz yourself on them here."
        >
            <Link className="btn primary" to={f"/course/{courseId}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }
    return <div className="quiz-card">
        <div className="card">
            <h2>Ready for a quiz?</h2>
            <p
                className="muted"
            >StudyGraph picks up to 10 concepts that are due for review, weakest first, and writes a mix of multiple-choice and short-answer questions from your own notes. Short answers are graded by the AI with an explanation.</p>
            <div className="grid cols-3" style={{"margin": "1rem 0"}}>
                <div className="stat">
                    <span className="num">{info.due}</span>
                    <span className="lbl">due for review</span>
                </div>
                <div className="stat">
                    <span className="num">{info.fresh}</span>
                    <span className="lbl">never quizzed</span>
                </div>
                <div className="stat">
                    <span className="num">{info.weak}</span>
                    <span className="lbl">weak concepts</span>
                </div>
                <div className="stat">
                    <span className="num">{info.quizzes}</span>
                    <span className="lbl">quizzes taken</span>
                </div>
            </div>
            <button className="btn primary" onClick={start} disabled={busy != ""}>
                {"Writing your quiz…" if busy == "starting" else "Start quiz"}
            </button>
            {<Spinner
                label="The AI is writing questions from your notes. This takes a few seconds…"
            />
                if busy == "starting"
                else None}
            {problem}
        </div>
        <div className="card" style={{"marginTop": "1rem"}}>
            <h3>How spaced repetition works here</h3>
            <ul className="muted small">
                <li
                >Each answer scores 0 to 1. Mastery is the first score, then 60% old mastery + 40% new score.</li>
                <li
                >Score 0.6 or more: the concept comes back after 1 day, then 3 days, then the gap grows by 1.5–2.5× each time.</li>
                <li>Score under 0.6: the gap resets and the concept is due again straight away.</li>
            </ul>
        </div>
    </div>;
}

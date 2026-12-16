impl with_question(q: QuizInfo, item: QuizQuestion) -> QuizInfo {
    qs = [item if x.index == item.index else x for x in q.questions];
    return QuizInfo(
        id=q.id,
        created=q.created,
        status=q.status,
        questions=qs,
        score=q.score,
        finished=q.finished,
    );
}

impl first_open(q: QuizInfo) -> int {
    for x in q.questions {
        if not x.answered {
            return x.index;
        }
    }
    return max(0, len(q.questions) - 1);
}

impl tone(score: float) -> str {
    if score >= 0.75 {
        return "good";
    }
    if score >= 0.4 {
        return "mid";
    }
    return "bad";
}

impl ScoreRing(score: float) -> JsxElement {
    r = 54;
    circ = 2 * 3.14159 * r;
    filled = circ * max(0.0, min(1.0, score));
    color = band_color(band(score, 1));
    return <svg
        className="score-ring"
        viewBox="0 0 140 140"
        role="img"
        aria-label={"Score " + pct(score)}
    >
        <circle cx="70" cy="70" r={r} fill="none" stroke="var(--surface-2)" strokeWidth="14" />
        <circle
            cx="70"
            cy="70"
            r={r}
            fill="none"
            stroke={color}
            strokeWidth="14"
            strokeLinecap="round"
            strokeDasharray={str(filled) + " " + str(circ)}
            transform="rotate(-90 70 70)"
        />
        <text x="70" y="78" textAnchor="middle" fontSize="28" fontWeight="700" fill="var(--text)">
            {pct(score)}
        </text>
    </svg>;
}

impl Feedback(q: QuizQuestion) -> JsxElement {
    r = q.result;
    t = tone(r.score);
    head = "Correct!"
        if r.correct and q.kind == "mcq"
        else ("Great answer" if t == "good" else ("Partly right" if t == "mid" else "Not quite"));
    return <div className={"feedback " + t} role="status">
        <div className="row">
            <strong style={{"flex": "1"}}>{head}</strong>
            <span className="badge">{"Score " + pct(r.score)}</span>
        </div>
        <p style={{"margin": "6px 0 0"}}>{r.feedback}</p>
        {<div style={{"marginTop": "8px"}}>
            <strong className="small">What you got right</strong>
            <ul>{[<li key={p}>{p}</li> for p in r.right_points]}</ul>
        </div>
            if len(r.right_points) > 0
            else None}
        {<div style={{"marginTop": "8px"}}>
            <strong className="small">What was missing</strong>
            <ul>{[<li key={p}>{p}</li> for p in r.missing_points]}</ul>
        </div>
            if len(r.missing_points) > 0
            else None}
        {<div style={{"marginTop": "8px"}} className="small">
            <strong>Model answer: </strong>
            {r.correct_answer}
        </div>
            if q.kind == "short" and r.correct_answer != ""
            else None}
    </div>;
}

impl Results(courseId: str, res: QuizResults, onAgain: any, onHome: any) -> JsxElement {
    q = res.quiz;
    answered = [x for x in q.questions if x.answered];
    right = len([x for x in answered if x.result.score >= 0.6]);
    return <div className="quiz-wrap stack">
        <div className="card" style={{"textAlign": "center"}}>
            <ScoreRing score={q.score} />
            <h2>
                {"Excellent work!"
                    if q.score >= 0.8
                    else ("Nice progress!" if q.score >= 0.5 else "Keep going, you're learning!")}
            </h2>
            <p className="muted">
                {str(right)
                    + " of "
                    + str(len(q.questions))
                    + " answered well. Your mastery scores and review dates have been updated."}
            </p>
            <div className="row" style={{"justifyContent": "center"}}>
                <button className="btn primary" onClick={onAgain}><Icon
                        name="refresh"
                        size={16}
                    />Start another quiz</button>
                <button className="btn" onClick={lambda { onHome(); }}>Back to quizzes</button>
            </div>
        </div>
        <div className="card">
            <h3 style={{"fontSize": "16px", "marginBottom": "6px"}}>Concepts to review next</h3>
            <p
                className="muted small"
                style={{"marginTop": "0"}}
            >Weakest first. These will come back in your next quizzes.</p>
            {[
                <div key={c.id} className="result-row">
                    <span
                        className="course-dot"
                        style={{"background": band_color(band(c.mastery, c.reviews))}}
                    />
                    <div style={{"flex": "1", "minWidth": "0"}}>
                        <strong>{c.name}</strong>
                        <div className="muted small">{due_text(c.due)}</div>
                    </div>
                    <MasteryBadge mastery={c.mastery} reviews={c.reviews} />
                </div>
                for c in res.review_next
            ]}
            <Link
                to={"/course/" + courseId + "/map"}
                className="btn small"
                style={{"marginTop": "10px"}}
            ><Icon name="graph" size={14} />Open concept map</Link>
        </div>
        <div className="card">
            <h3 style={{"fontSize": "16px", "marginBottom": "6px"}}>Your answers</h3>
            {[
                <div key={x.index} className="result-row">
                    <span
                        className={"badge " + ("strong" if x.result.score >= 0.75 else ("learning" if x.result.score >= 0.4 else "weak"))}
                    >{pct(x.result.score) if x.answered else "skipped"}</span>
                    <div style={{"flex": "1", "minWidth": "0"}}>
                        <div className="muted small">{x.concept_name}</div>
                        <div>{x.prompt}</div>
                    </div>
                </div>
                for x in q.questions
            ]}
        </div>
    </div>;
}

impl QuizTab(courseId: str, onChanged: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has view: str = "loading";
    has quiz: QuizInfo | None = None;
    has current: int = 0;
    has picked: int = -1;
    has draft: str = "";
    has busy: bool = False;
    has problem: str = "";
    has results: QuizResults | None = None;
    has history: list[QuizSummary] = [];
    has dueCount: int = 0;
    has conceptCount: int = 0;

    async def load_home {
        problem = "";
        try {
            active: QuizInfo | None = await get_active_quiz(courseId);
            if active is not None {
                quiz = active;
                current = first_open(active);
                picked = -1;
                draft = "";
                view = "active";
                return;
            }
            history = await list_quizzes(courseId);
            for c in await list_courses() {
                if c.id == courseId {
                    dueCount = c.due_count;
                    conceptCount = c.concept_count;
                }
            }
        } except Exception as e {
            problem = err_text(e);
        }
        view = "home";
    }

    async def start {
        problem = "";
        view = "starting";
        try {
            made: QuizInfo = await start_quiz(courseId);
            quiz = made;
            current = first_open(made);
            picked = -1;
            draft = "";
            view = "active";
        } except Exception as e {
            problem = err_text(e);
            view = "home";
        }
    }

    async def submit {
        if quiz is None or busy {
            return;
        }
        q = quiz.questions[current];
        answer = str(picked) if q.kind == "mcq" else draft;
        if q.kind == "mcq" and picked < 0 {
            return;
        }
        busy = True;
        problem = "";
        try {
            done: QuizQuestion = await answer_question(courseId, quiz.id, current, answer);
            quiz = with_question(quiz, done);
        } except Exception as e {
            problem = err_text(e);
        }
        busy = False;
    }

    async def finish {
        if quiz is None {
            return;
        }
        busy = True;
        problem = "";
        try {
            res: QuizResults = await finish_quiz(courseId, quiz.id);
            results = res;
            view = "results";
            await onChanged();
        } except Exception as e {
            problem = err_text(e);
        }
        busy = False;
    }

    def next_question {
        if quiz is None {
            return;
        }
        current = min(current + 1, len(quiz.questions) - 1);
        picked = -1;
        draft = "";
        problem = "";
    }

    async def open_results(qid: str) {
        problem = "";
        try {
            results = await get_quiz_results(courseId, qid);
            view = "results";
        } except Exception as e {
            problem = err_text(e);
        }
    }

    async def go_home {
        view = "loading";
        await load_home();
    }

    async can with entry {
        await load_home();
    }

    if view == "loading" {
        return <Spinner label="Loading quizzes..." />;
    }
    if view == "starting" {
        return <div
            className="quiz-wrap card"
            style={{"textAlign": "center", "padding": "48px 24px"}}
        >
            <div className="spinner big" style={{"margin": "0 auto 16px"}} />
            <h3>Writing your quiz...</h3>
            <p
                className="muted"
            >Picking the concepts due for review, weakest first, and writing questions from your notes. This takes a few seconds.</p>
        </div>;
    }
    if view == "results" and results is not None {
        return <Results
            courseId={courseId}
            res={results}
            onAgain={start}
            onHome={lambda { asyncio.create_task(go_home()); }}
        />;
    }
    if view == "active" and quiz is not None and len(quiz.questions) > 0 {
        q = quiz.questions[current];
        total = len(quiz.questions);
        is_last = current == total - 1;
        all_done = len([x for x in quiz.questions if not x.answered]) == 0;
        return <div className="quiz-wrap">
            <div className="quiz-progress" aria-hidden="true">
                {[
                    <span
                        key={x.index}
                        className={"done" if x.answered else ("current" if x.index == current else "")}
                    />
                    for x in quiz.questions
                ]}
            </div>
            <div className="card">
                <div className="row">
                    <span className="badge accent">
                        {"Question " + str(current + 1) + " of " + str(total)}
                    </span>
                    <span className="badge">
                        {"Multiple choice" if q.kind == "mcq" else "Short answer"}
                    </span>
                    <span className="spacer" />
                    <span className="muted small">{q.concept_name}</span>
                </div>
                <div className="question">{q.prompt}</div>
                {<div role="radiogroup" aria-label="Answer choices">
                    {[
                        <button
                            key={str(i)}
                            className={"choice " + ("right" if q.answered and ch == q.result.correct_answer else ("wrong" if q.answered and ch == q.result.your_answer and not q.result.correct else ("picked" if not q.answered and picked == i else "")))}
                            role="radio"
                            aria-checked={picked == i}
                            disabled={q.answered or busy}
                            onClick={lambda { picked = i; }}
                        >
                            <span className="letter">
                                {LETTERS[i] if i < len(LETTERS) else str(i + 1)}
                            </span>
                            <span>{ch}</span>
                        </button>
                        for (i, ch) in enumerate(q.choices)
                    ]}
                </div>
                    if q.kind == "mcq"
                    else <div>
                        <textarea
                            className="textarea"
                            rows={4}
                            placeholder="Write your answer in your own words..."
                            aria-label="Your answer"
                            value={q.result.your_answer if q.answered else draft}
                            disabled={q.answered or busy}
                            onInput={lambda (e: any) { draft = e.target.value; }}
                        />
                    </div>}
                <ErrorBox message={problem} onRetry={submit if not q.answered else finish} />
                {<Feedback q={q} /> if q.answered else None}
                <div className="row" style={{"marginTop": "16px"}}>
                    <span className="muted small">
                        {"Graded by AI against your notes" if q.kind == "short" else ""}
                    </span>
                    <span className="spacer" />
                    {<button
                        className="btn primary"
                        onClick={submit}
                        disabled={busy or (q.kind == "mcq" and picked < 0)}
                    >
                        {<div
                            className="spinner"
                            style={{"width": "14px", "height": "14px", "borderTopColor": "#fff"}}
                        />
                            if busy
                            else None}
                        {("Grading..." if q.kind == "short" else "Checking...")
                            if busy
                            else ("Check answer" if q.kind == "mcq" else "Submit answer")}
                    </button>
                        if not q.answered
                        else None}
                    {<button
                        className="btn primary"
                        onClick={lambda { next_question(); }}
                    >Next question<Icon name="arrow" size={16} /></button>
                        if q.answered and not is_last and not all_done
                        else None}
                    {<button className="btn primary" onClick={finish} disabled={busy}>
                        {"Finishing..." if busy else "See results"}
                        <Icon name="arrow" size={16} />
                    </button>
                        if q.answered and (is_last or all_done)
                        else None}
                </div>
            </div>
        </div>;
    }
    return <div className="quiz-wrap stack">
        <ErrorBox message={problem} onRetry={start if conceptCount > 0 else load_home} />
        {<EmptyState
            icon="quiz"
            title="No concepts to quiz yet"
            text="Upload your first notes to get started. Once concepts are extracted, quizzes pick the ones due for review, weakest first."
        >
            <Link to={"/course/" + courseId + "/notes"} className="btn primary"><Icon
                    name="upload"
                />Upload notes</Link>
        </EmptyState>
            if conceptCount == 0
            else <div className="card" style={{"textAlign": "center", "padding": "36px 24px"}}>
                <div
                    className="empty-icon"
                    style={{"width": "56px", "height": "56px", "borderRadius": "16px", "margin": "0 auto 14px", "display": "grid", "placeItems": "center", "background": "var(--accent-soft)", "color": "var(--accent)"}}
                ><Icon name="target" size={26} /></div>
                <h2 style={{"marginBottom": "6px"}}>
                    {"Ready for a review?" if dueCount > 0 else "You're all caught up!"}
                </h2>
                <p className="muted" style={{"maxWidth": "460px", "margin": "0 auto 18px"}}>
                    {(
                        str(dueCount)
                        + " concept"
                        + ("s are" if dueCount != 1 else " is")
                        + " due for review. The quiz picks up to 10 of them, weakest first, with a "
                            "mix of multiple-choice and short-answer questions from your notes."
                    )
                        if dueCount > 0
                        else "Nothing is due right now. You can still practise: the quiz will pick "
                            "the concepts due soonest."}
                </p>
                <button
                    className="btn primary"
                    style={{"padding": "11px 20px"}}
                    onClick={start}
                ><Icon name="quiz" />Start quiz</button>
            </div>}
        {<div className="card">
            <h3 style={{"fontSize": "16px", "marginBottom": "4px"}}>Past quizzes</h3>
            {[
                <div
                    key={h.id}
                    className="result-row"
                    role="button"
                    tabIndex={0}
                    style={{"cursor": "pointer"}}
                    onClick={lambda { asyncio.create_task(open_results(h.id)); }}
                >
                    <span
                        className={"badge " + ("strong" if h.score >= 0.75 else ("learning" if h.score >= 0.4 else "weak"))}
                    >{pct(h.score)}</span>
                    <div style={{"flex": "1"}}>{str(h.count) + " questions"}</div>
                    <span className="muted small">{fmt_date(h.created)}</span>
                    <Icon name="arrow" size={14} />
                </div>
                for h in history
            ]}
        </div>
            if len(history) > 0
            else None}
    </div>;
}

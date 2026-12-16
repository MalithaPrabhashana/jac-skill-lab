impl ProgressTab(course_id: str) -> JsxElement {
    has data: CourseProgress | None = None;
    has error: str = "";

    async def load {
        try {
            got = await course_progress(course_id);
            data = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        await load();
    }

    if error != "" {
        return <ErrorBox message={error} on_retry={load} />;
    }
    if data is None {
        return <Loading text="Loading progress…" />;
    }
    p: CourseProgress = data;
    if not p.concepts {
        return <EmptyState
            icon="📈"
            title="No progress yet"
            text="Upload your first notes to get started, then take a quiz to see your mastery grow."
        />;
    }
    n = len(p.concepts);
    segments = [
        ("weak", "Weak", p.weak),
        ("learning", "Learning", p.learning),
        ("strong", "Strong", p.strong),
    ];
    return <div className="stack" style={{"gap": "16px"}}>
        <div className="stats">
            <div className="card stat">
                <div className="value">{pct(p.course.mastery)}</div>
                <div className="label">course mastery</div>
                <Meter value={p.course.mastery} level={level_of(p.course.mastery)} />
            </div>
            <div className="card stat">
                <div className="value">{p.course.due_count}</div>
                <div className="label">concepts due for review</div>
            </div>
            <div className="card stat">
                <div className="value">{len(p.quizzes)}</div>
                <div className="label">quizzes taken</div>
            </div>
            <div className="card stat">
                <div className="label" style={{"marginBottom": "8px"}}>{n} concepts</div>
                <div
                    style={{"display": "flex", "gap": "2px", "height": "12px", "borderRadius": "99px", "overflow": "hidden"}}
                    role="img"
                    aria-label={f"{p.weak} weak, {p.learning} learning, {p.strong} strong"}
                >
                    {[
                        <span
                            key={s[0]}
                            title={f"{s[1]}: {s[2]}"}
                            style={{"flex": str(s[2]), "background": f"var(--{s[0]})"}}
                        />
                        for s in segments
                        if s[2] > 0
                    ]}
                </div>
                <div className="row small" style={{"marginTop": "8px", "gap": "8px"}}>
                    {[
                        <span key={s[0]} className="row" style={{"gap": "4px"}}><span
                                className={"dot " + s[0]}
                            />{s[2]} {s[1].lower()}</span>
                        for s in segments
                    ]}
                </div>
            </div>
        </div>
        <WeeklyCard course_id={course_id} />
        <QuizChart days={p.days} title="Quizzes in this course" />
        <div>
            <div className="card">
                <h3>Recent quizzes</h3>
                {<p className="muted small">No quizzes yet. Start one in the Quiz tab.</p>
                    if not p.quizzes
                    else None}
                {[
                    <div
                        key={q.id}
                        className="row between"
                        style={{"padding": "8px 0", "borderBottom": "1px solid var(--border)"}}
                    >
                        <span className="small">{fmt_date(
                                q.created
                            )} · {q.questions} questions</span>
                        <span className={"pill " + level_of(q.score)}>{pct(q.score)}</span>
                    </div>
                    for q in p.quizzes[:8]
                ]}
            </div>
        </div>
        <div className="card">
            <div className="row between">
                <h3 style={{"margin": "0"}}>Mastery per concept</h3>
                <span className="small muted">weakest first</span>
            </div>
            {[
                <div key={c.id} className="concept-row">
                    <div>
                        <div style={{"fontWeight": "600"}}>{c.name}</div>
                        <div className="small muted">{"not quizzed yet"
                                if c.reviews == 0
                                else f"quizzed {c.reviews}×"} · review {fmt_due(
                                c.next_review
                            )}</div>
                    </div>
                    <Meter value={c.mastery} level={c.level} />
                    <span className="small" style={{"textAlign": "right"}}>{pct(
                            c.mastery
                        )} · {c.level}</span>
                </div>
                for c in p.concepts
            ]}
        </div>
    </div>;
}

impl WeeklyCard(course_id: str) -> JsxElement {
    has summary: WeeklySummary | None = None;
    has busy: bool = True;
    has error: str = "";

    async def fetch(fresh: bool) {
        busy = True;
        error = "";
        try {
            got = await (refresh_weekly_summary(course_id) if fresh else weekly_summary(course_id));
            if got.error != "" {
                error = got.error;
            } else {
                summary = got;
            }
        } except RemoteError as e {
            error = e.detail or "Couldn't load the weekly summary.";
        }
        busy = False;
    }

    async def first {
        await fetch(False);
    }

    async def regenerate {
        await fetch(True);
    }

    async can with entry {
        await first();
    }

    body = <Loading text="The AI is writing your weekly summary…" />;
    if not busy and error != "" {
        body = <ErrorBox message={error} on_retry={regenerate} />;
    } elif not busy and summary is not None {
        s: WeeklySummary = summary;
        body = <div className="stack">
            <p style={{"fontSize": "1.05rem", "margin": "0"}}>{s.headline}</p>
            <div className="two-col">
                <div>
                    <h4>💪 Strong areas</h4>
                    {<ul className="summary-list">{[<li key={x}>{x}</li> for x in s.strong]}</ul>
                        if s.strong
                        else <p className="small muted">Nothing strong yet: keep quizzing!</p>}
                </div>
                <div>
                    <h4>🧩 Needs work</h4>
                    {<ul className="summary-list">{[<li key={x}>{x}</li> for x in s.weak]}</ul>
                        if s.weak
                        else <p className="small muted">No weak areas found.</p>}
                </div>
            </div>
            <div>
                <h4>📌 What to study next</h4>
                <ol className="summary-list">{[<li key={x}>{x}</li> for x in s.next_steps]}</ol>
            </div>
            <span className="small muted">Written {fmt_ago(s.generated)}</span>
        </div>;
    }
    return <div className="card">
        <div className="row between" style={{"marginBottom": "10px"}}>
            <h3 style={{"margin": "0"}}>✨ Weekly summary</h3>
            <button className="btn small" onClick={regenerate} disabled={busy}>
                {"Writing…" if busy else "Refresh"}
            </button>
        </div>
        {body}
    </div>;
}

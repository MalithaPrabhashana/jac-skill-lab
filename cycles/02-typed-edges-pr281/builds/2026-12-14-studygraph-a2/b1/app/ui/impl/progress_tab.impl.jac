impl pct(x: float) -> str {
    return f"{int(round(x * 100))}%";
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    pad_l = 28;
    pad_b = 24;
    pad_t = 10;
    inner_w = CHART_W - pad_l - 6;
    inner_h = CHART_H - pad_b - pad_t;
    top = 1;
    for d in days {
        top = max(top, d.mine + d.other);
    }
    step = 1 if top <= 4 else (2 if top <= 8 else int((top + 3) / 4));
    ticks: list[int] = [];
    t = 0;
    while t <= top {
        ticks.append(t);
        t += step;
    }
    scale_top = ticks[-1] if ticks[-1] >= top else ticks[-1] + step;
    if ticks[-1] < scale_top {
        ticks.append(scale_top);
    }
    slot = inner_w / max(len(days), 1);
    bar_w = max(slot * 0.62, 3);
    total = sum([d.mine + d.other for d in days]);
    bars: list[any] = [];
    for (i, d) in enumerate(days) {
        x = pad_l + i * slot + (slot - bar_w) / 2;
        h_here = inner_h * d.mine / scale_top;
        h_other = inner_h * d.other / scale_top;
        base = pad_t + inner_h;
        tip = f"{d.label}: {d.mine} quiz{'zes' if d.mine != 1 else ''} in this course"
            + (f" (avg {pct(d.score)})" if d.mine > 0 else "")
            + (f", {d.other} in other courses" if d.other > 0 else "");
        bars.append(
            <g key={d.day}>
                <title>{tip}</title>
                <rect
                    x={x - (slot - bar_w) / 2}
                    y={pad_t}
                    width={slot}
                    height={inner_h}
                    fill="transparent"
                />
                {<rect
                    className="bar-other"
                    x={x}
                    y={base - h_here - h_other}
                    width={bar_w}
                    height={h_other}
                    rx={2}
                />
                    if d.other > 0
                    else None}
                {<rect
                    className="bar-here"
                    x={x}
                    y={base - h_here}
                    width={bar_w}
                    height={h_here}
                    rx={2}
                />
                    if d.mine > 0
                    else None}
                {<text
                    className="chart-label"
                    x={x + bar_w / 2}
                    y={CHART_H - 6}
                    textAnchor="middle"
                >{d.label}</text>
                    if i % 5 == (len(days) - 1) % 5
                    else None}
            </g>,
        );
    }
    return <div className="chart">
        <svg
            viewBox={f"0 0 {CHART_W} {CHART_H}"}
            role="img"
            aria-label={f"Quizzes per day over the last {len(days)} days: {total} in all"}
        >
            {[
                <g key={f"t{v}"}>
                    <line
                        className="grid-line"
                        x1={pad_l}
                        x2={CHART_W - 6}
                        y1={pad_t + inner_h - inner_h * v / scale_top}
                        y2={pad_t + inner_h - inner_h * v / scale_top}
                    />
                    <text
                        className="chart-label"
                        x={pad_l - 6}
                        y={pad_t + inner_h - inner_h * v / scale_top + 4}
                        textAnchor="end"
                    >{v}</text>
                </g>
                for v in ticks
            ]}
            {bars}
        </svg>
        {<p className="chart-empty muted">No quizzes in the last {len(days)} days yet.</p>
            if total == 0
            else None}
    </div>;
}

impl ProgressTab(courseId: str) -> JsxElement {
    has view: ProgressView | None = None;
    has loading: bool = True;
    has error: str = "";
    has summary: WeeklySummary | None = None;
    has writing: bool = False;
    has summaryError: str = "";
    has summaryEmpty: bool = False;
    has filter: str = "all";

    async def write_summary(refresh: bool) {
        writing = True;
        summaryError = "";
        try {
            r: SummaryResult = await weekly_summary(courseId, refresh);
            if r.error != "" {
                summaryError = r.error;
            } elif r.empty {
                summaryEmpty = True;
            } else {
                summary = r.summary;
            }
        } except Exception as e {
            summaryError = error_text(e);
        }
        writing = False;
    }

    async def retry_summary {
        await write_summary(summary is not None);
    }

    async def refresh_summary {
        await write_summary(True);
    }

    async def load {
        loading = True;
        error = "";
        try {
            tz = 0 - new(Date).getTimezoneOffset();
            got: ProgressView = await progress(courseId, tz);
            view = got;
            summary = got.summary;
            loading = False;
            newer = got.summary is not None and got.last_activity > got.summary.created;
            stale = got.summary is None
                or Date.now() / 1000 - got.summary.created > 7 * 86400
                or newer;
            if got.course.concepts > 0 and stale {
                await write_summary(newer);
            }
        } except Exception as e {
            error = error_text(e);
            loading = False;
        }
    }

    async can with entry {
        await load();
    }

    if loading and view is None {
        return <Spinner label="Loading your progress…" />;
    }
    if view is None {
        return <ErrorBox message={error or "Could not load your progress."} onRetry={load} />;
    }

    v: ProgressView = view;
    cm: CourseMastery = v.course;

    courses_card = <div className="card">
        <h3>All your courses</h3>
        <ul className="course-mastery">
            {[
                <li key={m.id} className={"current" if m.id == courseId else ""}>
                    <Link to={f"/course/{m.id}/progress"} className="cm-name">{m.name}</Link>
                    <div className="meter">
                        <div className="meter-fill" style={{"width": pct(m.mastery)}}></div>
                    </div>
                    <span className="cm-pct">{pct(m.mastery)}</span>
                    <span className="muted cm-count">{m.concepts} concepts</span>
                </li>
                for m in v.courses
            ]}
        </ul>
    </div>;

    if cm.concepts == 0 and v.quizzes_here == 0 {
        return <div className="progress-page">
            <EmptyState
                icon="📈"
                title="No progress to show yet"
                text="Upload notes so the AI can find concepts, then take a quiz. Your mastery, streak and weekly summary will appear here."
            >
                <Link className="btn btn-primary" to={f"/course/{courseId}/notes"}>Add notes</Link>
            </EmptyState>
            {courses_card if len(v.courses) > 1 else None}
        </div>;
    }

    shown: list[ConceptInfo] = [
        x
        for x in v.concepts
        if filter == "all" or band(x.mastery, x.reviews) == filter
    ];
    segments = [
        ["strong", cm.strong, "Strong"],
        ["learning", cm.learning, "Learning"],
        ["weak", cm.weak, "Weak"],
        ["fresh", cm.fresh, "New"],
    ];

    summary_body: any = None;
    if writing {
        summary_body = <Spinner label="The AI is writing your weekly summary…" />;
    } elif summaryError != "" {
        summary_body = <ErrorBox message={summaryError} onRetry={retry_summary} />;
    } elif summaryEmpty {
        summary_body = <p className="muted">Add notes to this course to get a weekly summary.</p>;
    } elif summary is not None {
        s: WeeklySummary = summary;
        summary_body = <div className="summary">
            <p className="summary-overview">{s.overview}</p>
            <div className="summary-cols">
                <div className="summary-col tone-green">
                    <h4>💪 Strong areas</h4>
                    {<ul>{[<li key={i}>{t}</li> for (i, t) in enumerate(s.strong)]}</ul>
                        if len(s.strong) > 0
                        else <p className="muted">Nothing strong yet — keep quizzing!</p>}
                </div>
                <div className="summary-col tone-red">
                    <h4>🎯 Weak areas</h4>
                    {<ul>{[<li key={i}>{t}</li> for (i, t) in enumerate(s.weak)]}</ul>
                        if len(s.weak) > 0
                        else <p className="muted">No weak spots right now.</p>}
                </div>
                <div className="summary-col tone-blue">
                    <h4>🧭 Study next</h4>
                    <ol>{[<li key={i}>{t}</li> for (i, t) in enumerate(s.next_steps)]}</ol>
                </div>
            </div>
        </div>;
    }

    return <div className="progress-page">
        <div className="stat-grid">
            <div className="card stat-card">
                <div
                    className="score-ring small"
                    style={{"--pct": str(int(round(cm.mastery * 100)))}}
                ><span>{pct(cm.mastery)}</span></div>
                <div>
                    <div className="stat-title">Course mastery</div>
                    <div className="muted">{cm.concepts} concepts</div>
                </div>
            </div>
            <div className="card stat-card">
                <div className={"streak-badge" + (" lit" if v.streak > 0 else "")}>🔥</div>
                <div>
                    <div className="stat-title">{v.streak} day{"s" if v.streak != 1 else ""} streak
                    </div>
                    <div className="muted">{(
                            "Studied today" if v.studied_today else "Study today to keep it going"
                        )
                            if v.streak > 0
                            else "Take a quiz to start one"} · best {v.best_streak}</div>
                </div>
            </div>
            <div className="card stat-card">
                <div className="stat-big">{v.quizzes_here}</div>
                <div>
                    <div className="stat-title">Quizzes taken</div>
                    <div className="muted">{v.quizzes_total} across all courses</div>
                </div>
            </div>
            <div className="card stat-card">
                <div className="stat-big">{pct(v.average_here) if v.answers_here > 0 else "–"}</div>
                <div>
                    <div className="stat-title">Average score</div>
                    <div className="muted">over {v.answers_here} answers</div>
                </div>
            </div>
        </div>
        <div className="card">
            <div className="card-head">
                <h3>Your week, summarised</h3>
                {<div className="card-tools">
                    <span className="muted">Updated {when(summary.created)}</span>
                    <button
                        className="btn btn-ghost btn-small"
                        onClick={refresh_summary}
                    >Refresh</button>
                </div>
                    if summary is not None and not writing
                    else None}
            </div>
            {summary_body}
        </div>
        <div className="card">
            <div className="card-head">
                <h3>Quizzes over the last 30 days</h3>
                <div className="legend-inline">
                    <span><i className="swatch here"></i>This course</span>
                    <span><i className="swatch other"></i>Other courses</span>
                </div>
            </div>
            <QuizChart days={v.days} />
        </div>
        <div className="card">
            <div className="card-head">
                <h3>Mastery by concept</h3>
                <div className="filter-chips">
                    {[
                        <button
                            key={f[0]}
                            className={"chip" + (" active" if filter == f[0] else "")}
                            onClick={lambda { filter = f[0]; }}
                        >{f[1]}</button>
                        for f in [
                            ["all", "All"],
                            ["weak", "Weak & new"],
                            ["learning", "Learning"],
                            ["strong", "Strong"],
                        ]
                    ]}
                </div>
            </div>
            <div className="band-bar" aria-hidden="true">
                {[
                    <div
                        key={seg[0]}
                        className={"band-seg seg-" + seg[0]}
                        style={{"flex": seg[1]}}
                    ></div>
                    for seg in segments
                    if seg[1] > 0
                ]}
            </div>
            <div className="band-counts muted">
                {[
                    <span key={seg[0]}><i
                            className={"dot seg-" + seg[0]}
                        ></i>{seg[1]} {seg[2]}</span>
                    for seg in segments
                ]}
            </div>
            {<p className="muted">No concepts in this group.</p>
                if len(shown) == 0
                else <ul className="concept-mastery">
                    {[
                        <li key={x.id}>
                            <span
                                className={"dot" + (" seg-fresh" if x.reviews == 0 else "")}
                                style={{"background": band_color(x.mastery, x.reviews)} if x.reviews > 0 else {}}
                            ></span>
                            <span className="cmx-name" title={x.definition}>{x.name}</span>
                            <div className="meter">
                                <div
                                    className="meter-fill"
                                    style={{"width": pct(x.mastery), "background": band_color(x.mastery, x.reviews)}}
                                ></div>
                            </div>
                            <span className="cmx-pct">
                                {pct(x.mastery)
                                    if x.reviews > 0
                                    else band_label(x.mastery, x.reviews)}
                            </span>
                            <span className="muted cmx-due">
                                {f"due {due_text(x.next_review)}"
                                    if x.reviews > 0
                                    else "not quizzed"}
                            </span>
                        </li>
                        for x in shown
                    ]}
                </ul>}
        </div>
        {courses_card}
    </div>;
}

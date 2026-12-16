impl bar_path(x: float, y: float, w: float, h: float) -> str {
    r = min(4.0, w / 2.0, h);
    if h <= 0.0 {
        return "";
    }
    return f"M{x},{y + h} L{x},{y + r} Q{x},{y} {x + r},{y} L{x + w - r},{y} Q{x + w},{y} "
        f"{x + w},{y + r} L{x + w},{y + h} Z";
}

impl short_day(d: str) -> str {
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    if len(d) < 10 {
        return d;
    }
    return f"{months[int(d[5:7]) - 1]} {int(d[8:10])}";
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    has hover: int = -1;
    has as_table: bool = False;

    width = 720.0;
    height = 230.0;
    left = 34.0;
    right = 10.0;
    top = 14.0;
    bottom = 50.0;
    plot_w = width - left - right;
    plot_h = height - top - bottom;
    peak = max([d.quizzes for d in days] + [1]);
    ymax = peak if peak >= 4 else 4;
    ticks = [0, ymax // 2, ymax] if ymax % 2 == 0 else [0, ymax];
    band = plot_w / max(len(days), 1);
    bar_w = max(band * 0.62, 2.0);
    tip_day = days[hover] if hover >= 0 and hover < len(days) else None;

    return <div className="chart">
        <div className="row spread" style={{"marginBottom": "6px"}}>
            <h3 style={{"margin": "0"}}>Quizzes taken, last 30 days</h3>
            <button className="btn ghost small" onClick={lambda { as_table = not as_table; }}>
                {"Show chart" if as_table else "Show as table"}
            </button>
        </div>
        {<div style={{"maxHeight": "260px", "overflow": "auto"}}>
            <table style={{"width": "100%", "borderCollapse": "collapse", "fontSize": "0.85rem"}}>
                <thead>
                    <tr>
                        <th style={{"textAlign": "left"}}>Day</th>
                        <th style={{"textAlign": "right"}}>Quizzes</th>
                        <th style={{"textAlign": "right"}}>Studied</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{d.day}</td>
                            <td style={{"textAlign": "right"}}>{d.quizzes}</td>
                            <td style={{"textAlign": "right"}}>{"yes" if d.studied else "-"}</td>
                        </tr>
                        for d in days
                    ]}
                </tbody>
            </table>
        </div>
            if as_table
            else <div style={{"position": "relative"}}>
                <svg
                    viewBox={f"0 0 {width} {height}"}
                    role="img"
                    aria-label="Bar chart of quizzes taken per day over the last 30 days"
                    onMouseLeave={lambda { hover = -1; }}
                >
                    {[
                        <g key={str(t)}>
                            <line
                                className="gridline"
                                x1={left}
                                x2={width - right}
                                y1={top + plot_h - t * plot_h / ymax}
                                y2={top + plot_h - t * plot_h / ymax}
                                strokeWidth="1"
                            />
                            <text
                                className="axis"
                                x={left - 6.0}
                                y={top + plot_h - t * plot_h / ymax + 4.0}
                                textAnchor="end"
                            >{t}</text>
                        </g>
                        for t in ticks
                    ]}
                    {[
                        <path
                            key={d.day}
                            className="bar"
                            d={bar_path(left + i * band + (band - bar_w) / 2.0, top + plot_h - d.quizzes * plot_h / ymax, bar_w, d.quizzes * plot_h / ymax)}
                            style={{"opacity": "1" if hover == -1 or hover == i else "0.55"}}
                        />
                        for (i, d) in enumerate(days)
                    ]}
                    {[
                        <rect
                            key={"s" + d.day}
                            x={left + i * band + (band - bar_w) / 2.0}
                            y={top + plot_h + 8.0}
                            width={bar_w}
                            height="6"
                            rx="2"
                            style={{"fill": "var(--strong)" if d.studied else "var(--panel-2)"}}
                        />
                        for (i, d) in enumerate(days)
                    ]}
                    {[
                        <text
                            key={"l" + d.day}
                            className="axis"
                            x={left + i * band + band / 2.0}
                            y={top + plot_h + 30.0}
                            textAnchor="middle"
                        >{short_day(d.day)}</text>
                        for (i, d) in enumerate(days)
                        if i % 5 == 4 or i == 0
                    ]}
                    <text
                        className="axis"
                        x={left}
                        y={height - 4.0}
                    >Green marks: days you studied (notes, quizzes or tutor)</text>
                    {[
                        <rect
                            key={"h" + d.day}
                            x={left + i * band}
                            y={top}
                            width={band}
                            height={plot_h + 16.0}
                            style={{"fill": "transparent"}}
                            onMouseEnter={lambda { hover = i; }}
                            onTouchStart={lambda { hover = i; }}
                        />
                        for (i, d) in enumerate(days)
                    ]}
                </svg>
                {<div
                    className="card"
                    style={{"position": "absolute", "top": "0", "left": f"{min(max((left + hover * band) / width * 100.0, 2.0), 70.0)}%", "padding": "6px 10px", "pointerEvents": "none", "fontSize": "0.82rem"}}
                >
                    <strong>{short_day(tip_day.day)}</strong>
                    <div>{tip_day.quizzes} {"quiz" if tip_day.quizzes == 1 else "quizzes"}</div>
                    <div className="muted">
                        {"Studied" if tip_day.studied else "No study activity"}
                    </div>
                </div>
                    if tip_day is not None
                    else None}
            </div>}
    </div>;
}

impl MasteryRow(name: str, mastery: float, reviews: int, extra: str) -> JsxElement {
    level = mastery_level(mastery, reviews);
    label = {
        "new": "not quizzed",
        "weak": "weak",
        "learning": "learning",
        "strong": "strong",
    }[level];
    return <div className="mastery-row">
        <div style={{"minWidth": "0"}}>
            <div style={{"overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>
                {name}
            </div>
            <div className="muted small">{label}{extra}</div>
        </div>
        <div className="meter">
            <div
                style={{"width": pct(max(mastery, 0.02)), "background": mastery_color(level)}}
            ></div>
        </div>
        <div className="small" style={{"textAlign": "right"}}>{pct(mastery)}</div>
    </div>;
}

impl ProgressTab(course_id: str) -> JsxElement {
    has rep: ProgressReport | None = None;
    has loading: bool = True;
    has error: str = "";
    has summary: WeeklySummary | None = None;
    has summary_loading: bool = False;
    has summary_error: str = "";

    async def load(with_summary: bool = False) {
        loading = True;
        error = "";
        got: ProgressReport | None = None;
        try {
            got = await progress(course_id);
            rep = got;
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
        if got is not None and len(got.concepts) > 0 and with_summary {
            await load_summary(False);
        }
    }

    async def load_summary(refresh: bool) {
        summary_loading = True;
        summary_error = "";
        try {
            summary = await weekly_summary(course_id, refresh);
        } except RemoteError as e {
            summary_error = e.detail;
        }
        summary_loading = False;
    }

    async can with entry {
        await load(True);
    }

    if loading {
        return <Spinner label="Loading your progress..." />;
    }
    if error != "" or rep is None {
        return <ErrorBox
            message={error or "Could not load progress."}
            retry={lambda { load(True) }}
        />;
    }
    this_course = [c for c in rep.courses if c.id == course_id];
    mine = this_course[0] if len(this_course) > 0 else None;

    return <div className="stack" style={{"gap": "16px"}}>
        <div className="stats">
            <div className="card stat">
                <div className="value">🔥 {rep.streak}</div>
                <div className="label">day study streak · best {rep.best_streak}</div>
            </div>
            <div className="card stat">
                <div className="value">{rep.quizzes_week}</div>
                <div className="label">quizzes this week in this course</div>
            </div>
            <div className="card stat">
                <div className="value">
                    {pct(rep.avg_score_week) if rep.quizzes_week > 0 else "—"}
                </div>
                <div className="label">average quiz score this week</div>
            </div>
            <div className="card stat">
                <div className="value">{pct(mine.mastery) if mine is not None else "—"}</div>
                <div className="label">course mastery · {mine.concept_count
                        if mine is not None
                        else 0} concepts</div>
            </div>
        </div>
        <div className="card">
            <div className="row spread" style={{"marginBottom": "8px"}}>
                <h3 style={{"margin": "0"}}>✨ Weekly summary</h3>
                {<button
                    className="btn small"
                    disabled={summary_loading}
                    onClick={lambda { load_summary(True) }}
                >Regenerate</button>
                    if len(rep.concepts) > 0
                    else None}
            </div>
            {<p
                className="muted"
                style={{"margin": "0"}}
            >Upload your first notes to get started. Your weekly summary appears once there are concepts to rep on.</p>
                if len(rep.concepts) == 0
                else None}
            {<Spinner label="Writing your weekly summary..." /> if summary_loading else None}
            {<ErrorBox message={summary_error} retry={lambda { load_summary(False) }} />
                if summary_error != "" and not summary_loading
                else None}
            {<div className="stack">
                <p style={{"margin": "0"}}>{summary.overview}</p>
                <div className="grid-2">
                    <div>
                        <strong style={{"color": "var(--strong)"}}>💪 Strong areas</strong>
                        {<p className="muted small">Nothing strong yet — keep quizzing!</p>
                            if len(summary.strong) == 0
                            else <ul className="summary-list">
                                {[<li key={x}>{x}</li> for x in summary.strong]}
                            </ul>}
                    </div>
                    <div>
                        <strong style={{"color": "var(--weak)"}}>🎯 Weak areas</strong>
                        {<p className="muted small">No weak areas found.</p>
                            if len(summary.weak) == 0
                            else <ul className="summary-list">
                                {[<li key={x}>{x}</li> for x in summary.weak]}
                            </ul>}
                    </div>
                </div>
                <div>
                    <strong>📌 What to study next</strong>
                    <ol className="summary-list">
                        {[<li key={x}>{x}</li> for x in summary.next_steps]}
                    </ol>
                </div>
                <span className="muted small">Written {summary.generated[:16].replace(
                        "T", " "
                    )}</span>
            </div>
                if summary is not None and not summary_loading
                else None}
        </div>
        <div className="card"><QuizChart days={rep.days} /></div>
        <div className="grid-2" style={{"alignItems": "start"}}>
            <div className="card">
                <h3>Mastery by concept</h3>
                {<EmptyState
                    icon="🧠"
                    title="No concepts yet"
                    text="Upload your first notes to get started."
                >
                    <Link
                        className="btn primary"
                        to={f"/course/{course_id}/notes"}
                    >Go to Notes</Link>
                </EmptyState>
                    if len(rep.concepts) == 0
                    else None}
                <div style={{"maxHeight": "460px", "overflowY": "auto"}}>
                    {[
                        <MasteryRow
                            key={c.id}
                            name={c.name}
                            mastery={c.mastery}
                            reviews={c.reviews}
                            extra={f" · due {c.due}" if c.due != "" else ""}
                        />
                        for c in rep.concepts
                    ]}
                </div>
            </div>
            <div className="card">
                <h3>Mastery by course</h3>
                {[
                    <div key={c.id}>
                        <MasteryRow
                            name={c.name}
                            mastery={c.mastery}
                            reviews={1 if c.mastery > 0.0 else 0}
                            extra={f" · {c.concept_count} concepts"}
                        />
                        <div
                            className="row small muted"
                            style={{"gap": "12px", "margin": "-2px 0 8px"}}
                        >
                            <span><span
                                    className="dot"
                                    style={{"background": "var(--strong)"}}
                                ></span>{c.strong} strong</span>
                            <span><span
                                    className="dot"
                                    style={{"background": "var(--learning)"}}
                                ></span>{c.learning} learning</span>
                            <span><span
                                    className="dot"
                                    style={{"background": "var(--weak)"}}
                                ></span>{c.weak} weak / new</span>
                        </div>
                    </div>
                    for c in rep.courses
                ]}
            </div>
        </div>
    </div>;
}

impl bar_path(x: float, y: float, w: float, h: float) -> str {
    r = min(4.0, w / 2, h);
    return "M"
        + str(x)
        + ","
        + str(y + h)
        + " L"
        + str(x)
        + ","
        + str(y + r)
        + " Q"
        + str(x)
        + ","
        + str(y)
        + " "
        + str(x + r)
        + ","
        + str(y)
        + " L"
        + str(x + w - r)
        + ","
        + str(y)
        + " Q"
        + str(x + w)
        + ","
        + str(y)
        + " "
        + str(x + w)
        + ","
        + str(y + r)
        + " L"
        + str(x + w)
        + ","
        + str(y + h)
        + " Z";
}

impl QuizChart(days: list[DayStat]) -> JsxElement {
    has hover: int = -1;
    has asTable: bool = False;

    width = 640.0;
    height = 200.0;
    left = 28.0;
    bottom = 24.0;
    top = 10.0;
    plot_w = width - left - 6;
    plot_h = height - bottom - top;
    most = max([d.quizzes for d in days] + [1]);
    step = 1 if most <= 4 else (2 if most <= 8 else int((most + 3) / 4));
    ticks = [t for t in range(0, most + step, step) if t <= most + step - 1];
    top_val = float(max(ticks[-1], 1));
    slot = plot_w / max(1, len(days));
    bw = min(14.0, slot * 0.62);
    total = sum([d.quizzes for d in days]);
    h = days[hover] if hover >= 0 and hover < len(days) else None;
    tip = (
        fmt_day(h.day)
        + ": "
        + str(h.quizzes)
        + (" quiz" if h.quizzes == 1 else " quizzes")
        + ", "
        + str(h.answers)
        + " answers"
        + (" · studied" if h.active else "")
    )
        if h is not None
        else (
            "Last 30 days: "
            + str(total)
            + (" quiz" if total == 1 else " quizzes")
            + ". Hover a day for details."
        );
    return <div>
        <div className="row" style={{"marginBottom": "6px"}}>
            <h3 style={{"fontSize": "16px", "flex": "1"}}>Quizzes taken over time</h3>
            <button
                className="btn small ghost"
                onClick={lambda { asTable = not asTable; }}
                aria-pressed={asTable}
            >{"Show chart" if asTable else "Show table"}</button>
        </div>
        <div className="chart-tip" aria-live="polite">{tip}</div>
        {<div style={{"maxHeight": "240px", "overflowY": "auto"}}>
            <table style={{"width": "100%", "borderCollapse": "collapse", "fontSize": "13px"}}>
                <thead>
                    <tr>
                        <th style={{"textAlign": "left"}}>Day</th>
                        <th style={{"textAlign": "right"}}>Quizzes</th>
                        <th style={{"textAlign": "right"}}>Answers</th>
                        <th style={{"textAlign": "right"}}>Studied</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{fmt_day(d.day)}</td>
                            <td style={{"textAlign": "right"}}>{d.quizzes}</td>
                            <td style={{"textAlign": "right"}}>{d.answers}</td>
                            <td style={{"textAlign": "right"}}>{"yes" if d.active else "-"}</td>
                        </tr>
                        for d in reversed(days)
                    ]}
                </tbody>
            </table>
        </div>
            if asTable
            else <svg
                className="chart-svg"
                viewBox={"0 0 " + str(width) + " " + str(height)}
                role="img"
                aria-label={"Bar chart of quizzes per day over the last 30 days, " + str(total) + " in total"}
                onMouseLeave={lambda { hover = -1; }}
            >
                {[
                    <g key={"t" + str(t)}>
                        <line
                            x1={left}
                            x2={width - 6}
                            y1={top + plot_h - plot_h * t / top_val}
                            y2={top + plot_h - plot_h * t / top_val}
                            stroke="var(--border)"
                            strokeWidth="1"
                        />
                        <text
                            x={left - 8}
                            y={top + plot_h - plot_h * t / top_val + 4}
                            textAnchor="end"
                        >{t}</text>
                    </g>
                    for t in ticks
                ]}
                {[
                    <g key={d.day}>
                        {<rect
                            x={left + i * slot}
                            y={top}
                            width={slot}
                            height={plot_h}
                            fill="var(--surface-2)"
                        />
                            if hover == i
                            else None}
                        {<path
                            d={bar_path(left + i * slot + (slot - bw) / 2, top + plot_h - plot_h * d.quizzes / top_val, bw, plot_h * d.quizzes / top_val)}
                            fill="var(--accent)"
                        />
                            if d.quizzes > 0
                            else None}
                        {<circle
                            cx={left + i * slot + slot / 2}
                            cy={top + plot_h + 7}
                            r="2.5"
                            fill="var(--strong)"
                        />
                            if d.active
                            else None}
                        {<text x={left + i * slot + slot / 2} y={height - 2} textAnchor="middle">
                            {fmt_day(d.day)}
                        </text>
                            if i % 7 == 1 or i == len(days) - 1
                            else None}
                        <rect
                            x={left + i * slot}
                            y={top}
                            width={slot}
                            height={plot_h + bottom}
                            fill="transparent"
                            onMouseEnter={lambda { hover = i; }}
                            onClick={lambda { hover = i; }}
                        />
                    </g>
                    for (i, d) in enumerate(days)
                ]}
            </svg>}
        {<div className="muted small" style={{"marginTop": "4px"}}><span
                style={{"display": "inline-block", "width": "8px", "height": "8px", "borderRadius": "50%", "background": "var(--strong)", "marginRight": "6px"}}
            />A green dot marks a day you studied.</div>
            if not asTable
            else None}
    </div>;
}

impl ProgressTab(courseId: str) -> JsxElement {
    has data: ProgressData | None = None;
    has loading: bool = True;
    has problem: str = "";
    has summarizing: bool = False;
    has summaryProblem: str = "";
    has summary: WeeklySummaryInfo | None = None;

    async def load {
        problem = "";
        try {
            got: ProgressData = await get_progress(courseId);
            data = got;
            summary = got.summary if got.summary.generated != "" else None;
        } except Exception as e {
            problem = err_text(e);
        }
        loading = False;
    }

    async def summarize {
        summarizing = True;
        summaryProblem = "";
        try {
            summary = await generate_summary(courseId);
        } except Exception as e {
            summaryProblem = err_text(e);
        }
        summarizing = False;
    }

    async can with entry {
        await load();
    }

    if loading {
        return <Spinner label="Loading your progress..." />;
    }
    if data is None {
        return <ErrorBox message={problem} onRetry={load} />;
    }
    current: CourseInfo | None = None;
    for c in data.courses {
        if c.id == courseId {
            current = c;
        }
    }
    mastery = current.mastery if current is not None else 0.0;
    strong = len([c for c in data.concepts if band(c.mastery, c.reviews) == "strong"]);
    learning = len([c for c in data.concepts if band(c.mastery, c.reviews) == "learning"]);
    weak = len(data.concepts) - strong - learning;
    return <div>
        <ErrorBox message={problem} onRetry={load} />
        <div className="stat-grid">
            <div className="card stat">
                <div className="label">Course mastery</div>
                <div className="value">{pct(mastery)}</div>
                <Meter value={mastery} color={band_color(band(mastery, 1 if mastery > 0 else 0))} />
            </div>
            <div className="card stat">
                <div className="label">Study streak</div>
                <div
                    className="value"
                    style={{"display": "flex", "alignItems": "center", "gap": "6px"}}
                >
                    <span style={{"color": "var(--learning)"}}>
                        <Icon name="flame" size={24} />
                    </span>
                    {str(data.streak) + (" day" if data.streak == 1 else " days")}
                </div>
                <div className="muted small">
                    {"Best: "
                        + str(data.best_streak)
                        + (" day" if data.best_streak == 1 else " days")}
                </div>
            </div>
            <div className="card stat">
                <div className="label">Quizzes taken</div>
                <div className="value">{data.total_quizzes}</div>
                <div className="muted small">in this course</div>
            </div>
            <div className="card stat">
                <div className="label">Average quiz score</div>
                <div className="value">
                    {pct(data.avg_score) if data.total_quizzes > 0 else "–"}
                </div>
                <div className="muted small">
                    {str(strong)
                        + " strong · "
                        + str(learning)
                        + " learning · "
                        + str(weak)
                        + " weak"}
                </div>
            </div>
        </div>
        <div className="card" style={{"marginBottom": "16px"}}>
            <div className="row" style={{"marginBottom": "8px"}}>
                <Icon name="sparkles" />
                <h3 style={{"fontSize": "16px", "flex": "1"}}>Weekly summary</h3>
                {<span className="muted small">{"Written " + fmt_date(summary.generated)}</span>
                    if summary is not None
                    else None}
                <button className="btn small primary" onClick={summarize} disabled={summarizing}>
                    {<div
                        className="spinner"
                        style={{"width": "14px", "height": "14px", "borderTopColor": "#fff"}}
                    />
                        if summarizing
                        else <Icon name="refresh" size={14} />}
                    {"Writing..."
                        if summarizing
                        else ("Refresh" if summary is not None else "Write my summary")}
                </button>
            </div>
            <ErrorBox message={summaryProblem} onRetry={summarize} />
            {<p
                className="muted"
                style={{"margin": "0"}}
            >Get an AI-written look at your week: what you're strong at, what needs work, and what to study next.</p>
                if summary is None and not summarizing and summaryProblem == ""
                else None}
            {<Spinner label="Reviewing your week..." />
                if summarizing and summary is None
                else None}
            {<div>
                <p style={{"marginTop": "0"}}>{summary.overview}</p>
                <div className="grid-2" style={{"marginBottom": "0"}}>
                    <div>
                        <span className="badge strong"><Icon
                                name="check"
                                size={12}
                            />Strong areas</span>
                        {<ul className="summary-list">
                            {[<li key={x}>{x}</li> for x in summary.strong[:8]]}
                        </ul>
                            if len(summary.strong) > 0
                            else <p className="muted small">Nothing strong yet. Keep quizzing!</p>}
                    </div>
                    <div>
                        <span className="badge weak"><Icon
                                name="alert"
                                size={12}
                            />Weak areas</span>
                        <ul className="summary-list">
                            {[<li key={x}>{x}</li> for x in summary.weak[:8]]}
                        </ul>
                    </div>
                </div>
                <div style={{"marginTop": "10px"}}>
                    <span className="badge accent"><Icon name="target" size={12} />Study next</span>
                    <ol className="summary-list">
                        {[<li key={x}>{x}</li> for x in summary.next_steps]}
                    </ol>
                </div>
            </div>
                if summary is not None
                else None}
        </div>
        <div className="grid-2">
            <div className="card"><QuizChart days={data.days} /></div>
            <div className="card">
                <h3 style={{"fontSize": "16px", "marginBottom": "8px"}}>Mastery per course</h3>
                {[
                    <div key={c.id} className="mastery-row">
                        <span
                            className="nm"
                            style={{"fontWeight": "700" if c.id == courseId else "500"}}
                        >{c.name}</span>
                        <Meter
                            value={c.mastery}
                            color={band_color(band(c.mastery, 1 if c.mastery > 0 else 0))}
                        />
                        <span className="small" style={{"textAlign": "right"}}>
                            {pct(c.mastery)}
                        </span>
                    </div>
                    for c in data.courses
                ]}
            </div>
        </div>
        <div className="card">
            <div className="row" style={{"marginBottom": "6px"}}>
                <h3 style={{"fontSize": "16px", "flex": "1"}}>Mastery per concept</h3>
                <span className="muted small">Weakest first</span>
            </div>
            {<EmptyState
                icon="chart"
                title="No concepts yet"
                text="Upload your first notes to get started. Your mastery of each concept will show up here."
            />
                if len(data.concepts) == 0
                else None}
            {[
                <div key={c.id} className="mastery-row">
                    <span className="nm" title={c.name}>{c.name}</span>
                    <Meter value={c.mastery} color={band_color(band(c.mastery, c.reviews))} />
                    <MasteryBadge mastery={c.mastery} reviews={c.reviews} />
                </div>
                for c in data.concepts
            ]}
        </div>
    </div>;
}

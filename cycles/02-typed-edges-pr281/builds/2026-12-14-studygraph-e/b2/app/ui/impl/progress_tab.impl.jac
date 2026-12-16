impl pct(x: float) -> str {
    return str(int(round(x * 100.0))) + "%";
}

impl tone(level: str) -> str {
    return "weak" if level == "new" else level;
}

impl level_text(level: str) -> str {
    if level == "new" {
        return "not quizzed";
    }
    return level;
}

impl gen_label(t: float) -> str {
    if t <= 0.0 {
        return "";
    }
    d: any = new(Date, t * 1000.0);
    return str(
        d.toLocaleString(
            None, {"month": "short", "day": "numeric", "hour": "2-digit", "minute": "2-digit"}
        ),
    );
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    has hover: int = -1;
    has asTable: bool = False;

    top = max(1, max([d.quizzes for d in days] + [1]));
    n = len(days);
    plot_w = CW - PAD_L - 6;
    plot_h = CH - PAD_B - PAD_T;
    slot = float(plot_w) / float(max(n, 1));
    bar_w = max(2.0, slot - 2.0);
    ticks = [0, top] if top <= 2 else [0, top // 2, top];
    shown: DayCount | None = days[hover] if hover >= 0 and hover < n else None;

    return <div className="chart-card card">
        <div className="row-between">
            <h3 className="chart-title">Quizzes taken, last 30 days</h3>
            <button className="btn btn-ghost btn-small" onClick={lambda { asTable = not asTable; }}>
                {"Show chart" if asTable else "Show table"}
            </button>
        </div>
        {<div className="table-wrap">
            <table className="data-table">
                <thead><tr><th>Day</th><th>Quizzes</th><th>Average score</th></tr></thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{d.label}</td>
                            <td>{d.quizzes}</td>
                            <td>{pct(d.average) if d.quizzes > 0 else "–"}</td>
                        </tr>
                        for d in days
                        if d.quizzes > 0
                    ]}
                </tbody>
            </table>
            {<p className="muted small">No quizzes in the last 30 days.</p>
                if len([d for d in days if d.quizzes > 0]) == 0
                else None}
        </div>
            if asTable
            else <div className="chart-wrap" onMouseLeave={lambda { hover = -1; }}>
                <svg
                    viewBox={"0 0 " + str(CW) + " " + str(CH)}
                    className="chart"
                    role="img"
                    aria-label="Bar chart of quizzes taken per day over the last 30 days"
                >
                    {[
                        <g key={"t" + str(v)}>
                            <line
                                x1={PAD_L}
                                x2={CW - 4}
                                y1={PAD_T + plot_h - plot_h * v / top}
                                y2={PAD_T + plot_h - plot_h * v / top}
                                className="grid"
                            />
                            <text
                                x={PAD_L - 6}
                                y={PAD_T + plot_h - plot_h * v / top + 4}
                                className="axis"
                                textAnchor="end"
                            >{v}</text>
                        </g>
                        for v in ticks
                    ]}
                    {[
                        <g key={days[i].day} onMouseEnter={lambda { hover = i; }}>
                            <rect
                                x={PAD_L + slot * i}
                                y={PAD_T}
                                width={slot}
                                height={plot_h}
                                fill="transparent"
                            />
                            {<path
                                d={"M" + str(PAD_L + slot * i + 1) + "," + str(PAD_T + plot_h) + " v" + str(-(max(plot_h * days[i].quizzes / top - 4.0, 0.0))) + " q0,-4 4,-4 h" + str(bar_w - 8.0) + " q4,0 4,4 v" + str(max(plot_h * days[i].quizzes / top - 4.0, 0.0)) + " z"}
                                className={"bar" + (" on" if hover == i else "")}
                            />
                                if days[i].quizzes > 0
                                else None}
                            {<circle
                                cx={PAD_L + slot * i + slot / 2.0}
                                cy={PAD_T + plot_h - 3}
                                r={2}
                                className="active-dot"
                            />
                                if days[i].quizzes == 0 and days[i].active
                                else None}
                        </g>
                        for i in range(n)
                    ]}
                    <line
                        x1={PAD_L}
                        x2={CW - 4}
                        y1={PAD_T + plot_h}
                        y2={PAD_T + plot_h}
                        className="baseline"
                    />
                    {[
                        <text
                            key={"l" + str(i)}
                            x={(CW - 4) if i == n - 1 else (PAD_L + slot * i + slot / 2.0)}
                            y={CH - 8}
                            className="axis"
                            textAnchor={"end" if i == n - 1 else "middle"}
                        >{days[i].label}</text>
                        for i in range(n)
                        if i % 7 == 2 or i == n - 1
                    ]}
                </svg>
                {<div
                    className="tooltip"
                    style={{"left": str(int(100.0 * (PAD_L + slot * hover + slot / 2.0) / float(CW))) + "%"}}
                ><strong>{shown.label}</strong><br />{shown.quizzes} {"quiz"
                        if shown.quizzes == 1
                        else "quizzes"}{(" · avg " + pct(shown.average))
                        if shown.quizzes > 0
                        else ""}</div>
                    if shown is not None
                    else None}
            </div>}
        <p
            className="muted small"
        >Bars count quizzes finished in this course each day. Small dots mark days you studied another course.</p>
    </div>;
}

impl ProgressTab(course_id: str) -> JsxElement {
    has data: ProgressView | None = None;
    has loading: bool = True;
    has error: str = "";
    has summary: SummaryView | None = None;
    has summarizing: bool = False;
    has summaryError: str = "";

    async def load {
        error = "";
        try {
            offset: int = new(Date).getTimezoneOffset();
            got: ProgressView = await progress(course_id, offset);
            data = got;
            s: SummaryView | None = await get_weekly_summary(course_id);
            summary = s;
        } except Exception as e {
            error = message_of(e);
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        await load();
    }

    async def summarize {
        summarizing = True;
        summaryError = "";
        try {
            offset: int = new(Date).getTimezoneOffset();
            s: SummaryView = await make_weekly_summary(course_id, offset);
            summary = s;
        } except Exception as e {
            summaryError = message_of(e);
        }
        summarizing = False;
    }

    if loading {
        return <Spinner label="Loading your progress…" />;
    }
    if error != "" or data is None {
        return <ErrorBox message={error} onRetry={lambda { load() }} />;
    }

    mine = [c for c in data.courses if c.course_id == course_id];
    cur = mine[0] if len(mine) > 0 else None;
    if (cur is None or cur.concepts == 0) and data.total_quizzes == 0 {
        return <EmptyState
            icon="📈"
            title="No progress to show yet"
            text="Upload notes, then take a quiz. Your mastery, study streak and weekly summary will appear here."
        >
            <Link
                to={"/course/" + course_id + "/notes"}
                className="btn btn-primary"
            >Go to Notes</Link>
        </EmptyState>;
    }

    return <div className="progress-tab">
        <div className="tiles">
            <div className="tile card">
                <div className="tile-label">Study streak</div>
                <div className="tile-value">{data.streak} <span className="unit">
                        {"day" if data.streak == 1 else "days"}
                    </span></div>
                <div className="muted small">Best: {data.best_streak} {"day"
                        if data.best_streak == 1
                        else "days"}</div>
            </div>
            <div className="tile card">
                <div className="tile-label">Quizzes this week</div>
                <div className="tile-value">{data.week_quizzes}</div>
                <div className="muted small">{data.total_quizzes} in this course overall</div>
            </div>
            <div className="tile card">
                <div className="tile-label">Course mastery</div>
                <div className="tile-value">{pct(cur.mastery) if cur is not None else "0%"}</div>
                <div className="muted small">
                    {count(cur.concepts if cur is not None else 0, "concept")}
                </div>
            </div>
            <div className="tile card">
                <div className="tile-label">Strong concepts</div>
                <div className="tile-value">{cur.strong if cur is not None else 0}</div>
                <div className="muted small">{cur.learning
                        if cur is not None
                        else 0} learning · {cur.weak if cur is not None else 0} weak · {cur.unseen
                        if cur is not None
                        else 0} not yet quizzed</div>
            </div>
        </div>
        <div className="summary-card card">
            <div className="row-between">
                <h3 className="chart-title">✨ Weekly summary</h3>
                <button
                    className="btn btn-small btn-primary"
                    onClick={summarize}
                    disabled={summarizing}
                >
                    {"Writing…"
                        if summarizing
                        else ("Refresh" if summary is not None else "Write my summary")}
                </button>
            </div>
            {<Spinner label="The AI is reviewing your week…" /> if summarizing else None}
            {<ErrorBox message={summaryError} onRetry={lambda { summarize() }} />
                if summaryError != ""
                else None}
            {<p
                className="muted"
            >Get an AI-written summary of your strong areas, weak areas and what to study next, based on your quiz results.</p>
                if summary is None and not summarizing
                else None}
            {<div className="summary">
                <p>{summary.overview}</p>
                <div className="summary-cols">
                    <div>
                        <h4 className="good">Strong areas</h4>
                        <ul>{[<li key={x}>{x}</li> for x in summary.strong]}</ul>
                        {<p className="muted small">None yet.</p>
                            if len(summary.strong) == 0
                            else None}
                    </div>
                    <div>
                        <h4 className="bad">Weak areas</h4>
                        <ul>{[<li key={x}>{x}</li> for x in summary.weak]}</ul>
                        {<p className="muted small">None.</p> if len(summary.weak) == 0 else None}
                    </div>
                    <div>
                        <h4>Study next</h4>
                        <ol>{[<li key={x}>{x}</li> for x in summary.next_steps]}</ol>
                    </div>
                </div>
                <div className="muted small">Written {gen_label(summary.generated)}</div>
            </div>
                if summary is not None and not summarizing
                else None}
        </div>
        <QuizChart days={data.days} />
        <div className="two-col">
            <div className="card pad-card">
                <h3 className="chart-title">Mastery per course</h3>
                <ul className="meter-list">
                    {[
                        <li
                            key={c.course_id}
                            className={"meter" + (" current" if c.course_id == course_id else "")}
                        >
                            <div className="meter-head">
                                <span className="name">{c.name}</span>
                                <span className="val">{pct(c.mastery)}</span>
                            </div>
                            <div className="bar">
                                <div
                                    className="bar-fill"
                                    style={{"width": str(max(int(c.mastery * 100), 1)) + "%"}}
                                />
                            </div>
                            <div className="muted small">{count(
                                    c.concepts, "concept"
                                )} · {c.quizzes} {"quiz"
                                    if c.quizzes == 1
                                    else "quizzes"} · {c.strong} strong</div>
                        </li>
                        for c in data.courses
                    ]}
                </ul>
            </div>
            <div className="card pad-card">
                <h3 className="chart-title">Mastery per concept</h3>
                {<p className="muted small">No concepts yet. Upload notes first.</p>
                    if len(data.concepts) == 0
                    else None}
                <ul className="meter-list concepts">
                    {[
                        <li key={k.id} className="meter">
                            <div className="meter-head">
                                <span className="name">{k.name}</span>
                                <span className={"lvl " + tone(k.level)}>
                                    {level_text(k.level)}
                                </span>
                                <span className="val">{pct(k.mastery)}</span>
                            </div>
                            <div className="bar">
                                <div
                                    className={"bar-fill tone-" + tone(k.level)}
                                    style={{"width": str(max(int(k.mastery * 100), 1)) + "%"}}
                                />
                            </div>
                        </li>
                        for k in data.concepts
                    ]}
                </ul>
            </div>
        </div>
    </div>;
}

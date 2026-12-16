impl level(mastery: float) -> str {
    if mastery >= 0.75 {
        return "strong";
    }
    if mastery >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl pct(value: float) -> str {
    return f"{int(round(value * 100))}%";
}

impl short_day(day: str) -> str {
    parts = day.split("-");
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return months[int(parts[1]) - 1] + " " + str(int(parts[2]));
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    has hover: int = -1;
    has table: bool = False;

    width = 560;
    height = 180;
    left = 26;
    bottom = 24;
    top = 10;
    peak = max([d.quizzes for d in days] + [1]);
    step = (width - left) / max(len(days), 1);
    bar = max(step - 4, 2);
    plot = height - bottom - top;
    ticks = [0, peak] if peak <= 2 else [0, int(peak / 2), peak];
    tip = days[hover] if hover >= 0 and hover < len(days) else None;
    if table {
        return <div>
            <div className="chart-tools">
                <button
                    className="btn btn-small btn-ghost"
                    onClick={lambda { table = False; }}
                >Show chart</button>
            </div>
            <table className="data-table">
                <thead>
                    <tr><th>Day</th><th>Quizzes</th><th>Avg score</th><th>Studied</th></tr>
                </thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{short_day(d.day)}</td>
                            <td>{d.quizzes}</td>
                            <td>{pct(d.score) if d.quizzes > 0 else "–"}</td>
                            <td>{"yes" if d.active else ""}</td>
                        </tr>
                        for d in reversed(days)
                    ]}
                </tbody>
            </table>
        </div>;
    }
    return <div className="chart">
        <div className="chart-tools">
            <span className="muted small">
                {(
                    short_day(tip.day)
                    + ": "
                    + str(tip.quizzes)
                    + (" quiz" if tip.quizzes == 1 else " quizzes")
                    + (", avg " + pct(tip.score) if tip.quizzes > 0 else "")
                    + (" · studied" if tip.active else "")
                )
                    if tip is not None
                    else "Last 28 days · hover a bar for details"}
            </span>
            <button
                className="btn btn-small btn-ghost"
                onClick={lambda { table = True; }}
            >Table</button>
        </div>
        <svg
            viewBox={f"0 0 {width} {height}"}
            role="img"
            aria-label="Quizzes finished per day over the last 28 days"
            onMouseLeave={lambda { hover = -1; }}
        >
            {[
                <g key={"t" + str(t)}>
                    <line
                        className="chart-grid"
                        x1={left}
                        x2={width}
                        y1={top + plot - plot * t / peak}
                        y2={top + plot - plot * t / peak}
                    />
                    <text
                        className="chart-axis"
                        x={left - 6}
                        y={top + plot - plot * t / peak + 3}
                        textAnchor="end"
                    >{t}</text>
                </g>
                for t in ticks
            ]}
            {[
                <g key={d.day} onMouseEnter={lambda { hover = i; }}>
                    <rect
                        className="chart-hit"
                        x={left + i * step}
                        y={top}
                        width={step}
                        height={plot}
                    />
                    {<rect
                        className={"chart-bar" + (" hot" if hover == i else "")}
                        x={left + i * step + (step - bar) / 2}
                        y={top + plot - max(plot * d.quizzes / peak, 4)}
                        width={bar}
                        height={max(plot * d.quizzes / peak, 4)}
                        rx="3"
                    />
                        if d.quizzes > 0
                        else <rect
                            className="chart-bar zero"
                            x={left + i * step + (step - bar) / 2}
                            y={top + plot - 2}
                            width={bar}
                            height="2"
                        />}
                    {<circle
                        className="chart-active"
                        cx={left + i * step + step / 2}
                        cy={height - bottom + 7}
                        r="2.5"
                    />
                        if d.active
                        else None}
                </g>
                for (i, d) in enumerate(days)
            ]}
            {[
                <text
                    key={"l" + d.day}
                    className="chart-axis"
                    x={width if i == len(days) - 1 else left + i * step + step / 2}
                    y={height - 3}
                    textAnchor={"end" if i == len(days) - 1 else "middle"}
                >{short_day(d.day)}</text>
                for (i, d) in enumerate(days)
                if (i % 7 == 0 and i < len(days) - 4) or i == len(days) - 1
            ]}
        </svg>
        <div className="chart-legend muted small">
            <span><i className="legend-bar"></i>Quizzes finished</span>
            <span><i className="legend-dot"></i>Studied that day</span>
        </div>
    </div>;
}

impl MasteryRow(name: str, mastery: float, sub: str) -> JsxElement {
    return <li className="mastery-row" title={sub}>
        <span className="name"><span className={"dot dot-" + level(mastery)}></span> {name}</span>
        <div className={"bar bar-" + level(mastery)}>
            <div className="bar-fill" style={{"width": pct(max(mastery, 0.02))}}></div>
        </div>
        <span className="pct">{pct(mastery)}</span>
    </li>;
}

impl ProgressTab(courseId: str) -> JsxElement {
    has view: ProgressView | None = None;
    has loading: bool = True;
    has error: str = "";
    has weekly: WeeklyView | None = None;
    has writing: bool = False;
    has weekly_error: str = "";
    has order: str = "weak";

    async def load {
        loading = True;
        try {
            got = await course_progress(courseId);
            view = got;
            weekly = got.weekly;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def write_summary {
        writing = True;
        weekly_error = "";
        try {
            weekly = await weekly_summary(courseId, True);
        } except RemoteError as e {
            weekly_error = e.detail;
        }
        writing = False;
    }

    async can with [courseId] entry {
        view = None;
        weekly = None;
        weekly_error = "";
        await load();
    }

    if loading and view is None {
        return <div className="center-pad"><Spinner label="Loading your progress…" /></div>;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }
    if view is None {
        return <div></div>;
    }
    v = view;
    if len(v.concepts) == 0 {
        return <EmptyState
            icon="📈"
            title="No progress yet"
            text="Upload notes so StudyGraph can find concepts, then take a quiz to start tracking mastery."
        >
            <Link to={f"/course/{courseId}/notes"} className="btn btn-primary">Go to notes</Link>
        </EmptyState>;
    }
    strong = len([c for c in v.concepts if c.mastery >= 0.75]);
    learning = len([c for c in v.concepts if c.mastery >= 0.4 and c.mastery < 0.75]);
    weak = len(v.concepts) - strong - learning;
    total = len(v.concepts);
    rows = v.concepts
        if order == "weak"
        else (
            list(reversed(v.concepts))
                if order == "strong"
                else sorted(v.concepts, key=lambda (c: ConceptMastery) -> str { c.name.lower() })
        );
    w = weekly;
    return <div className="progress-tab">
        <div className="stat-row">
            <div className="stat">
                <div className="stat-label">Course mastery</div>
                <div className="stat-value">{pct(v.course.mastery)}</div>
                <div className="stat-sub">{total} concepts · {v.due_now} due now</div>
            </div>
            <div className="stat">
                <div className="stat-label">Study streak</div>
                <div className="stat-value">{v.streak} {"day" if v.streak == 1 else "days"}</div>
                <div className="stat-sub">
                    {("Studied today" if v.active_today else "Quiz today to keep it going")
                        + f" · best {v.best_streak}"}
                </div>
            </div>
            <div className="stat">
                <div className="stat-label">Quizzes this week</div>
                <div className="stat-value">{v.quizzes_week}</div>
                <div className="stat-sub">{v.quizzes_total} finished in total</div>
            </div>
            <div className="stat">
                <div className="stat-label">Avg score this week</div>
                <div className="stat-value">{pct(v.week_score) if v.quizzes_week > 0 else "–"}</div>
                <div className="stat-sub">
                    {"across this week's quizzes"
                        if v.quizzes_week > 0
                        else "no quizzes yet this week"}
                </div>
            </div>
        </div>
        <div className="card summary section-gap-bottom">
            <div className="summary-head">
                <div>
                    <h3 className="no-margin">Weekly summary</h3>
                    <div className="muted small">
                        {("Written " + timeago(w.generated))
                            if w is not None
                            else "An AI look at your week: strengths, gaps and what to study next."}
                    </div>
                </div>
                <button className="btn btn-small" disabled={writing} onClick={write_summary}>
                    {"Writing…"
                        if writing
                        else ("Regenerate" if w is not None else "Write my summary")}
                </button>
            </div>
            {<ErrorBox message={weekly_error} onRetry={write_summary} />
                if weekly_error != ""
                else None}
            {<div className="center-pad"><Spinner label="The AI is reviewing your week…" /></div>
                if writing
                else None}
            {<div>
                <p className="summary-headline">{w.headline}</p>
                <div className="summary-cols">
                    <div className="summary-col strong">
                        <h4>Strong areas</h4>
                        {<ul>{[<li key={s}>{s}</li> for s in w.strong]}</ul>
                            if len(w.strong) > 0
                            else <p
                                className="muted small"
                            >Nothing is strong yet. A few more quizzes will get you there.</p>}
                    </div>
                    <div className="summary-col weak">
                        <h4>Weak areas</h4>
                        {<ul>{[<li key={s}>{s}</li> for s in w.weak]}</ul>
                            if len(w.weak) > 0
                            else <p className="muted small">No weak spots right now.</p>}
                    </div>
                    <div className="summary-col next">
                        <h4>Study next</h4>
                        <ol>{[<li key={s}>{s}</li> for s in w.next_steps]}</ol>
                    </div>
                </div>
            </div>
                if w is not None and not writing
                else None}
        </div>
        <div className="grid-2">
            <div className="card">
                <h3 className="no-margin">Quizzes over time</h3>
                <QuizChart days={v.days} />
            </div>
            <div className="card">
                <h3 className="no-margin">Mastery by course</h3>
                <p className="muted small">Average mastery of every concept in each course.</p>
                <ul className="mastery-rows">
                    {[
                        <MasteryRow
                            key={c.id}
                            name={c.name + (" (this course)" if c.id == courseId else "")}
                            mastery={c.mastery}
                            sub={f"{c.concepts} concepts"}
                        />
                        for c in v.courses
                    ]}
                </ul>
                <h3 className="section-gap">Concept levels</h3>
                <div
                    className="level-bar"
                    role="img"
                    aria-label={f"{weak} weak, {learning} learning, {strong} strong"}
                >
                    {<span className="lv lv-weak" style={{"flex": weak}}></span>
                        if weak > 0
                        else None}
                    {<span className="lv lv-learning" style={{"flex": learning}}></span>
                        if learning > 0
                        else None}
                    {<span className="lv lv-strong" style={{"flex": strong}}></span>
                        if strong > 0
                        else None}
                </div>
                <div className="chart-legend muted small">
                    <span><i className="dot dot-weak"></i>Weak {weak}</span>
                    <span><i className="dot dot-learning"></i>Learning {learning}</span>
                    <span><i className="dot dot-strong"></i>Strong {strong}</span>
                </div>
            </div>
        </div>
        <div className="card">
            <div className="summary-head">
                <h3 className="no-margin">Mastery by concept</h3>
                <div className="sorter" role="group" aria-label="Sort concepts">
                    {[
                        <button
                            key={o[0]}
                            className={"on" if order == o[0] else ""}
                            onClick={lambda { order = o[0]; }}
                        >{o[1]}</button>
                        for o in [["weak", "Weakest"], ["strong", "Strongest"], ["name", "A–Z"]]
                    ]}
                </div>
            </div>
            <ul className="mastery-rows section-gap">
                {[
                    <MasteryRow
                        key={c.id}
                        name={c.name}
                        mastery={c.mastery}
                        sub={(f"{c.reviews} reviews" if c.reviews > 0 else "Not quizzed yet") + " · " + c.difficulty + " · next review " + (c.due if c.due != "" else "now")}
                    />
                    for c in rows
                ]}
            </ul>
        </div>
    </div>;
}

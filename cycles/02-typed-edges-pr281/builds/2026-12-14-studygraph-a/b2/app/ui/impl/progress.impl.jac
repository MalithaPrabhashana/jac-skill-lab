impl pct(x: float) -> str {
    return f"{round(x * 100)}%";
}

impl short_day(day: str) -> str {
    parts = day.split("-");
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return f"{months[int(parts[1]) - 1]} {int(parts[2])}";
}

impl StatTile(label: str, value: str, note: str = "") -> JsxElement {
    return <div className="stat card">
        <span className="stat-label">{label}</span>
        <span className="stat-value">{value}</span>
        {<span className="stat-note">{note}</span> if note != "" else None}
    </div>;
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    has hover: int = -1;
    w = 600.0;
    h = 160.0;
    top = 12.0;
    base = h - 22.0;
    left = 26.0;
    most = max([1] + [d.quizzes for d in days]);
    n = max(1, len(days));
    slot = (w - left) / n;
    bar = max(4.0, slot - 4.0);
    ticks = [0, int(n / 2), n - 1] if n > 2 else [0];
    shown = days[hover] if hover >= 0 and hover < len(days) else None;
    return <div className="chart-wrap">
        <svg
            className="chart"
            viewBox={f"0 0 {w} {h}"}
            role="img"
            aria-label="Quizzes finished per day over the last 30 days"
            onMouseLeave={lambda { hover = -1; }}
        >
            <line x1={left} x2={w} y1={base} y2={base} className="axis-line" />
            <line x1={left} x2={w} y1={top} y2={top} className="grid-line" />
            <text x={left - 6} y={top + 4} className="axis-text" textAnchor="end">{most}</text>
            <text x={left - 6} y={base + 4} className="axis-text" textAnchor="end">0</text>
            {[
                <g key={d.day}>
                    <rect
                        x={left + i * slot}
                        y={top}
                        width={slot}
                        height={base - top}
                        className="hit"
                        onMouseEnter={lambda { hover = i; }}
                    />
                    {<path
                        className={"bar" + (" bar-on" if hover == i else "")}
                        d={bar_path(left + i * slot + (slot - bar) / 2, base, bar, (base - top) * d.quizzes / most)}
                    />
                        if d.quizzes > 0
                        else None}
                </g>
                for (i, d) in enumerate(days)
            ]}
            {[
                <text
                    key={f"t{t}"}
                    x={left + t * slot + slot / 2}
                    y={h - 4}
                    className="axis-text"
                    textAnchor={"start" if t == 0 else ("end" if t == n - 1 else "middle")}
                >{"Today" if t == n - 1 else short_day(days[t].day)}</text>
                for t in ticks
                if t < len(days)
            ]}
        </svg>
        {<div className="chart-tip">
            <strong>{short_day(shown.day)}</strong>
            <span>{f"{shown.quizzes} quiz" + ("" if shown.quizzes == 1 else "zes")}</span>
            {<span>{f"{shown.questions} questions · average {pct(shown.score)}"}</span>
                if shown.quizzes > 0
                else None}
        </div>
            if shown is not None
            else None}
    </div>;
}

impl bar_path(x: float, base: float, w: float, hgt: float) -> str {
    r = min(4.0, w / 2, hgt);
    y = base - hgt;
    return f"M{x},{base} L{x},{y + r} Q{x},{y} {x + r},{y} L{x + w - r},{y} Q{x + w},{y} "
        f"{x + w},{y + r} L{x + w},{base} Z";
}

impl Calendar(days: list[str], today: str) -> JsxElement {
    cells: list[any] = [];
    now = new(Date);
    have = days;
    for i in range(34, -1, -1) {
        d = new(Date, now.getFullYear(), now.getMonth(), now.getDate() - i);
        key = ymd(d);
        on = key in have;
        cells.append(
            <span
                key={key}
                className={"cal-cell" + (" cal-on" if on else "") + (" cal-today" if key == today else "")}
                title={short_day(key) + (" · studied" if on else "")}
            ></span>,
        );
    }
    return <div className="calendar" aria-label="Days studied in the last 5 weeks">{cells}</div>;
}

impl BandBar(s: CourseStanding) -> JsxElement {
    total = max(1, s.concepts);
    parts = [
        ("strong", s.strong),
        ("learning", s.learning),
        ("weak", s.weak),
        ("unseen", s.unseen),
    ];
    return <div className="band-bar" aria-hidden="true">
        {[
            <span key={k} className={"seg seg-" + k} style={{"flexGrow": v}}></span>
            for (k, v) in parts
            if v > 0
        ]}
        {<span className="seg seg-empty" style={{"flexGrow": 1}}></span>
            if s.concepts == 0
            else None}
    </div>;
}

impl ProgressTab(courseId: str) -> JsxElement {
    has data: ProgressView | None = None;
    has loading: bool = True;
    has error: str = "";
    has writing: bool = False;
    has summaryError: str = "";
    has filter: str = "all";
    has summary: WeeklySummary | None = None;

    async def write_summary {
        writing = True;
        summaryError = "";
        try {
            made: WeeklySummary = await write_weekly_summary(courseId);
            summary = made;
        } except RemoteError as e {
            summaryError = error_text(e);
        }
        writing = False;
    }

    async def load {
        error = "";
        try {
            got: ProgressView = await get_progress(courseId, new(Date).getTimezoneOffset());
            data = got;
            summary = got.summary;
            loading = False;
            if got.summary is None and len(got.concepts) > 0 {
                await write_summary();
            }
        } except RemoteError as e {
            error = error_text(e);
            loading = False;
        }
    }

    async can with [courseId] entry {
        loading = True;
        data = None;
        summary = None;
        summaryError = "";
        await load();
    }

    if loading {
        return <div className="center pad"><Spinner label="Loading your progress" /></div>;
    }
    if data is None {
        return <ErrorBox message={error or "Your progress could not be loaded."} onRetry={load} />;
    }
    p: ProgressView = data;
    if len(p.concepts) == 0 {
        return <EmptyState
            icon="📈"
            title="No progress to show yet"
            text="Upload and process some notes, then take a quiz. Your mastery, streak and weekly summary will appear here."
        />;
    }
    now = new(Date);
    today = ymd(now);
    shown = [
        k
        for k in p.concepts
        if filter == "all"
            or (filter == "unseen" and k.reviews == 0)
            or (k.reviews > 0 and k.band == filter)
    ];
    s = summary;
    counts = {
        "all": len(p.concepts),
        "weak": p.course.weak,
        "learning": p.course.learning,
        "strong": p.course.strong,
        "unseen": p.course.unseen,
    };
    labels = {
        "all": "All",
        "weak": "Weak",
        "learning": "Learning",
        "strong": "Strong",
        "unseen": "Not quizzed",
    };

    return <div className="progress">
        <ErrorBox message={error} onRetry={load} />
        <div className="stats">
            <StatTile
                label="Study streak"
                value={f"🔥 {p.streak} day" + ("" if p.streak == 1 else "s")}
                note={("Studied today" if p.studied_today else "Study today to keep it going") + f" · best {p.best_streak}"}
            />
            <StatTile
                label="Course mastery"
                value={pct(p.course.mastery)}
                note={f"{p.course.strong} strong of {p.course.concepts} concepts"}
            />
            <StatTile
                label="Quizzes"
                value={str(p.quizzes_total)}
                note={f"{p.quizzes_week} this week"}
            />
            <StatTile
                label="Average quiz score"
                value={pct(p.average_score) if p.quizzes_total > 0 else "–"}
                note={"across all quizzes" if p.quizzes_total > 0 else "take a quiz to see it"}
            />
        </div>
        <section className="card panel summary">
            <div className="panel-head">
                <h3>Weekly summary</h3>
                <div className="row gap-s">
                    {<span className="muted small">{"Written " + fmt_when(s.created)}</span>
                        if s is not None
                        else None}
                    <button className="btn btn-small" disabled={writing} onClick={write_summary}>
                        {"Writing..."
                            if writing
                            else ("Refresh" if s is not None else "Write summary")}
                    </button>
                </div>
            </div>
            {<Spinner label="Writing your weekly summary..." /> if writing else None}
            <ErrorBox message={summaryError} onRetry={write_summary} />
            {<p
                className="hint"
            >You have studied since this summary was written. Refresh it for an up-to-date view.</p>
                if s is not None and s.outdated and not writing
                else None}
            {<div>
                <p className="overview">{s.overview}</p>
                <div className="summary-cols">
                    <div className="summary-col col-strong">
                        <h4>Strong areas</h4>
                        {<ul>{[<li key={x}>{x}</li> for x in s.strong]}</ul>
                            if len(s.strong) > 0
                            else <p className="muted small">Nothing strong yet. Keep quizzing!</p>}
                    </div>
                    <div className="summary-col col-weak">
                        <h4>Weak areas</h4>
                        {<ul>{[<li key={x}>{x}</li> for x in s.weak]}</ul>
                            if len(s.weak) > 0
                            else <p className="muted small">No weak areas right now.</p>}
                    </div>
                    <div className="summary-col col-next">
                        <h4>What to study next</h4>
                        <ol>{[<li key={x}>{x}</li> for x in s.next_steps]}</ol>
                    </div>
                </div>
            </div>
                if s is not None and not writing
                else None}
        </section>
        <div className="progress-grid">
            <section className="card panel">
                <div className="panel-head">
                    <h3>Quizzes over time</h3>
                    <span className="muted small">last 30 days</span>
                </div>
                {<QuizChart days={p.days} />
                    if p.quizzes_total > 0
                    else <p
                        className="muted"
                    >No finished quizzes yet. Start one from the Quiz tab.</p>}
                <details className="table-view">
                    <summary>Show as table</summary>
                    <table>
                        <thead>
                            <tr><th>Day</th><th>Quizzes</th><th>Questions</th><th>Average</th></tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={d.day}>
                                    <td>{short_day(d.day)}</td>
                                    <td>{d.quizzes}</td>
                                    <td>{d.questions}</td>
                                    <td>{pct(d.score)}</td>
                                </tr>
                                for d in p.days
                                if d.quizzes > 0
                            ]}
                        </tbody>
                    </table>
                </details>
            </section>
            <section className="card panel">
                <div className="panel-head">
                    <h3>Days studied</h3>
                    <span className="muted small">last 5 weeks</span>
                </div>
                <Calendar days={p.active_days} today={today} />
                <p
                    className="muted small"
                >Uploading notes, quizzing and asking the tutor all count, in any course.</p>
            </section>
        </div>
        <section className="card panel">
            <div className="panel-head"><h3>Mastery by course</h3></div>
            <ul className="course-standings">
                {[
                    <li
                        key={c.id}
                        className={"standing" + (" standing-current" if c.id == courseId else "")}
                    >
                        <Link to={f"/course/{c.id}/progress"} className="standing-name">
                            {c.name}
                        </Link>
                        <BandBar s={c} />
                        <span className="standing-pct">{pct(c.mastery)}</span>
                    </li>
                    for c in p.courses
                ]}
            </ul>
            <div className="legend small">
                <span><i className="dot seg-strong"></i>Strong</span>
                <span><i className="dot seg-learning"></i>Learning</span>
                <span><i className="dot seg-weak"></i>Weak</span>
                <span><i className="dot seg-unseen"></i>Not quizzed</span>
            </div>
        </section>
        <section className="card panel">
            <div className="panel-head">
                <h3>Mastery by concept</h3>
                <div className="filters" role="tablist">
                    {[
                        <button
                            key={k}
                            className={"chip" + (" chip-on" if filter == k else "")}
                            onClick={lambda { filter = k; }}
                        >{f"{labels[k]} {counts[k]}"}</button>
                        for k in ["all", "weak", "learning", "strong", "unseen"]
                    ]}
                </div>
            </div>
            {<p className="muted">No concepts in this group.</p> if len(shown) == 0 else None}
            <ul className="concept-mastery">
                {[
                    <li key={k.id}>
                        <span className="cm-name">{k.name}</span>
                        <span className={"chip chip-" + (k.band if k.reviews > 0 else "unseen")}>
                            {(k.band.capitalize() if k.reviews > 0 else "Not quizzed")}
                        </span>
                        <span className="cm-bar">
                            <span
                                className={"cm-fill seg-" + (k.band if k.reviews > 0 else "unseen")}
                                style={{"width": pct(k.mastery)}}
                            ></span>
                        </span>
                        <span className="cm-pct">{pct(k.mastery)}</span>
                    </li>
                    for k in shown
                ]}
            </ul>
        </section>
    </div>;
}

impl ymd(d: any) -> str {
    m = int(d.getMonth()) + 1;
    day = int(d.getDate());
    return f"{d.getFullYear()}-"
        + ("0" if m < 10 else "")
        + f"{m}-"
        + ("0" if day < 10 else "")
        + f"{day}";
}

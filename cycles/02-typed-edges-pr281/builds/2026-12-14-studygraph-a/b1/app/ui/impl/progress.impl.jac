impl short_day(day: str) -> str {
    parts = day.split("-");
    if len(parts) < 3 {
        return day;
    }
    return f"{MONTHS[int(parts[1]) - 1]} {int(parts[2])}";
}

impl bar_path(x: float, y: float, w: float, h: float) -> str {
    r = min(4.0, w / 2, h);
    b = y + h;
    return f"M{x},{b} L{x},{y + r} Q{x},{y} {x + r},{y} L{x + w - r},{y} Q{x + w},{y} "
        f"{x + w},{y + r} L{x + w},{b} Z";
}

impl band_label(m: float) -> str {
    band = mastery_band(m);
    if band == "weak" {
        return "Weak";
    }
    if band == "learning" {
        return "Learning";
    }
    return "Strong";
}

impl MasteryBars(rows: list[any], limit: int = 0) -> JsxElement {
    has showAll: bool = False;
    shown = rows;
    if limit > 0 and not showAll and len(rows) > limit {
        shown = rows[:limit];
    }
    return <div>
        <ul className="bar-list">
            {[
                <li key={r["key"]}>
                    <span className="bar-name" title={r["name"]}>{r["name"]}</span>
                    <span
                        className="meter"
                        title={f"{band_label(r["mastery"])}: {pct(r["mastery"])}"}
                    >
                        <span
                            style={{"width": f"{max(2, round(r["mastery"] * 100))}%", "background": mastery_color(r["mastery"])}}
                        />
                    </span>
                    <span className="bar-val">{pct(r["mastery"])}</span>
                </li>
                for r in shown
            ]}
        </ul>
        {<button
            className="btn btn-ghost btn-small more-btn"
            onClick={lambda (e: any) { showAll = not showAll; }}
        >{"Show fewer" if showAll else f"Show all {len(rows)}"}</button>
            if limit > 0 and len(rows) > limit
            else None}
    </div>;
}

impl QuizChart(days: list[DayStat]) -> JsxElement {
    has hover: int = -1;
    w = 440.0;
    h = 180.0;
    left = 28.0;
    top = 10.0;
    bottom = 24.0;
    plot_w = w - left - 6;
    plot_h = h - top - bottom;
    n = len(days);
    top_count = 1;
    for d in days {
        top_count = max(top_count, d.quizzes);
    }
    step = plot_w / max(1, n);
    bar_w = max(2.0, step - 2);
    ticks = [0, top_count] if top_count < 2 else [0, round(top_count / 2), top_count];
    tip: JsxElement | None = None;
    if hover >= 0 and hover < n {
        d = days[hover];
        word = "quiz" if d.quizzes == 1 else "quizzes";
        tip = <div
            className="chart-tip"
            style={{"left": f"{(left + step * hover + step / 2) / w * 100}%"}}
        ><b>{short_day(d.day)}</b><span>{f"{d.quizzes} {word}"}</span></div>;
    }
    return <div className="chart" onMouseLeave={lambda (e: any) { hover = -1; }}>
        {tip}
        <svg
            viewBox={f"0 0 {w} {h}"}
            role="img"
            aria-label="Quizzes finished per day over the last 30 days"
        >
            {[
                <g key={f"t{t}"}>
                    <line
                        className="chart-grid"
                        x1={left}
                        x2={w - 6}
                        y1={top + plot_h - t / top_count * plot_h}
                        y2={top + plot_h - t / top_count * plot_h}
                    />
                    <text
                        className="chart-axis"
                        x={left - 6}
                        y={top + plot_h - t / top_count * plot_h + 3}
                        textAnchor="end"
                    >{t}</text>
                </g>
                for t in ticks
            ]}
            {[
                <path
                    key={d.day}
                    className={"chart-bar is-hover" if i == hover else "chart-bar"}
                    d={bar_path(left + step * i + 1, top + plot_h - d.quizzes / top_count * plot_h, bar_w, d.quizzes / top_count * plot_h)}
                />
                for (i, d) in enumerate(days)
                if d.quizzes > 0
            ]}
            {[
                <text
                    key={f"l{i}"}
                    className="chart-axis"
                    x={left + step * i + (step if i == n - 1 else step / 2)}
                    y={h - 6}
                    textAnchor={"end" if i == n - 1 else "middle"}
                >{short_day(d.day)}</text>
                for (i, d) in enumerate(days)
                if i % 7 == (n - 1) % 7
            ]}
            {[
                <rect
                    key={f"h{i}"}
                    x={left + step * i}
                    y={top}
                    width={step}
                    height={plot_h}
                    fill="transparent"
                    onMouseEnter={lambda (e: any) { hover = i; }}
                    onClick={lambda (e: any) { hover = i; }}
                />
                for (i, d) in enumerate(days)
            ]}
        </svg>
    </div>;
}

impl ScoreChart(days: list[DayStat]) -> JsxElement {
    has hover: int = -1;
    w = 440.0;
    h = 180.0;
    left = 36.0;
    top = 10.0;
    bottom = 24.0;
    plot_w = w - left - 10;
    plot_h = h - top - bottom;
    n = len(days);
    step = plot_w / max(1, n);
    points: list[tuple[int, float, float]] = [];
    for (i, d) in enumerate(days) {
        if d.quizzes > 0 {
            points.append((i, left + step * i + step / 2, top + plot_h - d.average * plot_h));
        }
    }
    line = " ".join([f"{p[1]},{p[2]}" for p in points]);
    tip: JsxElement | None = None;
    if hover >= 0 and hover < n {
        d = days[hover];
        tip = <div
            className="chart-tip"
            style={{"left": f"{(left + step * hover + step / 2) / w * 100}%"}}
        >
            <b>{short_day(d.day)}</b>
            <span>{f"Average {pct(d.average)}" if d.quizzes > 0 else "No quizzes"}</span>
        </div>;
    }
    return <div className="chart" onMouseLeave={lambda (e: any) { hover = -1; }}>
        {tip}
        <svg
            viewBox={f"0 0 {w} {h}"}
            role="img"
            aria-label="Average quiz score per day over the last 30 days"
        >
            {[
                <g key={f"t{t}"}>
                    <line
                        className="chart-grid"
                        x1={left}
                        x2={w - 10}
                        y1={top + plot_h - t * plot_h}
                        y2={top + plot_h - t * plot_h}
                    />
                    <text
                        className="chart-axis"
                        x={left - 6}
                        y={top + plot_h - t * plot_h + 3}
                        textAnchor="end"
                    >{pct(t)}</text>
                </g>
                for t in [0.0, 0.5, 1.0]
            ]}
            {<polyline className="chart-line" points={line} /> if len(points) > 1 else None}
            {[
                <circle
                    key={f"p{p[0]}"}
                    className="chart-dot"
                    cx={p[1]}
                    cy={p[2]}
                    r={6 if p[0] == hover else 4.5}
                />
                for p in points
            ]}
            {[
                <text
                    key={f"l{i}"}
                    className="chart-axis"
                    x={left + step * i + (step if i == n - 1 else step / 2)}
                    y={h - 6}
                    textAnchor={"end" if i == n - 1 else "middle"}
                >{short_day(d.day)}</text>
                for (i, d) in enumerate(days)
                if i % 7 == (n - 1) % 7
            ]}
            {[
                <rect
                    key={f"h{i}"}
                    x={left + step * i}
                    y={top}
                    width={step}
                    height={plot_h}
                    fill="transparent"
                    onMouseEnter={lambda (e: any) { hover = i; }}
                    onClick={lambda (e: any) { hover = i; }}
                />
                for (i, d) in enumerate(days)
            ]}
        </svg>
    </div>;
}

impl ProgressTab(courseId: str) -> JsxElement {
    has rep: ProgressReport | None = None;
    has loadError: str = "";
    has summary: SummaryView | None = None;
    has writing: bool = False;
    has summaryError: str = "";

    def tz -> int {
        return new(Date).getTimezoneOffset();
    }

    async def load {
        loadError = "";
        try {
            found: ProgressReport = await course_progress(courseId, tz());
            rep = found;
            summary = found.summary;
        } except RemoteError as e {
            loadError = error_text(e);
        }
    }

    async def write_summary {
        writing = True;
        summaryError = "";
        try {
            made: SummaryView = await make_summary(courseId, tz());
            summary = made;
        } except RemoteError as e {
            summaryError = error_text(e);
        }
        writing = False;
    }

    async can with [courseId] entry {
        rep = None;
        summary = None;
        summaryError = "";
        await load();
    }

    if loadError != "" {
        return <ErrorBox message={loadError} onRetry={load} />;
    }
    if rep is None {
        return <Spinner label="Adding up your progress" />;
    }
    r: ProgressReport = rep;
    if r.concept_count == 0 {
        return <EmptyState
            icon="📈"
            title="Nothing to measure yet"
            text="Upload notes and take a quiz: your mastery, streak and weekly summary will show up here."
        />;
    }
    concept_rows = [{"key": k.id, "name": k.name, "mastery": k.mastery} for k in r.concepts];
    course_rows = [
        {"key": c.id, "name": f"{c.name} ({c.concept_count})", "mastery": c.mastery}
        for c in r.courses
    ];
    streak_word = "day" if r.streak == 1 else "days";
    has_quizzes = len([d for d in r.days if d.quizzes > 0]) > 0;

    summary_body: JsxElement | None = None;
    if writing {
        summary_body = <Spinner label="Reading your week and writing a summary" />;
    } elif summaryError != "" {
        summary_body = <ErrorBox message={summaryError} onRetry={write_summary} />;
    } elif summary is None {
        summary_body = <p className="muted">
            Get a short AI review of your week: what you are strong at, what is weak, and what to study next.
        </p>;
    } else {
        s: SummaryView = summary;
        summary_body = <div>
            <p>{s.overview}</p>
            <div className="summary-cols">
                <div className="summary-box good">
                    <b>💪 Strong areas</b>
                    <ul>{[<li key={f"s{i}"}>{x}</li> for (i, x) in enumerate(s.strong)]}</ul>
                </div>
                <div className="summary-box bad">
                    <b>⚠️ Weak areas</b>
                    <ul>{[<li key={f"w{i}"}>{x}</li> for (i, x) in enumerate(s.weak)]}</ul>
                </div>
                <div className="summary-box next">
                    <b>🎯 Study next</b>
                    <ul>{[<li key={f"n{i}"}>{x}</li> for (i, x) in enumerate(s.next_steps)]}</ul>
                </div>
            </div>
            <p className="muted small">{f"Written {new(Date, s.generated).toLocaleString()}"}</p>
        </div>;
    }

    return <div className="progress-tab">
        <div className="stat-grid">
            <div className="stat">
                <div className="stat-label">Course mastery</div>
                <div className="stat-value">{pct(r.mastery)}</div>
                <div className="stat-sub">{f"{r.concept_count} concepts"}</div>
            </div>
            <div className="stat">
                <div className="stat-label">Study streak</div>
                <div className="stat-value">{f"🔥 {r.streak}"}</div>
                <div className="stat-sub">{f"{streak_word} in a row · best {r.best_streak}"}</div>
            </div>
            <div className="stat">
                <div className="stat-label">Quizzes this week</div>
                <div className="stat-value">{r.quizzes_week}</div>
                <div className="stat-sub">
                    {f"average {pct(r.average_week)}"
                        if r.quizzes_week > 0
                        else f"{r.quizzes_total} in all"}
                </div>
            </div>
            <div className="stat">
                <div className="stat-label">Due for review</div>
                <div className="stat-value">{r.due_count}</div>
                <div className="stat-sub">concepts to quiz now</div>
            </div>
        </div>
        <div className="panel">
            <div className="section-title">
                <h3>Concepts by mastery</h3>
                <div className="band-legend">
                    <span>
                        <i style={{"background": mastery_color(0.1)}} />
                        {f"Weak {r.weak_count}"}
                    </span>
                    <span>
                        <i style={{"background": mastery_color(0.5)}} />
                        {f"Learning {r.learning_count}"}
                    </span>
                    <span>
                        <i style={{"background": mastery_color(0.9)}} />
                        {f"Strong {r.strong_count}"}
                    </span>
                </div>
            </div>
            <p
                className="muted small"
            >Weakest first. Mastery rises as you answer quiz questions well.</p>
            <MasteryBars rows={concept_rows} limit={12} />
        </div>
        <div className="two-col">
            <div className="panel">
                <h3>Quizzes per day</h3>
                <p className="muted small">Last 30 days</p>
                {<QuizChart days={r.days} />
                    if has_quizzes
                    else <p className="muted">No quizzes in the last 30 days yet.</p>}
            </div>
            <div className="panel">
                <h3>Average score</h3>
                <p className="muted small">Days with a quiz, last 30 days</p>
                {<ScoreChart days={r.days} />
                    if has_quizzes
                    else <p className="muted">Finish a quiz to see your scores here.</p>}
            </div>
        </div>
        <div className="panel"><h3>Mastery per course</h3><MasteryBars rows={course_rows} /></div>
        <div className="panel">
            <div className="section-title">
                <h3>✨ Weekly summary</h3>
                <button
                    className="btn btn-primary btn-small"
                    disabled={writing}
                    onClick={lambda { write_summary() }}
                >{"Refresh summary" if summary is not None else "Write my summary"}</button>
            </div>
            {summary_body}
        </div>
    </div>;
}

impl day_name(day: str, long: bool = False) -> str {
    parts = day.split("-");
    d = new(Date, int(parts[0]), int(parts[1]) - 1, int(parts[2]));
    if long {
        return d.toLocaleDateString(None, {"weekday": "short", "month": "short", "day": "numeric"});
    }
    return d.toLocaleDateString(None, {"month": "short", "day": "numeric"});
}

impl tz_offset -> int {
    return new(Date).getTimezoneOffset();
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    has hover: int = -1;
    has width: int = CHART_W;
    has boxRef: Ref[any] = Ref(None);
    has sizer: Ref[any] = Ref(None);

    can with entry {
        def measure {
            el = boxRef.current;
            if el is not None and el.clientWidth > 0 {
                width = int(el.clientWidth);
            }
        }
        sizer.current = measure;
        measure();
        window.addEventListener("resize", measure);
    }

    can with exit {
        if sizer.current is not None {
            window.removeEventListener("resize", sizer.current);
        }
    }

    left = 34;
    right = 8;
    top = 12;
    bottom = 46;
    plot_w = width - left - right;
    plot_h = CHART_H - top - bottom;
    most = 1;
    for d in days {
        most = max(most, d.quizzes);
    }
    step = 1 if most <= 4 else (2 if most <= 8 else 5);
    peak = ((most + step - 1) // step) * step;
    ticks = list(range(0, peak + 1, step));
    n = max(1, len(days));
    slot = plot_w / n;
    bar_w = max(4, slot - 2);
    base = top + plot_h;

    grid = [
        <g key={"t" + str(t)}>
            <line
                x1={left}
                x2={width - right}
                y1={base - plot_h * t / peak}
                y2={base - plot_h * t / peak}
                className="chart-grid"
            />
            <text
                x={left - 8}
                y={base - plot_h * t / peak + 4}
                className="chart-tick"
                textAnchor="end"
            >{str(t)}</text>
        </g>
        for t in ticks
    ];
    bars: list[any] = [];
    for (i, d) in enumerate(days) {
        x = left + i * slot + 1;
        h = plot_h * d.quizzes / peak;
        if d.quizzes > 0 {
            r = min(4, bar_w / 2);
            y = base - h;
            path = (f"M{x},{base} L{x},{y + r} Q{x},{y} {x + r},{y} L{x + bar_w - r},{y} "
                f"Q{x + bar_w},{y} {x + bar_w},{y + r} L{x + bar_w},{base} Z");
            bars.append(
                <path
                    key={"b" + str(i)}
                    d={path}
                    className={"chart-bar" + (" dim" if hover >= 0 and hover != i else "")}
                />,
            );
        }
        bars.append(
            <rect
                key={"a" + str(i)}
                x={x + bar_w / 2 - 3}
                y={base + 8}
                width={6}
                height={6}
                rx={2}
                className={"chart-active" if d.active else "chart-idle"}
            />,
        );
        if i % 7 == (len(days) - 1) % 7 {
            bars.append(
                <text
                    key={"l" + str(i)}
                    x={x + bar_w / 2}
                    y={base + 32}
                    className="chart-tick"
                    textAnchor="middle"
                >{"Today" if i == len(days) - 1 else day_name(d.day)}</text>,
            );
        }
        bars.append(
            <rect
                key={"h" + str(i)}
                x={left + i * slot}
                y={top}
                width={slot}
                height={plot_h + 20}
                fill="transparent"
                onMouseEnter={lambda { hover = i; }}
                onMouseLeave={lambda { hover = -1; }}
                onClick={lambda { hover = i; }}
            />,
        );
    }
    tip: JsxElement | None = None;
    if hover >= 0 and hover < len(days) {
        d = days[hover];
        frac = (left + hover * slot + slot / 2) / width;
        tip = <div
            className="chart-tip"
            style={{"left": f"{frac * 100}%", "transform": "translateX(-" + ("100" if frac > 0.75 else ("0" if frac < 0.25 else "50")) + "%)"}}
        >
            <strong>{day_name(d.day, True)}</strong>
            <span>{str(d.quizzes) + (" quiz" if d.quizzes == 1 else " quizzes")}</span>
            {<span>{"Average score " + str(round(d.score * 100)) + "%"}</span>
                if d.quizzes > 0
                else None}
            <span className="muted">{"Studied" if d.active else "No study"}</span>
        </div>;
    }
    summary = ", ".join([day_name(d.day) + ": " + str(d.quizzes) for d in days if d.quizzes > 0]);
    return <div className="chart-wrap" ref={boxRef}>
        <svg
            viewBox={f"0 0 {width} {CHART_H}"}
            className="chart"
            role="img"
            aria-label={"Quizzes per day over the last four weeks. " + (summary if summary != "" else "No quizzes yet.")}
        >
            {grid}
            <line x1={left} x2={width - right} y1={base} y2={base} className="chart-axis" />
            {bars}
        </svg>
        {tip}
        <div className="chart-key">
            <span><i className="key-bar"></i>Quizzes finished</span>
            <span><i className="key-dot"></i>Day you studied</span>
        </div>
    </div>;
}

impl CourseBars(courses: list[CourseProgress], current: str, onPick: any) -> JsxElement {
    return <ul className="course-bars">
        {[
            <li key={c.id} className={"course-bar-row" + (" current" if c.id == current else "")}>
                <button className="link-btn course-bar-name" onClick={lambda { onPick(c.id); }}>
                    {c.name}
                </button>
                <div
                    className="stack-bar"
                    role="img"
                    aria-label={f"{c.strong} strong, {c.learning} learning, {c.weak} weak"}
                >
                    {<span className="seg seg-empty" style={{"flex": "1"}}></span>
                        if c.concepts == 0
                        else None}
                    {<span
                        className="seg seg-strong"
                        style={{"flex": str(c.strong)}}
                        title={f"{c.strong} strong"}
                    ></span>
                        if c.strong > 0
                        else None}
                    {<span
                        className="seg seg-learning"
                        style={{"flex": str(c.learning)}}
                        title={f"{c.learning} learning"}
                    ></span>
                        if c.learning > 0
                        else None}
                    {<span
                        className="seg seg-weak"
                        style={{"flex": str(c.weak)}}
                        title={f"{c.weak} weak"}
                    ></span>
                        if c.weak > 0
                        else None}
                </div>
                <span className="course-bar-pct">
                    <strong>{pct(c.mastery)}</strong>
                    <span className="muted small">{str(c.concepts) + " concepts"}</span>
                </span>
            </li>
            for c in courses
        ]}
    </ul>;
}

impl SummaryCard(courseId: str, summary: WeeklySummary | None, onSaved: any) -> JsxElement {
    has busy: bool = False;
    has error: str = "";

    async def generate {
        busy = True;
        error = "";
        try {
            got: SummaryResult = await make_summary(courseId, tz_offset());
            if got.error != "" or got.summary is None {
                error = got.error if got.error != "" else "No summary came back.";
            } else {
                onSaved(got.summary);
            }
        } except RemoteError as e {
            error = error_text(e);
        }
        busy = False;
    }

    stale = summary is not None and Date.now() / 1000 - summary.generated > 7 * 86400;
    head = <div className="card-head">
        <div>
            <h3>Weekly summary</h3>
            <p className="muted small">
                {(
                    "Written "
                    + short_date(summary.generated)
                    + (" · over a week old" if stale else "")
                )
                    if summary is not None
                    else "An AI look at your strong areas, weak areas and what to study next."}
            </p>
        </div>
        {<button
            className={"btn btn-small" + (" btn-primary" if summary is None or stale else "")}
            onClick={lambda { asyncio.create_task(generate()); }}
            disabled={busy}
        >{"Writing…" if busy else ("Write my summary" if summary is None else "Refresh")}</button>}
    </div>;
    body: JsxElement | None = None;
    if busy {
        body = <Spinner label="Reading your mastery and quiz history…" />;
    } elif error != "" {
        body = <ErrorBox message={error} onRetry={lambda { asyncio.create_task(generate()); }} />;
    } elif summary is not None {
        body = <div className="summary-body">
            <p className="summary-overview">{summary.overview}</p>
            <div className="summary-cols">
                <div className="summary-col">
                    <h4><span className="tag tag-strong">●</span> Strong areas</h4>
                    <ul>{[<li key={str(i)}>{s}</li> for (i, s) in enumerate(summary.strong)]}</ul>
                    {<p className="muted small">Nothing strong yet — keep going.</p>
                        if len(summary.strong) == 0
                        else None}
                </div>
                <div className="summary-col">
                    <h4><span className="tag tag-weak">●</span> Weak areas</h4>
                    <ul>{[<li key={str(i)}>{s}</li> for (i, s) in enumerate(summary.weak)]}</ul>
                    {<p className="muted small">No weak areas found.</p>
                        if len(summary.weak) == 0
                        else None}
                </div>
                <div className="summary-col">
                    <h4><span className="tag tag-next">→</span> Study next</h4>
                    <ol>
                        {[<li key={str(i)}>{s}</li> for (i, s) in enumerate(summary.next_steps)]}
                    </ol>
                </div>
            </div>
        </div>;
    }
    return <section className="card summary-card">{head}{body}</section>;
}

impl ProgressTab(courseId: str, onGo: any, onPickCourse: any) -> JsxElement {
    has view: ProgressView | None = None;
    has loading: bool = True;
    has error: str = "";
    has filter: str = "all";

    async def load {
        loading = True;
        error = "";
        try {
            got: ProgressView = await progress(courseId, tz_offset());
            view = got;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    can with [courseId] entry {
        asyncio.create_task(load());
    }

    def saved(s: WeeklySummary) {
        if view is not None {
            view = ProgressView(
                courses=view.courses,
                concepts=view.concepts,
                streak=view.streak,
                best_streak=view.best_streak,
                days=view.days,
                total_quizzes=view.total_quizzes,
                week_quizzes=view.week_quizzes,
                summary=s,
            );
        }
    }

    if loading and view is None {
        return <Spinner label="Loading your progress" />;
    }
    if error != "" and view is None {
        return <ErrorBox message={error} onRetry={lambda { asyncio.create_task(load()); }} />;
    }
    if view is None {
        return <Spinner label="Loading your progress" />;
    }
    mine = [c for c in view.courses if c.id == courseId];
    cur: CourseProgress | None = mine[0] if len(mine) > 0 else None;
    if cur is None or cur.concepts == 0 {
        return <EmptyState
            icon="📈"
            title="No progress to show yet"
            text="Upload notes so StudyGraph can find concepts, then take a quiz. Your mastery, streak and weekly summary appear here."
        >
            <button
                className="btn btn-primary"
                onClick={lambda { onGo("notes"); }}
            >Go to Notes</button>
        </EmptyState>;
    }
    shown = [c for c in view.concepts if filter == "all" or mastery_level(c.mastery) == filter];
    counts = {
        "all": len(view.concepts),
        "weak": cur.weak,
        "learning": cur.learning,
        "strong": cur.strong,
    };
    labels = {"all": "All", "weak": "Weak", "learning": "Learning", "strong": "Strong"};
    return <div className="progress">
        <div className="stat-row">
            <div className="stat">
                <span className="stat-label">Course mastery</span>
                <strong className="stat-value">{pct(cur.mastery)}</strong>
                <span className="stat-sub">
                    {f"{cur.strong} strong · {cur.learning} learning · {cur.weak} weak"}
                </span>
            </div>
            <div className="stat">
                <span className="stat-label">Study streak</span>
                <strong className="stat-value">
                    {str(view.streak) + (" day" if view.streak == 1 else " days")}
                    {<span className="flame" aria-hidden="true"> 🔥</span>
                        if view.streak >= 2
                        else None}
                </strong>
                <span className="stat-sub">
                    {"Best: "
                        + str(view.best_streak)
                        + (" day" if view.best_streak == 1 else " days")}
                </span>
            </div>
            <div className="stat">
                <span className="stat-label">Quizzes this week</span>
                <strong className="stat-value">{str(view.week_quizzes)}</strong>
                <span className="stat-sub">{str(view.total_quizzes) + " in this course"}</span>
            </div>
            <div className="stat">
                <span className="stat-label">Concepts</span>
                <strong className="stat-value">{str(cur.concepts)}</strong>
                <span className="stat-sub">
                    {str(len([c for c in view.concepts if c.next_review <= Date.now() / 1000]))
                        + " due for review"}
                </span>
            </div>
        </div>
        <div className="progress-grid">
            <section className="card">
                <div className="card-head">
                    <div>
                        <h3>Quizzes over time</h3>
                        <p className="muted small">Last four weeks in this course</p>
                    </div>
                    <button
                        className="btn btn-small"
                        onClick={lambda { onGo("quiz"); }}
                    >Take a quiz</button>
                </div>
                <QuizChart days={view.days} />
            </section>
            <section className="card">
                <div className="card-head">
                    <div>
                        <h3>Mastery by course</h3>
                        <p
                            className="muted small"
                        >Share of concepts that are strong, learning or weak</p>
                    </div>
                </div>
                <CourseBars courses={view.courses} current={courseId} onPick={onPickCourse} />
                <div className="chart-key">
                    <span><i className="key-sq seg-strong"></i>Strong</span>
                    <span><i className="key-sq seg-learning"></i>Learning</span>
                    <span><i className="key-sq seg-weak"></i>Weak</span>
                </div>
            </section>
        </div>
        <SummaryCard courseId={courseId} summary={view.summary} onSaved={saved} />
        <section className="card">
            <div className="card-head">
                <div><h3>Mastery by concept</h3><p className="muted small">Weakest first</p></div>
                <div className="seg" role="tablist" aria-label="Filter concepts">
                    {[
                        <button
                            key={k}
                            role="tab"
                            aria-selected={filter == k}
                            className={"seg-btn" + (" on" if filter == k else "")}
                            onClick={lambda { filter = k; }}
                        >{labels[k] + " " + str(counts[k])}</button>
                        for k in ["all", "weak", "learning", "strong"]
                    ]}
                </div>
            </div>
            {<p className="muted">No concepts cur.</p> if len(shown) == 0 else None}
            <ul className="concept-bars">
                {[
                    <li key={c.id}>
                        <span className="concept-bar-name" title={c.definition}>{c.name}</span>
                        <div className="mastery-meter concept-meter">
                            <div
                                style={{"width": f"{max(2, round(c.mastery * 100))}%", "background": mastery_color(c.mastery)}}
                            ></div>
                        </div>
                        <MasteryBadge m={c.mastery} />
                        <span className="muted small concept-bar-due">
                            {when_due(c.next_review)}
                        </span>
                    </li>
                    for c in shown
                ]}
            </ul>
        </section>
    </div>;
}

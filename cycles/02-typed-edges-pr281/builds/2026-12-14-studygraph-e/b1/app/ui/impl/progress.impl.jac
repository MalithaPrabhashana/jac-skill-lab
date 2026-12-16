impl short_day(day: str) -> str {
    parts = day.split("-");
    if len(parts) < 3 {
        return day;
    }
    return f"{MONTHS[int(parts[1]) - 1]} {int(parts[2])}";
}

impl most_answered(days: list[DayStat]) -> int {
    top = 1;
    for d in days {
        top = max(top, d.answered);
    }
    return top;
}

impl day_text(d: DayStat) -> str {
    if d.answered == 0 {
        return f"{short_day(d.day)}: studied (notes or tutor), no quiz answers"
            if d.active
            else f"{short_day(d.day)}: no activity";
    }
    quizzes = f", {d.quizzes} quiz{'zes' if d.quizzes != 1 else ''} finished"
        if d.quizzes > 0
        else "";
    return f"{short_day(d.day)}: {d.answered} answer{'s' if d.answered != 1 else ''}, average "
        f"{percent(d.score)}{quizzes}";
}

impl band_count(c: CourseProgress, band: str) -> int {
    if band == "strong" {
        return c.strong;
    }
    if band == "learning" {
        return c.learning;
    }
    if band == "weak" {
        return c.weak;
    }
    return c.fresh;
}

impl keep_concept(k: ConceptView, band: str) -> bool {
    return band == "all" or mastery_band(k.mastery, k.reviews) == band;
}

impl Stat(value: str, label: str, hint: str = "") -> JsxElement {
    return <div className="card stat">
        <span className="value">{value}</span>
        <span className="label">{label}</span>
        {<span className="small muted">{hint}</span> if hint != "" else None}
    </div>;
}

impl ActivityChart(days: list[DayStat]) -> JsxElement {
    has hover: int = -1;

    top = most_answered(days);
    total = sum([d.answered for d in days]);
    shown = day_text(days[hover])
        if hover >= 0 and hover < len(days)
        else f"{total} answers in the last 28 days. Hover a day for details.";
    return <div className="card">
        <div className="row" style={{"justifyContent": "space-between"}}>
            <h3 style={{"margin": "0"}}>Quiz answers per day</h3>
            <span className="small muted">Last 28 days</span>
        </div>
        <p className="small muted chart-readout" aria-live="polite">{shown}</p>
        <div
            className="bars"
            role="img"
            aria-label={f"Bar chart: {total} quiz answers over the last 28 days"}
        >
            {[
                <div
                    key={d.day}
                    className={"bar-col hovered" if i == hover else "bar-col"}
                    title={day_text(d)}
                    onMouseEnter={lambda { hover = i; }}
                    onMouseLeave={lambda { hover = -1; }}
                >
                    <div
                        className={"bar" if d.answered > 0 else "bar zero"}
                        style={{"height": f"{max(2, round(d.answered / top * 100))}%"}}
                    ></div>
                    <span className={"day-dot on" if d.active else "day-dot"}></span>
                </div>
                for (i, d) in enumerate(days)
            ]}
        </div>
        <div className="row bar-axis">
            <span>{short_day(days[0].day)}</span>
            <span>{short_day(days[14].day)}</span>
            <span>Today</span>
        </div>
        <div className="row small muted" style={{"gap": "1rem", "marginTop": "0.4rem"}}>
            <span><span className="day-dot on inline"></span> a day you studied</span>
        </div>
    </div>;
}

impl ScoreChart(scores: list[ScorePoint]) -> JsxElement {
    has hover: int = -1;

    if len(scores) == 0 {
        return <div className="card">
            <h3 style={{"marginTop": "0"}}>Quiz scores</h3>
            <p className="muted small">Finish a quiz to see your scores over time here.</p>
        </div>;
    }
    width = 440;
    height = 190;
    left = 40;
    right = 16;
    top = 12;
    bottom = 28;
    n = len(scores);
    step = (width - left - right) / max(n - 1, 1);
    xs = [left + (i * step if n > 1 else (width - left - right) / 2) for i in range(n)];
    ys = [top + (1 - s.score) * (height - top - bottom) for s in scores];
    path = " ".join([
        f"{'M' if i == 0 else 'L'} {round(xs[i], 1)} {round(ys[i], 1)}"
        for i in range(n)
    ]);
    last = scores[n - 1];
    shown = f"Quiz on {short_day(scores[hover].day)}: {percent(scores[hover].score)} over "
        f"{scores[hover].answered} answers"
        if hover >= 0 and hover < n
        else f"Latest: {percent(last.score)} on {short_day(last.day)}. Hover a point for details.";
    return <div className="card">
        <div className="row" style={{"justifyContent": "space-between"}}>
            <h3 style={{"margin": "0"}}>Quiz scores</h3>
            <span className="small muted">Last {n} quiz{"zes" if n != 1 else ""}</span>
        </div>
        <p className="small muted chart-readout" aria-live="polite">{shown}</p>
        <svg
            className="score-chart"
            viewBox={f"0 0 {width} {height}"}
            role="img"
            aria-label={f"Line chart of your last {n} quiz scores"}
        >
            {[
                <g key={g}>
                    <line
                        x1={left}
                        x2={width - right}
                        y1={top + (1 - g) * (height - top - bottom)}
                        y2={top + (1 - g) * (height - top - bottom)}
                        className="grid"
                    />
                    <text
                        x={left - 8}
                        y={top + (1 - g) * (height - top - bottom) + 4}
                        textAnchor="end"
                        className="axis"
                    >{percent(g)}</text>
                </g>
                for g in [0.0, 0.5, 1.0]
            ]}
            <path d={path} className="score-line" />
            {[
                <g
                    key={s.id}
                    onMouseEnter={lambda { hover = i; }}
                    onMouseLeave={lambda { hover = -1; }}
                >
                    <circle cx={xs[i]} cy={ys[i]} r="14" fill="transparent" />
                    <circle
                        cx={xs[i]}
                        cy={ys[i]}
                        r={6 if i == hover else 4.5}
                        className="score-dot"
                        style={{"fill": band_color(mastery_band(s.score, 1))}}
                    />
                    <title>{f"{short_day(s.day)}: {percent(s.score)}"}</title>
                </g>
                for (i, s) in enumerate(scores)
            ]}
            <text x={left} y={height - 6} className="axis">{short_day(scores[0].day)}</text>
            <text x={width - right} y={height - 6} textAnchor="end" className="axis">
                {short_day(last.day)}
            </text>
        </svg>
    </div>;
}

impl CourseRow(c: CourseProgress, current: str) -> JsxElement {
    total = max(c.concept_count, 1);
    return <Link
        className={"course-progress active" if c.id == current else "course-progress"}
        to={f"/course/{c.id}/progress"}
    >
        <div className="row" style={{"justifyContent": "space-between"}}>
            <strong>{c.name}</strong>
            <span className="small muted">
                {f"{percent(c.mastery)} mastery · {c.concept_count} concepts"
                    if c.concept_count > 0
                    else "no concepts yet"}
            </span>
        </div>
        <div
            className="stacked"
            aria-label={f"{c.strong} strong, {c.learning} learning, {c.weak} weak, {c.fresh} not studied"}
        >
            {[
                <span
                    key={b}
                    className="seg"
                    title={f"{band_count(c, b)} {band_label(b).lower()}"}
                    style={{"width": f"{band_count(c, b) / total * 100}%", "background": band_color(b)}}
                ></span>
                for b in ["strong", "learning", "weak", "new"]
                if band_count(c, b) > 0
            ]}
        </div>
        <div
            className="small muted"
        >{c.strong} strong · {c.learning} learning · {c.weak} weak · {c.fresh} not studied yet
        </div>
    </Link>;
}

impl SummaryCard(
    summary: WeeklySummary | None, busy: bool, problem: str, stale: bool, canMake: bool, onMake: any
) -> JsxElement {
    if busy {
        return <div className="card summary-card">
            <h3 style={{"marginTop": "0"}}>✨ Weekly summary</h3>
            <Spinner label="Writing your weekly summary..." />
        </div>;
    }
    if problem != "" {
        return <div className="card summary-card">
            <h3 style={{"marginTop": "0"}}>✨ Weekly summary</h3>
            <ErrorBox message={problem} onRetry={onMake} />
        </div>;
    }
    if summary is None {
        return <div className="card summary-card">
            <h3 style={{"marginTop": "0"}}>✨ Weekly summary</h3>
            <p className="muted">
                {"Get an AI summary of your strong areas, weak areas and what to study next."
                    if canMake
                    else "Upload and process some notes first, then come back for your weekly "
                        "summary."}
            </p>
            {<button className="btn primary" onClick={onMake}>Write my weekly summary</button>
                if canMake
                else None}
        </div>;
    }
    return <div className="card summary-card">
        <div className="row" style={{"justifyContent": "space-between"}}>
            <h3 style={{"margin": "0"}}>✨ Weekly summary</h3>
            <button className="btn small" onClick={onMake}>
                {"Write this week's summary" if stale else "Regenerate"}
            </button>
        </div>
        <p className="small muted">
            Week of {short_day(summary.week_of)} · written {short_day(
                summary.generated[:10]
            )} {summary.generated[11:16]}{" · from an earlier week" if stale else ""}</p>
        <p>{summary.overview}</p>
        <div className="summary-grid">
            <div>
                <h4><span
                        className="swatch"
                        style={{"background": "var(--strong)"}}
                    ></span> Strong areas</h4>
                {<ul className="summary-list">{[<li key={s}>{s}</li> for s in summary.strong]}</ul>
                    if len(summary.strong) > 0
                    else <p className="small muted">None yet: keep quizzing.</p>}
            </div>
            <div>
                <h4><span
                        className="swatch"
                        style={{"background": "var(--weak)"}}
                    ></span> Weak areas</h4>
                {<ul className="summary-list">{[<li key={s}>{s}</li> for s in summary.weak]}</ul>
                    if len(summary.weak) > 0
                    else <p className="small muted">Nothing weak right now.</p>}
            </div>
            <div>
                <h4><span
                        className="swatch"
                        style={{"background": "var(--accent)"}}
                    ></span> Study next</h4>
                <ul className="summary-list">
                    {[<li key={s}>{s}</li> for s in summary.next_steps]}
                </ul>
            </div>
        </div>
    </div>;
}

impl ProgressTab(courseId: str) -> JsxElement {
    has view: ProgressView | None = None;
    has loading: bool = True;
    has problem: str = "";
    has tries: int = 0;
    has summary: WeeklySummary | None = None;
    has writing: bool = False;
    has summaryProblem: str = "";
    has band: str = "all";
    has showAll: bool = False;

    async def make_summary(refresh: bool) {
        writing = True;
        summaryProblem = "";
        try {
            got: WeeklySummary = await weekly_report(courseId, refresh);
            summary = got;
        } except RemoteError as err {
            summaryProblem = error_text(err);
        }
        writing = False;
    }

    async def regenerate {
        await make_summary(summary is not None);
    }

    async can with [courseId, tries] entry {
        loading = True;
        summaryProblem = "";
        try {
            got: ProgressView = await progress(courseId);
            view = got;
            summary = got.summary;
            problem = "";
            loading = False;
            fresh = got.summary is not None and got.summary.week_of == got.week_of;
            if not fresh and got.course.concept_count > 0 {
                await make_summary(got.summary is not None);
            }
        } except RemoteError as err {
            problem = error_text(err);
            loading = False;
        }
    }

    if loading {
        return <Spinner label="Loading your progress..." />;
    }
    if problem != "" or view is None {
        return <ErrorBox message={problem} onRetry={lambda { tries = tries + 1; }} />;
    }
    v = view;
    c = v.course;
    if c.concept_count == 0 and v.quizzes_total == 0 {
        return <EmptyState
            icon="📈"
            title="No progress to show yet"
            text="Upload notes in the Notes tab, then take a quiz. Your mastery, streak and scores will show up here."
        >
            <Link className="btn primary" to={f"/course/{courseId}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }
    stale = summary is not None and summary.week_of != v.week_of;
    matching = [k for k in v.concepts if keep_concept(k, band)];
    shown = matching if showAll else matching[:12];
    return <div className="stack progress-tab">
        <div className="stat-grid">
            <Stat
                value={percent(c.mastery)}
                label="Course mastery"
                hint={f"{c.strong} of {c.concept_count} concepts strong"}
            />
            <Stat
                value={f"🔥 {v.streak} day{'s' if v.streak != 1 else ''}"}
                label="Study streak"
                hint={("Studied today" if v.studied_today else "Study today to keep it going") + f" · best {v.best_streak}"}
            />
            <Stat
                value={str(v.quizzes_total)}
                label="Quizzes finished"
                hint={f"{v.answered_total} questions answered"}
            />
            <Stat
                value={percent(v.avg_score) if v.avg_score >= 0 else "–"}
                label="Average answer score"
                hint={f"{c.due_count} concept{'s' if c.due_count != 1 else ''} due for review"}
            />
        </div>
        <SummaryCard
            summary={summary}
            busy={writing}
            problem={summaryProblem}
            stale={stale}
            canMake={c.concept_count > 0}
            onMake={regenerate}
        />
        <div className="chart-grid">
            <ActivityChart days={v.days} />
            <ScoreChart scores={v.scores} />
        </div>
        <div className="card">
            <div className="row" style={{"justifyContent": "space-between", "flexWrap": "wrap"}}>
                <h3 style={{"margin": "0"}}>Mastery by concept</h3>
                <div className="row filter-chips">
                    {[
                        <button
                            key={b}
                            className={"chip active" if band == b else "chip"}
                            onClick={lambda { band = b; }}
                        >
                            {<span className="swatch" style={{"background": band_color(b)}}></span>
                                if b != "all"
                                else None}
                            {"All" if b == "all" else band_label(b)}
                            <span className="muted">
                                {len(v.concepts) if b == "all" else band_count(c, b)}
                            </span>
                        </button>
                        for b in ["all", "weak", "learning", "strong", "new"]
                    ]}
                </div>
            </div>
            <p
                className="small muted"
            >Weakest first. Concepts you haven't been quizzed on yet are listed last.</p>
            {<p className="muted">No concepts in this group.</p> if len(shown) == 0 else None}
            {[
                <div
                    key={k.id}
                    className="mastery-row"
                    title={f"{k.reviews} review{'s' if k.reviews != 1 else ''}" + (f", next review {k.due}" if k.due != "" else "")}
                >
                    <span className="name">{k.name}</span>
                    <span className="meter">
                        <span
                            style={{"width": f"{max(2, round(k.mastery * 100)) if k.reviews > 0 else 0}%", "background": band_color(mastery_band(k.mastery, k.reviews))}}
                        ></span>
                    </span>
                    <span className="small" style={{"textAlign": "right"}}>
                        {percent(k.mastery) if k.reviews > 0 else "new"}
                    </span>
                </div>
                for k in shown
            ]}
            {<button className="btn ghost small" onClick={lambda { showAll = not showAll; }}>
                {"Show fewer" if showAll else f"Show all {len(matching)} concepts"}
            </button>
                if len(matching) > 12
                else None}
        </div>
        <div className="card">
            <h3 style={{"marginTop": "0"}}>All your courses</h3>
            <div className="stack" style={{"gap": "0.6rem"}}>
                {[<CourseRow key={o.id} c={o} current={courseId} /> for o in v.courses]}
            </div>
        </div>
    </div>;
}

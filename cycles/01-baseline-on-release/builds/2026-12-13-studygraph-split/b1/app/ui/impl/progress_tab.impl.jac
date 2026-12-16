impl day_label(day: str) -> str {
    d: any = new(Date, day + "T12:00:00");
    return d.toLocaleDateString(None, {"month": "short", "day": "numeric"});
}

impl QuizBars(days: list[DayStat]) -> JsxElement {
    n = len(days);
    top = 1;
    for d in days {
        top = max(top, d.quizzes);
    }
    slot = (CW - PL - PR) / max(n, 1);
    bw = max(4.0, slot - 4.0);
    base = CH - PB;
    h = CH - PT - PB;
    bars: list[JsxElement] = [];
    for (i, d) in enumerate(days) {
        x = PL + i * slot + (slot - bw) / 2;
        bh = h * d.quizzes / top;
        tip = day_label(d.day)
            + ": "
            + str(d.quizzes)
            + (" quiz" if d.quizzes == 1 else " quizzes");
        bars.append(
            <g key={d.day}>
                <rect x={PL + i * slot} y={PT} width={slot} height={h} fill="transparent">
                    <title>{tip}</title>
                </rect>
                {<rect className="bar" x={x} y={base - bh} width={bw} height={bh} rx={3}>
                    <title>{tip}</title>
                </rect>
                    if d.quizzes > 0
                    else <rect className="bar zero" x={x} y={base - 2} width={bw} height={2}>
                        <title>{tip}</title>
                    </rect>}
            </g>,
        );
    }
    labels = [
        <text
            key={days[i].day}
            className="lbl"
            x={PL + i * slot + slot / 2}
            y={CH - 6}
            textAnchor="middle"
        >{day_label(days[i].day)}</text>
        for i in range(0, n, 7)
    ];
    return <div className="chart">
        <svg
            viewBox={"0 0 " + str(CW) + " " + str(CH)}
            role="img"
            aria-label="Quizzes taken per day over the last 28 days"
        >
            <line className="axis" x1={PL} y1={base} x2={CW - PR} y2={base} />
            <line className="axis" x1={PL} y1={PT} x2={CW - PR} y2={PT} strokeDasharray="3 4" />
            <text className="lbl" x={PL - 6} y={PT + 4} textAnchor="end">{top}</text>
            <text className="lbl" x={PL - 6} y={base + 3} textAnchor="end">0</text>
            {bars}
            {labels}
        </svg>
    </div>;
}

impl ScoreLine(days: list[DayStat]) -> JsxElement {
    n = len(days);
    slot = (CW - PL - PR) / max(n, 1);
    base = CH - PB;
    h = CH - PT - PB;
    pts: list[list[float]] = [];
    dots: list[JsxElement] = [];
    for (i, d) in enumerate(days) {
        if d.avg_score >= 0.0 {
            x = PL + i * slot + slot / 2;
            y = base - h * d.avg_score;
            pts.append([x, y]);
            tip = day_label(d.day)
                + ": average score "
                + str(round(d.avg_score * 100))
                + "% over "
                + str(d.answers)
                + " answers";
            dots.append(
                <g key={d.day}>
                    <circle cx={x} cy={y} r={12} fill="transparent"><title>{tip}</title></circle>
                    <circle
                        className="dot"
                        cx={x}
                        cy={y}
                        r={4.5}
                        style={{"fill": "var(--accent)", "stroke": "var(--panel)", "strokeWidth": "2"}}
                    ><title>{tip}</title></circle>
                </g>,
            );
        }
    }
    path = " ".join([
        ("M" if i == 0 else "L") + str(p[0]) + " " + str(p[1])
        for (i, p) in enumerate(pts)
    ]);
    labels = [
        <text
            key={days[i].day}
            className="lbl"
            x={PL + i * slot + slot / 2}
            y={CH - 6}
            textAnchor="middle"
        >{day_label(days[i].day)}</text>
        for i in range(0, n, 7)
    ];
    return <div className="chart">
        <svg
            viewBox={"0 0 " + str(CW) + " " + str(CH)}
            role="img"
            aria-label="Average quiz score per day over the last 28 days"
        >
            <line className="axis" x1={PL} y1={base} x2={CW - PR} y2={base} />
            <line
                className="axis"
                x1={PL}
                y1={PT + h / 2}
                x2={CW - PR}
                y2={PT + h / 2}
                strokeDasharray="3 4"
            />
            <line className="axis" x1={PL} y1={PT} x2={CW - PR} y2={PT} strokeDasharray="3 4" />
            <text className="lbl" x={PL - 6} y={PT + 4} textAnchor="end">100%</text>
            <text className="lbl" x={PL - 6} y={PT + h / 2 + 3} textAnchor="end">50%</text>
            <text className="lbl" x={PL - 6} y={base + 3} textAnchor="end">0%</text>
            {<path
                d={path}
                style={{"fill": "none", "stroke": "var(--accent)", "strokeWidth": "2"}}
            />
                if len(pts) > 1
                else None}
            {dots}
            {labels}
        </svg>
    </div>;
}

impl MasteryRow(name: str, mastery: float, reviews: int, sub: str = "") -> JsxElement {
    return <div className="mastery-row">
        <span className="name" title={name}>
            {name}
            {<span className="small faint"> · {sub}</span> if sub != "" else None}
        </span>
        <Meter value={mastery} color={mastery_color(mastery, reviews)} />
        <span
            className="small muted"
            style={{"textAlign": "right"}}
            title={mastery_label(mastery, reviews)}
        >{pct(mastery) if reviews > 0 else "new"}</span>
    </div>;
}

impl ProgressTab(course_id: str) -> JsxElement {
    has data: CourseProgress | None = None;
    has loading: bool = True;
    has error: str = "";
    has summary: WeeklySummary | None = None;
    has sum_loading: bool = False;
    has sum_error: str = "";
    has show_all: bool = False;

    async def load_summary(refresh: bool) {
        sum_loading = True;
        sum_error = "";
        try {
            got = await weekly_summary(course_id, refresh);
            if got.error != "" {
                sum_error = got.error;
            } else {
                summary = got;
            }
        } except RemoteError as e {
            sum_error = e.detail;
        }
        sum_loading = False;
    }

    async def load {
        try {
            got = await course_progress(course_id);
            data = got;
            error = "";
            loading = False;
            if len(got.concepts) > 0 {
                await load_summary(False);
            }
        } except RemoteError as e {
            error = e.detail;
            loading = False;
        }
    }

    async can with [course_id] entry {
        loading = True;
        summary = None;
        await load();
    }

    if loading {
        return <Spinner label="Loading your progress…" />;
    }
    if error != "" or data is None {
        return <ErrorBox message={error} onRetry={load} title="Couldn't load progress" />;
    }
    p: CourseProgress = data;
    if len(p.concepts) == 0 {
        return <EmptyState
            icon="📈"
            title="No progress to show yet"
            text="Upload notes and take a quiz. Your mastery, study streak and quiz history will appear here."
        >
            <Link to={"/course/" + course_id + "/notes"} className="btn primary">Go to Notes</Link>
        </EmptyState>;
    }
    total = len(p.concepts);
    week = p.days[-7:];
    week_quizzes = 0;
    for d in week {
        week_quizzes += d.quizzes;
    }
    shown = p.concepts if show_all else p.concepts[:12];
    segs = [
        Seg(label="New", count=p.new_count, color="var(--gray-node)"),
        Seg(label="Weak", count=p.weak_count, color="var(--red)"),
        Seg(label="Learning", count=p.learning_count, color="var(--yellow)"),
        Seg(label="Strong", count=p.strong_count, color="var(--green)"),
    ];
    s = summary;
    return <div className="stack">
        <div className="grid four">
            <div className="card stat">
                <div className="stat-value">{pct(p.course.mastery)}</div>
                <div className="stat-label">Course mastery</div>
            </div>
            <div className="card stat">
                <div className="stat-value">🔥 {p.streak.current}</div>
                <div className="stat-label">Day study streak · best {p.streak.best}{""
                        if p.streak.active_today
                        else " · study today to keep it"}</div>
            </div>
            <div className="card stat">
                <div className="stat-value">{p.total_quizzes}</div>
                <div className="stat-label">Quizzes taken · {week_quizzes} this week</div>
            </div>
            <div className="card stat">
                <div className="stat-value">{p.strong_count}/{total}</div>
                <div className="stat-label">Concepts strong · {p.course.due_count} due now</div>
            </div>
        </div>
        <div className="card">
            <div className="card-title">
                <h3>This week's summary</h3>
                <button
                    className="btn small"
                    disabled={sum_loading}
                    onClick={lambda { load_summary(True) }}
                >{"Writing…" if sum_loading else "↻ Regenerate"}</button>
            </div>
            {<Spinner label="The AI is reviewing your week…" />
                if sum_loading and s is None
                else None}
            {<ErrorBox
                message={sum_error}
                onRetry={lambda { load_summary(s is None) }}
                title="Couldn't write the summary"
            />
                if sum_error != ""
                else None}
            {<div>
                <p>{s.summary}</p>
                <div className="grid three">
                    <div>
                        <h4 style={{"color": "var(--green)"}}>💪 Strong areas</h4>
                        {<ul className="summary-list">
                            {[<li key={x}>{x}</li> for x in s.strong]}
                        </ul>
                            if len(s.strong) > 0
                            else <p
                                className="small muted"
                            >Nothing strong yet: take a quiz to build mastery.</p>}
                    </div>
                    <div>
                        <h4 style={{"color": "var(--red)"}}>🎯 Weak areas</h4>
                        {<ul className="summary-list">{[<li key={x}>{x}</li> for x in s.weak]}</ul>
                            if len(s.weak) > 0
                            else <p className="small muted">No weak areas right now.</p>}
                    </div>
                    <div>
                        <h4 style={{"color": "var(--accent-strong)"}}>📚 Study next</h4>
                        <ul className="summary-list">
                            {[<li key={x}>{x}</li> for x in s.next_steps]}
                        </ul>
                    </div>
                </div>
                <p
                    className="small faint"
                    style={{"marginTop": "10px", "marginBottom": "0"}}
                >Written {date_time(
                        s.generated
                    )}. It refreshes once a week, or press Regenerate.</p>
            </div>
                if s is not None
                else None}
        </div>
        <div className="grid two">
            <div className="card">
                <h3>Quizzes taken</h3>
                <p className="small muted">Per day, last 4 weeks. Hover a bar for the count.</p>
                <QuizBars days={p.days} />
            </div>
            <div className="card">
                <h3>Average score</h3>
                <p
                    className="small muted"
                >Per day you answered questions. Hover a point for details.</p>
                <ScoreLine days={p.days} />
            </div>
        </div>
        <details className="card">
            <summary
                className="small muted"
                style={{"cursor": "pointer"}}
            >Show the last 28 days as a table</summary>
            <table
                className="small"
                style={{"width": "100%", "marginTop": "10px", "borderCollapse": "collapse"}}
            >
                <thead>
                    <tr>
                        <th style={{"textAlign": "left"}}>Day</th>
                        <th>Studied</th>
                        <th>Quizzes</th>
                        <th>Answers</th>
                        <th>Average score</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{day_label(d.day)}</td>
                            <td style={{"textAlign": "center"}}>{"✓" if d.active else ""}</td>
                            <td style={{"textAlign": "center"}}>{d.quizzes}</td>
                            <td style={{"textAlign": "center"}}>{d.answers}</td>
                            <td style={{"textAlign": "center"}}>
                                {pct(d.avg_score) if d.avg_score >= 0.0 else "–"}
                            </td>
                        </tr>
                        for d in p.days
                    ]}
                </tbody>
            </table>
        </details>
        <div className="grid two">
            <div className="card">
                <div className="card-title">
                    <h3>Mastery per concept</h3>
                    <span className="small muted">weakest first</span>
                </div>
                <div
                    style={{"display": "flex", "height": "12px", "borderRadius": "999px", "overflow": "hidden", "gap": "2px", "marginBottom": "6px"}}
                >
                    {[
                        <div
                            key={sg.label}
                            title={sg.label + ": " + str(sg.count)}
                            style={{"flex": str(sg.count), "background": sg.color}}
                        />
                        for sg in segs
                        if sg.count > 0
                    ]}
                </div>
                <div className="row small muted" style={{"marginBottom": "10px", "gap": "14px"}}>
                    {[
                        <span key={sg.label}><span
                                className="legend-dot"
                                style={{"background": sg.color}}
                            />{sg.label} {sg.count}</span>
                        for sg in segs
                    ]}
                </div>
                {[
                    <MasteryRow key={c.id} name={c.name} mastery={c.mastery} reviews={c.reviews} />
                    for c in shown
                ]}
                {<button
                    className="btn small ghost"
                    style={{"marginTop": "8px"}}
                    onClick={lambda { show_all = not show_all; }}
                >{"Show fewer" if show_all else "Show all " + str(total) + " concepts"}</button>
                    if total > 12
                    else None}
            </div>
            <div className="card">
                <h3>Mastery per course</h3>
                <p
                    className="small muted"
                >Average mastery of each course's concepts (new concepts count as 0).</p>
                {[
                    <Link
                        key={x.id}
                        to={"/course/" + x.id + "/progress"}
                        style={{"color": "var(--text)", "textDecoration": "none"}}
                    >
                        <MasteryRow
                            name={x.name}
                            mastery={x.mastery}
                            reviews={1 if x.concept_count > 0 else 0}
                            sub={str(x.concept_count) + " concepts"}
                        />
                    </Link>
                    for x in p.all_courses
                ]}
            </div>
        </div>
    </div>;
}

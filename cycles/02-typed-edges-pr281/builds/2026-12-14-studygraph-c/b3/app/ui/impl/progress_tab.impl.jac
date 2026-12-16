impl short_day(key: str) -> str {
    parts = key.split("-");
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return months[int(parts[1]) - 1] + " " + str(int(parts[2]));
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    has hover: int = -1;
    has as_table: bool = False;

    w = 600.0;
    h = 170.0;
    left = 26.0;
    bottom = 22.0;
    top = 10.0;
    most = max([d.quizzes for d in days] + [1]);
    top_tick = most if most <= 4 else (int((most + 1) / 2) * 2);
    slot = (w - left) / max(len(days), 1);
    bar_w = max(slot - 4.0, 2.0);
    plot_h = h - bottom - top;
    ticks = [0, top_tick] if top_tick <= 2 else [0, int(top_tick / 2), top_tick];
    tip = days[hover] if 0 <= hover < len(days) else None;

    return <div className="chart">
        <div className="row" style={{"marginBottom": "6px"}}>
            <h3 style={{"margin": "0"}}>Quizzes taken, last 30 days</h3>
            <span className="spacer" />
            <button className="btn ghost sm" onClick={lambda { as_table = not as_table; }}>
                {"Show chart" if as_table else "Show table"}
            </button>
        </div>
        <div className="small muted" style={{"minHeight": "20px"}}>
            {(
                f"{short_day(tip.day)}: {tip.quizzes} quiz{'zes' if tip.quizzes != 1 else ''}, "
                f"{tip.answers} answers"
                + (" · studied" if tip.active else "")
            )
                if tip is not None
                else "Hover a bar for details. Dots mark days you studied."}
        </div>
        {(<svg
            viewBox={f"0 0 {w} {h + 14}"}
            role="img"
            aria-label="Bar chart of quizzes taken per day over the last 30 days"
        >
            {[
                <g key={str(t)}>
                    <line
                        x1={left}
                        x2={w}
                        y1={top + plot_h - t / top_tick * plot_h}
                        y2={top + plot_h - t / top_tick * plot_h}
                        stroke="var(--border)"
                        strokeWidth={1}
                    />
                    <text
                        x={left - 6}
                        y={top + plot_h - t / top_tick * plot_h + 3}
                        textAnchor="end"
                    >{t}</text>
                </g>
                for t in ticks
            ]}
            {[
                <g
                    key={d.day}
                    onMouseEnter={lambda { hover = i; }}
                    onMouseLeave={lambda { hover = -1; }}
                >
                    <rect
                        x={left + i * slot}
                        y={top}
                        width={slot}
                        height={plot_h + bottom}
                        fill="transparent"
                    />
                    {<path
                        d={f"M {left + i * slot + 2} {top + plot_h} V {top + plot_h - d.quizzes / top_tick * plot_h + 4} Q {left + i * slot + 2} {top + plot_h - d.quizzes / top_tick * plot_h} {left + i * slot + 6} {top + plot_h - d.quizzes / top_tick * plot_h} H {left + i * slot + 2 + bar_w - 4} Q {left + i * slot + 2 + bar_w} {top + plot_h - d.quizzes / top_tick * plot_h} {left + i * slot + 2 + bar_w} {top + plot_h - d.quizzes / top_tick * plot_h + 4} V {top + plot_h} Z"}
                        fill="var(--accent)"
                        opacity={1.0 if hover == -1 or hover == i else 0.45}
                    />
                        if d.quizzes > 0
                        else None}
                    {<circle
                        cx={left + i * slot + slot / 2.0}
                        cy={h + 6}
                        r={3}
                        fill={"var(--strong)" if d.active else "var(--border)"}
                    />}
                    {<text
                        x={(left + i * slot + slot) if i == len(days) - 1 else (left + i * slot + slot / 2.0)}
                        y={top + plot_h + 14}
                        textAnchor={"end" if i == len(days) - 1 else "middle"}
                    >{short_day(d.day)}</text>
                        if i % 7 == 2 or i == len(days) - 1
                        else None}
                    <title>{short_day(d.day)}: {d.quizzes} quizzes</title>
                </g>
                for (i, d) in enumerate(days)
            ]}
            <line
                x1={left}
                x2={w}
                y1={top + plot_h}
                y2={top + plot_h}
                stroke="var(--muted)"
                strokeWidth={1}
            />
        </svg>)
            if not as_table
            else None}
        {(<div style={{"maxHeight": "220px", "overflowY": "auto"}}>
            <table style={{"width": "100%", "fontSize": "13px", "borderCollapse": "collapse"}}>
                <thead>
                    <tr>
                        <th style={{"textAlign": "left"}}>Day</th>
                        <th>Quizzes</th>
                        <th>Answers</th>
                        <th>Studied</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{short_day(d.day)}</td>
                            <td style={{"textAlign": "center"}}>{d.quizzes}</td>
                            <td style={{"textAlign": "center"}}>{d.answers}</td>
                            <td style={{"textAlign": "center"}}>{"✓" if d.active else ""}</td>
                        </tr>
                        for d in reversed(days)
                    ]}
                </tbody>
            </table>
        </div>)
            if as_table
            else None}
    </div>;
}

impl ProgressTab(course: CourseInfo) -> JsxElement {
    has data: Dashboard | None = None;
    has loading: bool = True;
    has error: str = "";
    has writing: bool = False;
    has summary_error: str = "";

    def offset -> int {
        return int(new(Date).getTimezoneOffset());
    }

    async def load {
        error = "";
        try {
            got: Dashboard = await dashboard(course.id, offset());
            data = got;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with [course.id] entry {
        loading = True;
        data = None;
        await load();
    }

    async def write_summary {
        if data is None {
            return;
        }
        d = data;
        writing = True;
        summary_error = "";
        try {
            got: SummaryResult = await generate_summary(course.id, offset());
            if got.summary is not None {
                data = Dashboard(
                    courses=d.courses,
                    concepts=d.concepts,
                    streak=d.streak,
                    best_streak=d.best_streak,
                    quizzes_total=d.quizzes_total,
                    quizzes_week=d.quizzes_week,
                    days=d.days,
                    summary=got.summary,
                );
            } else {
                summary_error = got.error;
            }
        } except RemoteError as e {
            summary_error = error_text(e);
        }
        writing = False;
    }

    if loading {
        return <Spinner label="Loading your progress..." />;
    }
    if error != "" or data is None {
        return <ErrorBox
            message={error if error != "" else "Could not load progress."}
            on_retry={lambda { asyncio.create_task(load()); }}
        />;
    }
    d = data;
    if len(d.concepts) == 0 {
        return <Empty
            icon="📈"
            title="No progress yet"
            text="Upload your first notes to get started, then take a quiz. Your mastery, streak and weekly summary will show up here."
        />;
    }
    mine = [x for x in d.courses if x.id == course.id];
    here_course: CourseMastery | None = mine[0] if len(mine) > 0 else None;
    reviewed = len([k for k in d.concepts if k.reviews > 0]);

    return <div className="stack" style={{"gap": "16px", "maxWidth": "1100px", "margin": "0 auto"}}>
        <div className="stats">
            <div className="card stat">
                <div className="small muted">Course mastery</div>
                <div className="num">
                    {pct(here_course.mastery) if here_course is not None else "0%"}
                </div>
                <div className="small muted">{reviewed} of {len(d.concepts)} concepts quizzed</div>
            </div>
            <div className="card stat">
                <div className="small muted">Study streak</div>
                <div className="num">🔥 {d.streak}</div>
                <div className="small muted">day{"s"
                        if d.streak != 1
                        else ""} · best {d.best_streak}</div>
            </div>
            <div className="card stat">
                <div className="small muted">Quizzes this week</div>
                <div className="num">{d.quizzes_week}</div>
                <div className="small muted">{d.quizzes_total} in total</div>
            </div>
            <div className="card stat">
                <div className="small muted">Concepts</div>
                <div className="num">{len(d.concepts)}</div>
                {(<div className="small muted"><span
                        style={{"color": "var(--strong)"}}
                    >●</span> {here_course.strong} strong · <span
                        style={{"color": "var(--learning)"}}
                    >●</span> {here_course.learning} learning · <span
                        style={{"color": "var(--weak)"}}
                    >●</span> {here_course.weak} weak</div>)
                    if here_course is not None
                    else None}
            </div>
        </div>
        <div className="card summary stack" style={{"gap": "8px"}}>
            <div className="row">
                <h3 style={{"margin": "0"}}>✨ Weekly summary</h3>
                <span className="spacer" />
                {<span className="small muted">Written {fmt_when(d.summary.generated)}</span>
                    if d.summary is not None
                    else None}
                <button className="btn sm primary" disabled={writing} onClick={write_summary}>
                    {"Writing..."
                        if writing
                        else ("Refresh" if d.summary is not None else "Write my summary")}
                </button>
            </div>
            {<Spinner label="Reading your week..." /> if writing else None}
            {<ErrorBox
                message={summary_error}
                on_retry={lambda { asyncio.create_task(write_summary()); }}
            />
                if summary_error != ""
                else None}
            {(<div>
                <p style={{"margin": "0 0 8px"}}>{d.summary.headline}</p>
                <div className="grid-2">
                    <div>
                        <strong style={{"color": "var(--strong)"}}>Strong areas</strong>
                        <ul>{[<li key={x}>{x}</li> for x in d.summary.strong_areas]}</ul>
                    </div>
                    <div>
                        <strong style={{"color": "var(--weak)"}}>Weak areas</strong>
                        <ul>{[<li key={x}>{x}</li> for x in d.summary.weak_areas]}</ul>
                    </div>
                </div>
                <strong>What to study next</strong>
                <ul>{[<li key={x}>{x}</li> for x in d.summary.next_steps]}</ul>
            </div>)
                if d.summary is not None and not writing
                else None}
            {<p
                className="small muted"
                style={{"margin": "0"}}
            >Get an AI-written look at your week: what you're strong in, what needs work, and what to study next.</p>
                if d.summary is None and not writing
                else None}
        </div>
        <div className="grid-2">
            <div className="card"><QuizChart days={d.days} /></div>
            <div className="card">
                <h3>Mastery by course</h3>
                {[
                    <div key={x.id} className="concept-row">
                        <div style={{"minWidth": "0"}}>
                            <div style={{"fontWeight": "600"}}>{x.name}</div>
                            <div className="small muted">{x.concepts} concepts</div>
                        </div>
                        <div className="mastery-bar">
                            <div
                                style={{"width": pct(x.mastery), "background": mastery_color(x.mastery, 1 if x.mastery > 0 else 0)}}
                            />
                        </div>
                        <span className="small" style={{"textAlign": "right"}}>
                            {pct(x.mastery)}
                        </span>
                    </div>
                    for x in d.courses
                ]}
            </div>
        </div>
        <div className="card">
            <h3>Mastery by concept</h3>
            <p
                className="small muted"
                style={{"marginTop": "0"}}
            >Weakest first. Concepts not quizzed yet count as weak.</p>
            {[
                <div key={k.id} className="concept-row">
                    <div style={{"minWidth": "0"}}>
                        <div style={{"fontWeight": "600"}}>{k.name}</div>
                        <div className="small muted">{k.reviews} review{"s"
                                if k.reviews != 1
                                else ""}{(" · next " + fmt_due(k.next_review))
                                if k.reviews > 0
                                else " · not quizzed yet"}</div>
                    </div>
                    <div className="mastery-bar">
                        <div
                            style={{"width": pct(k.mastery), "background": mastery_color(k.mastery, k.reviews)}}
                        />
                    </div>
                    <span className="small" style={{"textAlign": "right"}}>{pct(k.mastery)}</span>
                </div>
                for k in d.concepts
            ]}
        </div>
    </div>;
}

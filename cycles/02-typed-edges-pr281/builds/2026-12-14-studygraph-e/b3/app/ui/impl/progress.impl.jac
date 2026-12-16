impl short_day(day: str) -> str {
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    if len(day) < 10 {
        return day;
    }
    return months[int(day[5:7]) - 1] + " " + str(int(day[8:10]));
}

impl nice_top(n: int) -> int {
    for t in [4, 8, 12, 20, 40, 60, 100, 200, 400] {
        if n <= t {
            return t;
        }
    }
    return n;
}

impl ActivityChart(days: list[DayStat]) -> JsxElement {
    has hover: int = -1;
    has table: bool = False;

    narrow = window.innerWidth < 700;
    shown = days[-14:] if narrow else days;
    w = 380 if narrow else 900;
    h = 202;
    left = 34;
    right = 8;
    top = 12;
    base = 160;
    strip = 186;
    most = max([d.answers for d in shown] + [1]);
    ymax = nice_top(most);
    step = (w - left - right) / len(shown);
    bw = max(4.0, step - 4.0);
    ticks = [0, ymax // 2, ymax];
    tip = shown[hover] if 0 <= hover and hover < len(shown) else None;
    tip_x = (left + step * hover + step / 2) / w * 100 if tip is not None else 0;
    return <div className="chart" style={{"position": "relative"}}>
        <svg
            viewBox={"0 0 " + str(w) + " " + str(h)}
            role="img"
            aria-label={"Questions answered per day over the last " + str(len(shown)) + " days"}
            onMouseLeave={lambda { hover = -1; }}
        >
            {[
                <g key={"t" + str(t)}>
                    <line
                        className="gridline"
                        x1={left}
                        x2={w - right}
                        y1={base - (base - top) * t / ymax}
                        y2={base - (base - top) * t / ymax}
                    />
                    <text
                        className="axis"
                        x={left - 6}
                        y={base - (base - top) * t / ymax + 3}
                        textAnchor="end"
                    >{str(t)}</text>
                </g>
                for t in ticks
            ]}
            {[
                <g key={d.day}>
                    {<rect
                        className="barq"
                        x={left + step * i + (step - bw) / 2}
                        y={base - (base - top) * d.answers / ymax}
                        width={bw}
                        height={(base - top) * d.answers / ymax + 4}
                        rx={3}
                        style={{"opacity": "1" if hover == -1 or hover == i else "0.45"}}
                    />
                        if d.answers > 0
                        else None}
                    <rect
                        x={left + step * (i + 0.5) - 6}
                        y={strip - 6}
                        width={12}
                        height={12}
                        rx={3}
                        style={{"fill": "var(--strong)" if d.active else "var(--surface-2)"}}
                    />
                    <rect
                        x={left + step * i}
                        y={top}
                        width={step}
                        height={strip + 8 - top}
                        style={{"fill": "transparent"}}
                        onMouseEnter={lambda { hover = i; }}
                    />
                </g>
                for (i, d) in enumerate(shown)
            ]}
            <line
                x1={left}
                x2={w - right}
                y1={base + 0.5}
                y2={base + 0.5}
                style={{"stroke": "var(--muted)", "strokeWidth": "1"}}
            />
            <rect
                x={left}
                y={base + 1}
                width={w - left}
                height={6}
                style={{"fill": "var(--surface)"}}
            />
            {[
                <text
                    key={"x" + d.day}
                    className="axis"
                    x={left + step * (i + 0.5)}
                    y={base + 14}
                    textAnchor="middle"
                >{short_day(d.day)}</text>
                for (i, d) in enumerate(shown)
                if i % (4 if narrow else 7) == 1 or i == len(shown) - 1
            ]}
            <text className="axis" x={left - 6} y={strip + 3} textAnchor="end">study</text>
        </svg>
        {<div
            className="chart-tip"
            style={{"left": str(tip_x) + "%", "transform": "translateX(-100%)" if tip_x > 75 else ("translateX(0)" if tip_x < 25 else "translateX(-50%)")}}
        >
            <b>{short_day(tip.day)}</b>
            <div>{str(tip.answers) + " questions answered"}</div>
            <div>{str(tip.quizzes) + " quizzes finished"}</div>
            {<div>{"Average score " + pct(tip.score)}</div> if tip.answers > 0 else None}
            <div className="muted">{"Studied this day" if tip.active else "No study this day"}</div>
        </div>
            if tip is not None
            else None}
        <div className="row small muted" style={{"marginTop": "0.3rem"}}>
            <span><span
                    className="key-swatch"
                    style={{"background": "var(--accent)"}}
                ></span>Questions answered</span>
            <span><span
                    className="key-swatch"
                    style={{"background": "var(--strong)"}}
                ></span>Days you studied</span>
            <span className="spacer"></span>
            <button className="btn small ghost" onClick={lambda { table = not table; }}>
                {"Hide table" if table else "Show as table"}
            </button>
        </div>
        {<div className="table-wrap">
            <table className="data">
                <thead>
                    <tr>
                        <th>Day</th>
                        <th>Questions</th>
                        <th>Quizzes</th>
                        <th>Avg score</th>
                        <th>Studied</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={"r" + d.day}>
                            <td>{short_day(d.day)}</td>
                            <td>{str(d.answers)}</td>
                            <td>{str(d.quizzes)}</td>
                            <td>{pct(d.score) if d.answers > 0 else "–"}</td>
                            <td>{"Yes" if d.active else "–"}</td>
                        </tr>
                        for d in reversed(days)
                        if d.answers > 0 or d.active or d.quizzes > 0
                    ]}
                </tbody>
            </table>
        </div>
            if table
            else None}
    </div>;
}

impl ProgressTab(course_id: str) -> JsxElement {
    has view: ProgressView | None = None;
    has error: str = "";
    has writing: bool = False;
    has sum_error: str = "";
    has show_all: bool = False;

    async def summarize {
        writing = True;
        sum_error = "";
        try {
            r: SummaryResult = await write_summary(course_id);
            if r.ok and r.summary is not None and view is not None {
                v = view;
                view = ProgressView(
                    course_mastery=v.course_mastery,
                    concepts=v.concepts,
                    courses=v.courses,
                    streak=v.streak,
                    best_streak=v.best_streak,
                    days=v.days,
                    quizzes_total=v.quizzes_total,
                    quizzes_week=v.quizzes_week,
                    fresh=v.fresh,
                    weak=v.weak,
                    learning=v.learning,
                    strong=v.strong,
                    summary=r.summary,
                );
            } else {
                sum_error = r.error;
            }
        } except RemoteError as ex {
            sum_error = ex.detail;
        }
        writing = False;
    }

    async def load {
        error = "";
        try {
            v: ProgressView = await progress(course_id);
            view = v;
            stale = v.summary is None or v.summary.made[:10] < local_day(-7);
            if stale and len(v.concepts) > 0 {
                await summarize();
            }
        } except RemoteError as ex {
            error = ex.detail;
        }
    }

    async can with [course_id] entry {
        view = None;
        sum_error = "";
        show_all = False;
        await load();
    }

    if error != "" {
        return <ErrorBox message={error} onRetry={load} title="Couldn't load your progress" />;
    }
    if view is None {
        return <Spinner label="Adding up your progress…" />;
    }
    v = view;
    if len(v.concepts) == 0 {
        return <EmptyState
            icon="📈"
            title="Nothing to track yet"
            text="Upload notes and take a quiz: your mastery, streak and weekly summary will show up here."
        >
            <Link className="btn primary" to={"/course/" + course_id + "/notes"}>Upload notes</Link>
        </EmptyState>;
    }
    shown = v.concepts if show_all else v.concepts[:12];
    s = v.summary;
    return <div className="stack">
        <div className="stats">
            <div className="card stat">
                <div className="num">{pct(v.course_mastery)}</div>
                <div className="lbl">Course mastery</div>
            </div>
            <div className="card stat">
                <div className="num">{"🔥 " + str(v.streak)}</div>
                <div className="lbl">{"Day streak · best " + str(v.best_streak)}</div>
            </div>
            <div className="card stat">
                <div className="num">{str(v.quizzes_week)}</div>
                <div className="lbl">
                    {"Quizzes this week · " + str(v.quizzes_total) + " in all"}
                </div>
            </div>
            <div className="card stat">
                <div className="num" style={{"fontSize": "1.1rem", "paddingTop": "0.35rem"}}>
                    <span style={{"color": "var(--strong)"}}>{str(v.strong)}</span>
                    {" · "}
                    <span style={{"color": "var(--learning)"}}>{str(v.learning)}</span>
                    {" · "}
                    <span style={{"color": "var(--weak)"}}>{str(v.weak)}</span>
                    {" · "}
                    <span className="muted">{str(v.fresh)}</span>
                </div>
                <div className="lbl">Strong · learning · weak · new</div>
            </div>
        </div>
        <div className="card summary">
            <div className="row">
                <h3 style={{"margin": "0"}}>✨ Weekly summary</h3>
                <span className="spacer"></span>
                {<span className="muted small">{"Written " + nice_date(s.made)}</span>
                    if s is not None and not writing
                    else None}
                <button className="btn small" onClick={summarize} disabled={writing}>
                    {"Writing…" if writing else ("Refresh" if s is not None else "Write summary")}
                </button>
            </div>
            {<Spinner label="The AI is looking over your week…" /> if writing else None}
            {<ErrorBox message={sum_error} onRetry={summarize} title="Couldn't write the summary" />
                if sum_error != "" and not writing
                else None}
            {<div>
                <p>{s.overview}</p>
                <div className="summary-cols">
                    <div>
                        <h4>💪 Strong areas</h4>
                        <ul>{[<li key={x}>{x}</li> for x in s.strong]}</ul>
                        {<p className="muted small">None yet.</p> if len(s.strong) == 0 else None}
                    </div>
                    <div>
                        <h4>🎯 Weak areas</h4>
                        <ul>{[<li key={x}>{x}</li> for x in s.weak]}</ul>
                        {<p className="muted small">None found.</p> if len(s.weak) == 0 else None}
                    </div>
                    <div>
                        <h4>📚 Study next</h4>
                        <ol>{[<li key={x}>{x}</li> for x in s.next_steps]}</ol>
                    </div>
                </div>
            </div>
                if s is not None and not writing
                else None}
        </div>
        <div className="card">
            <h3>Questions answered per day</h3>
            <ActivityChart days={v.days} />
        </div>
        <div className="grid-2">
            <div className="card">
                <div className="row">
                    <h3 style={{"margin": "0"}}>Mastery by concept</h3>
                    <span className="spacer"></span>
                    <span className="muted small">weakest first</span>
                </div>
                <ul className="mastery-list">
                    {[
                        <li key={k.id}>
                            <span>{k.name}</span>
                            <span className="row" style={{"gap": "0.5rem"}}>
                                <span className="bar" style={{"flex": "1"}}>
                                    <div
                                        style={{"width": pct(k.mastery), "background": level_color(mastery_level(k.mastery, k.reviews))}}
                                    ></div>
                                </span>
                                <span className="small muted" style={{"minWidth": "88px"}}>
                                    {level_label(mastery_level(k.mastery, k.reviews))}
                                </span>
                            </span>
                            <span className="small" style={{"textAlign": "right"}}>
                                {pct(k.mastery) if k.reviews > 0 else "–"}
                            </span>
                        </li>
                        for k in shown
                    ]}
                </ul>
                {<button className="btn small ghost" onClick={lambda { show_all = not show_all; }}>
                    {"Show fewer" if show_all else "Show all " + str(len(v.concepts)) + " concepts"}
                </button>
                    if len(v.concepts) > 12
                    else None}
            </div>
            <div className="card">
                <h3>Mastery by course</h3>
                <ul className="mastery-list">
                    {[
                        <li key={c.id}>
                            <Link to={"/course/" + c.id + "/progress"}>{c.name}</Link>
                            <span className="bar">
                                <div style={{"width": pct(c.mastery)}}></div>
                            </span>
                            <span className="small" style={{"textAlign": "right"}}>
                                {pct(c.mastery)}
                            </span>
                        </li>
                        for c in v.courses
                    ]}
                </ul>
                <p className="muted small">
                    {"Each course's mastery is the average over its concepts. "
                        + str(len([k for k in v.concepts if k.due != "" and k.due <= local_day(0)]))
                        + " concepts in this course are due for review."}
                </p>
                <Link
                    className="btn small"
                    to={"/course/" + course_id + "/quiz"}
                >Start a quiz</Link>
            </div>
        </div>
    </div>;
}

impl local_day(offset: int) -> str {
    d = new(Date);
    d.setDate(d.getDate() + offset);
    m = d.getMonth() + 1;
    dd = d.getDate();
    return str(d.getFullYear())
        + "-"
        + ("0" if m < 10 else "")
        + str(m)
        + "-"
        + ("0" if dd < 10 else "")
        + str(dd);
}

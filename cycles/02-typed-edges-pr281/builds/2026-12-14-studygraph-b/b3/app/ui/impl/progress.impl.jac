impl day_label(day: str, long: bool) -> str {
    when = new(Date, day + "T12:00:00");
    if long {
        shown: str = when.toLocaleDateString(
            [], {"weekday": "short", "month": "short", "day": "numeric"}
        );
        return shown;
    }
    short: str = when.toLocaleDateString([], {"month": "short", "day": "numeric"});
    return short;
}

impl bar_path(x: float, y: float, w: float, h: float) -> str {
    r = min(4.0, w / 2.0, h);
    base = y + h;
    return "M"
        + str(x)
        + " "
        + str(base)
        + " L"
        + str(x)
        + " "
        + str(y + r)
        + " Q"
        + str(x)
        + " "
        + str(y)
        + " "
        + str(x + r)
        + " "
        + str(y)
        + " L"
        + str(x + w - r)
        + " "
        + str(y)
        + " Q"
        + str(x + w)
        + " "
        + str(y)
        + " "
        + str(x + w)
        + " "
        + str(y + r)
        + " L"
        + str(x + w)
        + " "
        + str(base)
        + " Z";
}

impl QuizChart(days: list[DayCount]) -> JsxElement {
    has hover: int = -1;
    has as_table: bool = False;

    top = max(1, max([d.quizzes for d in days] + [0]));
    if top > 4 and top % 2 == 1 {
        top += 1;
    }
    ticks = [0, top] if top <= 2 else [0, int(top / 2), top];
    if top <= 4 and top > 2 {
        ticks = [i for i in range(top + 1)];
    }
    inner_w = CHART_W - PAD_L - PAD_R;
    inner_h = CHART_H - PAD_T - PAD_B;
    slot = inner_w / max(1, len(days));
    bar_w = min(26.0, slot * 0.62);

    def y_of(v: float) -> float {
        return PAD_T + inner_h - inner_h * v / top;
    }

    total = sum([d.quizzes for d in days]);
    picked: DayCount | None = days[hover] if hover >= 0 and hover < len(days) else None;
    tip_left = (PAD_L + slot * hover + slot / 2.0) / CHART_W * 100.0;
    tip: JsxElement | None = None;
    if picked is not None {
        tip = <div
            className="chart-tip"
            style={{"left": str(min(86.0, max(14.0, tip_left))) + "%"}}
        >
            <div className="tip-h">{day_label(picked.day, True)}</div>
            <div>
                <strong>{picked.quizzes}</strong>
                {" quiz" if picked.quizzes == 1 else " quizzes"}
            </div>
            {<div>Average score <strong>{str(int(round(picked.average * 100)))}%</strong></div>
                if picked.quizzes > 0
                else <div className="muted">
                    {"Studied, no quiz finished" if picked.active else "No study"}
                </div>}
        </div>;
    }
    bars = [];
    for (i, d) in enumerate(days) {
        cx = PAD_L + slot * i + slot / 2.0;
        h = inner_h * d.quizzes / top;
        if d.quizzes > 0 {
            bars.append(
                <path
                    key={"b" + str(i)}
                    className={"bar-q" + (" dim" if hover >= 0 and hover != i else "")}
                    d={bar_path(cx - bar_w / 2.0, PAD_T + inner_h - h, bar_w, h)}
                />,
            );
        }
        if d.active {
            bars.append(
                <circle
                    key={"a" + str(i)}
                    className="dot-active"
                    cx={cx}
                    cy={PAD_T + inner_h + 7.0}
                    r="2.5"
                />,
            );
        }
        if i % 2 == 1 or len(days) <= 7 {
            bars.append(
                <text key={"x" + str(i)} x={cx} y={CHART_H - 6.0} textAnchor="middle">
                    {day_label(d.day, False)}
                </text>,
            );
        }
        bars.append(
            <rect
                key={"h" + str(i)}
                className="hit"
                x={PAD_L + slot * i}
                y={PAD_T}
                width={slot}
                height={inner_h + 12.0}
                onMouseEnter={lambda { hover = i; }}
                onClick={lambda { hover = i; }}
            />,
        );
    }
    grid = [];
    for t in ticks {
        grid.append(
            <line
                key={"g" + str(t)}
                className={"axis" if t == 0 else "grid"}
                x1={PAD_L}
                x2={CHART_W - PAD_R}
                y1={y_of(t)}
                y2={y_of(t)}
            />,
        );
        grid.append(
            <text key={"t" + str(t)} x={PAD_L - 8.0} y={y_of(t) + 4.0} textAnchor="end">
                {str(t)}
            </text>,
        );
    }
    rows = [
        <tr key={d.day}>
            <td>{day_label(d.day, True)}</td>
            <td>{str(d.quizzes)}</td>
            <td>{(str(int(round(d.average * 100))) + "%") if d.quizzes > 0 else "–"}</td>
            <td>{"Yes" if d.active else "–"}</td>
        </tr>
        for d in reversed(days)
    ];
    return <div className="card">
        <div className="card-head">
            <div>
                <h3>Quizzes over the last 14 days</h3>
                <div className="muted small">
                    {str(total)
                        + (" quiz" if total == 1 else " quizzes")
                        + " finished · dots mark days you studied"}
                </div>
            </div>
            <button className="btn ghost sm" onClick={lambda { as_table = not as_table; }}>
                {"Show chart" if as_table else "Show table"}
            </button>
        </div>
        {<table className="simple">
            <thead>
                <tr><th>Day</th><th>Quizzes</th><th>Average score</th><th>Studied</th></tr>
            </thead>
            <tbody>{rows}</tbody>
        </table>
            if as_table
            else <div className="chart" onMouseLeave={lambda { hover = -1; }}>
                <svg
                    viewBox={"0 0 " + str(CHART_W) + " " + str(CHART_H)}
                    role="img"
                    aria-label="Quizzes finished per day over the last 14 days"
                >{grid}{bars}</svg>
                {tip}
            </div>}
    </div>;
}

impl SummaryCard(courseId: str, initial: SummaryInfo | None) -> JsxElement {
    has summary: SummaryInfo | None = None;
    has busy: bool = False;
    has error: str = "";

    can with [courseId] entry {
        summary = initial;
        busy = False;
        error = "";
    }

    async def make {
        busy = True;
        error = "";
        try {
            got: SummaryResult = await weekly_summary(courseId);
            if got.summary is not None {
                summary = got.summary;
            } else {
                error = got.error or "The AI could not write a summary.";
            }
        } except RemoteError as err {
            error = error_text(err);
        }
        busy = False;
    }

    def column(title: str, icon: str, items: list[str], empty: str) -> JsxElement {
        return <div>
            <h4>{icon} {title}</h4>
            {<ul className="summary-list">
                {[<li key={str(i)}>{t}</li> for (i, t) in enumerate(items)]}
            </ul>
                if items
                else <div className="muted small">{empty}</div>}
        </div>;
    }

    body: JsxElement | None = None;
    if busy {
        body = <Spinner label="Reading your progress and writing a summary…" />;
    } elif error != "" {
        body = <ErrorBox
            title="Could not write the summary"
            message={error}
            onRetry={lambda { asyncio.create_task(make()); }}
        />;
    } elif summary is None {
        body = <div className="summary-empty">
            <p className="muted">
                Get an AI summary of your week: your strong areas, your weak areas and what to study next.
            </p>
            <button className="btn primary" onClick={lambda { asyncio.create_task(make()); }}>
                ✨ Write my weekly summary
            </button>
        </div>;
    } else {
        body = <div>
            <p className="summary-headline">{summary.headline}</p>
            <div className="summary-cols">
                {column("Strong areas", "💪", summary.strong, "Nothing strong yet: keep quizzing.")}
                {column("Weak areas", "🧩", summary.weak, "No weak areas. Nice work!")}
                {column("Study next", "🎯", summary.next_steps, "You're all caught up.")}
            </div>
        </div>;
    }
    return <div className="card">
        <div className="card-head">
            <div>
                <h3>Weekly summary</h3>
                {<div className="muted small">{"Written " + ago(summary.made)}</div>
                    if summary is not None and not busy
                    else None}
            </div>
            {<button
                className="btn ghost sm"
                onClick={lambda { asyncio.create_task(make()); }}
            >↻ Refresh</button>
                if summary is not None and not busy
                else None}
        </div>
        {body}
    </div>;
}

impl ProgressTab(courseId: str) -> JsxElement {
    has info: ProgressInfo | None = None;
    has error: str = "";
    has loading: bool = True;
    has filter: str = "all";
    has show_all: bool = False;

    async def load {
        loading = True;
        error = "";
        try {
            got: ProgressInfo = await progress(courseId);
            info = got;
        } except RemoteError as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [courseId] entry {
        info = None;
        filter = "all";
        show_all = False;
        await load();
    }

    if loading and info is None {
        return <Spinner label="Loading your progress…" center={True} />;
    }
    if info is None {
        return <ErrorBox
            title="Could not load your progress"
            message={error}
            onRetry={lambda { asyncio.create_task(load()); }}
        />;
    }
    p: ProgressInfo = info;
    n = len(p.concepts);
    if n == 0 {
        return <Empty
            icon="📈"
            title="No progress yet"
            text="Upload notes in the Notes tab, then take a quiz. Your mastery, streak and quiz history will show up here."
        >
            <button
                className="btn primary"
                onClick={lambda { navigate("/course/" + courseId + "/notes"); }}
            >Go to Notes</button>
        </Empty>;
    }
    recent = sum([d.quizzes for d in p.days]);
    shown = [c for c in p.concepts if filter == "all" or c.level == filter];
    visible = shown if show_all else shown[:12];
    concept_rows = [
        <div className="concept-row" key={c.id}>
            <span className="nm" title={c.definition}><span
                    className={"dot " + c.level}
                /> {c.name}</span>
            <MasteryBar value={c.mastery} />
            <span className="small muted">{pct(c.mastery)}</span>
        </div>
        for c in visible
    ];
    filters = [
        <button
            key={f}
            className={"chip" + (" on" if filter == f else "")}
            onClick={lambda {
                filter = f;
                show_all = False;
            }}
        >{label}</button>
        for (f, label) in [
            ("all", "All " + str(n)),
            ("weak", "Weak " + str(p.weak)),
            ("learning", "Learning " + str(p.learning)),
            ("strong", "Strong " + str(p.strong)),
        ]
    ];
    course_rows = [
        <tr
            key={c.id}
            className={"clickable" + (" current" if c.id == courseId else "")}
            onClick={lambda { navigate("/course/" + c.id + "/progress"); }}
        >
            <td>{c.name}</td>
            <td>{str(c.concepts)}</td>
            <td className="bar-cell"><MasteryBar value={c.mastery} /></td>
            <td>{pct(c.mastery)}</td>
        </tr>
        for c in p.courses
    ];
    return <div className="progress-page">
        <div className="kpis">
            <div className="card kpi">
                <div className="lbl">Course mastery</div>
                <div className="num">{pct(p.course.mastery)}</div>
                <div className="stacked" title="Weak, learning and strong concepts">
                    {<span style={{"flex": str(p.weak), "background": "var(--weak)"}} />
                        if p.weak > 0
                        else None}
                    {<span style={{"flex": str(p.learning), "background": "var(--learning)"}} />
                        if p.learning > 0
                        else None}
                    {<span style={{"flex": str(p.strong), "background": "var(--strong)"}} />
                        if p.strong > 0
                        else None}
                </div>
            </div>
            <div className="card kpi">
                <div className="lbl">Study streak</div>
                <div className="num">
                    {"🔥 " if p.streak > 0 else ""}
                    {str(p.streak)}
                    {" day" if p.streak == 1 else " days"}
                </div>
                <div className="sub">
                    {"Keep it going!" if p.streak > 0 else "Take a quiz today to start one."}
                </div>
            </div>
            <div className="card kpi">
                <div className="lbl">Quizzes finished</div>
                <div className="num">{str(p.quizzes_total)}</div>
                <div className="sub">{str(recent) + " in the last 14 days"}</div>
            </div>
            <div className="card kpi">
                <div className="lbl">Concepts</div>
                <div className="num">{str(n)}</div>
                <div className="sub">
                    {str(p.strong)
                        + " strong · "
                        + str(p.learning)
                        + " learning · "
                        + str(p.weak)
                        + " weak"}
                </div>
            </div>
        </div>
        <SummaryCard courseId={courseId} initial={p.summary} />
        <QuizChart days={p.days} />
        <div className="grid-2">
            <div className="card">
                <div className="card-head">
                    <h3>Mastery by concept</h3>
                    <span className="muted small">Weakest first</span>
                </div>
                <div className="chips">{filters}</div>
                {concept_rows
                    if visible
                    else <div className="muted small">No concepts at this level.</div>}
                {<button className="btn ghost sm" onClick={lambda { show_all = True; }}>
                    {"Show all " + str(len(shown))}
                </button>
                    if not show_all and len(shown) > 12
                    else None}
            </div>
            <div className="card">
                <div className="card-head">
                    <h3>All your courses</h3>
                    <button
                        className="btn ghost sm"
                        onClick={lambda { asyncio.create_task(load()); }}
                    >↻ Refresh</button>
                </div>
                <table className="simple">
                    <thead><tr><th>Course</th><th>Concepts</th><th>Mastery</th><th /></tr></thead>
                    <tbody>{course_rows}</tbody>
                </table>
            </div>
        </div>
    </div>;
}

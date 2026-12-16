impl ProgressTab(course: str) -> JsxElement {
    has data: ProgressView | None = None;
    has error: str = "";

    async def load {
        error = "";
        try {
            data = await progress_of(course, tz());
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with [course] entry {
        await load();
    }

    if data is None {
        return <Problem text={error} again={load} />
            if error != ""
            else <Spinner label="Adding up your progress" />;
    }
    if len(data.concepts) == 0 {
        return <Empty
            title="Progress starts with your first note"
            text="Once StudyGraph has concepts to quiz you on, your mastery, streak and quizzes show up here."
        ><Link className="btn primary" to={f"/course/{course}/notes"}>Go to notes</Link></Empty>;
    }
    strong = len([k for k in data.concepts if k.band == Band.STRONG]);
    return <div className="stack">
        <dl className="figures card pad">
            <div>
                <dt>Course mastery</dt>
                <dd>{percent(data.mastery)}</dd>
                <p className="hint">{f"{strong} of {len(data.concepts)} concepts strong"}</p>
            </div>
            <div>
                <dt>Study streak</dt>
                <dd>{f"{data.streak} {'day' if data.streak == 1 else 'days'}"}</dd>
                <p className="hint">
                    {"You studied today"
                        if data.studied_today
                        else (
                            "Take a quiz today to keep it"
                                if data.streak > 0
                                else "Take a quiz to start one"
                        )}
                </p>
            </div>
            <div>
                <dt>Quizzes finished</dt>
                <dd>{data.quizzes}</dd>
                <p className="hint">in this course</p>
            </div>
        </dl>
        <Week course={course} first={data.summary} />
        <section className="card pad stack tight">
            <h2>Quizzes finished per day</h2>
            <p className="hint">Last 4 weeks, this course</p>
            <QuizChart days={data.days} />
        </section>
        <div className="halves">
            <section className="card pad stack tight">
                <h2>Mastery by concept</h2>
                <p className="hint">Weakest first</p>
                <ul className="meters">
                    {[
                        <Meter
                            key={k.id}
                            name={k.name}
                            mastery={k.mastery}
                            note={"new" if k.attempts == 0 else ""}
                        />
                        for k in data.concepts
                    ]}
                </ul>
            </section>
            <section className="card pad stack tight">
                <h2>Mastery by course</h2>
                <p className="hint">The average over each course's concepts</p>
                <ul className="meters">
                    {[
                        <Meter
                            key={c.id}
                            name={c.name}
                            mastery={c.mastery}
                            note={"no concepts yet" if c.concepts == 0 else ""}
                        />
                        for c in data.courses
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}

impl Meter(name: str, mastery: float, note: str = "") -> JsxElement {
    band = band_of(mastery).name;
    return <li>
        <div className="row between">
            <span>{name}</span>
            <span className="hint">{note or f"{band.capitalize()}, {percent(mastery)}"}</span>
        </div>
        <div className="progress thin">
            <span className={"fill " + band} style={{"width": percent(mastery)}} />
        </div>
    </li>;
}

impl Week(course: str, first: SummaryView | None) -> JsxElement {
    has summary: SummaryView | None = first;
    has busy: bool = False;
    has error: str = "";

    async def write {
        busy = True;
        error = "";
        try {
            summary = await write_summary(course, tz());
        } except RemoteError as e {
            error = said(e);
        } finally {
            busy = False;
        }
    }

    return <section className="card pad stack">
        <div className="row between wrap">
            <div>
                <h2>Weekly summary</h2>
                {<p className="hint">{f"Written {day_text(summary.created)}"}</p>
                    if summary is not None
                    else None}
            </div>
            <button className="btn small" onClick={write} disabled={busy}>
                <Icon name="spark" />
                {"Writing…"
                    if busy
                    else ("Write my summary" if summary is None else "Write a new one")}
            </button>
        </div>
        {<Problem text={error} again={write} /> if error != "" else None}
        {<p
            className="hint"
        >Get a short read on what you know well, what needs work and what to study next.</p>
            if summary is None and error == ""
            else None}
        {<>
            <p className="overview">{summary.overview}</p>
            <div className="thirds">
                <Points
                    title="Strong areas"
                    points={summary.strong}
                    none="Nothing is strong yet. Keep quizzing."
                />
                <Points
                    title="Needs work"
                    points={summary.weak}
                    none="Nothing stands out as weak."
                />
                <Points title="Study next" points={summary.study_next} none="Take another quiz." />
            </div>
        </>
            if summary is not None
            else None}
    </section>;
}

impl Points(title: str, points: list[str], none: str) -> JsxElement {
    return <div className="stack tight">
        <h3>{title}</h3>
        {<ul className="bullets">{[<li key={n}>{p}</li> for (n, p) in enumerate(points)]}</ul>
            if len(points) > 0
            else <p className="hint">{none}</p>}
    </div>;
}

impl short_day(start: float) -> str {
    made: any = new(Date, start * 1000);
    return str(made.toLocaleDateString(None, {"month": "short", "day": "numeric"}));
}

impl QuizChart(days: list[DayView]) -> JsxElement {
    has on: int = -1;
    has table: bool = False;

    total = sum([d.quizzes for d in days]);
    most = max([d.quizzes for d in days]);
    top = max(2, most + most % 2);
    band = 600.0 / len(days);
    if total == 0 {
        return <p
            className="hint"
        >No quizzes finished in the last 4 weeks. Your next one shows up here.</p>;
    }
    return <div className="chart">
        <div className="plot">
            <svg
                viewBox="0 0 640 190"
                role="group"
                aria-label={f"Quizzes finished per day over the last {len(days)} days, {total} in all"}
            >
                {[
                    <g key={t}>
                        <line
                            className="grid"
                            x1="30"
                            x2="636"
                            y1={160 - 140 * t / top}
                            y2={160 - 140 * t / top}
                        />
                        <text className="tick" x="22" y={164 - 140 * t / top} textAnchor="end">
                            {t}
                        </text>
                    </g>
                    for t in [0, top // 2, top]
                ]}
                {[
                    <g
                        key={n}
                        className={"bar" + (" on" if on == n else "")}
                        tabIndex={0 if d.quizzes > 0 else -1}
                        role="img"
                        aria-label={f"{short_day(d.start)}: {d.quizzes} {'quiz' if d.quizzes == 1 else 'quizzes'}"}
                        onPointerEnter={lambda { on = n; }}
                        onPointerLeave={lambda { on = -1; }}
                        onFocus={lambda { on = n; }}
                        onBlur={lambda { on = -1; }}
                    >
                        <rect className="hit" x={34 + n * band} y="10" width={band} height="152" />
                        {<path
                            d={bar_path(34 + n * band + (band - 14) / 2, 140.0 * d.quizzes / top)}
                        />
                            if d.quizzes > 0
                            else None}
                    </g>
                    for (n, d) in enumerate(days)
                ]}
                {[
                    <text
                        key={n}
                        className="tick"
                        x={34 + (n + 0.5) * band}
                        y="182"
                        textAnchor={"end" if n == len(days) - 1 else "middle"}
                    >{short_day(days[n].start)}</text>
                    for n in [0, 7, 14, 21, 27]
                    if n < len(days)
                ]}
            </svg>
            {<div className="tip" style={{"left": f"{(34 + (on + 0.5) * band) / 6.4}%"}}>
                <strong>
                    {f"{days[on].quizzes} {'quiz' if days[on].quizzes == 1 else 'quizzes'}"}
                </strong>
                <span>
                    {short_day(days[on].start)
                        + (f", average {percent(days[on].score)}" if days[on].quizzes > 0 else "")}
                </span>
            </div>
                if on >= 0
                else None}
        </div>
        <button className="link" aria-expanded={table} onClick={lambda { table = not table; }}>
            {"Hide table" if table else "Show as table"}
        </button>
        {<table>
            <thead><tr><th>Day</th><th>Quizzes</th><th>Average score</th></tr></thead>
            <tbody>
                {[
                    <tr key={d.start}>
                        <td>{short_day(d.start)}</td>
                        <td>{d.quizzes}</td>
                        <td>{percent(d.score)}</td>
                    </tr>
                    for d in days
                    if d.quizzes > 0
                ]}
            </tbody>
        </table>
            if table
            else None}
    </div>;
}

impl bar_path(x: float, height: float) -> str {
    y = 160.0 - height;
    return f"M{x} 160V{y + 4}Q{x} {y} {x + 4} {y}H{x + 10}Q{x + 14} {y} {x + 14} {y + 4}V160Z";
}

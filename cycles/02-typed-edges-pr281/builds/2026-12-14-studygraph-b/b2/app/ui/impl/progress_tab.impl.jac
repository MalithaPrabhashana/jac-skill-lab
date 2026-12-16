impl QuizChart(days: list[DayStat]) -> JsxElement {
    has hover: int = -1;

    w = 470;
    h = 190;
    left = 28;
    top = 14;
    plot_h = 120;
    most = max([1] + [d.quizzes for d in days]);
    step = (w - left - 8) / len(days);
    bar_w = min(20, step - 8);
    ticks = list(range(0, most + 1)) if most <= 4 else [0, round(most / 2), most];
    tip = "";
    if hover >= 0 and hover < len(days) {
        d = days[hover];
        tip = d.label + ": " + str(d.quizzes) + (" quiz" if d.quizzes == 1 else " quizzes");
        if d.quizzes > 0 {
            tip = tip + ", average score " + pct(d.score);
        }
        tip = tip + (" · studied" if d.active else " · no study");
    }
    return <div className="chart">
        <svg
            viewBox={f"0 0 {w} {h}"}
            role="img"
            aria-label="Quizzes taken per day over the last two weeks"
        >
            {[
                <g key={"t" + str(t)}>
                    <line
                        x1={left}
                        x2={w - 4}
                        y1={top + plot_h - plot_h * t / most}
                        y2={top + plot_h - plot_h * t / most}
                        className="grid-line"
                    />
                    <text x={left - 8} y={top + plot_h - plot_h * t / most + 3} textAnchor="end">
                        {str(t)}
                    </text>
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
                        x={left + i * step}
                        y={top}
                        width={step}
                        height={plot_h + 52}
                        fill="transparent"
                    />
                    {d.quizzes > 0
                        and <path
                            className={"bar" + (" on" if hover == i else "")}
                            d={bar_path(left + i * step + (step - bar_w) / 2, top + plot_h - plot_h * d.quizzes / most, bar_w, plot_h * d.quizzes / most)}
                        />}
                    <rect
                        x={left + i * step + (step - 10) / 2}
                        y={top + plot_h + 12}
                        width={10}
                        height={10}
                        rx={3}
                        className={"study-dot" + (" on" if d.active else "")}
                    />
                    {(i % 2 == (len(days) - 1) % 2)
                        and <text
                            x={left + i * step + step / 2}
                            y={top + plot_h + 40}
                            textAnchor="middle"
                        >{d.label}</text>}
                </g>
                for (i, d) in enumerate(days)
            ]}
            <line x1={left} x2={w - 4} y1={top + plot_h} y2={top + plot_h} className="axis-line" />
        </svg>
        <div className="chart-foot">
            <span className="muted small">
                <span className="key-bar" />
                {" Quizzes finished   "}
                <span className="key-dot" />
                {" Day you studied"}
            </span>
            <span className="small chart-tip">
                {tip if tip != "" else "Hover a day for details"}
            </span>
        </div>
    </div>;
}

impl bar_path(x: float, y: float, bw: float, bh: float) -> str {
    r = min(4.0, bw / 2, bh);
    return f"M{x},{y + bh} L{x},{y + r} Q{x},{y} {x + r},{y} L{x + bw - r},{y} Q{x + bw},{y} "
        f"{x + bw},{y + r} L{x + bw},{y + bh} Z";
}

impl ProgressTab(courseId: str) -> JsxElement {
    has info: ProgressView | None = None;
    has loadError: str = "";
    has digest: DigestView | None = None;
    has writing: bool = False;
    has digestError: str = "";
    has showAll: bool = False;

    async def summarise {
        writing = True;
        digestError = "";
        try {
            got: DigestView = await write_summary(courseId);
            digest = got;
        } except RemoteError as err {
            digestError = err.detail;
        }
        writing = False;
    }

    async def load {
        loadError = "";
        try {
            got: ProgressView = await course_progress(courseId);
            info = got;
            saved: DigestView | None = await saved_summary(courseId);
            digest = saved;
            if saved is None and len(got.concepts) > 0 {
                await summarise();
            }
        } except RemoteError as err {
            loadError = err.detail;
        }
    }

    can with [courseId] entry {
        info = None;
        digest = None;
        digestError = "";
        asyncio.create_task(load());
    }

    if loadError != "" {
        return <ErrorBox
            title="Could not load your progress"
            message={loadError}
            onRetry={lambda { asyncio.create_task(load()); }}
        />;
    }
    if info is None {
        return <div className="card"><Spinner label="Loading your progress…" /></div>;
    }
    p = info;
    if len(p.concepts) == 0 {
        return <EmptyState
            icon="📈"
            title="No progress to show yet"
            text="Upload your first notes to get started. Once StudyGraph has found the concepts, take a quiz and your mastery shows up here."
        >
            <Link className="btn primary" to={"/course/" + courseId + "/notes"}>Go to Notes</Link>
        </EmptyState>;
    }
    total = len(p.concepts);
    shown = p.concepts if showAll else p.concepts[:12];

    return <div className="progress-page">
        <div className="grid cols-4">
            <div className="card stat">
                <span className="lbl">Course mastery</span>
                <span className="num">{pct(p.mastery)}</span>
                <div className="progress-bar"><span style={{"width": pct(p.mastery)}} /></div>
            </div>
            <div className="card stat">
                <span className="lbl">Study streak</span>
                <span className="num">
                    {"🔥 " + str(p.streak) + (" day" if p.streak == 1 else " days")}
                </span>
                <span className="muted small">
                    {"Best "
                        + str(p.best_streak)
                        + " · "
                        + str(p.active_days)
                        + " study days in all"}
                </span>
            </div>
            <div className="card stat">
                <span className="lbl">Quizzes taken</span>
                <span className="num">{str(p.quizzes)}</span>
                <span className="muted small">
                    {str(p.week_quizzes)
                        + " this week"
                        + (" · average " + pct(p.avg_score) if p.quizzes > 0 else "")}
                </span>
            </div>
            <div className="card stat">
                <span className="lbl">Concepts</span>
                <span className="num">{str(total)}</span>
                <div className="mix-bar" aria-hidden="true">
                    {[
                        <span key={k} className={k} style={{"flex": n}} />
                        for (k, n) in [
                            ("strong", p.strong),
                            ("learning", p.learning),
                            ("weak", p.weak),
                            ("unseen", p.unseen),
                        ]
                        if n > 0
                    ]}
                </div>
                <span className="muted small">
                    {f"{p.strong} strong · {p.learning} learning · {p.weak} weak · {p.unseen} new"}
                </span>
            </div>
        </div>
        <div className="grid cols-2" style={{"marginTop": "1rem", "alignItems": "start"}}>
            <div className="card">
                <h3>Quizzes over the last two weeks</h3>
                <QuizChart days={p.days} />
            </div>
            <div className="card summary">
                <div className="row">
                    <h3 style={{"margin": 0}}>Your weekly summary</h3>
                    <span className="spacer" />
                    {digest is not None
                        and not writing
                        and <button
                            className="btn ghost small"
                            onClick={lambda { asyncio.create_task(summarise()); }}
                        >↻ Refresh</button>}
                </div>
                {writing and <Spinner label="The AI is writing your weekly summary…" />}
                {not writing
                    and digestError != ""
                    and <ErrorBox
                        title="Could not write the summary"
                        message={digestError}
                        onRetry={lambda { asyncio.create_task(summarise()); }}
                    />}
                {not writing
                    and digest is not None
                    and <div>
                        <p className="muted small">{"Written " + when(digest.written)}</p>
                        <p>{digest.overview}</p>
                        {len(digest.strong) > 0 and <h4>💪 Strong areas</h4>}
                        {len(digest.strong) > 0
                            and <div className="row">
                                {[
                                    <span key={s} className="pill ok">{s}</span>
                                    for s in digest.strong
                                ]}
                            </div>}
                        {len(digest.weak) > 0 and <h4>🎯 Needs work</h4>}
                        {len(digest.weak) > 0
                            and <div className="row">
                                {[
                                    <span key={s} className="pill bad">{s}</span>
                                    for s in digest.weak
                                ]}
                            </div>}
                        {len(digest.next_steps) > 0 and <h4>📚 What to study next</h4>}
                        <ul>{[<li key={s}>{s}</li> for s in digest.next_steps]}</ul>
                    </div>}
                {not writing
                    and digest is None
                    and digestError == ""
                    and <button
                        className="btn primary"
                        onClick={lambda { asyncio.create_task(summarise()); }}
                    >Write my weekly summary</button>}
            </div>
        </div>
        <div className="grid cols-2" style={{"marginTop": "1rem", "alignItems": "start"}}>
            <div className="card">
                <div className="row">
                    <h3 style={{"margin": 0}}>Mastery per concept</h3>
                    <span className="spacer" />
                    <span className="muted small">quizzed concepts first, weakest first</span>
                </div>
                {[
                    <div key={c.id} className="concept-row">
                        <span title={c.difficulty}>{c.name}</span>
                        <div className="progress-bar">
                            <span
                                style={{"width": pct(c.mastery) if c.reviews > 0 else "0%", "background": mastery_color(c.mastery, c.reviews)}}
                            />
                        </div>
                        <span className="small" title={mastery_label(c.mastery, c.reviews)}>
                            {pct(c.mastery) if c.reviews > 0 else "new"}
                        </span>
                    </div>
                    for c in shown
                ]}
                <div className="row" style={{"marginTop": "0.8rem"}}>
                    {total > 12
                        and <button
                            className="btn ghost small"
                            onClick={lambda { showAll = not showAll; }}
                        >{"Show fewer" if showAll else f"Show all {total}"}</button>}
                    <span className="spacer" />
                    <Link
                        className="btn small primary"
                        to={"/course/" + courseId + "/quiz"}
                    >Quiz my weak spots</Link>
                </div>
            </div>
            <div className="card">
                <h3>Mastery per course</h3>
                {[
                    <Link
                        key={c.id}
                        to={"/course/" + c.id + "/progress"}
                        className={"concept-row course-row" + (" current" if c.id == courseId else "")}
                    >
                        <span>{c.name}</span>
                        <div className="progress-bar">
                            <span style={{"width": pct(c.mastery)}} />
                        </div>
                        <span className="small">{pct(c.mastery)}</span>
                    </Link>
                    for c in p.courses
                ]}
                <p
                    className="muted small"
                >Mastery is the average over every concept in a course; concepts you have not been quizzed on count as 0%.</p>
            </div>
        </div>
    </div>;
}

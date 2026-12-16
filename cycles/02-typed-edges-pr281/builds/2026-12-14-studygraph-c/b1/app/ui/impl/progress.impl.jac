impl band_count(b: MasteryBands, band: str) -> int {
    if band == "strong" {
        return b.strong;
    }
    if band == "learning" {
        return b.learning;
    }
    if band == "weak" {
        return b.weak;
    }
    return b.fresh;
}

impl band_name(band: str) -> str {
    names = {"strong": "Strong", "learning": "Learning", "weak": "Weak", "new": "Not reviewed"};
    return names.get(band, band);
}

impl BandBar(bands: MasteryBands, total: int) -> JsxElement {
    if total == 0 {
        return <div className="bandbar empty">
            <span className="muted small">No concepts yet</span>
        </div>;
    }
    segs: list[any] = [];
    for band in BAND_ORDER {
        n = band_count(bands, band);
        if n > 0 {
            segs.append(
                <div
                    key={band}
                    className={"bandseg " + band}
                    style={{"flexGrow": n}}
                    title={f"{band_name(band)}: {n}"}
                ></div>,
            );
        }
    }
    return <div className="bandbar">{segs}</div>;
}

impl ActivityChart(days: list[DayActivity]) -> JsxElement {
    has hover: int = -1;
    has as_table: bool = False;

    top = 0;
    for d in days {
        top = max(top, d.questions + d.chats);
    }
    scale = max(4, top);
    if as_table {
        rows = [d for d in days if d.questions > 0 or d.chats > 0];
        return <div>
            <div className="chart-tools">
                <button
                    className="btn btn-ghost small"
                    onClick={lambda { as_table = False; }}
                >Show chart</button>
            </div>
            {<p className="muted">No activity in the last 30 days.</p>
                if len(rows) == 0
                else <table className="data-table">
                    <thead>
                        <tr>
                            <th>Day</th>
                            <th>Quiz questions</th>
                            <th>Avg score</th>
                            <th>Tutor questions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={d.day}>
                                <td>{d.label}</td>
                                <td>{d.questions}</td>
                                <td>{pct(d.score) if d.score >= 0.0 else "—"}</td>
                                <td>{d.chats}</td>
                            </tr>
                            for d in rows
                        ]}
                    </tbody>
                </table>}
        </div>;
    }
    cols: list[any] = [];
    for (i, d) in enumerate(days) {
        qh = (d.questions / scale) * 100.0;
        ch = (d.chats / scale) * 100.0;
        cols.append(
            <div
                key={d.day}
                className={"col" + (" hot" if hover == i else "")}
                onMouseEnter={lambda { hover = i; }}
                onMouseLeave={lambda { hover = -1; }}
            >
                <div className="stack">
                    {<div className="seg chat" style={{"height": f"{ch}%"}}></div>
                        if d.chats > 0
                        else None}
                    {<div className="seg quiz" style={{"height": f"{qh}%"}}></div>
                        if d.questions > 0
                        else None}
                </div>
            </div>,
        );
    }
    tip: any = None;
    if hover >= 0 and hover < len(days) {
        d = days[hover];
        left = (hover + 0.5) / len(days) * 100.0;
        tip = <div
            className={"chart-tip" + (" flip" if hover > 20 else "")}
            style={{"left": f"{left}%"}}
        >
            <strong>{d.label}</strong>
            <div><i className="key quiz"></i>{d.questions} quiz question{""
                    if d.questions == 1
                    else "s"}{(" · avg " + pct(d.score)) if d.score >= 0.0 else ""}</div>
            <div><i className="key chat"></i>{d.chats} tutor question{""
                    if d.chats == 1
                    else "s"}</div>
        </div>;
    }
    ticks: list[any] = [];
    for (i, d) in enumerate(days) {
        if i % 7 == 1 or i == len(days) - 1 {
            ticks.append(
                <span key={d.day} style={{"left": f"{(i + 0.5) / len(days) * 100.0}%"}}>
                    {"Today" if i == len(days) - 1 else d.label}
                </span>,
            );
        }
    }
    return <div>
        <div className="chart-tools">
            <div className="legend-inline">
                <span><i className="key quiz"></i>Quiz questions</span>
                <span><i className="key chat"></i>Tutor questions</span>
            </div>
            <button
                className="btn btn-ghost small"
                onClick={lambda { as_table = True; }}
            >Show as table</button>
        </div>
        <div className="activity">
            <div className="yaxis"><span>{scale}</span><span>{scale // 2}</span><span>0</span></div>
            <div className="plot">
                <div className="grid-line" style={{"top": "0%"}}></div>
                <div className="grid-line" style={{"top": "50%"}}></div>
                <div className="bars">{cols}</div>
                {tip}
                <div className="xaxis">{ticks}</div>
            </div>
        </div>
    </div>;
}

impl SummaryCard(
    course_id: str, summary: WeeklySummary | None, stale: bool, has_concepts: bool
) -> JsxElement {
    has current: WeeklySummary | None = None;
    has busy: bool = False;
    has error: str = "";

    async def make {
        busy = True;
        error = "";
        try {
            got: WeeklySummary = await weekly_summary(course_id, new(Date).getTimezoneOffset());
            if got.error != "" {
                error = got.error;
            } else {
                current = got;
            }
        } except RemoteError as err {
            error = error_text(err);
        }
        busy = False;
    }

    shown = current or summary;
    is_stale = stale and current is None;
    body: any = None;
    if busy {
        body = <Spinner label="Writing your weekly summary…" />;
    } elif shown is not None {
        body = <div className="summary">
            <p className="summary-overview">{shown.overview}</p>
            <div className="summary-cols">
                <div className="summary-col good">
                    <h4>💪 Strong areas</h4>
                    {<ul>{[<li key={x}>{x}</li> for x in shown.strong_areas]}</ul>
                        if len(shown.strong_areas) > 0
                        else <p className="muted small">Nothing strong yet — keep quizzing!</p>}
                </div>
                <div className="summary-col bad">
                    <h4>🎯 Needs work</h4>
                    {<ul>{[<li key={x}>{x}</li> for x in shown.weak_areas]}</ul>
                        if len(shown.weak_areas) > 0
                        else <p className="muted small">No weak spots found.</p>}
                </div>
            </div>
            <div className="summary-next">
                <h4>🧭 What to study next</h4>
                <ol>{[<li key={x}>{x}</li> for x in shown.next_steps]}</ol>
            </div>
        </div>;
    } elif not has_concepts {
        body = <p
            className="muted"
        >Upload and process notes first; then the AI can summarize your week.</p>;
    } else {
        body = <div className="summary-empty">
            <p
                className="muted"
            >Get an AI summary of your past week: what you're strong at, what needs work and what to study next.</p>
            <button className="btn btn-primary" onClick={make}>✦ Generate weekly summary</button>
        </div>;
    }
    return <div className="card summary-card">
        <div className="card-head">
            <h3>Weekly summary</h3>
            {<div className="row-gap">
                <span className="muted small">
                    {("Written " + when(shown.created))
                        + (" · over a week old" if is_stale else "")}
                </span>
                <button
                    className="btn btn-secondary small"
                    onClick={make}
                    disabled={busy}
                >↻ Refresh</button>
            </div>
                if shown is not None and not busy
                else None}
        </div>
        {<ErrorBox message={error} on_retry={make} /> if error != "" and not busy else None}
        {body}
    </div>;
}

impl ProgressTab(course_id: str) -> JsxElement {
    has data: ProgressView | None = None;
    has error: str = "";
    has loading: bool = True;
    has filter: str = "all";

    async def load {
        loading = True;
        error = "";
        try {
            data = await progress(course_id, new(Date).getTimezoneOffset());
        } except RemoteError as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [course_id] entry {
        await load();
    }

    if loading and data is None {
        return <section className="tab-panel"><Spinner label="Loading your progress…" /></section>;
    }
    if error != "" or data is None {
        return <section className="tab-panel">
            <ErrorBox message={error or "Could not load progress."} on_retry={load} />
        </section>;
    }
    p = data;
    total = len(p.concepts);
    if total == 0 {
        return <section className="tab-panel">
            <EmptyState
                icon="📈"
                title="No progress to show yet"
                text="Upload notes in the Notes tab, then take a quiz. Your mastery, streak and weekly summary will appear here."
            />
        </section>;
    }
    shown = [
        k
        for k in p.concepts
        if filter == "all" or mastery_band(k.mastery, k.reviews) == filter
    ];
    chips: list[any] = [];
    for f in ["all"] + BAND_ORDER {
        n = total if f == "all" else band_count(p.bands, f);
        chips.append(
            <button
                key={f}
                className={"filter-chip" + (" active" if filter == f else "")}
                onClick={lambda { filter = f; }}
            >{<i className={"dot " + f}></i> if f != "all" else None}{"All"
                    if f == "all"
                    else band_name(f)} <span className="muted">{n}</span></button>,
        );
    }
    reviewed = total - p.bands.fresh;

    return <section className="tab-panel progress-tab">
        <div className="tiles">
            <div className="tile">
                <span className="tile-label">Course mastery</span>
                <strong className="tile-value">{pct(p.course.mastery)}</strong>
                <span className="muted small">{reviewed} of {total} concepts reviewed</span>
            </div>
            <div className="tile">
                <span className="tile-label">Study streak</span>
                <strong className="tile-value">🔥 {p.streak} day{""
                        if p.streak == 1
                        else "s"}</strong>
                <span className="muted small">{"Studied today"
                        if p.active_today
                        else (
                            "Study today to keep it going"
                                if p.streak > 0
                                else "Take a quiz to start one"
                        )} · best {p.best_streak}</span>
            </div>
            <div className="tile">
                <span className="tile-label">This week</span>
                <strong className="tile-value">{p.week_questions} answers</strong>
                <span className="muted small">{p.week_quizzes} quiz{""
                        if p.week_quizzes == 1
                        else "zes"}{(" · avg " + pct(p.week_score))
                        if p.week_score >= 0.0
                        else ""}</span>
            </div>
            <div className="tile">
                <span className="tile-label">Due for review</span>
                <strong className="tile-value">{p.course.due_count}</strong>
                <span className="muted small">{p.quizzes_total} quizzes all time</span>
            </div>
        </div>
        <SummaryCard
            course_id={course_id}
            summary={p.summary}
            stale={p.summary_stale}
            has_concepts={total > 0}
        />
        <div className="progress-grid">
            <div className="card">
                <div className="card-head"><h3>Activity · last 30 days</h3></div>
                <ActivityChart days={p.days} />
            </div>
            <div className="card">
                <div className="card-head"><h3>All courses</h3></div>
                <ul className="course-mastery">
                    {[
                        <li key={cm.course.id}>
                            <a
                                href={"/course/" + cm.course.id + "?tab=progress"}
                                className={"cm-name" + (" current" if cm.course.id == course_id else "")}
                            >{cm.course.name}</a>
                            <span className="cm-pct">{pct(cm.course.mastery)}</span>
                            <BandBar bands={cm.bands} total={cm.course.concept_count} />
                        </li>
                        for cm in p.courses
                    ]}
                </ul>
                <div className="legend-inline small">
                    {[
                        <span key={b}><i className={"dot " + b}></i>{band_name(b)}</span>
                        for b in BAND_ORDER
                    ]}
                </div>
            </div>
        </div>
        <div className="card">
            <div className="card-head">
                <h3>Mastery by concept</h3>
                <div className="filter-row">{chips}</div>
            </div>
            <BandBar bands={p.bands} total={total} />
            <ul className="concept-mastery">
                {[
                    <li key={k.id}>
                        <span className="cmx-name" title={k.definition}>{k.name}</span>
                        <div className="meter">
                            <div
                                className={"meter-fill " + mastery_band(k.mastery, k.reviews)}
                                style={{"width": pct(max(k.mastery, 0.02 if k.reviews > 0 else 0.0))}}
                            ></div>
                        </div>
                        <span className={"band " + mastery_band(k.mastery, k.reviews)}>
                            {"New" if k.reviews == 0 else mastery_label(k.mastery, k.reviews)}
                        </span>
                        <span className="cmx-pct">{pct(k.mastery) if k.reviews > 0 else "—"}</span>
                        <span className="muted small cmx-due">
                            {"due" if k.due else ("next " + when(k.next_review))}
                        </span>
                    </li>
                    for k in shown
                ]}
            </ul>
            {<p className="muted">No concepts in this group.</p> if len(shown) == 0 else None}
        </div>
    </section>;
}

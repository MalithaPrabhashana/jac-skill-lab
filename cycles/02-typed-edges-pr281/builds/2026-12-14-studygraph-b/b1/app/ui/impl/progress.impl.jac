impl ProgressTab(courseId: str, goTab: Callable[[str], None]) -> JsxElement {
    has data: ProgressView | None = None;
    has loading: bool = True;
    has error: str = "";
    has summary: SummaryView | None = None;
    has writing: bool = False;
    has summary_error: str = "";
    has filter: str = "all";

    async def write_summary {
        writing = True;
        summary_error = "";
        try {
            got: SummaryView = await weekly_summary(courseId);
            summary = got;
        } except Exception as err {
            summary_error = error_text(err);
        }
        writing = False;
    }

    async def load {
        error = "";
        try {
            got: ProgressView = await progress(courseId);
            data = got;
            summary = got.summary;
            week_ago: float = Date.now() / 1000.0 - 7 * 86400.0;
            if got.quizzes > 0 and (got.summary is None or got.summary.generated < week_ago) {
                asyncio.create_task(write_summary());
            }
        } except Exception as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        data = None;
        summary = None;
        await load();
    }

    if loading {
        return <Spinner label="Loading your progress…" />;
    }
    if error != "" or data is None {
        return <ErrorBox message={error or "Could not load progress."} onRetry={load} />;
    }
    p = data;
    if len(p.concepts) == 0 {
        return <EmptyState
            icon="📈"
            title="No progress yet"
            text="Upload your first notes to get started. Once concepts are extracted and you take a quiz, your mastery shows up here."
        >
            <button
                className="btn primary"
                onClick={lambda { goTab("notes"); }}
            >Go to Notes</button>
        </EmptyState>;
    }

    def level_of(c: ConceptView) -> str {
        return "new" if c.reviews == 0 else mastery_level(c.mastery, c.reviews);
    }

    shown = [c for c in p.concepts if filter == "all" or level_of(c) == filter];
    rows = [
        <div key={c.id} className="mastery-row">
            <span className={"dot " + level_of(c)} />
            <span className="mastery-name" title={c.definition}>{c.name}</span>
            <div className="progress mastery-bar">
                <div
                    className={level_of(c)}
                    style={{"width": percent(c.mastery) if c.reviews > 0 else "0%"}}
                />
            </div>
            <span className="small muted mastery-pct">
                {percent(c.mastery) if c.reviews > 0 else "Not quizzed"}
            </span>
        </div>
        for c in shown
    ];

    filters = [
        ("all", "All " + str(len(p.concepts))),
        ("weak", "Weak " + str(p.weak)),
        ("learning", "Learning " + str(p.learning)),
        ("strong", "Strong " + str(p.strong)),
        ("new", "Not quizzed " + str(p.unseen)),
    ];

    summary_body: any = None;
    if writing {
        summary_body = <Spinner label="Writing your weekly summary…" />;
    } elif summary_error != "" {
        summary_body = <ErrorBox message={summary_error} onRetry={write_summary} />;
    } elif summary is None {
        summary_body = <p className="muted small">
            {"Take a quiz, then ask for an AI summary of your week."
                if p.quizzes == 0
                else "No summary yet."}
        </p>;
    } else {
        s = summary;
        summary_body = <div>
            <p style={{"marginTop": "0"}}>{s.headline}</p>
            <div className="summary-cols">
                <div>
                    <h4><span className="dot strong" /> Strong areas</h4>
                    <ul>{[<li key={x}>{x}</li> for x in s.strong]}</ul>
                    {<p className="small muted">Nothing strong yet — keep going!</p>
                        if len(s.strong) == 0
                        else None}
                </div>
                <div>
                    <h4><span className="dot weak" /> Weak areas</h4>
                    <ul>{[<li key={x}>{x}</li> for x in s.weak]}</ul>
                    {<p className="small muted">No weak areas right now.</p>
                        if len(s.weak) == 0
                        else None}
                </div>
                <div>
                    <h4>🎯 Study next</h4>
                    <ol>{[<li key={x}>{x}</li> for x in s.next_steps]}</ol>
                </div>
            </div>
            <p className="small muted" style={{"marginBottom": "0"}}>Written {new(
                    Date, s.generated * 1000
                ).toLocaleString()}</p>
        </div>;
    }

    return <div className="progress-page">
        <div className="stat-grid">
            <StatTile
                label="Course mastery"
                value={percent(p.mastery)}
                note={str(len(p.concepts)) + " concepts"}
            />
            <StatTile
                label="Study streak"
                value={str(p.streak) + (" day" if p.streak == 1 else " days")}
                note={"Best " + str(p.best_streak)}
            />
            <StatTile label="Quizzes taken" value={str(p.quizzes)} note="" />
            <StatTile
                label="Due for review"
                value={str(p.due)}
                note={"concepts" if p.due != 1 else "concept"}
            />
        </div>
        <div className="card">
            <div className="row">
                <h3 className="spacer" style={{"margin": "0"}}>✨ Weekly summary</h3>
                <button
                    className="btn sm"
                    disabled={writing or p.quizzes == 0}
                    onClick={write_summary}
                >{"Refresh" if summary is not None else "Write summary"}</button>
            </div>
            <div style={{"marginTop": "0.75rem"}}>{summary_body}</div>
        </div>
        <div className="chart-grid-2">
            <DayBars days={p.days} metric="quizzes" title="Quizzes per day" />
            <DayBars days={p.days} metric="score" title="Average score" />
        </div>
        <div className="card">
            <div className="row" style={{"flexWrap": "wrap"}}>
                <h3 className="spacer" style={{"margin": "0"}}>Mastery by concept</h3>
                {<button
                    className="btn sm primary"
                    onClick={lambda { goTab("quiz"); }}
                >Practice due concepts</button>
                    if p.due > 0
                    else None}
            </div>
            <div className="mastery-split" title="Strong / learning / weak / not quizzed">
                {[
                    <div key={k} className={k} style={{"flexGrow": v}} />
                    for (k, v) in [
                        ("strong", p.strong),
                        ("learning", p.learning),
                        ("weak", p.weak),
                        ("new", p.unseen),
                    ]
                    if v > 0
                ]}
            </div>
            <div className="chips" style={{"margin": "0.75rem 0"}}>
                {[
                    <button
                        key={f[0]}
                        className={"chip" + (" active" if filter == f[0] else "")}
                        onClick={lambda { filter = f[0]; }}
                    >{f[1]}</button>
                    for f in filters
                ]}
            </div>
            {rows if len(rows) > 0 else <p className="muted small">No concepts in this group.</p>}
        </div>
    </div>;
}

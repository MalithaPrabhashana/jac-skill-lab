impl StudyOverview -> JsxElement {
    has data: Overview | None = None;
    has error: str = "";

    async def load {
        try {
            got = await overview();
            data = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        await load();
    }

    if error != "" {
        return <ErrorBox message={error} on_retry={load} />;
    }
    if data is None {
        return <Loading text="Loading your progress…" />;
    }
    o: Overview = data;
    with_concepts = [c for c in o.courses if c.concept_count > 0];
    average = sum([c.mastery for c in with_concepts]) / len(with_concepts)
        if with_concepts
        else 0.0;
    return <div className="stack" style={{"gap": "16px"}}>
        <div className="stats">
            <div className="card stat">
                <div className="value">🔥 {o.streak}</div>
                <div className="label">day study streak</div>
                <div className="small muted">
                    {"Studied today ✓"
                        if o.studied_today
                        else (
                            "Study today to keep it going"
                                if o.streak > 0
                                else "Take a quiz to start one"
                        )}
                </div>
            </div>
            <div className="card stat">
                <div className="value">{o.best_streak}</div>
                <div className="label">best streak (days)</div>
            </div>
            <div className="card stat">
                <div className="value">{o.total_quizzes}</div>
                <div className="label">quizzes taken</div>
            </div>
            <div className="card stat">
                <div className="value">{pct(average)}</div>
                <div className="label">average mastery</div>
                <Meter value={average} level={level_of(average)} />
            </div>
        </div>
        <div className="card">
            <div className="row between" style={{"marginBottom": "8px"}}>
                <h3 style={{"margin": "0"}}>Study days</h3>
                <span className="small muted">last 30 days</span>
            </div>
            <StudyStrip days={o.days} />
        </div>
        <QuizChart days={o.days} />
        {<div className="card">
            <h3>Mastery by course</h3>
            {[
                <Link
                    key={c.id}
                    to={f"/course/{c.id}/progress"}
                    className="concept-row"
                    style={{"color": "inherit", "textDecoration": "none"}}
                >
                    <b>{c.name}</b>
                    <Meter value={c.mastery} level={level_of(c.mastery)} />
                    <span className="small" style={{"textAlign": "right"}}>{pct(
                            c.mastery
                        )} · {level_of(c.mastery)}</span>
                </Link>
                for c in with_concepts
            ]}
        </div>
            if with_concepts
            else None}
    </div>;
}

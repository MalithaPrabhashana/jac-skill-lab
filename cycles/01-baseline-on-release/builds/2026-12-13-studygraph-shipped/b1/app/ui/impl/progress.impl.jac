impl zone -> int {
    return new(Date).getTimezoneOffset();
}

impl short_day(day: int) -> str {
    return new(Date, day * 86400000).toLocaleDateString(
        None, {"day": "numeric", "month": "short", "timeZone": "UTC"}
    );
}

impl StreakBadge(days: int) -> JsxElement {
    return <p className="streak">
        <Icon name="flame" />
        {f"{count(days, 'day', 'days')} in a row"}
    </p>;
}

impl Tile(label: str, value: str, note: str) -> JsxElement {
    return <div className="card tile">
        <span className="hint">{label}</span>
        <strong>{value}</strong>
        <span className="hint">{note}</span>
    </div>;
}

impl ProgressTab(course_id: str) -> JsxElement {
    has view: ProgressView | None = None;
    has problem: str = "";

    async def load {
        problem = "";
        try {
            fresh: ProgressView = await course_progress(course_id, zone());
            view = fresh;
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async can with entry {
        await load();
    }

    if view is None {
        return <section className="tab-body">
            {<Problem message={problem} onRetry={load} />
                if problem != ""
                else <Busy label="Adding up your progress" />}
        </section>;
    }
    if not view.concepts and view.quizzes == 0 {
        return <section className="tab-body">
            <Empty
                icon="progress"
                title="No progress to show yet"
                text="Upload notes and take a quiz. Your mastery, streak and weekly summary appear here."
            ><Link className="button" to={f"/course/{course_id}/notes"}>Upload notes</Link></Empty>
        </section>;
    }
    if view.today {
        streak_note = "You've studied today";
    } elif view.streak > 0 {
        streak_note = "Finish a quiz today to keep it";
    } else {
        streak_note = "Finish a quiz to start one";
    }

    return <section className="tab-body progress">
        <div className="tiles">
            <Tile
                label="Course mastery"
                value={percent(view.mastery)}
                note={f"Across {count(len(view.concepts), 'concept', 'concepts')}"}
            />
            <Tile
                label="Study streak"
                value={count(view.streak, "day", "days")}
                note={streak_note}
            />
            <Tile label="Quizzes finished" value={str(view.quizzes)} note="In this course" />
            <Tile
                label="Due for review"
                value={str(view.due)}
                note={"Ready for a quiz" if view.due > 0 else "You're up to date"}
            />
        </div>
        <WeeklySummary course_id={course_id} saved={view.summary} quizzes={view.quizzes} />
        <QuizChart days={view.days} />
        <div className="card panel">
            <h2>Mastery by concept</h2>
            <MasterySplit concepts={view.concepts} />
            <ul className="mastery-list">
                {[
                    <li key={c.id}>
                        <div>
                            <strong>{c.name}</strong>
                            <span className="hint">
                                {due_word(c.due) if c.reviews > 0 else "Not quizzed yet"}
                            </span>
                        </div>
                        <MasteryBar mastery={c.mastery} label={f"Mastery of {c.name}"} />
                    </li>
                    for c in view.concepts
                ]}
            </ul>
        </div>
    </section>;
}

impl WeeklySummary(course_id: str, saved: SummaryView | None, quizzes: int) -> JsxElement {
    has summary: SummaryView | None = saved;
    has writing: bool = False;
    has problem: str = "";

    async def write {
        problem = "";
        writing = True;
        try {
            fresh: SummaryView = await write_summary(course_id);
            summary = fresh;
        } except RemoteError as e {
            problem = told(e);
        }
        writing = False;
    }

    if summary is None {
        hint = "Your strong areas, your weak areas and what to study next, written from your quiz "
            "answers.";
    } elif summary.newer > 0 {
        hint = f"Written {day(summary.written)}. You've finished "
            f"{count(summary.newer, 'quiz', 'quizzes')} since.";
    } else {
        hint = f"Written {day(summary.written)}";
    }

    return <div className="card panel weekly">
        <header>
            <div><h2>Weekly summary</h2><p className="hint">{hint}</p></div>
            {(
                <button onClick={write} disabled={writing}>
                    <Icon name="spark" />
                    {"Write my summary" if summary is None else "Update"}
                </button>
                    if quizzes > 0
                    else <Link className="button" to={f"/course/{course_id}/quiz"}>
                        Take your first quiz
                    </Link>
            )}
        </header>
        {<Busy label="Reading this week's answers" /> if writing else None}
        {<Problem message={problem} onRetry={write} /> if problem != "" else None}
        {(
            <div className="weekly-parts">
                <div><h3>Going well</h3><p>{summary.strong}</p></div>
                <div><h3>Needs work</h3><p>{summary.weak}</p></div>
                <div>
                    <h3>Study next</h3>
                    <ol>{[<li key={step}>{step}</li> for step in summary.plan]}</ol>
                </div>
            </div>
                if summary is not None
                else None
        )}
    </div>;
}

impl QuizChart(days: list[QuizDay]) -> JsxElement {
    has chosen: int = -1;

    busiest = max([d.quizzes for d in days]);
    top = max(2, busiest + busiest % 2);
    taken = sum([d.quizzes for d in days]);
    last = len(days) - 1;

    def step(e: any) {
        if e.key == "ArrowLeft" {
            e.preventDefault();
            chosen = max(0, chosen - 1);
        } elif e.key == "ArrowRight" {
            e.preventDefault();
            chosen = min(last, chosen + 1);
        }
    }

    return <div className="card panel">
        <div>
            <h2>Quizzes per day</h2>
            <p className="hint">
                {f"{count(taken, 'quiz', 'quizzes')} in the last {len(days)} days"}
            </p>
        </div>
        <div className="chart">
            <div className="chart-scale" aria-hidden="true">
                <span>{top}</span>
                <span>{top // 2}</span>
                <span>0</span>
            </div>
            <div
                className="chart-plot"
                role="img"
                tabIndex={0}
                aria-label={f"{count(taken, 'quiz', 'quizzes')} in the last {len(days)} days. Use the arrow keys to read each day, or open the table below."}
                onFocus={lambda { chosen = last; }}
                onBlur={lambda { chosen = -1; }}
                onKeyDown={step}
                onPointerLeave={lambda { chosen = -1; }}
            >
                {[
                    <div
                        key={d.day}
                        className={"chart-day chosen" if i == chosen else "chart-day"}
                        onPointerEnter={lambda { chosen = i; }}
                        onPointerDown={lambda { chosen = i; }}
                    >
                        {<span className="column" style={{"height": percent(d.quizzes / top)}} />
                            if d.quizzes > 0
                            else None}
                        {<span className="tick">{short_day(d.day)}</span>
                            if (last - i) % 9 == 0
                            else None}
                    </div>
                    for (i, d) in enumerate(days)
                ]}
                {(
                    <p
                        className="chart-tip"
                        role="status"
                        style={{"left": percent((chosen + 1) / len(days)) if chosen < len(days) / 2 else None, "right": percent(1 - chosen / len(days)) if chosen >= len(days) / 2 else None}}
                    >
                        <strong>{count(days[chosen].quizzes, "quiz", "quizzes")}</strong>
                        <span>{short_day(days[chosen].day)}</span>
                        {<span>{f"Average score {percent(days[chosen].score)}"}</span>
                            if days[chosen].quizzes > 0
                            else None}
                    </p>
                        if chosen >= 0
                        else None
                )}
            </div>
        </div>
        {(
            <details className="chart-table">
                <summary>Show as a table</summary>
                <table>
                    <thead><tr><th>Day</th><th>Quizzes</th><th>Average score</th></tr></thead>
                    <tbody>
                        {[
                            <tr key={d.day}>
                                <td>{short_day(d.day)}</td>
                                <td>{d.quizzes}</td>
                                <td>{percent(d.score)}</td>
                            </tr>
                            for d in reversed(days)
                            if d.quizzes > 0
                        ]}
                    </tbody>
                </table>
            </details>
                if taken > 0
                else None
        )}
    </div>;
}

impl MasterySplit(concepts: list[ConceptProgress]) -> JsxElement {
    counts = [
        (level, len([c for c in concepts if level_class(c.mastery) == level]))
        for level in ["weak", "learning", "strong"]
    ];

    return <div className="split">
        <div className="split-bar" aria-hidden="true">
            {[
                <span key={level} className={level} style={{"flexGrow": n}} />
                for (level, n) in counts
                if n > 0
            ]}
        </div>
        <ul>
            {[
                <li key={level} className={"score " + level}><strong>{n}</strong>{level}</li>
                for (level, n) in counts
            ]}
        </ul>
    </div>;
}

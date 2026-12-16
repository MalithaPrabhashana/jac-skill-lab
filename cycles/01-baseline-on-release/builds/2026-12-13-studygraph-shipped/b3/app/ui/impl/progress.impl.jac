impl ProgressTab(course_id: str, version: int) -> JsxElement {
    has board: ProgressBoard | None = None;
    has problem: str = "";

    async def load {
        problem = "";
        try {
            board = await progress_board(course_id, clock_offset());
        } except RemoteError as e {
            problem = said(e);
        }
    }

    async can with [version] entry {
        await load();
    }

    if board is None {
        return <Problem text={problem} onRetry={load} />
            if problem
            else <Busy label="Adding up your progress" />;
    }
    if not board.concepts {
        return <Empty
            title="Your progress shows up here"
            text="Upload notes and take a quiz. You'll see mastery, your study streak and a weekly summary."
        />;
    }
    counts = [
        (tone, name, len([c for c in board.concepts if band_class(c.mastery) == tone]))
        for (tone, name) in [("weak", "Weak"), ("learning", "Learning"), ("strong", "Strong")]
    ];
    return <div className="stack">
        <dl className="tiles">
            <div className="card"><dt>Course mastery</dt><dd>{percent(board.mastery)}</dd></div>
            <div className="card"><dt>Study streak</dt><dd>{plural(board.streak, "day")}</dd></div>
            <div className="card"><dt>Quizzes taken</dt><dd>{board.quizzes}</dd></div>
            <div className="card"><dt>Questions answered</dt><dd>{board.answers}</dd></div>
        </dl>
        <WeekPanel course_id={course_id} first={board.week} />
        <section className="card">
            <h2>Quizzes over the last two weeks</h2>
            {<p className="hint">Finish a quiz to see it here.</p>
                if not [d for d in board.days if d.quizzes]
                else <DayChart days={board.days} />}
        </section>
        <section className="card">
            <h2>Mastery by concept</h2>
            <div className="spread" aria-hidden="true">
                {[
                    <span key={tone} className={tone} style={{"flexGrow": n}} />
                    for (tone, name, n) in counts
                    if n
                ]}
            </div>
            <ul className="legend">
                {[
                    <li key={tone}><i className={tone} />{f"{name}: {n}"}</li>
                    for (tone, name, n) in counts
                ]}
            </ul>
            <ul className="mastery">
                {[
                    <li key={c.id}>
                        <span>{c.name}</span>
                        <MasteryBar mastery={c.mastery} label={f"Mastery of {c.name}"} />
                        <span className="hint">{percent(c.mastery)}</span>
                    </li>
                    for c in board.concepts
                ]}
            </ul>
        </section>
    </div>;
}

impl WeekPanel(course_id: str, first: WeekCard | None) -> JsxElement {
    has week: WeekCard | None = first;
    has busy: bool = False;
    has problem: str = "";

    async def write {
        busy = True;
        problem = "";
        try {
            got: WeekReply = await write_week(course_id);
            problem = got.problem;
            if got.week is not None {
                week = got.week;
            }
        } except RemoteError as e {
            problem = said(e);
        }
        busy = False;
    }

    return <section className="card week">
        <header className="split">
            <h2>Weekly summary</h2>
            {<span className="hint">{f"Written {date_of(week.written)}"}</span>
                if week is not None
                else None}
        </header>
        {
            if week is not None {
                <p>{week.headline}</p>
                <div className="columns">
                    {[
                        <section key={title}>
                            <h3>{title}</h3>
                            {<ul>{[<li key={x}>{x}</li> for x in items]}</ul>
                                if items
                                else <p className="hint">{none}</p>}
                        </section>
                        for (title, items, none) in [
                            ("Strong areas", week.strong, "None yet. Keep answering quizzes."),
                            ("Weak areas", week.weak, "Nothing stands out."),
                            ("Study next", week.next_steps, "Nothing planned."),
                        ]
                    ]}
                </div>
            } else {
                <p>Get a short read on your strong areas, weak areas and what to study next.</p>
            }
        }
        {<Busy label="Looking back over your week" /> if busy else None}
        {<Problem text={problem} onRetry={write} /> if problem else None}
        <div className="actions">
            <button
                type="button"
                className={"button plain" if week is not None else "button"}
                disabled={busy}
                onClick={write}
            >{"Update summary" if week is not None else "Write my summary"}</button>
        </div>
    </section>;
}

impl day_name(day: int) -> str {
    return new(Date, day * 86400000).toLocaleDateString(
        JsNone(), {"day": "numeric", "month": "short", "timeZone": "UTC"}
    );
}

impl DayChart(days: list[DayBar]) -> JsxElement {
    has at: int = -1;
    most = max([d.quizzes for d in days]);
    step = max([1, (most + 3) // 4]);
    top = max([2, (most + step - 1) // step * step]);

    return <div className="chart">
        <svg
            viewBox="0 0 700 190"
            role="img"
            aria-label={"Quizzes taken each day: " + ", ".join([f"{day_name(d.day)} {d.quizzes}" for d in days if d.quizzes])}
            onPointerLeave={lambda { at = -1; }}
        >
            {[
                <g key={n} className="grid">
                    <line x1="30" x2="700" y1={150 - 130 * n / top} y2={150 - 130 * n / top} />
                    <text x="22" y={154 - 130 * n / top}>{n}</text>
                </g>
                for n in range(0, top + 1, step)
            ]}
            {[
                <g
                    key={d.day}
                    onPointerEnter={lambda { at = i; }}
                    onPointerDown={lambda { at = i; }}
                >
                    <rect className="hit" x={30 + i * 48} y="0" width="48" height="190" />
                    {<path
                        className={"column on" if at == i else "column"}
                        d={column(30 + i * 48 + 13, 130 * d.quizzes / top)}
                    />
                        if d.quizzes
                        else None}
                    {<text className="day" x={54 + i * 48} y="172">{day_name(d.day)}</text>
                        if i % 3 == 1
                        else None}
                </g>
                for (i, d) in enumerate(days)
            ]}
        </svg>
        <p className="chart-note" aria-live="polite">
            {f"{day_name(days[at].day)}: "
                f"{plural(days[at].quizzes, 'quiz').replace('quizs', 'quizzes')}"
                + (f", average score {percent(days[at].score)}" if days[at].quizzes else "")
                if at >= 0
                else "Point at or tap a day for its average score."}
        </p>
        <details>
            <summary>Show as a table</summary>
            <table>
                <thead><tr><th>Day</th><th>Quizzes</th><th>Average score</th></tr></thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{day_name(d.day)}</td>
                            <td>{d.quizzes}</td>
                            <td>{percent(d.score)}</td>
                        </tr>
                        for d in days
                        if d.quizzes
                    ]}
                </tbody>
            </table>
        </details>
    </div>;
}

impl column(x: int, tall: float) -> str {
    top = 150 - tall;
    return f"M{x} 150V{top + 4}Q{x} {top} {x + 4} {top}H{x + 18}Q{x + 22} {top} {x + 22} "
        f"{top + 4}V150Z";
}

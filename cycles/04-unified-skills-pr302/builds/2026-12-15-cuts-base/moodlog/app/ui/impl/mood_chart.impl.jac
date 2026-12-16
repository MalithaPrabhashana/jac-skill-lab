impl last_30_days(entries: list[EntryView]) -> list[DayPoint] {
    by_day: dict[str, EntryView] = {};
    for e in entries {
        by_day[e.date] = e;
    }
    days: list[DayPoint] = [];
    for back in range(29, -1, -1) {
        day = days_ago_iso(back);
        label = short_date(day);
        if day in by_day {
            e = by_day[day];
            days.append(DayPoint(date=day, label=label, mood=e.mood, tags=e.tags, id=e.id));
        } else {
            days.append(DayPoint(date=day, label=label, mood=None, tags=[], id=""));
        }
    }
    return days;
}

impl MoodChart(entries: list[EntryView]) -> JsxElement {
    has problem: str = "";
    has canvas: Ref[any] = Ref();
    has drawn: Ref[any] = Ref(None);

    days = last_30_days(entries);
    logged = [d for d in days if d.mood is not None];

    async can with [entries] entry {
        if drawn.current is not None {
            drawn.current.destroy();
            drawn.current = None;
        }
        if canvas.current is None {
            return;
        }
        try {
            made: any = await drawMoodChart(
                canvas.current,
                last_30_days(entries),
                lambda (id: str) { navigate(f"/entry/{id}"); },
            );
            drawn.current = made;
        } except Exception as err {
            problem = failureText(err, "chart.js");
        }
    }

    can with exit {
        if drawn.current is not None {
            drawn.current.destroy();
        }
    }

    return <section className="card chart-card" aria-labelledby="chart-title">
        <div className="chart-head">
            <h2 id="chart-title">Mood, last 30 days</h2>
            <span className="muted">{len(logged)} of 30 days logged</span>
        </div>
        {<p
            className="notice"
            role="status"
        >The mood chart is unavailable: {problem} Your entries are listed below.</p>
            if problem != ""
            else <div className="chart-box">
                <canvas
                    ref={canvas}
                    role="img"
                    aria-label="Line chart of mood from 1 to 5 by date for the last 30 days"
                />
            </div>}
        {<p
            className="chart-hint"
        >Hover a point to see that day's tags; click it to open the entry. Dashed lines bridge days without an entry.</p>
            if problem == "" and len(logged) > 0
            else None}
        {<p className="chart-hint">No entries in the last 30 days yet.</p>
            if len(logged) == 0
            else None}
        <details className="chart-table">
            <summary>Show as a table</summary>
            <table>
                <thead><tr><th>Date</th><th>Mood</th><th>Tags</th></tr></thead>
                <tbody>
                    {[
                        <tr key={d.date}>
                            <td>{d.label}</td>
                            <td>{f"{d.mood}/5" if d.mood is not None else "–"}</td>
                            <td>{" ".join(["#" + t for t in d.tags])}</td>
                        </tr>
                        for d in logged
                    ]}
                </tbody>
            </table>
        </details>
    </section>;
}

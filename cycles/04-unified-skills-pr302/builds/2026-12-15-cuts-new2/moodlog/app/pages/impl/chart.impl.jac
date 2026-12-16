impl page -> JsxPage {
    has entries: list[EntryView] = [];
    has loaded: bool = False;
    has problem: str = "";

    async can with entry {
        try {
            span = days_back(30);
            first = span[0];
            entries = [e for e in await list_entries("") if e.day >= first and e.day <= span[-1]];
        } except RemoteError as err {
            problem = problem_text(err);
        }
        loaded = True;
    }

    average = (sum([e.mood for e in entries]) / len(entries)) if entries else 0.0;

    return <section>
        <h1>Mood, last 30 days</h1>
        {<p className="error" role="alert">{problem}</p> if problem != "" else None}
        {<p className="stats">{len(entries)} {"entry"
                if len(entries) == 1
                else "entries"} · average mood {round(average, 1)} ({mood_label(
                round(average)
            )}) · hover a point for its tags, click it to open the entry</p>
            if entries
            else None}
        {<p className="empty">No entries in the last 30 days. <Link
                to="/new"
            >Write one</Link> to start the chart.</p>
            if loaded and not entries and problem == ""
            else None}
        {<div className="card"><MoodChart entries={entries} /></div>
            if loaded and problem == ""
            else None}
    </section>;
}

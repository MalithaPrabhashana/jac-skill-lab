impl tag_in_address -> str {
    params: any = new(URLSearchParams, window.location.search);
    found: any = params.get("tag");
    if found is None or found is JsNull {
        return "";
    }
    return str(found);
}

impl keep_tag_in_address(tag: str) {
    path = "/" if tag == "" else "/?tag=" + encodeURIComponent(tag);
    window.history.replaceState(window.history.state, "", path);
}

impl page -> JsxPage {
    has entries: list[EntryView] = [];
    has tags: list[str] = [];
    has days: list[DayMood] = [];
    has tag: str = tag_in_address();
    has loading: bool = True;
    has problem: str = "";

    async can with [tag] entry {
        keep_tag_in_address(tag);
        loading = True;
        try {
            entries = await list_entries(tag);
            tags = await all_tags();
            days = await entry_days();
            problem = "";
        } except RemoteError as e {
            problem = e.detail;
        }
        loading = False;
    }

    def pick(t: str) {
        tag = "" if t == tag else t;
    }

    return <section className="journal">
        <div className="page-head">
            <h1>Your entries</h1>
            <Link to="/new" className="button primary">New entry</Link>
        </div>
        {<MoodChart days={days} /> if not loading or len(days) > 0 else None}
        {<div className="filter" aria-label="Filter by tag">
            <span className="hint">Filter by tag:</span>
            <button
                type="button"
                className={"tag" + (" active" if tag == "" else "")}
                aria-pressed={tag == ""}
                onClick={lambda { tag = ""; }}
            >All</button>
            {[<TagChip key={t} tag={t} active={t == tag} onPick={pick} /> for t in tags]}
        </div>
            if len(tags) > 0
            else None}
        {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
        {<p className="muted loading">Loading…</p>
            if loading and len(entries) == 0
            else (
                <div className="empty">
                    {<p>No entries tagged <b>#{tag}</b>. <button
                            type="button"
                            className="link"
                            onClick={lambda { tag = ""; }}
                        >Show all</button></p>
                        if tag != ""
                        else <p>No entries yet. <Link to="/new">Write your first one</Link>.</p>}
                </div>
                    if len(entries) == 0 and problem == ""
                    else <div className="entries">
                        {[
                            <EntryCard key={e.id} item={e} tag={tag} onTag={pick} />
                            for e in entries
                        ]}
                    </div>
            )}
    </section>;
}

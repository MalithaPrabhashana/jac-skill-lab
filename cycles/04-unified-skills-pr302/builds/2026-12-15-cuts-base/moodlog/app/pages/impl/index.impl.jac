impl page -> JsxPage {
    has entries: list[EntryView] = [];
    has tags: list[str] = [];
    has everything: list[EntryView] = [];
    has loaded: bool = False;
    has problem: str = "";

    params: any = useSearchParams();
    query: any = params[0];
    set_query: any = params[1];
    picked: str = query.get("tag") or "";

    async def load {
        try {
            shown: list[EntryView] = await list_entries(picked);
            whole: list[EntryView] = shown if picked == "" else await list_entries("");
            entries = shown;
            everything = whole;
            tags = await all_tags();
            problem = "";
        } except RemoteError as err {
            problem = err.detail;
        }
        loaded = True;
    }

    async can with [picked] entry {
        await load();
    }

    def pick(t: str) {
        set_query({"tag": t} if t != "" else {});
    }

    async def drop(item: EntryView) {
        if not window.confirm(
            f"Delete the entry for {nice_date(item.date)}? This cannot be undone."
        ) {
            return;
        }
        try {
            await delete_entry(item.id);
            await load();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    return <section className="journal">
        {<MoodChart entries={everything} /> if loaded and problem == "" else None}
        <div className="filters">
            <label className="field inline">
                <span className="label">Filter by tag</span>
                <select
                    name="tag"
                    value={picked}
                    onChange={lambda (e: any) { pick(e.target.value); }}
                >
                    <option value="">All entries</option>
                    {[<option key={t} value={t}>#{t}</option> for t in tags]}
                </select>
            </label>
            {<button
                type="button"
                className="link"
                onClick={lambda { pick(""); }}
            >Clear filter</button>
                if picked != ""
                else None}
        </div>
        {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
        {<p className="muted">Loading entries…</p> if not loaded else None}
        {<div className="empty card">
            <p>{f"No entries tagged #{picked}." if picked != "" else "No entries yet."}</p>
            <Link to="/new" className="button primary">Write your first entry</Link>
        </div>
            if loaded and len(entries) == 0
            else None}
        <ol className="entries">
            {[
                <li key={e.id} className="entry card" id={f"entry-{e.date}"}>
                    <header>
                        <Link to={f"/entry/{e.id}"} className="entry-date">
                            {nice_date(e.date)}
                        </Link>
                        <MoodBadge mood={e.mood} />
                    </header>
                    <TagChips tags={e.tags} onPick={pick} />
                    <NoteView text={e.note} />
                    <footer className="row-actions">
                        <button
                            type="button"
                            onClick={lambda { navigate(f"/edit/{e.id}"); }}
                        >Edit</button>
                        <button
                            type="button"
                            className="danger"
                            onClick={lambda { drop(e) }}
                        >Delete</button>
                    </footer>
                </li>
                for e in entries
            ]}
        </ol>
    </section>;
}

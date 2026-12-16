impl page(id: str) -> JsxPage {
    has item: EntryView | None = None;
    has loading: bool = True;
    has problem: str = "";
    has deleting: bool = False;

    async can with [id] entry {
        loading = True;
        try {
            item = await get_entry(id);
            problem = "";
        } except RemoteError as e {
            problem = e.detail;
        }
        loading = False;
    }

    async def remove {
        if item is None or deleting {
            return;
        }
        if not window.confirm(
            f"Delete the entry for {pretty_day(item.day)}? This cannot be undone."
        ) {
            return;
        }
        deleting = True;
        try {
            await delete_entry(id);
            navigate("/");
        } except RemoteError as e {
            problem = e.detail;
            deleting = False;
        }
    }

    if loading {
        return <p className="muted loading">Loading…</p>;
    }
    if item is None {
        return <section className="missing">
            <h1>Entry not found</h1>
            {<p className="problem" role="alert">{problem}</p>
                if problem != ""
                else <p>There is no such entry in your journal.</p>}
            <Link to="/">Back to your entries</Link>
        </section>;
    }
    shown: EntryView = item;
    return <article className="entry-full" style={{"--mood": mood_color(shown.mood)}}>
        <p className="back"><Link to="/">← All entries</Link></p>
        <header><h1>{pretty_day(shown.day)}</h1><MoodBadge mood={shown.mood} big={True} /></header>
        {<div className="tags">
            {[
                <Link key={t} className="tag" to={f"/?tag={encodeURIComponent(t)}"}>#{t}</Link>
                for t in shown.tags
            ]}
        </div>
            if len(shown.tags) > 0
            else None}
        {<Markdown text={shown.note} className="note-full" />
            if shown.note.strip() != ""
            else <p className="muted">No note for this day.</p>}
        {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
        <footer className="actions">
            <Link to={f"/edit/{shown.id}"} className="button primary">Edit</Link>
            <button type="button" className="danger" onClick={remove} disabled={deleting}>
                {"Deleting…" if deleting else "Delete"}
            </button>
        </footer>
    </article>;
}

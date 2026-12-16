impl page(id: str) -> JsxPage {
    has found: EntryView | None = None;
    has loaded: bool = False;
    has problem: str = "";

    async can with [id] entry {
        try {
            found = await get_entry(id);
        } except RemoteError as err {
            problem = err.detail;
        }
        loaded = True;
    }

    async def drop {
        if found is None {
            return;
        }
        if not window.confirm(
            f"Delete the entry for {nice_date(found.date)}? This cannot be undone."
        ) {
            return;
        }
        try {
            await delete_entry(found.id);
            navigate("/");
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    if not loaded {
        return <p className="muted">Loading…</p>;
    }
    if found is None {
        return <section className="card">
            <h1>Entry not found</h1>
            <p>{problem if problem != "" else "This entry does not exist, or it is not yours."}</p>
            <Link to="/">Back to the journal</Link>
        </section>;
    }
    return <article className="card entry-full">
        <header><h1>{nice_date(found.date)}</h1><MoodBadge mood={found.mood} /></header>
        <TagChips tags={found.tags} onPick={lambda (t: str) { navigate(f"/?tag={t}"); }} />
        <NoteView text={found.note} />
        {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
        <footer className="row-actions">
            <Link to="/" className="button">Back</Link>
            <Link to={f"/edit/{found.id}"} className="button">Edit</Link>
            <button type="button" className="danger" onClick={drop}>Delete</button>
        </footer>
    </article>;
}

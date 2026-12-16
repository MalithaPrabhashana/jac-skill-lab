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
    return <section className="card">
        <h1>Edit entry</h1>
        <EntryForm key={found.id} start={found} />
    </section>;
}

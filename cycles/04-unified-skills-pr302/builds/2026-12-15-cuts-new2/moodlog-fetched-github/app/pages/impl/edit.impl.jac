impl page(id: str) -> JsxPage {
    has item: EntryView | None = None;
    has loading: bool = True;
    has problem: str = "";

    async can with [id] entry {
        loading = True;
        try {
            item = await get_entry(id);
        } except RemoteError as e {
            problem = e.detail;
        }
        loading = False;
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
    return <section className="editor">
        <h1>Edit entry</h1>
        <EntryForm key={id} start={item} />
    </section>;
}

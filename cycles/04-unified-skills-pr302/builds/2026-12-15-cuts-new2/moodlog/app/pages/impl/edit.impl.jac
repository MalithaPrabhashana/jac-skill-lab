impl page(id: str) -> JsxPage {
    has item: EntryView | None = None;
    has problem: str = "";

    async can with [id] entry {
        try {
            item = await get_entry(id);
        } except RemoteError as err {
            problem = problem_text(err);
        }
    }

    return <section>
        <h1>Edit entry</h1>
        {<p className="error" role="alert">{problem}</p> if problem != "" else None}
        {<EntryForm key={item.id} start={item} /> if item is not None else None}
    </section>;
}

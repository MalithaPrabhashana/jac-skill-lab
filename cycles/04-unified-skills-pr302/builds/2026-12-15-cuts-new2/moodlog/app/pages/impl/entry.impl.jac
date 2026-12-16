impl page(id: str) -> JsxPage {
    has item: EntryView | None = None;
    has problem: str = "";

    async can with [id] entry {
        try {
            item = await get_entry(id);
            problem = "";
        } except RemoteError as err {
            problem = problem_text(err);
        }
    }

    async def remove(e: EntryView) {
        if not window.confirm(f"Delete the entry for {e.day}?") {
            return;
        }
        try {
            await delete_entry(e.id);
            navigate("/");
        } except RemoteError as err {
            problem = problem_text(err);
        }
    }

    return <section>
        <p><Link to="/">← All entries</Link></p>
        {<p className="error" role="alert">{problem}</p> if problem != "" else None}
        {<EntryCard
            item={item}
            onTag={lambda (t: str) { navigate("/?tag=" + encodeURIComponent(t)); }}
            onDelete={remove}
        />
            if item is not None
            else None}
    </section>;
}

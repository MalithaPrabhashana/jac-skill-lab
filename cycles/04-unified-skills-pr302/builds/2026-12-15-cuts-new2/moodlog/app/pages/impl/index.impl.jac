impl page -> JsxPage {
    has entries: list[EntryView] = [];
    has tags: list[str] = [];
    has tag: str = query_tag();
    has loaded: bool = False;
    has problem: str = "";

    async def load(chosen: str) {
        try {
            entries = await list_entries(chosen);
            tags = await all_tags();
            problem = "";
        } except RemoteError as err {
            problem = problem_text(err);
        }
        loaded = True;
    }

    async can with [tag] entry {
        show_tag_in_address(tag);
        await load(tag);
    }

    async def remove(item: EntryView) {
        if not window.confirm(f"Delete the entry for {item.day}?") {
            return;
        }
        try {
            await delete_entry(item.id);
            if item.tags and tag in item.tags and len(entries) == 1 {
                tag = "";
            } else {
                await load(tag);
            }
        } except RemoteError as err {
            problem = problem_text(err);
        }
    }

    return <section>
        <div className="row">
            <h1>Entries</h1>
            <Link to="/new" className="button primary">New entry</Link>
        </div>
        {<div className="filters">
            <span>Filter by tag:</span>
            <button
                type="button"
                className={"tag on" if tag == "" else "tag"}
                onClick={lambda { tag = ""; }}
            >all</button>
            {[
                <button
                    type="button"
                    key={t}
                    className={"tag on" if tag == t else "tag"}
                    onClick={lambda { tag = t; }}
                >#{t}</button>
                for t in tags
            ]}
        </div>
            if tags
            else None}
        {<p className="error" role="alert">{problem}</p> if problem != "" else None}
        {<p className="empty">
            {"No entries tagged #" + tag + "."
                if tag != ""
                else "No entries yet. Write the first one."}
        </p>
            if loaded and not entries and problem == ""
            else None}
        <div className="list">
            {[
                <EntryCard
                    key={e.id}
                    item={e}
                    onTag={lambda (t: str) { tag = t; }}
                    onDelete={remove}
                />
                for e in entries
            ]}
        </div>
    </section>;
}

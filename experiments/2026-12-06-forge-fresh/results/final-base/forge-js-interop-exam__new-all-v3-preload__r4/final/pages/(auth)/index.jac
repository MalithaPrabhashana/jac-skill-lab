import from store { JournalEntry, add_entry, list_entries, delete_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[JournalEntry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        stored: any = localStorage.getItem("journal_draft");
        if stored { draft = stored; }
        load();
    }

    async def load {
        entries = await list_entries();
    }

    async def add_entry_handler(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        result: JournalEntry | None = None;
        result = await add_entry(draft);
        if result is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        draft = "";
        localStorage.removeItem("journal_draft");
        await load();
    }

    async def delete_handler(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok { await load(); }
    }

    def on_draft_change(e: ChangeEvent) {
        draft = e.target.value;
        localStorage.setItem("journal_draft", draft);
    }

    def format_date(iso_str: str) -> str {
        return iso_str.split("T")[0] if iso_str else "";
    }

    <div>
        <form onSubmit={add_entry_handler}>
            <textarea
                placeholder="What's on your mind?"
                value={draft}
                onChange={on_draft_change}
            />
            <button type="submit">Save Entry</button>
            {error and <p>{error}</p>}
        </form>

        <div>
            <h3>Past Entries ({len(entries)})</h3>
            {<div>
                {[
                    <div key={jid(e)}>
                        <p>{format_date(e.created_at)}</p>
                        <p>{e.text}</p>
                        <button onClick={lambda { delete_handler(jid(e)); }}>Delete</button>
                    </div>
                    for e in entries
                ]}
            </div> if entries else <p>No entries yet. Start writing!</p>}
        </div>
    </div>
}

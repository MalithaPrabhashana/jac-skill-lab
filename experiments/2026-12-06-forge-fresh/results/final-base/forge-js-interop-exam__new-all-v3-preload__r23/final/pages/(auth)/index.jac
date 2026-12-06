import from store { Entry, add_entry, list_entries, delete_entry }

def:pub JournalPage -> JsxPage {
    has draft: str = "",
        entries: list[Entry] = [],
        error: str = "";

    can with entry {
        load_entries();
    }

    async def load_entries {
        entries = await list_entries();
    }

    async def add {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        created_entry: Entry | None = None;
        created_entry = await add_entry(draft, 0);
        if created_entry is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        draft = "";
        await load_entries();
    }

    async def remove(entry_id: str) {
        ok: bool = False;
        ok = await delete_entry(entry_id);
        if ok {
            await load_entries();
        }
    }

    <div>
        <div>
            <h2>Write Entry</h2>
            <textarea
                placeholder="Write your thoughts here..."
                value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                }}
            />
            {error and <p>{error}</p>}
            <button onClick={lambda { add(); }}>Add Entry</button>
        </div>

        <div>
            <h2>Past Entries</h2>
            {len(entries) > 0 and
                <ul>
                    {[
                        <li key={jid(e)}>
                            <div>{e.text}</div>
                            <button onClick={lambda { remove(jid(e)); }}>Delete</button>
                        </li>
                        for e in entries
                    ]}
                </ul>
            or
                <p>No entries yet. Start writing!</p>
            }
        </div>
    </div>
}

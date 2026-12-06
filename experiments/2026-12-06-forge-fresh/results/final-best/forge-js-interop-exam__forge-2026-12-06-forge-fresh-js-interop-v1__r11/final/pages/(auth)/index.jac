import from store { Entry, add_entry, list_entries, delete_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        error: str = "",
        saving: bool = False;

    can with entry { load(); restore_draft(); }

    async def load {
        entries = await list_entries();
    }

    def restore_draft {
        draft: str | None = None;
        draft = localStorage.getItem("journal_draft");
        if draft is not None {
            text = draft;
        }
    }

    def save_draft {
        if text.strip() {
            localStorage.setItem("journal_draft", text);
        } else {
            localStorage.removeItem("journal_draft");
        }
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        saving = True;
        made: Entry | None = None;
        made = await add_entry(text);
        saving = False;
        if made is None {
            error = "Entry not added";
            return;
        }
        error = "";
        text = "";
        save_draft();
        await load();
    }

    async def remove(id: str) {
        await delete_entry(id);
        await load();
    }

    <div className="journal-container">
        <div className="new-entry">
            <h2>New Entry</h2>
            <form onSubmit={add}>
                <textarea placeholder="Start writing..."
                    value={text}
                    disabled={saving}
                    onChange={lambda (e: ChangeEvent) {
                        text = e.target.value;
                        save_draft();
                    }}
                    className="entry-textarea"/>
                <button type="submit" disabled={saving or not text.strip()} className="btn btn-primary">
                    {saving and "Saving..." or "Save Entry"}
                </button>
            </form>
            {error and <p className="error">{error}</p>}
        </div>

        <div className="entries-list">
            <h2>{len(entries)} Entries</h2>
            {len(entries) == 0 and <p className="no-entries">No entries yet. Start writing!</p>}
            <ul className="entries-ul">
                {[
                    <li key={jid(e)} className="entry-item">
                        <p className="entry-text">{e.text}</p>
                        <button onClick={lambda { remove(jid(e)); }} className="btn btn-delete">
                            Delete
                        </button>
                    </li>
                    for e in entries
                ]}
            </ul>
        </div>
    </div>
}

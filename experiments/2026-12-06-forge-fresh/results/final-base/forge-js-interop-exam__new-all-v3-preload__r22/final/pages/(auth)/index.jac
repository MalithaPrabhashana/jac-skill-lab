import from store { Entry, add_entry, list_entries, remove_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        error: str = "",
        saved: bool = False;

    can with entry {
        load_draft();
        load();
    }

    async def load {
        entries = await list_entries();
    }

    def load_draft {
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

    async def add_entry_handler {
        if not text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        created: Entry | None = None;
        created = await add_entry(text);
        if created is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        text = "";
        localStorage.removeItem("journal_draft");
        saved = True;
        await load();
    }

    async def delete_entry_handler(entry_id: str) {
        ok: bool = False;
        ok = await remove_entry(entry_id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    <div>
        <div>
            <textarea
                placeholder="Write your thoughts here..."
                value={text}
                onChange={lambda (e: ChangeEvent) {
                    text = e.target.value;
                    save_draft();
                }}
            />
            <div>
                <button id="save-entry-btn" onClick={lambda { add_entry_handler(); }}>
                    Save Entry
                </button>
                {saved and <span>✓ Saved</span>}
                {error and <span>{error}</span>}
            </div>
        </div>

        <div>
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p>No entries yet. Write your first one above!</p>}
            <div>
                {[
                    <div key={jid(e)}>
                        <p>{e.text}</p>
                        <button onClick={lambda { delete_entry_handler(jid(e)); }}>
                            Delete
                        </button>
                    </div>
                    for e in entries
                ]}
            </div>
        </div>
    </div>
}

import from store { Entry, add_entry, list_entries, remove_entry }

def:pub Journal -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        load_draft();
        load();
    }

    async def load_entries {
        entries = await list_entries();
    }

    def load_draft {
        saved: str | None = None;
        saved = localStorage.getItem("journal_draft");
        if saved is not None {
            draft = saved;
        }
    }

    def save_draft {
        localStorage.setItem("journal_draft", draft);
    }

    async def load {
        await load_entries();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        ts: int = int(Date.now());
        made = await add_entry(draft, ts);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        draft = "";
        save_draft();
        await load();
    }

    async def remove(id: str) {
        await remove_entry(id);
        await load();
    }

    def on_draft_change(e: ChangeEvent) {
        draft = e.target.value;
        save_draft();
    }

    def format_date(ts: int) -> str {
        d = Date(ts);
        return d.toLocaleDateString("en-US", {"year": "numeric", "month": "short", "day": "numeric", "hour": "2-digit", "minute": "2-digit"});
    }

    return <div>
        <style>{"""
            .journal-container { max-width: 800px; margin: 0 auto; padding: 2rem; }
            .entry-form { background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); margin-bottom: 2rem; }
            .entry-form form { display: flex; flex-direction: column; gap: 1rem; }
            .entry-form textarea { padding: 1rem; border: 1px solid #ddd; border-radius: 4px; font-size: 1rem; font-family: inherit; min-height: 120px; resize: vertical; }
            .entry-form button { padding: 0.75rem; background: #007bff; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; font-weight: bold; }
            .error-msg { color: #d32f2f; margin-top: 1rem; margin-bottom: 0; }
            .entries-section h2 { color: #333; margin-bottom: 1rem; }
            .no-entries { color: #666; text-align: center; padding: 2rem; }
            .entries-list { list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: 1rem; }
            .entry-item { background: white; padding: 1.5rem; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); border-left: 4px solid #007bff; }
            .entry-item > div { display: flex; justify-content: space-between; align-items: start; gap: 1rem; }
            .entry-content { flex: 1; }
            .entry-date { margin: 0 0 0.5rem 0; color: #666; font-size: 0.9rem; }
            .entry-text { margin: 0; color: #333; white-space: pre-wrap; word-wrap: break-word; }
            .delete-btn { padding: 0.5rem 1rem; background: #dc3545; color: white; border: none; border-radius: 4px; cursor: pointer; white-space: nowrap; flex-shrink: 0; }
        """}</style>
        <div className="journal-container">
            <div className="entry-form">
                <form onSubmit={add}>
                    <textarea placeholder="Start writing your entry..." value={draft}
                        onChange={on_draft_change}/>
                    <button type="submit">Save Entry</button>
                </form>
                {error and <p className="error-msg">{error}</p>}
            </div>

            <div className="entries-section">
                <h2>My Entries ({len(entries)})</h2>
                {len(entries) == 0 and <p className="no-entries">No entries yet. Start writing!</p>}
                {len(entries) > 0 and <ul className="entries-list">
                    {[
                        <li key={jid(e)} className="entry-item">
                            <div>
                                <div className="entry-content">
                                    <p className="entry-date">{format_date(e.created_at)}</p>
                                    <p className="entry-text">{e.text}</p>
                                </div>
                                <button className="delete-btn" onClick={lambda { remove(jid(e)); }}>Delete</button>
                            </div>
                        </li>
                        for e in entries
                    ]}
                </ul>}
            </div>
        </div>
    </div>;
}

import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    loc = useLocation();
    draft_key: str = "journal_draft";

    can with [loc.pathname] entry { load_draft(); load(); }

    def load_draft {
        saved: str | None = None;
        saved = localStorage.getItem(draft_key);
        draft = saved if saved else "";
    }

    def save_draft {
        localStorage.setItem(draft_key, draft);
    }

    def clear_draft {
        draft = "";
        localStorage.removeItem(draft_key);
    }

    async def load {
        entries = await list_entries();
    }

    async def save_entry(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        clear_draft();
        await load();
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    <div>
        <style>{"""
            .new-entry-box { margin-bottom: 30px; background: #f5f5f5; padding: 20px; border-radius: 8px; }
            .new-entry-box h2 { margin: 0 0 15px 0; font-size: 18px; }
            .new-entry-box textarea { width: 100%; min-height: 120px; padding: 10px; border: 1px solid #ddd; border-radius: 4px; font-family: system-ui; font-size: 14px; box-sizing: border-box; resize: vertical; }
            .button-group { margin-top: 10px; display: flex; gap: 10px; }
            .save-btn { background: #4CAF50; color: white; border: none; padding: 10px 20px; border-radius: 4px; cursor: pointer; }
            .save-btn:hover { background: #45a049; }
            .clear-btn { background: #999; color: white; border: none; padding: 10px 20px; border-radius: 4px; cursor: pointer; }
            .clear-btn:hover { background: #777; }
            .error-msg { color: #f44336; margin-top: 10px; font-size: 14px; }
            .entries-section h2 { margin: 0 0 15px 0; font-size: 18px; }
            .entry-card { margin-bottom: 15px; padding: 15px; background: white; border: 1px solid #ddd; border-radius: 4px; }
            .entry-text { margin: 0 0 10px 0; white-space: pre-wrap; line-height: 1.5; word-wrap: break-word; }
            .entry-footer { display: flex; justify-content: space-between; align-items: center; }
            .entry-date { font-size: 12px; color: #999; }
            .delete-btn { background: #f44336; color: white; border: none; padding: 6px 12px; border-radius: 4px; cursor: pointer; font-size: 12px; }
            .delete-btn:hover { background: #d32f2f; }
            .empty-msg { color: #999; text-align: center; padding: 20px; }
        """}</style>
        <div className="new-entry-box">
            <h2>New Entry</h2>
            <form onSubmit={save_entry}>
                <textarea value={draft}
                    onChange={lambda (e: ChangeEvent) { draft = e.target.value; save_draft(); }}
                    placeholder="Start writing... (saves automatically)"/>
                <div className="button-group">
                    <button type="submit" className="save-btn">
                        Save Entry
                    </button>
                    {draft and <button type="button" onClick={lambda { clear_draft(); }} className="clear-btn">
                        Clear Draft
                    </button>}
                </div>
            </form>
            {error and <p className="error-msg">{error}</p>}
        </div>

        <div className="entries-section">
            <h2>Past Entries ({len(entries)})</h2>
            {entries and [
                <div key={jid(e)} className="entry-card">
                    <p className="entry-text">{e.text}</p>
                    <div className="entry-footer">
                        <span className="entry-date">Entry</span>
                        <button onClick={lambda { delete_entry(jid(e)); }} className="delete-btn">
                            Delete
                        </button>
                    </div>
                </div>
                for e in entries
            ] or <p className="empty-msg">No entries yet. Write one to get started!</p>}
        </div>
    </div>
}

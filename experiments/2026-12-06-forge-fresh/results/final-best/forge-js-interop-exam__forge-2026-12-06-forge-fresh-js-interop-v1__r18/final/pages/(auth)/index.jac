import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    loc = useLocation();
    draft_key: str = "journal_draft";

    can with [loc.pathname] entry { load(); }

    async def load {
        entries = await list_entries();
        saved_draft: str | None = None;
        saved_draft = localStorage.getItem(draft_key);
        if saved_draft {
            draft = saved_draft;
        }
    }

    async def add_entry_handler {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        timestamp: int = int(Date.now() / 1000);
        made: Entry | None = None;
        made = await add_entry(draft, timestamp);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        draft = "";
        localStorage.removeItem(draft_key);
        error = "";
        await load();
    }

    async def remove_handler(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    def autosave_draft {
        if draft.strip() {
            localStorage.setItem(draft_key, draft);
        } else {
            localStorage.removeItem(draft_key);
        }
    }

    <div style={{ maxWidth: "600px", margin: "0 auto" }}>
        <h2>My Journal</h2>

        <div style={{ marginBottom: "20px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <h3 style={{ marginTop: "0" }}>New Entry</h3>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; autosave_draft(); }}
                placeholder="Write your thoughts here... (automatically saved)"
                style={{ width: "100%", height: "120px", padding: "10px", fontSize: "16px", fontFamily: "inherit", border: "1px solid #ccc", borderRadius: "4px", boxSizing: "border-box" }}/>
            <button onClick={lambda { add_entry_handler(); }} style={{ marginTop: "10px", padding: "10px 20px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}>Save Entry</button>
        </div>

        {error and <p style={{ color: "red" }}>{error}</p>}

        <div>
            <h3>Entries ({len(entries)})</h3>
            {len(entries) > 0 and
                <ul style={{ listStyle: "none", padding: "0" }}>
                    {[
                        <li key={jid(e)} style={{ marginBottom: "15px", padding: "15px", backgroundColor: "#f9f9f9", border: "1px solid #eee", borderRadius: "4px" }}>
                            <p style={{ margin: "0 0 10px 0", whiteSpace: "pre-wrap" }}>{e.text}</p>
                            <small style={{ color: "#666" }}>
                                {Date(e.created_at * 1000).toLocaleString()}
                            </small>
                            <button onClick={lambda { remove_handler(jid(e)); }} style={{ marginLeft: "10px", padding: "5px 10px", cursor: "pointer", backgroundColor: "#ff4444", color: "white", border: "none", borderRadius: "4px" }}>Delete</button>
                        </li>
                        for e in entries
                    ]}
                </ul>
            }
            {len(entries) == 0 and
                <p style={{ color: "#999" }}>No entries yet. Start writing!</p>
            }
        </div>
    </div>
}

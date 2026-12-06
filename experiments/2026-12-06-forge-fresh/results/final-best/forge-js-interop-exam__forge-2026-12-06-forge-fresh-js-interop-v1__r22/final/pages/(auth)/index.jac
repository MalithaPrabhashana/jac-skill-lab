import from "@jac/runtime" { ChangeEvent }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        saving: bool = False,
        error: str = "";

    draft_key: str = "journal_draft";

    can with entry {
        load_entries();
        load_draft();
        setup_auto_save();
    }

    async def load_entries {
        entries = await list_entries();
    }

    def load_draft {
        stored: str | None = None;
        stored = localStorage.getItem(draft_key);
        if stored is not None {
            draft = stored;
        }
    }

    def setup_auto_save {
        setInterval(lambda { auto_save_draft(); }, 2000);
    }

    def auto_save_draft {
        if draft {
            localStorage.setItem(draft_key, draft);
        }
    }

    async def add_entry_handler(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Please write something before saving";
            return;
        }
        saving = True;
        error = "";
        result: Entry | None = None;
        result = await add_entry(draft, int(Date.now() / 1000));
        saving = False;
        if result is None {
            error = "Failed to add entry";
            return;
        }
        draft = "";
        localStorage.removeItem(draft_key);
        await load_entries();
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok {
            await load_entries();
        }
    }

    <div>
        <div style={{ marginBottom: "30px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <form onSubmit={add_entry_handler}>
                <textarea value={draft}
                    onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}
                    placeholder="Write your journal entry here... (auto-saved every 2 seconds)"
                    style={{ width: "100%", minHeight: "150px", padding: "10px", fontFamily: "system-ui", fontSize: "14px", boxSizing: "border-box", borderRadius: "4px", border: "1px solid #ddd" }}
                    disabled={saving}/>
                <button type="submit" style={{ marginTop: "10px", padding: "10px 20px", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "16px" }} disabled={saving}>
                    {saving and "Saving..." or "Save Entry"}
                </button>
            </form>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </div>

        <div>
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p style={{ color: "#999" }}>No entries yet. Start writing!</p>}
            {len(entries) > 0 and <ul style={{ listStyle: "none", padding: "0" }}>
                {[
                    <li key={jid(e)} style={{ marginBottom: "15px", padding: "15px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#fafafa" }}>
                        <p style={{ margin: "0 0 10px 0", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>{e.text}</p>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                            <small style={{ color: "#999" }}>{format_date(e.created_at)}</small>
                            <button onClick={lambda { delete_entry(jid(e)); }} style={{ padding: "5px 10px", backgroundColor: "#dc3545", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Delete</button>
                        </div>
                    </li>
                    for e in entries
                ]}
            </ul>}
        </div>
    </div>
}

def format_date(timestamp: int) -> str {
    d = Date(timestamp * 1000);
    return d.toLocaleDateString() + " " + d.toLocaleTimeString();
}

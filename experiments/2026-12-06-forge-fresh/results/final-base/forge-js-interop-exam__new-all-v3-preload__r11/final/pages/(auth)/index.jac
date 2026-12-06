import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    def load_draft {
        d: str | None = None;
        d = localStorage.getItem("journalDraft");
        if d is not None { draft = d; }
    }

    def save_draft {
        localStorage.setItem("journalDraft", draft);
    }

    def clear_draft {
        draft = "";
        localStorage.removeItem("journalDraft");
    }

    async def load {
        load_draft();
        entries = await list_entries();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Entry cannot be empty";
            return;
        }
        error = "";
        clear_draft();
        await load();
    }

    async def remove(id: str) {
        await remove_entry(id);
        await load();
    }

    <div style={{ maxWidth: "600px", margin: "0 auto", padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        <h1>My Journal</h1>

        <form onSubmit={add} style={{ marginBottom: "30px" }}>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                placeholder="Write an entry..."
                style={{ width: "100%", height: "120px", padding: "8px", border: "1px solid #ccc",
                         borderRadius: "4px", fontFamily: "inherit", fontSize: "14px", boxSizing: "border-box" }}/>
            <button type="submit"
                style={{ marginTop: "10px", padding: "8px 16px", cursor: "pointer", backgroundColor: "#0066cc",
                         color: "white", border: "none", borderRadius: "4px" }}>
                Save Entry
            </button>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </form>

        <div>
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p style={{ color: "#999" }}>No entries yet. Start writing!</p>}
            {len(entries) > 0 and <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
                {[
                    <div key={jid(e)} style={{ padding: "12px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#f9f9f9" }}>
                        <p style={{ margin: "0 0 8px 0", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>
                            {e.text}
                        </p>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                            <small style={{ color: "#999" }}>
                                {str(Date(e.created_at * 1000)).split("GMT")[0]}
                            </small>
                            <button onClick={lambda { remove(jid(e)); }}
                                style={{ padding: "4px 8px", cursor: "pointer", backgroundColor: "#ff4444",
                                         color: "white", border: "none", borderRadius: "3px", fontSize: "12px" }}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for e in entries
                ]}
            </div>}
        </div>
    </div>
}

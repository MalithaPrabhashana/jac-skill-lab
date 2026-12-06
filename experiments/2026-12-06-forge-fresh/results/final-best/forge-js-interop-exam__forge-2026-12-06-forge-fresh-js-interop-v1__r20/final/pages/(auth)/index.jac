import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        title: str = "",
        error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        entries = await list_entries();
        saved_draft = localStorage.getItem("journal_draft");
        if saved_draft {
            draft = saved_draft;
        }
    }

    def save_draft {
        if draft.strip() {
            localStorage.setItem("journal_draft", draft);
        } else {
            localStorage.removeItem("journal_draft");
        }
    }

    async def publish {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        error = "";
        made: Entry | None = None;
        ts: int = Date.now() as int;
        made = await add_entry(draft, ts);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        draft = "";
        title = "";
        localStorage.removeItem("journal_draft");
        await load();
    }

    async def remove(entry_id: str) {
        ok = await delete_entry(entry_id);
        if ok {
            await load();
        }
    }

    def format_date(ts: int) -> str {
        d = Date(ts);
        return (d.toLocaleDateString() as str) + " " + (d.toLocaleTimeString() as str);
    }

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <div style={{ marginBottom: "2rem", padding: "1rem", border: "1px solid #ddd", borderRadius: "4px" }}>
            <h3 style={{ marginTop: 0 }}>What's on your mind?</h3>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                placeholder="Start writing... (auto-saved)"
                style={{ width: "100%", minHeight: "150px", padding: "0.5rem", fontFamily: "inherit", boxSizing: "border-box", borderRadius: "4px", border: "1px solid #ccc" }}/>
            <button onClick={lambda { publish(); }}
                style={{ marginTop: "0.5rem", padding: "0.5rem 1rem", cursor: "pointer" }}>
                Publish
            </button>
            {error and <p style={{ color: "red", marginTop: "0.5rem" }}>{error}</p>}
        </div>

        <div>
            <h3>Past Entries ({len(entries)})</h3>
            {len(entries) == 0 and <p style={{ color: "#999" }}>No entries yet. Write your first one above!</p>}
            {[
                <div key={jid(e)} style={{ marginBottom: "1.5rem", padding: "1rem", border: "1px solid #eee", borderRadius: "4px", backgroundColor: "#fafafa" }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start" }}>
                        <div style={{ flex: 1 }}>
                            {e.title and <h4 style={{ margin: "0 0 0.5rem 0" }}>{e.title}</h4>}
                            <p style={{ margin: "0 0 0.5rem 0", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>{e.content}</p>
                            <small style={{ color: "#666" }}>{format_date(e.created_at)}</small>
                        </div>
                        <button onClick={lambda { remove(jid(e)); }}
                            style={{ padding: "0.25rem 0.5rem", cursor: "pointer", marginLeft: "1rem" }}>
                            Delete
                        </button>
                    </div>
                </div>
                for e in entries
            ]}
        </div>
    </div>
}

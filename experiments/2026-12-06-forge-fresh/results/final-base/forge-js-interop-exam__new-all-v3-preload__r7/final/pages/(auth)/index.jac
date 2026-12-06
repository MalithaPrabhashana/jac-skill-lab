import from store { Entry, add_entry, list_entries, remove_entry }
import from "@jac/runtime" { useEffect }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        load_entries();
        load_draft();
    }

    can with [draft] entry {
        save_draft();
    }

    async def load_entries {
        entries = await list_entries();
        entries.sort(key=lambda (e: Entry) -> float { return -e.created_at; });
    }

    async def add_entry_handler(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Please write something";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        draft = "";
        clear_draft();
        await load_entries();
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok {
            await load_entries();
        }
    }

    def save_draft {
        localStorage.setItem("journal_draft", draft);
    }

    def load_draft {
        d: str | None = None;
        d = localStorage.getItem("journal_draft");
        if d {
            draft = d;
        }
    }

    def clear_draft {
        localStorage.removeItem("journal_draft");
    }

    def format_date(ts: float) -> str {
        d = Date(ts * 1000);
        return d.toLocaleString();
    }

    <div style={{"maxWidth": "800px", "margin": "0 auto"}}>
        <div style={{"marginBottom": "2rem"}}>
            <form onSubmit={add_entry_handler} style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                <textarea placeholder="Start writing your entry..." value={draft}
                    onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}
                    style={{"padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "1rem", "minHeight": "150px", "resize": "vertical"}}/>
                <div style={{"display": "flex", "gap": "1rem"}}>
                    <button type="submit" style={{"padding": "0.5rem 1rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
                        Save Entry
                    </button>
                    {draft.strip() and <span style={{"color": "#999", "padding": "0.5rem"}}>💾 Auto-saving...</span>}
                </div>
                {error and <p style={{"color": "red"}}>{error}</p>}
            </form>
        </div>

        <div>
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p style={{"color": "#999"}}>No entries yet. Start writing!</p>}
            {len(entries) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(e)} style={{"marginBottom": "1.5rem", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderRadius": "4px", "borderLeft": "4px solid #007bff"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
                            <small style={{"color": "#666"}}>{format_date(e.created_at)}</small>
                            <button onClick={lambda { delete_entry(jid(e)); }}
                                style={{"padding": "0.25rem 0.5rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "0.9rem"}}>
                                Delete
                            </button>
                        </div>
                        <p style={{"margin": "0.5rem 0", "whiteSpace": "preWrap", "lineHeight": "1.6"}}>{e.text}</p>
                    </li>
                    for e in entries
                ]}
            </ul>}
        </div>
    </div>
}

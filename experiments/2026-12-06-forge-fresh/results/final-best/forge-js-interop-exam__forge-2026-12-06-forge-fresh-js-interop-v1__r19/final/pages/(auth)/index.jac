import from "@jac/runtime" { useNavigate, jacLogout }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "",
        loading: bool = False;

    draft_key: str = "journal_draft";

    can with entry {
        draft = localStorage.getItem(draft_key) or "";
        load_entries();
    }

    def save_draft {
        localStorage.setItem(draft_key, draft);
    }

    async def load_entries {
        entries = await list_entries();
    }

    async def add {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        loading = True;
        made: Entry | None = None;
        made = await add_entry(draft);
        loading = False;
        if made is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        draft = "";
        localStorage.removeItem(draft_key);
        await load_entries();
    }

    async def remove_one(id: str) {
        loading = True;
        ok: bool = False;
        ok = await remove_entry(id);
        loading = False;
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load_entries();
    }

    <div style={{"padding": "20px", "fontFamily": "system-ui, sans-serif"}}>
        <h1>My Journal</h1>
        <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; save_draft(); }}
                placeholder="Write your thoughts here... Your draft is automatically saved."
                style={{"width": "100%", "minHeight": "120px", "padding": "10px", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ddd"}}/>
            <div style={{"marginTop": "10px"}}>
                <button onClick={lambda { add(); }} disabled={loading} style={{"padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>Save Entry</button>
            </div>
        </div>
        {error and <p style={{"color": "#cc0000", "marginBottom": "20px"}}>{error}</p>}
        <div>
            <h2>Past Entries</h2>
            {<ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(e)} style={{"padding": "15px", "marginBottom": "10px", "backgroundColor": "#f9f9f9", "borderLeft": "4px solid #0066cc", "borderRadius": "4px"}}>
                        <p style={{"margin": "0 0 10px 0", "lineHeight": "1.5"}}>{e.text}</p>
                        <button onClick={lambda { remove_one(jid(e)); }} disabled={loading} style={{"padding": "6px 12px", "cursor": "pointer", "backgroundColor": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "12px"}}>Delete</button>
                    </li>
                    for e in entries
                ]}
            </ul> if entries else <p style={{"color": "#666"}}>No entries yet. Write something to get started!</p>}
        </div>
    </div>
}

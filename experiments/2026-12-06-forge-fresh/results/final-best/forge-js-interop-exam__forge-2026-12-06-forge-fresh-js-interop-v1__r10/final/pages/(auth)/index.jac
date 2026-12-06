import from "@jac/runtime" { useLocation }
import from store { JournalEntry, add_entry, list_entries, remove_entry }

def:pub HomePage -> JsxPage {
    has entries: list[JournalEntry] = [],
        draft: str = "",
        error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry {
        load_draft();
        load();
    }

    def load_draft {
        try {
            saved: str | None = None;
            saved = localStorage.getItem("journal_draft");
            if saved is not None {
                draft = saved;
            }
        } except Exception as e {
        }
    }

    def save_draft {
        try {
            localStorage.setItem("journal_draft", draft);
        } except Exception as e {
        }
    }

    def clear_draft {
        draft = "";
        try {
            localStorage.removeItem("journal_draft");
        } except Exception as e {
        }
    }

    async def load {
        entries_list: list[JournalEntry] = [];
        entries_list = await list_entries();
        entries = entries_list;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: JournalEntry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Entry must not be empty";
            return;
        }
        error = "";
        clear_draft();
        await load();
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok {
            await load();
        }
    }

    def format_date(ts: int) -> str {
        date_obj: any = Date(ts * 1000);
        return date_obj.toLocaleDateString() + " " + date_obj.toLocaleTimeString();
    }

    <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
        <form onSubmit={lambda (e: FormEvent) {
            add(e);
            save_draft();
        }} style={{"marginBottom": "30px"}}>
            <textarea
                placeholder="Write your entry here..."
                value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                style={{
                    "width": "100%",
                    "minHeight": "150px",
                    "padding": "10px",
                    "fontSize": "16px",
                    "fontFamily": "sans-serif",
                    "border": "1px solid #ddd",
                    "borderRadius": "4px",
                    "boxSizing": "border-box"
                }}
            />
            <div style={{"marginTop": "10px", "display": "flex", "gap": "10px"}}>
                <button type="submit" style={{"flex": "1", "padding": "10px"}}>Save Entry</button>
                <button type="button" onClick={lambda { clear_draft(); }} style={{"padding": "10px"}}>Clear</button>
            </div>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}

        <div>
            <h3>Past Entries ({len(entries)})</h3>
            {len(entries) == 0 and <p style={{"color": "#999"}}>No entries yet. Start writing!</p>}
            {[
                <div key={jid(e)} style={{
                    "marginBottom": "20px",
                    "padding": "15px",
                    "border": "1px solid #ddd",
                    "borderRadius": "4px",
                    "backgroundColor": "#f9f9f9"
                }}>
                    <div style={{"fontSize": "12px", "color": "#666", "marginBottom": "8px"}}>
                        {format_date(e.created)}
                    </div>
                    <p style={{"margin": "0 0 10px 0", "lineHeight": "1.6", "whiteSpace": "pre-wrap"}}>
                        {e.text}
                    </p>
                    <button onClick={lambda { delete_entry(jid(e)); }} style={{
                        "padding": "5px 10px",
                        "fontSize": "14px",
                        "color": "#d32f2f",
                        "border": "1px solid #d32f2f",
                        "background": "white",
                        "borderRadius": "4px",
                        "cursor": "pointer"
                    }}>Delete</button>
                </div>
                for e in entries
            ]}
        </div>
    </div>
}

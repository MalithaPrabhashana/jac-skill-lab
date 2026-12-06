import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, delete_entry }

def format_date(ts: int) -> str {
    d = Date(ts);
    return d.toLocaleDateString() + " " + d.toLocaleTimeString();
}

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry {
        saved: str | None = None;
        if localStorage.getItem("journal_draft") is not None {
            saved = localStorage.getItem("journal_draft");
            if saved is not None { text = saved; }
        }
        load();
    }

    async def load {
        entries = await list_entries();
        error = "";
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        ts: int = int(Date.now());
        made: Entry | None = None;
        made = await add_entry(text, ts);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        text = "";
        localStorage.removeItem("journal_draft");
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load();
        } else {
            error = "Failed to delete entry";
        }
    }

    def on_text_change(e: ChangeEvent) {
        text = e.target.value;
        localStorage.setItem("journal_draft", text);
    }

    <div>
        <h2>My Journal</h2>
        <form onSubmit={add} style={{"marginBottom": "20px"}}>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea
                    placeholder="Write your thoughts here..."
                    value={text}
                    onChange={on_text_change}
                    style={{"padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "inherit", "minHeight": "100px", "resize": "vertical"}}/>
                <button type="submit" style={{"padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Save Entry
                </button>
            </div>
        </form>
        {error and <p style={{"color": "red", "marginBottom": "10px"}}>{error}</p>}
        <div style={{"marginTop": "20px"}}>
            <h3>Past Entries ({len(entries)})</h3>
            {len(entries) > 0 and
                <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                    {[
                        <div key={jid(e)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": "#f9f9f9"}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                                <span style={{"fontSize": "0.9em", "color": "#666"}}>{format_date(e.created_at)}</span>
                                <button onClick={lambda { remove(jid(e)); }} style={{"padding": "5px 10px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>
                                    Delete
                                </button>
                            </div>
                            <p style={{"margin": "0", "whiteSpace": "pre-wrap"}}>{e.text}</p>
                        </div>
                        for e in entries
                    ]}
                </div>
            }
            {len(entries) == 0 and
                <p style={{"color": "#999"}}>No entries yet. Start writing above!</p>
            }
        </div>
    </div>
}

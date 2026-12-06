import from store { Entry, add_entry, list_entries, delete_entry }

def format_date(ts: int) -> str {
    d = Date(ts * 1000);
    opts: any = {"month": "short", "day": "numeric", "year": "numeric", "hour": "2-digit", "minute": "2-digit"};
    return d.toLocaleDateString("en-US", opts);
}

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        saved_draft = localStorage.getItem("journal_draft");
        if saved_draft {
            draft = saved_draft;
        }
        load();
    }

    async def load {
        entries = await list_entries();
    }

    def save_draft {
        if draft {
            localStorage.setItem("journal_draft", draft);
        }
    }

    def clear_draft {
        draft = "";
        localStorage.removeItem("journal_draft");
    }

    async def add_entry_handler(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        clear_draft();
        error = "";
        await load();
    }

    async def delete_entry_handler(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    def on_draft_change(e: ChangeEvent) {
        draft = e.target.value;
        save_draft();
    }

    <div>
        <div style={{"backgroundColor": "#f8f9fa", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": "0", "marginBottom": "15px"}}>✍️ Write an Entry</h2>
            <form onSubmit={add_entry_handler}>
                <textarea value={draft}
                    onChange={on_draft_change}
                    placeholder="Start typing... Your draft is automatically saved."
                    style={{"width": "100%", "minHeight": "150px", "padding": "12px", "borderRadius": "4px", "border": "1px solid #ddd", "fontSize": "14px", "fontFamily": "system-ui", "boxSizing": "border-box", "resize": "vertical"}}/>
                <div style={{"display": "flex", "gap": "10px", "marginTop": "15px"}}>
                    <button type="submit"
                        style={{"padding": "10px 20px", "backgroundColor": "#51cf66", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Save Entry
                    </button>
                    {draft and <button type="button" onClick={lambda { clear_draft(); }}
                        style={{"padding": "10px 20px", "backgroundColor": "#868e96", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Clear Draft
                    </button>}
                </div>
            </form>
            {error and <p style={{"color": "#ff6b6b", "marginTop": "10px", "marginBottom": "0"}}>{error}</p>}
        </div>

        <div>
            <h2 style={{"marginBottom": "15px"}}>📚 Past Entries</h2>
            {entries and len(entries) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(e)} style={{"marginBottom": "15px", "padding": "15px", "backgroundColor": "#fff", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                            <span style={{"fontSize": "12px", "color": "#666"}}>{format_date(e.created_at)}</span>
                            <button onClick={lambda { delete_entry_handler(jid(e)); }}
                                style={{"padding": "5px 10px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>
                                Delete
                            </button>
                        </div>
                        <p style={{"margin": "0", "lineHeight": "1.6", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>{e.text}</p>
                    </li>
                    for e in entries
                ]}
            </ul>}
            {(not entries or len(entries) == 0) and <p style={{"color": "#999", "fontStyle": "italic"}}>No entries yet. Start writing one above!</p>}
        </div>
    </div>
}

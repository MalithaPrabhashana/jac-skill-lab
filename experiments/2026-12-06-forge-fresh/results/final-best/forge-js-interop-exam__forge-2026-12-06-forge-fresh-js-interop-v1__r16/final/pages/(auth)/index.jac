import from store { Entry, add_entry, list_entries, delete_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    draft_key = "journal_draft";

    can with entry {
        load_draft();
        load();
    }

    def load_draft {
        stored: str | None = None;
        stored = localStorage.getItem(draft_key);
        if stored is not None {
            draft = stored;
        }
    }

    async def load {
        entries = await list_entries();
    }

    def save_draft {
        localStorage.setItem(draft_key, draft);
    }

    def on_draft_change(e: ChangeEvent) {
        draft = e.target.value;
        save_draft();
    }

    async def submit_entry {
        error = "";
        result: Entry | None = None;
        result = await add_entry(draft);
        if result is None {
            error = "Entry cannot be empty";
            return;
        }
        draft = "";
        localStorage.removeItem(draft_key);
        await load();
    }

    async def delete_it(entry_id: str) {
        ok: bool = False;
        ok = await delete_entry(entry_id);
        if ok {
            await load();
        }
    }

    def format_date(timestamp: int) -> str {
        date_obj = Date(timestamp * 1000);
        return date_obj.toLocaleDateString() + " " + date_obj.toLocaleTimeString([], {"hour": "2-digit", "minute": "2-digit"});
    }

    <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
            <h2>Write Entry</h2>
            <textarea
                placeholder="What's on your mind? Your draft auto-saves."
                value={draft}
                onChange={lambda (e: ChangeEvent) { on_draft_change(e); }}
                style={{"width": "100%", "minHeight": "150px", "padding": "10px", "fontFamily": "system-ui", "fontSize": "16px", "boxSizing": "border-box"}}/>
            <div style={{"marginTop": "10px"}}>
                <button onClick={lambda { submit_entry(); }} style={{"padding": "10px 20px", "fontSize": "16px"}}>Save Entry</button>
                {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
            </div>
        </div>

        <div>
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p style={{"color": "#666"}}>No entries yet. Start by writing one above.</p>}
            {len(entries) > 0 and <ul style={{"listStyle": "none", "padding": 0}}>
                {[
                    <li key={jid(e)} style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #eee", "borderRadius": "5px", "backgroundColor": "#f9f9f9"}}>
                        <div style={{"fontSize": "12px", "color": "#666", "marginBottom": "10px"}}>
                            {format_date(e.created)}
                        </div>
                        <div style={{"whiteSpace": "preWrap", "wordWrap": "breakWord", "marginBottom": "10px"}}>
                            {e.text}
                        </div>
                        <button onClick={lambda { delete_it(jid(e)); }} style={{"padding": "5px 10px", "fontSize": "14px", "color": "red", "border": "1px solid red", "backgroundColor": "transparent", "borderRadius": "3px", "cursor": "pointer"}}>Delete</button>
                    </li>
                    for e in entries
                ]}
            </ul>}
        </div>
    </div>
}

import from "@jac/runtime" { useNavigate, jacLogout }
import from store { Entry, add_entry, list_entries, delete_entry, set_draft, get_draft, clear_draft }

def:pub JournalPage -> JsxPage {
    has draft: str = "",
        entries: list[Entry] = [],
        saving: bool = False,
        error: str = "";

    has saveTimer: int | None = None;

    can with entry {
        load_draft();
        load();
    }

    async def load_draft {
        draft = await get_draft() or "";
    }

    async def load {
        entries = await list_entries();
    }

    async def save_draft_to_server {
        await set_draft(draft);
    }

    async def save_entry {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        saving = True;
        error = "";
        result: Entry | None = None;
        result = await add_entry(draft);
        if result is None {
            error = "Failed to save entry";
            saving = False;
            return;
        }
        draft = "";
        await clear_draft();
        saving = False;
        await load();
    }

    async def remove_entry(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load();
        }
    }

    async def on_draft_change(text: str) {
        draft = text;
        await save_draft_to_server();
    }

    button_disabled = saving or not draft.strip();

    <div>
        <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "5px"}}>
            <h2>Write a new entry</h2>
            <textarea
                value={draft}
                onChange={lambda (e: ChangeEvent) { on_draft_change(e.target.value); }}
                placeholder="Start writing..."
                style={{"width": "100%", "minHeight": "150px", "padding": "10px", "fontFamily": "system-ui", "fontSize": "14px", "boxSizing": "border-box", "borderRadius": "3px", "border": "1px solid #ddd"}}/>
            <div style={{"marginTop": "10px"}}>
                <button
                    onClick={lambda { save_entry(); }}
                    disabled={button_disabled}
                    style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>
                    {"Saving..." if saving else "Save Entry"}
                </button>
                {draft and not saving and <span style={{"marginLeft": "10px", "color": "#999", "fontSize": "12px"}}>Draft saved</span>}
            </div>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            <h2>Past entries ({len(entries)})</h2>
            {len(entries) == 0 and <p style={{"color": "#999"}}>No entries yet. Start writing!</p>}
            {len(entries) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(e)} style={{"marginBottom": "15px", "padding": "15px", "backgroundColor": "#f9f9f9", "borderLeft": "3px solid #4CAF50", "borderRadius": "3px"}}>
                        <p style={{"margin": "0 0 10px 0", "whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{e.text}</p>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <small style={{"color": "#999"}}>{"(saved)" if True else ""}</small>
                            <button
                                onClick={lambda { remove_entry(jid(e)); }}
                                style={{"padding": "5px 10px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "12px"}}>
                                Delete
                            </button>
                        </div>
                    </li>
                    for e in entries
                ]}
            </ul>}
        </div>
    </div>
}
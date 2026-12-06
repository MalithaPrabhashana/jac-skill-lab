import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry {
        draft = get_draft_from_storage();
        load_entries();
    }

    async def load_entries {
        entries = await list_entries();
    }

    async def add {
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
        error = "";
        draft = "";
        clear_draft_from_storage();
        await load_entries();
    }

    async def remove(id: str) {
        await delete_entry(id);
        await load_entries();
    }

    return <div style={{"maxWidth": "800px", "margin": "0 auto", "padding": "2rem", "fontFamily": "system-ui, sans-serif"}}>
        <div style={{"marginBottom": "2rem", "borderBottom": "2px solid #ddd", "paddingBottom": "1.5rem"}}>
            <h2 style={{"marginTop": "0"}}>Write a new entry</h2>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; save_draft_to_storage(e.target.value); }}
                placeholder="What's on your mind today?"
                style={{"width": "100%", "minHeight": "150px", "padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "system-ui, sans-serif", "fontSize": "1rem", "boxSizing": "border-box"}}/>
            {error and <p style={{"color": "red", "marginTop": "0.5rem"}}>{error}</p>}
            <button onClick={lambda { add(); }}
                style={{"marginTop": "1rem", "padding": "0.75rem 1.5rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
                Save entry
            </button>
        </div>

        <div>
            <h2>Your entries ({len(entries)})</h2>
            {len(entries) == 0 and <p style={{"color": "#999"}}>No entries yet. Start writing!</p>}
            <div>
                {[
                    <div key={jid(e)} style={{"marginBottom": "1.5rem", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderRadius": "4px", "borderLeft": "4px solid #4CAF50"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "0.5rem"}}>
                            <small style={{"color": "#666"}}>{e.formatted_at}</small>
                            <button onClick={lambda { remove(jid(e)); }}
                                style={{"padding": "0.25rem 0.75rem", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "0.9rem"}}>
                                Delete
                            </button>
                        </div>
                        <p style={{"margin": "0.5rem 0", "whiteSpace": "preWrap", "lineHeight": "1.6"}}>{e.text}</p>
                    </div>
                    for e in entries
                ]}
            </div>
        </div>
    </div>;
}

def get_draft_from_storage() -> str {
    draft: str = "";
    return draft;
}

def save_draft_to_storage(text: str) {
    return;
}

def clear_draft_from_storage() {
    return;
}

import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        draft_text: str = "",
        error: str = "";

    loc = useLocation();
    draft_key: str = "journal_draft";

    can with [loc.pathname] entry { load_journal(); }

    async def load_journal {
        entries = await list_entries();
        draft: str | None = None;
        draft = localStorage.getItem(draft_key);
        if draft is not None {
            draft_text = draft;
        } else {
            draft_text = "";
        }
    }

    def save_draft {
        localStorage.setItem(draft_key, draft_text);
    }

    async def add_new_entry {
        if not draft_text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(draft_text);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        draft_text = "";
        localStorage.removeItem(draft_key);
        await load_journal();
    }

    async def delete_entry_by_id(entry_id: str) {
        ok: bool = False;
        ok = await delete_entry(entry_id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load_journal();
    }

    <div style={{"maxWidth": "600px", "margin": "0 auto", "padding": "2em"}}>
        <div style={{"marginBottom": "2em", "padding": "1em", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <h2>Write a new entry</h2>
            <p style={{"fontSize": "0.9em", "color": "#666"}}>{draft_text and "✓ Draft saved"}</p>
            <textarea
                placeholder="What's on your mind?"
                value={draft_text}
                onChange={lambda (e: ChangeEvent) {
                    draft_text = e.target.value;
                    save_draft();
                }}
                style={{
                    "width": "100%",
                    "minHeight": "120px",
                    "padding": "0.75em",
                    "fontSize": "1em",
                    "border": "1px solid #ccc",
                    "borderRadius": "4px",
                    "fontFamily": "monospace",
                    "boxSizing": "borderBox"
                }}
            />
            {error and <p style={{"color": "red", "marginTop": "0.5em"}}>{error}</p>}
            <button
                onClick={lambda { add_new_entry(); }}
                style={{
                    "marginTop": "1em",
                    "padding": "0.75em 1.5em",
                    "fontSize": "1em",
                    "backgroundColor": "#007bff",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "4px",
                    "cursor": "pointer"
                }}
            >Save entry</button>
        </div>

        <div>
            <h2>Your entries ({len(entries)})</h2>
            {len(entries) == 0 and <p style={{"color": "#666"}}>No entries yet. Start writing!</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li
                        key={jid(e)}
                        style={{
                            "marginBottom": "1em",
                            "padding": "1em",
                            "backgroundColor": "#f9f9f9",
                            "borderLeft": "4px solid #007bff",
                            "borderRadius": "4px"
                        }}
                    >
                        <p style={{"margin": "0 0 0.5em 0", "whiteSpace": "preWrap", "lineHeight": "1.5"}}>{e.text}</p>
                        <div style={{"display": "flex", "justifyContent": "spaceBetween", "alignItems": "center"}}>
                            <span style={{"fontSize": "0.85em", "color": "#999"}}>Entry</span>
                            <button
                                onClick={lambda { delete_entry_by_id(jid(e)); }}
                                style={{
                                    "padding": "0.5em 1em",
                                    "fontSize": "0.9em",
                                    "backgroundColor": "#dc3545",
                                    "color": "white",
                                    "border": "none",
                                    "borderRadius": "4px",
                                    "cursor": "pointer"
                                }}
                            >Delete</button>
                        </div>
                    </li>
                    for e in entries
                ]}
            </ul>
        </div>
    </div>
}

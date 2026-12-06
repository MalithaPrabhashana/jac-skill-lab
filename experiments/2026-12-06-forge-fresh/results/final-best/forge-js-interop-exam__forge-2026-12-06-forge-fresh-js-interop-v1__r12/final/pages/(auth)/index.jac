import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, delete_entry }

def EntryItem(item: Entry, onDelete: Callable[[], None]) -> JsxElement {
    date_str: str = Date(item.created_at).toLocaleString();
    <div style={{
        "padding": "1rem",
        "backgroundColor": "#f9f9f9",
        "borderRadius": "4px",
        "border": "1px solid #eee"
    }}>
        <p style={{"margin": "0 0 0.5rem 0", "whiteSpace": "preWrap"}}>{item.text}</p>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <small style={{"color": "#999"}}>{date_str}</small>
            <button
                onClick={lambda { onDelete(); }}
                style={{"padding": "0.25rem 0.75rem", "cursor": "pointer", "color": "red"}}
            >
                Delete
            </button>
        </div>
    </div>
}

def:pub JournalPage -> JsxPage {
    has text: str = "",
        entries: list[Entry] = [],
        error: str = "",
        success: str = "";

    loc = useLocation();
    draft_key: str = "journal_draft";

    can with [loc.pathname] entry { load_entries(); }

    def load_draft {
        stored: str | None = None;
        stored = localStorage.getItem(draft_key);
        if stored is not None {
            text = stored;
        }
    }

    def save_draft {
        localStorage.setItem(draft_key, text);
    }

    def clear_draft {
        localStorage.removeItem(draft_key);
    }

    async def load_entries {
        entries_list: list[Entry] = [];
        entries_list = await list_entries();
        entries = entries_list;
        load_draft();
    }

    async def add {
        if not text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        result: Entry | None = None;
        result = await add_entry(text);
        if result is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        success = "Entry saved!";
        text = "";
        clear_draft();
        await load_entries();
        setTimeout(lambda { success = ""; }, 2000);
    }

    async def remove(entry_id: str) {
        ok: bool = False;
        ok = await delete_entry(entry_id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load_entries();
    }

    <div>
        <div style={{"marginBottom": "2rem"}}>
            <h2>Write Entry</h2>
            <textarea
                placeholder="What's on your mind?"
                value={text}
                onChange={lambda (e: ChangeEvent) {
                    text = e.target.value;
                    save_draft();
                    error = "";
                }}
                style={{
                    "width": "100%",
                    "minHeight": "120px",
                    "padding": "0.5rem",
                    "fontSize": "1rem",
                    "fontFamily": "inherit",
                    "borderRadius": "4px",
                    "border": "1px solid #ccc"
                }}
            />
            <div style={{"display": "flex", "gap": "0.5rem", "marginTop": "0.5rem"}}>
                <button onClick={lambda { add(); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>
                    Save Entry
                </button>
                <small style={{"color": "#999", "alignSelf": "center"}}>
                    {"(draft auto-saved)" if text else ""}
                </small>
            </div>
            {error and <p style={{"color": "red", "marginTop": "0.5rem"}}>{error}</p>}
            {success and <p style={{"color": "green", "marginTop": "0.5rem"}}>{success}</p>}
        </div>

        <div>
            <h2>{f"Past Entries ({len(entries)})" if entries else "No entries yet"}</h2>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                {[
                    <EntryItem key={jid(e)} item={e} onDelete={lambda { remove(jid(e)); }} />
                    for e in entries
                ]}
            </div>
        </div>
    </div>
}

import from store { Entry, add_entry, list_entries, delete_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        saving: bool = False,
        error: str = "";

    can with entry {
        load_entries();
        load_draft();
    }

    async def load_entries {
        entries = await list_entries();
    }

    def load_draft {
        stored: str | None = localStorage.getItem("journal_draft");
        if stored is not None {
            draft = stored;
        }
    }

    def save_draft {
        localStorage.setItem("journal_draft", draft);
    }

    async def submit_entry {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        saving = True;
        error = "";
        result: Entry | None = await add_entry(draft);
        saving = False;
        if result is None {
            error = "Failed to save entry";
            return;
        }
        draft = "";
        localStorage.removeItem("journal_draft");
        await load_entries();
    }

    async def delete_one(id: str) {
        ok: bool = await delete_entry(id);
        if ok {
            await load_entries();
        }
    }

    return <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <label style={{"display": "block", "marginBottom": "10px", "fontWeight": "bold"}}>
                Write a new entry
            </label>
            <textarea
                value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                placeholder="Start writing... (auto-saved)"
                style={{
                    "width": "100%",
                    "height": "120px",
                    "padding": "12px",
                    "fontFamily": "inherit",
                    "fontSize": "14px",
                    "borderRadius": "4px",
                    "border": "1px solid #ccc",
                    "boxSizing": "border-box"
                }}
            />
            {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
            <button
                onClick={lambda { submit_entry(); }}
                disabled={saving or not draft.strip()}
                style={{
                    "marginTop": "10px",
                    "padding": "10px 20px",
                    "cursor": "pointer" if (draft.strip() and not saving) else "not-allowed",
                    "backgroundColor": "#1976d2" if (draft.strip() and not saving) else "#ccc",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "4px",
                    "fontWeight": "bold"
                }}
            >
                {saving and "Saving..." or "Save entry"}
            </button>
        </div>

        <div>
            <h2>Your entries</h2>
            {len(entries) == 0 and <p style={{"color": "#666"}}>No entries yet. Start writing above!</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(e)} style={{
                        "marginBottom": "15px",
                        "padding": "15px",
                        "backgroundColor": "#fafafa",
                        "borderLeft": "4px solid #1976d2",
                        "borderRadius": "4px"
                    }}>
                        <p style={{"margin": "0 0 8px 0", "whiteSpace": "preWrap", "lineHeight": "1.6"}}>
                            {e.text}
                        </p>
                        <button
                            onClick={lambda { delete_one(jid(e)); }}
                            style={{
                                "padding": "5px 10px",
                                "cursor": "pointer",
                                "backgroundColor": "#f44336",
                                "color": "white",
                                "border": "none",
                                "borderRadius": "4px",
                                "fontSize": "12px"
                            }}
                        >
                            Delete
                        </button>
                    </li>
                    for e in entries
                ]}
            </ul>
        </div>
    </div>;
}

import from store { Entry, add_entry, list_entries, delete_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        error: str = "",
        isSaving: bool = False;

    can with entry {
        load();
        draft_text: str = storage_get_draft();
        if draft_text and not text {
            text = draft_text;
        }
    }

    async def load {
        entries = await list_entries();
    }

    async def add {
        if not text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        isSaving = True;
        error = "";
        made: Entry | None = None;
        made = await add_entry(text, 0);
        isSaving = False;
        if made is None {
            error = "Failed to save entry";
            return;
        }
        text = "";
        storage_set_draft("");
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    def handle_text_change(new_text: str) {
        text = new_text;
        storage_set_draft(text);
    }

    def storage_set_draft(value: str) {
        s: any = window;
        ls: any = s["localStorage"];
        ls["setItem"]("journal_draft", value);
    }

    def storage_get_draft() -> str {
        s: any = window;
        ls: any = s["localStorage"];
        d: any = ls["getItem"]("journal_draft");
        return d if d is not None else "";
    }

    <div style={{"padding": "20px"}}>
        <h1>My Journal</h1>

        <div style={{"marginBottom": "20px", "backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "8px"}}>
            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { handle_text_change(e.target.value); }}
                placeholder="Write your thoughts here... Your draft is saved automatically."
                style={{"width": "100%", "minHeight": "120px", "padding": "10px", "fontFamily": "system-ui, sans-serif", "fontSize": "14px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}/>
            <button onClick={lambda { add(); }} disabled={isSaving} style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                {"Saving..." if isSaving else "Save Entry"}
            </button>
            {error and <p style={{"color": "red", "marginTop": "10px", "fontSize": "14px"}}>{error}</p>}
        </div>

        <div>
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p style={{"color": "#666"}}>No entries yet. Start writing!</p>}
            <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                {[
                    <div key={jid(e)} style={{"backgroundColor": "#fff", "border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px"}}>
                        <div style={{"whiteSpace": "pre-wrap", "wordBreak": "break-word", "marginBottom": "10px", "lineHeight": "1.5"}}>
                            {e.text}
                        </div>
                        <button onClick={lambda { remove(jid(e)); }} style={{"padding": "6px 12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>Delete</button>
                    </div>
                    for e in entries
                ]}
            </div>
        </div>
    </div>
}

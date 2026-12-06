import from store { Entry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        entries = await list_entries();
        entries.sort(key=lambda (e: Entry) -> int { return -e.created_at; });
    }

    async def addEntry(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Please write something";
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
        await load();
    }

    async def deleteEntry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok { await load(); }
    }

    def formatDate(ts: int) -> str {
        d = Date(ts * 1000);
        return d.toLocaleDateString() + " at " + d.toLocaleTimeString();
    }

    <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <form onSubmit={addEntry}>
                <textarea value={draft}
                    onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}
                    placeholder="What's on your mind today?"
                    style={{"width": "100%", "minHeight": "120px", "padding": "12px", "borderRadius": "4px", "border": "1px solid #ddd", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box"}}/>
                <button type="submit" style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>
                    Save Entry
                </button>
                {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
            </form>
        </div>

        <div>
            {len(entries) == 0 and <p style={{"color": "#999", "textAlign": "center"}}>No entries yet. Start writing!</p>}
            {[
                <div key={jid(e)} style={{"marginBottom": "20px", "padding": "15px", "backgroundColor": "#fff", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
                        <div style={{"flex": "1"}}>
                            <p style={{"margin": "0 0 10px 0", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>{e.text}</p>
                            <p style={{"margin": "0", "fontSize": "12px", "color": "#999"}}>{formatDate(e.created_at)}</p>
                        </div>
                        <button onClick={lambda { deleteEntry(jid(e)); }}
                            style={{"marginLeft": "10px", "padding": "6px 12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                            Delete
                        </button>
                    </div>
                </div>
                for e in entries
            ]}
        </div>
    </div>
}

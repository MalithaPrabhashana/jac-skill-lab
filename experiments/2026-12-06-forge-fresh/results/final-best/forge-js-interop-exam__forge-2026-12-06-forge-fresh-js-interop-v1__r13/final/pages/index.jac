import from "@jac/runtime" { useParams, useNavigate, jacIsLoggedIn, jacLogout }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "",
        loggedIn: bool = False;

    can with entry {
        loggedIn = jacIsLoggedIn();
        try {
            draft = localStorage.getItem("journalDraft") or "";
        } except Exception as e {}
        load();
    }

    async def load {
        entries = await list_entries();
        entries = sorted(entries, key=lambda (e: Entry) -> float { return -e.created_at; });
    }

    async def addEntry {
        if len(draft.strip()) == 0 {
            error = "Cannot add empty entry";
            return;
        }
        made: Entry | None = None;
        ts: float = Date.now() / 1000;
        made = await add_entry(draft.strip(), ts);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        draft = "";
        try {
            localStorage.removeItem("journalDraft");
        } except Exception as e {}
        error = "";
        await load();
    }

    async def deleteEntry(entry_id: str) {
        ok: bool = False;
        ok = await remove_entry(entry_id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    def updateDraft(text: str) {
        draft = text;
        try {
            localStorage.setItem("journalDraft", text);
        } except Exception as e {}
    }

    def formatDate(ts: float) -> str {
        dt = Date(ts * 1000);
        return dt.toLocaleDateString() + " " + dt.toLocaleTimeString([], {"hour": "2-digit", "minute": "2-digit"});
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "600px", "margin": "0 auto", "padding": "20px"}}>
        <h1 style={{"textAlign": "center"}}>📔 My Journal</h1>

        <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "marginBottom": "20px"}}>
            <textarea placeholder="Start writing your entry..." value={draft}
                onChange={lambda (e: ChangeEvent) { updateDraft(e.target.value); }}
                style={{"width": "100%", "height": "120px", "padding": "10px", "fontFamily": "system-ui", "fontSize": "14px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <div style={{"marginTop": "10px", "display": "flex", "gap": "10px", "alignItems": "center"}}>
                <button onClick={lambda { addEntry(); }}
                    style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "14px"}}>
                    Save Entry
                </button>
                {error and <span style={{"color": "red", "fontSize": "14px"}}>{error}</span>}
                {draft and <span style={{"fontSize": "12px", "color": "#999", "marginLeft": "auto"}}>💾 Draft saved</span>}
            </div>
        </div>

        <div>
            {len(entries) > 0 and
                <div>
                    <h2>Your Entries</h2>
                    <div>
                        {[
                            <div key={jid(e)} style={{"backgroundColor": "#fff", "border": "1px solid #ddd", "padding": "15px", "marginBottom": "15px", "borderRadius": "4px"}}>
                                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                                    <div style={{"flex": "1"}}>
                                        <p style={{"margin": "0 0 10px 0", "whiteSpace": "preWrap", "lineHeight": "1.5"}}>{e.text}</p>
                                        <p style={{"margin": "0", "fontSize": "12px", "color": "#999"}}>{formatDate(e.created_at)}</p>
                                    </div>
                                    <button onClick={lambda { deleteEntry(jid(e)); }}
                                        style={{"padding": "4px 8px", "cursor": "pointer", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "12px", "marginLeft": "10px", "whiteSpace": "nowrap"}}>
                                        Delete
                                    </button>
                                </div>
                            </div>
                            for e in entries
                        ]}
                    </div>
                </div>}
            {len(entries) == 0 and <p style={{"color": "#999", "textAlign": "center"}}>No entries yet. Start writing! ✍️</p>}
        </div>
    </div>
}

import from store { Entry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        hasDraft: bool = False,
        draftText: str = "";

    can with entry { load(); loadDraft(); }

    async def load {
        entries = await list_entries();
    }

    def loadDraft {
        draft = localStorage.getItem("journal_draft") or "";
        if draft {
            draftText = draft;
            hasDraft = True;
        } else {
            hasDraft = False;
            draftText = "";
        }
    }

    def saveDraft(newText: str) {
        text = newText;
        if newText.strip() {
            localStorage.setItem("journal_draft", newText);
            hasDraft = True;
        } else {
            localStorage.removeItem("journal_draft");
            hasDraft = False;
        }
    }

    async def addEntry {
        if not text.strip() { return; }
        made: Entry | None = None;
        made = await add_entry(text, int(Date.now() / 1000));
        if made is None { return; }
        localStorage.removeItem("journal_draft");
        hasDraft = False;
        text = "";
        await load();
    }

    async def deleteEntry(id: str) {
        await remove_entry(id);
        await load();
    }

    def restoreDraft {
        text = draftText;
        hasDraft = False;
        draftText = "";
    }

    def clearDraft {
        localStorage.removeItem("journal_draft");
        hasDraft = False;
        draftText = "";
    }

    def getDraftPreview -> str {
        if len(draftText) > 50 {
            return draftText[:50] + "...";
        }
        return draftText;
    }

    <div style={{"maxWidth": "600px", "margin": "0 auto", "padding": "2rem"}}>
        <div style={{"backgroundColor": "white", "borderRadius": "8px", "padding": "1.5rem", "marginBottom": "2rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <h2 style={{"marginTop": "0"}}>New Entry</h2>
            {hasDraft and
                <div style={{"backgroundColor": "#fff3cd", "border": "1px solid #ffc107", "borderRadius": "4px", "padding": "0.75rem", "marginBottom": "1rem"}}>
                    <p style={{"margin": "0 0 0.5rem 0"}}>💾 You have an unsaved draft</p>
                    <p style={{"margin": "0 0 0.5rem 0", "fontSize": "0.9rem", "color": "#666"}}>{getDraftPreview()}</p>
                    <div style={{"display": "flex", "gap": "0.5rem"}}>
                        <button onClick={lambda { restoreDraft(); }} style={{"padding": "0.4rem 0.8rem", "backgroundColor": "#ffc107", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Restore
                        </button>
                        <button onClick={lambda { clearDraft(); }} style={{"padding": "0.4rem 0.8rem", "backgroundColor": "#ccc", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Discard
                        </button>
                    </div>
                </div>
            }
            <textarea placeholder="Write your thoughts here..." value={text}
                onChange={lambda (e: ChangeEvent) { saveDraft(e.target.value); }}
                style={{"width": "100%", "minHeight": "120px", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "1rem", "boxSizing": "border-box"}}/>
            <button onClick={lambda { addEntry(); }}
                style={{"marginTop": "1rem", "padding": "0.5rem 1rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Save Entry
            </button>
        </div>

        <div>
            <h2>Past Entries</h2>
            {(<p style={{"color": "#999", "fontStyle": "italic"}}>No entries yet. Start writing!</p> if len(entries) == 0 else <div>
                {[
                    <div key={jid(e)} style={{"backgroundColor": "white", "borderRadius": "8px", "padding": "1rem", "marginBottom": "1rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                        <p style={{"margin": "0 0 0.5rem 0", "whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{e.text}</p>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span style={{"fontSize": "0.85rem", "color": "#999"}}>{Date(e.created_at * 1000).toLocaleDateString()}</span>
                            <button onClick={lambda { deleteEntry(jid(e)); }} style={{"padding": "0.4rem 0.8rem", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for e in entries
                ]}
            </div>)}
        </div>
    </div>
}

import from store { JournalEntry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[JournalEntry] = [],
        draft: str = "";

    can with entry {
        draft_saved = localStorage.getItem("journalDraft");
        if draft_saved is not None { draft = draft_saved; }
        load();
    }

    async def load {
        entries = await list_entries();
    }

    def save_draft {
        localStorage.setItem("journalDraft", draft);
    }

    async def add_entry_handler {
        if not draft.strip() {
            return;
        }
        timestamp: int = int(Date.now() / 1000);
        made: JournalEntry | None = None;
        made = await add_entry(draft, timestamp);
        if made is not None {
            draft = "";
            localStorage.setItem("journalDraft", "");
            await load();
        }
    }

    async def delete_entry_handler(id: str) {
        await remove_entry(id);
        await load();
    }

    def format_date(timestamp: int) -> str {
        date = Date(timestamp * 1000);
        return date.toLocaleDateString() + " " + date.toLocaleTimeString();
    }

    container_style: dict[str, object] = {"maxWidth": "600px", "margin": "20px auto", "fontFamily": "sans-serif", "padding": "0 20px"};
    section_style: dict[str, object] = {"marginBottom": "30px"};
    textarea_style: dict[str, object] = {"width": "100%", "minHeight": "150px", "padding": "10px", "fontSize": "14px", "fontFamily": "sans-serif", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"};
    save_btn_style: dict[str, object] = {"marginTop": "10px", "padding": "10px 20px", "fontSize": "16px", "cursor": "pointer", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px"};
    list_style: dict[str, object] = {"listStyle": "none", "padding": "0"};
    li_style: dict[str, object] = {"marginBottom": "20px", "padding": "15px", "background": "#f9f9f9", "borderLeft": "4px solid #4CAF50", "borderRadius": "4px"};
    date_style: dict[str, object] = {"margin": "0 0 10px 0", "color": "#999", "fontSize": "12px"};
    text_style: dict[str, object] = {"margin": "0 0 10px 0", "whiteSpace": "pre-wrap"};
    delete_btn_style: dict[str, object] = {"padding": "5px 10px", "fontSize": "14px", "cursor": "pointer", "background": "#f44336", "color": "white", "border": "none", "borderRadius": "4px"};

    <div style={container_style}>
        <div style={section_style}>
            <h2>Write Entry</h2>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                placeholder="Start typing... Your draft is automatically saved."
                style={textarea_style}/>
            <button onClick={lambda { add_entry_handler(); }} style={save_btn_style}>
                Save Entry
            </button>
        </div>

        <div>
            <h2>Past Entries</h2>
            {entries and <ul style={list_style}>
                {[
                    <li key={jid(e)} style={li_style}>
                        <p style={date_style}>{format_date(e.created_at)}</p>
                        <p style={text_style}>{e.text}</p>
                        <button onClick={lambda { delete_entry_handler(jid(e)); }} style={delete_btn_style}>
                            Delete
                        </button>
                    </li>
                    for e in entries
                ]}
            </ul>}
            {not entries and <p>No entries yet. Start writing one above!</p>}
        </div>
    </div>
}

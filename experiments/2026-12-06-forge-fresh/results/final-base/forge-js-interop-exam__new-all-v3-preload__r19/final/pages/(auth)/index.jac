import from "@jac/runtime" { useEffect }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "",
        saving: bool = False;

    can with entry { load(); }

    async def load {
        entries = await list_entries();
        stored_draft = localStorage.getItem("journal_draft");
        if stored_draft {
            draft = stored_draft;
        }
    }

    def save_draft {
        localStorage.setItem("journal_draft", draft);
    }

    async def submit_entry(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        saving = True;
        made: Entry | None = None;
        made = await add_entry(draft);
        saving = False;
        if made is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        draft = "";
        localStorage.removeItem("journal_draft");
        await load();
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    form_box_style: dict[str, str] = {"background": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"};
    form_title_style: dict[str, str] = {"marginTop": "0"};
    textarea_style: dict[str, str] = {"width": "100%", "minHeight": "120px", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "1rem", "resize": "vertical"};
    submit_btn_style: dict[str, str] = {"marginTop": "10px", "padding": "10px 20px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "fontSize": "1rem"};
    error_style: dict[str, str] = {"color": "#d32f2f", "marginTop": "10px"};
    empty_msg_style: dict[str, str] = {"color": "#666"};
    entry_card_style: dict[str, str] = {"background": "white", "border": "1px solid #ddd", "padding": "15px", "marginBottom": "15px", "borderRadius": "4px"};
    entry_text_style: dict[str, str] = {"margin": "0 0 10px 0", "whiteSpace": "pre-wrap", "wordBreak": "break-word"};
    entry_footer_style: dict[str, str] = {"display": "flex", "justifyContent": "space-between", "alignItems": "center"};
    date_style: dict[str, str] = {"color": "#999"};
    delete_btn_style: dict[str, str] = {"padding": "5px 10px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9rem"};

    <div>
        <div style={form_box_style}>
            <h2 style={form_title_style}>Write a new entry</h2>
            <form onSubmit={submit_entry}>
                <textarea value={draft}
                    onChange={lambda (e: ChangeEvent) {
                        draft = e.target.value;
                        save_draft();
                    }}
                    placeholder="Write your thoughts here... (auto-saved)"
                    disabled={saving}
                    style={textarea_style}/>
                <button type="submit" disabled={saving}
                    style={submit_btn_style}>
                    {<span>{"Saving..."}</span> if saving else <span>{"Save Entry"}</span>}
                </button>
            </form>
            {error and <p style={error_style}>{error}</p>}
        </div>

        <h2>Past entries</h2>
        {<p style={empty_msg_style}>{"No entries yet. Start writing!"}</p> if len(entries) == 0 else <div>
            {[
                <div key={jid(e)} style={entry_card_style}>
                    <p style={entry_text_style}>{e.text}</p>
                    <div style={entry_footer_style}>
                        <small style={date_style}>{format_date(e.created_at)}</small>
                        <button onClick={lambda { delete_entry(jid(e)); }}
                            style={delete_btn_style}>
                            Delete
                        </button>
                    </div>
                </div>
                for e in entries
            ]}
        </div>}
    </div>
}

def format_date(ts: int) -> str {
    date_obj: any = Date(ts);
    return date_obj.toLocaleDateString("en-US", {"year": "numeric", "month": "short", "day": "numeric"}) + " at " + date_obj.toLocaleTimeString("en-US", {"hour": "numeric", "minute": "2-digit", "hour12": True});
}

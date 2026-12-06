import from "@jac/runtime" { Link }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        load_draft();
        load();
    }

    async def load {
        entries = await list_entries();
    }

    def load_draft {
        d: any = None;
        d = window["localStorage"]["getItem"]("journal_draft");
        if d is not None and d != "" {
            draft = str(d);
        }
    }

    def save_draft {
        window["localStorage"]["setItem"]("journal_draft", draft);
    }

    async def add_entry_handler(e: FormEvent) {
        e.preventDefault();
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Entry cannot be empty";
            return;
        }
        error = "";
        draft = "";
        save_draft();
        await load();
    }

    async def delete_handler(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load();
        }
    }

    return <div>
        <h1>My Journal</h1>
        <form onSubmit={add_entry_handler} style={{"marginBottom": "30px"}}>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea placeholder="Start writing..." value={draft}
                    onChange={lambda (e: ChangeEvent) {
                        draft = e.target.value;
                        save_draft();
                    }}
                    style={{"padding": "12px", "fontSize": "16px", "minHeight": "150px", "fontFamily": "system-ui", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                {error and <p style={{"color": "red"}}>{error}</p>}
                <button type="submit" style={{"padding": "10px 20px", "fontSize": "16px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Add Entry</button>
            </div>
        </form>

        <h2>Past Entries</h2>
        {len(entries) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(e)} style={{"padding": "15px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": "#f9f9f9"}}>
                    <div style={{"display": "flex", "justifyContent": "spaceBetween", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <p style={{"margin": "0 0 8px 0", "whiteSpace": "preWrap"}}>{e.text}</p>
                            <small style={{"color": "#666"}}>{e.created_at}</small>
                        </div>
                        <button onClick={lambda { delete_handler(jid(e)); }} style={{"padding": "5px 10px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "marginLeft": "10px"}}>Delete</button>
                    </div>
                </li>
                for e in entries
            ]}
        </ul>}
        {len(entries) == 0 and <p style={{"color": "#666"}}>No entries yet. Start writing above!</p>}
    </div>;
}

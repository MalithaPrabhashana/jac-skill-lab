import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if not jacIsLoggedIn() { nav("/login"); return; }
        load();
        restore_draft();
    }

    async def load {
        entries = await list_entries();
    }

    def restore_draft {
        saved_data: str | None = None;
        saved_data = localStorage.getItem("journal_draft");
        if saved_data is not None { text = saved_data; }
    }

    def save_draft {
        localStorage.setItem("journal_draft", text);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        created: int = int(Date.now());
        made: Entry | None = None;
        made = await add_entry(text, created);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        text = "";
        localStorage.removeItem("journal_draft");
        await load();
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok { await load(); }
    }

    <div>
        <h1>My Journal</h1>
        <form onSubmit={add} style={{"marginBottom": "30px"}}>
            <textarea placeholder="Start writing..." value={text}
                onChange={lambda (e: ChangeEvent) {
                    text = e.target.value;
                    save_draft();
                }}
                style={{"width": "100%", "minHeight": "150px", "padding": "10px", "fontFamily": "monospace", "fontSize": "1em", "boxSizing": "border-box"}}/>
            <div style={{"marginTop": "10px"}}>
                <button type="submit" style={{"padding": "10px 20px"}}>Save Entry</button>
            </div>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}

        <div>
            <h2>Past Entries ({len(entries)})</h2>
            {len(entries) == 0 and <p style={{"color": "#999"}}>No entries yet. Start writing!</p>}
            {[
                <div key={jid(e)} style={{"borderLeft": "3px solid #007bff", "paddingLeft": "15px", "marginBottom": "20px", "paddingBottom": "15px", "borderBottom": "1px solid #eee"}}>
                    <p style={{"margin": "0 0 10px 0", "whiteSpace": "pre-wrap", "lineHeight": "1.5"}}>{e.text}</p>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <small style={{"color": "#999"}}>
                            {Date(e.created).toLocaleString()}
                        </small>
                        <button onClick={lambda { delete_entry(jid(e)); }} style={{"padding": "5px 10px", "fontSize": "0.9em"}}>Delete</button>
                    </div>
                </div>
                for e in entries
            ]}
        </div>
    </div>
}

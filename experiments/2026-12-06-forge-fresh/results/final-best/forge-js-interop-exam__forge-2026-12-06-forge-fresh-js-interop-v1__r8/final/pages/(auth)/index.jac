import from "@jac/runtime" { FormEvent, ChangeEvent }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        load_draft();
        load();
    }

    def load_draft {
        saved: str | None = None;
        saved = localStorage.getItem("journalDraft");
        if saved is not None {
            draft = saved;
        }
    }

    def save_draft {
        localStorage.setItem("journalDraft", draft);
    }

    async def load {
        entries = await list_entries();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Entry cannot be empty";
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
        save_draft();
        await load();
    }

    async def remove(id: str) {
        await delete_entry(id);
        await load();
    }

    <div style={{"maxWidth": "600px", "margin": "0 auto", "padding": "2rem"}}>
        <h2>Write a new entry</h2>
        <form onSubmit={add} style={{"marginBottom": "2rem"}}>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                placeholder="Start writing... Your draft is auto-saved"
                style={{"display": "block", "width": "100%", "minHeight": "150px", "padding": "0.5rem", "boxSizing": "border-box", "fontFamily": "inherit", "marginBottom": "0.5rem"}}/>
            {error and <p style={{"color": "red", "marginBottom": "0.5rem"}}>{error}</p>}
            <button type="submit" style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>Save entry</button>
        </form>

        <h2>Your entries</h2>
        {entries and <ul style={{"listStyle": "none", "padding": 0}}>
            {[
                <li key={jid(e)} style={{"padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "marginBottom": "0.5rem", "backgroundColor": "#f9f9f9"}}>
                    <p style={{"margin": "0 0 0.5rem 0", "whiteSpace": "pre-wrap"}}>{e.text}</p>
                    <button onClick={lambda { remove(jid(e)); }} style={{"padding": "0.25rem 0.75rem", "cursor": "pointer", "fontSize": "0.9rem"}}>Delete</button>
                </li>
                for e in entries
            ]}
        </ul>}
        {not entries and <p style={{"color": "#666"}}>No entries yet. Start by writing one above!</p>}
    </div>
}

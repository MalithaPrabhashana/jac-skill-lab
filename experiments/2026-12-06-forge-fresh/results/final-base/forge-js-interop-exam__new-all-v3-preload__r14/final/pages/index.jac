import from "@jac/runtime" { ChangeEvent }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        content: str = "",
        error: str = "";

    async can with entry {
        await load();
    }

    async def load {
        entries = await list_entries();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not content.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(content);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        content = "";
        await load();
    }

    async def delete(id: str) {
        ok: bool = await delete_entry(id);
        if ok {
            await load();
        }
    }

    <div>
        <h2>Write an entry</h2>
        <form onSubmit={add}>
            <textarea
                placeholder="Start writing..."
                value={content}
                onChange={lambda (e: ChangeEvent) {
                    content = e.target.value;
                }}
                style={{"width": "100%", "minHeight": "150px", "padding": "8px", "fontSize": "14px"}}
            />
            <button type="submit" style={{"marginTop": "8px"}}>Save Entry</button>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}

        <h2>Past entries</h2>
        {len(entries) == 0 and <p>No entries yet. Start writing!</p>}
        <div>
            {[
                <div key={jid(e)} style={{"padding": "12px", "marginBottom": "12px", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <p style={{"margin": "0 0 8px 0", "whiteSpace": "preWrap"}}>{e.text}</p>
                    <button onClick={lambda { delete(jid(e)); }} style={{"fontSize": "12px"}}>Delete</button>
                </div>
                for e in entries
            ]}
        </div>
    </div>
}

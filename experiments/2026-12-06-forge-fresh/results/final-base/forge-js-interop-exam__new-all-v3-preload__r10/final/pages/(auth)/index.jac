import from "@jac/runtime" { Link, Outlet }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub Index -> JsxPage {
    has entries: list[Entry] = [],
        currentEntry: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        entries = await list_entries();
    }

    async def saveEntry {
        if not currentEntry.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made = await add_entry(currentEntry);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        currentEntry = "";
        error = "";
        await load();
    }

    async def deleteEntry(id: str) {
        await remove_entry(id);
        await load();
    }

    <div style={{"maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
        <h1>My Journal</h1>

        <div style={{"marginBottom": "20px"}}>
            <textarea
                placeholder="Write your journal entry here..."
                value={currentEntry}
                onChange={lambda (e: ChangeEvent) { currentEntry = e.target.value; }}
                style={{"width": "100%", "height": "150px", "padding": "10px", "fontFamily": "monospace", "fontSize": "14px", "border": "1px solid #ccc", "borderRadius": "4px"}}
            />
            <div style={{"marginTop": "10px"}}>
                <button onClick={lambda { saveEntry(); }}
                    style={{"padding": "10px 20px", "marginRight": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Save Entry
                </button>
            </div>
        </div>

        {error and <p style={{"color": "red", "marginBottom": "20px"}}>{error}</p>}

        <h2>Past Entries</h2>
        {len(entries) == 0 and <p>No entries yet. Start writing!</p>}
        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(e)} style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px", "backgroundColor": "#f9f9f9"}}>
                    <p style={{"margin": "0 0 10px 0", "whiteSpace": "preWrap", "lineHeight": "1.5"}}>{e.content}</p>
                    <button onClick={lambda { deleteEntry(jid(e)); }}
                        style={{"padding": "5px 10px", "backgroundColor": "#ffcccc", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Delete
                    </button>
                </li>
                for e in entries
            ]}
        </ul>
    </div>
}

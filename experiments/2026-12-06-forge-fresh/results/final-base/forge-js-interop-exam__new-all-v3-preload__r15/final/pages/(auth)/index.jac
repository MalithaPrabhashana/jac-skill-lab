import from "@jac/runtime" { Link }
import from store { Entry, add_entry, update_entry, list_entries, delete_entry, format_date }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        currentText: str = "",
        currentEntryId: str | None = None,
        saved: bool = False,
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        entries = await list_entries();
        saved = False;
    }

    async def saveEntry {
        if not currentText.strip() {
            error = "Entry cannot be empty";
            return;
        }

        if currentEntryId is not None {
            ok: bool = False;
            ok = await update_entry(currentEntryId, currentText);
            if not ok {
                error = "Failed to update entry";
                return;
            }
        } else {
            newEntry: Entry | None = None;
            newEntry = await add_entry(currentText);
            if newEntry is None {
                error = "Failed to create entry";
                return;
            }
        }

        error = "";
        saved = True;
        currentText = "";
        currentEntryId = None;
        await load();
    }

    async def deleteEntry(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    async def editEntry(id: str, text: str) {
        currentEntryId = id;
        currentText = text;
    }

    <div>
        <h1>My Journal</h1>

        <div style={{ marginBottom: "20px", padding: "15px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#f9f9f9" }}>
            <h2 style={{ marginTop: 0 }}>New Entry</h2>
            <textarea value={currentText}
                onChange={lambda (e: ChangeEvent) {
                    currentText = e.target.value;
                }}
                placeholder="Start writing..."
                style={{ width: "100%", minHeight: "150px", padding: "10px", fontFamily: "monospace", boxSizing: "border-box", marginBottom: "10px", border: "1px solid #ccc", borderRadius: "4px" }}/>
            <div style={{ display: "flex", gap: "10px" }}>
                <button onClick={lambda { saveEntry(); }} style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}>
                    {currentEntryId is not None and "Update" or "Save"}
                </button>
                {currentEntryId is not None and <button onClick={lambda { currentText = ""; currentEntryId = None; error = ""; }} style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#666", color: "white", border: "none", borderRadius: "4px" }}>Cancel</button>}
            </div>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
            {saved and <p style={{ color: "green", marginTop: "10px" }}>Entry saved!</p>}
        </div>

        <div>
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p style={{ color: "#999" }}>No entries yet. Start writing above!</p>}
            {len(entries) > 0 and <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={jid(e)} style={{ marginBottom: "15px", padding: "15px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#fafafa" }}>
                        <div style={{ marginBottom: "10px" }}>
                            <small style={{ color: "#666" }}>Updated: {format_date(e.updated)}</small>
                        </div>
                        <p style={{ whiteSpace: "pre-wrap", wordWrap: "break-word", marginBottom: "10px", lineHeight: 1.5 }}>
                            {e.text}
                        </p>
                        <div style={{ display: "flex", gap: "10px" }}>
                            <button onClick={lambda { editEntry(jid(e), e.text); }} style={{ padding: "5px 10px", cursor: "pointer", backgroundColor: "#666", color: "white", border: "none", borderRadius: "4px" }}>Edit</button>
                            <button onClick={lambda { deleteEntry(jid(e)); }} style={{ padding: "5px 10px", cursor: "pointer", backgroundColor: "#cc0000", color: "white", border: "none", borderRadius: "4px" }}>Delete</button>
                        </div>
                    </li>
                    for e in entries
                ]}
            </ul>}
        </div>
    </div>
}

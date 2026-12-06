import from "@jac/runtime" { Link }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [];
    has text: str = "";
    has isLoading: bool = False;
    has error: str = "";
    has success: str = "";

    can with entry { load(); }

    async def load {
        entries = await list_entries();
        success = "";
        error = "";
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }
        isLoading = True;
        error = "";
        success = "";
        made: Entry | None = None;
        made = await add_entry(text);
        isLoading = False;
        if made is None {
            error = "Failed to summarize";
            return;
        }
        success = "Summary added!";
        text = "";
        await load();
    }

    async def delete_entry(id: str) {
        removed: bool = False;
        removed = await remove_entry(id);
        if removed {
            await load();
        }
    }

    <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "2rem" }}>
        <div>
            <h2>Summarize Text</h2>
            <form onSubmit={submit} style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                <textarea
                    placeholder="Paste your text here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ padding: "1rem", border: "1px solid #ddd", borderRadius: "4px", fontFamily: "monospace", fontSize: "0.9rem", minHeight: "200px", resize: "vertical" }}
                />
                {error and <p style={{ color: "#ff6b6b", margin: "0.5rem 0" }}>{error}</p>}
                {success and <p style={{ color: "#4CAF50", margin: "0.5rem 0" }}>{success}</p>}
                <button
                    type="submit"
                    disabled={isLoading}
                    style={{ padding: "0.75rem", background: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
                >
                    {isLoading and "Summarizing..." or "Summarize"}
                </button>
            </form>
        </div>

        <div>
            <h2>Your Summaries</h2>
            {len(entries) == 0 and <p style={{ color: "#999" }}>No summaries yet. Add one to get started!</p>}
            <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: "1rem" }}>
                {[
                    <li key={jid(e)} style={{ background: "#f9f9f9", padding: "1rem", borderRadius: "4px", border: "1px solid #eee" }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", gap: "1rem" }}>
                            <div style={{ flex: 1 }}>
                                <h3 style={{ margin: "0 0 0.5rem 0", fontSize: "1rem" }}>{e.title}</h3>
                                <p style={{ margin: "0.5rem 0", fontSize: "0.9rem", color: "#666" }}>
                                    <strong>Tone:</strong> <span style={{ textTransform: "capitalize" }}>{e.tone}</span>
                                </p>
                                <ul style={{ margin: "0.5rem 0", paddingLeft: "1.5rem", fontSize: "0.9rem" }}>
                                    {[<li key={point}>{point}</li> for point in e.bullets]}
                                </ul>
                            </div>
                            <button
                                onClick={lambda { delete_entry(jid(e)); }}
                                style={{ background: "#ff6b6b", color: "white", border: "none", padding: "0.25rem 0.75rem", borderRadius: "4px", cursor: "pointer", fontSize: "0.85rem", whiteSpace: "nowrap" }}
                            >
                                Delete
                            </button>
                        </div>
                    </li>
                    for e in entries
                ]}
            </ul>
        </div>
    </div>
}

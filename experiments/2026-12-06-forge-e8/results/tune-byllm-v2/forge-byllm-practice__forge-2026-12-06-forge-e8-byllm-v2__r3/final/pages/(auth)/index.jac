import from store { Entry, add_entry, list_entries, remove_entry }

def tone_color(tone: str) -> str {
    if tone == "positive" { return "#f0f8f0"; }
    if tone == "negative" { return "#f8f0f0"; }
    return "#f9f9f9";
}

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        entries = await list_entries();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        loading = True;
        error = "";
        made: Entry | None = None;
        made = await add_entry(text);
        loading = False;
        if made is None {
            error = "Please enter some text";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        await remove_entry(id);
        await load();
    }

    <div>
        <div style={{ backgroundColor: "#f9f9f9", padding: "2rem", borderRadius: "8px", marginBottom: "2rem" }}>
            <h2 style={{ marginTop: "0" }}>Summarize</h2>
            <form onSubmit={submit} style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                <textarea
                    placeholder="Paste email, article, or note here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ padding: "1rem", border: "1px solid #ddd", borderRadius: "4px", fontFamily: "inherit", fontSize: "1rem", minHeight: "150px", resize: "vertical" }}
                />
                <button
                    type="submit"
                    disabled={loading}
                    style={{ padding: "0.75rem 1.5rem", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem" }}
                >
                    {loading and "Summarizing..."}
                    {not loading and "Summarize"}
                </button>
            </form>
            {error and <p style={{ color: "red", margin: "0.5rem 0 0 0" }}>{error}</p>}
        </div>

        <h2>Your summaries ({len(entries)})</h2>
        {len(entries) == 0 and <p style={{ color: "#666" }}>No summaries yet. Paste your first text above!</p>}

        <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
            {[
                <div key={jid(e)} style={{ border: "1px solid #ddd", padding: "1.5rem", borderRadius: "8px", backgroundColor: tone_color(e.tone) }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", gap: "1rem" }}>
                        <div style={{ flex: "1" }}>
                            <h3 style={{ margin: "0 0 0.5rem 0", color: "#333" }}>{e.title}</h3>
                            <p style={{ margin: "0 0 1rem 0", color: "#666", fontSize: "0.9rem" }}>
                                Tone: <strong>{e.tone}</strong>
                            </p>
                            <ul style={{ margin: "0", paddingLeft: "1.5rem", color: "#555" }}>
                                {[<li key={idx} style={{ marginBottom: "0.5rem" }}>{e.bullets[idx]}</li> for idx in range(len(e.bullets))]}
                            </ul>
                        </div>
                        <button
                            onClick={lambda { remove(jid(e)); }}
                            style={{ padding: "0.5rem 1rem", backgroundColor: "#dc3545", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", whiteSpace: "nowrap" }}
                        >
                            Delete
                        </button>
                    </div>
                </div>
                for e in entries
            ]}
        </div>
    </div>
}

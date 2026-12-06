import from store { Entry, add_entry, list_entries, remove_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        entries = await list_entries();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        loading = True;
        error = "";
        result: Entry | None = None;
        result = await add_entry(text);
        loading = False;
        if result is None {
            error = "Could not summarize empty text";
            return;
        }
        text = "";
        await load();
    }

    async def delete_entry(id: str) {
        loading = True;
        await remove_entry(id);
        loading = False;
        await load();
    }

    <div>
        <div style={{ maxWidth: "800px", margin: "0 auto" }}>
            <form onSubmit={submit} style={{ marginBottom: "2rem" }}>
                <textarea
                    placeholder="Paste email, article, or notes here..."
                    value={text}
                    disabled={loading}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ width: "100%", height: "150px", padding: "0.5rem", fontSize: "1rem", fontFamily: "monospace" }}
                />
                <button
                    type="submit"
                    disabled={loading}
                    style={{ marginTop: "0.5rem", padding: "0.5rem 1rem", fontSize: "1rem", cursor: "pointer" }}
                >
                    {loading and "Summarizing..." or "Summarize"}
                </button>
                {error and <p style={{ color: "red", marginTop: "0.5rem" }}>{error}</p>}
            </form>

            <div>
                <h2>Your Summaries</h2>
                {len(entries) == 0 and <p style={{ color: "#666" }}>No summaries yet. Paste some text above!</p>}
                {len(entries) > 0 and <div style={{ display: "grid", gap: "1rem" }}>
                    {[
                        <div key={jid(e)} style={{ padding: "1rem", border: "1px solid #ddd", borderRadius: "4px" }}>
                            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "0.5rem" }}>
                                <div>
                                    <h3 style={{ margin: "0 0 0.25rem 0" }}>{e.title}</h3>
                                    <p style={{ margin: "0", fontSize: "0.9rem", color: "#999" }}>
                                        Tone:
                                        {e.tone == "positive" and <span style={{ color: "green" }}> 😊 Positive</span>}
                                        {e.tone == "negative" and <span style={{ color: "red" }}> 😞 Negative</span>}
                                        {e.tone == "neutral" and <span style={{ color: "gray" }}> 😐 Neutral</span>}
                                    </p>
                                </div>
                                <button
                                    onClick={lambda { delete_entry(jid(e)); }}
                                    disabled={loading}
                                    style={{ padding: "0.25rem 0.5rem", cursor: "pointer", backgroundColor: "#ff4444", color: "white", border: "none", borderRadius: "2px" }}
                                >
                                    Delete
                                </button>
                            </div>
                            <ul style={{ margin: "0.5rem 0", paddingLeft: "1.5rem" }}>
                                {[
                                    <li key={i}>{e.bullets[i]}</li>
                                    for i in range(len(e.bullets))
                                ]}
                            </ul>
                        </div>
                        for e in entries
                    ]}
                </div>}
            </div>
        </div>
    </div>
}

import from store { Summary, add_summary, list_summaries, delete_summary }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def submit {
        if not text.strip() {
            error = "Please paste some text";
            return;
        }
        loading = True;
        error = "";
        result: Summary | None = None;
        result = await add_summary(text);
        loading = False;
        if result is None {
            error = "Failed to summarize. Try again.";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_summary(id);
        if ok { await load(); }
    }

    <div>
        <h1>Summarize Your Reading</h1>

        <div style={{ marginBottom: "2rem", padding: "1rem", backgroundColor: "#f9f9f9", borderRadius: "8px" }}>
            <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>
                Paste your text here:
            </label>
            <textarea
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                disabled={loading}
                placeholder="Paste an email, article, meeting notes, or any text..."
                style={{
                    width: "100%",
                    minHeight: "150px",
                    padding: "0.5rem",
                    fontSize: "1rem",
                    fontFamily: "monospace",
                    borderRadius: "4px",
                    border: "1px solid #ddd"
                }}
            />
            {error and <p style={{ color: "red", marginTop: "0.5rem" }}>{error}</p>}
            <button
                onClick={lambda { submit(); }}
                disabled={loading}
                style={{
                    marginTop: "1rem",
                    padding: "0.75rem 1.5rem",
                    fontSize: "1rem",
                    backgroundColor: "#ccc" if loading else "#007bff",
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "not-allowed" if loading else "pointer"
                }}
            >
                {"Summarizing..." if loading else "Summarize"}
            </button>
        </div>

        <div>
            <h2>Your Summaries ({len(summaries)})</h2>
            {len(summaries) == 0 and <p style={{ color: "#999" }}>No summaries yet. Start by pasting some text above!</p>}
            <div style={{ display: "grid", gap: "1rem" }}>
                {[
                    <div key={jid(s)} style={{
                        padding: "1rem",
                        border: "1px solid #ddd",
                        borderRadius: "8px",
                        backgroundColor: "#fafafa"
                    }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start" }}>
                            <div style={{ flex: 1 }}>
                                <h3 style={{ margin: "0 0 0.5rem 0" }}>{s.title}</h3>
                                <div style={{
                                    display: "inline-block",
                                    padding: "0.25rem 0.75rem",
                                    borderRadius: "20px",
                                    fontSize: "0.9rem",
                                    marginBottom: "0.75rem",
                                    backgroundColor: "#d4edda" if s.sentiment == "positive" else ("#f8d7da" if s.sentiment == "negative" else "#e2e3e5"),
                                    color: "#155724" if s.sentiment == "positive" else ("#721c24" if s.sentiment == "negative" else "#383d41")
                                }}>
                                    {s.sentiment}
                                </div>
                                <div style={{ marginBottom: "0.5rem" }}>
                                    <strong>Key points:</strong>
                                    <ul style={{ marginTop: "0.25rem", paddingLeft: "1.5rem" }}>
                                        {[<li key={p}>{p}</li> for p in s.key_points]}
                                    </ul>
                                </div>
                            </div>
                            <button
                                onClick={lambda { remove(jid(s)); }}
                                style={{
                                    marginLeft: "1rem",
                                    padding: "0.5rem 1rem",
                                    backgroundColor: "#dc3545",
                                    color: "white",
                                    border: "none",
                                    borderRadius: "4px",
                                    cursor: "pointer"
                                }}
                            >
                                Delete
                            </button>
                        </div>
                    </div>
                    for s in summaries
                ]}
            </div>
        </div>
    </div>
}

import from "@jac/runtime" { Link }
import from store { Summary, add_summary, list_summaries, remove_summary }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }
        loading = True;
        error = "";

        result: Summary | None = None;
        result = await add_summary(text);

        if result is None {
            error = "Failed to summarize. Please try again.";
            loading = False;
            return;
        }

        text = "";
        loading = False;
        await load();
    }

    async def handle_delete(id: str) {
        await remove_summary(id);
        await load();
    }

    def get_sentiment_span(s: Summary) -> JsxElement {
        if s.sentiment == "POSITIVE" {
            return <span style={{ padding: "0.25rem 0.75rem", borderRadius: "4px", fontSize: "0.85rem", fontWeight: "bold", backgroundColor: "#d5f4e6", color: "#27ae60" }}>POSITIVE</span>;
        } elif s.sentiment == "NEGATIVE" {
            return <span style={{ padding: "0.25rem 0.75rem", borderRadius: "4px", fontSize: "0.85rem", fontWeight: "bold", backgroundColor: "#fadbd8", color: "#c0392b" }}>NEGATIVE</span>;
        }
        return <span style={{ padding: "0.25rem 0.75rem", borderRadius: "4px", fontSize: "0.85rem", fontWeight: "bold", backgroundColor: "#fef9e7", color: "#f39c12" }}>NEUTRAL</span>;
    }

    <div style={{ maxWidth: "1200px", margin: "0 auto", padding: "2rem" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "2rem" }}>
            <div>
                <h2 style={{ color: "#2c3e50", marginBottom: "1rem" }}>Paste your text</h2>
                <form onSubmit={handle_submit} style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                    <textarea value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        placeholder="Paste an email, article, meeting notes, or any text..."
                        style={{ width: "100%", minHeight: "300px", padding: "1rem", border: "1px solid #bdc3c7", borderRadius: "4px", fontFamily: "monospace", fontSize: "0.95rem", boxSizing: "border-box" }}
                        disabled={loading}/>
                    {loading and
                        <button type="submit" disabled={True} style={{ padding: "0.75rem 1.5rem", backgroundColor: "#95a5a6", color: "white", border: "none", borderRadius: "4px", cursor: "default", fontSize: "1rem", fontWeight: "bold" }}>
                            Summarizing...
                        </button>
                    }
                    {not loading and
                        <button type="submit" disabled={False} style={{ padding: "0.75rem 1.5rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}>
                            Summarize
                        </button>
                    }
                </form>
                {error and <p style={{ color: "#e74c3c", marginTop: "1rem" }}>{error}</p>}
            </div>

            <div>
                <h2 style={{ color: "#2c3e50", marginBottom: "1rem" }}>Your summaries</h2>
                <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                    {len(summaries) == 0 and <p style={{ color: "#7f8c8d" }}>No summaries yet. Paste some text to get started.</p>}
                    {[
                        <div key={jid(s)} style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
                            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "0.5rem" }}>
                                <h3 style={{ margin: 0, color: "#2c3e50", fontSize: "1.1rem" }}>{s.title}</h3>
                                {get_sentiment_span(s)}
                            </div>
                            <ul style={{ margin: "0.5rem 0", paddingLeft: "1.5rem", color: "#34495e" }}>
                                {[<li key={point}>{point}</li> for point in s.points]}
                            </ul>
                            <button onClick={lambda { handle_delete(jid(s)); }} style={{ marginTop: "1rem", padding: "0.5rem 1rem", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.9rem" }}>
                                Delete
                            </button>
                        </div>
                        for s in summaries
                    ]}
                </div>
            </div>
        </div>
    </div>
}

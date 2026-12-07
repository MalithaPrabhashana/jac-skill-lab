import from "@jac/runtime" { useNavigate }
import from store { Summary, Sentiment, add_summary, delete_summary, ListSummaries }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        res = root spawn ListSummaries();
        summaries = res.reports;
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter text to summarize";
            return;
        }
        loading = True;
        error = "";
        made: Summary | None = None;
        made = await add_summary(text);
        loading = False;
        if made is None {
            error = "Failed to summarize";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_summary(id);
        await load();
    }

    def sentiment_to_str(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "POSITIVE"; }
        elif s == Sentiment.NEGATIVE { return "NEGATIVE"; }
        else { return "NEUTRAL"; }
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#2ecc71"; }
        elif s == Sentiment.NEGATIVE { return "#e74c3c"; }
        else { return "#95a5a6"; }
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        <h1>Text Summarizer</h1>

        <form onSubmit={handle_submit} style={{ marginBottom: "30px" }}>
            <textarea placeholder="Paste text, article, email, or notes here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{ width: "100%", padding: "12px", minHeight: "120px", boxSizing: "border-box", fontFamily: "monospace", fontSize: "14px" }}
            />
            <div style={{ marginTop: "10px" }}>
                <button type="submit" disabled={loading} style={{ padding: "10px 20px", cursor: "not-allowed" if loading else "pointer", backgroundColor: "#bdc3c7" if loading else "#3498db", color: "white", border: "none", borderRadius: "4px" }}>
                    {<span>Summarizing...</span> if loading else <span>Summarize</span>}
                </button>
            </div>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </form>

        <div>
            <h2>Your Summaries ({len(summaries)})</h2>
            {<p style={{ color: "#7f8c8d" }}>No summaries yet. Start by pasting some text above!</p> if len(summaries) == 0 else <div/>}
            <div style={{ display: "grid", gap: "15px" }}>
                {[
                    <div key={jid(s)} style={{ padding: "15px", border: "1px solid #ecf0f1", borderRadius: "4px", backgroundColor: "#f8f9fa" }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start" }}>
                            <div style={{ flex: 1 }}>
                                <h3 style={{ marginTop: 0, marginBottom: "8px" }}>{s.title}</h3>
                                <div style={{ marginBottom: "10px" }}>
                                    <span style={{ display: "inline-block", padding: "4px 8px", borderRadius: "3px", backgroundColor: sentiment_color(s.sentiment), color: "white", fontSize: "0.85em", fontWeight: "bold" }}>{sentiment_to_str(s.sentiment)}</span>
                                </div>
                                <div style={{ marginBottom: "10px" }}>
                                    <strong>Key Points:</strong>
                                    <ul style={{ margin: "5px 0", paddingLeft: "20px" }}>
                                        {[<li key={p} style={{ marginBottom: "4px" }}>{p}</li> for p in s.key_points]}
                                    </ul>
                                </div>
                                <details style={{ fontSize: "0.9em", color: "#7f8c8d", marginTop: "10px" }}>
                                    <summary style={{ cursor: "pointer" }}>View original text</summary>
                                    <p style={{ marginTop: "8px", padding: "8px", backgroundColor: "#ecf0f1", borderRadius: "3px", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>{s.original_text}</p>
                                </details>
                            </div>
                            <button onClick={lambda { remove(jid(s)); }} style={{ padding: "6px 12px", marginLeft: "10px", cursor: "pointer", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "3px", fontSize: "0.9em" }}>Delete</button>
                        </div>
                    </div>
                    for s in summaries
                ]}
            </div>
        </div>
    </div>
}

import from "@jac/runtime" { Link }
import from store { Summary, add_summary, list_summaries, delete_summary, Sentiment }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def handle_submit {
        if not text.strip() {
            error = "Please enter some text to summarize";
            return;
        }
        loading = True;
        error = "";
        made: Summary | None = None;
        made = await add_summary(text);
        if made is None {
            error = "Failed to summarize text";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    async def handle_delete(id: str) {
        ok: bool = False;
        ok = await delete_summary(id);
        if ok {
            await load();
        }
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#4caf50"; }
        elif s == Sentiment.NEGATIVE { return "#f44336"; }
        else { return "#ff9800"; }
    }

    def sentiment_text(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "Positive"; }
        elif s == Sentiment.NEGATIVE { return "Negative"; }
        else { return "Neutral"; }
    }

    <div>
        <h2 style={{ marginTop: "0", marginBottom: "20px" }}>What's the vibe?</h2>
        <div style={{ backgroundColor: "#f9f9f9", padding: "20px", borderRadius: "8px", marginBottom: "30px" }}>
            <textarea
                placeholder="Paste in an email, article, or note..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                disabled={loading}
                style={{ width: "100%", minHeight: "120px", padding: "12px", borderRadius: "4px", border: "1px solid #ddd", fontFamily: "system-ui", fontSize: "14px", boxSizing: "border-box", resize: "vertical" }}
            />
            <div style={{ marginTop: "12px", display: "flex", gap: "10px" }}>
                <button
                    onClick={lambda { handle_submit(); }}
                    disabled={loading}
                    style={{ flex: "1", padding: "12px", backgroundColor: "#000", color: "#fff", border: "none", borderRadius: "4px", cursor: loading and "not-allowed" or "pointer", opacity: loading and "0.6" or "1" }}
                >
                    {loading and "Analyzing..." or "Summarize"}
                </button>
            </div>
            {error and <p style={{ color: "#f44336", marginTop: "12px", margin: "12px 0 0 0" }}>{error}</p>}
        </div>

        <div>
            <h3 style={{ marginBottom: "15px" }}>Your summaries ({len(summaries)})</h3>
            {len(summaries) == 0 and <p style={{ color: "#999" }}>Nothing yet. Paste some text to get started!</p>}
            <div style={{ display: "flex", flexDirection: "column", gap: "15px" }}>
                {[
                    <div key={"summary-" + str(idx)} style={{ backgroundColor: "#fff", border: "1px solid #eee", borderRadius: "8px", padding: "16px" }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "10px" }}>
                            <div style={{ flex: "1" }}>
                                <h4 style={{ margin: "0 0 8px 0", fontSize: "16px" }}>{summaries[idx].title}</h4>
                                <div style={{ display: "inline-block", padding: "4px 8px", borderRadius: "4px", backgroundColor: sentiment_color(summaries[idx].sentiment), color: "#fff", fontSize: "12px", fontWeight: "bold" }}>
                                    {sentiment_text(summaries[idx].sentiment)}
                                </div>
                            </div>
                            <button
                                onClick={lambda { handle_delete(str(idx)); }}
                                style={{ backgroundColor: "#f0f0f0", border: "1px solid #ddd", borderRadius: "4px", padding: "6px 12px", cursor: "pointer", fontSize: "12px" }}
                            >
                                Delete
                            </button>
                        </div>
                        <ul style={{ margin: "12px 0 0 0", paddingLeft: "20px", fontSize: "14px" }}>
                            {[<li key={i} style={{ marginBottom: "6px" }}>{summaries[idx].key_points[i]}</li> for i in range(len(summaries[idx].key_points))]}
                        </ul>
                    </div>
                    for idx in range(len(summaries))
                ]}
            </div>
        </div>
    </div>
}

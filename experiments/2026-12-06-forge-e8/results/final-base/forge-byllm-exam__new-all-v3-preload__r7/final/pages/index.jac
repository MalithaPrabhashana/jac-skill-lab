import from "@jac/runtime" { Link }
import from api { add_feedback, list_feedback, remove_feedback, Feedback, Sentiment }

def:pub IndexPage -> JsxPage {
    has feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        made: Feedback | None = None;
        made = await add_feedback(text);
        loading = False;
        if made is None {
            error = "Failed to add feedback";
            return;
        }
        error = "";
        text = "";
        await load();
    }

    async def remove(id: str) {
        await remove_feedback(id);
        await load();
    }

    def get_bg_color(sentiment: Sentiment) -> str {
        if sentiment == Sentiment.POSITIVE { return "#d4edda"; }
        if sentiment == Sentiment.NEGATIVE { return "#f8d7da"; }
        return "#e2e3e5";
    }

    def get_border_color(sentiment: Sentiment) -> str {
        if sentiment == Sentiment.POSITIVE { return "#28a745"; }
        if sentiment == Sentiment.NEGATIVE { return "#dc3545"; }
        return "#6c757d";
    }

    def get_badge_color(sentiment: Sentiment) -> str {
        if sentiment == Sentiment.POSITIVE { return "#28a745"; }
        if sentiment == Sentiment.NEGATIVE { return "#dc3545"; }
        return "#6c757d";
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "20px" }}>
        <h1>Customer Feedback Analyzer</h1>

        <div style={{ backgroundColor: "#f5f5f5", padding: "20px", borderRadius: "8px", marginBottom: "30px" }}>
            <form onSubmit={add}>
                <label style={{ display: "block", marginBottom: "10px", fontWeight: "bold" }}>
                    Paste customer feedback:
                </label>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste email or text message feedback here..."
                    style={{
                        width: "100%",
                        minHeight: "100px",
                        padding: "10px",
                        fontFamily: "monospace",
                        fontSize: "14px",
                        boxSizing: "border-box",
                        marginBottom: "10px"
                    }}
                    disabled={loading}/>
                <button type="submit" disabled={loading}
                    style={{
                        padding: "10px 20px",
                        backgroundColor: "#007bff",
                        color: "white",
                        border: "none",
                        borderRadius: "4px"
                    }}>
                    {loading and "Analyzing..." or "Analyze Feedback"}
                </button>
            </form>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log ({len(feedback_list)} entries)</h2>
            {feedback_list and len(feedback_list) > 0 and
                <div>
                    {[
                        <div key={jid(f)} style={{
                            backgroundColor: get_bg_color(f.sentiment),
                            padding: "15px",
                            marginBottom: "15px",
                            borderRadius: "4px",
                            borderLeft: (lambda { return "4px solid " + get_border_color(f.sentiment); })()
                        }}>
                            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "10px" }}>
                                <div style={{ flex: 1 }}>
                                    <h3 style={{ margin: "0 0 5px 0" }}>{f.subject}</h3>
                                    <span style={{
                                        display: "inline-block",
                                        padding: "3px 8px",
                                        borderRadius: "3px",
                                        fontSize: "12px",
                                        fontWeight: "bold",
                                        backgroundColor: get_badge_color(f.sentiment),
                                        color: "white"
                                    }}>
                                        {f.sentiment}
                                    </span>
                                </div>
                                <button onClick={lambda { remove(jid(f)); }}
                                    style={{ padding: "5px 10px", backgroundColor: "#ddd", border: "none", borderRadius: "3px" }}>
                                    Delete
                                </button>
                            </div>
                            <div style={{ marginBottom: "10px" }}>
                                <strong>Key points:</strong>
                                <ul style={{ margin: "5px 0", paddingLeft: "20px" }}>
                                    {[
                                        <li key={p} style={{ marginBottom: "3px" }}>{p}</li>
                                        for p in f.points
                                    ]}
                                </ul>
                            </div>
                            <details style={{ marginTop: "10px", fontSize: "14px", color: "#555" }}>
                                <summary style={{ cursor: "pointer", fontWeight: "bold" }}>View original feedback</summary>
                                <p style={{ margin: "10px 0 0 0", whiteSpace: "pre-wrap", fontFamily: "monospace", backgroundColor: "rgba(0,0,0,0.05)", padding: "10px", borderRadius: "3px" }}>
                                    {f.text}
                                </p>
                            </details>
                        </div>
                        for f in feedback_list
                    ]}
                </div>
            }
            {not feedback_list or len(feedback_list) == 0 and
                <p style={{ color: "#666" }}>No feedback yet. Add some above to get started.</p>
            }
        </div>
    </div>
}

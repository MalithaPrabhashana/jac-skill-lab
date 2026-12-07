import from "@jac/runtime" { Link, Outlet, useNavigate, jacLogout }
import from store { add_feedback, list_feedback, delete_feedback, Feedback, Sentiment }

def:pub IndexPage -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def analyze {
        if not text.strip() {
            error = "Please paste some feedback first.";
            return;
        }
        loading = True;
        error = "";
        result: Feedback | None = None;
        result = await add_feedback(text);
        loading = False;
        if result is None {
            error = "Could not analyze feedback. Try again.";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_feedback(id);
        await load();
    }

    def get_sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#4CAF50"; }
        if s == Sentiment.NEGATIVE { return "#f44336"; }
        return "#FF9800";
    }

    <div>
        <div style={{backgroundColor: "#fff", padding: "20px", borderRadius: "8px", marginBottom: "30px", border: "1px solid #ddd"}}>
            <h2 style={{marginTop: 0}}>Paste Customer Feedback</h2>

            <label style={{display: "block", marginBottom: "8px", fontWeight: "bold"}}>
                Email or text message:
            </label>
            <textarea
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; error = ""; }}
                placeholder="Paste what a customer sent you..."
                disabled={loading}
                style={{
                    width: "100%",
                    minHeight: "100px",
                    padding: "10px",
                    border: "1px solid #ccc",
                    borderRadius: "4px",
                    fontFamily: "inherit",
                    fontSize: "14px",
                    boxSizing: "border-box",
                    opacity: loading and 0.6 or 1,
                    cursor: loading and "not-allowed" or "auto"
                }}
            />

            {error and <p style={{color: "#d32f2f", marginTop: "8px", fontSize: "14px", margin: "8px 0 0"}}>{error}</p>}

            <button
                onClick={lambda { analyze(); }}
                disabled={loading}
                style={{
                    marginTop: "12px",
                    padding: "10px 20px",
                    backgroundColor: loading and "#ccc" or "#2196F3",
                    color: "#fff",
                    border: "none",
                    borderRadius: "4px",
                    cursor: loading and "not-allowed" or "pointer",
                    fontWeight: "bold",
                    fontSize: "14px"
                }}
            >
                {loading and "Analyzing..." or "Analyze Feedback"}
            </button>
        </div>

        <div>
            <h2>Feedback Log</h2>
            {len(feedback_list) == 0 and <p style={{color: "#666", fontStyle: "italic"}}>
                No feedback logged yet. Paste a customer message above to get started.
            </p>}

            {len(feedback_list) > 0 and [
                <div key={jid(f)} style={{
                    backgroundColor: "#fff",
                    padding: "16px",
                    marginBottom: "12px",
                    borderRadius: "8px",
                    border: "1px solid #ddd",
                    borderLeft: f"4px solid {get_sentiment_color(f.sentiment)}"
                }}>
                    <div style={{display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "12px"}}>
                        <div>
                            <h3 style={{margin: "0 0 4px 0", color: "#333"}}>{f.subject}</h3>
                            <span style={{
                                display: "inline-block",
                                padding: "4px 8px",
                                borderRadius: "4px",
                                fontSize: "12px",
                                fontWeight: "bold",
                                color: "#fff",
                                backgroundColor: get_sentiment_color(f.sentiment)
                            }}>
                                {f.sentiment}
                            </span>
                        </div>
                        <button
                            onClick={lambda { remove(jid(f)); }}
                            style={{
                                padding: "6px 12px",
                                backgroundColor: "#f44336",
                                color: "#fff",
                                border: "none",
                                borderRadius: "4px",
                                cursor: "pointer",
                                fontSize: "12px"
                            }}
                        >
                            Delete
                        </button>
                    </div>

                    <div style={{marginBottom: "12px"}}>
                        <strong style={{display: "block", marginBottom: "6px", color: "#555"}}>Main points:</strong>
                        <ul style={{margin: "0", paddingLeft: "20px", color: "#666"}}>
                            {[<li key={i} style={{marginBottom: "4px"}}>{f.points[i]}</li> for i in range(len(f.points))]}
                        </ul>
                    </div>

                    <details style={{borderTop: "1px solid #eee", paddingTop: "12px", marginTop: "12px"}}>
                        <summary style={{cursor: "pointer", color: "#2196F3", fontWeight: "500"}}>
                            View original message
                        </summary>
                        <p style={{margin: "12px 0 0 0", color: "#666", whiteSpace: "pre-wrap", backgroundColor: "#f9f9f9", padding: "10px", borderRadius: "4px"}}>
                            {f.text}
                        </p>
                    </details>
                </div>
                for f in reversed(feedback_list)
            ]}
        </div>
    </div>
}

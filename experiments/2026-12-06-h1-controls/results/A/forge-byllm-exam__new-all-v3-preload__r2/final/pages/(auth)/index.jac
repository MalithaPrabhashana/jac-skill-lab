import from "@jac/runtime" { useNavigate }
import from store { Feedback, add_feedback, ListFeedback, Sentiment }

def:pub FeedbackPage -> JsxPage {
    has feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        success: str = "",
        loading: bool = False;

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        res: list[Feedback] = [];
        res = await (root spawn ListFeedback()).reports;
        feedback_list = res;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste feedback text";
            return;
        }
        loading = True;
        error = "";
        success = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        loading = False;
        if made is None {
            error = "Failed to analyze feedback";
            return;
        }
        success = "Feedback added!";
        text = "";
        await load();
    }

    <div>
        <h1>Customer Feedback Logger</h1>

        <div style={{ marginBottom: "30px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <form onSubmit={submit}>
                <label style={{ display: "block", marginBottom: "8px", fontWeight: "bold" }}>Paste customer feedback:</label>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste email, text, or any feedback here..."
                    style={{ width: "100%", minHeight: "80px", padding: "10px", boxSizing: "border-box", fontFamily: "monospace" }}/>
                <button type="submit" disabled={loading}
                    style={{ marginTop: "10px", padding: "10px 20px" }}>
                    {"Analyzing..." if loading else "Analyze & Add"}
                </button>
            </form>
            {error and <p style={{ color: "#d32f2f", marginTop: "10px" }}>{error}</p>}
            {success and <p style={{ color: "#388e3c", marginTop: "10px" }}>{success}</p>}
        </div>

        <h2>Feedback Log ({len(feedback_list)})</h2>
        {if len(feedback_list) == 0 {
            <p style={{ color: "#666" }}>No feedback yet.</p>
        } else {
            <div>
                {[
                    <div key={jid(f)} style={{ marginBottom: "20px", padding: "15px", border: "1px solid #ddd", borderRadius: "8px" }}>
                        <h3 style={{ margin: "0 0 10px 0" }}>{f.subject}</h3>
                        {<span style={{ display: "inline-block", padding: "3px 8px", borderRadius: "4px", fontSize: "0.85em", backgroundColor: "#c8e6c9" }}>{f.sentiment}</span> if f.sentiment == Sentiment.POSITIVE else (
                            <span style={{ display: "inline-block", padding: "3px 8px", borderRadius: "4px", fontSize: "0.85em", backgroundColor: "#ffcdd2" }}>{f.sentiment}</span> if f.sentiment == Sentiment.NEGATIVE else
                            <span style={{ display: "inline-block", padding: "3px 8px", borderRadius: "4px", fontSize: "0.85em", backgroundColor: "#e0e0e0" }}>{f.sentiment}</span>
                        )}
                        <div style={{ marginTop: "10px" }}>
                            <strong>Key points:</strong>
                            <ul style={{ margin: "5px 0", paddingLeft: "20px" }}>
                                {[<li key={i}>{p}</li> for (i, p) in enumerate(f.points)]}
                            </ul>
                        </div>
                        <details style={{ marginTop: "10px", fontSize: "0.9em", color: "#666" }}>
                            <summary>Show original</summary>
                            <p style={{ marginTop: "8px", marginBottom: "0", fontStyle: "italic" }}>{f.raw_text}</p>
                        </details>
                    </div>
                    for f in feedback_list
                ]}
            </div>
        }}
    </div>
}

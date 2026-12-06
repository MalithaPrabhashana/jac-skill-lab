import from "@jac/runtime" { Link }
import from store { Feedback, add_feedback, list_feedback, remove_feedback, FeedbackStats, Sentiment }

def sentiment_color(s: Sentiment) -> str {
    if s == Sentiment.POSITIVE { return "#4caf50"; }
    elif s == Sentiment.NEGATIVE { return "#f44336"; }
    else { return "#ff9800"; }
}

def:pub FeedbackPage -> JsxPage {
    has feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        success: str = "",
        loading: bool = False,
        stats: any = None;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
        res: any = None;
        res = root spawn FeedbackStats();
        stats = res;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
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

    async def remove(id: str) {
        ok: bool = False;
        ok = await remove_feedback(id);
        if ok {
            await load();
        }
    }

    button_opacity: float = 0.6 if loading else 1.0;
    submit_text: str = "Analyzing..." if loading else "Analyze Feedback";

    <div style={{ padding: "20px" }}>
        <div style={{ marginBottom: "30px", padding: "20px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <h2>Add Feedback</h2>
            <form onSubmit={add}>
                <textarea placeholder="Paste customer feedback here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ width: "100%", padding: "10px", minHeight: "120px", fontFamily: "monospace", boxSizing: "border-box", marginBottom: "10px" }}/>
                <button type="submit" disabled={loading} style={{ padding: "10px 20px", cursor: "pointer", opacity: button_opacity }}>
                    {submit_text}
                </button>
            </form>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
            {success and <p style={{ color: "green", marginTop: "10px" }}>{success}</p>}
        </div>

        {stats and <div style={{ marginBottom: "20px", padding: "15px", backgroundColor: "#e3f2fd", borderRadius: "8px" }}>
            <h3 style={{ margin: "0 0 10px 0" }}>Summary</h3>
            <p style={{ margin: "5px 0" }}>Positive: {stats.positive}</p>
            <p style={{ margin: "5px 0" }}>Negative: {stats.negative}</p>
            <p style={{ margin: "5px 0" }}>Neutral: {stats.neutral}</p>
        </div>}

        <h2>Feedback Log</h2>
        {len(feedback_list) == 0 and <p style={{ color: "#999" }}>No feedback yet</p>}
        {len(feedback_list) > 0 and <div>
            {[
                <div key={jid(f)} style={{ marginBottom: "15px", padding: "15px", border: "1px solid #ddd", borderRadius: "8px", borderLeft: "4px solid " + sentiment_color(f.sentiment) }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "10px" }}>
                        <div>
                            <h3 style={{ margin: "0 0 5px 0" }}>{f.subject}</h3>
                            <p style={{ margin: "0", color: "#666", fontSize: "0.9em" }}>
                                Sentiment: <span style={{ fontWeight: "bold", color: sentiment_color(f.sentiment) }}>{f.sentiment.name}</span>
                            </p>
                        </div>
                        <button onClick={lambda { remove(jid(f)); }} style={{ padding: "5px 10px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                            Delete
                        </button>
                    </div>
                    <p style={{ margin: "10px 0", padding: "10px", backgroundColor: "#fafafa", borderRadius: "4px", fontFamily: "monospace", fontSize: "0.9em", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>
                        {f.text}
                    </p>
                    <div style={{ marginTop: "10px" }}>
                        <strong>Key points:</strong>
                        <ul style={{ margin: "5px 0", paddingLeft: "20px" }}>
                            {[
                                <li>{p}</li>
                                for p in f.points
                            ]}
                        </ul>
                    </div>
                </div>
                for f in feedback_list
            ]}
        </div>}
    </div>
}

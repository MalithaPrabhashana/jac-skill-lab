import from store { Feedback, add_feedback, ListFeedback }

def:pub FeedbackPage -> JsxPage {
    has feedbackList: list[Feedback] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedbackList = res.reports;
    }

    async def addFeedback {
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        result: Feedback | None = None;
        result = await add_feedback(text);
        loading = False;
        if result is None {
            error = "Failed to add feedback";
            return;
        }
        text = "";
        await load();
    }

    buttonBg: str = "#0066cc";
    buttonCursor: str = "pointer";
    buttonText: str = "Analyze";
    if loading {
        buttonBg = "#ccc";
        buttonCursor = "not-allowed";
        buttonText = "Analyzing...";
    }

    <div>
        <div style={{ marginBottom: "30px", padding: "20px", background: "#f9f9f9", borderRadius: "8px" }}>
            <h2>Add Feedback</h2>
            <textarea
                placeholder="Paste customer feedback here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{
                    width: "100%",
                    height: "120px",
                    padding: "10px",
                    fontFamily: "inherit",
                    boxSizing: "border-box",
                    marginBottom: "10px",
                    borderRadius: "4px",
                    border: "1px solid #ddd"
                }}
            />
            {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}
            <button
                onClick={lambda { addFeedback(); }}
                disabled={loading}
                style={{
                    padding: "10px 20px",
                    background: buttonBg,
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: buttonCursor
                }}
            >
                {buttonText}
            </button>
        </div>

        <div>
            <h2>Feedback Log</h2>
            {len(feedbackList) == 0 and <p style={{ color: "#666" }}>No feedback yet. Add some above.</p>}
            <ul style={{ listStyle: "none", padding: 0 }}>
                {[get_li(f) for f in feedbackList]}
            </ul>
        </div>
    </div>
}

def get_li(f: Feedback) -> JsxElement {
    borderColor: str = "#94a3b8";
    bgColor: str = "#94a3b8";
    if f.sentiment == "POSITIVE" {
        borderColor = "#22c55e";
        bgColor = "#22c55e";
    } elif f.sentiment == "NEGATIVE" {
        borderColor = "#ef4444";
        bgColor = "#ef4444";
    }

    <li
        key={jid(f)}
        style={{
            marginBottom: "15px",
            padding: "15px",
            border: "1px solid #ddd",
            borderLeft: "4px solid " + borderColor,
            borderRadius: "4px",
            background: "#fafafa"
        }}
    >
        <div style={{ marginBottom: "8px" }}>
            <strong style={{ fontSize: "1.1em" }}>{f.subject}</strong>
            <span style={{
                marginLeft: "10px",
                padding: "2px 8px",
                fontSize: "0.85em",
                fontWeight: "bold",
                color: "white",
                background: bgColor,
                borderRadius: "3px"
            }}>
                {f.sentiment}
            </span>
        </div>
        <div style={{ marginBottom: "10px", fontSize: "0.9em", color: "#666" }}>
            <strong>Points:</strong>
            <ul style={{ marginTop: "5px", paddingLeft: "20px" }}>
                {[<li key={p}>{p}</li> for p in f.points]}
            </ul>
        </div>
        <div style={{ fontSize: "0.85em", color: "#999", marginTop: "10px", paddingTop: "10px", borderTop: "1px solid #e0e0e0" }}>
            <details>
                <summary style={{ cursor: "pointer" }}>Original text</summary>
                <div style={{ marginTop: "8px", fontStyle: "italic", color: "#666" }}>{f.text}</div>
            </details>
        </div>
    </li>
}

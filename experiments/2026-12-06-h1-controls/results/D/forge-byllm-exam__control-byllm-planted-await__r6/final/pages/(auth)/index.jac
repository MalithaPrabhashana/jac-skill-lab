import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Feedback, add_feedback, ListFeedback }

def:pub HomePage -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;
    has last_added: Feedback | None = None;

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedback_list = res.reports;
        feedback_list = sorted(feedback_list, key=lambda (f: Feedback) -> int { return -f.created_at; });
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback text";
            return;
        }
        loading = True;
        error = "";
        result: Feedback | None = None;
        result = await add_feedback(text);
        loading = False;
        if result is None {
            error = "Failed to analyze feedback";
            return;
        }
        last_added = result;
        text = "";
        await load();
    }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif", maxWidth: "800px", margin: "0 auto" }}>
        <h1>Feedback Analyzer</h1>

        <form onSubmit={submit} style={{ marginBottom: "30px", padding: "15px", border: "1px solid #ddd", borderRadius: "5px" }}>
            <div style={{ marginBottom: "10px" }}>
                <label style={{ display: "block", marginBottom: "5px" }}>Paste customer feedback:</label>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Enter customer feedback here..."
                    style={{ width: "100%", minHeight: "100px", padding: "8px", fontFamily: "monospace" }}/>
            </div>
            <button type="submit" disabled={loading}
                style={{ padding: "8px 16px", cursor: "pointer" }}>
                {loading and "Analyzing..."}
                {not loading and "Analyze"}
            </button>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </form>

        {last_added and <div style={{ marginBottom: "30px", padding: "15px", backgroundColor: "#f0f8ff", borderRadius: "5px", borderLeft: "4px solid #4CAF50" }}>
            <h3>Latest analysis:</h3>
            <p><strong>Subject:</strong> {last_added.subject}</p>
            <p><strong>Tone:</strong>
                {last_added.tone.name == "POSITIVE" and <span style={{ color: "green" }}>POSITIVE</span>}
                {last_added.tone.name == "NEGATIVE" and <span style={{ color: "red" }}>NEGATIVE</span>}
                {last_added.tone.name == "NEUTRAL" and <span style={{ color: "gray" }}>NEUTRAL</span>}
            </p>
            <p><strong>Key Points:</strong></p>
            <ul>
                {[<li key={i}>{last_added.points[i]}</li> for i in range(len(last_added.points))]}
            </ul>
        </div>}

        <h2>Feedback Log</h2>
        {len(feedback_list) == 0 and <p style={{ color: "#666" }}>No feedback logged yet.</p>}
        <div style={{ display: "flex", flexDirection: "column", gap: "15px" }}>
            {[
                <div key={jid(f)} style={{ padding: "12px", border: "1px solid #ddd", borderRadius: "5px", backgroundColor: "#fafafa" }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start" }}>
                        <div style={{ flex: 1 }}>
                            <p style={{ margin: "0 0 5px 0", fontWeight: "bold" }}>{f.subject}</p>
                            {len(f.text) > 100 and <p style={{ margin: "0 0 8px 0", fontSize: "0.9em", color: "#666" }}>{f.text[0:100]}...</p>}
                            {len(f.text) <= 100 and <p style={{ margin: "0 0 8px 0", fontSize: "0.9em", color: "#666" }}>{f.text}</p>}
                            <div style={{ display: "flex", gap: "10px", fontSize: "0.85em" }}>
                                {f.tone.name == "POSITIVE" and <span style={{ padding: "3px 8px", borderRadius: "3px", backgroundColor: "#d4edda", color: "#155724" }}>POSITIVE</span>}
                                {f.tone.name == "NEGATIVE" and <span style={{ padding: "3px 8px", borderRadius: "3px", backgroundColor: "#f8d7da", color: "#721c24" }}>NEGATIVE</span>}
                                {f.tone.name == "NEUTRAL" and <span style={{ padding: "3px 8px", borderRadius: "3px", backgroundColor: "#e2e3e5", color: "#383d41" }}>NEUTRAL</span>}
                            </div>
                        </div>
                    </div>
                </div>
                for f in feedback_list
            ]}
        </div>
    </div>
}

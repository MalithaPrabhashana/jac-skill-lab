import from "@jac/runtime" { useLocation }
import from store { Feedback, add_feedback, list_feedback, remove_feedback }

def:pub FeedbackPage -> JsxPage {
    has feedbacks: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        feedbacks = await list_feedback();
    }

    async def addFeedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        if made is None {
            error = "Failed to analyze feedback";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    async def removeFeedback(id: str) {
        await remove_feedback(id);
        await load();
    }

    sentimentColor = lambda (s: str) -> str {
        if s == "POSITIVE" { return "#4CAF50"; }
        if s == "NEGATIVE" { return "#f44336"; }
        return "#2196F3";
    };

    btnBg: str = "#2196F3";
    btnText: str = "Analyze Feedback";
    if loading {
        btnBg = "#ccc";
        btnText = "Analyzing...";
    }

    <div>
        <div style={{"marginBottom": "30px", "backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "border": "1px solid #eee"}}>
            <h2 style={{"marginTop": "0"}}>Submit Feedback</h2>
            <form onSubmit={addFeedback}>
                <textarea
                    placeholder="Paste customer feedback here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "100px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box", "fontFamily": "inherit", "marginBottom": "10px"}}
                />
                {error and <p style={{"color": "red"}}>{error}</p>}
                <button
                    type="submit"
                    disabled={loading}
                    style={{"padding": "10px 20px", "backgroundColor": btnBg, "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                >
                    {btnText}
                </button>
            </form>
        </div>

        <div>
            <h2>Feedback Log</h2>
            {len(feedbacks) == 0 and <p>No feedback yet. Submit some to get started.</p>}
            {len(feedbacks) > 0 and [
                <div key={jid(f)} style={{"marginBottom": "20px", "padding": "15px", "borderRadius": "8px", "border": "1px solid #eee", "backgroundColor": "#fafafa"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "marginBottom": "10px"}}>
                        <div>
                            <h3 style={{"margin": "0 0 8px 0", "fontSize": "16px"}}>{f.subject}</h3>
                            <span style={{"display": "inline-block", "padding": "4px 12px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "color": "white", "backgroundColor": sentimentColor(f.sentiment)}}>
                                {f.sentiment}
                            </span>
                        </div>
                        <button
                            onClick={lambda { removeFeedback(jid(f)); }}
                            style={{"padding": "6px 12px", "backgroundColor": "#f0f0f0", "border": "1px solid #ddd", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}
                        >
                            Delete
                        </button>
                    </div>
                    <div style={{"marginBottom": "10px", "paddingBottom": "10px", "borderBottom": "1px solid #e0e0e0"}}>
                        <p style={{"margin": "0", "color": "#333", "fontSize": "14px", "lineHeight": "1.5"}}>{f.text}</p>
                    </div>
                    <div style={{"backgroundColor": "white", "padding": "10px", "borderRadius": "4px"}}>
                        <strong>Key points:</strong>
                        <ul style={{"margin": "5px 0 0 0", "paddingLeft": "20px", "fontSize": "14px"}}>
                            {[
                                <li key={i}>
                                    {f.points[i]}
                                </li>
                                for i in range(len(f.points))
                            ]}
                        </ul>
                    </div>
                </div>
                for f in feedbacks
            ]}
        </div>
    </div>
}

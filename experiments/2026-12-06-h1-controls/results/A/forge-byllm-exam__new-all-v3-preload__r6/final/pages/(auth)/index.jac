import from "@jac/runtime" { Link }
import from store { Feedback, add_feedback, ListFeedback }
import from analyzer { Sentiment }

def sentimentColor(s: Sentiment) -> str {
    if s == "POSITIVE" { return "#28a745"; }
    if s == "NEGATIVE" { return "#dc3545"; }
    return "#6c757d";
}

def sentimentBgColor(s: Sentiment) -> str {
    if s == "POSITIVE" { return "#d4edda"; }
    if s == "NEGATIVE" { return "#f8d7da"; }
    return "#e2e3e5";
}

def sentimentTextColor(s: Sentiment) -> str {
    if s == "POSITIVE" { return "#155724"; }
    if s == "NEGATIVE" { return "#721c24"; }
    return "#383d41";
}

def:pub HomePage -> JsxPage {
    has text: str = "";
    has feedback_list: list[Feedback] = [];
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedback_list = sorted(res.reports, key=lambda (f: Feedback) -> float { return -f.timestamp; });
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        result: Feedback | None = None;
        ts: float = float(Date().getTime() / 1000);
        result = await add_feedback(text, ts);
        if result is None {
            error = "Failed to process feedback";
            loading = False;
            return;
        }
        text = "";
        await load();
        loading = False;
    }

    <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>Enter Customer Feedback</h2>
            <form onSubmit={submit}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste customer feedback here..."
                    disabled={loading}
                    style={{"display": "block", "width": "100%", "height": "120px", "padding": "10px", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box", "marginBottom": "10px"}}/>
                <button type="submit" disabled={loading} style={{"padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    {loading and "Analyzing..." or "Analyze Feedback"}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log</h2>
            {len(feedback_list) == 0 and <p style={{"color": "#666"}}>No feedback entries yet.</p>}
            {[
                <div key={jid(f)} style={{"marginBottom": "20px", "padding": "15px", "borderLeftWidth": "4px", "borderLeftStyle": "solid", "borderLeftColor": sentimentColor(f.sentiment), "backgroundColor": "#fafafa"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "8px"}}>
                        <h3 style={{"margin": "0", "color": "#333"}}>{f.subject}</h3>
                        <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": sentimentBgColor(f.sentiment), "color": sentimentTextColor(f.sentiment)}}>
                            {f.sentiment}
                        </span>
                    </div>
                    <div style={{"marginBottom": "10px"}}>
                        {[
                            <div key={pt} style={{"marginBottom": "4px", "paddingLeft": "20px", "position": "relative"}}>
                                <span style={{"position": "absolute", "left": "0"}}>•</span>
                                {pt}
                            </div>
                            for pt in f.points
                        ]}
                    </div>
                    <details style={{"fontSize": "13px", "color": "#666", "marginTop": "8px"}}>
                        <summary style={{"cursor": "pointer"}}>Original message</summary>
                        <p style={{"marginTop": "8px", "padding": "10px", "backgroundColor": "white", "borderRadius": "4px", "whiteSpace": "pre-wrap"}}>{f.text}</p>
                    </details>
                </div>
                for f in feedback_list
            ]}
        </div>
    </div>
}

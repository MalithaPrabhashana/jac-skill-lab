import from "@jac/runtime" { useNavigate, jacLogout }
import from store { Feedback, add_feedback, ListFeedback }

def:pub HomePage -> JsxPage {
    has feedbacks: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedbacks = sorted(res.reports, key=lambda (f: Feedback) -> int { return -f.created_at; });
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        if made is None {
            error = "Please enter feedback text";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    def sentimentColor(s: str) -> str {
        if s == "positive" { return "#4CAF50"; }
        if s == "negative" { return "#f44336"; }
        return "#2196F3";
    }


    <div>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2>Submit Feedback</h2>
            <form onSubmit={submit}>
                <textarea value={text}
                    placeholder="Paste customer feedback here..."
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "12px", "borderRadius": "4px", "border": "1px solid #ddd", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box", "marginBottom": "10px"}}/>
                <button type="submit" disabled={loading} style={{"padding": "10px 20px", "cursor": loading and "not-allowed" or "pointer", "borderRadius": "4px", "border": "none", "backgroundColor": loading and "#ccc" or "#2196F3", "color": "white", "fontWeight": "bold"}}>
                    {loading and "Analyzing..." or "Analyze"}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <h2>Feedback Log</h2>
        {len(feedbacks) == 0 and <p style={{"color": "#666"}}>No feedback entries yet.</p>}
        <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
            {[
                <div key={jid(f)} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "backgroundColor": "#fafafa"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                        <h3 style={{"margin": "0", "flex": "1"}}>{f.subject}</h3>
                        <span style={{"backgroundColor": sentimentColor(f.sentiment), "color": "white", "padding": "4px 12px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "textTransform": "uppercase", "whiteSpace": "nowrap", "marginLeft": "10px"}}>
                            {f.sentiment}
                        </span>
                    </div>
                    <p style={{"color": "#666", "fontSize": "12px", "margin": "0 0 10px 0"}}>{f.formatted_date}</p>
                    <ul style={{"margin": "10px 0", "paddingLeft": "20px"}}>
                        {[
                            <li key={i} style={{"marginBottom": "5px"}}>
                                {f.points[i]}
                            </li>
                            for i in range(len(f.points))
                        ]}
                    </ul>
                    <details style={{"marginTop": "10px"}}>
                        <summary style={{"cursor": "pointer", "color": "#2196F3"}}>View original text</summary>
                        <p style={{"margin": "10px 0 0 0", "padding": "10px", "backgroundColor": "white", "borderRadius": "4px", "borderLeft": "3px solid #2196F3", "whiteSpace": "preWrap"}}>
                            {f.text}
                        </p>
                    </details>
                </div>
                for f in feedbacks
            ]}
        </div>
    </div>
}

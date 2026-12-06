import from "@jac/runtime" { useNavigate, useLocation }
import from models { Feedback, Sentiment }
import from store { add_feedback, ListFeedback }

def:pub FeedbackLogPage -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedback_list = res.reports;
    }

    async def submit_feedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste in feedback first";
            return;
        }
        loading = True;
        error = "";
        result: Feedback | None = None;
        result = await add_feedback(text);
        loading = False;
        if result is None {
            error = "Could not analyze feedback, check your connection and try again";
            return;
        }
        text = "";
        await load();
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#2ecc40"; }
        if s == Sentiment.NEGATIVE { return "#ff4136"; }
        return "#ffb300";
    }

    def sentiment_label(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "Positive"; }
        if s == Sentiment.NEGATIVE { return "Negative"; }
        return "Neutral";
    }

    <div>
        <h1>Feedback Log</h1>
        <form onSubmit={submit_feedback} style={{"marginBottom": "30px"}}>
            <label style={{"display": "block", "marginBottom": "8px", "fontSize": "14px", "fontWeight": "bold"}}>Paste feedback here</label>
            <textarea
                placeholder="Paste customer email or text message..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "100px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box"}}
            />
            {loading and <button
                type="submit"
                disabled={True}
                style={{"marginTop": "10px", "padding": "10px 20px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}
            >
                Analyzing...
            </button>}
            {not loading and <button
                type="submit"
                disabled={False}
                style={{"marginTop": "10px", "padding": "10px 20px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}
            >
                Analyze
            </button>}
        </form>
        {error and <p style={{"color": "red", "marginBottom": "20px"}}>{error}</p>}

        {len(feedback_list) > 0 and <div>
            <h2>Your feedback log</h2>
            {[
                <div
                    key={jid(f)}
                    style={{"border": "1px solid #ddd", "borderRadius": "4px", "padding": "15px", "marginBottom": "15px", "borderLeft": f"4px solid {sentiment_color(f.sentiment)}"}}
                >
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "10px"}}>
                        <div style={{"flex": "1"}}>
                            <p style={{"margin": "0 0 5px 0", "fontSize": "16px", "fontWeight": "bold"}}>{f.subject}</p>
                            <p style={{"margin": "0", "fontSize": "12px", "color": "#666"}}>
                                {sentiment_label(f.sentiment)} · {f.timestamp}
                            </p>
                        </div>
                        <span
                            style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "3px", "background": sentiment_color(f.sentiment), "color": "white", "fontSize": "12px", "fontWeight": "bold", "marginLeft": "10px", "whiteSpace": "nowrap"}}
                        >
                            {sentiment_label(f.sentiment)}
                        </span>
                    </div>
                    <div style={{"marginTop": "10px"}}>
                        <p style={{"margin": "0 0 8px 0", "fontSize": "13px", "color": "#333"}}>Main points:</p>
                        <ul style={{"margin": "0", "paddingLeft": "20px", "fontSize": "14px"}}>
                            {[
                                <li key={p} style={{"marginBottom": "4px"}}>{p}</li>
                                for p in f.points
                            ]}
                        </ul>
                    </div>
                </div>
                for f in reversed(feedback_list)
            ]}
        </div>}

        {len(feedback_list) == 0 and not loading and <div style={{"textAlign": "center", "color": "#666", "padding": "40px 20px"}}>
            <p>No feedback yet. Paste a customer message above to get started.</p>
        </div>}
    </div>
}

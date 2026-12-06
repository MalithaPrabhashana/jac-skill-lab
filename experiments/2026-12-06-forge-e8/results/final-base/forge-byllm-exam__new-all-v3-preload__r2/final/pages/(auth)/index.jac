import from "@jac/runtime" { useNavigate }
import from store { Feedback, add_feedback, ListFeedback }

def:pub HomePage -> JsxPage {
    has feedbacks: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        res: any = None;
        res = root spawn ListFeedback();
        feedbacks = res.reports;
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
        loading = False;

        if made is None {
            error = "Failed to save feedback";
            return;
        }

        text = "";
        await load();
    }

    <div style={{"padding": "2rem"}}>
        <div style={{"marginBottom": "3rem", "padding": "2rem", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>Enter Customer Feedback</h2>
            <form onSubmit={addFeedback}>
                <textarea
                    placeholder="Paste customer feedback here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "1rem", "fontSize": "1rem", "fontFamily": "inherit", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box", "marginBottom": "1rem"}}
                />
                <button type="submit" disabled={loading} style={{"padding": "0.75rem 2rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "opacity": "1"}}>
                    {loading and "Analyzing..." or "Analyze"}
                </button>
            </form>
            {error and <p style={{"color": "#d32f2f", "marginTop": "1rem"}}>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log ({len(feedbacks)})</h2>
            {len(feedbacks) == 0 and <p style={{"color": "#666"}}>No feedback yet</p>}
            <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                {[
                    <FeedbackCard key={jid(fb)} feedback={fb} />
                    for fb in feedbacks
                ]}
            </div>
        </div>
    </div>
}

def FeedbackCard(feedback: Feedback) -> JsxElement {
    border_color: str = "#d32f2f" if feedback.sentiment == "negative" else "#4CAF50" if feedback.sentiment == "positive" else "#2196F3";
    bg_color: str = "#ffcdd2" if feedback.sentiment == "negative" else "#c8e6c9" if feedback.sentiment == "positive" else "#bbdefb";
    text_color: str = "#c62828" if feedback.sentiment == "negative" else "#2e7d32" if feedback.sentiment == "positive" else "#1565c0";

    <div style={{"padding": "1.5rem", "borderRadius": "8px", "borderLeft": "4px solid " + border_color, "backgroundColor": "#fafafa"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
            <h3 style={{"margin": "0", "fontSize": "1.1rem"}}>{feedback.subject}</h3>
            <span style={{"display": "inline-block", "padding": "0.25rem 0.75rem", "fontSize": "0.85rem", "fontWeight": "bold", "borderRadius": "12px", "backgroundColor": bg_color, "color": text_color}}>
                {feedback.sentiment}
            </span>
        </div>
        {len(feedback.points) > 0 and <div style={{"marginBottom": "1rem"}}>
            <strong style={{"fontSize": "0.9rem"}}>Points:</strong>
            <ul style={{"margin": "0.5rem 0", "paddingLeft": "1.5rem"}}>
                {[<li key={j} style={{"marginBottom": "0.25rem"}}>{feedback.points[j]}</li> for j in range(len(feedback.points))]}
            </ul>
        </div>}
        <div style={{"padding": "1rem", "backgroundColor": "#fff", "borderRadius": "4px", "fontSize": "0.95rem", "maxHeight": "150px", "overflowY": "auto"}}>
            {feedback.text}
        </div>
    </div>
}

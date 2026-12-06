import from store { Feedback, add_feedback, remove_feedback, ListFeedback, Sentiment }

def:pub IndexPage -> JsxPage {
    has feedbacks: list[Feedback] = [],
        text: str = "",
        error: str = "",
        working: bool = False;

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedbacks = res.reports;
        feedbacks.reverse();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if working { return; }
        working = True;
        error = "";

        feedback: Feedback | None = None;
        feedback = await add_feedback(text);
        if feedback is None {
            error = "Could not save, check your connection and try again";
            working = False;
            return;
        }
        text = "";
        working = False;
        await load();
    }

    async def remove(id: str) {
        await remove_feedback(id);
        await load();
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#4CAF50"; }
        elif s == Sentiment.NEGATIVE { return "#F44336"; }
        else { return "#999"; }
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "1rem"}}>
        <h1>Customer Feedback</h1>

        <form onSubmit={add} style={{"marginBottom": "2rem", "padding": "1.5rem", "backgroundColor": "#f5f5f5", "borderRadius": "4px"}}>
            <div>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Paste feedback here</label>
                <textarea
                    placeholder="Enter customer feedback"
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "minHeight": "100px", "boxSizing": "border-box", "fontFamily": "inherit"}}
                />
            </div>
            {error and <p style={{"color": "red", "marginTop": "0.5rem"}}>{error}</p>}
            <button type="submit" disabled={working} style={{"marginTop": "1rem", "padding": "0.75rem 1.5rem", "backgroundColor": "working and #ccc or #0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "working and default or pointer"}}>
                {working and "Working..." or "Analyze feedback"}
            </button>
        </form>

        {len(feedbacks) == 0 and <p style={{"textAlign": "center", "color": "#999"}}>No feedback yet. Add one above to get started.</p>}

        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
            {[
                <div key={jid(f)} style={{"padding": "1.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "borderLeft": "4px solid " + sentiment_color(f.sentiment)}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
                        <h3 style={{"margin": "0"}}>{f.subject}</h3>
                        <button onClick={lambda { remove(jid(f)); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                    </div>
                    <p style={{"margin": "0.5rem 0", "fontSize": "0.9rem", "color": "#666"}}>
                        Sentiment: <span style={{"color": sentiment_color(f.sentiment), "fontWeight": "bold"}}>{str(f.sentiment).split(".")[1]}</span>
                    </p>
                    <div style={{"marginTop": "0.75rem"}}>
                        <p style={{"fontWeight": "bold", "fontSize": "0.9rem"}}>Main points:</p>
                        <ul style={{"margin": "0.5rem 0", "paddingLeft": "1.5rem"}}>
                            {[<li key={point} style={{"marginBottom": "0.25rem"}}>{point}</li> for point in f.points]}
                        </ul>
                    </div>
                </div>
                for f in feedbacks
            ]}
        </div>
    </div>
}

import from "@jac/runtime" { Link }
import from store { analyze_feedback, add_feedback, get_feedback_list, Feedback, FeedbackAnalysis, Sentiment }

def:pub IndexPage -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has isAnalyzing: bool = False;

    can with entry {
        load();
    }

    async def load {
        feedback_list = await get_feedback_list();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste feedback text";
            return;
        }

        isAnalyzing = True;
        error = "";
        success = "";

        analysis: FeedbackAnalysis | None = None;
        analysis = await analyze_feedback(text);

        if analysis is None {
            error = "Could not analyze feedback";
            isAnalyzing = False;
            return;
        }

        created: Feedback | None = None;
        created = await add_feedback(text, analysis.subject, analysis.points, analysis.sentiment);

        if created is None {
            error = "Could not save feedback";
            isAnalyzing = False;
            return;
        }

        success = "Feedback added!";
        text = "";
        isAnalyzing = False;
        await load();
    }

    button_bg: str = "#8b6f47";
    button_cursor: str = "pointer";
    if isAnalyzing {
        button_bg = "#ccc";
        button_cursor = "default";
    }

    <div style={{"padding": "2rem", "maxWidth": "800px", "margin": "0 auto"}}>
        <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "marginBottom": "2rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <h2 style={{"color": "#8b6f47", "marginTop": "0"}}>Paste Customer Feedback</h2>
            <form onSubmit={handle_submit}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Feedback Text</label>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste email or message text here..."
                    style={{"width": "100%", "minHeight": "120px", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontFamily": "inherit", "fontSize": "1rem"}}/>
                {error and <p style={{"color": "#d32f2f", "marginTop": "0.5rem"}}>{error}</p>}
                {success and <p style={{"color": "#2e7d32", "marginTop": "0.5rem"}}>{success}</p>}
                <button type="submit" disabled={isAnalyzing} style={{"marginTop": "1rem", "padding": "0.75rem 1.5rem", "backgroundColor": button_bg, "color": "white", "border": "none", "borderRadius": "4px", "cursor": button_cursor, "fontWeight": "bold"}}>
                    {isAnalyzing and "Working..."}
                    {not isAnalyzing and "Analyze Feedback"}
                </button>
            </form>
        </div>

        <h2 style={{"color": "#8b6f47"}}>Feedback Log</h2>
        {len(feedback_list) == 0 and <p style={{"color": "#666"}}>No feedback yet. Paste some above to get started.</p>}
        <div>
            {[render_feedback(f) for f in feedback_list]}
        </div>
    </div>
}

def:pub format_time(ts: float) -> str {
    d = Date(int(ts * 1000));
    return d.toLocaleString();
}

def:pub render_feedback(f: Feedback) -> JsxElement {
    border_color: str = "#666";
    if f.sentiment == Sentiment.POSITIVE {
        border_color = "#2e7d32";
    } elif f.sentiment == Sentiment.NEGATIVE {
        border_color = "#d32f2f";
    }

    bg_color: str = "#f5f5f5";
    text_color: str = "#666";
    if f.sentiment == Sentiment.POSITIVE {
        bg_color = "#e8f5e9";
        text_color = "#2e7d32";
    } elif f.sentiment == Sentiment.NEGATIVE {
        bg_color = "#ffebee";
        text_color = "#d32f2f";
    }

    sentiment_name: str = "Neutral";
    if f.sentiment == Sentiment.POSITIVE {
        sentiment_name = "Positive";
    } elif f.sentiment == Sentiment.NEGATIVE {
        sentiment_name = "Negative";
    }

    formatted_time: str = format_time(f.created_at);

    <div key={jid(f)} style={{"backgroundColor": "white", "padding": "1.5rem", "marginBottom": "1rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "borderLeft": "4px solid " + border_color}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
            <h3 style={{"margin": "0", "color": "#333", "flex": "1"}}>{f.subject}</h3>
            <span style={{"padding": "0.25rem 0.75rem", "backgroundColor": bg_color, "color": text_color, "borderRadius": "4px", "fontSize": "0.875rem", "fontWeight": "bold", "whiteSpace": "nowrap"}}>{sentiment_name}</span>
        </div>
        <p style={{"color": "#666", "margin": "0.5rem 0", "lineHeight": "1.6"}}>{f.text}</p>
        {len(f.points) > 0 and <div style={{"marginTop": "0.75rem"}}>
            <p style={{"margin": "0.5rem 0 0.25rem 0", "fontWeight": "bold", "color": "#333"}}>Main points:</p>
            <ul style={{"margin": "0.25rem 0 0 1.5rem", "color": "#666"}}>
                {[<li key={pt}>{pt}</li> for pt in f.points]}
            </ul>
        </div>}
        <p style={{"margin": "0.75rem 0 0 0", "fontSize": "0.875rem", "color": "#999"}}>{formatted_time}</p>
    </div>
}

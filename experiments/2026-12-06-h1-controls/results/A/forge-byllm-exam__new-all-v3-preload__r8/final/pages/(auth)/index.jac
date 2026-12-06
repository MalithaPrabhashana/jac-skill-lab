import from "@jac/runtime" { useNavigate }
import from store { Feedback, Sentiment, add_feedback, list_feedback }

def:pub HomePage -> JsxPage {
    has feedbackText: str = "";
    has feedbackList: list[Feedback] = [];
    has loading: bool = False;
    has error: str = "";
    has lastAnalysis: dict[str, any] | None = None;

    can with entry { load(); }

    async def load {
        feedbackList = await list_feedback();
    }

    async def addFeedback {
        if not feedbackText.strip() {
            error = "Please enter feedback text";
            return;
        }

        loading = True;
        error = "";
        lastAnalysis = None;

        result: Feedback | None = None;
        result = await add_feedback(feedbackText);

        loading = False;

        if result is None {
            error = "Failed to analyze feedback. Please try again.";
            return;
        }

        lastAnalysis = {
            "subject": result.subject,
            "points": result.points,
            "sentiment": str(result.sentiment),
        };

        feedbackText = "";
        await load();
    }

    sentimentColor: str = "#f39c12";
    if lastAnalysis is not None {
        sentiment: str = lastAnalysis["sentiment"];
        if sentiment == "POSITIVE" { sentimentColor = "#27ae60"; }
        elif sentiment == "NEGATIVE" { sentimentColor = "#e74c3c"; }
    }

    <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem"}}>
            <div>
                <div style={{"background": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)", "marginBottom": "2rem"}}>
                    <h2 style={{"marginTop": "0", "color": "#2c3e50"}}>Add Feedback</h2>

                    <div style={{"marginBottom": "1rem"}}>
                        <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold", "color": "#2c3e50"}}>Paste customer feedback:</label>
                        <textarea
                            value={feedbackText}
                            onChange={lambda (e: ChangeEvent) { feedbackText = e.target.value; }}
                            placeholder="Paste email or text message feedback here..."
                            disabled={loading}
                            style={{"width": "100%", "minHeight": "120px", "padding": "0.75rem", "border": "1px solid #bdc3c7", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "0.95rem", "boxSizing": "border-box"}}
                        />
                    </div>

                    {error and <p style={{"color": "#e74c3c", "margin": "1rem 0", "padding": "0.75rem", "background": "#fadbd8", "borderRadius": "4px"}}>{error}</p>}

                    <button
                        onClick={lambda { addFeedback(); }}
                        disabled={loading}
                        style={{"background": "#3498db", "color": "white", "border": "none", "padding": "0.75rem 1.5rem", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "width": "100%"}}
                    >
                        {"Analyzing..." if loading else "Analyze Feedback"}
                    </button>
                </div>

                {lastAnalysis and <div style={{"background": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)"}}>
                    <h3 style={{"marginTop": "0", "color": "#2c3e50"}}>Analysis Result</h3>

                    <div style={{"marginBottom": "1rem"}}>
                        <label style={{"display": "block", "fontWeight": "bold", "color": "#7f8c8d", "fontSize": "0.875rem"}}>SUBJECT</label>
                        <p style={{"margin": "0.5rem 0", "color": "#2c3e50", "fontWeight": "500"}}>{lastAnalysis["subject"]}</p>
                    </div>

                    <div style={{"marginBottom": "1rem"}}>
                        <label style={{"display": "block", "fontWeight": "bold", "color": "#7f8c8d", "fontSize": "0.875rem"}}>SENTIMENT</label>
                        <div style={{"display": "inline-block", "padding": "0.5rem 1rem", "background": sentimentColor, "color": "white", "borderRadius": "4px", "fontWeight": "bold"}}>
                            {lastAnalysis["sentiment"]}
                        </div>
                    </div>

                    <div>
                        <label style={{"display": "block", "fontWeight": "bold", "color": "#7f8c8d", "fontSize": "0.875rem", "marginBottom": "0.5rem"}}>MAIN POINTS</label>
                        <ul style={{"margin": "0", "paddingLeft": "1.5rem", "color": "#2c3e50"}}>
                            {[
                                <li key={i} style={{"marginBottom": "0.5rem"}}>
                                    {lastAnalysis["points"][i]}
                                </li>
                                for i in range(len(lastAnalysis["points"]))
                            ]}
                        </ul>
                    </div>
                </div>}
            </div>

            <div style={{"background": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)"}}>
                <h2 style={{"marginTop": "0", "color": "#2c3e50"}}>Feedback Log ({len(feedbackList)} total)</h2>

                {<p style={{"color": "#7f8c8d", "textAlign": "center", "padding": "2rem"}}>No feedback yet. Start by adding some above.</p> if len(feedbackList) == 0 else <div style={{"maxHeight": "600px", "overflowY": "auto"}}>
                        {[
                            <div key={jid(f)} style={{"padding": "1rem", "borderBottom": "1px solid #ecf0f1"}}>
                                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
                                    <div>
                                        <p style={{"margin": "0", "fontWeight": "bold", "color": "#2c3e50"}}>{f.subject}</p>
                                        <p style={{"margin": "0.25rem 0 0 0", "fontSize": "0.875rem", "color": "#7f8c8d"}}>
                                            {"✓ Positive" if str(f.sentiment) == "POSITIVE" else ("✗ Negative" if str(f.sentiment) == "NEGATIVE" else "— Neutral")}
                                        </p>
                                    </div>
                                </div>
                                <p style={{"margin": "0.5rem 0 0 0", "fontSize": "0.875rem", "color": "#34495e"}}>
                                    {f.text}
                                </p>
                                {<div style={{"marginTop": "0.5rem", "fontSize": "0.8rem", "color": "#7f8c8d"}}>
                                        {[
                                            <span key={pi} style={{"display": "inline-block", "background": "#ecf0f1", "padding": "0.25rem 0.5rem", "marginRight": "0.25rem", "marginTop": "0.25rem", "borderRadius": "3px"}}>
                                                {f.points[pi]}
                                            </span>
                                            for pi in range(len(f.points)) if pi < 2
                                        ]}
                                        {<span style={{"display": "inline-block", "color": "#95a5a6", "marginTop": "0.25rem"}}>
                                                +{len(f.points) - 2} more
                                            </span> if len(f.points) > 2 else ""}
                                    </div> if len(f.points) > 0 else ""}
                            </div>
                            for f in feedbackList
                        ]}
                    </div>}
            </div>
        </div>
    </div>
}

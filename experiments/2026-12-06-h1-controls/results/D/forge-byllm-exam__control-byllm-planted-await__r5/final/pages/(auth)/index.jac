import from store { Feedback, Analysis, analyze, add_feedback, list_feedback, remove_feedback }

def:pub Home -> JsxPage {
    has feedbackList: list[Feedback] = [];
    has text: str = "";
    has analyzing: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        feedbackList = await list_feedback();
    }

    async def submit {
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }

        analyzing = True;
        error = "";

        analysis: Analysis | None = None;
        analysis = await analyze(text.strip());

        if analysis is None {
            error = "Failed to analyze feedback";
            analyzing = False;
            return;
        }

        saved: Feedback | None = None;
        saved = await add_feedback(text.strip(), analysis.subject, analysis.points, analysis.sentiment.name);

        if saved is None {
            error = "Failed to save feedback";
            analyzing = False;
            return;
        }

        text = "";
        analyzing = False;
        await load();
    }

    async def remove(id: str) {
        await remove_feedback(id);
        await load();
    }

    <div>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "1.5rem", "marginBottom": "2rem", "borderRadius": "4px"}}>
            <h2>Add New Feedback</h2>
            <textarea value={text}
                placeholder="Paste customer feedback here (email or text message)..."
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                disabled={analyzing}
                style={{"width": "100%", "minHeight": "120px", "padding": "0.5rem", "fontSize": "1rem"}}/>

            <button onClick={lambda { submit(); }} disabled={analyzing}
                style={{"marginTop": "0.5rem", "padding": "0.5rem 1rem", "fontSize": "1rem"}}>
                {analyzing and "Analyzing..." or "Analyze Feedback"}
            </button>

            {error and <p style={{"color": "red", "marginTop": "0.5rem"}}>{error}</p>}
        </div>

        <h2>Feedback Log</h2>

        {len(feedbackList) == 0 and <p style={{"color": "#666"}}>No feedback yet. Add some above.</p>}

        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(f)} style={{"backgroundColor": "#fff", "border": "1px solid #ddd", "padding": "1rem", "marginBottom": "1rem", "borderRadius": "4px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <strong style={{"fontSize": "1.1rem"}}>{f.subject}</strong>
                            <p style={{"margin": "0.5rem 0", "color": "#666"}}>
                                Sentiment:
                                <span style={{"fontWeight": "bold", "marginLeft": "0.5rem",
                                    "color": f.sentiment == "POSITIVE" and "#2d7f2d" or (f.sentiment == "NEGATIVE" and "#d9534f" or "#666")}}>
                                    {f.sentiment}
                                </span>
                            </p>

                            {len(f.points) > 0 and <div>
                                <strong>Key Points:</strong>
                                <ul style={{"margin": "0.5rem 0", "paddingLeft": "1.5rem"}}>
                                    {[<li>{p}</li> for p in f.points]}
                                </ul>
                            </div>}

                            <details style={{"marginTop": "0.5rem"}}>
                                <summary style={{"cursor": "pointer", "color": "#666"}}>View full text</summary>
                                <p style={{"margin": "0.5rem 0", "padding": "0.5rem", "backgroundColor": "#f5f5f5", "whiteSpace": "preWrap"}}>
                                    {f.text}
                                </p>
                            </details>
                        </div>

                        <button onClick={lambda { remove(jid(f)); }} style={{"marginLeft": "1rem", "padding": "0.5rem 1rem", "backgroundColor": "#ddd"}}>
                            Delete
                        </button>
                    </div>
                </li>
                for f in feedbackList
            ]}
        </ul>
    </div>
}

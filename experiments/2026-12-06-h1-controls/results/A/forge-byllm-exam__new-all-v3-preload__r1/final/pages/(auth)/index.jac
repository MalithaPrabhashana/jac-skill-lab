import from "@jac/runtime" { Link }
import from store { Feedback, add_feedback, list_feedback, remove_feedback }

def:pub Dashboard -> JsxPage {
    has feedbacks: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        feedbacks = await list_feedback();
    }

    async def addFeedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste feedback";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        loading = False;
        if made is None {
            error = "Failed to analyze feedback";
            return;
        }
        text = "";
        await load();
    }

    async def deleteFeedback(id: str) {
        await remove_feedback(id);
        await load();
    }

    def getSentimentBgColor(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "#c8e6c9"; }
        elif sentiment == "NEGATIVE" { return "#ffccbc"; }
        else { return "#e0e0e0"; }
    }

    def getSentimentTextColor(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "#2e7d32"; }
        elif sentiment == "NEGATIVE" { return "#d84315"; }
        else { return "#616161"; }
    }

    <div>
        <h1>Feedback Analyzer</h1>

        <div style={{"background": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": "0"}}>Add Feedback</h2>
            <form onSubmit={addFeedback}>
                <textarea placeholder="Paste customer feedback here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "height": "100px", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "sans-serif", "boxSizing": "border-box"}}/>
                <button type="submit" disabled={loading}
                    style={{"marginTop": "10px", "padding": "10px 20px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "opacity": "1" if not loading else "0.6"}}>
                    {loading and "Analyzing..." or "Analyze"}
                </button>
            </form>
            {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
        </div>

        <h2>Feedback Log</h2>
        {len(feedbacks) == 0 and <p style={{"color": "#666"}}>No feedback entries yet.</p>}
        {[
            <div key={jid(f)} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "marginBottom": "15px", "background": "#fafafa"}}>
                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                    <div style={{"flex": "1"}}>
                        <h3 style={{"margin": "0 0 10px 0", "color": "#333"}}>{f.analysis.subject}</h3>
                        <div style={{"marginBottom": "10px"}}>
                            <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "marginRight": "10px", "background": getSentimentBgColor(f.analysis.sentiment), "color": getSentimentTextColor(f.analysis.sentiment)}}>
                                {f.analysis.sentiment}
                            </span>
                        </div>
                        <div style={{"marginBottom": "10px"}}>
                            <strong>Main points:</strong>
                            <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                {[<li key={idx} style={{"margin": "3px 0"}}>{p}</li> for idx in range(len(f.analysis.main_points)) for p in [f.analysis.main_points[idx]]]}
                            </ul>
                        </div>
                        <details style={{"fontSize": "12px", "color": "#666"}}>
                            <summary style={{"cursor": "pointer", "marginTop": "5px"}}>View original text</summary>
                            <p style={{"marginTop": "10px", "padding": "10px", "background": "white", "borderLeft": "3px solid #2196F3"}}>{f.text}</p>
                        </details>
                    </div>
                    <button onClick={lambda { deleteFeedback(jid(f)); }}
                        style={{"marginLeft": "10px", "padding": "6px 12px", "background": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>
                        Delete
                    </button>
                </div>
            </div>
            for f in feedbacks
        ]}
    </div>
}

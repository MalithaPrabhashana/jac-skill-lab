import from "@jac/runtime" { useLocation }
import from store { Summary, add_summary, ListSummaries }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [];
    has inputText: str = "";
    has isLoading: bool = False;
    has error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        res = root spawn ListSummaries();
        summaries = res.reports;
    }

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        if not inputText.strip() {
            error = "Please enter some text to summarize";
            return;
        }
        isLoading = True;
        error = "";
        new_summary: Summary | None = None;
        new_summary = await add_summary(inputText);
        if new_summary is not None {
            inputText = "";
            await load();
        } else {
            error = "Failed to summarize text";
        }
        isLoading = False;
    }

    def sentiment_color(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "#4caf50"; }
        if sentiment == "NEGATIVE" { return "#f44336"; }
        return "#2196f3";
    }

    def sentiment_label(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "😊 Positive"; }
        if sentiment == "NEGATIVE" { return "😞 Negative"; }
        return "😐 Neutral";
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        <h1>Briefly</h1>
        <p style={{"color": "#666", "marginBottom": "30px"}}>Paste in your text and get a quick summary with key points and sentiment</p>

        <form onSubmit={handleSubmit} style={{"marginBottom": "40px", "padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <textarea placeholder="Paste your email, article, or meeting notes here..."
                value={inputText}
                onChange={lambda (e: ChangeEvent) { inputText = e.target.value; }}
                style={{"display": "block", "width": "100%", "minHeight": "120px", "padding": "10px", "boxSizing": "border-box", "fontSize": "14px", "fontFamily": "inherit", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}/>
            <button type="submit" disabled={isLoading}
                style={{"padding": "10px 20px", "backgroundColor": "#2196f3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "bold"}}>
                {(isLoading if "Summarizing..." else "Summarize")}
            </button>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </form>

        <div>
            <h2 style={{"marginBottom": "20px"}}>Your Summaries ({len(summaries)})</h2>
            {(len(summaries) == 0 if
                <p style={{"color": "#999"}}>No summaries yet. Paste some text above to get started!</p>
            else
                <div>
                    {[
                        <div key={jid(s)} style={{"padding": "15px", "marginBottom": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "borderLeft": "4px solid", "borderLeftColor": sentiment_color(str(s.sentiment))}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                                <h3 style={{"margin": "0", "flex": "1"}}>{s.title}</h3>
                                <span style={{"backgroundColor": sentiment_color(str(s.sentiment)), "color": "white", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "whiteSpace": "nowrap", "marginLeft": "10px"}}>
                                    {sentiment_label(str(s.sentiment))}
                                </span>
                            </div>
                            <div style={{"marginBottom": "10px"}}>
                                {[
                                    <div style={{"display": "flex", "marginBottom": "5px"}}>
                                        <span style={{"marginRight": "8px"}}>•</span>
                                        <span>{point}</span>
                                    </div>
                                    for point in s.key_points
                                ]}
                            </div>
                            <details style={{"marginTop": "10px"}}>
                                <summary style={{"cursor": "pointer", "color": "#666", "fontSize": "12px"}}>Original text</summary>
                                <p style={{"marginTop": "8px", "padding": "8px", "backgroundColor": "white", "borderRadius": "4px", "fontSize": "12px", "lineHeight": "1.5", "color": "#333"}}>{s.original_text}</p>
                            </details>
                        </div>
                        for s in summaries
                    ]}
                </div>
            )}
        </div>
    </div>
}

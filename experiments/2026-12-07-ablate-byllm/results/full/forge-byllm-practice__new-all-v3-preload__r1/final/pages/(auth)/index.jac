import from "@jac/runtime" { useLocation }
import from store { Sentiment, SummaryResult, Summary, summarize, add_summary, delete_summary, ListSummaries }

def:pub IndexPage -> JsxPage {
    has summaries: list[Summary] = [];
    has inputText: str = "";
    has loading: bool = False;
    has error: str = "";
    has currentResult: SummaryResult | None = None;

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        res = root spawn ListSummaries();
        summaries = res.reports;
    }

    async def handleSummarize {
        if not inputText.strip() {
            error = "Please enter some text";
            return;
        }
        loading = True;
        error = "";
        currentResult = None;
        result: SummaryResult | None = None;
        result = await summarize(inputText);
        if result is None {
            error = "Failed to summarize";
        } else {
            currentResult = result;
            await add_summary(inputText, result.title, result.points, result.sentiment);
            await load();
            inputText = "";
        }
        loading = False;
    }

    async def handleDelete(id: str) {
        await delete_summary(id);
        await load();
    }

    def getSentimentColor(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#28a745"; }
        elif s == Sentiment.NEGATIVE { return "#dc3545"; }
        else { return "#ffc107"; }
    }

    def getSentimentLabel(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "Positive"; }
        elif s == Sentiment.NEGATIVE { return "Negative"; }
        else { return "Neutral"; }
    }

    <div>
        <h1>Text Summarizer</h1>

        <div style={{"marginBottom": "20px"}}>
            <textarea
                placeholder="Paste your email, article, or meeting notes here..."
                value={inputText}
                onChange={lambda (e: ChangeEvent) { inputText = e.target.value; }}
                style={{"width": "100%", "minHeight": "150px", "padding": "10px", "fontSize": "16px", "fontFamily": "monospace", "borderRadius": "4px", "border": "1px solid #ddd"}}
            />
            <button
                onClick={lambda { handleSummarize(); }}
                disabled={loading}
                style={{"marginTop": "10px", "padding": "10px 20px", "fontSize": "16px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
            >
                {loading if "Summarizing..." else "Summarize"}
            </button>
        </div>

        {error and <p style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe0e0", "borderRadius": "4px"}}>{error}</p>}

        {currentResult and <div style={{"padding": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "4px", "marginBottom": "20px", "borderLeft": "4px solid " + getSentimentColor(currentResult.sentiment)}}>
            <h3 style={{"margin": "0 0 10px 0"}}>{currentResult.title}</h3>
            <div style={{"marginBottom": "10px"}}>
                <strong>Sentiment: </strong>
                <span style={{"color": getSentimentColor(currentResult.sentiment), "fontWeight": "bold"}}>
                    {getSentimentLabel(currentResult.sentiment)}
                </span>
            </div>
            <div>
                <strong>Key Points:</strong>
                <ul style={{"marginTop": "5px"}}>
                    {[<li key={p}>{p}</li> for p in currentResult.points]}
                </ul>
            </div>
        </div>}

        <h2>Your Summaries</h2>
        {len(summaries) == 0 if <p style={{"color": "#999"}}>No summaries yet. Paste some text above to get started!</p> else
        <div style={{"display": "grid", "gap": "15px"}}>
            {[
                <div key={jid(s)} style={{"padding": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "4px", "borderLeft": "4px solid " + getSentimentColor(s.sentiment)}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <h4 style={{"margin": "0 0 8px 0"}}>{s.title}</h4>
                            <div style={{"marginBottom": "8px"}}>
                                <strong>Sentiment: </strong>
                                <span style={{"color": getSentimentColor(s.sentiment), "fontWeight": "bold"}}>
                                    {getSentimentLabel(s.sentiment)}
                                </span>
                            </div>
                            <ul style={{"margin": "5px 0", "paddingLeft": "20px", "fontSize": "14px"}}>
                                {[<li key={p}>{p}</li> for p in s.points]}
                            </ul>
                        </div>
                        <button onClick={lambda { handleDelete(jid(s)); }} style={{"padding": "5px 10px", "fontSize": "12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "marginLeft": "10px"}}>Delete</button>
                    </div>
                </div>
                for s in summaries
            ]}
        </div>
        }
    </div>
}

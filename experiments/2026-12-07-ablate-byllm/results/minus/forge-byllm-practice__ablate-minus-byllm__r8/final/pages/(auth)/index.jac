import from store { Summary, summarize, list_summaries, remove_summary }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [],
        input_text: str = "",
        loading: bool = False,
        error: str = "",
        result: dict[str, any] | None = None;

    can with entry { load_summaries(); }

    async def load_summaries {
        summaries = await list_summaries();
    }

    async def handle_summarize(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() {
            error = "Please enter some text";
            return;
        }

        loading = True;
        error = "";
        result = None;

        summary: Summary | None = None;
        summary = await summarize(input_text);

        if summary is None {
            error = "Failed to summarize";
            loading = False;
            return;
        }

        result = {
            "id": jid(summary),
            "title": summary.title,
            "key_points": summary.key_points,
            "sentiment": summary.sentiment
        };

        input_text = "";
        loading = False;
        await load_summaries();
    }

    async def handle_delete(id: str) {
        await remove_summary(id);
        await load_summaries();
    }

    <div style={{"padding": "20px"}}>
        <div style={{"marginBottom": "30px"}}>
            <h2>Summarize Your Text</h2>
            <form onSubmit={handle_summarize} style={{"marginBottom": "20px"}}>
                <textarea
                    placeholder="Paste your email, article, or meeting notes here..."
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                    style={{
                        "width": "100%",
                        "minHeight": "150px",
                        "padding": "10px",
                        "fontSize": "14px",
                        "fontFamily": "monospace"
                    }}
                />
                <button
                    type="submit"
                    disabled={loading}
                    style={{"marginTop": "10px", "padding": "10px 20px", "fontSize": "16px"}}
                >
                    {loading and "Summarizing..."} {not loading and "Summarize"}
                </button>
            </form>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>

        {result and <div style={{"backgroundColor": "#f0f0f0", "padding": "20px", "marginBottom": "30px", "borderRadius": "8px"}}>
            <h3>{result["title"]}</h3>
            <div style={{"marginBottom": "15px"}}>
                <strong>Key Points:</strong>
                <ul>
                    {[<li key={str(i)}>{result["key_points"][i]}</li> for i in range(len(result["key_points"]))]}
                </ul>
            </div>
            <div>
                <strong>Sentiment:</strong>
                <span style={{
                    "marginLeft": "10px",
                    "padding": "5px 10px",
                    "backgroundColor": result["sentiment"] == "positive" and "#90EE90" or (result["sentiment"] == "negative" and "#FFB6C6" or "#FFE4B5"),
                    "borderRadius": "4px"
                }}>
                    {result["sentiment"]}
                </span>
            </div>
        </div>}

        <div>
            <h2>Your Summaries ({len(summaries)})</h2>
            {len(summaries) == 0 and <p style={{"color": "#999"}}>No summaries yet. Create one above!</p>}
            {len(summaries) > 0 and <div style={{"display": "grid", "gap": "15px"}}>
                {[
                    <div key={jid(s)} style={{"backgroundColor": "#f9f9f9", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                            <div style={{"flex": "1"}}>
                                <h4 style={{"margin": "0 0 10px 0"}}>{s.title}</h4>
                                <ul style={{"margin": "0", "paddingLeft": "20px"}}>
                                    {[<li key={str(j)}>{s.key_points[j]}</li> for j in range(len(s.key_points))]}
                                </ul>
                                <div style={{"marginTop": "10px"}}>
                                    <span style={{
                                        "display": "inline-block",
                                        "padding": "5px 10px",
                                        "backgroundColor": s.sentiment == "positive" and "#90EE90" or (s.sentiment == "negative" and "#FFB6C6" or "#FFE4B5"),
                                        "borderRadius": "4px",
                                        "fontSize": "12px"
                                    }}>
                                        {s.sentiment}
                                    </span>
                                </div>
                            </div>
                            <button
                                onClick={lambda { handle_delete(jid(s)); }}
                                style={{"padding": "5px 10px", "backgroundColor": "#ffcccc", "border": "1px solid #ff9999", "borderRadius": "4px", "cursor": "pointer"}}
                            >
                                Delete
                            </button>
                        </div>
                    </div>
                    for s in summaries
                ]}
            </div>}
        </div>
    </div>
}

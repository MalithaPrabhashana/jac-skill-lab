import from store { Summary, add_summary, list_summaries, remove_summary, Sentiment }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;
    has expandedId: str | None = None;

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }
        loading = True;
        error = "";
        result: Summary | None = None;
        result = await add_summary(text);
        loading = False;
        if result is None {
            error = "Failed to summarize. Please try again.";
            return;
        }
        text = "";
        await load();
    }

    async def handleDelete(id: str) {
        ok: bool = False;
        ok = await remove_summary(id);
        if ok {
            await load();
        }
    }

    def toggleExpanded(id: str) {
        if expandedId == id {
            expandedId = None;
        } else {
            expandedId = id;
        }
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#28a745"; }
        if s == Sentiment.NEGATIVE { return "#dc3545"; }
        return "#6c757d";
    }

    def sentiment_label(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "😊 Positive"; }
        if s == Sentiment.NEGATIVE { return "😞 Negative"; }
        return "😐 Neutral";
    }

    <div>
        <h2>Summarize Your Reading</h2>

        <form onSubmit={handleSubmit} style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "border": "1px solid #eee"}}>
            <textarea
                placeholder="Paste your text here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "padding": "12px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "minHeight": "120px"}}
            />
            <button
                type="submit"
                disabled={loading}
                style={{"padding": "10px 20px", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "14px", "fontWeight": "bold"}}
            >
                {loading and "Summarizing..."}
                {not loading and "Summarize"}
            </button>
        </form>

        {error and <p style={{"color": "#dc3545", "marginBottom": "20px", "padding": "10px", "backgroundColor": "#f8d7da", "borderRadius": "4px"}}>{error}</p>}

        <h2>Your Summaries</h2>

        {len(summaries) == 0 and <p style={{"color": "#666", "fontStyle": "italic"}}>No summaries yet.</p>}

        <div>
            {[
                <div key={jid(s)} style={{"padding": "15px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "6px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
                        <div>
                            <h3 style={{"margin": "0 0 8px 0", "fontSize": "16px"}}>{s.title}</h3>
                            <span style={{"display": "inline-block", "padding": "4px 12px", "backgroundColor": sentiment_color(s.sentiment), "color": "white", "borderRadius": "20px", "fontSize": "12px"}}>{sentiment_label(s.sentiment)}</span>
                        </div>
                        <button
                            onClick={lambda (e: MouseEvent) { e.stopPropagation(); handleDelete(jid(s)); }}
                            style={{"padding": "6px 12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px"}}
                        >Delete</button>
                    </div>

                    <div style={{"marginTop": "10px", "cursor": "pointer", "color": "#007bff"}} onClick={lambda { toggleExpanded(jid(s)); }}>
                        {expandedId == jid(s) and "Hide details ▼"}
                        {expandedId != jid(s) and "Show details ▶"}
                    </div>

                    {expandedId == jid(s) and <div style={{"marginTop": "15px", "paddingTop": "15px", "borderTop": "1px solid #eee"}}>
                        <div>
                            <h4 style={{"margin": "0 0 8px 0"}}>Key Points:</h4>
                            <ul style={{"margin": "0", "paddingLeft": "20px"}}>
                                {[
                                    <li key={i}>{point}</li>
                                    for (i, point) in enumerate(s.key_points)
                                ]}
                            </ul>
                        </div>
                        <div style={{"marginTop": "12px", "padding": "10px", "backgroundColor": "#f5f5f5", "borderRadius": "4px"}}>
                            <h4 style={{"margin": "0 0 8px 0"}}>Original Text:</h4>
                            <p style={{"margin": "0", "fontSize": "13px", "maxHeight": "150px", "overflowY": "auto"}}>{s.original_text}</p>
                        </div>
                    </div>}
                </div>
                for s in summaries
            ]}
        </div>
    </div>
}

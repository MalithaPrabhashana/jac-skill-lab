import from store { Entry, add_entry, list_entries, remove_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";
    has result: dict[str, any] | None = None;

    can with entry { refresh_entries(); }

    async def refresh_entries {
        entries = await list_entries();
        result = None;
    }

    async def triage {
        if not text.strip() {
            error = "Please paste a message";
            return;
        }
        loading = True;
        error = "";
        result = None;

        made: Entry | None = None;
        made = await add_entry(text);
        if made is None {
            error = "Failed to process message";
            loading = False;
            return;
        }

        result = {
            "id": jid(made),
            "title": made.title,
            "points": made.points,
            "sentiment": made.sentiment
        };
        text = "";
        loading = False;
        await refresh_entries();
    }

    async def delete(id: str) {
        await remove_entry(id);
        await refresh_entries();
    }

    def get_sentiment_color(sentiment: str) -> str {
        if sentiment == "positive" { return "#4CAF50"; }
        if sentiment == "negative" { return "#f44336"; }
        return "#ff9800";
    }

    <div>
        <h1 style={{"marginBottom": "30px"}}>Triage Guest Messages</h1>

        <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "border": "1px solid #eee"}}>
            <h2 style={{"marginTop": "0", "fontSize": "18px"}}>New Message</h2>
            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Paste the guest's message here..."
                style={{"width": "100%", "minHeight": "120px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "system-ui", "fontSize": "14px", "boxSizing": "border-box"}}/>
            <button onClick={lambda { triage(); }} disabled={loading}
                style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "opacity": "0.6"}}>
                {loading and "Analyzing..." or "Analyze"}
            </button>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        {result and <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#e8f5e9", "borderRadius": "8px", "border": "1px solid #4CAF50"}}>
            <h2 style={{"marginTop": "0", "fontSize": "18px", "color": "#2e7d32"}}>Analysis Result</h2>
            <div style={{"marginBottom": "15px"}}>
                <strong>Title:</strong> {result["title"]}
            </div>
            <div style={{"marginBottom": "15px"}}>
                <strong>Sentiment:</strong>
                <span style={{"marginLeft": "8px", "padding": "4px 12px", "borderRadius": "4px", "backgroundColor": get_sentiment_color(result["sentiment"]), "color": "white"}}>
                    {result["sentiment"]}
                </span>
            </div>
            <div>
                <strong>Key Points:</strong>
                <ul style={{"margin": "8px 0", "paddingLeft": "20px"}}>
                    {[<li key={i} style={{"marginBottom": "4px"}}>{result["points"][i]}</li> for i in range(len(result["points"]))]}
                </ul>
            </div>
        </div>}

        <div>
            <h2 style={{"fontSize": "18px"}}>Message Log ({len(entries)})</h2>
            {<p style={{"color": "#666"}}>No messages triaged yet</p> if len(entries) == 0 else <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                {[
                    <div key={jid(e)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": "#fafafa"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                            <div>
                                <h3 style={{"margin": "0 0 5px 0", "fontSize": "16px"}}>{e.title}</h3>
                                <span style={{"display": "inline-block", "padding": "4px 12px", "borderRadius": "4px", "backgroundColor": get_sentiment_color(e.sentiment), "color": "white", "fontSize": "12px"}}>
                                    {e.sentiment}
                                </span>
                            </div>
                            <button onClick={lambda { delete(jid(e)); }}
                                style={{"padding": "6px 12px", "backgroundColor": "#ffebee", "color": "#c62828", "border": "1px solid #ef5350", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                                Delete
                            </button>
                        </div>
                        <ul style={{"margin": "10px 0", "paddingLeft": "20px", "fontSize": "14px"}}>
                            {[<li key={i} style={{"marginBottom": "4px"}}>{e.points[i]}</li> for i in range(len(e.points))]}
                        </ul>
                        <p style={{"margin": "10px 0 0 0", "fontSize": "13px", "color": "#666", "fontStyle": "italic"}}>"{e.original}"</p>
                    </div>
                    for e in entries
                ]}
            </div>}
        </div>
    </div>
}

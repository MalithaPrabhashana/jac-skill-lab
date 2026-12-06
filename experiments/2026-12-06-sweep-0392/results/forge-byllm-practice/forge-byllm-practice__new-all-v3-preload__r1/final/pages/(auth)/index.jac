import from store { SummaryRecord, add_summary, list_summaries, remove_summary }

obj SummaryInput {
    has title: str;
    has key_points: list[str];
    has sentiment: str;
}

def:pub Home -> JsxPage {
    has text: str = "";
    has summaries: list[SummaryRecord] = [];
    has currentSummary: SummaryRecord | None = None;
    has loading: bool = False;
    has error: str = "";
    has inputTitle: str = "";
    has inputPoints: str = "";
    has inputSentiment: str = "neutral";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def handleSummarize(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }
        if not inputTitle.strip() {
            error = "Please enter a title";
            return;
        }
        if not inputPoints.strip() {
            error = "Please enter key points (one per line)";
            return;
        }

        loading = True;
        error = "";

        points: list[str] = [];
        for line in inputPoints.split("\n") {
            if line.strip() {
                points.append(line.strip());
            }
        }

        result: SummaryRecord | None = None;
        result = await add_summary(text.strip(), inputTitle.strip(), points, inputSentiment);
        loading = False;
        if result is None {
            error = "Failed to save summary";
            return;
        }
        currentSummary = result;
        await load();
        text = "";
        inputTitle = "";
        inputPoints = "";
        inputSentiment = "neutral";
    }

    async def handleRemove(id: str) {
        await remove_summary(id);
        await load();
    }

    sentimentColor = lambda (s: str) -> str {
        if s == "positive" { return "#28a745"; }
        elif s == "negative" { return "#dc3545"; }
        else { return "#ffc107"; }
    };

    <div>
        <div style={{"marginBottom": "30px"}}>
            <form onSubmit={handleSummarize} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Text to Summarize:</label>
                    <textarea placeholder="Paste your text here..." value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        style={{"width": "100%", "minHeight": "150px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box"}}/>
                </div>

                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title:</label>
                    <input type="text" placeholder="Summary title" value={inputTitle}
                        onChange={lambda (e: ChangeEvent) { inputTitle = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
                </div>

                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Key Points (one per line):</label>
                    <textarea placeholder="Enter key points..." value={inputPoints}
                        onChange={lambda (e: ChangeEvent) { inputPoints = e.target.value; }}
                        style={{"width": "100%", "minHeight": "80px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box"}}/>
                </div>

                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Sentiment:</label>
                    <select value={inputSentiment}
                        onChange={lambda (e: ChangeEvent) { inputSentiment = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc"}}>
                        <option value="positive">Positive</option>
                        <option value="neutral">Neutral</option>
                        <option value="negative">Negative</option>
                    </select>
                </div>

                <button type="submit" disabled={loading}
                    style={{"padding": "10px 20px", "borderRadius": "4px", "backgroundColor": "#007bff", "color": "white", "border": "none", "cursor": "pointer", "fontSize": "16px"}}>
                    {loading and "Saving..." or "Save Summary"}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        {currentSummary and <div style={{"backgroundColor": "#f8f9fa", "padding": "15px", "borderRadius": "8px", "marginBottom": "30px", "border": "2px solid #007bff"}}>
            <h2>{currentSummary.title}</h2>
            <div style={{"marginBottom": "10px"}}>
                <strong>Sentiment: </strong>
                <span style={{"backgroundColor": sentimentColor(currentSummary.sentiment), "color": "white", "padding": "3px 8px", "borderRadius": "4px", "fontSize": "14px"}}>
                    {currentSummary.sentiment}
                </span>
            </div>
            <div>
                <strong>Key Points:</strong>
                <ul style={{"marginTop": "8px"}}>
                    {[
                        <li key={i}>{currentSummary.key_points[i]}</li>
                        for i in range(len(currentSummary.key_points))
                    ]}
                </ul>
            </div>
        </div>}

        <div>
            <h2>Your Summaries ({len(summaries)})</h2>
            {len(summaries) == 0 and <p style={{"color": "#666"}}>No summaries yet. Create one above!</p>}
            {len(summaries) > 0 and <div style={{"display": "grid", "gap": "15px"}}>
                {[
                    <div key={jid(s)} style={{"backgroundColor": "#f8f9fa", "padding": "15px", "borderRadius": "8px", "border": "1px solid #ddd"}}>
                        <h3 style={{"margin": "0 0 10px 0"}}>{s.title}</h3>
                        <div style={{"marginBottom": "10px"}}>
                            <strong>Sentiment: </strong>
                            <span style={{"backgroundColor": sentimentColor(s.sentiment), "color": "white", "padding": "3px 8px", "borderRadius": "4px", "fontSize": "14px"}}>
                                {s.sentiment}
                            </span>
                        </div>
                        <div style={{"marginBottom": "10px"}}>
                            <strong>Key Points:</strong>
                            <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                {[
                                    <li key={i}>{s.key_points[i]}</li>
                                    for i in range(len(s.key_points))
                                ]}
                            </ul>
                        </div>
                        <details style={{"marginBottom": "10px"}}>
                            <summary style={{"cursor": "pointer", "color": "#666"}}>Show original text</summary>
                            <p style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "4px", "borderLeft": "3px solid #ddd"}}>{s.original_text}</p>
                        </details>
                        <button onClick={lambda { handleRemove(jid(s)); }}
                            style={{"padding": "6px 12px", "borderRadius": "4px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "cursor": "pointer"}}>Delete</button>
                    </div>
                    for s in summaries
                ]}
            </div>}
        </div>
    </div>
}

import from "@jac/runtime" { Link }
import from store { Summary, Sentiment, generate_summary, add_summary_node, list_summaries, remove_summary }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def summarize {
        if not text.strip() {
            error = "Please enter some text to summarize";
            return;
        }
        error = "";
        loading = True;

        result = await generate_summary(text);
        if result is None {
            error = "Failed to generate summary. Please try again.";
            loading = False;
            return;
        }

        added = await add_summary_node(text, result.title, result.key_points, result.sentiment);
        if added is None {
            error = "Failed to save summary";
            loading = False;
            return;
        }

        text = "";
        loading = False;
        await load();
    }

    async def delete_summary(id: str) {
        ok: bool = False;
        ok = await remove_summary(id);
        if ok {
            await load();
        }
    }

    <div style={{"fontFamily": "sans-serif", "padding": "20px", "maxWidth": "900px", "margin": "0 auto"}}>
        <h1>Briefly</h1>

        <div style={{"background": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px", "border": "1px solid #e0e0e0"}}>
            <h2 style={{"marginTop": "0"}}>Paste your text</h2>
            <textarea placeholder="Paste your email, article, meeting notes, or any text you want to summarize..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "height": "150px", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "14px", "resize": "vertical"}}></textarea>

            <button onClick={lambda { summarize(); }} disabled={loading}
                style={{"marginTop": "10px", "padding": "10px 20px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}>
                {"Summarizing..." if loading else "Summarize"}
            </button>

            {error and <p style={{"color": "#d32f2f", "marginTop": "10px", "padding": "10px", "background": "#ffebee", "borderRadius": "4px"}}>{error}</p>}
        </div>

        <div>
            <h2>Your summaries</h2>
            {len(summaries) == 0 and <p style={{"color": "#999"}}>No summaries yet. Paste some text above to get started!</p>}

            {len(summaries) > 0 and <div>
                {[
                    <div key={jid(s)} style={{"background": "white", "padding": "15px", "marginBottom": "15px", "border": "1px solid #e0e0e0", "borderRadius": "8px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                        <h3 style={{"margin": "0 0 8px 0", "color": "#333"}}>{s.title}</h3>
                        {s.sentiment == Sentiment.POSITIVE and
                            <p style={{"margin": "0 0 10px 0", "color": "#2e7d32", "fontSize": "13px", "fontWeight": "bold"}}>Sentiment: <span style={{"display": "inline-block", "padding": "3px 8px", "background": "#c8e6c9", "borderRadius": "3px"}}>{s.sentiment}</span></p>
                        }
                        {s.sentiment == Sentiment.NEGATIVE and
                            <p style={{"margin": "0 0 10px 0", "color": "#c62828", "fontSize": "13px", "fontWeight": "bold"}}>Sentiment: <span style={{"display": "inline-block", "padding": "3px 8px", "background": "#ffcdd2", "borderRadius": "3px"}}>{s.sentiment}</span></p>
                        }
                        {s.sentiment == Sentiment.NEUTRAL and
                            <p style={{"margin": "0 0 10px 0", "color": "#f57f17", "fontSize": "13px", "fontWeight": "bold"}}>Sentiment: <span style={{"display": "inline-block", "padding": "3px 8px", "background": "#fff9c4", "borderRadius": "3px"}}>{s.sentiment}</span></p>
                        }
                        <p style={{"margin": "10px 0 5px 0", "fontWeight": "bold", "color": "#333"}}>Key Points:</p>
                        <ul style={{"margin": "5px 0 10px 20px", "padding": "0"}}>
                            {[<li style={{"marginBottom": "3px", "color": "#555", "fontSize": "14px"}}>{p}</li> for p in s.key_points]}
                        </ul>
                        <button onClick={lambda { delete_summary(jid(s)); }}
                            style={{"padding": "6px 12px", "background": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px", "fontWeight": "bold"}}>Delete</button>
                    </div>
                    for s in summaries
                ]}
            </div>}
        </div>
    </div>
}

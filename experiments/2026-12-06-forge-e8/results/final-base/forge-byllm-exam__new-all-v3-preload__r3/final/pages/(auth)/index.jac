import from "@jac/runtime" { ChangeEvent }
import from store { Feedback, Sentiment, add_feedback, list_feedback, remove_feedback }

def:pub HomePage -> JsxPage {
    has feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False,
        last_added: Feedback | None = None;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def submit_feedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        last_added = None;

        result: Feedback | None = None;
        result = await add_feedback(text);

        if result is None {
            error = "Failed to analyze feedback";
            loading = False;
            return;
        }

        last_added = result;
        text = "";
        await load();
        loading = False;
    }

    async def delete_feedback(id: str) {
        ok: bool = False;
        ok = await remove_feedback(id);
        if ok { await load(); }
    }

    <div>
        <h1>Customer Feedback Analyzer</h1>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": 0}}>Add New Feedback</h2>
            <form onSubmit={submit_feedback}>
                <textarea placeholder="Paste customer feedback (email, text, etc.)" value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "system-ui", "boxSizing": "border-box"}}
                    disabled={loading}/>
                <button type="submit" disabled={loading}
                    style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "opacity": "1"}}>
                    {loading and "Analyzing..."} {not loading and "Analyze"}
                </button>
                {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
            </form>
        </div>

        {last_added and <div style={{"backgroundColor": "#e8f5e9", "padding": "15px", "borderRadius": "8px", "marginBottom": "20px", "borderLeft": "4px solid #4CAF50"}}>
            <h3 style={{"marginTop": 0, "color": "#2e7d32"}}>✓ Analysis Complete</h3>
            <p style={{"marginBottom": "10px"}}><strong>Subject:</strong> {last_added.subject}</p>
            <div style={{"marginBottom": "10px"}}>
                <strong>Main Points:</strong>
                <ul style={{"marginTop": "5px", "paddingLeft": "20px"}}>
                    {[<li key={p}>{p}</li> for p in last_added.points]}
                </ul>
            </div>
            <p><strong>Sentiment:</strong> <span style={{"padding": "4px 8px", "borderRadius": "4px", "backgroundColor": "#c8e6c9", "color": "#1b5e20"}}>{str(last_added.sentiment)}</span></p>
        </div>}

        <div>
            <h2>Feedback Log ({len(feedback_list)})</h2>
            {len(feedback_list) == 0 and <p style={{"color": "#999"}}>No feedback yet. Add some above to get started!</p>}
            {len(feedback_list) > 0 and <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                {[
                    <div key={jid(f)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "#f9f9f9"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "10px"}}>
                            <div style={{"flex": 1}}>
                                <h3 style={{"margin": "0 0 5px 0", "color": "#333"}}>{f.subject}</h3>
                                <p style={{"margin": 0, "color": "#666", "fontSize": "0.9em", "maxHeight": "60px", "overflow": "hidden", "textOverflow": "ellipsis"}}>"{f.text}"</p>
                            </div>
                            <span style={{"padding": "4px 8px", "borderRadius": "4px", "fontSize": "0.85em", "fontWeight": "bold", "backgroundColor": "#fff9c4", "color": "#f57f17", "marginLeft": "10px", "whiteSpace": "nowrap"}}>{str(f.sentiment)}</span>
                        </div>
                        <div style={{"marginBottom": "10px"}}>
                            <strong style={{"fontSize": "0.9em", "color": "#555"}}>Points:</strong>
                            <ul style={{"marginTop": "5px", "paddingLeft": "20px", "fontSize": "0.9em"}}>
                                {[<li key={p}>{p}</li> for p in f.points]}
                            </ul>
                        </div>
                        <button onClick={lambda { delete_feedback(jid(f)); }} style={{"padding": "6px 12px", "backgroundColor": "#ffebee", "color": "#c62828", "border": "1px solid #ef5350", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9em"}}>Delete</button>
                    </div>
                    for f in feedback_list
                ]}
            </div>}
        </div>
    </div>
}

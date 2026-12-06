import from store { Feedback, add_feedback, list_feedback }

def:pub Home -> JsxPage {
    has feedbackList: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;
    has submitting: bool = False;

    can with entry { load(); }

    async def load {
        loading = True;
        feedbackList = await list_feedback();
        loading = False;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        submitting = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        submitting = False;
        if made is None {
            error = "Failed to analyze feedback";
            return;
        }
        text = "";
        await load();
    }

    <div>
        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": "0"}}>Add Feedback</h2>
            <form onSubmit={submit}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste customer feedback here..."
                    style={{"width": "100%", "minHeight": "120px", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "system-ui, sans-serif", "fontSize": "14px", "boxSizing": "border-box"}}/>
                <button type="submit" disabled={submitting}
                    style={{"marginTop": "10px", "padding": "10px 20px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                    {"Analyzing..." if submitting else "Analyze"}
                </button>
            </form>
            {error and <p style={{"color": "#f44336", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log</h2>
            {<p>Loading...</p> if loading else <p style={{"color": "#999"}}>No feedback yet</p> if len(feedbackList) == 0 else <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(f)} style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": "#e8f5e9" if f.sentiment == "positive" else "#ffebee" if f.sentiment == "negative" else "#f9f9f9"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                            <h3 style={{"margin": "0", "flex": "1"}}>{f.subject}</h3>
                            <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#4CAF50" if f.sentiment == "positive" else "#f44336" if f.sentiment == "negative" else "#999", "color": "white"}}>
                                {f.sentiment.upper()}
                            </span>
                        </div>
                        <div style={{"marginBottom": "10px", "color": "#666"}}>
                            <strong>Key points:</strong>
                            <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                {[<li key={p}>{p}</li> for p in f.points]}
                            </ul>
                        </div>
                        <div style={{"backgroundColor": "white", "padding": "10px", "borderRadius": "4px", "marginTop": "10px", "fontSize": "13px", "color": "#555", "maxHeight": "200px", "overflowY": "auto", "borderLeft": "3px solid #ddd"}}>
                            <strong>Original message:</strong>
                            <p style={{"margin": "5px 0 0 0", "whiteSpace": "preWrap"}}>{f.text}</p>
                        </div>
                    </li>
                    for f in feedbackList
                ]}
            </ul>}
        </div>
    </div>
}

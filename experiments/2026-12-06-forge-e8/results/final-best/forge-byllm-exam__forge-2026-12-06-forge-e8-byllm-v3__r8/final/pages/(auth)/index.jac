import from store { Feedback, add_feedback, list_feedback, delete_feedback }

def:pub HomePage -> JsxPage {
    has feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False,
        expanded_id: str | None = None;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def submit_feedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste some feedback";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        loading = False;
        if made is None {
            error = "Could not analyze feedback";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_feedback(id);
        await load();
    }

    <div style={{"padding": "20px"}}>
        <h1>Customer Feedback Analyzer</h1>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2>Paste Feedback</h2>
            <form onSubmit={submit_feedback} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea
                    placeholder="Paste customer feedback (email, message, etc.)"
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"padding": "10px", "fontFamily": "system-ui", "minHeight": "120px", "fontSize": "14px"}}
                    disabled={loading}
                />
                <button type="submit" disabled={loading}
                    style={{"padding": "10px", "backgroundColor": loading and "#ccc" or "#2196F3", "color": "white", "border": "none", "cursor": loading and "not-allowed" or "pointer", "borderRadius": "4px"}}>
                    {loading and "Analyzing..." or "Analyze Feedback"}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log ({len(feedback_list)})</h2>
            {len(feedback_list) == 0 and <p style={{"color": "#999"}}>No feedback logged yet</p>}
            {[
                <div key={jid(f)} style={{"backgroundColor": "#fff", "border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "marginBottom": "15px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <h3 style={{"margin": "0 0 5px 0", "fontSize": "16px"}}>{f.subject}</h3>
                            <div style={{"display": "flex", "gap": "10px", "marginBottom": "10px"}}>
                                <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px",
                                    "backgroundColor": f.tone == "positive" and "#c8e6c9" or (f.tone == "negative" and "#ffcdd2" or "#e0e0e0"),
                                    "fontSize": "12px", "fontWeight": "500"}}>
                                    {f.tone}
                                </span>
                            </div>
                            <button onClick={lambda {
                                if expanded_id == jid(f) { expanded_id = None; } else { expanded_id = jid(f); }
                            }}
                                style={{"backgroundColor": "transparent", "border": "none", "color": "#2196F3", "cursor": "pointer", "padding": "0", "textDecoration": "underline"}}>
                                {expanded_id == jid(f) and "Hide details" or "Show details"}
                            </button>
                            {expanded_id == jid(f) and <div style={{"marginTop": "10px", "paddingTop": "10px", "borderTop": "1px solid #eee"}}>
                                <p style={{"fontSize": "14px", "lineHeight": "1.5"}}>{f.text}</p>
                                <strong style={{"display": "block", "marginTop": "10px"}}>Key points:</strong>
                                <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                    {[<li key={i} style={{"marginBottom": "5px"}}>{p}</li> for (i, p) in enumerate(f.key_points)]}
                                </ul>
                            </div>}
                        </div>
                        <button onClick={lambda { remove(jid(f)); }}
                            style={{"padding": "6px 12px", "backgroundColor": "#ffebee", "color": "#c62828", "border": "1px solid #ffcdd2", "borderRadius": "4px", "cursor": "pointer"}}>
                            Delete
                        </button>
                    </div>
                </div>
                for f in feedback_list
            ]}
        </div>
    </div>
}

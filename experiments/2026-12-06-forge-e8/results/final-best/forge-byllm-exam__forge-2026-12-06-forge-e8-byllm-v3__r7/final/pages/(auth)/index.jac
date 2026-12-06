import from store { Feedback, add_feedback, ListFeedback }

def:pub HomePage -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedback_list = res.reports;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        success = "";

        made: Feedback | None = None;
        made = await add_feedback(text);

        if made is None {
            error = "Failed to analyze feedback";
            loading = False;
            return;
        }

        success = "Feedback recorded!";
        text = "";
        loading = False;
        await load();
    }

    <div>
        <h1>Feedback Analysis</h1>
        <p>Paste customer feedback below to get a summary and tone analysis.</p>

        <form onSubmit={submit} style={{"marginBottom": "30px", "paddingBottom": "20px", "borderBottom": "1px solid #ddd"}}>
            <textarea
                placeholder="Paste customer feedback here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "height": "120px", "padding": "8px", "fontFamily": "monospace", "marginBottom": "10px"}}
            />
            <button type="submit" disabled={loading} style={{"padding": "8px 16px"}}>
                {"Analyzing..." if loading else "Analyze Feedback"}
            </button>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
            {success and <p style={{"color": "green", "marginTop": "10px"}}>{success}</p>}
        </form>

        <div>
            <h2>Your Feedback Log ({len(feedback_list)})</h2>
            {len(feedback_list) == 0 and <p style={{"color": "#666"}}>No feedback recorded yet.</p>}
            {len(feedback_list) > 0 and <div>
                {[
                    <div key={f.subject + "_" + f.tone} style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                            <div style={{"flex": "1"}}>
                                <h3 style={{"margin": "0 0 8px 0"}}>{f.subject}</h3>
                                <p style={{"margin": "0 0 10px 0", "fontSize": "0.9em", "color": "#666"}}>Tone: <strong style={{"color": "green" if f.tone == "positive" else "red" if f.tone == "negative" else "gray"}}>{f.tone}</strong></p>
                                <div style={{"backgroundColor": "#f5f5f5", "padding": "10px", "borderRadius": "3px", "marginBottom": "10px"}}>
                                    <strong>Key Points:</strong>
                                    <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                        {[<li key={p}>{p}</li> for p in f.points]}
                                    </ul>
                                </div>
                                <details style={{"fontSize": "0.85em"}}>
                                    <summary style={{"cursor": "pointer", "color": "#666"}}>Show original text</summary>
                                    <p style={{"margin": "10px 0 0 0", "padding": "10px", "backgroundColor": "#f9f9f9", "whiteSpace": "preWrap"}}>{f.original}</p>
                                </details>
                            </div>
                        </div>
                    </div>
                    for f in feedback_list
                ]}
            </div>}
        </div>
    </div>
}

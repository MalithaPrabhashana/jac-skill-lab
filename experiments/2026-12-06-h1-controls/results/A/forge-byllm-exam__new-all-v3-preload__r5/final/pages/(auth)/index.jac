import from "@jac/runtime" { Link }
import from store { Feedback, add_feedback, ListFeedback }

def:pub HomePage -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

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

        added: Feedback | None = None;
        added = await add_feedback(text);
        if added is None {
            error = "Failed to add feedback";
        } else {
            text = "";
            await load();
        }
        loading = False;
    }

    <div style={{"paddingTop": "20px", "maxWidth": "900px", "margin": "0 auto", "paddingLeft": "20px", "paddingRight": "20px"}}>
        <h1>Feedback Analysis</h1>

        <div style={{"backgroundColor": "#f0f8ff", "padding": "20px", "borderRadius": "8px", "marginBottom": "20px"}}>
            <h2>Add Feedback</h2>
            <p style={{"fontSize": "14px", "color": "#666"}}>Paste customer feedback (email, text, etc)</p>

            <form onSubmit={submit}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste customer feedback here..."
                    style={{"width": "100%", "height": "100px", "padding": "10px", "fontFamily": "sans-serif", "boxSizing": "border-box", "marginBottom": "10px"}}
                    disabled={loading}/>

                <button type="submit" disabled={loading}
                    style={{"padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    {loading and <span>Analyzing...</span>}
                    {not loading and <span>Analyze Feedback</span>}
                </button>
            </form>

            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <h2>Feedback Log ({len(feedback_list)} entries)</h2>

        {len(feedback_list) == 0 and <p style={{"color": "#999"}}>No feedback yet. Add some above to get started.</p>}

        {len(feedback_list) > 0 and <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
            {[
                <div key={jid(f)} style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px", "backgroundColor": "#f9f9f9"}}>
                    <div style={{"marginBottom": "10px"}}>
                        <h3 style={{"margin": "0 0 8px 0", "fontSize": "16px"}}>{f.subject}</h3>
                        <span style={{"display": "inline-block", "padding": "4px 12px", "borderRadius": "4px", "fontSize": "13px", "fontWeight": "bold", "color": "white", "backgroundColor": "#666"}}>
                            {f.sentiment}
                        </span>
                    </div>

                    <div style={{"margin": "12px 0", "fontSize": "14px", "lineHeight": "1.5"}}>
                        <strong>Main points:</strong>
                        <ul style={{"margin": "5px 0 0 20px", "padding": "0"}}>
                            {[<li key={p} style={{"marginBottom": "5px"}}>{p}</li> for p in f.main_points]}
                        </ul>
                    </div>

                    <p style={{"margin": "12px 0", "fontSize": "13px", "color": "#666", "fontStyle": "italic"}}>
                        {f.text}
                    </p>
                </div>
                for f in feedback_list
            ]}
        </div>}
    </div>
}

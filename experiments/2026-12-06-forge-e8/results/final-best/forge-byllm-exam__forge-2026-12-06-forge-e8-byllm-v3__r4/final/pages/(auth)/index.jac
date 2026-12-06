import from "@jac/runtime" { ChangeEvent, FormEvent }
import from store { add_feedback, list_feedback, Feedback }

def:pub Home -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has feedback_text: str = "";
    has error: str = "";
    has success: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def submit_feedback(e: FormEvent) {
        e.preventDefault();
        if not feedback_text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        success = "";
        result: Feedback | None = None;
        result = await add_feedback(feedback_text);
        if result is None {
            error = "Failed to add feedback";
            loading = False;
            return;
        }
        success = "Feedback analyzed and added!";
        feedback_text = "";
        await load();
        loading = False;
    }

    <div style={{"padding": "20px", "maxWidth": "900px", "margin": "0 auto", "fontFamily": "system-ui"}}>
        <h1>Customer Feedback Analyzer</h1>

        <div style={{"marginBottom": "30px"}}>
            <h2>Add New Feedback</h2>
            <form onSubmit={submit_feedback}>
                <textarea
                    placeholder="Paste customer feedback here (email or text)..."
                    value={feedback_text}
                    onChange={lambda (e: ChangeEvent) { feedback_text = e.target.value; }}
                    style={{"width": "100%", "height": "120px", "padding": "10px", "fontFamily": "monospace", "fontSize": "14px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ccc"}}
                />
                <button type="submit" disabled={loading} style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#1976d2", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    {loading and <span>Analyzing...</span>}
                    {not loading and <span>Analyze Feedback</span>}
                </button>
            </form>
            {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
            {success and <p style={{"color": "#388e3c", "marginTop": "10px"}}>{success}</p>}
        </div>

        <div>
            <h2>Feedback Log ({len(feedback_list)})</h2>
            {len(feedback_list) == 0 and <p style={{"color": "#666"}}>No feedback yet. Add some to get started!</p>}
            {len(feedback_list) > 0 and <ul style={{"listStyleType": "none", "padding": "0"}}>
                {[
                    <li key={jid(f)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px", "backgroundColor": "#f9f9f9"}}>
                        <div style={{"marginBottom": "8px"}}>
                            <strong style={{"fontSize": "16px", "display": "block", "marginBottom": "5px"}}>{f.subject}</strong>
                            <span style={{"display": "inline-block", "padding": "4px 10px", "borderRadius": "3px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#e0e0e0", "color": "#424242"}}>
                                {f.sentiment}
                            </span>
                        </div>
                        <ul style={{"marginTop": "10px", "paddingLeft": "20px"}}>
                            {[<li style={{"marginBottom": "5px", "lineHeight": "1.5"}}>{b}</li> for b in f.bullets]}
                        </ul>
                    </li>
                    for f in feedback_list
                ]}
            </ul>}
        </div>
    </div>
}

import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Feedback, add_feedback, ListFeedback }

def:pub HomePage -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    nav = useNavigate();

    can with entry { load_initial(); }

    async def load_initial {
        if not jacIsLoggedIn() { nav("/login"); return; }
        await load_feedback();
    }

    async def load_feedback {
        res = root spawn ListFeedback();
        feedback_list = sorted(res.reports, key=lambda (f: Feedback) -> int { return -f.created_at; });
    }

    async def submit_feedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback text";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        if made is None {
            error = "Could not add feedback";
            loading = False;
            return;
        }
        text = "";
        await load_feedback();
        loading = False;
    }

    <div style={{"fontFamily": "sans-serif", "padding": "20px", "maxWidth": "800px", "margin": "0 auto"}}>
        <h1>Customer Feedback Analyzer</h1>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "5px", "marginBottom": "20px"}}>
            <h2>Paste Feedback</h2>
            <form onSubmit={submit_feedback} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste customer feedback here..."
                    style={{"padding": "10px", "fontSize": "14px", "fontFamily": "sans-serif", "minHeight": "80px", "resize": "vertical"}}/>
                <button type="submit" disabled={loading} style={{"padding": "10px", "fontSize": "16px", "cursor": "pointer"}}>
                    {loading and "Analyzing..." or "Analyze"}
                </button>
            </form>
            {error and <p style={{"color": "red", "margin": "10px 0 0 0"}}>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log</h2>
            {len(feedback_list) == 0 and <p style={{"color": "#666"}}>No feedback yet. Paste some above to get started.</p>}
            {[
                <div key={jid(f)} style={{"backgroundColor": "#fff", "border": "1px solid #ddd", "padding": "15px", "marginBottom": "10px", "borderRadius": "5px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                        <h3 style={{"margin": "0", "fontSize": "16px"}}>{f.subject}</h3>
                        <span style={{"padding": "4px 8px", "borderRadius": "3px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": f.sentiment == "positive" and "#c6f6d5" or f.sentiment == "negative" and "#fed7d7" or "#e2e8f0", "color": f.sentiment == "positive" and "#22543d" or f.sentiment == "negative" and "#742a2a" or "#2d3748"}}>
                            {f.sentiment}
                        </span>
                    </div>
                    <div style={{"backgroundColor": "#f9f9f9", "padding": "10px", "borderRadius": "3px", "marginBottom": "10px", "fontSize": "13px", "color": "#555"}}>
                        <strong>Key points:</strong>
                        <ul style={{"margin": "5px 0 0 20px", "padding": "0"}}>
                            {[<li key={i}>{f.points[i]}</li> for i in range(len(f.points))]}
                        </ul>
                    </div>
                    <details style={{"cursor": "pointer", "fontSize": "13px", "color": "#666"}}>
                        <summary>Show original feedback</summary>
                        <div style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "#f5f5f5", "borderRadius": "3px", "whiteSpace": "preWrap", "wordWrap": "breakWord"}}>
                            {f.text}
                        </div>
                    </details>
                </div>
                for f in feedback_list
            ]}
        </div>
    </div>
}

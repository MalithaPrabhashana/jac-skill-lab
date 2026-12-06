import from "@jac/runtime" { Outlet }
import from store { Feedback, add_feedback, list_feedbacks }

def:pub HomePage -> JsxPage {
    has feedbacks: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        feedbacks = await list_feedbacks();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        loading = False;
        if made is None {
            error = "Failed to add feedback";
            return;
        }
        text = "";
        await load();
    }

    <div style={{"padding": "2rem", "maxWidth": "900px", "margin": "0 auto"}}>
        <h2>Add Feedback</h2>
        <form onSubmit={submit}>
            <textarea placeholder="Paste customer feedback here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"display": "block", "width": "100%", "height": "120px", "padding": "0.5rem", "fontFamily": "monospace", "marginBottom": "1rem"}}/>
            <button type="submit" disabled={loading} style={{"padding": "0.5rem 1.5rem"}}>
                {loading and "Analyzing..." or "Analyze"}
            </button>
        </form>
        {error and <p style={{"color": "red", "marginTop": "1rem"}}>{error}</p>}

        <h2 style={{"marginTop": "2rem"}}>Feedback Log</h2>
        {len(feedbacks) == 0 and <p>No feedback logged yet.</p>}
        {len(feedbacks) > 0 and <div style={{"display": "grid", "gap": "1rem"}}>
            {[
                <div key={jid(f)} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "1rem", "backgroundColor": "#fafafa"}}>
                    <div style={{"marginBottom": "0.5rem"}}>
                        <strong>{f.subject}</strong>
                        <span style={{"marginLeft": "1rem", "fontSize": "0.9em", "padding": "0.25rem 0.75rem", "borderRadius": "4px", "backgroundColor": f.sentiment == "positive" and "#d4edda" or f.sentiment == "negative" and "#f8d7da" or "#e2e3e5", "color": f.sentiment == "positive" and "#155724" or f.sentiment == "negative" and "#721c24" or "#383d41"}}>
                            {f.sentiment}
                        </span>
                    </div>
                    <div style={{"marginBottom": "0.5rem", "fontSize": "0.95em"}}>
                        {[
                            <div key={p}>• {p}</div>
                            for p in f.points
                        ]}
                    </div>
                    <div style={{"fontSize": "0.85em", "color": "#666", "marginTop": "0.5rem", "borderTop": "1px solid #ddd", "paddingTop": "0.5rem"}}>
                        Original: {f.text}
                    </div>
                </div>
                for f in feedbacks
            ]}
        </div>}
    </div>
}

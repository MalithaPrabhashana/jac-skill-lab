import from "@jac/runtime" { FormEvent, ChangeEvent }
import from store { Feedback, add_feedback, delete_feedback, get_all_feedback, analyze_feedback, Analysis }

def:pub Home -> JsxPage {
    has feedbackList: list[Feedback] = [],
        feedbackText: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        feedbackList = await get_all_feedback();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not feedbackText.strip() {
            error = "Please paste your feedback";
            return;
        }

        loading = True;
        error = "";

        analysis: Analysis | None = None;
        analysis = await analyze_feedback(feedbackText);
        if analysis is None {
            error = "Could not analyze, try again";
            loading = False;
            return;
        }

        await add_feedback(feedbackText, analysis);
        feedbackText = "";
        await load();
        loading = False;
    }

    async def remove(id: str) {
        await delete_feedback(id);
        await load();
    }

    <div style={{"maxWidth": "800px", "margin": "0 auto", "padding": "2rem 1rem", "fontFamily": "system-ui, sans-serif"}}>
        <form onSubmit={submit} style={{"marginBottom": "2rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.95rem", "color": "#333", "fontWeight": "500"}}>
                Paste customer feedback
            </label>
            <textarea
                placeholder="Paste an email or text message here"
                value={feedbackText}
                onChange={lambda (e: ChangeEvent) { feedbackText = e.target.value; }}
                style={{"width": "100%", "minHeight": "120px", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "fontFamily": "inherit", "boxSizing": "border-box"}}
            />
            <button
                type="submit"
                style={{"marginTop": "0.75rem", "padding": "0.75rem 1.5rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.95rem", "fontWeight": "500"}}>
                {"Analyzing..." if loading else "Add to log"}
            </button>
            {error and <p style={{"color": "#d32f2f", "marginTop": "0.5rem", "fontSize": "0.9rem"}}>{error}</p>}
        </form>

        <div>
            {<p style={{"color": "#666", "textAlign": "center", "padding": "2rem", "fontSize": "0.95rem"}}>
                No feedback yet. Paste your first message above to get started.
            </p> if len(feedbackList) == 0 else (
                <div>
                    <h2 style={{"margin": "0 0 1.5rem 0", "fontSize": "1.1rem", "color": "#333"}}>Feedback log</h2>
                    <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                        {[
                            <div key={jid(f)} style={{"padding": "1rem", "border": "1px solid #e0e0e0", "borderRadius": "4px", "backgroundColor": "white"}}>
                                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "0.5rem"}}>
                                    <div style={{"flex": "1"}}>
                                        <p style={{"margin": "0 0 0.5rem 0", "fontWeight": "500", "fontSize": "0.95rem", "color": "#1a1a1a"}}>{f.subject}</p>
                                        <p style={{"margin": "0 0 0.5rem 0", "fontSize": "0.85rem", "color": "#666"}}>
                                            {"😊 Positive" if f.sentiment == "POSITIVE" else ("😕 Negative" if f.sentiment == "NEGATIVE" else "😐 Neutral")}
                                        </p>
                                    </div>
                                    <button
                                        onClick={lambda { remove(jid(f)); }}
                                        style={{"padding": "0.25rem 0.75rem", "backgroundColor": "#ffebee", "color": "#d32f2f", "border": "1px solid #ffcdd2", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.8rem"}}>
                                        Delete
                                    </button>
                                </div>
                                <div style={{"marginTop": "0.5rem"}}>
                                    {[
                                        <p key={str(i)} style={{"margin": "0.25rem 0", "fontSize": "0.9rem", "color": "#555", "paddingLeft": "1rem"}}>
                                            • {f.points[i]}
                                        </p>
                                        for i in range(len(f.points))
                                    ]}
                                </div>
                            </div>
                            for f in feedbackList
                        ]}
                    </div>
                </div>
            )}
        </div>
    </div>
}

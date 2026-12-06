import from "@jac/runtime" { Link }
import from store { add_feedback, list_feedbacks, delete_feedback, Feedback }

def:pub FeedbackPage -> JsxPage {
    has feedbacks: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        feedbacks = await list_feedbacks();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        if made is None {
            error = "Failed to analyze feedback";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    async def remove(id: str) {
        await delete_feedback(id);
        await load();
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px", "fontFamily": "sans-serif"}}>
        <h1>Bakery Feedback Analyzer</h1>

        <form onSubmit={add} style={{"marginBottom": "30px", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "5px", "backgroundColor": "#f9f9f9"}}>
            <h2 style={{"marginTop": "0"}}>Analyze Feedback</h2>
            <p style={{"fontSize": "14px", "color": "#666"}}>Paste customer email, text, or review below</p>
            <textarea placeholder="Paste customer feedback here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "height": "120px", "padding": "10px", "fontFamily": "monospace", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
            <button type="submit" disabled={loading} style={{"marginTop": "10px", "padding": "10px 20px", "borderRadius": "4px", "border": "1px solid #2196F3", "background": "#2196F3", "color": "white", "cursor": "pointer"}}>
                {loading and "Analyzing..." or "Analyze"}
            </button>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </form>

        <h2>Feedback Log</h2>
        {len(feedbacks) == 0 and <p style={{"color": "#999"}}>No feedback yet. Start by pasting feedback above.</p>}
        {len(feedbacks) > 0 and <div>
            {[
                (lambda (f: Feedback) {
                    bg_color: str = "#f5f5f5";
                    text_color: str = "#616161";
                    if f.sentiment == "positive" {
                        bg_color = "#e8f5e9";
                        text_color = "#2e7d32";
                    } elif f.sentiment == "negative" {
                        bg_color = "#ffebee";
                        text_color = "#c62828";
                    }
                    return <div key={jid(f)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px", "backgroundColor": bg_color}}>
                        <h3 style={{"margin": "0 0 10px 0"}}>{f.title}</h3>
                        <p style={{"margin": "5px 0"}}>
                            <strong>Sentiment:</strong> {" "}
                            <span style={{"fontWeight": "bold", "color": text_color}}>
                                {f.sentiment}
                            </span>
                        </p>
                        <p style={{"margin": "5px 0", "fontWeight": "bold"}}>Key Points:</p>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[<li style={{"marginBottom": "5px"}}>{p}</li> for p in f.points]}
                        </ul>
                        <button onClick={lambda { remove(jid(f)); }} style={{"marginTop": "10px", "padding": "5px 10px", "borderRadius": "3px", "border": "1px solid #ddd", "background": "white", "cursor": "pointer"}}>Delete</button>
                    </div>;
                })(f)
                for f in feedbacks
            ]}
        </div>}
    </div>
}

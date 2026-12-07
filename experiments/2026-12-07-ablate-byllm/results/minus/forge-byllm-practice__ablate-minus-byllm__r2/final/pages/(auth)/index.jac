import from "@jac/runtime" { useNavigate }
import from store { Summary, add_summary, list_summaries, delete_summary }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }

        loading = True;
        error = "";

        result: Summary | None = None;
        result = await add_summary(text);

        loading = False;

        if result is None {
            error = "Failed to summarize";
            return;
        }

        text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_summary(id);
        await load();
    }

    has_summaries: bool = len(summaries) > 0;

    <div>
        <h2>Add a Summary</h2>
        <form onSubmit={submit}>
            <textarea placeholder="Paste your email, article, or meeting notes here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "height": "120px", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "system-ui", "fontSize": "14px"}}
            />
            <button type="submit" disabled={loading}
                style={{"marginTop": "10px", "padding": "10px 20px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}>
                {<span>Summarizing...</span> if loading else <span>Summarize</span>}
            </button>
        </form>

        {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}

        <h2 style={{"marginTop": "30px"}}>Your Summaries</h2>

        {has_summaries and <div>
            {[render_summary(s, remove) for s in summaries]}
        </div>}

        {<> if has_summaries else <p style={{"color": "#666", "fontStyle": "italic"}}>No summaries yet. Add one above!</p> </>}
    </div>
}

def render_summary(s: Summary, on_delete: Callable[[str], None]) -> JsxElement {
    bg_color: str = "#f9f9f9";
    if s.sentiment == "positive" { bg_color = "#f0f8f0"; }
    if s.sentiment == "negative" { bg_color = "#f8f0f0"; }

    badge_color: str = "#999";
    if s.sentiment == "positive" { badge_color = "#4caf50"; }
    if s.sentiment == "negative" { badge_color = "#f44336"; }

    <div key={jid(s)} style={{"border": "1px solid #ddd", "padding": "15px", "marginBottom": "15px", "borderRadius": "4px", "backgroundColor": bg_color}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
            <div style={{"flex": "1"}}>
                <h3 style={{"margin": "0 0 5px 0"}}>{s.title}</h3>
                <span style={{"display": "inline-block", "padding": "4px 8px", "background": badge_color, "color": "white", "borderRadius": "3px", "fontSize": "12px", "fontWeight": "bold"}}>
                    {s.sentiment}
                </span>
            </div>
            <button onClick={lambda { on_delete(jid(s)); }}
                style={{"padding": "5px 10px", "background": "#ddd", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>
                Delete
            </button>
        </div>

        <div style={{"marginTop": "10px"}}>
            <strong>Key points:</strong>
            <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                {[<li key={point}>{point}</li> for point in s.key_points]}
            </ul>
        </div>
    </div>
}

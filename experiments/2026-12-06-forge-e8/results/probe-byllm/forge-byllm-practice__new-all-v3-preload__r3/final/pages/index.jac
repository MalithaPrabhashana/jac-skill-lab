import from "@jac/runtime" { Link }
import from store { add_summary, list_summaries, remove_summary, Summarized }

def:pub IndexPage -> JsxPage {
    has summaries: list[Summarized] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }
        loading = True;
        error = "";
        await add_summary(text);
        loading = False;
        text = "";
        await load();
    }

    async def handleDelete(id: str) {
        await remove_summary(id);
        await load();
    }

    <div>
        <h2>Summarize a text</h2>
        <form onSubmit={handleSubmit} style={{"marginBottom": "30px"}}>
            <textarea
                placeholder="Paste a long email, article, or meeting notes here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "120px", "padding": "12px", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "system-ui", "fontSize": "14px", "resize": "vertical"}}
            />
            {loading and <button
                type="submit"
                disabled={True}
                style={{"marginTop": "12px", "padding": "12px 24px", "backgroundColor": "#ccc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "not-allowed", "fontWeight": "bold"}}
            >
                Summarizing...
            </button>}
            {not loading and <button
                type="submit"
                disabled={False}
                style={{"marginTop": "12px", "padding": "12px 24px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
            >
                Summarize
            </button>}
            {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
        </form>

        <h2>Your summaries ({len(summaries)})</h2>
        {len(summaries) == 0 and <p style={{"color": "#999"}}>No summaries yet. Paste some text above to get started!</p>}

        <div style={{"display": "grid", "gap": "15px"}}>
            {[
                <div
                    key={jid(s)}
                    style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "backgroundColor": "#fafafa"}}
                >
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                        <div style={{"flex": "1"}}>
                            <h3 style={{"margin": "0 0 5px 0"}}>{s.title}</h3>
                            {s.sentiment == "POSITIVE" and <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#c8e6c9", "color": "#2e7d32"}}>POSITIVE</span>}
                            {s.sentiment == "NEGATIVE" and <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#ffcdd2", "color": "#c62828"}}>NEGATIVE</span>}
                            {s.sentiment == "NEUTRAL" and <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#e0e0e0", "color": "#424242"}}>NEUTRAL</span>}
                        </div>
                        <button
                            onClick={lambda { handleDelete(jid(s)); }}
                            style={{"background": "none", "border": "none", "color": "#d32f2f", "cursor": "pointer", "fontSize": "16px", "padding": "0"}}
                        >
                            ✕
                        </button>
                    </div>

                    <div style={{"marginTop": "12px"}}>
                        <strong style={{"display": "block", "marginBottom": "8px", "fontSize": "13px", "color": "#666"}}>Key points:</strong>
                        <ul style={{"margin": "0", "paddingLeft": "20px"}}>
                            {[<li key={str(i)} style={{"marginBottom": "4px", "fontSize": "14px"}}>{s.key_points[i]}</li> for i in range(len(s.key_points))]}
                        </ul>
                    </div>

                    <details style={{"marginTop": "12px", "fontSize": "13px"}}>
                        <summary style={{"cursor": "pointer", "color": "#666"}}>Show original text</summary>
                        <p style={{"marginTop": "8px", "padding": "8px", "backgroundColor": "white", "borderRadius": "4px", "border": "1px solid #eee", "maxHeight": "200px", "overflowY": "auto", "whiteSpace": "preWrap", "wordWrap": "breakWord"}}>{s.original_text}</p>
                    </details>
                </div>
                for s in summaries
            ]}
        </div>
    </div>
}

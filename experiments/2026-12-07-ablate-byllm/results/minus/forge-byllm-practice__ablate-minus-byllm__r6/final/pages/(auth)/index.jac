import from store { Summary, create_summary, list_summaries, delete_summary }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def handleSummarize(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }

        loading = True;
        error = "";

        created: Summary | None = None;
        created = await create_summary(text);

        loading = False;

        if created is None {
            error = "Failed to summarize. Try again.";
            return;
        }

        text = "";
        await load();
    }

    async def handleDelete(id: str) {
        ok: bool = False;
        ok = await delete_summary(id);
        if ok {
            await load();
        }
    }

    get_color: Callable[[str], str] = lambda (s: str) -> str {
        if s == "positive" { return "#4caf50"; }
        if s == "negative" { return "#f44336"; }
        return "#2196f3";
    };

    <div style={{"padding": "0 20px"}}>
        <div style={{"marginBottom": "30px"}}>
            <h2>New Summary</h2>
            <form onSubmit={handleSummarize} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste article, email, or notes here..."
                    style={{"padding": "12px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "system-ui", "minHeight": "150px", "resize": "vertical"}}/>

                <button type="submit" disabled={loading}
                    style={{"padding": "12px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    {loading and "Summarizing..." or "Summarize"}
                </button>

                {error and <p style={{"color": "red"}}>{error}</p>}
            </form>
        </div>

        <div>
            <h2>Your Summaries</h2>
            {len(summaries) == 0 and <p style={{"color": "#666"}}>No summaries yet. Paste something to get started!</p>}

            <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                {[
                    <div key={jid(s)} style={{"border": "1px solid #e0e0e0", "borderRadius": "8px", "padding": "15px", "backgroundColor": "#fafafa"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
                            <div style={{"flex": "1"}}>
                                <h3 style={{"margin": "0 0 10px 0"}}>{s.title}</h3>
                                <div style={{"marginBottom": "10px"}}>
                                    {[
                                        <div key={i} style={{"fontSize": "14px", "color": "#666", "marginBottom": "5px"}}>
                                            • {s.points[i]}
                                        </div>
                                        for i in range(len(s.points))
                                    ]}
                                </div>
                                <div style={{"display": "inline-block", "padding": "4px 12px", "borderRadius": "20px", "backgroundColor": get_color(s.sentiment), "color": "white", "fontSize": "12px", "fontWeight": "bold"}}>
                                    {s.sentiment.upper()}
                                </div>
                            </div>
                            <button onClick={lambda { handleDelete(jid(s)); }}
                                style={{"padding": "6px 12px", "backgroundColor": "#f5f5f5", "border": "1px solid #ddd", "borderRadius": "4px", "cursor": "pointer", "marginLeft": "10px"}}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for s in reversed(summaries)
                ]}
            </div>
        </div>
    </div>
}

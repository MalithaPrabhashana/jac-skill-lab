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

    async def handle_submit(e: FormEvent) {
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
            error = "Failed to summarize text. Try again.";
            return;
        }

        text = "";
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_summary(id);
        if ok { await load(); }
    }

    <div>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": "0"}}>Create a Summary</h2>
            <form onSubmit={handle_submit}>
                <textarea
                    placeholder="Paste your email, article, or meeting notes here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "150px", "padding": "12px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "system-ui, sans-serif", "fontSize": "14px", "boxSizing": "border-box", "marginBottom": "12px"}}
                />
                <button type="submit" disabled={loading} style={{"padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "16px"}}>
                    {<span>Summarizing...</span> if loading else <span>Summarize</span>}
                </button>
                {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
            </form>
        </div>

        <div>
            <h2>Your Summaries</h2>
            {len(summaries) == 0 and <p style={{"color": "#999"}}>No summaries yet. Start by pasting some text above.</p>}
            <div>
                {[
                    <SummaryCard key={jid(s)} summary={s} onDelete={lambda { remove(jid(s)); }}/>
                    for s in summaries
                ]}
            </div>
        </div>
    </div>
}

def:pub SummaryCard(summary: Summary, onDelete: Callable[[], None]) -> JsxElement {
    has preview: str = "";
    has bgColor: str = "";
    has textColor: str = "";

    can with entry {
        if len(summary.text) > 100 {
            preview = summary.text[:100] + "...";
        } else {
            preview = summary.text;
        }

        if summary.sentiment == "positive" {
            bgColor = "#d4edda";
            textColor = "#155724";
        } elif summary.sentiment == "negative" {
            bgColor = "#f8d7da";
            textColor = "#721c24";
        } else {
            bgColor = "#d1ecf1";
            textColor = "#0c5460";
        }
    }

    <div style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "16px", "marginBottom": "12px", "backgroundColor": "#fafafa"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
            <div style={{"flex": "1"}}>
                <h3 style={{"margin": "0 0 8px 0", "color": "#333"}}>{summary.title}</h3>
                <div style={{"display": "flex", "gap": "8px", "marginBottom": "10px"}}>
                    <span style={{"display": "inline-block", "padding": "4px 8px", "backgroundColor": bgColor, "color": textColor, "borderRadius": "4px", "fontSize": "12px"}}>
                        {summary.sentiment}
                    </span>
                </div>
                <div style={{"marginBottom": "8px"}}>
                    {[
                        <div key={f"point-{idx}"} style={{"fontSize": "14px", "color": "#555", "marginBottom": "4px"}}>
                            • {summary.key_points[idx]}
                        </div>
                        for idx in range(len(summary.key_points))
                    ]}
                </div>
            </div>
            <button onClick={onDelete} style={{"padding": "6px 12px", "backgroundColor": "#ffebee", "color": "#c62828", "border": "1px solid #ef5350", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px", "marginLeft": "10px"}}>
                Delete
            </button>
        </div>
        <p style={{"fontSize": "12px", "color": "#999", "margin": "10px 0 0 0"}}>Original: {preview}</p>
    </div>
}

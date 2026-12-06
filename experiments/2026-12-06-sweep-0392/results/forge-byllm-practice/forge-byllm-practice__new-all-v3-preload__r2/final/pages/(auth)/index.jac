import from store { Summary, add_summary, list_summaries, delete_summary }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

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
        made: Summary | None = None;
        made = await add_summary(text);
        if made is None {
            error = "Failed to summarize. Please try again.";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    async def handle_delete(id: str) {
        await delete_summary(id);
        await load();
    }

    <div>
        <h1>Briefly</h1>
        <p>Paste text to summarize it</p>

        <form onSubmit={handle_submit} style={{"marginBottom": "30px"}}>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste your text here..."
                    style={{"padding": "10px", "fontSize": "14px", "minHeight": "120px", "fontFamily": "system-ui, sans-serif"}}/>
                <button type="submit" disabled={loading} style={{"padding": "10px", "cursor": loading and "not-allowed" or "pointer"}}>
                    {loading and "Summarizing..." or "Summarize"}
                </button>
            </div>
        </form>

        {error and <p style={{"color": "red", "marginBottom": "20px"}}>{error}</p>}

        <div>
            {len(summaries) == 0 and <p style={{"color": "#999"}}>No summaries yet. Try pasting some text!</p>}
            {[
                <div key={jid(s)} style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                    <h2 style={{"margin": "0 0 10px 0", "fontSize": "18px"}}>{s.title}</h2>
                    <div style={{"marginBottom": "10px"}}>
                        <strong>Sentiment:</strong> {s.sentiment}
                    </div>
                    <div style={{"marginBottom": "10px"}}>
                        <strong>Key points:</strong>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[
                                <li style={{"marginBottom": "5px"}}>
                                    {point}
                                </li>
                                for point in s.key_points
                            ]}
                        </ul>
                    </div>
                    <button onClick={lambda { handle_delete(jid(s)); }} style={{"padding": "5px 10px", "cursor": "pointer"}}>Delete</button>
                </div>
                for s in summaries
            ]}
        </div>
    </div>
}

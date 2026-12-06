import from store { Summary, add_summary, list_summaries, remove_summary }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def addSummary(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste some text";
            return;
        }
        loading = True;
        error = "";
        result: Summary | None = None;
        result = await add_summary(text);
        loading = False;
        if result is None {
            error = "Failed to add summary";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        await remove_summary(id);
        await load();
    }

    <div>
        <h1>Brief Summary</h1>
        <form onSubmit={addSummary} style={{"marginBottom": "30px"}}>
            <textarea placeholder="Paste text to summarize..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "120px", "padding": "10px", "fontFamily": "system-ui, sans-serif", "fontSize": "14px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
            <button type="submit" disabled={loading} style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": {loading and "#ccc" or "#0066cc"}, "color": "white", "border": "none", "borderRadius": "4px", "cursor": {loading and "not-allowed" or "pointer"}}}>
                {loading and "Summarizing..." or "Summarize"}
            </button>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}
        {len(summaries) == 0 and <p style={{"color": "#666"}}>No summaries yet. Paste some text above!</p>}
        {len(summaries) > 0 and <div>
            {[
                <div key={jid(s)} style={{"border": "1px solid #ddd", "borderRadius": "4px", "padding": "15px", "marginBottom": "15px", "backgroundColor": "#f9f9f9"}}>
                    <h3 style={{"margin": "0 0 10px 0"}}>{s.title}</h3>
                    <p style={{"margin": "0 0 10px 0", "fontSize": "14px"}}>
                        <strong>Tone:</strong> <span style={{"textTransform": "capitalize", "padding": "2px 8px", "backgroundColor": {s.tone == "positive" and "#d4edda" or s.tone == "negative" and "#f8d7da" or "#e2e3e5"}, "borderRadius": "3px"}}>
                            {s.tone}
                        </span>
                    </p>
                    <div style={{"marginBottom": "10px"}}>
                        <strong style={{"fontSize": "14px"}}>Key points:</strong>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[<li key={point} style={{"fontSize": "14px", "marginBottom": "5px"}}>{point}</li> for point in s.bullets]}
                        </ul>
                    </div>
                    <details style={{"fontSize": "12px", "marginBottom": "10px", "color": "#666"}}>
                        <summary style={{"cursor": "pointer"}}>View original text</summary>
                        <p style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "3px", "fontStyle": "italic"}}>{s.original_text}</p>
                    </details>
                    <button onClick={lambda { remove(jid(s)); }} style={{"padding": "5px 10px", "backgroundColor": "#f8f9fa", "border": "1px solid #ddd", "borderRadius": "3px", "cursor": "pointer", "fontSize": "12px"}}>Delete</button>
                </div>
                for s in summaries
            ]}
        </div>}
    </div>
}

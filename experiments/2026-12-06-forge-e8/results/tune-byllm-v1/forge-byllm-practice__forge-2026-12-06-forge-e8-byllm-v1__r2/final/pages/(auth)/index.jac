import from store { add_summary, list_summaries, remove_summary, Summary }
import from "@jac/runtime" { ChangeEvent, FormEvent }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        isLoading: bool = False,
        error: str = "",
        success: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
        success = "";
    }

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text to summarize";
            return;
        }
        isLoading = True;
        error = "";
        success = "";
        result: Summary | None = None;
        result = await add_summary(text);
        if result is None {
            error = "Failed to summarize. Please try again.";
            isLoading = False;
            return;
        }
        text = "";
        success = "Summary added!";
        isLoading = False;
        await load();
    }

    async def handleDelete(id: str) {
        await remove_summary(id);
        await load();
    }

    <div>
        <h1>Text Summarizer</h1>
        <p>Paste any text, article, or email below to get a quick summary with key points and tone.</p>

        <form onSubmit={handleSubmit} style={{"marginBottom": "30px"}}>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea placeholder="Paste your text here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    disabled={isLoading}
                    style={{"padding": "10px", "minHeight": "120px", "fontFamily": "inherit", "fontSize": "14px"}}/>
                <button type="submit" disabled={isLoading}
                    style={{"padding": "10px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    {<span>"Summarizing..."</span> if isLoading else <span>"Summarize"</span>}
                </button>
            </div>
        </form>

        {error and <div style={{"padding": "10px", "backgroundColor": "#fee", "color": "#c33", "borderRadius": "4px", "marginBottom": "20px"}}>{error}</div>}
        {success and <div style={{"padding": "10px", "backgroundColor": "#efe", "color": "#363", "borderRadius": "4px", "marginBottom": "20px"}}>{success}</div>}

        <h2>Your Summaries</h2>
        {len(summaries) == 0 and <p style={{"color": "#666"}}>No summaries yet. Paste some text above to get started!</p>}
        <div>
            {[
                <div key={jid(s)} style={{"border": "1px solid #ddd", "padding": "15px", "marginBottom": "15px", "borderRadius": "4px", "backgroundColor": "#fafafa"}}>
                    <h3 style={{"margin": "0 0 8px 0"}}>{s.title}</h3>
                    <p style={{"margin": "0 0 10px 0", "color": "#666"}}>
                        <strong>Tone:</strong> {s.tone}
                    </p>
                    <div style={{"marginBottom": "10px"}}>
                        <strong>Key Points:</strong>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[<li>{bullet}</li> for bullet in s.bullets]}
                        </ul>
                    </div>
                    <button onClick={lambda { handleDelete(jid(s)); }}
                        style={{"padding": "5px 10px", "cursor": "pointer", "backgroundColor": "#f44", "color": "white", "border": "none", "borderRadius": "3px"}}>
                        Delete
                    </button>
                </div>
                for s in summaries
            ]}
        </div>
    </div>
}

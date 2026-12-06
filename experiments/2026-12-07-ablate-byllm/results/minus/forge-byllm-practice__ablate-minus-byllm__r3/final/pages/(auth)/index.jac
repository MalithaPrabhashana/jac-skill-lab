import from "@jac/runtime" { Link }
import from store { Summary, summarize, add_summary, list_summaries, delete_summary }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def submit {
        if not text.strip() {
            error = "Please paste some text";
            return;
        }

        loading = True;
        error = "";
        result: dict[str, any] = {};
        result = await summarize(text);

        if not result or result.get("success", False) == False {
            error = result.get("error", "Failed to summarize") if result else "Unknown error";
            loading = False;
            return;
        }

        created: Summary | None = None;
        created = await add_summary(
            text.strip(),
            result.get("title", "Untitled"),
            result.get("key_points", []),
            result.get("sentiment", "neutral")
        );

        if created {
            text = "";
            await load();
        } else {
            error = "Failed to save summary";
        }

        loading = False;
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_summary(id);
        if ok { await load(); }
    }

    <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>New Summary</h2>
            <textarea
                placeholder="Paste text to summarize..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "height": "120px", "padding": "10px", "fontFamily": "system-ui", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
            {error and <p style={{"color": "#d32f2f", "fontSize": "14px"}}>{error}</p>}
            <button
                onClick={lambda { submit(); }}
                style={{"padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
            >
                {"Analyzing..." if loading else "Summarize"}
            </button>
        </div>

        <div>
            <h2>Your Summaries ({len(summaries)})</h2>
            {len(summaries) == 0 and <p style={{"color": "#666"}}>No summaries yet. Paste text above to get started.</p>}
            <div style={{"display": "grid", "gap": "15px"}}>
                {[
                    <SummaryCard key={jid(s)} summary={s} onDelete={lambda { remove(jid(s)); }} />
                    for s in summaries
                ]}
            </div>
        </div>
    </div>
}

def:pub SummaryCard(summary: Summary, onDelete: Callable[[], None]) -> JsxElement {
    has sentimentColor: str = "";

    can with [summary.sentiment] entry {
        if summary.sentiment == "positive" {
            sentimentColor = "#c8e6c9";
        } elif summary.sentiment == "negative" {
            sentimentColor = "#ffcdd2";
        } else {
            sentimentColor = "#e0e0e0";
        }
    }

    <div style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "white"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "10px"}}>
            <div>
                <h3 style={{"margin": "0 0 5px 0", "fontSize": "16px"}}>{summary.title}</h3>
                <div style={{"display": "flex", "gap": "10px", "alignItems": "center"}}>
                    <span style={{"fontSize": "12px", "padding": "2px 8px", "borderRadius": "12px", "backgroundColor": sentimentColor}}>{summary.sentiment}</span>
                </div>
            </div>
            <button
                onClick={onDelete}
                style={{"padding": "5px 10px", "backgroundColor": "#ffebee", "color": "#d32f2f", "border": "1px solid #d32f2f", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}
            >
                Delete
            </button>
        </div>
        <div style={{"marginBottom": "10px"}}>
            <strong style={{"fontSize": "12px"}}>Key Points:</strong>
            <ul style={{"margin": "5px 0", "paddingLeft": "20px", "fontSize": "14px"}}>
                {[
                    <li key={p} style={{"marginBottom": "3px"}}>{p}</li>
                    for p in summary.key_points
                ]}
            </ul>
        </div>
        <details style={{"fontSize": "12px"}}>
            <summary style={{"cursor": "pointer", "color": "#0066cc"}}>View full text</summary>
            <p style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "#fafafa", "borderRadius": "4px", "lineHeight": "1.5"}}>{summary.text}</p>
        </details>
    </div>
}

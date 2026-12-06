import from store { Message, add_message, list_messages, delete_message }

def:pub HomePage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def triage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter a message";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(text);
        loading = False;
        if made is None {
            error = "Failed to analyze message";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_message(id);
        await load();
    }

    get_color = lambda (sentiment: str) -> str {
        if sentiment == "positive" { return "green"; }
        elif sentiment == "negative" { return "red"; }
        else { return "#666"; }
    };

    <div style={{"fontFamily": "sans-serif", "maxWidth": "900px", "margin": "0 auto"}}>
        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2>Analyze a Guest Message</h2>
            <form onSubmit={triage} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea placeholder="Paste guest message here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    rows={6}
                    style={{"padding": "10px", "fontFamily": "monospace", "resize": "vertical"}}/>
                <button type="submit" disabled={loading}
                    style={{"padding": "10px", "color": "white", "border": "none", "borderRadius": "4px", "backgroundColor": "#0066cc", "cursor": "pointer"}}>
                    {loading and "Processing..." or "Analyze Message"}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            <h2>Message Log</h2>
            {len(messages) == 0 and <p style={{"color": "#666"}}>No messages analyzed yet. Paste your first guest message above.</p>}
            {len(messages) > 0 and
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(m)} style={{"marginBottom": "20px", "border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "backgroundColor": "#fafafa"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
                            <div>
                                <h3 style={{"margin": "0 0 10px 0"}}>{m.title}</h3>
                                <p style={{"margin": "5px 0"}}>
                                    <strong>Sentiment:</strong>
                                    <span style={{"color": get_color(m.sentiment), "marginLeft": "8px", "fontWeight": "bold"}}>
                                        {m.sentiment.upper()}
                                    </span>
                                </p>
                                <p style={{"margin": "5px 0", "fontWeight": "bold"}}>Key Points:</p>
                                <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                    {[
                                        <li key={point}>{point}</li>
                                        for point in m.key_points
                                    ]}
                                </ul>
                                <details style={{"marginTop": "10px", "cursor": "pointer"}}>
                                    <summary style={{"color": "#0066cc"}}>Show original message</summary>
                                    <p style={{"marginTop": "10px", "fontFamily": "monospace", "backgroundColor": "white", "padding": "10px", "borderRadius": "4px", "whiteSpace": "pre-wrap"}}>{m.original_text}</p>
                                </details>
                            </div>
                            <button onClick={lambda { remove(jid(m)); }}
                                style={{"padding": "5px 10px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "whiteSpace": "nowrap"}}>
                                Delete
                            </button>
                        </div>
                    </li>
                    for m in messages
                ]}
            </ul>}
        </div>
    </div>
}

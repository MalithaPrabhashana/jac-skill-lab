import from "@jac/runtime" { useLocation }
import from store { Message, add_message, ListMessages }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        text: str = "",
        error: str = "",
        loading: bool = False,
        shareTarget: str = "",
        shareError: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        res = root spawn ListMessages();
        messages = res.reports;
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter a message";
            return;
        }
        loading = True;
        error = "";
        result: Message | None = None;
        result = await add_message(text);
        if result is None {
            error = "Failed to analyze message";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    async def deleteMessage(msg_id: str) {
        for m in messages {
            if jid(m) == msg_id {
                del m;
                await load();
                return;
            }
        }
    }

    <div style={{"maxWidth": "1000px", "margin": "0 auto"}}>
        <h2>Add Customer Message</h2>
        <form onSubmit={addMessage} style={{"marginBottom": "30px"}}>
            <textarea
                placeholder="Paste customer message here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "100px", "padding": "10px", "fontFamily": "monospace", "boxSizing": "border-box"}}
            />
            <div style={{"marginTop": "10px"}}>
                <button type="submit" disabled={loading} style={{"padding": "10px 20px", "cursor": "wait" if loading else "pointer"}}>
                    {"Analyzing..." if loading else "Add & Analyze"}
                </button>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </form>

        <h2>Messages ({len(messages)})</h2>
        {len(messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Add one above.</p>}
        <div style={{"display": "grid", "gap": "15px"}}>
            {[
                <div key={jid(m)} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "backgroundColor": "#f9f9f9"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                        <div style={{"flex": "1"}}>
                            <h3 style={{"margin": "0 0 5px 0"}}>{m.title}</h3>
                            <div style={{"fontSize": "12px", "color": "#666", "marginBottom": "10px"}}>
                                Tone: <span style={{"display": "inline-block", "padding": "2px 8px", "backgroundColor": "#d4edda" if m.tone == "positive" else "#f8d7da" if m.tone == "negative" else "#e2e3e5", "borderRadius": "4px", "fontWeight": "bold"}}>
                                    {m.tone}
                                </span>
                            </div>
                        </div>
                        <button onClick={lambda { deleteMessage(jid(m)); }} style={{"padding": "5px 10px", "cursor": "pointer", "backgroundColor": "#fee", "border": "1px solid #f88", "borderRadius": "4px"}}>Delete</button>
                    </div>
                    <div style={{"backgroundColor": "white", "padding": "10px", "borderRadius": "4px", "marginBottom": "10px", "borderLeft": "3px solid #0066cc"}}>
                        <p style={{"margin": "0", "whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{m.text}</p>
                    </div>
                    <div style={{"fontSize": "14px"}}>
                        <strong>Key Points:</strong>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[
                                <li key={point}>{point}</li>
                                for point in m.bullets
                            ]}
                        </ul>
                    </div>
                </div>
                for m in messages
            ]}
        </div>
    </div>
}

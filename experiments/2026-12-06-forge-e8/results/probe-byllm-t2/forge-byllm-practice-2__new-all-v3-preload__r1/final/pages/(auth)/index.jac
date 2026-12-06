import from "@jac/runtime" { Link }
import from store { Message, analyze_message, add_message, ListMessages }

def:pub HomePage -> JsxPage {
    has messages: list[Message] = [],
        message_text: str = "",
        is_loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListMessages();
        messages = res.reports;
    }

    async def triage_message(e: FormEvent) {
        e.preventDefault();
        if not message_text.strip() {
            error = "Please enter a message";
            return;
        }

        is_loading = True;
        error = "";

        result = await analyze_message(message_text);
        added: Message | None = None;
        added = await add_message(message_text, result.title, result.key_points, result.sentiment);
        if added is None {
            error = "Failed to save message";
        } else {
            message_text = "";
        }

        await load();
        is_loading = False;
    }

    <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "background": "#f9f9f9", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>Paste Guest Message</h2>
            <form onSubmit={triage_message}>
                <textarea value={message_text}
                    onChange={lambda (e: ChangeEvent) { message_text = e.target.value; }}
                    placeholder="Paste the guest message here..."
                    style={{"width": "100%", "minHeight": "100px", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "marginBottom": "10px"}}/>
                <button type="submit" disabled={is_loading}
                    style={{"padding": "10px 20px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    {is_loading and "Analyzing..." or "Analyze"}
                </button>
            </form>
            {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            <h2>Triaged Messages ({len(messages)})</h2>
            {len(messages) == 0 and <p style={{"color": "#999"}}>No messages triaged yet. Paste a guest message above to get started.</p>}
            <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                {[
                    <MessageCard key={jid(m)} message={m}/>
                    for m in messages
                ]}
            </div>
        </div>
    </div>
}

def MessageCard(message: Message) -> JsxElement {
    <div style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "6px", "background": "white"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
            <h3 style={{"margin": "0", "fontSize": "16px"}}>{message.title}</h3>
            {message.sentiment == "positive" and <span style={{"padding": "4px 12px", "borderRadius": "20px", "fontSize": "12px", "background": "#c8e6c9", "color": "#2e7d32"}}>POSITIVE</span>}
            {message.sentiment == "negative" and <span style={{"padding": "4px 12px", "borderRadius": "20px", "fontSize": "12px", "background": "#ffcdd2", "color": "#c62828"}}>NEGATIVE</span>}
            {message.sentiment == "neutral" and <span style={{"padding": "4px 12px", "borderRadius": "20px", "fontSize": "12px", "background": "#e0e0e0", "color": "#424242"}}>NEUTRAL</span>}
        </div>
        <div style={{"marginBottom": "10px"}}>
            <strong>Key points:</strong>
            <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                {[<li key={p}>{p}</li> for p in message.key_points]}
            </ul>
        </div>
        <details style={{"marginTop": "10px", "fontSize": "13px", "color": "#666"}}>
            <summary style={{"cursor": "pointer"}}>View original message</summary>
            <p style={{"marginTop": "10px", "padding": "10px", "background": "#fafafa", "borderLeft": "3px solid #ddd"}}>{message.text}</p>
        </details>
    </div>
}

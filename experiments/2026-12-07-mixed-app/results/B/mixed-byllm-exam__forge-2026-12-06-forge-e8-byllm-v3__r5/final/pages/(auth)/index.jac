import from "@jac/runtime" { useLocation }
import from store { Message, add_message, list_my_messages, handoff_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        text: str = "",
        error: str = "",
        loading: bool = False,
        handoffTarget: dict[str, str] = {},
        handoffError: dict[str, str] = {};

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        msgs: list[Message] = [];
        msgs = await list_my_messages();
        messages = msgs;
        text = "";
        error = "";
        handoffTarget = {};
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(text);
        loading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }
        await load();
    }

    async def doHandoff(msg_id: str) {
        target: str = handoffTarget.get(msg_id, "");
        if not target.strip() {
            handoffError[msg_id] = "Username required";
            return;
        }
        ok: bool = False;
        ok = await handoff_message(msg_id, target);
        if not ok {
            handoffError[msg_id] = "Handoff failed";
            return;
        }
        handoffTarget[msg_id] = "";
        handoffError.pop(msg_id, None);
    }

    tone_colors: dict[str, str] = {
        "positive": "#4CAF50",
        "neutral": "#2196F3",
        "negative": "#FF5252"
    };

    <div>
        <h1>📮 Inbox</h1>

        <form onSubmit={addMessage} style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <textarea placeholder="Paste customer message here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"display": "block", "width": "100%", "minHeight": "100px", "padding": "10px", "boxSizing": "border-box", "fontFamily": "monospace", "marginBottom": "10px"}}/>
            <button type="submit" disabled={loading} style={{"padding": "8px 16px"}}>
                {loading and "Analyzing..." or "Add Message"}
            </button>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </form>

        <div>
            {len(messages) == 0 and <p style={{"color": "#999"}}>No messages yet. Add one above!</p>}
            {[
                <div key={jid(msg)} style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                        <div>
                            <h3 style={{"margin": "0 0 5px 0"}}>{msg.title or "Untitled"}</h3>
                            <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "color": "white", "backgroundColor": tone_colors.get(msg.tone_str, "#999")}}>
                                {msg.tone_str.upper()}
                            </span>
                        </div>
                    </div>
                    <p style={{"margin": "10px 0", "color": "#555", "lineHeight": "1.5"}}>{msg.text}</p>
                    {len(msg.bullets) > 0 and <div style={{"marginBottom": "10px"}}>
                        <strong>Key points:</strong>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[<li key={bullet}>{bullet}</li> for bullet in msg.bullets]}
                        </ul>
                    </div>}
                    <div style={{"marginTop": "10px", "paddingTop": "10px", "borderTop": "1px solid #eee", "display": "flex", "gap": "10px"}}>
                        <input type="text" placeholder="Hand off to teammate..." value={handoffTarget.get(jid(msg), "")}
                            onChange={lambda (e: ChangeEvent) { handoffTarget[jid(msg)] = e.target.value; }}
                            style={{"flex": 1, "padding": "6px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                        <button onClick={lambda { doHandoff(jid(msg)); }}
                            style={{"padding": "6px 12px"}}>
                            Share
                        </button>
                    </div>
                    {handoffError.get(jid(msg)) and <p style={{"color": "red", "fontSize": "12px", "marginTop": "5px"}}>{handoffError.get(jid(msg))}</p>}
                </div>
                for msg in messages
            ]}
        </div>
    </div>
}

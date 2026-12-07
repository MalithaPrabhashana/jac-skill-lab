import from "@jac/runtime" { useLocation }
import from store { Message, add_message, list_messages, share_message, remove_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has username: str = "";
    has shareTarget: str = "";
    has shareMessageId: str = "";

    loc = useLocation();

    can with [loc.pathname] entry {
        load();
    }

    async def load {
        username = "user1";
        messages = await list_messages(username);
    }

    async def addMessage(e: any) {
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        made: Message | None = None;
        made = await add_message(text, username);
        if made is None {
            error = "Failed to add message";
            return;
        }
        error = "";
        text = "";
        shareTarget = "";
        await load();
    }

    async def shareMsg {
        if not shareTarget.strip() or not shareMessageId {
            error = "Please select a message and enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_message(shareMessageId, shareTarget.strip());
        if not ok {
            error = "Failed to share message";
            return;
        }
        error = "";
        shareTarget = "";
        shareMessageId = "";
        await load();
    }

    async def deleteMsg(msg_id: str) {
        ok: bool = False;
        ok = await remove_message(msg_id);
        if not ok {
            error = "Failed to delete message";
            return;
        }
        await load();
    }

    <div style={{"padding": "2rem", "maxWidth": "900px", "margin": "0 auto"}}>
        <div style={{"marginBottom": "2rem", "padding": "1.5rem", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <h2>Add a Message</h2>
            <div>
                <textarea placeholder="Paste customer message here..." value={text}
                    onChange={lambda (e: any) { text = e.target.value; }}
                    style={{"display": "block", "width": "100%", "minHeight": "120px", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
                <button onClick={lambda { addMessage(None); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>Analyze & Save</button>
            </div>
            {error and <p style={{"color": "red", "marginTop": "1rem"}}>{error}</p>}
        </div>

        <h2>Your Messages</h2>
        {len(messages) == 0 and <p>No messages yet. Add one above!</p>}
        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(msg)} style={{"marginBottom": "1.5rem", "padding": "1rem", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "#fff"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
                        <div style={{"flex": "1"}}>
                            <h3 style={{"margin": "0 0 0.5rem 0"}}>{msg.analysis.title}</h3>
                            <div style={{"fontSize": "0.9rem", "color": "#666", "marginBottom": "0.5rem"}}>
                                <strong>Sentiment:</strong> {msg.analysis.sentiment}
                            </div>
                            <div style={{"fontSize": "0.9rem", "marginBottom": "0.5rem"}}>
                                <strong>Key points:</strong>
                                <ul style={{"margin": "0.25rem 0", "paddingLeft": "1.5rem"}}>
                                    {[<li key={point}>{point}</li> for point in msg.analysis.key_points]}
                                </ul>
                            </div>
                        </div>
                        <div style={{"display": "flex", "gap": "0.5rem"}}>
                            {msg.created_by == username and <button onClick={lambda { deleteMsg(jid(msg)); }}
                                style={{"padding": "0.25rem 0.5rem", "cursor": "pointer", "fontSize": "0.9rem"}}>Delete</button>}
                        </div>
                    </div>
                    <details style={{"marginTop": "0.5rem"}}>
                        <summary style={{"cursor": "pointer", "fontSize": "0.9rem"}}>View full message</summary>
                        <p style={{"marginTop": "0.5rem", "padding": "0.5rem", "backgroundColor": "#f5f5f5", "borderRadius": "4px", "whiteSpace": "preWrap"}}>{msg.text}</p>
                    </details>
                    {msg.created_by == username and <div style={{"marginTop": "0.5rem", "paddingTop": "0.5rem", "borderTop": "1px solid #eee"}}>
                        <div style={{"fontSize": "0.9rem"}}>
                            <input placeholder="Share with username" value={shareTarget if shareMessageId == jid(msg) else ""}
                                onChange={lambda (e: ChangeEvent) { shareTarget = e.target.value; shareMessageId = jid(msg); }}
                                style={{"padding": "0.25rem", "marginRight": "0.5rem"}}/>
                            <button onClick={lambda { shareMsg(); }}
                                style={{"padding": "0.25rem 0.5rem", "cursor": "pointer", "fontSize": "0.9rem"}}>Share</button>
                        </div>
                        {len(msg.shared_with) > 0 and <div style={{"marginTop": "0.25rem", "fontSize": "0.85rem", "color": "#666"}}>
                            Shared with: {", ".join(msg.shared_with)}
                        </div>}
                    </div>}
                </li>
                for msg in messages
            ]}
        </ul>
    </div>
}

import from "@jac/runtime" { useLocation, useNavigate }
import from store { Message, add_message, remove_message, get_message, share_message, ListOwnMessages }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has messageText: str = "";
    has error: str = "";
    has success: str = "";
    has shareModal: bool = False;
    has shareMessageId: str = "";
    has shareUsername: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        res = root spawn ListOwnMessages();
        messages = res.reports;
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not messageText.strip() {
            error = "Message cannot be empty";
            return;
        }
        error = "";
        success = "";

        made: Message | None = None;
        made = await add_message(messageText);
        if made is None {
            error = "Failed to analyze message. Try again.";
            return;
        }

        success = "Message added!";
        messageText = "";
        await load();
    }

    async def deleteMsg(msg_id: str) {
        ok: bool = False;
        ok = await remove_message(msg_id);
        if ok {
            success = "Message deleted";
            await load();
        }
    }

    async def doShare {
        if not shareUsername.strip() {
            error = "Username required";
            return;
        }
        ok: bool = False;
        ok = await share_message(shareMessageId, shareUsername);
        if ok {
            success = f"Shared with {shareUsername}";
            shareModal = False;
            shareUsername = "";
            await load();
        } else {
            error = "Failed to share";
        }
    }

    <div style={{"padding": "1rem"}}>
        <div style={{"marginBottom": "2rem"}}>
            <h2>Add Message</h2>
            <form onSubmit={addMessage} style={{"display": "flex", "flexDirection": "column", "gap": "0.5rem"}}>
                <textarea value={messageText}
                    onChange={lambda (e: ChangeEvent) { messageText = e.target.value; }}
                    placeholder="Paste customer message here..."
                    style={{"width": "100%", "minHeight": "120px", "padding": "0.5rem", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
                <button type="submit" style={{"padding": "0.75rem", "cursor": "pointer"}}>Analyze & Save</button>
            </form>
            {error and <p style={{"color": "red"}}>{error}</p>}
            {success and <p style={{"color": "green"}}>{success}</p>}
        </div>

        <div style={{"marginBottom": "2rem"}}>
            <h2>Your Messages ({len(messages)})</h2>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                {[
                    <div key={jid(msg)} style={{"border": "1px solid #ddd", "padding": "1rem", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
                            <div>
                                <h3 style={{"margin": "0 0 0.25rem 0"}}>{msg.title}</h3>
                                <p style={{"margin": "0 0 0.5rem 0", "color": "#666", "fontSize": "0.9rem"}}>
                                    Sentiment: <span style={{"fontWeight": "bold", "color": msg.sentiment == "POSITIVE" and "green" or (msg.sentiment == "NEGATIVE" and "red" or "gray")}}>{msg.sentiment}</span>
                                </p>
                            </div>
                            <div style={{"display": "flex", "gap": "0.5rem"}}>
                                <button onClick={lambda { shareModal = True; shareMessageId = jid(msg); }} style={{"padding": "0.4rem 0.8rem"}}>Share</button>
                                <button onClick={lambda { deleteMsg(jid(msg)); }} style={{"padding": "0.4rem 0.8rem", "background": "#fee", "color": "#c33"}}>Delete</button>
                            </div>
                        </div>

                        <div style={{"marginBottom": "0.5rem"}}>
                            <p style={{"margin": "0.25rem 0", "fontSize": "0.9rem", "fontWeight": "bold"}}>Key Points:</p>
                            <ul style={{"margin": "0.25rem 0 0 1rem", "paddingLeft": "0"}}>
                                {[
                                    <li key={point} style={{"margin": "0.1rem 0"}}>{point}</li>
                                    for point in msg.key_points
                                ]}
                            </ul>
                        </div>

                        {len(msg.shared_with) > 0 and <p style={{"margin": "0.5rem 0 0 0", "fontSize": "0.85rem", "color": "#666"}}>
                            Shared with: {", ".join(msg.shared_with)}
                        </p>}

                        <details style={{"marginTop": "0.5rem"}}>
                            <summary style={{"cursor": "pointer", "fontSize": "0.9rem"}}>View full message</summary>
                            <p style={{"margin": "0.5rem 0 0 0", "padding": "0.5rem", "backgroundColor": "#f5f5f5", "borderRadius": "2px", "whiteSpace": "preWrap"}}>{msg.text}</p>
                        </details>
                    </div>
                    for msg in messages
                ]}
            </div>
            {len(messages) == 0 and <p style={{"color": "#999"}}>No messages yet. Add one above!</p>}
        </div>

        {shareModal and <div style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "backgroundColor": "rgba(0,0,0,0.5)", "display": "flex", "alignItems": "center", "justifyContent": "center", "zIndex": "1000"}}>
            <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "maxWidth": "400px", "width": "90%"}}>
                <h2>Share Message</h2>
                <input placeholder="Username of teammate" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"}}/>
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <button onClick={lambda { doShare(); }} style={{"flex": "1", "padding": "0.5rem"}}>Share</button>
                    <button onClick={lambda { shareModal = False; }} style={{"flex": "1", "padding": "0.5rem", "background": "#eee"}}>Cancel</button>
                </div>
                {error and <p style={{"color": "red"}}>{error}</p>}
            </div>
        </div>}
    </div>
}

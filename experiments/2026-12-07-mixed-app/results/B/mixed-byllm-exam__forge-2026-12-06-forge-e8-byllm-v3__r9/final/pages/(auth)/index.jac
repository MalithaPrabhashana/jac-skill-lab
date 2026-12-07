import from "@jac/runtime" { useLocation }
import from store { Message, add_message, list_messages, remove_message, share_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has shareModal: str = "";
    has shareUsername: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        error = "";
        success = "";
        made: Message | None = None;
        made = await add_message(text);
        if made is None {
            error = "Failed to add message";
            return;
        }
        success = "Message added and analyzed!";
        text = "";
        shareModal = "";
        shareUsername = "";
        await load();
    }

    async def deleteMessage(id: str) {
        await remove_message(id);
        await load();
    }

    async def openShare(id: str) {
        shareModal = id;
        shareUsername = "";
    }

    async def doShare {
        if not shareUsername.strip() {
            error = "Username cannot be empty";
            return;
        }
        ok: bool = False;
        ok = await share_message(shareModal, shareUsername.strip());
        if not ok {
            error = "Failed to share message";
            return;
        }
        success = "Message shared with {shareUsername}!";
        shareModal = "";
        shareUsername = "";
        error = "";
    }

    <div>
        <h2>Team Inbox</h2>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "8px", "marginBottom": "20px"}}>
            <h3>Add a customer message</h3>
            <form onSubmit={addMessage}>
                <textarea placeholder="Paste the customer message here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "100px", "padding": "10px", "fontFamily": "monospace", "fontSize": "14px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
                <button type="submit" style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Analyze & Add</button>
            </form>
        </div>

        {error and <p style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe6e6", "borderRadius": "4px", "marginBottom": "10px"}}>{error}</p>}
        {success and <p style={{"color": "green", "padding": "10px", "backgroundColor": "#e6ffe6", "borderRadius": "4px", "marginBottom": "10px"}}>{success}</p>}

        {shareModal and <div style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "backgroundColor": "rgba(0,0,0,0.5)", "display": "flex", "alignItems": "center", "justifyContent": "center", "zIndex": "1000"}}>
            <div style={{"backgroundColor": "white", "padding": "20px", "borderRadius": "8px", "maxWidth": "400px", "width": "90%"}}>
                <h3>Share message with teammate</h3>
                <input placeholder="Enter teammate username" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button onClick={lambda { doShare(); }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                    <button onClick={lambda { shareModal = ""; }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#ccc", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>
                </div>
            </div>
        </div>}

        <h3>Messages ({len(messages)})</h3>
        {len(messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Add one above.</p>}

        {[
            <div key={jid(m)} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "marginBottom": "15px", "backgroundColor": "white"}}>
                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                    <div style={{"flex": "1"}}>
                        <h4 style={{"margin": "0 0 5px 0"}}>{m.title}</h4>
                        <div style={{"display": "flex", "gap": "10px", "alignItems": "center", "marginBottom": "10px"}}>
                            <span style={{"display": "inline-block", "padding": "4px 8px", "backgroundColor": {"positive": "#90EE90", "negative": "#FFB6C6", "neutral": "#ADD8E6"}[m.tone] if m.tone in {"positive", "negative", "neutral"} else "#CCC", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold"}}>{m.tone.upper()}</span>
                        </div>
                    </div>
                    <div style={{"display": "flex", "gap": "5px"}}>
                        <button onClick={lambda { openShare(jid(m)); }} style={{"padding": "6px 12px", "backgroundColor": "#666", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>Share</button>
                        <button onClick={lambda { deleteMessage(jid(m)); }} style={{"padding": "6px 12px", "backgroundColor": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>Delete</button>
                    </div>
                </div>

                <div style={{"marginBottom": "10px", "padding": "10px", "backgroundColor": "#f9f9f9", "borderRadius": "4px", "borderLeft": "3px solid #0066cc"}}>
                    <p style={{"margin": "0", "whiteSpace": "pre-wrap", "wordWrap": "break-word", "fontSize": "14px"}}>{m.text}</p>
                </div>

                <div style={{"marginBottom": "10px"}}>
                    <strong>Key points:</strong>
                    <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                        {[<li key={p}>{p}</li> for p in m.key_points]}
                    </ul>
                </div>

                {len(m.shared_with) > 0 and <div style={{"fontSize": "12px", "color": "#666", "borderTop": "1px solid #eee", "paddingTop": "10px"}}>
                    <strong>Shared with:</strong> {", ".join(m.shared_with)}
                </div>}
            </div>
            for m in messages
        ]}
    </div>
}

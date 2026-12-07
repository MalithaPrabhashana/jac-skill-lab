import from "@jac/runtime" { useLocation }
import from store { Message, add_message, get_my_messages, share_message, remove_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        messageText: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "",
        currentUser: str = "",
        loading: bool = False,
        usernameInput: str = "";

    loc = useLocation();

    can with [loc.pathname] entry {
        load();
    }

    async def load {
        if currentUser != "" {
            messages = await get_my_messages(currentUser);
        }
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not messageText.strip() {
            error = "Message cannot be empty";
            return;
        }
        loading = True;
        error = "";
        success = "";
        made: Message | None = None;
        made = await add_message(currentUser, messageText);
        loading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }
        success = "Message added!";
        messageText = "";
        await load();
    }

    def getButtonColor -> str {
        if loading {
            return "#95a5a6";
        }
        return "#27ae60";
    }

    def getButtonText -> str {
        if loading {
            return "Analyzing...";
        }
        return "Add Message";
    }

    def getCursorStyle -> str {
        if loading {
            return "not-allowed";
        }
        return "pointer";
    }

    async def shareMsg(messageId: str, recipient: str) {
        if not recipient.strip() {
            error = "Username required";
            return;
        }
        ok: bool = False;
        ok = await share_message(messageId, currentUser, recipient);
        if not ok {
            error = "Failed to share message";
            return;
        }
        success = "Message shared with " + recipient + "!";
        shareUsername = "";
        await load();
    }

    async def deleteMsg(messageId: str) {
        ok: bool = False;
        ok = await remove_message(messageId, currentUser);
        if ok {
            success = "Message deleted";
            await load();
        }
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto"}}>
        {currentUser == "" and <div style={{"backgroundColor": "#fff3cd", "padding": "1rem", "borderRadius": "8px", "marginBottom": "1.5rem", "border": "1px solid #ffc107"}}>
            <p style={{"margin": "0 0 0.75rem 0"}}>Enter your username to get started:</p>
            <div style={{"display": "flex", "gap": "0.5rem"}}>
                <input value={usernameInput} onChange={lambda (e: ChangeEvent) {
                    usernameInput = e.target.value;
                }} placeholder="Your username" style={{"flex": 1, "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                <button onClick={lambda {
                    if usernameInput.strip() {
                        currentUser = usernameInput.strip();
                        load();
                    }
                }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Set</button>
            </div>
        </div>}
        {currentUser != "" and <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "marginBottom": "2rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <h2 style={{"marginTop": 0}}>Add a Message</h2>
            <form onSubmit={addMessage}>
                <textarea value={messageText} onChange={lambda (e: ChangeEvent) {
                    messageText = e.target.value;
                    error = "";
                }} placeholder="Paste the customer message here..." style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "inherit", "fontSize": "inherit", "minHeight": "120px", "marginBottom": "1rem"}}/>
                <button type="submit" disabled={loading} style={{"padding": "0.75rem 1.5rem", "backgroundColor": getButtonColor(), "color": "white", "border": "none", "borderRadius": "4px", "cursor": getCursorStyle(), "fontWeight": "bold"}}>
                    {getButtonText()}
                </button>
            </form>
            {error and <p style={{"color": "#e74c3c", "marginTop": "1rem"}}>{error}</p>}
            {success and <p style={{"color": "#27ae60", "marginTop": "1rem"}}>{success}</p>}
        </div>}

        {currentUser != "" and <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <h2 style={{"marginTop": 0}}>Messages ({len(messages)})</h2>
            {len(messages) == 0 and <p style={{"color": "#7f8c8d"}}>No messages yet. Add one above!</p>}
            {[
                <div key={jid(m)} style={{"borderLeft": "4px solid #3498db", "paddingLeft": "1rem", "paddingBottom": "1.5rem", "marginBottom": "1.5rem", "borderBottom": "1px solid #ecf0f1"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "0.75rem"}}>
                        <div>
                            <h3 style={{"margin": "0 0 0.5rem 0"}}>{m.title}</h3>
                            <p style={{"margin": 0, "fontSize": "0.9rem", "color": "#7f8c8d"}}>
                                {m.tone == "positive" and <span style={{"color": "#27ae60", "fontWeight": "bold"}}>😊 Positive</span>}
                                {m.tone == "negative" and <span style={{"color": "#e74c3c", "fontWeight": "bold"}}>😞 Negative</span>}
                                {m.tone == "neutral" and <span style={{"color": "#95a5a6", "fontWeight": "bold"}}>😐 Neutral</span>}
                            </p>
                        </div>
                        {m.owner == currentUser and <button onClick={lambda { deleteMsg(jid(m)); }} style={{"padding": "0.25rem 0.75rem", "backgroundColor": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9rem"}}>Delete</button>}
                    </div>
                    <div style={{"backgroundColor": "#f8f9fa", "padding": "0.75rem", "borderRadius": "4px", "marginBottom": "0.75rem", "fontSize": "0.9rem", "maxHeight": "100px", "overflowY": "auto", "color": "#555"}}>
                        {m.text}
                    </div>
                    <div style={{"marginBottom": "0.75rem"}}>
                        <strong style={{"fontSize": "0.9rem"}}>Key points:</strong>
                        <ul style={{"margin": "0.5rem 0", "paddingLeft": "1.5rem"}}>
                            {[<li key={b} style={{"fontSize": "0.9rem", "marginBottom": "0.25rem"}}>{b}</li> for b in m.bullets]}
                        </ul>
                    </div>
                    {m.owner == currentUser and <div style={{"display": "flex", "gap": "0.5rem", "alignItems": "flex-end"}}>
                        <input value={shareUsername} onChange={lambda (e: ChangeEvent) {
                            shareUsername = e.target.value;
                        }} placeholder="Username to share with" style={{"flex": 1, "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                        <button onClick={lambda { shareMsg(jid(m), shareUsername); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "whiteSpace": "nowrap"}}>Share</button>
                    </div>}
                    {m.owner != currentUser and <p style={{"fontSize": "0.9rem", "color": "#7f8c8d", "margin": "0.5rem 0"}}>Shared by {m.owner}</p>}
                </div>
                for m in messages
            ]}
        </div>}
    </div>
}

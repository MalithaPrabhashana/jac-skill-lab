import from "@jac/runtime" { Link }
import from store { Message, add_message, list_messages, share_message, remove_message, get_my_username }

def:pub InboxPage -> JsxPage {
    has username: str | None = None,
        messages: list[Message] = [],
        text: str = "",
        error: str = "",
        success: str = "",
        shareTarget: str = "",
        sharingMsg: str | None = None,
        shareError: str = "";

    can with entry { load(); }

    async def load {
        username = await get_my_username();
        if username is not None {
            messages = await list_messages(username);
        }
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if username is None or not text.strip() {
            error = "Please enter a message";
            return;
        }
        made: Message | None = None;
        made = await add_message(text, username);
        if made is None {
            error = "Failed to add message";
            return;
        }
        error = "";
        success = "Message added!";
        text = "";
        await load();
        success = "";
    }

    async def removeMsg(msg_id: str) {
        if username is not None {
            ok: bool = False;
            ok = await remove_message(msg_id, username);
            if ok {
                await load();
            }
        }
    }

    async def shareMsg(msg_id: str) {
        shareError = "";
        if username is None or not shareTarget.strip() {
            shareError = "Please enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_message(msg_id, shareTarget, username);
        if ok {
            shareError = "";
            sharingMsg = None;
            shareTarget = "";
            success = "Message shared!";
            success = "";
        } else {
            shareError = "Failed to share";
        }
    }

    <div style={{"padding": "1rem", "maxWidth": "900px", "margin": "0 auto"}}>
        <div style={{"backgroundColor": "#f5f5f5", "padding": "1rem", "borderRadius": "8px", "marginBottom": "1rem"}}>
            <h3>Paste a customer message</h3>
            <form onSubmit={addMessage} style={{"display": "flex", "flexDirection": "column", "gap": "0.5rem"}}>
                <textarea
                    placeholder="Paste the full message here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    rows={4}
                    style={{"padding": "0.5rem", "fontFamily": "monospace"}}
                />
                <button type="submit" style={{"padding": "0.5rem"}}>Save & Analyze</button>
            </form>
            {error and <p style={{"color": "red"}}>{error}</p>}
            {success and <p style={{"color": "green"}}>{success}</p>}
        </div>

        <h3>Your Messages</h3>
        {len(messages) == 0 and <p>No messages yet. Paste one above!</p>}
        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
            {[
                <div key={jid(m)} style={{"border": "1px solid #ddd", "padding": "1rem", "borderRadius": "8px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div>
                            <h4 style={{"margin": "0 0 0.5rem 0"}}>{m.title}</h4>
                            <p style={{"margin": "0.25rem 0", "fontSize": "0.9em", "color": "#666"}}>Tone: <strong>{m.tone}</strong></p>
                        </div>
                        <div style={{"display": "flex", "gap": "0.5rem"}}>
                            <button onClick={lambda { removeMsg(jid(m)); }}>Delete</button>
                            <button onClick={lambda { sharingMsg = jid(m); }}>Share</button>
                        </div>
                    </div>
                    <div style={{"marginTop": "0.5rem", "fontSize": "0.95em"}}>
                        <strong>Key points:</strong>
                        <ul style={{"margin": "0.25rem 0", "paddingLeft": "1.5rem"}}>
                            {[<li key={i}>{m.bullets[i]}</li> for i in range(len(m.bullets))]}
                        </ul>
                    </div>
                    {m.shared_with and len(m.shared_with) > 0 and
                        <p style={{"margin": "0.5rem 0 0 0", "fontSize": "0.9em", "color": "#666"}}>
                            Shared with: {", ".join(m.shared_with)}
                        </p>
                    }
                    {sharingMsg == jid(m) and <div style={{"marginTop": "0.5rem", "padding": "0.5rem", "backgroundColor": "#fafafa", "borderRadius": "4px", "display": "flex", "gap": "0.5rem"}}>
                        <input
                            placeholder="Username to share with"
                            value={shareTarget}
                            onChange={lambda (e: ChangeEvent) { shareTarget = e.target.value; }}
                            style={{"flex": "1", "padding": "0.5rem"}}
                        />
                        <button onClick={lambda { shareMsg(jid(m)); }}>Share</button>
                        <button onClick={lambda { sharingMsg = None; shareTarget = ""; }}>Cancel</button>
                    </div>}
                    {sharingMsg == jid(m) and shareError and <p style={{"color": "red", "margin": "0.25rem 0 0 0"}}>{shareError}</p>}
                </div>
                for m in messages
            ]}
        </div>
    </div>
}

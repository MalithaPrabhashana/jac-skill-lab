import from store { Message, add_message, list_messages, share_message, remove_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        message_text: str = "",
        share_username: str = "",
        error: str = "",
        success: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def add_msg(e: FormEvent) {
        e.preventDefault();
        if not message_text.strip() {
            error = "Message cannot be empty";
            return;
        }
        made: Message | None = None;
        made = await add_message(message_text);
        if made is None {
            error = "Failed to add message";
            return;
        }
        error = "";
        success = "Message added!";
        message_text = "";
        await load();
        success = "";
    }

    async def share_msg(msg_id: str, username: str) {
        if not username.strip() {
            error = "Username cannot be empty";
            return;
        }
        ok: bool = False;
        ok = await share_message(msg_id, username);
        if ok {
            success = f"Shared with {username}";
            share_username = "";
            await load();
            success = "";
        } else {
            error = "Failed to share message";
        }
    }

    async def remove_msg(msg_id: str) {
        ok: bool = False;
        ok = await remove_message(msg_id);
        if ok {
            await load();
        }
    }

    <div>
        <h1>Team Inbox</h1>

        <div style={{"backgroundColor": "#f9f9f9", "padding": "16px", "borderRadius": "8px", "marginBottom": "24px"}}>
            <h2 style={{"marginTop": "0"}}>Add a message</h2>
            <form onSubmit={add_msg}>
                <textarea placeholder="Paste customer message here..." value={message_text}
                    onChange={lambda (e: ChangeEvent) { message_text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box", "fontFamily": "inherit", "fontSize": "14px"}}/>
                <button type="submit" style={{"marginTop": "8px", "padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Add message
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "8px"}}>{error}</p>}
            {success and <p style={{"color": "green", "marginTop": "8px"}}>{success}</p>}
        </div>

        <h2>Messages ({len(messages)})</h2>
        {len(messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Add one above!</p>}

        <div>
            {[
                RenderMessageCard(m=m)
                for m in messages
            ]}
        </div>
    </div>
}

def RenderMessageCard(m: Message) -> JsxElement {
    tone_bg: str = "#e2e3e5";
    tone_color: str = "#383d41";
    if m.tone == "positive" {
        tone_bg = "#d4edda";
        tone_color = "#155724";
    } elif m.tone == "negative" {
        tone_bg = "#f8d7da";
        tone_color = "#721c24";
    }

    <div style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "16px", "marginBottom": "16px", "backgroundColor": "white"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "12px"}}>
            <div>
                <h3 style={{"margin": "0 0 4px 0"}}>{m.title}</h3>
                <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "4px", "fontSize": "12px", "backgroundColor": tone_bg, "color": tone_color}}>
                    {m.tone}
                </span>
            </div>
        </div>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "12px", "borderRadius": "4px", "marginBottom": "12px"}}>
            <strong>Key points:</strong>
            <ul style={{"margin": "8px 0 0 0", "paddingLeft": "20px"}}>
                {[<li key={i} style={{"marginBottom": "4px"}}>{m.bullets[i]}</li> for i in range(len(m.bullets))]}
            </ul>
        </div>

        <div style={{"backgroundColor": "#fafafa", "padding": "10px", "borderRadius": "4px", "marginBottom": "12px", "fontSize": "13px", "color": "#555", "maxHeight": "120px", "overflowY": "auto"}}>
            <strong>Message:</strong> {m.text}
        </div>

        {len(m.shared_with) > 0 and <div style={{"marginBottom": "12px", "fontSize": "12px", "color": "#666", "padding": "8px", "backgroundColor": "#f0f0f0", "borderRadius": "4px"}}>
            Shared with: {[name for name in m.shared_with]}
        </div>}
    </div>
}

import from store { Message, add_message, list_all_messages, share_message, remove_message }

def:pub app -> JsxElement {
    has username: str = "",
        messages: list[Message] = [],
        new_text: str = "",
        error: str = "",
        success: str = "",
        sharing_msg_id: str = "",
        share_target: str = "";

    can with entry {
        load();
    }

    async def load {
        if username {
            msgs = await list_all_messages(username);
            messages = msgs;
            success = "";
        }
    }

    async def addMessage {
        if not new_text.strip() {
            error = "Message cannot be empty";
            return;
        }
        result = await add_message(new_text, username);
        if result is None {
            error = "Failed to add message";
            return;
        }
        error = "";
        new_text = "";
        success = "Message added!";
        await load();
    }

    async def shareMessage {
        if not sharing_msg_id or not share_target.strip() {
            error = "Invalid share request";
            return;
        }
        ok = await share_message(sharing_msg_id, username, share_target);
        if not ok {
            error = "Failed to share message";
            return;
        }
        sharing_msg_id = "";
        share_target = "";
        error = "";
        success = "Message shared!";
    }

    async def deleteMessage(msg_id: str) {
        ok = await remove_message(msg_id, username);
        if ok {
            success = "Message deleted";
            await load();
        } else {
            error = "Failed to delete";
        }
    }

    <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "20px", "fontFamily": "sans-serif"}}>
        <h1 style={{"color": "#333", "marginBottom": "5px"}}>📬 Team Customer Inbox</h1>
        <p style={{"color": "#666", "marginTop": "0"}}>Share and analyze customer messages together</p>

        {not username and <div style={{"background": "#e3f2fd", "padding": "20px", "borderRadius": "8px", "marginBottom": "20px", "borderLeft": "4px solid #2196F3"}}>
            <h2 style={{"marginTop": "0", "color": "#1565c0"}}>Welcome!</h2>
            <p style={{"color": "#555"}}>Enter your name to start managing customer messages:</p>
            <div style={{"display": "flex", "gap": "10px"}}>
                <input placeholder="Your name or username..." value={username} style={{"flex": "1", "padding": "10px", "border": "1px solid #90caf9", "borderRadius": "4px", "fontSize": "14px"}}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <button onClick={lambda { load(); }} style={{"background": "#2196F3", "color": "white", "border": "none", "padding": "10px 24px", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Enter</button>
            </div>
        </div>}

        {username and <div>
            <div style={{"background": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "marginBottom": "20px", "border": "1px solid #ddd"}}>
                <h2 style={{"marginTop": "0", "color": "#333", "marginBottom": "10px"}}>Hi {username}! Add a message</h2>
                <textarea placeholder="Paste a customer message here..." value={new_text} style={{"width": "100%", "height": "120px", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "monospace", "boxSizing": "border-box", "resize": "vertical", "fontSize": "13px"}}
                    onChange={lambda (e: ChangeEvent) { new_text = e.target.value; }}/>
                <button onClick={lambda { addMessage(); }} style={{"marginTop": "10px", "background": "#4CAF50", "color": "white", "border": "none", "padding": "10px 20px", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Add Message</button>
            </div>

            {error and <p style={{"background": "#ffebee", "color": "#d32f2f", "padding": "10px", "borderRadius": "4px", "marginBottom": "20px", "borderLeft": "4px solid #d32f2f"}}>{error}</p>}
            {success and <p style={{"background": "#e8f5e9", "color": "#2e7d32", "padding": "10px", "borderRadius": "4px", "marginBottom": "20px", "borderLeft": "4px solid #4CAF50"}}>{success}</p>}

            {sharing_msg_id and <div style={{"background": "#e3f2fd", "padding": "15px", "borderRadius": "4px", "marginBottom": "20px", "borderLeft": "4px solid #2196F3"}}>
                <h3 style={{"marginTop": "0", "color": "#1565c0"}}>Share with teammate</h3>
                <input placeholder="Enter teammate's username..." value={share_target} style={{"width": "100%", "padding": "8px", "border": "1px solid #90caf9", "borderRadius": "4px", "boxSizing": "border-box", "marginBottom": "10px"}}
                    onChange={lambda (e: ChangeEvent) { share_target = e.target.value; }}/>
                <button onClick={lambda { shareMessage(); }} style={{"background": "#2196F3", "color": "white", "border": "none", "padding": "8px 16px", "borderRadius": "4px", "cursor": "pointer", "marginRight": "8px"}}>Send</button>
                <button onClick={lambda { sharing_msg_id = ""; }} style={{"background": "#999", "color": "white", "border": "none", "padding": "8px 16px", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>
            </div>}

            <div>
                {len(messages) == 0 and <p style={{"color": "#999", "textAlign": "center", "padding": "40px 0"}}>No messages yet. Add one or invite a teammate to share!</p>}
                {[
                    <div key={jid(msg)} style={{"background": "white", "border": "1px solid #e0e0e0", "borderRadius": "8px", "padding": "15px", "marginBottom": "15px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "10px"}}>
                            <div style={{"flex": "1"}}>
                                <h3 style={{"margin": "0 0 5px 0", "color": "#333", "fontSize": "18px"}}>{msg.title}</h3>
                                <p style={{"margin": "0", "color": "#666", "fontSize": "12px"}}>From: <strong>{msg.owner}</strong></p>
                            </div>
                            <div style={{"textAlign": "right"}}>
                                {msg.sentiment == "positive" and <span style={{"display": "inline-block", "padding": "4px 10px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "marginLeft": "10px", "background": "#c8e6c9", "color": "#2e7d32"}}>😊 POSITIVE</span>}
                                {msg.sentiment == "negative" and <span style={{"display": "inline-block", "padding": "4px 10px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "marginLeft": "10px", "background": "#ffcdd2", "color": "#c62828"}}>😞 NEGATIVE</span>}
                                {msg.sentiment == "neutral" and <span style={{"display": "inline-block", "padding": "4px 10px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "marginLeft": "10px", "background": "#fff9c4", "color": "#f57f17"}}>😐 NEUTRAL</span>}
                            </div>
                        </div>

                        <div style={{"background": "#f5f5f5", "padding": "10px", "borderRadius": "4px", "marginBottom": "10px", "fontSize": "13px"}}>
                            <p style={{"margin": "0", "color": "#333", "lineHeight": "1.5"}}>{msg.text}</p>
                        </div>

                        <div style={{"marginBottom": "10px"}}>
                            <p style={{"margin": "0 0 5px 0", "color": "#666", "fontSize": "12px", "fontWeight": "bold"}}>📋 Key Points:</p>
                            <ul style={{"margin": "0", "paddingLeft": "20px", "color": "#555", "fontSize": "13px"}}>
                                {[<li key={pt} style={{"marginBottom": "3px"}}>{pt}</li> for pt in msg.key_points]}
                            </ul>
                        </div>

                        {msg.owner == username and <div style={{"display": "flex", "gap": "10px"}}>
                            <button onClick={lambda { sharing_msg_id = jid(msg); share_target = ""; }} style={{"flex": "1", "background": "#2196F3", "color": "white", "border": "none", "padding": "8px 12px", "borderRadius": "4px", "cursor": "pointer", "fontSize": "13px"}}>Share with teammate</button>
                            <button onClick={lambda { deleteMessage(jid(msg)); }} style={{"background": "#f44336", "color": "white", "border": "none", "padding": "8px 12px", "borderRadius": "4px", "cursor": "pointer", "fontSize": "13px"}}>Delete</button>
                        </div>}
                        {msg.owner != username and <p style={{"color": "#2196F3", "fontSize": "12px", "fontStyle": "italic", "margin": "0"}}> 👤 Shared with you by {msg.owner}</p>}
                    </div>
                    for msg in messages
                ]}
            </div>
        </div>}
    </div>
}

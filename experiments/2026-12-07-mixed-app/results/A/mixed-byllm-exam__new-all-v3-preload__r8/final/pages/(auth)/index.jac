import from store { Message, add_message, list_messages, remove_message, share_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        message_text: str = "",
        share_username: str = "",
        share_msg_id: str = "",
        error: str = "",
        success: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not message_text.strip() {
            error = "Please paste a message";
            return;
        }
        result: Message | None = None;
        result = await add_message(message_text);
        if result is None {
            error = "Failed to add message";
            return;
        }
        error = "";
        success = "Message saved and analyzed";
        message_text = "";
        await load();
        share_msg_id = "";
        share_username = "";
    }

    async def share_to(msg_id: str) {
        if not share_username.strip() {
            error = "Enter a teammate username";
            return;
        }
        ok: bool = False;
        ok = await share_message(msg_id, share_username);
        if not ok {
            error = "Failed to share message";
            return;
        }
        error = "";
        success = "Message shared with {share_username}";
        share_username = "";
        share_msg_id = "";
        await load();
    }

    async def delete_msg(msg_id: str) {
        ok: bool = False;
        ok = await remove_message(msg_id);
        if ok {
            await load();
        }
    }

    <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>Add Customer Message</h2>
            <form onSubmit={add} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <textarea placeholder="Paste the customer message here..." value={message_text}
                    onChange={lambda (e: ChangeEvent) { message_text = e.target.value; }}
                    style={{"padding": "10px", "fontSize": "14px", "fontFamily": "monospace", "minHeight": "120px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                <button type="submit" style={{"padding": "10px", "cursor": "pointer", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Save & Analyze
                </button>
            </form>
            {error and <p style={{"color": "red", "margin": "10px 0 0 0"}}>{error}</p>}
            {success and <p style={{"color": "green", "margin": "10px 0 0 0"}}>{success}</p>}
        </div>

        <div>
            <h2>Messages ({len(messages)})</h2>
            {len(messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Add one above.</p>}
            {len(messages) > 0 and <div style={{"display": "grid", "gap": "15px"}}>
                {[
                    <div key={jid(m)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": m.shared_from and "#f0f0f0" or "white"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                            <div style={{"flex": "1"}}>
                                <h3 style={{"margin": "0 0 5px 0", "fontSize": "16px"}}>
                                    {m.title or "Untitled"}
                                </h3>
                                {m.shared_from and <p style={{"margin": "0 0 5px 0", "fontSize": "12px", "color": "#666"}}>
                                    📤 Shared from: {m.shared_from}
                                </p>}
                                <p style={{"margin": "0 0 5px 0", "fontSize": "12px", "color": m.sentiment == "POSITIVE" and "#2d7f2d" or (m.sentiment == "NEGATIVE" and "#b71c1c" or "#1976d2")}}>
                                    Sentiment: {m.sentiment or "?"}
                                </p>
                            </div>
                            <div style={{"display": "flex", "gap": "5px"}}>
                                {not m.shared_from and <button onClick={lambda { share_msg_id = jid(m); }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px"}}>
                                    Share
                                </button>}
                                <button onClick={lambda { delete_msg(jid(m)); }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px", "color": "red"}}>
                                    Delete
                                </button>
                            </div>
                        </div>

                        {len(m.key_points) > 0 and <div style={{"marginBottom": "10px"}}>
                            <p style={{"margin": "0 0 5px 0", "fontWeight": "bold", "fontSize": "12px"}}>Key points:</p>
                            <ul style={{"margin": "0", "paddingLeft": "20px", "fontSize": "13px"}}>
                                {[
                                    <li key={kp} style={{"marginBottom": "2px"}}>
                                        {kp}
                                    </li>
                                    for kp in m.key_points
                                ]}
                            </ul>
                        </div>}

                        <div style={{"marginTop": "10px", "paddingTop": "10px", "borderTop": "1px solid #eee", "fontSize": "13px", "color": "#666", "maxHeight": "80px", "overflow": "auto", "fontStyle": "italic"}}>
                            "{m.text}"
                        </div>

                        {share_msg_id == jid(m) and <div style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "#e8f4f8", "borderRadius": "4px", "display": "flex", "gap": "5px"}}>
                            <input placeholder="Teammate username" value={share_username}
                                onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
                                style={{"flex": "1", "padding": "5px", "fontSize": "12px", "borderRadius": "3px", "border": "1px solid #ccc"}}/>
                            <button onClick={lambda { share_to(jid(m)); }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px", "backgroundColor": "#4caf50", "color": "white", "border": "none", "borderRadius": "3px"}}>
                                Share
                            </button>
                            <button onClick={lambda { share_msg_id = ""; }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px"}}>
                                Cancel
                            </button>
                        </div>}
                    </div>
                    for m in messages
                ]}
            </div>}
        </div>
    </div>
}

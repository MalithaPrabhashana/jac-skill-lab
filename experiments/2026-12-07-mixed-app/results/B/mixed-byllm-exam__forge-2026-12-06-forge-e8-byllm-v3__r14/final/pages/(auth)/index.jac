import from "@jac/runtime" { useLocation }
import from store { Message, add_message, list_messages, assign_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        message_text: str = "",
        error: str = "",
        username: str = "",
        loading: bool = False,
        assigning: dict[str, bool] = {},
        assign_target: dict[str, str] = {},
        expand_bullets: dict[str, bool] = {};

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        if username {
            messages = await list_messages(username);
        }
    }

    async def add {
        if not message_text.strip() {
            error = "Please enter a message";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(message_text, username);
        if made is None {
            error = "Failed to add message";
            loading = False;
            return;
        }
        message_text = "";
        loading = False;
        await load();
    }

    async def assign_msg(msg_id: str) {
        target: str = assign_target.get(msg_id, "");
        if not target.strip() {
            error = "Please enter username";
            return;
        }
        assigning[msg_id] = True;
        result: bool = False;
        result = await assign_message(msg_id, target, username);
        assigning.pop(msg_id, None);
        assign_target.pop(msg_id, None);
        if not result {
            error = "Failed to assign message";
            return;
        }
        error = "";
        await load();
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        <h1>Shared Message Inbox</h1>

        {not username and <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#fff3cd", "borderRadius": "8px"}}>
            <p><strong>Enter your username to get started:</strong></p>
            <input placeholder="Your username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { load(); } }}
                style={{"padding": "8px", "marginRight": "10px", "width": "200px"}}/>
            <button onClick={lambda { load(); }}
                style={{"padding": "8px 16px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Set Username
            </button>
        </div>}

        <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <h2>New Message</h2>
            <textarea
                placeholder="Paste customer message here..."
                value={message_text}
                onChange={lambda (e: ChangeEvent) { message_text = e.target.value; }}
                style={{"width": "100%", "minHeight": "100px", "padding": "8px", "marginBottom": "10px"}}/>
            <button onClick={lambda { add(); }} disabled={loading}
                style={{"padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": loading and "not-allowed" or "pointer", "opacity": loading and 0.6 or 1.0}}>
                {loading and "Analyzing..." or "Add Message"}
            </button>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            <h2>Messages ({len(messages)})</h2>
            {len(messages) == 0 and <p>No messages yet.</p>}
            {len(messages) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(m)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": m.assigned_to and "#fff3cd" or "white"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                            <div style={{"flex": "1"}}>
                                <h3 style={{"margin": "0 0 10px 0"}}>{m.title}</h3>
                                <p style={{"margin": "0 0 5px 0", "color": "#666", "fontSize": "14px"}}>
                                    <strong>From:</strong> {m.owner}
                                    {m.assigned_to and <span> → <strong>Assigned to:</strong> {m.assigned_to}</span>}
                                </p>
                                <p style={{"margin": "0 0 5px 0", "color": "#666", "fontSize": "14px"}}>
                                    <strong>Sentiment:</strong> <span style={{"textTransform": "capitalize"}}>{m.tone}</span>
                                </p>
                                <div style={{"margin": "10px 0"}}>
                                    <button onClick={lambda { expand_bullets[jid(m)] = not expand_bullets.get(jid(m), False); }}
                                        style={{"padding": "5px 10px", "backgroundColor": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>
                                        {expand_bullets.get(jid(m), False) and "Hide" or "Show"} Key Points
                                    </button>
                                </div>
                                {expand_bullets.get(jid(m), False) and <div style={{"marginTop": "10px", "paddingLeft": "15px", "borderLeft": "3px solid #007bff"}}>
                                    <strong>Key Points:</strong>
                                    <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                        {[<li key={bullet}>{bullet}</li> for bullet in m.bullets]}
                                    </ul>
                                </div>}
                            </div>
                        </div>

                        {m.owner == username and not m.assigned_to and <div style={{"marginTop": "10px", "paddingTop": "10px", "borderTop": "1px solid #eee"}}>
                            <div style={{"display": "flex", "gap": "10px"}}>
                                <input
                                    placeholder="Teammate username"
                                    value={assign_target.get(jid(m), "")}
                                    onChange={lambda (e: ChangeEvent) { assign_target[jid(m)] = e.target.value; }}
                                    style={{"flex": "1", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                                <button onClick={lambda { assign_msg(jid(m)); }} disabled={assigning.get(jid(m), False)}
                                    style={{"padding": "8px 16px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                    {assigning.get(jid(m), False) and "Assigning..." or "Assign"}
                                </button>
                            </div>
                        </div>}
                    </li>
                    for m in messages
                ]}
            </ul>}
        </div>
    </div>
}

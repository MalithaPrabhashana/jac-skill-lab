import from "@jac/runtime" { Link }
import from store { Message, add_message, list_messages, list_assigned_to_me }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        assigned_messages: list[Message] = [],
        text: str = "",
        error: str = "",
        success: str = "",
        loading: bool = False,
        username: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_messages();
        assigned_messages = await list_assigned_to_me(username);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        loading = True;
        success = "";
        error = "";
        made: Message | None = None;
        made = await add_message(text);
        loading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }
        success = "Message saved!";
        text = "";
        await load();
    }

    all_messages = messages;
    for m in assigned_messages {
        if len([msg for msg in all_messages if jid(msg) == jid(m)]) == 0 {
            all_messages.append(m);
        }
    }

    <div style={{"paddingBottom": "30px"}}>
        <h2 style={{"marginBottom": "20px"}}>Add a Message</h2>
        <form onSubmit={add} style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <div style={{"marginBottom": "15px"}}>
                <textarea
                    placeholder="Paste customer message here..."
                    value={text}
                    disabled={loading}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "height": "120px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "system-ui", "fontSize": "14px", "boxSizing": "border-box"}}
                />
            </div>
            <button
                type="submit"
                disabled={loading}
                style={{"padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}
            >
                {loading and "Analyzing..."} {not loading and "Add Message"}
            </button>
        </form>

        {error and <p style={{"color": "#cc0000", "marginBottom": "15px", "padding": "10px", "backgroundColor": "#ffcccc", "borderRadius": "4px"}}>{error}</p>}
        {success and <p style={{"color": "#00aa00", "marginBottom": "15px", "padding": "10px", "backgroundColor": "#ccffcc", "borderRadius": "4px"}}>{success}</p>}

        <h2 style={{"marginBottom": "20px"}}>Your Messages</h2>
        {<p style={{"color": "#666"}}>No messages yet. Add one above to get started!</p> if len(all_messages) == 0 else <div style={{"display": "grid", "gap": "15px"}}>
            {[
                <div key={jid(m)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                        <div>
                            <h3 style={{"margin": "0 0 5px 0", "color": "#333"}}>{m.title}</h3>
                            <p style={{"margin": "0 0 8px 0", "color": "#666", "fontSize": "14px"}}>{m.key_points}</p>
                            {m.sentiment == "positive" and <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#ccffcc", "color": "#333"}}>POSITIVE</span>}
                            {m.sentiment == "negative" and <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#ffcccc", "color": "#333"}}>NEGATIVE</span>}
                            {m.sentiment == "neutral" and <span style={{"display": "inline-block", "padding": "4px 8px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#ffffcc", "color": "#333"}}>NEUTRAL</span>}
                        </div>
                        {m.assigned_to and <span style={{"fontSize": "12px", "color": "#0066cc", "backgroundColor": "#ccddff", "padding": "4px 8px", "borderRadius": "4px"}}>Assigned to: {m.assigned_to}</span>}
                    </div>
                    <Link to={"/message/" + jid(m)} style={{"display": "inline-block", "marginTop": "10px", "padding": "8px 12px", "backgroundColor": "#0066cc", "color": "white", "textDecoration": "none", "borderRadius": "4px", "fontSize": "14px"}}>
                        View & Manage
                    </Link>
                </div>
                for m in all_messages
            ]}
        </div>}
    </div>
}

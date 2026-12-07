import from "@jac/runtime" { Link, useLocation }
import from store { Message, add_message, get_user_messages, share_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has username: str = "";
    has share_message_id: str = "";
    has share_target: str = "";
    has share_error: str = "";
    has loading: bool = True;

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        loading = True;
        username = "user1";
        
        messages = await get_user_messages(username);
        
        loading = False;
    }

    async def add {
        if not text.strip() { return; }
        
        msg: Message | None = None;
        msg = await add_message(text, username);
        if msg is not None {
            text = "";
            share_error = "";
            await load();
        }
    }

    async def handoff {
        if not share_target.strip() { return; }
        
        ok: bool = False;
        ok = await share_message(share_message_id, username, share_target);
        if ok {
            share_message_id = "";
            share_target = "";
            share_error = "";
            await load();
        } else {
            share_error = "Failed to share message";
        }
    }

    def sentiment_color(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "#d4edda"; }
        if sentiment == "NEGATIVE" { return "#f8d7da"; }
        return "#e7e7e7";
    }

    <div style={{"padding": "1rem"}}>
        <h2>Inbox</h2>
        
        <div style={{"background": "#f9f9f9", "padding": "1.5rem", "borderRadius": "4px", "marginBottom": "2rem"}}>
            <h3>Add Message</h3>
            <textarea placeholder="Paste customer message here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "height": "100px", "padding": "0.5rem", "fontFamily": "monospace", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <button onClick={lambda { add(); }}
                style={{"marginTop": "0.5rem", "padding": "0.5rem 1rem", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Save & Analyze
            </button>
        </div>

        <h3>Messages</h3>
        {loading and <p>Loading messages...</p>}
        {not loading and len(messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Add one above!</p>}
        
        <div>
            {[
                <div key={jid(m)} style={{"border": "1px solid #ddd", "padding": "1rem", "marginBottom": "1rem", "borderRadius": "4px", "background": "#fafafa"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
                        <div>
                            <h4 style={{"margin": "0 0 0.5rem 0"}}>{m.title}</h4>
                            <p style={{"margin": "0.5rem 0", "fontSize": "0.9rem", "color": "#666"}}>{m.text}</p>
                        </div>
                        <div style={{"textAlign": "right", "minWidth": "100px"}}>
                            <span style={{"display": "inline-block", "padding": "0.25rem 0.75rem", "borderRadius": "20px", "fontSize": "0.85rem", "fontWeight": "bold", "background": sentiment_color(m.sentiment), "color": "#000"}}>
                                {m.sentiment}
                            </span>
                        </div>
                    </div>
                    
                    {len(m.key_points) > 0 and <div style={{"marginTop": "0.75rem", "paddingTop": "0.75rem", "borderTop": "1px solid #ddd"}}>
                        <strong style={{"fontSize": "0.85rem"}}>Key Points:</strong>
                        <ul style={{"margin": "0.25rem 0 0 1.5rem", "padding": "0", "fontSize": "0.85rem"}}>
                            {[<li key={i} style={{"margin": "0.25rem 0"}}>{p}</li> for (i, p) in enumerate(m.key_points)]}
                        </ul>
                    </div>}
                    
                    {m.owner == username and <div style={{"marginTop": "0.75rem", "paddingTop": "0.75rem", "borderTop": "1px solid #ddd"}}>
                        <input placeholder="Username to share with..." value={share_target if share_message_id == jid(m) else ""}
                            onChange={lambda (e: ChangeEvent) { 
                                if share_message_id == jid(m) { share_target = e.target.value; }
                            }}
                            onClick={lambda { share_message_id = jid(m); }}
                            style={{"width": "100%", "padding": "0.4rem", "fontSize": "0.85rem", "border": "1px solid #ccc", "borderRadius": "3px", "boxSizing": "border-box"}}/>
                        {share_message_id == jid(m) and <div style={{"display": "flex", "gap": "0.5rem", "marginTop": "0.3rem"}}>
                            <button onClick={lambda { handoff(); }} style={{"flex": "1", "padding": "0.3rem", "fontSize": "0.85rem", "background": "#17a2b8", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Hand off</button>
                            <button onClick={lambda { share_message_id = ""; share_target = ""; }} style={{"flex": "1", "padding": "0.3rem", "fontSize": "0.85rem", "background": "#ccc", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Cancel</button>
                        </div>}
                        {share_error and share_message_id == jid(m) and <p style={{"fontSize": "0.85rem", "color": "red", "margin": "0.3rem 0 0 0"}}>{share_error}</p>}
                    </div>}
                    
                    {m.owner != username and <div style={{"marginTop": "0.75rem", "paddingTop": "0.75rem", "borderTop": "1px solid #ddd", "fontSize": "0.85rem", "color": "#666"}}>
                        📩 Shared by {m.owner}
                    </div>}
                </div>
                for m in messages
            ]}
        </div>
    </div>
}

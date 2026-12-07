import from "@jac/runtime" { useLocation }
import from store { Message, MessageAnalysis, Sentiment, add_message, list_messages, remove_message, share_message, get_shared_messages, Share, analyze_and_update_message }

def:pub InboxPage -> JsxPage {
    has my_messages: list[Message] = [];
    has shared_messages: list[Share] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has share_msg_id: str = "";
    has share_recipient: str = "";
    has username: str = "user";
    has loading: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        my_messages = await list_messages();
        shared_messages = await get_shared_messages(username);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        loading = True;
        error = "";
        success = "";
        made: Message | None = None;
        made = await add_message(text);
        if made is None {
            error = "Failed to add message";
            loading = False;
            return;
        }
        success = "Message added! Analyzing content...";
        text = "";
        analysis: MessageAnalysis | None = None;
        analysis = await analyze_and_update_message(jid(made), made.text);
        if analysis is not None { made.analysis = analysis; }
        loading = False;
        await load();
    }

    async def remove(msg_id: str) {
        if await remove_message(msg_id) {
            success = "Message deleted";
            await load();
        } else {
            error = "Failed to delete";
        }
    }

    async def share(msg_id: str, recipient: str) {
        if not recipient.strip() {
            error = "Recipient username cannot be empty";
            return;
        }
        if await share_message(msg_id, recipient, username) {
            success = "Message shared!";
            share_msg_id = "";
            share_recipient = "";
            await load();
        } else {
            error = "Failed to share message";
        }
    }

    def render_analysis(a: MessageAnalysis | None) -> JsxElement {
        if a is None { return <p style={{"color": "#999"}}>Analyzing...</p>; }
        sentiment_color = "#0066cc" if a.sentiment == Sentiment.POSITIVE else "#cc0000" if a.sentiment == Sentiment.NEGATIVE else "#666";
        sentiment_text = "😊 Positive" if a.sentiment == Sentiment.POSITIVE else "😞 Negative" if a.sentiment == Sentiment.NEGATIVE else "😐 Neutral";
        key_points = ", ".join(a.key_points);
        return <div style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "#f5f5f5", "borderRadius": "4px", "fontSize": "14px"}}>
            <p style={{"margin": "0 0 5px 0", "fontWeight": "bold"}}>{a.title}</p>
            <p style={{"margin": "0 0 5px 0", "color": "#666"}}>Key points: {key_points}</p>
            <p style={{"margin": "0", "color": sentiment_color, "fontWeight": "bold"}}>{sentiment_text}</p>
        </div>;
    }

    <div style={{"maxWidth": "800px", "margin": "0 auto", "padding": "20px", "fontFamily": "system-ui"}}>
        <h1>📥 Shared Inbox</h1>
        
        <form onSubmit={add} style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <label style={{"display": "block", "marginBottom": "10px", "fontWeight": "bold"}}>Paste a customer message:</label>
            <textarea 
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Paste the message here..."
                style={{"width": "100%", "padding": "10px", "minHeight": "80px", "fontSize": "14px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ddd"}}
            />
            <button 
                type="submit" 
                disabled={loading}
                style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
            >
                {loading if "Adding..." else "Add Message"}
            </button>
        </form>

        {error and <p style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe0e0", "borderRadius": "4px"}}>{error}</p>}
        {success and <p style={{"color": "green", "padding": "10px", "backgroundColor": "#e0ffe0", "borderRadius": "4px"}}>{success}</p>}

        <h2>My Messages ({len(my_messages)})</h2>
        {len(my_messages) if <div>
            {[
                <div key={jid(m)} style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                    <p style={{"margin": "0 0 10px 0", "lineHeight": "1.5", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>{m.text}</p>
                    {render_analysis(m.analysis)}
                    <div style={{"marginTop": "10px"}}>
                        <button onClick={lambda { remove(jid(m)); }} style={{"marginRight": "5px", "padding": "5px 10px", "backgroundColor": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>Delete</button>
                        <button onClick={lambda { if share_msg_id == jid(m) { share_msg_id = ""; } else { share_msg_id = jid(m); share_recipient = ""; } }} style={{"padding": "5px 10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>Share</button>
                    </div>
                    {share_msg_id == jid(m) and <div style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "#f0f0f0", "borderRadius": "4px"}}>
                        <input 
                            placeholder="Teammate username" 
                            value={share_recipient}
                            onChange={lambda (e: ChangeEvent) { share_recipient = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "marginBottom": "5px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ddd"}}
                        />
                        <button 
                            onClick={lambda { share(jid(m), share_recipient); }}
                            style={{"marginRight": "5px", "padding": "5px 10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}
                        >Share</button>
                        <button 
                            onClick={lambda { share_msg_id = ""; }}
                            style={{"padding": "5px 10px", "backgroundColor": "#ccc", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}
                        >Cancel</button>
                    </div>}
                </div>
                for m in my_messages
            ]}
        </div> else <p style={{"color": "#999"}}>No messages yet. Add one above!</p>}

        <h2 style={{"marginTop": "40px"}}>Shared with Me ({len(shared_messages)})</h2>
        {len(shared_messages) if <div>
            {[
                <div key={jid(s)} style={{"marginBottom": "20px", "padding": "15px", "border": "2px solid #0066cc", "borderRadius": "8px", "backgroundColor": "#f0f7ff"}}>
                    <p style={{"margin": "0 0 5px 0", "fontSize": "12px", "color": "#0066cc", "fontWeight": "bold"}}>From: {s.sender}</p>
                    <p style={{"margin": "0 0 10px 0", "lineHeight": "1.5", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>{s.message_text}</p>
                    {render_analysis(s.analysis)}
                </div>
                for s in shared_messages
            ]}
        </div> else <p style={{"color": "#999"}}>No messages shared with you yet.</p>}
    </div>
}

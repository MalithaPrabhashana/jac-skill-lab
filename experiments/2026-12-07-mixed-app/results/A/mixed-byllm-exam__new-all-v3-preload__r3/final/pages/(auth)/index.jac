import from "@jac/runtime" { Link }
import from store { Message, Sentiment }
import from server { add_message, list_my_messages, ListAssignedMessages }

def:pub InboxPage -> JsxPage {
    has my_messages: list[Message] = [];
    has assigned_messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";

    can with entry { load(); }

    async def load {
        my_messages = await list_my_messages();
        res = root spawn ListAssignedMessages();
        assigned_messages = res.reports;
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        made: Message | None = None;
        made = await add_message(text);
        if made is None {
            error = "Failed to save message";
            return;
        }
        error = "";
        success = "Message saved!";
        text = "";
        await load();
    }

    def sentimentColor(sentiment: Sentiment) -> str {
        if sentiment == Sentiment.POSITIVE { return "#4caf50"; }
        if sentiment == Sentiment.NEGATIVE { return "#f44336"; }
        return "#2196f3";
    }

    def sentimentText(sentiment: Sentiment) -> str {
        if sentiment == Sentiment.POSITIVE { return "Positive"; }
        if sentiment == Sentiment.NEGATIVE { return "Negative"; }
        return "Neutral";
    }

    <div>
        <h2>Add Message</h2>
        <form onSubmit={addMessage} style={{"marginBottom": "30px"}}>
            <div style={{"marginBottom": "10px"}}>
                <textarea placeholder="Paste customer message here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "100px", "padding": "10px", "fontSize": "14px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
            </div>
            <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                Save Message
            </button>
        </form>
        {error and <p style={{"color": "#d32f2f", "marginBottom": "10px"}}>{error}</p>}
        {success and <p style={{"color": "#4caf50", "marginBottom": "10px"}}>{success}</p>}

        <h2>My Messages</h2>
        {len(my_messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Add one above!</p>}
        {len(my_messages) > 0 and <div>
            {[
                <div key={jid(m)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": "#fafafa"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <Link to={"/message/" + jid(m)} style={{"fontSize": "16px", "fontWeight": "bold", "color": "#0066cc", "textDecoration": "none"}}>
                                {m.title}
                            </Link>
                            <div style={{"marginTop": "5px", "fontSize": "13px", "color": "#666"}}>
                                <span style={{"display": "inline-block", "marginRight": "15px"}}>
                                    Sentiment: <span style={{"color": sentimentColor(m.sentiment), "fontWeight": "bold"}}>{sentimentText(m.sentiment)}</span>
                                </span>
                                {m.assigned_to and <span style={{"display": "inline-block"}}>
                                    Assigned to: <strong>{m.assigned_to}</strong>
                                </span>}
                            </div>
                        </div>
                    </div>
                </div>
                for m in my_messages
            ]}
        </div>}

        {len(assigned_messages) > 0 and <div>
            <h2 style={{"marginTop": "40px"}}>Assigned to Me</h2>
            {[
                <div key={jid(m)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #e0e0e0", "borderRadius": "4px", "backgroundColor": "#f5f5f5"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <Link to={"/message/" + jid(m)} style={{"fontSize": "16px", "fontWeight": "bold", "color": "#0066cc", "textDecoration": "none"}}>
                                {m.title}
                            </Link>
                            <div style={{"marginTop": "5px", "fontSize": "13px", "color": "#666"}}>
                                <span style={{"display": "inline-block", "marginRight": "15px"}}>
                                    Sentiment: <span style={{"color": sentimentColor(m.sentiment), "fontWeight": "bold"}}>{sentimentText(m.sentiment)}</span>
                                </span>
                                <span>From: <strong>{m.created_by}</strong></span>
                            </div>
                        </div>
                    </div>
                </div>
                for m in assigned_messages
            ]}
        </div>}
    </div>
}

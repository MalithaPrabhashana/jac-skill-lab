import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Message, Sentiment }
import from server { share_message }

def:pub MessagePage -> JsxPage {
    has message: Message | None = None;
    has recipient: str = "";
    has share_error: str = "";
    has share_success: str = "";

    params = useParams();
    messageId: str = params["id"];

    can with [messageId] entry { load(); }

    async def load {
        for m in [root -->][?:Message] {
            if jid(m) == messageId {
                message = m;
                return;
            }
        }
    }

    async def shareMessage(e: FormEvent) {
        e.preventDefault();
        if not recipient.strip() {
            share_error = "Recipient username required";
            return;
        }
        ok: bool = False;
        ok = await share_message(messageId, recipient.strip());
        if not ok {
            share_error = "Failed to share message";
            return;
        }
        share_success = "Message shared with " + recipient + "!";
        recipient = "";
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
        <Link to="/" style={{"color": "#0066cc", "textDecoration": "none", "marginBottom": "20px", "display": "inline-block"}}>
            ← Back to Inbox
        </Link>

        {message and <>
            <h1 style={{"marginBottom": "10px"}}>{message.title}</h1>

            <div style={{"marginBottom": "20px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "4px"}}>
                <div style={{"marginBottom": "15px"}}>
                    <strong style={{"color": "#666"}}>Sentiment:</strong> <span style={{"color": sentimentColor(message.sentiment), "fontWeight": "bold", "fontSize": "16px"}}>{sentimentText(message.sentiment)}</span>
                </div>
                {message.assigned_to and <div style={{"marginBottom": "15px"}}>
                    <strong style={{"color": "#666"}}>Assigned to:</strong> <span style={{"fontWeight": "bold"}}>{message.assigned_to}</span>
                </div>}
            </div>

            <div style={{"marginBottom": "20px"}}>
                <h3 style={{"marginBottom": "10px"}}>Key Points</h3>
                <ul style={{"paddingLeft": "20px"}}>
                    {[
                        <li key={point} style={{"marginBottom": "8px"}}>{point}</li>
                        for point in message.key_points
                    ]}
                </ul>
            </div>

            <div style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": "#fafafa"}}>
                <h3 style={{"marginTop": "0"}}>Original Message</h3>
                <p style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word", "fontFamily": "monospace", "fontSize": "13px"}}>{message.text}</p>
            </div>

            <div style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #e0e0e0", "borderRadius": "4px", "backgroundColor": "#f9f9f9"}}>
                <h3 style={{"marginTop": "0"}}>Hand off to Teammate</h3>
                <form onSubmit={shareMessage} style={{"display": "flex", "gap": "10px", "alignItems": "flex-end"}}>
                    <div style={{"flex": "1"}}>
                        <label style={{"display": "block", "marginBottom": "5px", "fontSize": "13px", "fontWeight": "bold"}}>Teammate username:</label>
                        <input placeholder="Enter username" value={recipient}
                            onChange={lambda (e: ChangeEvent) { recipient = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "fontSize": "14px", "boxSizing": "border-box"}}/>
                    </div>
                    <button type="submit" style={{"padding": "8px 16px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                        Share
                    </button>
                </form>
                {share_error and <p style={{"color": "#d32f2f", "marginBottom": "0", "marginTop": "10px"}}>{share_error}</p>}
                {share_success and <p style={{"color": "#4caf50", "marginBottom": "0", "marginTop": "10px"}}>{share_success}</p>}
            </div>
        </> or <p>Message not found</p>}
    </div>
}

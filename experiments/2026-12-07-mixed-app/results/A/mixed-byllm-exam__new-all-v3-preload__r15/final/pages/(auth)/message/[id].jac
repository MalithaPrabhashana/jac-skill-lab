import from "@jac/runtime" { Link, useParams }
import from store { Message, get_message, handoff_message, Sentiment }

def:pub MessagePage -> JsxPage {
    has message: Message | None = None;
    has teammate: str = "";
    has error: str = "";
    has success: str = "";

    params = useParams();
    msg_id: str = params["id"];

    can with [msg_id] entry {
        load();
    }

    async def load {
        message = await get_message(msg_id);
    }

    async def handoff {
        if not teammate.strip() {
            error = "Please enter a teammate username";
            return;
        }
        ok: bool = False;
        ok = await handoff_message(msg_id, teammate.strip());
        if ok {
            success = "Message handed off to " + teammate.strip() + " successfully";
            error = "";
            teammate = "";
            await load();
        } else {
            error = "Failed to hand off message";
        }
    }

    <div>
        {message is None and
            <div>
                <Link to="/" style={{"textDecoration": "none", "color": "#007bff"}}>Back</Link>
                <p style={{"marginTop": "20px", "color": "#666"}}>Message not found</p>
            </div>
        }
        {message is not None and
            <div>
                <Link to="/" style={{"textDecoration": "none", "color": "#007bff", "fontSize": "16px"}}>Back to Inbox</Link>
                <div style={{"marginTop": "20px", "border": "1px solid #ddd", "borderRadius": "8px", "padding": "20px", "backgroundColor": "#f9f9f9"}}>
                    <h2>{message.title if message.title else "Untitled Message"}</h2>
                    <div style={{"display": "flex", "gap": "30px", "marginBottom": "20px"}}>
                        <div>
                            <p style={{"fontSize": "12px", "color": "#666", "margin": "0"}}>Sentiment</p>
                            <p style={{"fontSize": "18px", "fontWeight": "bold", "margin": "5px 0"}}>
                                {message.sentiment == Sentiment.POSITIVE and "Positive" or message.sentiment == Sentiment.NEGATIVE and "Negative" or "Neutral"}
                            </p>
                        </div>
                    </div>
                    {message.key_points and len(message.key_points) > 0 and
                        <div style={{"marginBottom": "20px"}}>
                            <h3>Key Points</h3>
                            <ul style={{"paddingLeft": "20px"}}>
                                {[<li key={p} style={{"marginBottom": "5px"}}>{p}</li> for p in message.key_points]}
                            </ul>
                        </div>
                    }
                    <div style={{"marginBottom": "20px"}}>
                        <h3>Full Message</h3>
                        <div style={{"backgroundColor": "white", "padding": "15px", "borderRadius": "4px", "border": "1px solid #e9ecef", "whiteSpace": "preWrap", "wordBreak": "breakWord"}}>
                            {message.text}
                        </div>
                    </div>
                    {message.handoff_to and
                        <div style={{"padding": "10px", "backgroundColor": "#fff3cd", "borderRadius": "4px", "marginBottom": "20px"}}>
                            <p style={{"margin": "0"}}>Currently handed off to: {message.handoff_to}</p>
                        </div>
                    }
                    <div style={{"backgroundColor": "white", "padding": "15px", "borderRadius": "4px", "border": "1px solid #e9ecef"}}>
                        <h3 style={{"marginTop": "0"}}>Hand off to teammate</h3>
                        <div style={{"display": "flex", "gap": "10px"}}>
                            <input placeholder="Teammate username" value={teammate}
                                onChange={lambda (e: ChangeEvent) { teammate = e.target.value; }}
                                style={{"flex": 1, "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}/>
                            <button onClick={lambda { handoff(); }} style={{"padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px"}}>
                                Hand off
                            </button>
                        </div>
                        {error and <p style={{"color": "red", "marginTop": "10px", "margin": "10px 0 0 0"}}>{error}</p>}
                        {success and <p style={{"color": "green", "marginTop": "10px", "margin": "10px 0 0 0"}}>{success}</p>}
                    </div>
                </div>
            </div>
        }
    </div>
}

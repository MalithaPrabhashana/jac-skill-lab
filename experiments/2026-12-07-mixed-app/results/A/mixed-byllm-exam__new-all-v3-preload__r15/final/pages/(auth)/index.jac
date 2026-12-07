import from "@jac/runtime" { Link, useNavigate }
import from store { Message, add_message, list_messages, handoff_message, Sentiment }
import from analyzer { analyze_message }

def:pub Home -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has analyzing: bool = False;

    can with entry {
        load();
    }

    async def load {
        messages = await list_messages();
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        error = "";
        success = "";
        analyzing = True;

        msg: Message | None = None;
        msg = await add_message(text);
        if msg is None {
            error = "Failed to add message";
            analyzing = False;
            return;
        }

        analysis: MessageAnalysis | None = None;
        analysis = await analyze_message(text);
        if analysis is not None {
            msg.title = analysis.title;
            msg.key_points = analysis.key_points;
            msg.sentiment = analysis.sentiment;
        }

        text = "";
        success = "Message saved and analyzed";
        analyzing = False;
        await load();
    }

    async def handoffMessage(msg_id: str) {
        teammate: str = "";
        teammate_input: str = "";
        if teammate_input.strip() {
            teammate = teammate_input.strip();
            ok: bool = False;
            ok = await handoff_message(msg_id, teammate);
            if ok {
                success = "Message handed off to " + teammate;
                await load();
            } else {
                error = "Failed to hand off message";
            }
        }
    }

    <div>
        <h2>Add a Message</h2>
        <form onSubmit={addMessage} style={{"marginBottom": "30px"}}>
            <textarea placeholder="Paste the customer message here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "100px", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
            <button type="submit" disabled={analyzing} style={{"marginTop": "10px", "padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px"}}>
                {analyzing and "Analyzing..." or "Add and Analyze"}
            </button>
        </form>

        {error and <p style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe0e0", "borderRadius": "4px", "marginBottom": "20px"}}>{error}</p>}
        {success and <p style={{"color": "green", "padding": "10px", "backgroundColor": "#e0ffe0", "borderRadius": "4px", "marginBottom": "20px"}}>{success}</p>}

        <h2>Your Messages ({len(messages)})</h2>
        {len(messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Add one above</p>}
        {len(messages) > 0 and
            <div style={{"display": "grid", "gap": "15px"}}>
                {[
                    <div key={msg.text} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "backgroundColor": "#f9f9f9"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
                            <div style={{"flex": 1}}>
                                <Link to={"/message/" + msg.text} style={{"textDecoration": "none", "color": "#007bff", "fontSize": "16px", "fontWeight": "bold"}}>
                                    {msg.title if msg.title else "Untitled"}
                                </Link>
                                <p style={{"margin": "5px 0", "fontSize": "12px", "color": "#666"}}>
                                    Sentiment: <span style={{"fontWeight": "bold"}}>
                                        {<span>{"Positive"}</span> if msg.sentiment == Sentiment.POSITIVE else <span>{"Negative"}</span> if msg.sentiment == Sentiment.NEGATIVE else <span>{"Neutral"}</span>}
                                    </span>
                                </p>
                                {msg.key_points and len(msg.key_points) > 0 and
                                    <div style={{"marginTop": "8px", "fontSize": "14px"}}>
                                        <strong>Key Points:</strong>
                                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                            {[<li key={p}>{p}</li> for p in msg.key_points]}
                                        </ul>
                                    </div>
                                }
                                {msg.handoff_to and
                                    <p style={{"margin": "8px 0", "fontSize": "12px", "color": "#ff6b6b", "fontStyle": "italic"}}>Handed off to: {msg.handoff_to}</p>
                                }
                            </div>
                            <Link to={"/message/" + msg.text} style={{"marginLeft": "15px", "padding": "8px 12px", "backgroundColor": "#e9ecef", "borderRadius": "4px", "textDecoration": "none", "color": "#495057", "fontSize": "12px"}}>
                                View
                            </Link>
                        </div>
                    </div>
                    for msg in messages
                ]}
            </div>
        }
    </div>
}

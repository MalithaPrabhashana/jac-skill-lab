import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Message, get_message, assign_message, unassign_message, delete_message }

def:pub MessagePage -> JsxPage {
    has message: Message | None = None,
        assign_username: str = "",
        error: str = "",
        success: str = "",
        loading: bool = False;

    params = useParams();
    messageId: str = params["id"];
    nav = useNavigate();

    can with [messageId] entry { load(); }

    async def load {
        message = await get_message(messageId);
        assign_username = "";
        error = "";
        success = "";
    }

    async def assign_msg {
        if not assign_username.strip() {
            error = "Enter a username";
            return;
        }
        loading = True;
        ok: bool = False;
        ok = await assign_message(messageId, assign_username.strip());
        loading = False;
        if not ok {
            error = "Failed to assign message";
            return;
        }
        success = "Message assigned to " + assign_username;
        assign_username = "";
        await load();
    }

    async def unassign_msg {
        loading = True;
        ok: bool = False;
        ok = await unassign_message(messageId);
        loading = False;
        if not ok {
            error = "Failed to unassign message";
            return;
        }
        success = "Message unassigned";
        await load();
    }

    async def delete_msg {
        loading = True;
        ok: bool = False;
        ok = await delete_message(messageId);
        loading = False;
        if not ok {
            error = "Failed to delete message";
            return;
        }
        nav("/");
    }

    <div style={{"paddingBottom": "30px"}}>
        <Link to="/" style={{"display": "inline-block", "marginBottom": "20px", "padding": "8px 12px", "backgroundColor": "#666", "color": "white", "textDecoration": "none", "borderRadius": "4px", "fontSize": "14px"}}>
            ← Back to Inbox
        </Link>

        {<p style={{"color": "#666"}}>Message not found</p> if not message else <div>
            <div style={{"padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "marginBottom": "20px"}}>
                <h1 style={{"margin": "0 0 10px 0"}}>{message.title}</h1>

                <div style={{"marginBottom": "15px"}}>
                    <p style={{"margin": "0 0 10px 0", "color": "#666", "fontSize": "14px"}}>
                        <strong>Sentiment:</strong>
                        {message.sentiment == "positive" and <span style={{"display": "inline-block", "marginLeft": "10px", "padding": "4px 8px", "borderRadius": "4px", "fontWeight": "bold", "backgroundColor": "#ccffcc"}}>POSITIVE</span>}
                        {message.sentiment == "negative" and <span style={{"display": "inline-block", "marginLeft": "10px", "padding": "4px 8px", "borderRadius": "4px", "fontWeight": "bold", "backgroundColor": "#ffcccc"}}>NEGATIVE</span>}
                        {message.sentiment == "neutral" and <span style={{"display": "inline-block", "marginLeft": "10px", "padding": "4px 8px", "borderRadius": "4px", "fontWeight": "bold", "backgroundColor": "#ffffcc"}}>NEUTRAL</span>}
                    </p>
                    <p style={{"margin": "0", "color": "#666", "fontSize": "14px"}}>
                        <strong>Key Points:</strong> {message.key_points}
                    </p>
                </div>

                <div style={{"backgroundColor": "white", "padding": "15px", "borderRadius": "4px", "border": "1px solid #ddd", "marginTop": "15px"}}>
                    <p style={{"margin": "0", "lineHeight": "1.6", "color": "#333", "whiteSpace": "pre-wrap"}}>
                        {message.text}
                    </p>
                </div>
            </div>

            <div style={{"padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "marginBottom": "20px"}}>
                <h2 style={{"marginTop": "0", "marginBottom": "15px"}}>Hand Off to Teammate</h2>
                {message.assigned_to and <p style={{"color": "#0066cc", "marginBottom": "15px"}}>Currently assigned to: <strong>{message.assigned_to}</strong></p>}

                {error and <p style={{"color": "#cc0000", "marginBottom": "15px", "padding": "10px", "backgroundColor": "#ffcccc", "borderRadius": "4px"}}>{error}</p>}
                {success and <p style={{"color": "#00aa00", "marginBottom": "15px", "padding": "10px", "backgroundColor": "#ccffcc", "borderRadius": "4px"}}>{success}</p>}

                <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                    <input
                        placeholder="Teammate username"
                        value={assign_username}
                        disabled={loading}
                        onChange={lambda (e: ChangeEvent) { assign_username = e.target.value; }}
                        style={{"flex": "1", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "14px", "boxSizing": "border-box"}}
                    />
                    <button
                        onClick={lambda { assign_msg(); }}
                        disabled={loading}
                        style={{"padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "bold"}}
                    >
                        {loading and "Assigning..."} {not loading and "Assign"}
                    </button>
                </div>

                {message.assigned_to and <button
                    onClick={lambda { unassign_msg(); }}
                    disabled={loading}
                    style={{"padding": "8px 16px", "backgroundColor": "#ff9900", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "marginRight": "10px"}}
                >
                    {loading and "Unassigning..."} {not loading and "Unassign"}
                </button>}

                <button
                    onClick={lambda { delete_msg(); }}
                    disabled={loading}
                    style={{"padding": "8px 16px", "backgroundColor": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
                >
                    {loading and "Deleting..."} {not loading and "Delete"}
                </button>
            </div>
        </div>}
    </div>
}

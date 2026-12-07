import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Message, get_message, share_message, remove_message }

def:pub MessageDetail -> JsxPage {
    has message: Message | None = None,
        teammate_username: str = "",
        share_error: str = "",
        share_success: str = "",
        sharing: bool = False;

    params = useParams();
    messageId: str = params["id"];
    nav = useNavigate();

    async def load {
        message = await get_message(messageId);
    }

    async def share_msg {
        if not teammate_username.strip() { return; }
        sharing = True;
        result: Message | None = await share_message(messageId, teammate_username);
        sharing = False;

        if result is not None {
            share_success = "Message shared with @" + teammate_username;
            teammate_username = "";
        } else {
            share_error = "Failed to share message";
        }
    }

    async def delete_msg {
        ok: bool = await remove_message(messageId);
        if ok { nav("/"); }
    }

    <div>
        <Link to="/" style={dict(color="#0066cc", textDecoration="none")}>Back to inbox</Link>

        {message is None and <p>Loading...</p>}

        {message is not None and <div>
            <h1 style={dict(marginTop="20px")}>{message.title}</h1>

            <div style={dict(padding="15px", backgroundColor="#f5f5f5", borderRadius="8px", marginBottom="20px")}>
                <p style={dict(whiteSpace="pre-wrap", fontFamily="monospace", fontSize="14px", margin="0")}>
                    {message.text}
                </p>
            </div>

            <div style={dict(marginBottom="20px")}>
                <h3>Key Points:</h3>
                <ul style={dict(paddingLeft="20px")}>
                    {[<li key={p}>{p}</li> for p in message.key_points]}
                </ul>

                <p style={dict(marginTop="15px")}>
                    <strong>Sentiment: </strong>
                    <span style={dict(padding="4px 8px", borderRadius="4px", fontWeight="bold",
                        backgroundColor={message.sentiment == "POSITIVE" and "#d4edda" or message.sentiment == "NEGATIVE" and "#f8d7da" or "#e2e3e5"},
                        color={message.sentiment == "POSITIVE" and "#155724" or message.sentiment == "NEGATIVE" and "#721c24" or "#383d41"}
                    )}>
                        {message.sentiment}
                    </span>
                </p>
            </div>

            {message.shared_from and <div style={dict(padding="10px", backgroundColor="#e7f3ff", borderRadius="4px", marginBottom="20px")}>
                <p style={dict(marginTop="0")}>Shared with you by: <strong>{message.shared_from}</strong></p>
            </div>}

            <div style={dict(padding="20px", border="1px solid #ddd", borderRadius="8px", marginBottom="20px", backgroundColor="#fafafa")}>
                <h3 style={dict(marginTop="0")}>Share with Teammate</h3>
                <div style={dict(display="flex", gap="10px", marginBottom="10px")}>
                    <input
                        type="text"
                        placeholder="Enter teammate username"
                        value={teammate_username}
                        onChange={lambda (e: ChangeEvent) { teammate_username = e.target.value; }}
                        style={dict(flex="1", padding="10px", borderRadius="4px", border="1px solid #ddd")}
                    />
                    <button
                        onClick={lambda { share_msg(); }}
                        disabled={sharing}
                        style={dict(padding="10px 20px", cursor={sharing and "not-allowed" or "pointer"})}
                    >
                        {sharing and "Sharing..." or "Share"}
                    </button>
                </div>
                {share_error and <p style={dict(color="red", marginBottom="10px")}>{share_error}</p>}
                {share_success and <p style={dict(color="green", marginBottom="10px")}>{share_success}</p>}
            </div>

            <button
                onClick={lambda { delete_msg(); }}
                style={dict(padding="10px 20px", backgroundColor="#dc3545", color="white", border="none", borderRadius="4px", cursor="pointer")}
            >
                Delete Message
            </button>
        </div>}
    </div>
}

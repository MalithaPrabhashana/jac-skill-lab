import from "@jac/runtime" { Link, useNavigate }
import from store { Message, Analysis, Sentiment, add_message, list_my_messages, remove_message, share_message, analyze }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        newText: str = "",
        shareUsername: dict[str, str] = {},
        analyzing: dict[str, bool] = {},
        error: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_my_messages();
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not newText.strip() {
            error = "Message cannot be empty";
            return;
        }

        msg: Message | None = None;
        msg = await add_message(newText);
        if msg is None {
            error = "Failed to add message";
            return;
        }

        msg_id: str = jid(msg);
        analyzing[msg_id] = True;

        analysis: Analysis | None = None;
        analysis = await analyze(newText);

        if analysis is not None {
            msg.title = analysis.title;
            msg.key_points = analysis.key_points;
            msg.sentiment = analysis.sentiment;
        }

        analyzing[msg_id] = False;
        newText = "";
        error = "";
        await load();
    }

    async def deleteMessage(msg_id: str) {
        ok: bool = False;
        ok = await remove_message(msg_id);
        if ok {
            await load();
        }
    }

    async def shareMsg(msg_id: str) {
        username: str = shareUsername[msg_id];
        if not username.strip() {
            error = "Username cannot be empty";
            return;
        }

        ok: bool = False;
        ok = await share_message(msg_id, username);
        if ok {
            shareUsername[msg_id] = "";
            await load();
        }
    }

    def sentiment_emoji(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "😊"; }
        if s == Sentiment.NEGATIVE { return "😞"; }
        return "😐";
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "2rem" }}>
        <div style={{ marginBottom: "2rem" }}>
            <h2 style={{ color: "#2c3e50", marginBottom: "1rem" }}>Add New Message</h2>
            <form onSubmit={addMessage} style={{
                backgroundColor: "white",
                padding: "1.5rem",
                borderRadius: "8px",
                boxShadow: "0 2px 4px rgba(0,0,0,0.1)"
            }}>
                <textarea
                    placeholder="Paste customer message here..."
                    value={newText}
                    onChange={lambda (e: ChangeEvent) { newText = e.target.value; }}
                    style={{
                        width: "100%",
                        minHeight: "120px",
                        padding: "0.75rem",
                        border: "1px solid #bdc3c7",
                        borderRadius: "4px",
                        fontFamily: "inherit",
                        boxSizing: "border-box",
                        marginBottom: "1rem"
                    }}
                />
                <button
                    type="submit"
                    style={{
                        backgroundColor: "#3498db",
                        color: "white",
                        border: "none",
                        padding: "0.75rem 1.5rem",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontWeight: "bold"
                    }}
                >
                    Add Message
                </button>
                {error and <p style={{ color: "#e74c3c", marginTop: "1rem" }}>❌ {error}</p>}
            </form>
        </div>

        <div>
            <h2 style={{ color: "#2c3e50", marginBottom: "1rem" }}>My Messages ({len(messages)})</h2>
            {len(messages) == 0 and <p style={{ color: "#7f8c8d" }}>No messages yet. Add one above!</p>}

            {[
                <MessageCard
                    key={jid(msg)}
                    message={msg}
                    isAnalyzing={analyzing[jid(msg)] or False}
                    shareUsername={shareUsername[jid(msg)] or ""}
                    onDelete={lambda { deleteMessage(jid(msg)); }}
                    onShare={lambda { shareMsg(jid(msg)); }}
                    onShareUsernameChange={lambda (u: str) { shareUsername[jid(msg)] = u; }}
                    sentimentEmoji={sentiment_emoji}
                />
                for msg in messages
            ]}
        </div>
    </div>
}

def:priv MessageCard(
    message: Message,
    isAnalyzing: bool,
    shareUsername: str,
    onDelete: Callable[[], None],
    onShare: Callable[[], None],
    onShareUsernameChange: Callable[[str], None],
    sentimentEmoji: Callable[[Sentiment], str]
) -> JsxElement {
    <div style={{
        backgroundColor: "white",
        padding: "1.5rem",
        borderRadius: "8px",
        marginBottom: "1rem",
        boxShadow: "0 2px 4px rgba(0,0,0,0.1)",
        borderLeft: "4px solid #3498db"
    }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "1rem" }}>
            <div style={{ flex: 1 }}>
                {isAnalyzing and <h3 style={{ color: "#2c3e50", margin: "0 0 0.5rem 0" }}>🔄 Analyzing...</h3>}
                {not isAnalyzing and <h3 style={{ color: "#2c3e50", margin: "0 0 0.5rem 0" }}>{message.title if message.title else "Untitled"}</h3>}
                {<p style={{ margin: "0", fontSize: "0.9rem", color: "#7f8c8d" }}>
                    {sentimentEmoji(message.sentiment)} {message.sentiment}
                </p> if message.sentiment else ""}
            </div>
            <button
                onClick={onDelete}
                style={{
                    backgroundColor: "#e74c3c",
                    color: "white",
                    border: "none",
                    padding: "0.5rem 1rem",
                    borderRadius: "4px",
                    cursor: "pointer"
                }}
            >
                Delete
            </button>
        </div>

        <div style={{ backgroundColor: "#ecf0f1", padding: "1rem", borderRadius: "4px", marginBottom: "1rem" }}>
            <p style={{ margin: "0", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>
                {message.text}
            </p>
        </div>

        {len(message.key_points) > 0 and <div style={{ marginBottom: "1rem" }}>
            <strong style={{ color: "#2c3e50" }}>Key Points:</strong>
            <ul style={{ marginTop: "0.5rem", paddingLeft: "1.5rem" }}>
                {[
                    <li style={{ marginBottom: "0.25rem", color: "#34495e" }}>
                        {point}
                    </li>
                    for point in message.key_points
                ]}
            </ul>
        </div>}

        <div style={{
            display: "flex",
            gap: "0.5rem",
            alignItems: "center",
            paddingTop: "1rem",
            borderTop: "1px solid #bdc3c7"
        }}>
            <input
                placeholder="Share with username"
                value={shareUsername}
                onChange={lambda (e: ChangeEvent) { onShareUsernameChange(e.target.value); }}
                style={{
                    flex: 1,
                    padding: "0.5rem",
                    border: "1px solid #bdc3c7",
                    borderRadius: "4px"
                }}
            />
            <button
                onClick={onShare}
                style={{
                    backgroundColor: "#27ae60",
                    color: "white",
                    border: "none",
                    padding: "0.5rem 1rem",
                    borderRadius: "4px",
                    cursor: "pointer"
                }}
            >
                Share
            </button>
        </div>

        {len(message.shared_with) > 0 and <p style={{
            marginTop: "0.75rem",
            fontSize: "0.9rem",
            color: "#27ae60"
        }}>
            ✓ Shared with: {" ".join(message.shared_with)}
        </p>}
    </div>
}

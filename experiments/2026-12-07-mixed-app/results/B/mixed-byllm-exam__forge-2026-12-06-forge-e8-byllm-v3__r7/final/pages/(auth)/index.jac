import from "@jac/runtime" { useLocation }
import from store { add_message, list_messages, remove_message, handoff_message, Message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has message_text: str = "";
    has error: str = "";
    has success: str = "";
    has handoff_id: str = "";
    has handoff_username: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        messages = await list_messages();
        handoff_id = "";
        handoff_username = "";
        success = "";
    }

    async def add_msg(e: FormEvent) {
        e.preventDefault();
        if not message_text.strip() {
            error = "Please paste a message";
            return;
        }
        made: Message | None = None;
        made = await add_message(message_text);
        if made is None {
            error = "Failed to save message";
            return;
        }
        error = "";
        message_text = "";
        await load();
    }

    async def delete_msg(id: str) {
        ok: bool = False;
        ok = await remove_message(id);
        if ok {
            await load();
        }
    }

    async def share_msg(msg_id: str) {
        if not handoff_username.strip() {
            error = "Enter a teammate's username";
            return;
        }
        ok: bool = False;
        ok = await handoff_message(msg_id, handoff_username.strip());
        if ok {
            success = f"Message shared with {handoff_username}";
            handoff_username = "";
            await load();
        } else {
            error = "Failed to share message";
        }
    }

    def sentiment_icon(sentiment: str) -> str {
        if sentiment == "positive" { return "😊"; }
        if sentiment == "negative" { return "😞"; }
        return "😐";
    }

    <div>
        <h2>📥 Your Messages</h2>

        <form onSubmit={add_msg} style={{ marginBottom: "30px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "5px" }}>
            <textarea placeholder="Paste customer message here..." value={message_text}
                onChange={lambda (e: ChangeEvent) { message_text = e.target.value; }}
                style={{ width: "100%", minHeight: "100px", padding: "8px", fontFamily: "monospace", boxSizing: "border-box" }}/>
            <button type="submit" style={{ marginTop: "10px", padding: "10px 20px", cursor: "pointer" }}>Save & Analyze</button>
        </form>

        {error and <p style={{ color: "red", marginBottom: "15px" }}>{error}</p>}
        {success and <p style={{ color: "green", marginBottom: "15px" }}>{success}</p>}

        {len(messages) > 0 and <div style={{ display: "flex", flexDirection: "column", gap: "15px" }}>
            {[
                <div key={jid(m)} style={{ padding: "15px", border: "1px solid #ddd", borderRadius: "5px", backgroundColor: "#fafafa" }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "10px" }}>
                        <div>
                            <h3 style={{ margin: "0 0 5px 0" }}>
                                {sentiment_icon(m.sentiment)} {m.title}
                            </h3>
                            <p style={{ margin: "0", fontSize: "0.85em", color: "#666" }}>
                                Sentiment: {m.sentiment}
                            </p>
                        </div>
                        <button onClick={lambda { delete_msg(jid(m)); }} style={{ padding: "5px 10px", cursor: "pointer", backgroundColor: "#ffcccc", border: "none", borderRadius: "3px" }}>Delete</button>
                    </div>

                    <div style={{ marginBottom: "10px" }}>
                        <p style={{ margin: "5px 0", fontStyle: "italic", color: "#555" }}>{m.text}</p>
                    </div>

                    <div style={{ marginBottom: "10px", paddingLeft: "15px" }}>
                        <p style={{ margin: "5px 0", fontWeight: "bold", fontSize: "0.9em" }}>Key Points:</p>
                        <ul style={{ margin: "5px 0", paddingLeft: "20px" }}>
                            {[
                                <li style={{ margin: "2px 0", fontSize: "0.9em" }}>
                                    {point}
                                </li>
                                for point in m.key_points
                            ]}
                        </ul>
                    </div>

                    <div style={{ display: "flex", gap: "10px", alignItems: "center" }}>
                        <input placeholder="Teammate username"
                            value={handoff_username if handoff_id == jid(m) else ""}
                            onChange={lambda (e: ChangeEvent) {
                                if handoff_id == jid(m) { handoff_username = e.target.value; }
                            }}
                            onFocus={lambda { handoff_id = jid(m); }}
                            style={{ padding: "6px", flex: "1", fontSize: "0.9em" }}/>
                        <button onClick={lambda { share_msg(jid(m)); }} style={{ padding: "6px 12px", cursor: "pointer", backgroundColor: "#ccecff", border: "none", borderRadius: "3px" }}>Hand off</button>
                    </div>

                    {len(m.shared_with) > 0 and <p style={{ margin: "8px 0 0 0", fontSize: "0.85em", color: "#666" }}>
                        Shared with: {", ".join(m.shared_with)}
                    </p>}
                </div>
                for m in messages
            ]}
        </div>}

        {len(messages) == 0 and <p style={{ color: "#999", textAlign: "center", padding: "40px 0" }}>No messages yet. Paste one to get started.</p>}
    </div>
}

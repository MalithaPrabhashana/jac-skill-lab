import from "@jac/runtime" { Link }
import from store { Message, add_message, list_messages, get_assigned_messages }
import from pages.login { current_username }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has assigned: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with [current_username] entry {
        load();
    }

    async def load {
        if current_username {
            messages = await list_messages(current_username);
            assigned = await get_assigned_messages(current_username);
        }
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(current_username, text);
        loading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }
        text = "";
        await load();
    }

    <div>
        <h2>Add Message</h2>
        <form onSubmit={addMessage} style={dict(marginBottom="30px")}>
            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Paste customer message here..."
                style={dict(width="100%", minHeight="100px", padding="10px", boxSizing="border-box")}/>
            <button type="submit" disabled={loading}
                style={dict(marginTop="10px", padding="10px 20px")}>
                {loading and "Analyzing..." or "Add Message"}
            </button>
        </form>
        {error and <p style={dict(color="red")}>{error}</p>}

        <h2>Your Messages</h2>
        {len(messages) == 0 and <p>No messages yet.</p>}
        {len(messages) > 0 and <div>
            {[
                <div key={jid(m)} style={dict(border="1px solid #ddd", padding="15px", margin="10px 0", borderRadius="8px")}>
                    <div style={dict(marginBottom="10px")}>
                        <Link to={"/messages/" + jid(m)} style={dict(textDecoration="none", color="blue", cursor="pointer", fontSize="16px", fontWeight="bold")}>{m.title}</Link>
                    </div>
                    <p style={dict(margin="5px 0", fontSize="14px")}><strong>Tone:</strong> {m.tone}</p>
                    <p style={dict(margin="5px 0", fontSize="14px")}><strong>Key points:</strong></p>
                    <ul style={dict(margin="5px 0 0 20px", fontSize="14px")}>
                        {[
                            <li>{bullet}</li>
                            for bullet in m.bullets
                        ]}
                    </ul>
                </div>
                for m in messages
            ]}
        </div>}

        {len(assigned) > 0 and <div style={dict(marginTop="40px")}>
            <h2>Messages Assigned to You</h2>
            {[
                <div key={jid(m)} style={dict(border="2px solid #333", padding="15px", margin="10px 0", borderRadius="8px", backgroundColor="#f5f5f5")}>
                    <div style={dict(marginBottom="10px")}>
                        <Link to={"/messages/" + jid(m)} style={dict(textDecoration="none", color="blue", cursor="pointer", fontSize="16px", fontWeight="bold")}>{m.title}</Link>
                    </div>
                    <p style={dict(margin="5px 0", fontSize="14px")}><strong>From:</strong> {m.owner}</p>
                    <p style={dict(margin="5px 0", fontSize="14px")}><strong>Tone:</strong> {m.tone}</p>
                </div>
                for m in assigned
            ]}
        </div>}
    </div>
}

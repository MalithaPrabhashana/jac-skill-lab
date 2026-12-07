import from "@jac/runtime" { Link }
import from store { Message, add_message, list_messages }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        message_text: str = "",
        delegate_username: str = "",
        delegate_msg_id: str = "",
        error: str = "",
        success: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def add_new_message(e: FormEvent) {
        e.preventDefault();
        if not message_text.strip() {
            error = "Please enter a message";
            return;
        }

        success = "";
        error = "";
        result: Message | None = None;
        result = await add_message(message_text);
        if result is None {
            error = "Failed to add message";
            return;
        }

        success = "Message added!";
        message_text = "";
        delegate_msg_id = "";
        delegate_username = "";
        await load();
    }

    async def handle_delegate(msg_id: str) {
        if not delegate_username.strip() {
            error = "Please enter a teammate username";
            return;
        }
        success = f"Message delegated to {delegate_username}";
        delegate_username = "";
        delegate_msg_id = "";
        error = "";
    }

    <div style={{"padding": "1rem"}}>
        <h1>📬 Customer Messages</h1>

        <form onSubmit={add_new_message} style={{"marginBottom": "2rem", "padding": "1rem", "background": "#f9f9f9", "borderRadius": "8px", "border": "1px solid #ddd"}}>
            <h2>Paste Customer Message</h2>
            <textarea
                placeholder="Paste the customer message here..."
                value={message_text}
                onChange={lambda (e: ChangeEvent) { message_text = e.target.value; }}
                style={{"width": "100%", "minHeight": "120px", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px", "marginBottom": "1rem"}}
            />
            <button type="submit" style={{"padding": "0.75rem 1.5rem", "background": "#4caf50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Save & Analyze
            </button>
        </form>

        {error and <p style={{"color": "#d32f2f", "padding": "1rem", "background": "#ffebee", "borderRadius": "4px", "marginBottom": "1rem"}}>{error}</p>}
        {success and <p style={{"color": "#388e3c", "padding": "1rem", "background": "#e8f5e9", "borderRadius": "4px", "marginBottom": "1rem"}}>{success}</p>}

        <h2>Your Messages</h2>
        {len(messages) == 0 and <p>No messages yet. Paste one above!</p>}

        {[render_message(m) for m in messages]}
    </div>
}

def render_message(m: Message) -> JsxElement {
    bgcolor = m.sentiment == "positive" and "#c8e6c9" or m.sentiment == "negative" and "#ffcdd2" or "#e0e0e0";

    <div style={{"marginBottom": "1rem", "padding": "1rem", "border": "1px solid #ddd", "borderRadius": "8px", "background": "white"}}>
        <h3>{m.title}</h3>
        <div style={{"marginBottom": "0.75rem"}}>
            <strong>Sentiment: </strong>
            <span style={{"padding": "0.25rem 0.75rem", "borderRadius": "4px", "background": bgcolor}}>
                {m.sentiment}
            </span>
        </div>
        {len(m.key_points) > 0 and <div>
            <strong>Key Points:</strong>
            <ul>
                {[<li>{pt}</li> for pt in m.key_points]}
            </ul>
        </div>}
        <details>
            <summary>View full message</summary>
            <p>{m.text}</p>
        </details>
    </div>
}

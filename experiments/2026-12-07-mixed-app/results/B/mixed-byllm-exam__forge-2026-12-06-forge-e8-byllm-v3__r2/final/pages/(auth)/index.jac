import from "@jac/runtime" { Link }
import from store { Message, add_message, list_messages, remove_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has isLoading: bool = False;

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste a message";
            return;
        }
        isLoading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(text);
        isLoading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }
        text = "";
        await load();
    }

    async def deleteMessage(msg_id: str) {
        await remove_message(msg_id);
        await load();
    }

    buttonText: str = "Add to Inbox";
    if isLoading { buttonText = "Analyzing..."; }

    <div>
        <h1>Customer Messages</h1>

        <form onSubmit={addMessage}>
            <h3>Paste customer message:</h3>
            <textarea
                placeholder="Paste the customer message here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; error = ""; }}
            />
            {error and <p>{error}</p>}
            <button type="submit" disabled={isLoading}>
                {buttonText}
            </button>
        </form>

        <h2>Messages</h2>
        <ul>
            {[
                <li key={jid(m)}>
                    <strong>{m.title}</strong>
                    <span>[{m.sentiment}]</span>
                    <ul>
                        {[<li key={idx}>{kp}</li> for idx in range(len(m.key_points)) for kp in [m.key_points[idx]]]}
                    </ul>
                    <div>
                        {m.text if len(m.text) <= 100 else m.text[:100] + "..."}
                    </div>
                    <div>
                        <Link to={"/message/" + jid(m)}>View</Link>
                        <button onClick={lambda { deleteMessage(jid(m)); }}>Delete</button>
                    </div>
                </li>
                for m in messages
            ]}
        </ul>
        {not messages and <p>No messages yet. Paste one above to get started.</p>}
    </div>
}

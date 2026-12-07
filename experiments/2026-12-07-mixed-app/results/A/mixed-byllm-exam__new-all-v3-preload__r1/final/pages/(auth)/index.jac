import from "@jac/runtime" { Link }
import from store { Message, save_message, list_my_messages }

def:pub HomePage -> JsxPage {
    has messages: list[Message] = [],
        text: str = "",
        error: str = "",
        saving: bool = False,
        username: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_my_messages(username);
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() { return; }

        saving = True;
        error = "";

        result: Message | None = None;
        result = await save_message(text, username);

        if result is None {
            error = "Failed to save message";
            saving = False;
            return;
        }

        text = "";
        saving = False;
        await load();
    }

    getSentimentColor = lambda (sentiment: str) -> str {
        if sentiment == "positive" { return "#4caf50"; }
        if sentiment == "negative" { return "#f44336"; }
        return "#ff9800";
    };

    return <div class="home-page">
        <div class="add-message-section">
            <h2>Add Customer Message</h2>
            <form onSubmit={addMessage}>
                <textarea
                    placeholder="Paste customer message here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    rows={5}
                    disabled={saving}
                />
                <button type="submit" disabled={saving or not text.strip()}>
                    {saving if "Analyzing..." else "Save & Analyze"}
                </button>
            </form>
            {error and <p class="error">{error}</p>}
        </div>

        <div class="messages-section">
            <h2>Your Messages</h2>
            {len(messages) == 0 and <p class="empty-state">No messages yet. Add one to get started!</p>}

            <div class="messages-list">
                {[
                    <div key={jid(m)} class="message-card">
                        <div class="message-header">
                            <h3>{m.title}</h3>
                            <span
                                class="sentiment-badge"
                                style={{"backgroundColor": getSentimentColor(m.sentiment)}}
                            >
                                {m.sentiment}
                            </span>
                        </div>

                        <div class="message-body">
                            <p class="original-text"><strong>Message:</strong> {m.text}</p>

                            <div class="key-points">
                                <strong>Key Points:</strong>
                                <ul>
                                    {[<li key={str(i)}>{m.key_points[i]}</li> for i in range(len(m.key_points))]}
                                </ul>
                            </div>
                        </div>

                        <div class="message-meta">
                            <span class="owner">From: {m.owner}</span>
                            {m.assigned_to and <span class="assigned-to">Assigned to: {m.assigned_to}</span>}
                        </div>

                        <div class="message-actions">
                            <Link to={f"/messages/{jid(m)}"} class="link-btn">View Details</Link>
                        </div>
                    </div>
                    for m in messages
                ]}
            </div>
        </div>

        <style>{"""
            .home-page { max-width: 900px; margin: 0 auto; }
            .add-message-section { background: white; padding: 2rem; border-radius: 8px; margin-bottom: 2rem; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .add-message-section h2 { margin-top: 0; }
            .add-message-section textarea { width: 100%; padding: 0.75rem; border: 1px solid #ddd; border-radius: 4px; font-family: inherit; font-size: 1rem; resize: vertical; }
            .add-message-section textarea:disabled { background: #f5f5f5; }
            .add-message-section button { margin-top: 1rem; padding: 0.75rem 1.5rem; background: #667eea; color: white; border: none; border-radius: 4px; cursor: pointer; font-weight: 500; }
            .add-message-section button:hover:not(:disabled) { background: #5568d3; }
            .add-message-section button:disabled { opacity: 0.6; cursor: not-allowed; }
            .error { color: #f44336; margin-top: 1rem; }

            .messages-section { }
            .messages-section h2 { margin-top: 0; }
            .empty-state { color: #999; text-align: center; padding: 2rem; }

            .messages-list { display: grid; gap: 1rem; }
            .message-card { background: white; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 4px rgba(0,0,0,0.1); transition: box-shadow 0.2s; }
            .message-card:hover { box-shadow: 0 4px 12px rgba(0,0,0,0.15); }

            .message-header { display: flex; justify-content: space-between; align-items: start; padding: 1.5rem 1.5rem 0 1.5rem; }
            .message-header h3 { margin: 0; font-size: 1.1rem; color: #333; }
            .sentiment-badge { display: inline-block; padding: 0.25rem 0.75rem; color: white; border-radius: 20px; font-size: 0.85rem; font-weight: 500; }

            .message-body { padding: 1rem 1.5rem; }
            .original-text { margin: 0 0 1rem 0; color: #555; font-size: 0.95rem; line-height: 1.5; }
            .key-points { margin: 0; }
            .key-points strong { display: block; margin-bottom: 0.5rem; }
            .key-points ul { margin: 0.5rem 0 0 1.5rem; padding: 0; }
            .key-points li { margin: 0.25rem 0; color: #666; }

            .message-meta { display: flex; gap: 1rem; padding: 1rem 1.5rem; background: #f9f9f9; border-top: 1px solid #eee; font-size: 0.9rem; color: #666; }
            .owner { font-weight: 500; }
            .assigned-to { color: #667eea; }

            .message-actions { padding: 0 1.5rem 1.5rem 1.5rem; }
            .link-btn { display: inline-block; padding: 0.5rem 1rem; background: #667eea; color: white; text-decoration: none; border-radius: 4px; font-size: 0.9rem; }
            .link-btn:hover { background: #5568d3; }
        """}</style>
    </div>;
}

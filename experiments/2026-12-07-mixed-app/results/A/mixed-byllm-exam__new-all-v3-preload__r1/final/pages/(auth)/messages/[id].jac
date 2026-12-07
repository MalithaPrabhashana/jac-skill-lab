import from "@jac/runtime" { Link, useParams }
import from store { Message, get_message, assign_message }

def:pub MessagePage -> JsxPage {
    has message: Message | None = None,
        assignTo: str = "",
        error: str = "",
        success: str = "",
        submitting: bool = False,
        username: str = "";

    params = useParams();
    messageId: str = params["id"];

    can with [messageId] entry { load(); }

    async def load {
        message = await get_message(messageId, username);
    }

    async def handleAssign(e: FormEvent) {
        e.preventDefault();
        if not assignTo.strip() { return; }

        submitting = True;
        error = "";
        success = "";

        result: bool = False;
        result = await assign_message(messageId, assignTo.strip(), username);

        if not result {
            error = "Failed to assign message";
            submitting = False;
            return;
        }

        success = f"Message assigned to {assignTo}";
        assignTo = "";
        submitting = False;
        await load();
    }

    getSentimentColor = lambda (sentiment: str) -> str {
        if sentiment == "positive" { return "#4caf50"; }
        if sentiment == "negative" { return "#f44336"; }
        return "#ff9800";
    };

    if message is None {
        return <div class="message-page">
            <Link to="/">← Back to Messages</Link>
            <p class="loading">Message not found or you don't have access.</p>
        </div>;
    }

    return <div class="message-page">
        <Link to="/" class="back-link">← Back to Messages</Link>

        <div class="message-detail">
            <div class="detail-header">
                <h1>{message.title}</h1>
                <span
                    class="sentiment-badge"
                    style={{"backgroundColor": getSentimentColor(message.sentiment)}}
                >
                    {message.sentiment}
                </span>
            </div>

            <div class="detail-meta">
                <div class="meta-item">
                    <strong>From:</strong> {message.owner}
                </div>
                {message.assigned_to and <div class="meta-item">
                    <strong>Assigned to:</strong> {message.assigned_to}
                </div>}
            </div>

            <div class="detail-section">
                <h2>Customer Message</h2>
                <div class="message-text">
                    {message.text}
                </div>
            </div>

            <div class="detail-section">
                <h2>Key Points</h2>
                <ul class="key-points-list">
                    {[<li key={str(i)}>{message.key_points[i]}</li> for i in range(len(message.key_points))]}
                </ul>
            </div>

            {message.owner == username and <div class="detail-section assign-section">
                <h2>Assign to Teammate</h2>
                <form onSubmit={handleAssign}>
                    <div class="form-group">
                        <input
                            type="text"
                            placeholder="Enter teammate username"
                            value={assignTo}
                            onChange={lambda (e: ChangeEvent) { assignTo = e.target.value; }}
                            disabled={submitting}
                        />
                    </div>
                    <button type="submit" disabled={submitting or not assignTo.strip()}>
                        {submitting if "Assigning..." else "Assign Message"}
                    </button>
                </form>
                {error and <p class="error">{error}</p>}
                {success and <p class="success">{success}</p>}
            </div>}
        </div>

        <style>{"""
            .message-page { max-width: 800px; margin: 0 auto; }
            .back-link { display: inline-block; margin-bottom: 1.5rem; color: #667eea; text-decoration: none; font-weight: 500; }
            .back-link:hover { text-decoration: underline; }

            .message-detail { background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }

            .detail-header { display: flex; align-items: start; justify-content: space-between; gap: 1rem; margin-bottom: 1.5rem; }
            .detail-header h1 { margin: 0; flex: 1; }
            .sentiment-badge { display: inline-block; padding: 0.5rem 1rem; color: white; border-radius: 20px; font-weight: 500; white-space: nowrap; }

            .detail-meta { display: flex; flex-direction: column; gap: 0.5rem; padding: 1rem; background: #f9f9f9; border-radius: 4px; margin-bottom: 1.5rem; }
            .meta-item { font-size: 0.95rem; color: #666; }
            .meta-item strong { color: #333; }

            .detail-section { margin-bottom: 2rem; }
            .detail-section h2 { margin-top: 0; font-size: 1.1rem; color: #333; }

            .message-text { background: #f9f9f9; padding: 1rem; border-radius: 4px; line-height: 1.6; color: #555; white-space: pre-wrap; word-wrap: break-word; }

            .key-points-list { margin: 0; padding-left: 1.5rem; }
            .key-points-list li { margin: 0.5rem 0; color: #666; }

            .assign-section { background: #f0f7ff; padding: 1.5rem; border-radius: 4px; border-left: 4px solid #667eea; }
            .form-group { margin-bottom: 1rem; }
            .form-group input { width: 100%; padding: 0.75rem; border: 1px solid #ddd; border-radius: 4px; font-size: 1rem; }
            .form-group input:disabled { background: #f5f5f5; }
            .assign-section button { padding: 0.75rem 1.5rem; background: #667eea; color: white; border: none; border-radius: 4px; cursor: pointer; font-weight: 500; }
            .assign-section button:hover:not(:disabled) { background: #5568d3; }
            .assign-section button:disabled { opacity: 0.6; cursor: not-allowed; }

            .error { color: #f44336; margin-top: 1rem; }
            .success { color: #4caf50; margin-top: 1rem; }
            .loading { color: #999; }
        """}</style>
    </div>;
}

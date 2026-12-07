import from "@jac/runtime" { useNavigate }
import from store { Message, add_message, ListMessages, share_message, remove_message, Sentiment }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has sender: str = "";
    has error: str = "";
    has success: str = "";
    has shareMessageId: str = "";
    has shareUsername: str = "";
    has isLoading: bool = False;

    can with entry { load(); }

    async def load {
        res = root spawn ListMessages();
        messages = res.reports;
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        isLoading = True;
        error = "";
        success = "";

        made: Message | None = None;
        made = await add_message(text.strip(), sender.strip() if sender.strip() else None);

        isLoading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }

        success = "Message added!";
        text = "";
        sender = "";
        await load();
    }

    async def shareMessage(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            error = "Username cannot be empty";
            return;
        }

        ok: bool = False;
        ok = await share_message(shareMessageId, shareUsername.strip());

        if not ok {
            error = "Failed to share message";
            return;
        }

        success = "Message shared with " + shareUsername + "!";
        shareUsername = "";
        shareMessageId = "";
        await load();
    }

    async def deleteMsg(id: str) {
        ok: bool = False;
        ok = await remove_message(id);
        if ok {
            await load();
        }
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#4CAF50"; }
        elif s == Sentiment.NEGATIVE { return "#f44336"; }
        else { return "#FF9800"; }
    }

    def sentiment_label(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "Positive"; }
        elif s == Sentiment.NEGATIVE { return "Negative"; }
        else { return "Neutral"; }
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto"}}>
        <section style={{"marginBottom": "2rem", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
            <h2>Add Message</h2>
            <form onSubmit={addMessage} style={{"display": "flex", "flexDirection": "column", "gap": "0.5rem"}}>
                <textarea
                    placeholder="Paste customer message here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "100px", "padding": "0.5rem", "fontFamily": "monospace"}}
                    disabled={isLoading}
                />
                <input
                    type="text"
                    placeholder="Sender name (optional)"
                    value={sender}
                    onChange={lambda (e: ChangeEvent) { sender = e.target.value; }}
                    style={{"padding": "0.5rem"}}
                    disabled={isLoading}
                />
                <button type="submit" disabled={isLoading}>
                    {"Analyzing..." if isLoading else "Add Message"}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "0.5rem"}}>{error}</p>}
            {success and <p style={{"color": "green", "marginTop": "0.5rem"}}>{success}</p>}
        </section>

        <section>
            <h2>Messages ({len(messages)})</h2>
            {len(messages) == 0 and <p style={{"color": "#999"}}>No messages yet. Add one to get started!</p>}
            <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                {[
                    <div key={jid(m)} style={{"padding": "1rem", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "#fff"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
                            <h3 style={{"margin": "0"}}>{m.title or "Untitled"}</h3>
                            <span style={{"backgroundColor": sentiment_color(m.sentiment), "color": "white", "padding": "0.25rem 0.5rem", "borderRadius": "4px", "fontSize": "0.85rem"}}>
                                {sentiment_label(m.sentiment)}
                            </span>
                        </div>
                        {m.sender and <p style={{"color": "#666", "marginBottom": "0.5rem"}}>From: {m.sender}</p>}
                        <div style={{"backgroundColor": "#f5f5f5", "padding": "0.5rem", "marginBottom": "0.5rem", "borderRadius": "4px", "maxHeight": "150px", "overflow": "auto", "fontSize": "0.9rem"}}>
                            {m.text}
                        </div>
                        <div style={{"marginBottom": "0.5rem"}}>
                            <strong>Key points:</strong>
                            <p style={{"margin": "0.25rem 0", "color": "#555", "fontSize": "0.9rem"}}>{m.keyPoints}</p>
                        </div>
                        {len(m.sharedWith) > 0 and <div style={{"marginBottom": "0.5rem", "padding": "0.5rem", "backgroundColor": "#e3f2fd", "borderRadius": "4px"}}>
                            <strong>Shared with:</strong> {", ".join(m.sharedWith)}
                        </div>}
                        <div style={{"display": "flex", "gap": "0.5rem", "flexWrap": "wrap"}}>
                            <button onClick={lambda { shareMessageId = jid(m); }} style={{"padding": "0.4rem 0.8rem", "fontSize": "0.9rem"}}>
                                Share
                            </button>
                            <button onClick={lambda { deleteMsg(jid(m)); }} style={{"padding": "0.4rem 0.8rem", "fontSize": "0.9rem", "backgroundColor": "#ffebee", "color": "#c62828"}}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for m in messages
                ]}
            </div>
        </section>

        {shareMessageId and <section style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "backgroundColor": "rgba(0,0,0,0.5)", "display": "flex", "alignItems": "center", "justifyContent": "center", "zIndex": "1000"}}>
            <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "maxWidth": "400px", "width": "90%"}}>
                <h2>Share Message</h2>
                <form onSubmit={shareMessage} style={{"display": "flex", "flexDirection": "column", "gap": "0.5rem"}}>
                    <input
                        type="text"
                        placeholder="Teammate username"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"padding": "0.5rem"}}
                    />
                    <div style={{"display": "flex", "gap": "0.5rem"}}>
                        <button type="submit" style={{"flex": "1"}}>Share</button>
                        <button type="button" onClick={lambda { shareMessageId = ""; shareUsername = ""; }} style={{"flex": "1"}}>Cancel</button>
                    </div>
                </form>
                {error and <p style={{"color": "red"}}>{error}</p>}
            </div>
        </section>}
    </div>
}

import from "@jac/runtime" { useLocation }
import from store { Message, add_message, list_own_messages, share_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has username: str = "";
    has shareModal: str | None = None;
    has shareUsername: str = "";
    has shareError: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        messages = await list_own_messages();
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        error = "";
        made: Message | None = None;
        made = await add_message(text, username);
        if made is None {
            error = "Failed to add message";
            return;
        }
        text = "";
        await load();
    }

    async def handleShare {
        if not shareUsername.strip() {
            shareError = "Username required";
            return;
        }
        if shareModal is None {
            shareError = "No message selected";
            return;
        }
        ok: bool = False;
        ok = await share_message(shareModal, shareUsername);
        if not ok {
            shareError = "Failed to share";
            return;
        }
        shareError = "";
        shareModal = None;
        shareUsername = "";
        await load();
    }

    <div>
        <h2>Add Message</h2>
        <form onSubmit={addMessage} style={{"marginBottom": "2rem"}}>
            <textarea
                placeholder="Paste customer message here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "120px", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box", "fontFamily": "monospace"}}
            />
            <button type="submit" style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>Analyze & Save</button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </form>

        <h2>Messages ({len(messages)})</h2>
        {len(messages) == 0 and <p>No messages yet. Add one above!</p>}
        <div>
            {[
                <div key={jid(m)} style={{"border": "1px solid #ddd", "padding": "1rem", "marginBottom": "1rem", "borderRadius": "4px", "backgroundColor": m.tone == "positive" and "#e8f5e9" or (m.tone == "negative" and "#ffebee" or "#f5f5f5")}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <h3 style={{"margin": "0 0 0.5rem 0"}}>{m.title}</h3>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "0.9rem"}}>From: {m.from_user}</p>
                            <p style={{"margin": "0.5rem 0 0 0", "color": m.tone == "positive" and "#2e7d32" or (m.tone == "negative" and "#c62828" or "#666"), "fontWeight": "bold"}}>
                                Tone: {m.tone}
                            </p>
                            <div style={{"marginTop": "0.5rem"}}>
                                <strong>Key points:</strong>
                                <ul style={{"margin": "0.5rem 0", "paddingLeft": "1.5rem"}}>
                                    {[
                                        <li key={point} style={{"marginBottom": "0.25rem"}}>{point}</li>
                                        for point in m.bullets
                                    ]}
                                </ul>
                            </div>
                            <details style={{"marginTop": "0.5rem"}}>
                                <summary style={{"cursor": "pointer", "color": "#0066cc"}}>View full message</summary>
                                <p style={{"margin": "0.5rem 0 0 0", "whiteSpace": "preWrap", "fontSize": "0.9rem", "color": "#333"}}>{m.text}</p>
                            </details>
                        </div>
                        <button
                            onClick={lambda { shareModal = jid(m); }}
                            style={{"padding": "0.5rem 1rem", "marginLeft": "1rem", "cursor": "pointer", "whiteSpace": "nowrap"}}
                        >
                            Share
                        </button>
                    </div>
                </div>
                for m in messages
            ]}
        </div>

        {shareModal and <div style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "backgroundColor": "rgba(0,0,0,0.5)", "display": "flex", "alignItems": "center", "justifyContent": "center", "zIndex": "1000"}}>
            <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "minWidth": "300px"}}>
                <h3>Share with teammate</h3>
                <input
                    type="text"
                    placeholder="Teammate username"
                    value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"}}
                />
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <button
                        onClick={lambda { handleShare(); }}
                        style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
                    >
                        Share
                    </button>
                    <button
                        onClick={lambda { shareModal = None; shareUsername = ""; shareError = ""; }}
                        style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer", "backgroundColor": "#f0f0f0"}}
                    >
                        Cancel
                    </button>
                </div>
                {shareError and <p style={{"color": "red", "marginTop": "0.5rem"}}>{shareError}</p>}
            </div>
        </div>}
    </div>
}

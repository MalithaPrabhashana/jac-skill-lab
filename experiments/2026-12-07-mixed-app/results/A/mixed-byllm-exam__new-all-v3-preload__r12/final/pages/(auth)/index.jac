import from store { Message, add_message, list_messages, remove_message, share_message }

def:pub InboxPage -> JsxPage {
    has messages: list[Message] = [],
        text: str = "",
        error: str = "",
        loading: bool = False,
        share_id: str = "",
        share_username: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        loading = True;
        made: Message | None = None;
        made = await add_message(text);
        loading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }
        error = "";
        text = "";
        await load();
    }

    async def share(id: str, username: str) {
        ok: bool = False;
        ok = await share_message(id, username);
        if ok {
            share_id = "";
            share_username = "";
            await load();
        }
    }

    async def remove(id: str) {
        await remove_message(id);
        await load();
    }

    <div style={{ maxWidth: "1200px", margin: "0 auto", padding: "20px" }}>
        <h1 style={{ marginBottom: "20px", color: "#333" }}>Messages</h1>

        <div style={{ backgroundColor: "white", padding: "20px", borderRadius: "8px", marginBottom: "20px", boxShadow: "0 1px 3px rgba(0,0,0,0.1)" }}>
            <form onSubmit={add}>
                <label style={{ display: "block", marginBottom: "8px", fontWeight: "bold", color: "#333" }}>Add customer message:</label>
                <textarea
                    placeholder="Paste customer message here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ width: "100%", padding: "12px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "100px", fontFamily: "inherit" }}
                />
                <button
                    type="submit"
                    disabled={loading or not text.strip()}
                    style={{ marginTop: "12px", padding: "10px 20px", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px" }}
                >
                    {loading and "Analyzing..." or "Add Message"}
                </button>
            </form>
            {error and <p style={{ color: "#d32f2f", marginTop: "12px" }}>{error}</p>}
        </div>

        <div style={{ display: "grid", gap: "16px" }}>
            {len(messages) == 0 and <p style={{ color: "#999", padding: "20px", textAlign: "center" }}>No messages yet</p>}
            {[
                <div key={jid(m)} style={{ backgroundColor: "white", padding: "20px", borderRadius: "8px", boxShadow: "0 1px 3px rgba(0,0,0,0.1)" }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "12px" }}>
                        <div>
                            <h3 style={{ margin: "0 0 4px 0", color: "#333" }}>{m.title}</h3>
                            <span style={{ display: "inline-block", padding: "4px 8px", borderRadius: "4px", fontSize: "12px", fontWeight: "bold", backgroundColor: "#c8e6c9", color: "#2e7d32" }}>
                                {m.sentiment.upper()}
                            </span>
                        </div>
                        <div style={{ display: "flex", gap: "8px" }}>
                            {share_id == jid(m) and
                                <div style={{ display: "flex", gap: "4px", alignItems: "center" }}>
                                    <input
                                        placeholder="teammate username"
                                        value={share_username}
                                        onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
                                        style={{ padding: "4px 8px", border: "1px solid #ddd", borderRadius: "3px", fontSize: "12px" }}
                                    />
                                    <button
                                        onClick={lambda { share(jid(m), share_username); }}
                                        style={{ padding: "4px 12px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "3px", cursor: "pointer", fontSize: "12px" }}
                                    >
                                        Share
                                    </button>
                                    <button
                                        onClick={lambda { share_id = ""; share_username = ""; }}
                                        style={{ padding: "4px 12px", backgroundColor: "#999", color: "white", border: "none", borderRadius: "3px", cursor: "pointer", fontSize: "12px" }}
                                    >
                                        Cancel
                                    </button>
                                </div>
                            }
                            {share_id != jid(m) and
                                <div style={{ display: "flex", gap: "8px" }}>
                                    <button
                                        onClick={lambda { share_id = jid(m); share_username = ""; }}
                                        style={{ padding: "6px 12px", backgroundColor: "#FF9800", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "12px" }}
                                    >
                                        Share
                                    </button>
                                    <button
                                        onClick={lambda { remove(jid(m)); }}
                                        style={{ padding: "6px 12px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "12px" }}
                                    >
                                        Delete
                                    </button>
                                </div>
                            }
                        </div>
                    </div>

                    <p style={{ margin: "12px 0", color: "#555", lineHeight: "1.5", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>{m.text}</p>

                    <div style={{ marginTop: "12px" }}>
                        <h4 style={{ margin: "0 0 8px 0", color: "#666", fontSize: "12px", fontWeight: "bold", textTransform: "uppercase" }}>Key Points</h4>
                        <ul style={{ margin: "0", paddingLeft: "20px", color: "#666", fontSize: "14px" }}>
                            {[<li key={str(i)} style={{ marginBottom: "4px" }}>{m.key_points[i]}</li> for i in range(len(m.key_points))]}
                        </ul>
                    </div>

                    {len(m.shared_with) > 0 and <div style={{ marginTop: "12px", padding: "8px", backgroundColor: "#e3f2fd", borderRadius: "4px" }}>
                        <p style={{ margin: "0", fontSize: "12px", color: "#1565c0" }}>
                            <strong>Shared with:</strong> {",".join(m.shared_with)}
                        </p>
                    </div>}
                </div>
                for m in messages
            ]}
        </div>
    </div>
}

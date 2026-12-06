import from store { add_message, list_messages, delete_message, Message, Sentiment }

def:pub app -> JsxElement {
    has messages: list[Message] = [],
        input_text: str = "",
        error: str = "",
        loading: bool = False,
        expanded_id: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() {
            error = "Please paste a message";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(input_text);
        loading = False;
        if made is None {
            error = "Failed to analyze message";
            return;
        }
        input_text = "";
        await load();
    }

    async def handle_delete(id: str) {
        ok: bool = False;
        ok = await delete_message(id);
        if ok {
            await load();
        }
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#4caf50"; }
        if s == Sentiment.NEGATIVE { return "#f44336"; }
        return "#2196f3";
    }

    def toggle_expanded(id: str) -> None {
        if expanded_id == id { expanded_id = ""; }
        else { expanded_id = id; }
    }

    def bg_color(id: str) -> str {
        if expanded_id == id { return "#fafafa"; }
        else { return "white"; }
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", fontFamily: "system-ui, sans-serif", padding: "20px" }}>
        <h1>Guest Message Triager</h1>

        <div style={{ marginBottom: "30px", padding: "20px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <h2 style={{ marginTop: "0" }}>Analyze a Message</h2>
            <form onSubmit={handle_submit} style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
                <textarea
                    placeholder="Paste guest message here..."
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                    style={{ padding: "12px", fontSize: "14px", fontFamily: "monospace", minHeight: "120px", resize: "vertical" }}
                />
                <button
                    type="submit"
                    disabled={loading}
                    style={{ padding: "10px 20px", cursor: "pointer", backgroundColor: "#2196f3", color: "white", border: "none", borderRadius: "4px", fontSize: "14px" }}
                >
                    {loading and "Analyzing..."}
                    {not loading and "Analyze"}
                </button>
                {error and <p style={{ color: "red", margin: "0" }}>{error}</p>}
            </form>
        </div>

        <div>
            <h2>Message Log ({len(messages)})</h2>
            {len(messages) == 0 and <p style={{ color: "#666" }}>No messages yet. Paste one above to get started.</p>}
            {len(messages) > 0 and <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
                {[
                    <div
                        key={jid(m)}
                        style={{
                            padding: "16px",
                            border: "1px solid #ddd",
                            borderRadius: "6px",
                            cursor: "pointer",
                            backgroundColor: bg_color(jid(m))
                        }}
                        onClick={lambda { toggle_expanded(jid(m)); }}
                    >
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", gap: "12px" }}>
                            <div style={{ flex: 1 }}>
                                <div style={{ display: "flex", alignItems: "center", gap: "12px", marginBottom: "8px" }}>
                                    <span
                                        style={{
                                            padding: "4px 8px",
                                            backgroundColor: sentiment_color(m.sentiment),
                                            color: "white",
                                            borderRadius: "4px",
                                            fontSize: "12px",
                                            fontWeight: "bold"
                                        }}
                                    >
                                        {str(m.sentiment).split(".")[1]}
                                    </span>
                                    <h3 style={{ margin: "0", fontSize: "16px" }}>{m.title}</h3>
                                </div>
                                {expanded_id == jid(m) and <div style={{ marginTop: "12px", fontSize: "14px", color: "#555" }}>
                                    <p style={{ margin: "0 0 8px 0", fontWeight: "bold" }}>Key points:</p>
                                    <ul style={{ margin: "0 0 12px 0", paddingLeft: "20px" }}>
                                        {[<li key={p}>{p}</li> for p in m.points]}
                                    </ul>
                                    <p style={{ margin: "0 0 8px 0", fontWeight: "bold" }}>Original message:</p>
                                    <p style={{ margin: "0", padding: "10px", backgroundColor: "#f5f5f5", borderRadius: "4px", fontSize: "13px", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>
                                        {m.text}
                                    </p>
                                </div>}
                            </div>
                            <button
                                onClick={lambda { handle_delete(jid(m)); }}
                                style={{ padding: "6px 12px", cursor: "pointer", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", fontSize: "12px" }}
                            >
                                Delete
                            </button>
                        </div>
                    </div>
                    for m in reversed(messages)
                ]}
            </div>}
        </div>
    </div>
}

import from store { triage, save_message, GetMessages, delete_message, Message }

def:pub Dashboard -> JsxPage {
    has messages: list[Message] = [],
        input_text: str = "",
        loading: bool = False,
        error: str = "",
        triaged_title: str = "",
        triaged_points: list[str] = [],
        triaged_sentiment: str = "";

    can with entry { load_messages(); }

    async def load_messages {
        res = root spawn GetMessages();
        messages = res.reports;
    }

    async def triage_message {
        if not input_text.strip() {
            error = "Please paste a message";
            return;
        }
        loading = True;
        error = "";
        triaged_title = "";
        triaged_points = [];
        triaged_sentiment = "";

        result = await triage(input_text);
        triaged_title = result.title;
        triaged_points = result.key_points;
        triaged_sentiment = result.sentiment;
        saved = await save_message(input_text, result.title, result.key_points, result.sentiment);
        input_text = "";
        await load_messages();
        loading = False;
    }

    async def remove_message(msg_id: str) {
        await delete_message(msg_id);
        await load_messages();
    }

    <div>
        <div style={{ marginBottom: "30px", padding: "20px", backgroundColor: "#f8f9fa", borderRadius: "8px" }}>
            <h2 style={{ marginTop: "0" }}>Triage a Message</h2>
            <textarea value={input_text}
                onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                placeholder="Paste guest message here..."
                style={{ width: "100%", height: "100px", padding: "10px", fontFamily: "monospace", fontSize: "14px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}/>
            <button onClick={lambda { triage_message(); }} disabled={loading}
                style={{ marginTop: "10px", padding: "10px 20px", backgroundColor: loading and "#ccc" or "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: loading and "not-allowed" or "pointer", fontSize: "14px" }}>
                {loading and "Analyzing..." or "Analyze Message"}
            </button>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </div>

        {triaged_title and <div style={{ marginBottom: "30px", padding: "20px", backgroundColor: "#e8f5e9", border: "1px solid #4caf50", borderRadius: "8px" }}>
            <h3 style={{ marginTop: "0" }}>Analysis Result</h3>
            <p style={{ margin: "0 0 10px 0" }}><strong>Title:</strong> {triaged_title}</p>
            <p style={{ margin: "0 0 10px 0" }}><strong>Sentiment:</strong> <span style={{ fontWeight: "bold", color: triaged_sentiment == "positive" and "#2e7d32" or (triaged_sentiment == "negative" and "#c62828" or "#1976d2") }}>{triaged_sentiment}</span></p>
            <p style={{ margin: "0 0 10px 0" }}><strong>Key Points:</strong></p>
            <ul style={{ margin: "0", paddingLeft: "20px" }}>
                {[<li style={{ marginBottom: "5px" }} key={p}>{p}</li> for p in triaged_points]}
            </ul>
        </div>}

        <div>
            <h2>Message Log</h2>
            {len(messages) == 0 and <p style={{ color: "#666" }}>No messages yet. Paste and analyze a guest message above to get started.</p>}
            {len(messages) > 0 and <div style={{ display: "grid", gap: "15px" }}>
                {[
                    <div key={jid(m)} style={{ padding: "15px", border: "1px solid #ddd", borderRadius: "8px", backgroundColor: m.sentiment == "positive" and "#f1f8f5" or (m.sentiment == "negative" and "#fdf1f1" or "#f9f9f9") }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start" }}>
                            <div style={{ flex: "1" }}>
                                <h4 style={{ margin: "0 0 8px 0", fontSize: "16px" }}>{m.title}</h4>
                                <p style={{ margin: "0 0 10px 0", fontSize: "13px", color: "#666" }}>
                                    Sentiment: <span style={{ fontWeight: "bold", color: m.sentiment == "positive" and "#2e7d32" or (m.sentiment == "negative" and "#c62828" or "#1976d2") }}>{m.sentiment}</span>
                                </p>
                                <details style={{ cursor: "pointer", fontSize: "13px" }}>
                                    <summary style={{ color: "#666" }}>View original message</summary>
                                    <p style={{ marginTop: "10px", padding: "10px", backgroundColor: "rgba(0,0,0,0.05)", borderRadius: "4px", fontSize: "13px", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>{m.original_text}</p>
                                </details>
                            </div>
                            <button onClick={lambda { remove_message(jid(m)); }} style={{ padding: "6px 12px", marginLeft: "10px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "13px" }}>Delete</button>
                        </div>
                    </div>
                    for m in messages
                ]}
            </div>}
        </div>
    </div>
}

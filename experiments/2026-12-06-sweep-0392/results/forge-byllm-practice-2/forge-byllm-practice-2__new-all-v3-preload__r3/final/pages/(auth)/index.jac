import from store { Message, add_message, list_messages, delete_message }

def:pub TriagePage -> JsxPage {
    has messages: list[Message] = [];
    has input_text: str = "";
    has error: str = "";
    has success: str = "";

    can with entry { load(); }

    async def load {
        msgs: list[Message] = [];
        msgs = await list_messages();
        messages = msgs;
    }

    async def triage(e: FormEvent) {
        e.preventDefault();
        error = "";
        success = "";

        if not input_text.strip() {
            error = "Please enter a message";
            return;
        }

        made: Message | None = None;
        made = await add_message(input_text);
        if made is None {
            error = "Failed to triage message";
            return;
        }

        success = "Message triaged!";
        input_text = "";
        await load();
    }

    async def remove(msg_id: str) {
        ok: bool = False;
        ok = await delete_message(msg_id);
        if ok { await load(); }
    }

    <div style={dict(padding="20px")}>
        <div style={dict(maxWidth="800px", margin="0 auto")}>
            <h2>Triage a Message</h2>
            <form onSubmit={triage} style={dict(marginBottom="30px", padding="15px", backgroundColor="#f5f5f5", borderRadius="8px")}>
                <textarea
                    placeholder="Paste guest message here..."
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                    style={dict(width="100%", height="120px", padding="10px", fontFamily="monospace", fontSize="14px", border="1px solid #ddd", borderRadius="4px", boxSizing="border-box")}
                />
                <button type="submit" style={dict(marginTop="10px", padding="10px 20px", cursor="pointer", backgroundColor="#007bff", color="white", border="none", borderRadius="4px")}>
                    Triage
                </button>
            </form>

            {error and <p style={dict(color="red", padding="10px", backgroundColor="#ffebee", borderRadius="4px")}>{error}</p>}
            {success and <p style={dict(color="green", padding="10px", backgroundColor="#e8f5e9", borderRadius="4px")}>{success}</p>}

            <h2>Message Log</h2>
            {len(messages) == 0 and <p style={dict(color="#666")}>No messages yet.</p>}
            {len(messages) > 0 and <div style={dict(display="grid", gap="15px")}>
                {[
                    <div key={jid(m)} style={dict(border="1px solid #ddd", borderRadius="8px", padding="15px", backgroundColor="#fafafa")}>
                        <div style={dict(marginBottom="10px")}>
                            <h3 style={dict(margin="0 0 5px 0")}>{m.title}</h3>
                            <span style={dict(display="inline-block", padding="4px 8px", borderRadius="4px", fontSize="12px", fontWeight="bold", backgroundColor="#d4edda" if m.sentiment.name == "POSITIVE" else "#f8d7da" if m.sentiment.name == "NEGATIVE" else "#e2e3e5")}>{m.sentiment.name}</span>
                        </div>
                        <div style={dict(marginBottom="10px")}>
                            <strong>Key Points:</strong>
                            <ul style={dict(marginTop="5px", marginBottom="10px", paddingLeft="20px")}>
                                {[
                                    <li key={str(i)}>{m.key_points[i]}</li>
                                    for i in range(len(m.key_points))
                                ]}
                            </ul>
                        </div>
                        <details style={dict(marginBottom="10px")}>
                            <summary style={dict(cursor="pointer", color="#666")}>Original message</summary>
                            <p style={dict(marginTop="10px", padding="10px", backgroundColor="white", borderRadius="4px", fontFamily="monospace", fontSize="13px", whiteSpace="preWrap")}>{m.original_text}</p>
                        </details>
                        <button onClick={lambda { remove(jid(m)); }} style={dict(padding="6px 12px", cursor="pointer", backgroundColor="#dc3545", color="white", border="none", borderRadius="4px", fontSize="12px")}>
                            Delete
                        </button>
                    </div>
                    for m in messages
                ]}
            </div>}
        </div>
    </div>
}

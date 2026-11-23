import from store {
    Conversation, Message, create_conversation, list_conversations,
    get_messages, add_message, ask
}

def:pub app -> JsxElement {
    has conversations: list[Conversation] = [],
        selected_id: str = "",
        messages: list[Message] = [],
        input_text: str = "",
        streaming: bool = False,
        pending_text: str = "";

    can with entry { load_conversations(); }

    async def load_conversations {
        conversations = await list_conversations();
        if len(conversations) == 0 {
            c = await create_conversation("Chat 1");
            conversations = [c];
        }
        if not selected_id or selected_id not in [jid(c) for c in conversations] {
            selected_id = jid(conversations[0]);
        }
        await load_messages();
    }

    async def load_messages {
        messages = await get_messages(selected_id);
    }

    async def new_conversation {
        name = "Chat " + str(len(conversations) + 1);
        c = await create_conversation(name);
        conversations.append(c);
        selected_id = jid(c);
        messages = [];
        input_text = "";
        pending_text = "";
        streaming = False;
    }

    async def select_conversation(conv_id: str) {
        selected_id = conv_id;
        pending_text = "";
        streaming = False;
        await load_messages();
    }

    async def delete_conversation(conv_id: str) {
        await delete_conversation(conv_id);
        await load_conversations();
    }

    async def send_message(e: any) {
        e.preventDefault();
        if not input_text.strip() or streaming { return; }

        q = input_text;
        input_text = "";
        streaming = True;
        pending_text = "";

        # Add the user message to the database
        await add_message(selected_id, "user", q);

        try {
            resp = await fetch("/function/ask", {
                "method": "POST",
                "headers": {"Content-Type": "application/json"},
                "body": JSON.stringify({"conv_id": selected_id, "question": q})
            });

            reader = resp.body.getReader();
            decoder = TextDecoder();
            buffer = "";

            while True {
                result = await reader.read();
                if result.done { break; }

                chunk = decoder.decode(result.value, {"stream": True});
                buffer += chunk;

                lines = buffer.split("\n");
                for i in range(len(lines) - 1) {
                    line = lines[i];
                    if line.startswith("data: ") {
                        data_str = line[6:];
                        text = JSON.parse(data_str);
                        if text {
                            pending_text = pending_text + str(text);
                        }
                    }
                }
                buffer = lines[-1] if len(lines) > 0 else "";
            }
        } except (err) {
            pending_text = "Error: could not get response";
        }

        if pending_text.strip() {
            await add_message(selected_id, "assistant", pending_text);
        }
        streaming = False;
        pending_text = "";
        await load_messages();
    }

    <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui, sans-serif"}}>
        <div style={{"width": "250px", "background": "#f5f5f5", "borderRight": "1px solid #ddd", "display": "flex", "flexDirection": "column"}}>
            <div style={{"padding": "16px"}}>
                <button
                    onClick={lambda { new_conversation(); }}
                    style={{
                        "width": "100%",
                        "padding": "8px",
                        "background": "#007bff",
                        "color": "white",
                        "border": "none",
                        "borderRadius": "4px",
                        "cursor": "pointer",
                        "fontSize": "14px"
                    }}
                >
                    + New Chat
                </button>
            </div>

            <div style={{"flex": 1, "overflowY": "auto", "padding": "8px"}}>
                {[
                    <div
                        key={jid(c)}
                        onClick={lambda { select_conversation(jid(c)); }}
                        style={{
                            "padding": "12px",
                            "marginBottom": "4px",
                            "background": "#007bff" if selected_id == jid(c) else "white",
                            "color": "white" if selected_id == jid(c) else "black",
                            "borderRadius": "4px",
                            "cursor": "pointer",
                            "wordBreak": "break-word"
                        }}
                    >
                        {c.name}
                    </div>
                    for c in conversations
                ]}
            </div>
        </div>

        <div style={{"flex": 1, "display": "flex", "flexDirection": "column", "background": "white"}}>
            <div style={{"flex": 1, "overflowY": "auto", "padding": "16px", "borderBottom": "1px solid #ddd"}}>
                {[
                    <div
                        key={jid(m)}
                        style={{
                            "marginBottom": "12px",
                            "padding": "8px 12px",
                            "borderRadius": "4px",
                            "background": "#e3f2fd" if m.role == "user" else "#f5f5f5",
                            "maxWidth": "80%",
                            "marginLeft": "auto" if m.role == "user" else "0"
                        }}
                    >
                        <strong>{m.role.upper()}:</strong> {m.content}
                    </div>
                    for m in messages
                ]}
                {pending_text and <div style={{"marginBottom": "12px", "padding": "8px 12px", "borderRadius": "4px", "background": "#f5f5f5"}}>
                    <strong>ASSISTANT:</strong> {pending_text}
                </div>}
                {streaming and <div style={{"marginTop": "8px", "color": "#666", "fontSize": "12px"}}>Typing...</div>}
            </div>

            <form onSubmit={send_message} style={{"padding": "16px", "display": "flex", "gap": "8px"}}>
                <input
                    type="text"
                    placeholder="Type your question..."
                    value={input_text}
                    onChange={lambda (e: any) { input_text = e.target.value; }}
                    disabled={streaming}
                    style={{
                        "flex": 1,
                        "padding": "10px",
                        "border": "1px solid #ddd",
                        "borderRadius": "4px",
                        "fontSize": "14px"
                    }}
                />
                <button
                    type="submit"
                    disabled={streaming or not input_text.strip()}
                    style={{
                        "padding": "10px 20px",
                        "background": "#007bff",
                        "color": "white",
                        "border": "none",
                        "borderRadius": "4px",
                        "cursor": "pointer",
                        "fontSize": "14px",
                        "opacity": "0.6" if (streaming or not input_text.strip()) else "1"
                    }}
                >
                    Send
                </button>
            </form>
        </div>
    </div>
}

import from store {
    Message, Conversation,
    create_conversation, get_conversations, add_message,
    get_messages, delete_conversation,
    send_chat_message
}

async def:pub create_new_conv() -> str {
    conv = await create_conversation("New Chat");
    return jid(conv);
}

async def:pub fetch_conversations -> list[dict[str, any]] {
    convs = await get_conversations();
    result = [];
    for c in convs {
        result.append({"id": jid(c), "title": c.title, "created": c.created});
    }
    return result;
}

def:pub app -> JsxElement {
    has conversations: list[dict[str, any]] = [],
        current_conv_id: str = "",
        messages: list[Message] = [],
        input_text: str = "",
        is_loading: bool = False;

    can with entry {
        load();
    }

    async def load {
        convs = await fetch_conversations();
        conversations = convs;
        if len(convs) == 0 {
            cid = await create_new_conv();
            current_conv_id = cid;
            new_convs = await fetch_conversations();
            conversations = new_convs;
            msgs = await get_messages(cid);
            messages = msgs;
        } else {
            current_conv_id = convs[0]["id"];
            msgs = await get_messages(convs[0]["id"]);
            messages = msgs;
        }
    }

    async def handle_new_chat {
        cid = await create_new_conv();
        current_conv_id = cid;
        convs = await fetch_conversations();
        conversations = convs;
        messages = [];
        input_text = "";
    }

    async def switch_conversation(conv_id: str) {
        current_conv_id = conv_id;
        msgs = await get_messages(conv_id);
        messages = msgs;
    }

    async def handle_delete(conv_id: str) {
        deleted = await delete_conversation(conv_id);
        if deleted {
            if current_conv_id == conv_id {
                convs = await fetch_conversations();
                if len(convs) > 0 {
                    current_conv_id = convs[0]["id"];
                    msgs = await get_messages(convs[0]["id"]);
                    messages = msgs;
                } else {
                    current_conv_id = "";
                    messages = [];
                }
            }
            convs = await fetch_conversations();
            conversations = convs;
        }
    }

    async def handle_send(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() or is_loading {
            return;
        }

        is_loading = True;
        user_msg = input_text;
        input_text = "";

        _ = await send_chat_message(current_conv_id, user_msg);
        msgs = await get_messages(current_conv_id);
        messages = msgs;
        is_loading = False;
    }

    <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        <div style={{"width": "250px", "borderRight": "1px solid #e5e5e5", "display": "flex", "flexDirection": "column"}}>
            <button
                onClick={lambda { handle_new_chat(); }}
                style={{"margin": "12px", "padding": "10px 16px", "backgroundColor": "#10a37f", "color": "white", "border": "none", "borderRadius": "6px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "600"}}
            >
                + New Chat
            </button>
            <div style={{"flex": "1", "overflowY": "auto"}}>
                {[
                    <div
                        key={c["id"]}
                        onClick={lambda { switch_conversation(c["id"]); }}
                        style={{
                            "padding": "12px 16px",
                            "cursor": "pointer",
                            "borderLeft": "3px solid #10a37f" if current_conv_id == c["id"] else "3px solid transparent",
                            "backgroundColor": "#f7f7f7" if current_conv_id == c["id"] else "transparent",
                            "fontSize": "14px",
                            "overflow": "hidden",
                            "textOverflow": "ellipsis",
                            "whiteSpace": "nowrap"
                        }}
                    >
                        <span>{c["title"]}</span>
                        <button onClick={lambda { handle_delete(c["id"]); }} style={{"float": "right", "background": "none", "border": "none", "cursor": "pointer", "padding": "0", "marginLeft": "8px", "color": "#999", "fontSize": "16px"}}>×</button>
                    </div>
                    for c in conversations
                ]}
            </div>
        </div>

        <div style={{"flex": "1", "display": "flex", "flexDirection": "column"}}>
            <div style={{"flex": "1", "overflowY": "auto", "padding": "24px", "display": "flex", "flexDirection": "column", "gap": "16px"}}>
                {len(messages) == 0 and <div style={{"color": "#999", "textAlign": "center", "marginTop": "40px"}}>Start a conversation...</div>}
                {[
                    <div
                        key={str(j)}
                        style={{
                            "maxWidth": "80%",
                            "alignSelf": "flex-end" if messages[j].role == "user" else "flex-start",
                            "padding": "12px 16px",
                            "backgroundColor": "#10a37f" if messages[j].role == "user" else "#e5e5e5",
                            "color": "white" if messages[j].role == "user" else "black",
                            "borderRadius": "12px",
                            "wordWrap": "break-word",
                            "whiteSpace": "pre-wrap"
                        }}
                    >
                        {messages[j].content}
                    </div>
                    for j in range(len(messages))
                ]}
            </div>

            <form
                onSubmit={handle_send}
                style={{"padding": "16px", "borderTop": "1px solid #e5e5e5", "display": "flex", "gap": "12px"}}
            >
                <input
                    type="text"
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                    placeholder="Type your question..."
                    disabled={is_loading}
                    style={{
                        "flex": "1",
                        "padding": "12px 16px",
                        "border": "1px solid #d9d9e3",
                        "borderRadius": "6px",
                        "fontSize": "16px"
                    }}
                />
                <button
                    type="submit"
                    disabled={is_loading or not input_text.strip()}
                    style={{
                        "padding": "12px 24px",
                        "backgroundColor": "#d0d0d0" if (is_loading or not input_text.strip()) else "#10a37f",
                        "color": "white",
                        "border": "none",
                        "borderRadius": "6px",
                        "cursor": "default" if (is_loading or not input_text.strip()) else "pointer",
                        "fontSize": "14px",
                        "fontWeight": "600"
                    }}
                >
                    {("..." if is_loading else "Send")}
                </button>
            </form>
        </div>
    </div>
}

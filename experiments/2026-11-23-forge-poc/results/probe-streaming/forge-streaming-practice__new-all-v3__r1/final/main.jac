import from store { create_conversation, list_conversations, get_conversation, add_message, get_messages, call_llm, Message, Conversation }

def ConvItem(conv: Conversation, is_selected: bool, on_select: Callable[[], None]) -> JsxElement {
    if is_selected {
        return <div
            onClick={on_select}
            style={{
                padding: "12px 16px",
                cursor: "pointer",
                backgroundColor: "#e5e7eb",
                borderLeft: "3px solid #10a37f",
                transition: "background-color 0.2s"
            }}>
            <div style={{fontSize: "14px", fontWeight: "500", color: "#1f2937", whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis"}}>
                {conv.title}
            </div>
        </div>;
    } else {
        return <div
            onClick={on_select}
            style={{
                padding: "12px 16px",
                cursor: "pointer",
                backgroundColor: "transparent",
                borderLeft: "none",
                transition: "background-color 0.2s"
            }}>
            <div style={{fontSize: "14px", fontWeight: "500", color: "#1f2937", whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis"}}>
                {conv.title}
            </div>
        </div>;
    }
}

def MessageItem(msg: Message) -> JsxElement {
    if msg.role == "user" {
        return <div
            style={{
                display: "flex",
                justifyContent: "flex-end"
            }}>
            <div
                style={{
                    maxWidth: "60%",
                    padding: "12px 16px",
                    borderRadius: "12px",
                    backgroundColor: "#10a37f",
                    color: "white",
                    lineHeight: "1.5",
                    wordWrap: "break-word"
                }}>
                {msg.content}
            </div>
        </div>;
    } else {
        return <div
            style={{
                display: "flex",
                justifyContent: "flex-start"
            }}>
            <div
                style={{
                    maxWidth: "60%",
                    padding: "12px 16px",
                    borderRadius: "12px",
                    backgroundColor: "#e5e7eb",
                    color: "#1f2937",
                    lineHeight: "1.5",
                    wordWrap: "break-word"
                }}>
                {msg.content}
            </div>
        </div>;
    }
}

def InputForm(message_text: str, is_loading: bool, on_change: Callable[[ChangeEvent], None], on_keydown: Callable[[KeyboardEvent], None], on_submit: Callable[[], None]) -> JsxElement {
    has is_disabled: bool = is_loading or not message_text.strip();

    if is_loading {
        return <div style={{borderTop: "1px solid #e5e7eb", padding: "16px"}}>
            <div style={{display: "flex", gap: "8px"}}>
                <input
                    type="text"
                    placeholder="Message..."
                    value={message_text}
                    onChange={on_change}
                    onKeyDown={on_keydown}
                    disabled={True}
                    style={{
                        flex: 1,
                        padding: "10px 14px",
                        border: "1px solid #d1d5db",
                        borderRadius: "6px",
                        fontSize: "14px",
                        outline: "none",
                        opacity: "0.6"
                    }}/>
                <button
                    onClick={on_submit}
                    disabled={True}
                    style={{
                        padding: "10px 20px",
                        backgroundColor: "#d1d5db",
                        color: "white",
                        border: "none",
                        borderRadius: "6px",
                        cursor: "not-allowed",
                        fontWeight: "500",
                        fontSize: "14px",
                        transition: "background-color 0.2s"
                    }}>
                    Send
                </button>
            </div>
        </div>;
    }

    if is_disabled {
        return <div style={{borderTop: "1px solid #e5e7eb", padding: "16px"}}>
            <div style={{display: "flex", gap: "8px"}}>
                <input
                    type="text"
                    placeholder="Message..."
                    value={message_text}
                    onChange={on_change}
                    onKeyDown={on_keydown}
                    disabled={False}
                    style={{
                        flex: 1,
                        padding: "10px 14px",
                        border: "1px solid #d1d5db",
                        borderRadius: "6px",
                        fontSize: "14px",
                        outline: "none",
                        opacity: "1"
                    }}/>
                <button
                    onClick={on_submit}
                    disabled={True}
                    style={{
                        padding: "10px 20px",
                        backgroundColor: "#d1d5db",
                        color: "white",
                        border: "none",
                        borderRadius: "6px",
                        cursor: "not-allowed",
                        fontWeight: "500",
                        fontSize: "14px",
                        transition: "background-color 0.2s"
                    }}>
                    Send
                </button>
            </div>
        </div>;
    }

    return <div style={{borderTop: "1px solid #e5e7eb", padding: "16px"}}>
        <div style={{display: "flex", gap: "8px"}}>
            <input
                type="text"
                placeholder="Message..."
                value={message_text}
                onChange={on_change}
                onKeyDown={on_keydown}
                disabled={False}
                style={{
                    flex: 1,
                    padding: "10px 14px",
                    border: "1px solid #d1d5db",
                    borderRadius: "6px",
                    fontSize: "14px",
                    outline: "none",
                    opacity: "1"
                }}/>
            <button
                onClick={on_submit}
                disabled={False}
                style={{
                    padding: "10px 20px",
                    backgroundColor: "#10a37f",
                    color: "white",
                    border: "none",
                    borderRadius: "6px",
                    cursor: "pointer",
                    fontWeight: "500",
                    fontSize: "14px",
                    transition: "background-color 0.2s"
                }}>
                Send
            </button>
        </div>
    </div>;
}

def:pub app -> JsxElement {
    has conversations: list[Conversation] = [],
        selected_id: str = "",
        message_text: str = "",
        is_loading: bool = False,
        streaming_text: str = "",
        current_messages: list[Message] = [];

    can with entry { load_conversations(); }

    async def load_conversations {
        conversations = await list_conversations();
        if len(conversations) > 0 and not selected_id {
            selected_id = jid(conversations[0]);
            current_messages = await get_messages(selected_id);
        }
    }

    async def load_messages {
        if selected_id {
            current_messages = await get_messages(selected_id);
        }
    }

    async def new_conversation {
        new_conv: Conversation | None = None;
        new_conv = await create_conversation("New Chat");
        if new_conv is not None {
            await load_conversations();
            selected_id = jid(new_conv);
            message_text = "";
            current_messages = [];
        }
    }

    async def stream_response(full_text: str) {
        words = full_text.split(" ");
        streaming_text = "";
        for word in words {
            if streaming_text {
                streaming_text = streaming_text + " " + word;
            } else {
                streaming_text = word;
            }
            await __sleep(0.03);
        }
        await add_message(selected_id, "assistant", full_text);
        streaming_text = "";
        await load_messages();
    }

    async def send_message {
        if not message_text.strip() or not selected_id {
            return;
        }

        await add_message(selected_id, "user", message_text);
        message_text = "";
        is_loading = True;
        streaming_text = "";
        await load_messages();

        messages = current_messages;
        formatted_messages = [
            {"role": m.role, "content": m.content}
            for m in messages
        ];

        response_text = await call_llm(formatted_messages);
        is_loading = False;
        await stream_response(response_text);
    }

    <div style={{display: "flex", height: "100vh", fontFamily: "system-ui, sans-serif"}}>
        <div style={{width: "280px", borderRight: "1px solid #e5e7eb", display: "flex", flexDirection: "column", backgroundColor: "#f9fafb"}}>
            <button
                onClick={new_conversation}
                style={{
                    margin: "12px",
                    padding: "10px 16px",
                    backgroundColor: "#10a37f",
                    color: "white",
                    border: "none",
                    borderRadius: "6px",
                    cursor: "pointer",
                    fontWeight: "500",
                    fontSize: "14px"
                }}>
                + New Chat
            </button>

            <div style={{flex: 1, overflowY: "auto", padding: "8px 0"}}>
                {[
                    ConvItem(conv=conv, is_selected=(jid(conv) == selected_id), on_select=lambda { selected_id = jid(conv); })
                    for conv in conversations
                ]}
            </div>
        </div>

        <div style={{flex: 1, display: "flex", flexDirection: "column"}}>
            {if selected_id and get_conversation(selected_id) is not None {
                <>
                    <div style={{flex: 1, overflowY: "auto", padding: "16px", display: "flex", flexDirection: "column", gap: "12px"}}>
                        {[
                            <div key={f"{jid(msg)}-{msg.content[:10]}"}>
                                <MessageItem msg={msg}/>
                            </div>
                            for msg in current_messages
                        ]}
                        {streaming_text and (
                            <div style={{display: "flex", justifyContent: "flex-start"}}>
                                <div
                                    style={{
                                        maxWidth: "60%",
                                        padding: "12px 16px",
                                        borderRadius: "12px",
                                        backgroundColor: "#e5e7eb",
                                        color: "#1f2937",
                                        lineHeight: "1.5",
                                        wordWrap: "break-word",
                                        minHeight: "20px"
                                    }}>
                                    {streaming_text}<span style={{animation: "blink 0.6s infinite", marginLeft: "2px"}}>▌</span>
                                </div>
                            </div>
                        )}
                    </div>

                    <InputForm
                        message_text={message_text}
                        is_loading={is_loading}
                        on_change={lambda (e: ChangeEvent) { message_text = e.target.value; }}
                        on_keydown={lambda (e: KeyboardEvent) { if e.key == "Enter" and not is_loading { send_message(); } }}
                        on_submit={send_message}
                    />

                    <style>
                        {"@keyframes pulse { 0%, 100% { opacity: 0.4; } 50% { opacity: 1; } } @keyframes blink { 0%, 50% { opacity: 1; } 51%, 100% { opacity: 0; } }"}
                    </style>
                </>
            } else {
                <div style={{display: "flex", alignItems: "center", justifyContent: "center", height: "100%", color: "#9ca3af"}}>
                    <p>Select or create a conversation to begin</p>
                </div>
            }}
        </div>
    </div>
}

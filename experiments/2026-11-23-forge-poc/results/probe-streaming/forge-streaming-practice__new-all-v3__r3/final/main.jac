import from store { Conversation, Message, create_conversation, list_conversations, delete_conversation, add_message, get_messages }

obj ChatMessage {
    has role: str;
    has content: str;
}

def get_response(messages: list[ChatMessage]) -> str by llm();
sem get_response = "You are a helpful assistant. Continue the conversation naturally.";

def:pub app -> JsxElement {
    has conversations: list[Conversation] = [],
        current_id: str = "",
        messages: list[Message] = [],
        input_text: str = "",
        is_loading: bool = False,
        last_msg_id: str = "";

    can with entry { load(); }

    async def load {
        conversations = await list_conversations();
        if conversations and not current_id {
            current_id = jid(conversations[0]);
            messages = await get_messages(current_id);
        }
    }

    async def new_conversation {
        new_id = await create_conversation();
        conversations = await list_conversations();
        current_id = new_id;
        messages = [];
        input_text = "";
    }

    async def delete_conv(id: str) {
        await delete_conversation(id);
        if current_id == id {
            current_id = "";
        }
        conversations = await list_conversations();
        messages = [];
    }

    async def select_conversation(id: str) {
        current_id = id;
        messages = await get_messages(current_id);
    }

    async def send_message {
        if not input_text.strip() or is_loading {
            return;
        }

        is_loading = True;

        await add_message(current_id, "user", input_text.strip());
        messages = await get_messages(current_id);
        input_text = "";

        chat_messages = [
            ChatMessage(role=msg.role, content=msg.content)
            for msg in messages
        ];
        response = await get_response(chat_messages);

        await add_message(current_id, "assistant", response);
        messages = await get_messages(current_id);

        is_loading = False;
    }

    <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        <div style={{"width": "280px", "borderRight": "1px solid #e5e7eb", "padding": "16px 12px", "overflow": "auto", "backgroundColor": "#f9fafb", "display": "flex", "flexDirection": "column"}}>
            <button onClick={lambda { new_conversation(); }} style={{"width": "100%", "padding": "12px", "marginBottom": "16px", "cursor": "pointer", "background": "#10a37f", "color": "white", "border": "none", "borderRadius": "6px", "fontWeight": "500", "fontSize": "14px"}}>
                + New Chat
            </button>
            <div style={{"flex": "1", "overflow": "auto"}}>
                {[
                    <div key={jid(c)} onClick={lambda { select_conversation(jid(c)); }} style={{"padding": "12px 10px", "cursor": "pointer", "marginBottom": "8px", "borderRadius": "6px", "display": "flex", "justifyContent": "space-between", "alignItems": "center", "overflow": "hidden", "textOverflow": "ellipsis", "background": "#e5f0f8" if jid(c) == current_id else "transparent"}}>
                        <span style={{"fontSize": "14px", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>
                            {c.title or "New Chat"}
                        </span>
                        <button onClick={lambda { delete_conv(jid(c)); }} style={{"background": "none", "border": "none", "color": "#666", "cursor": "pointer", "fontSize": "16px", "padding": "0 4px"}}>
                            ✕
                        </button>
                    </div>
                    for c in conversations
                ]}
            </div>
        </div>

        <div style={{"flex": "1", "display": "flex", "flexDirection": "column", "overflow": "hidden"}}>
            <div style={{"flex": "1", "overflowY": "auto", "padding": "24px", "display": "flex", "flexDirection": "column", "gap": "16px"}}>
                {messages and [
                    <div key={jid(msg)} style={{"display": "flex", "gap": "12px"}}>
                        <div style={{"flexShrink": "0", "width": "32px", "height": "32px", "borderRadius": "50%", "display": "flex", "alignItems": "center", "justifyContent": "center", "fontSize": "16px", "background": "#10a37f" if msg.role == "assistant" else "#e0e0e0"}}>
                            {"🤖" if msg.role == "assistant" else "👤"}
                        </div>
                        <div style={{"flex": "1", "maxWidth": "80%"}}>
                            <div style={{"padding": "12px 16px", "borderRadius": "12px", "color": "#333", "lineHeight": "1.5", "fontSize": "15px", "background": "#f0f0f0" if msg.role == "assistant" else "#e7e7e7"}}>
                                <span style={{"whiteSpace": "pre-wrap"}} data-streaming={jid(msg) if msg.role == "assistant" else None}>
                                    {msg.content}
                                </span>
                            </div>
                        </div>
                    </div>
                    for msg in messages
                ] or <div style={{"color": "#999", "textAlign": "center", "marginTop": "40px"}}>
                    Start a conversation...
                </div>}
                <script>
                    {"var streamElements = document.querySelectorAll('[data-streaming]'); streamElements.forEach(function(el) { if (el.dataset.animated) return; el.dataset.animated = 'true'; var text = el.textContent; var words = text.split(' '); el.textContent = ''; var index = 0; var interval = setInterval(function() { if (index < words.length) { el.textContent += (index === 0 ? '' : ' ') + words[index]; index++; } else { clearInterval(interval); } }, 40); });"}
                </script>
                {is_loading and <div style={{"display": "flex", "gap": "8px", "marginTop": "12px"}}>
                    <div style={{"width": "12px", "height": "12px", "borderRadius": "50%", "background": "#10a37f", "animation": "bounce 1.4s infinite", "animationDelay": "0s"}}></div>
                    <div style={{"width": "12px", "height": "12px", "borderRadius": "50%", "background": "#10a37f", "animation": "bounce 1.4s infinite", "animationDelay": "0.2s"}}></div>
                    <div style={{"width": "12px", "height": "12px", "borderRadius": "50%", "background": "#10a37f", "animation": "bounce 1.4s infinite", "animationDelay": "0.4s"}}></div>
                </div>}
            </div>

            <div style={{"borderTop": "1px solid #e5e7eb", "padding": "16px 24px", "backgroundColor": "#ffffff"}}>
                <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); send_message(); }} style={{"display": "flex", "gap": "12px"}}>
                    <input value={input_text} onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }} placeholder="Message StreamChat..." disabled={is_loading} style={{"flex": "1", "padding": "12px 16px", "border": "1px solid #d1d5db", "borderRadius": "24px", "fontSize": "15px", "outline": "none"}}/>
                    <button type="submit" disabled={is_loading or not input_text.strip()} style={{"padding": "10px 24px", "color": "white", "border": "none", "borderRadius": "24px", "fontSize": "14px", "fontWeight": "500", "cursor": "pointer", "background": "#d1d5db" if is_loading or not input_text.strip() else "#10a37f"}}>
                        Send
                    </button>
                </form>
            </div>
        </div>
    </div>
}

import from store {
    Conversation, Message, create_conversation, list_conversations,
    get_conversation, list_messages, add_message, ask, save_assistant_message
}

def:pub app -> JsxElement {
    has conversations: list[Conversation] = [],
        current_conv_id: str | None = None,
        messages: list[Message] = [],
        input_text: str = "",
        streaming: bool = False,
        pending_text: str = "";

    can with entry { load_initial(); }

    async def load_initial {
        conversations = await list_conversations();
        if len(conversations) > 0 {
            current_conv_id = jid(conversations[0]);
            await load_messages();
        }
    }

    async def load_messages {
        if current_conv_id is None { return; }
        messages = await list_messages(current_conv_id);
    }

    async def new_conversation {
        new_conv = await create_conversation();
        conversations = await list_conversations();
        current_conv_id = jid(new_conv);
        messages = [];
        input_text = "";
        streaming = False;
        pending_text = "";
    }

    async def switch_conversation(conv_id: str) {
        current_conv_id = conv_id;
        streaming = False;
        pending_text = "";
        await load_messages();
    }

    async def handle_input_change(e: ChangeEvent) {
        input_text = e.target.value;
    }

    async def send_message(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() or streaming or current_conv_id is None {
            return;
        }

        question = input_text;
        input_text = "";

        await load_messages();

        streaming = True;
        pending_text = "";

        resp = await fetch(f"/ask?conv_id={current_conv_id}&question={encodeURIComponent(question)}", {
            "method": "GET"
        });

        if not resp.ok {
            streaming = False;
            pending_text = "Error: " + str(resp.status);
            return;
        }

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";

        while True {
            result = await reader.read();
            if result["done"] {
                break;
            }

            chunk = decoder.decode(result["value"], {"stream": True});
            buffer += chunk;

            lines = buffer.split("\n");
            for i in range(len(lines) - 1) {
                line = lines[i];
                if line.startswith("data: ") {
                    if not line.startswith("event: ") {
                        word_str = line[6:];
                        if word_str and word_str != "{}" {
                            word = JSON.parse(word_str);
                            pending_text += str(word);
                        }
                    }
                }
            }
            buffer = lines[-1];
        }

        if pending_text.strip() {
            await save_assistant_message(current_conv_id, pending_text);
        }

        streaming = False;
        await load_messages();
    }

    <div class="chat-app">
        <div class="sidebar">
            <button class="new-chat-btn" onClick={lambda { new_conversation(); }}>
                + New Chat
            </button>
            <div class="conversations-list">
                {[
                    <div key={jid(c)}
                         class={f"conv-item {('active' if jid(c) == current_conv_id else '')}"}
                         onClick={lambda { switch_conversation(jid(c)); }}>
                        {c.name}
                    </div>
                    for c in conversations
                ]}
            </div>
        </div>

        <div class="main-content">
            <div class="messages-container">
                {[
                    <div key={jid(m)} class={f"message {m.role}"}>
                        <div class="role-label">{m.role}</div>
                        <div class="content">{m.content}</div>
                    </div>
                    for m in messages
                ]}
                {streaming and pending_text and
                    <div class="message assistant streaming">
                        <div class="role-label">assistant</div>
                        <div class="content">{pending_text}<span class="cursor">▌</span></div>
                    </div>
                }
                {streaming and not pending_text and
                    <div class="message assistant streaming">
                        <div class="role-label">assistant</div>
                        <div class="content"><span class="cursor">▌</span></div>
                    </div>
                }
            </div>

            <form class="input-form" onSubmit={send_message}>
                <input
                    class="message-input"
                    placeholder="Ask a question..."
                    value={input_text}
                    disabled={streaming}
                    onChange={handle_input_change}
                />
                <button class="send-btn" type="submit" disabled={streaming or not input_text.strip()}>
                    {streaming and "Replying..." or "Send"}
                </button>
            </form>
        </div>

        <style>{"""
            .chat-app {
                display: flex;
                height: 100vh;
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
                background: #ffffff;
                color: #333;
            }

            .sidebar {
                width: 260px;
                background: #f7f7f7;
                border-right: 1px solid #e0e0e0;
                display: flex;
                flex-direction: column;
                padding: 12px;
                gap: 12px;
                overflow-y: auto;
            }

            .new-chat-btn {
                padding: 10px 16px;
                background: #10a37f;
                color: white;
                border: none;
                border-radius: 6px;
                cursor: pointer;
                font-weight: 500;
                transition: background 0.2s;
            }

            .new-chat-btn:hover {
                background: #0d8f6e;
            }

            .conversations-list {
                display: flex;
                flex-direction: column;
                gap: 8px;
            }

            .conv-item {
                padding: 10px 12px;
                background: white;
                border: 1px solid #e0e0e0;
                border-radius: 6px;
                cursor: pointer;
                transition: all 0.2s;
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
            }

            .conv-item:hover {
                background: #f0f0f0;
            }

            .conv-item.active {
                background: #10a37f;
                color: white;
                border-color: #0d8f6e;
            }

            .main-content {
                flex: 1;
                display: flex;
                flex-direction: column;
                padding: 20px;
                gap: 16px;
            }

            .messages-container {
                flex: 1;
                overflow-y: auto;
                display: flex;
                flex-direction: column;
                gap: 12px;
                padding-bottom: 20px;
            }

            .message {
                max-width: 85%;
                padding: 12px 16px;
                border-radius: 8px;
                word-wrap: break-word;
            }

            .message.user {
                align-self: flex-end;
                background: #10a37f;
                color: white;
            }

            .message.assistant {
                align-self: flex-start;
                background: #f7f7f7;
                color: #333;
                border: 1px solid #e0e0e0;
            }

            .message.streaming {
                background: #f0f7ff;
                border: 1px solid #bae6fd;
            }

            .role-label {
                font-size: 12px;
                font-weight: 600;
                opacity: 0.6;
                margin-bottom: 4px;
                text-transform: uppercase;
            }

            .content {
                font-size: 15px;
                line-height: 1.5;
            }

            .cursor {
                display: inline-block;
                animation: blink 1s infinite;
                margin-left: 2px;
            }

            @keyframes blink {
                0%, 50% { opacity: 1; }
                50.1%, 100% { opacity: 0; }
            }

            .input-form {
                display: flex;
                gap: 8px;
                padding: 12px;
                background: #f7f7f7;
                border-top: 1px solid #e0e0e0;
                border-radius: 6px;
            }

            .message-input {
                flex: 1;
                padding: 12px 16px;
                border: 1px solid #e0e0e0;
                border-radius: 6px;
                font-size: 15px;
                font-family: inherit;
                background: white;
                color: #333;
                outline: none;
                transition: border-color 0.2s;
            }

            .message-input:focus {
                border-color: #10a37f;
            }

            .message-input:disabled {
                background: #f0f0f0;
                color: #999;
                cursor: not-allowed;
            }

            .send-btn {
                padding: 12px 24px;
                background: #10a37f;
                color: white;
                border: none;
                border-radius: 6px;
                cursor: pointer;
                font-weight: 500;
                font-size: 15px;
                transition: background 0.2s;
            }

            .send-btn:hover:not(:disabled) {
                background: #0d8f6e;
            }

            .send-btn:disabled {
                background: #ccc;
                cursor: not-allowed;
            }

            @media (prefers-color-scheme: dark) {
                .chat-app {
                    background: #1a1a1a;
                    color: #e0e0e0;
                }
                .sidebar {
                    background: #2a2a2a;
                    border-right-color: #404040;
                }
                .conv-item {
                    background: #333;
                    border-color: #404040;
                    color: #e0e0e0;
                }
                .conv-item:hover {
                    background: #404040;
                }
                .message.assistant {
                    background: #2a2a2a;
                    color: #e0e0e0;
                    border-color: #404040;
                }
                .message.streaming {
                    background: #1e3a4f;
                    border-color: #3a5a7a;
                }
                .input-form {
                    background: #2a2a2a;
                    border-top-color: #404040;
                }
                .message-input {
                    background: #333;
                    color: #e0e0e0;
                    border-color: #404040;
                }
                .message-input:focus {
                    border-color: #10a37f;
                }
                .message-input:disabled {
                    background: #2a2a2a;
                    color: #666;
                }
            }
        """}</style>
    </div>
}

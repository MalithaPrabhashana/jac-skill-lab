import from store {
    create_conversation, list_conversations, get_conversation_messages,
    ask, save_response
}

def:pub app -> JsxElement {
    has conversations: list[dict[str, any]] = [],
        current_conv: str = "",
        messages: list[dict[str, str]] = [],
        input_text: str = "",
        streaming: bool = False,
        pending_text: str = "",
        error: str = "";

    can with entry { load_conversations(); }

    async def load_conversations {
        conversations = await list_conversations();
        if len(conversations) > 0 and not current_conv {
            current_conv = conversations[0]["id"];
            await load_messages();
        }
    }

    async def load_messages {
        if not current_conv { return; }
        messages = await get_conversation_messages(current_conv);
        streaming = False;
        pending_text = "";
    }

    async def new_conversation {
        new_id = await create_conversation();
        await load_conversations();
        current_conv = new_id;
        messages = [];
    }

    async def send_message {
        if not input_text.strip() or streaming { return; }

        question = input_text;
        input_text = "";
        error = "";
        streaming = True;
        pending_text = "";

        messages = messages + [{"role": "user", "text": question, "timestamp": "0"}];

        try {
            reader = None;
            decoder = None;
            buffer = "";

            resp = fetch("/ask?conv_id=" + current_conv + "&question=" + question, {
                "method": "GET"
            });

            reader = (await resp).body.getReader();
            decoder = TextDecoder();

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
                        event_part = line[6:].strip();
                        if event_part and event_part != "{}" {
                            try {
                                word = JSON.parse(event_part);
                                pending_text += str(word);
                            } except Exception as _ {
                            }
                        }
                    }
                }
                buffer = lines[-1];
            }

            await save_response(current_conv, pending_text);
            await load_messages();
        } except Exception as _ {
            error = "Error streaming response";
            streaming = False;
            pending_text = "";
        }
    }

    async def switch_conversation(conv_id: str) {
        current_conv = conv_id;
        await load_messages();
    }

    <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui, -apple-system, sans-serif", "backgroundColor": "#f5f5f5"}}>
        <div style={{"width": "250px", "borderRight": "1px solid #ddd", "display": "flex", "flexDirection": "column", "backgroundColor": "white"}}>
            <div style={{"padding": "16px", "borderBottom": "1px solid #ddd"}}>
                <button onClick={new_conversation} style={{"width": "100%", "padding": "8px 12px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    + New Chat
                </button>
            </div>
            <div style={{"flex": "1", "overflowY": "auto", "padding": "8px"}}>
                {[
                    <ConvItem key={conv["id"]} conv={conv} current={current_conv} onSelect={switch_conversation}/>
                    for conv in conversations
                ]}
            </div>
        </div>

        <div style={{"flex": "1", "display": "flex", "flexDirection": "column", "backgroundColor": "white"}}>
            {<ChatView messages={messages} streaming={streaming} pending_text={pending_text} input_text={input_text} error={error} on_input={lambda (t: str) { input_text = t; }} on_send={send_message}/> if current_conv else <div style={{"display": "flex", "alignItems": "center", "justifyContent": "center", "height": "100%", "color": "#999"}}>
                    Create a new chat to get started
                </div>}
        </div>

        <style>{
            "@keyframes blink { 0%, 50% { opacity: 1; } 51%, 100% { opacity: 0; } }"
        }</style>
    </div>
}

def ConvItem(conv: dict[str, any], current: str, onSelect: Callable[[str], None]) -> JsxElement {
    bg = "#007bff";
    fg = "white";
    if conv["id"] != current {
        bg = "transparent";
        fg = "black";
    }

    <div
        onClick={lambda { onSelect(conv["id"]); }}
        style={{"padding": "12px", "marginBottom": "4px", "backgroundColor": bg, "color": fg, "borderRadius": "4px", "cursor": "pointer", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}
    >
        {conv["title"]}
    </div>
}

def ChatView(messages: list[dict[str, str]], streaming: bool, pending_text: str, input_text: str, error: str, on_input: Callable[[str], None], on_send: Callable[[], None]) -> JsxElement {
    <>
        <div style={{"flex": "1", "overflowY": "auto", "padding": "16px", "display": "flex", "flexDirection": "column", "gap": "12px"}}>
            {len(messages) == 0 and not streaming and (
                <div style={{"color": "#999", "textAlign": "center", "marginTop": "40px"}}>
                    Start a conversation...
                </div>
            )}
            {[
                <MessageItem key={msg["timestamp"] + msg["role"]} msg={msg}/>
                for msg in messages
            ]}
            {streaming and (
                <div style={{"display": "flex", "justifyContent": "flex-start"}}>
                    <div style={{"maxWidth": "70%", "padding": "12px 16px", "borderRadius": "12px", "backgroundColor": "#e5e5e5", "color": "black", "wordWrap": "break-word", "minHeight": "20px"}}>
                        {pending_text}
                        <span style={{"animation": "blink 1s infinite"}}>▌</span>
                    </div>
                </div>
            )}
        </div>

        {error and (
            <div style={{"padding": "12px 16px", "backgroundColor": "#fee", "color": "#c33", "borderTop": "1px solid #fcc"}}>
                {error}
            </div>
        )}

        <InputSection streaming={streaming} input_text={input_text} on_input={on_input} on_send={on_send}/>
    </>
}

def InputSection(streaming: bool, input_text: str, on_input: Callable[[str], None], on_send: Callable[[], None]) -> JsxElement {
    opacity = "1";
    bg_color = "#007bff";
    cursor_style = "pointer";

    if streaming {
        opacity = "0.6";
        bg_color = "#ccc";
        cursor_style = "not-allowed";
    }

    <div style={{"padding": "16px", "borderTop": "1px solid #ddd", "display": "flex", "gap": "8px"}}>
        <input
            type="text"
            placeholder="Ask something..."
            value={input_text}
            onChange={lambda (e: ChangeEvent) { on_input(e.target.value); }}
            onKeyPress={lambda (e: KeyboardEvent) {
                if e.key == "Enter" and not e.shiftKey {
                    e.preventDefault();
                    on_send();
                }
            }}
            disabled={streaming}
            style={{"flex": "1", "padding": "10px 12px", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "14px", "opacity": opacity}}
        />
        <button
            onClick={on_send}
            disabled={streaming}
            style={{"padding": "10px 20px", "backgroundColor": bg_color, "color": "white", "border": "none", "borderRadius": "4px", "cursor": cursor_style}}
        >
            {"..." if streaming else "Send"}
        </button>
    </div>
}

def MessageItem(msg: dict[str, str]) -> JsxElement {
    justify = "flex-end";
    bg = "#007bff";
    fg = "white";

    if msg["role"] != "user" {
        justify = "flex-start";
        bg = "#e5e5e5";
        fg = "black";
    }

    <div style={{"display": "flex", "justifyContent": justify}}>
        <div style={{"maxWidth": "70%", "padding": "12px 16px", "borderRadius": "12px", "backgroundColor": bg, "color": fg, "wordWrap": "break-word"}}>
            {msg["text"]}
        </div>
    </div>
}

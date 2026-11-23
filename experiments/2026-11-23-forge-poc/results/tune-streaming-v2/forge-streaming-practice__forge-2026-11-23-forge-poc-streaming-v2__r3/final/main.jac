import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

node Message {
    has role: str,
        content: str;
}

node Conversation {
    has title: str,
        messages: list[Message] = [];
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def generate_reply(question: str) -> str by reply_llm();

def:pub create_conversation(title: str = "New Chat") -> Conversation {
    return root ++> Conversation(title=title, messages=[]);
}

def:pub list_conversations -> list[Conversation] {
    return [root -->][?:Conversation];
}

def:pub get_conversation(conv_id: str) -> Conversation | None {
    for c in [root -->][?:Conversation] {
        if jid(c) == conv_id {
            return c;
        }
    }
    return None;
}

def:pub get_messages(conv_id: str) -> list[Message] {
    c = get_conversation(conv_id);
    if c is None { return []; }
    return c.messages;
}

def add_message(conv_id: str, role: str, content: str) {
    c = get_conversation(conv_id);
    if c is not None {
        msg = Message(role=role, content=content);
        c.messages.append(msg);
    }
}

def:pub ask(chat_id: str, question: str) {
    add_message(chat_id, "user", question);

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}

def:pub save_assistant_message(chat_id: str, content: str) {
    add_message(chat_id, "assistant", content);
}

def:pub app -> JsxElement {
    has conversations: list[Conversation] = [],
        current_id: str = "",
        messages: list[Message] = [],
        input_text: str = "",
        streaming: bool = False,
        pending_text: str = "";

    can with entry {
        load();
    }

    async def load {
        conversations = await list_conversations();
        if not conversations {
            c = await create_conversation();
            conversations = [c];
            current_id = jid(c);
        }
        if not current_id {
            current_id = jid(conversations[0]);
        }
        await load_messages();
    }

    async def load_messages {
        messages = await get_messages(current_id);
    }

    async def switch_conversation(conv_id: str) {
        current_id = conv_id;
        pending_text = "";
        streaming = False;
        await load_messages();
    }

    async def new_conversation {
        c = await create_conversation();
        conversations = await list_conversations();
        current_id = jid(c);
        messages = [];
        input_text = "";
        pending_text = "";
        streaming = False;
    }

    async def send_message(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() or streaming { return; }

        q = input_text;
        input_text = "";
        streaming = True;
        pending_text = "";

        resp = await fetch("/function/ask", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"chat_id": current_id, "question": q})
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
                if line[0:6] == "data: " {
                    json_str = line[6:];
                    text = JSON.parse(json_str);
                    pending_text += str(text);
                }
            }
            buffer = lines[-1];
        }

        if pending_text {
            await save_assistant_message(current_id, pending_text);
        }
        await load_messages();
        pending_text = "";
        streaming = False;
    }

    <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui"}}>
        <div style={{"width": "250px", "borderRight": "1px solid #ccc", "padding": "16px", "overflowY": "auto", "backgroundColor": "#f5f5f5"}}>
            <h2>Chats</h2>
            <button
                onClick={new_conversation}
                style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
            >
                + New Chat
            </button>
            <div>
                {[
                    <button
                        key={jid(c)}
                        onClick={lambda { switch_conversation(jid(c)); }}
                        style={{
                            "width": "100%",
                            "padding": "8px",
                            "marginBottom": "8px",
                            "backgroundColor": "#007bff" if jid(c) == current_id else "#e9ecef",
                            "color": "white" if jid(c) == current_id else "black",
                            "border": "none",
                            "borderRadius": "4px",
                            "cursor": "pointer",
                            "textAlign": "left",
                            "overflow": "hidden",
                            "textOverflow": "ellipsis",
                            "whiteSpace": "nowrap"
                        }}
                    >
                        {c.title}
                    </button>
                    for c in conversations
                ]}
            </div>
        </div>

        <div style={{"flex": "1", "display": "flex", "flexDirection": "column", "padding": "16px"}}>
            <div style={{"flex": "1", "overflowY": "auto", "marginBottom": "16px", "borderRadius": "4px", "backgroundColor": "#f9f9f9", "padding": "12px"}}>
                {[
                    <div
                        key={jid(msg)}
                        style={{
                            "marginBottom": "12px",
                            "padding": "8px",
                            "borderRadius": "4px",
                            "backgroundColor": "#e3f2fd" if msg.role == "user" else "#f1f8e9",
                            "textAlign": "right" if msg.role == "user" else "left"
                        }}
                    >
                        <strong>{"You" if msg.role == "user" else "Assistant"}:</strong>
                        <p>{msg.content}</p>
                    </div>
                    for msg in messages
                ]}
                {pending_text and
                    <div style={{"padding": "8px", "borderRadius": "4px", "backgroundColor": "#f1f8e9"}}>
                        <strong>Assistant:</strong>
                        <p>{pending_text}</p>
                    </div>
                }
                {not messages and not pending_text and
                    <div style={{"textAlign": "center", "color": "#999", "paddingTop": "40px"}}>
                        <p>Start a conversation by typing a question</p>
                    </div>
                }
            </div>

            <form onSubmit={send_message} style={{"display": "flex", "gap": "8px"}}>
                <input
                    type="text"
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                    placeholder="Ask something..."
                    disabled={streaming}
                    style={{
                        "flex": "1",
                        "padding": "10px",
                        "border": "1px solid #ccc",
                        "borderRadius": "4px",
                        "fontSize": "14px"
                    }}
                />
                <button
                    type="submit"
                    disabled={streaming or not input_text.strip()}
                    style={{
                        "padding": "10px 20px",
                        "backgroundColor": "#007bff" if not streaming and input_text.strip() else "#ccc",
                        "color": "white",
                        "border": "none",
                        "borderRadius": "4px",
                        "cursor": "pointer" if not streaming and input_text.strip() else "not-allowed",
                        "fontSize": "14px"
                    }}
                >
                    {"Thinking..." if streaming else "Send"}
                </button>
            </form>
        </div>
    </div>
}

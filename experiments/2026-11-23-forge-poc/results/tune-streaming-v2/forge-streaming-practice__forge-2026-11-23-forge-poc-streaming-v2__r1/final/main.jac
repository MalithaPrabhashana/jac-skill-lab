import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob reply_llm = Model(model_name="gpt-4o-mini");

node Chat {
    has name: str = "Chat";
}

node Message {
    has role: str,
        text: str,
        chat_id: str;
}

def generate_reply(question: str) -> str by reply_llm();

def:pub create_chat() -> str {
    chat = root ++> Chat();
    return jid(chat);
}

def:pub list_chats -> list[Chat] {
    result: list[Chat] = [];
    for c in [root -->][?:Chat] {
        result.append(c);
    }
    return result;
}

def:pub get_messages(chat_id: str) -> list[Message] {
    result: list[Message] = [];
    for m in [root -->][?:Message] {
        if m.chat_id == chat_id {
            result.append(m);
        }
    }
    return result;
}

def:pub delete_chat(chat_id: str) -> bool {
    for c in [root -->][?:Chat] {
        if jid(c) == chat_id {
            msgs_to_del: list[Message] = [];
            for m in [root -->][?:Message] {
                if m.chat_id == chat_id {
                    msgs_to_del.append(m);
                }
            }
            for m in msgs_to_del {
                del m;
            }
            del c;
            return True;
        }
    }
    return False;
}

def:pub ask(chat_id: str, question: str) -> None {
    root ++> Message(role="user", text=question, chat_id=chat_id);

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}

def:pub save_reply(chat_id: str, text: str) -> None {
    root ++> Message(role="assistant", text=text, chat_id=chat_id);
}

def:pub app -> JsxElement {
    has chats: list[Chat] = [],
        active_chat: str = "",
        messages: list[Message] = [],
        input_text: str = "",
        streaming: str = "",
        is_loading: bool = False;

    can with entry { load_initial(); }

    async def load_initial {
        chats = await list_chats();
        if len(chats) == 0 {
            active_chat = await create_chat();
            chats = await list_chats();
        } else {
            active_chat = jid(chats[0]);
        }
        await load_messages();
    }

    async def load_messages {
        if active_chat {
            messages = await get_messages(active_chat);
        }
    }

    async def new_chat {
        active_chat = await create_chat();
        chats = await list_chats();
        input_text = "";
        streaming = "";
        await load_messages();
    }

    async def switch_chat(chat_id: str) {
        active_chat = chat_id;
        input_text = "";
        streaming = "";
        await load_messages();
    }

    async def remove_chat(chat_id: str) {
        await delete_chat(chat_id);
        chats = await list_chats();
        if active_chat == chat_id {
            if len(chats) > 0 {
                active_chat = jid(chats[0]);
            } else {
                active_chat = await create_chat();
                chats = await list_chats();
            }
            await load_messages();
        }
    }

    async def send_message(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() or is_loading { return; }

        is_loading = True;
        streaming = "";
        q = input_text;
        input_text = "";

        resp = await fetch("/function/ask", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"chat_id": active_chat, "question": q})
        });

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";
        full_text = "";

        async def read_stream {
            result = await reader.read();
            if result.done {
                is_loading = False;
                await save_reply(active_chat, full_text);
                await load_messages();
            } else {
                text = decoder.decode(result.value, {"stream": True});
                buffer += text;
                lines = buffer.split("\n");
                buffer = lines[-1];

                for line in lines[:-1] {
                    if line.startswith("data: ") {
                        parsed = JSON.parse(line[6:]);
                        word = str(parsed);
                        if word and word != "undefined" {
                            streaming += word;
                            full_text += word;
                        }
                    }
                }
                await read_stream();
            }
        }

        await read_stream();
    }

    return <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui, sans-serif", "background": "white"}}>
        <div style={{"width": "250px", "borderRight": "1px solid #ccc", "overflow": "auto", "padding": "16px", "background": "#f9f9f9"}}>
            <button onClick={new_chat} style={{"width": "100%", "padding": "8px", "marginBottom": "16px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                + New Chat
            </button>
            <div>
                {[
                    <div
                        key={jid(c)}
                        onClick={lambda { switch_chat(jid(c)); }}
                        style={{"padding": "8px", "margin": "4px 0", "background": "#007bff" if jid(c) == active_chat else "transparent", "color": "white" if jid(c) == active_chat else "black", "cursor": "pointer", "borderRadius": "4px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}
                    >
                        <span style={{"flex": "1", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>
                            {c.name}
                        </span>
                        <button
                            onClick={lambda (e: MouseEvent) { e.stopPropagation(); remove_chat(jid(c)); }}
                            style={{"background": "transparent", "border": "none", "color": "white" if jid(c) == active_chat else "#999", "cursor": "pointer", "fontSize": "14px"}}
                        >
                            ×
                        </button>
                    </div>
                    for c in chats
                ]}
            </div>
        </div>

        <div style={{"flex": "1", "display": "flex", "flexDirection": "column"}}>
            <div style={{"flex": "1", "overflow": "auto", "padding": "16px", "background": "white"}}>
                {[
                    <div key={jid(m)} style={{"marginBottom": "12px"}}>
                        <div style={{"fontWeight": "bold", "marginBottom": "4px", "color": "#007bff" if m.role == "user" else "#666"}}>
                            {"You" if m.role == "user" else "Assistant"}
                        </div>
                        <div style={{"padding": "8px 12px", "background": "#e3f2fd" if m.role == "user" else "#f5f5f5", "borderRadius": "4px", "lineHeight": "1.5"}}>
                            {m.text}
                        </div>
                    </div>
                    for m in messages
                ]}
                {streaming and <div style={{"marginBottom": "12px"}}>
                    <div style={{"fontWeight": "bold", "marginBottom": "4px", "color": "#666"}}>
                        Assistant
                    </div>
                    <div style={{"padding": "8px 12px", "background": "#f5f5f5", "borderRadius": "4px", "lineHeight": "1.5", "minHeight": "20px"}}>
                        {streaming}
                        <span style={{"animation": "blink 1s infinite", "display": "inline-block"}}>_</span>
                    </div>
                </div>}
            </div>

            <form onSubmit={send_message} style={{"borderTop": "1px solid #ccc", "padding": "16px", "display": "flex", "gap": "8px"}}>
                <input
                    type="text"
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                    placeholder="Type your question..."
                    disabled={is_loading}
                    style={{"flex": "1", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "14px", "opacity": "0.6" if is_loading else "1"}}
                />
                <button
                    type="submit"
                    disabled={is_loading or not input_text.strip()}
                    style={{"padding": "10px 20px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer" if (not is_loading and input_text.strip()) else "not-allowed", "opacity": "1" if (not is_loading and input_text.strip()) else "0.5"}}
                >
                    Send
                </button>
            </form>
        </div>

        <style>{{"@keyframes blink { 0%, 50% { opacity: 1; } 51%, 100% { opacity: 0; } }"}}</style>
    </div>;
}

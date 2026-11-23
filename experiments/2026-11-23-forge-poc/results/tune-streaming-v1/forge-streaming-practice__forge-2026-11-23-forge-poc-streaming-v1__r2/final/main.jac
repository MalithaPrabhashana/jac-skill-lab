import from store {
    Chat, Message, create_chat, list_chats, get_chat, get_messages,
    add_message, ask, save_message, delete_chat
}

def:pub app -> JsxElement {
    has chats: list[Chat] = [],
        selected_chat_id: str = "",
        messages: list[Message] = [],
        input_text: str = "",
        streaming_text: str = "",
        is_streaming: bool = False,
        new_chat_name: str = "";

    can with entry {
        load_chats();
    }

    async def load_chats {
        chats = await list_chats();
        if len(chats) > 0 and not selected_chat_id {
            selected_chat_id = jid(chats[0]);
            messages = await get_messages(selected_chat_id);
        }
    }

    async def handle_new_chat {
        if not new_chat_name.strip() { return; }
        c = await create_chat(new_chat_name);
        if c {
            new_chat_name = "";
            await load_chats();
        }
    }

    async def handle_switch(cid: str) {
        selected_chat_id = cid;
        streaming_text = "";
        is_streaming = False;
        messages = await get_messages(cid);
    }

    async def handle_send(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() or is_streaming { return; }
        q = input_text.strip();
        input_text = "";
        await ask(selected_chat_id, q);
        await stream_it();
    }

    async def stream_it {
        resp = await fetch(f"/api/ask?chat_id={selected_chat_id}");
        if not resp.ok { return; }
        accumulated = "";
        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";
        is_streaming = True;
        streaming_text = "";

        loop_done = False;
        while not loop_done {
            result = await reader.read();
            if result.done {
                loop_done = True;
            } else {
                chunk = decoder.decode(result.value);
                buffer += chunk;
                lines = buffer.split("\n");
                for i in range(len(lines) - 1) {
                    line = lines[i];
                    if line.startswith("data: ") and line.find("event") == -1 {
                        word = JSON.parse(line[6:]);
                        if word {
                            ws = str(word);
                            streaming_text += ws;
                            accumulated += ws;
                        }
                    }
                }
                buffer = lines[-1];
            }
        }
        is_streaming = False;
        if accumulated.strip() {
            await save_message(selected_chat_id, "assistant", accumulated);
            messages = await get_messages(selected_chat_id);
            streaming_text = "";
    }

    async def handle_delete(cid: str) {
        await delete_chat(cid);
        if selected_chat_id == cid {
            selected_chat_id = "";
            messages = [];
        }
        await load_chats();
    }

    return <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui"}}>
        <div style={{"width": "250px", "borderRight": "1px solid #ddd", "padding": "20px", "overflowY": "auto", "backgroundColor": "#f9f9f9"}}>
            <h2>Chats</h2>
            <div style={{"marginBottom": "10px"}}>
                <input type="text" placeholder="Name" value={new_chat_name} onChange={lambda (e: ChangeEvent) { new_chat_name = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "5px", "boxSizing": "border-box"}} />
                <button onClick={lambda { handle_new_chat(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>New</button>
            </div>
            {[
                <div key={jid(c)} onClick={lambda { handle_switch(jid(c)); }} style={{"padding": "10px", "marginBottom": "8px", "backgroundColor": "#007bff" if selected_chat_id == jid(c) else "#e9ecef", "color": "white" if selected_chat_id == jid(c) else "black", "borderRadius": "4px", "cursor": "pointer", "display": "flex", "justifyContent": "space-between"}}>
                    <span>{c.name}</span>
                    <button onClick={lambda { handle_delete(jid(c)); }} style={{"backgroundColor": "transparent", "border": "none", "color": "inherit", "cursor": "pointer"}}>×</button>
                </div>
                for c in chats
            ]}
        </div>
        <div style={{"flex": "1", "display": "flex", "flexDirection": "column"}}>
            <div style={{"flex": "1", "overflowY": "auto", "padding": "20px"}}>
                {[
                    <div key={jid(m)} style={{"marginBottom": "15px", "padding": "12px", "borderRadius": "8px", "backgroundColor": "#e3f2fd" if m.role == "user" else "#f5f5f5"}}>
                        <strong>{m.role.capitalize()}</strong>
                        <p style={{"margin": "5px 0 0 0"}}>{m.text}</p>
                    </div>
                    for m in messages
                ]}
                {is_streaming and <div style={{"padding": "12px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
                    <strong>Assistant</strong>
                    <p style={{"margin": "5px 0 0 0"}}>{streaming_text}▌</p>
                </div>}
            </div>
            {selected_chat_id and <form onSubmit={handle_send} style={{"padding": "20px", "borderTop": "1px solid #ddd"}}>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <input type="text" placeholder="Ask..." value={input_text} onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }} disabled={is_streaming} style={{"flex": "1", "padding": "12px", "border": "1px solid #ccc", "borderRadius": "4px"}} />
                    <button type="submit" disabled={is_streaming} style={{"padding": "12px 20px", "backgroundColor": "#ccc" if is_streaming else "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "not-allowed" if is_streaming else "pointer"}}>{"..." if is_streaming else "Send"}</button>
                </div>
            </form>}
        </div>
    </div>;
}

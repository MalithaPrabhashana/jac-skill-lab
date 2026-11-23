import from store { ChatSummary, MessageView, new_chat, list_chats, chat_messages, add_message }
import from ai { ask }

def:pub app -> JsxElement {
    has chats: list[ChatSummary] = [],
        current: str = "",
        messages: list[MessageView] = [],
        question: str = "",
        pending: str = "",
        busy: bool = False;

    can with entry { init(); }

    async def init {
        chats = await list_chats();
        if not chats {
            made: ChatSummary | None = None;
            made = await new_chat();
            chats = await list_chats();
        }
        current = chats[0].id;
        await load();
    }

    async def load {
        messages = await chat_messages(current);
    }

    async def startNew {
        made: ChatSummary | None = None;
        made = await new_chat();
        chats = await list_chats();
        current = made.id;
        pending = "";
        await load();
    }

    async def openChat(id: str) {
        current = id;
        pending = "";
        await load();
    }

    async def send(e: FormEvent) {
        e.preventDefault();
        q = question.strip();
        if q == "" or busy {
            return;
        }
        question = "";
        busy = True;
        pending = "";
        messages = messages + [MessageView(role="user", text=q)];

        resp = await fetch("/function/ask", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"chat_id": current, "question": q})
        });
        reader = resp.body.getReader();
        decoder = new(TextDecoder);
        nl = chr(10);
        buf = "";
        acc = "";
        feeding = True;
        while feeding {
            part = await reader.read();
            if part.done {
                feeding = False;
                continue;
            }
            buf = buf + decoder.decode(part.value, {"stream": True});
            frames = buf.split(nl + nl);
            buf = frames.pop();
            for frame in frames {
                for line in frame.split(nl) {
                    if line.startswith("data: ") and not frame.startswith("event:") {
                        acc = acc + str(JSON.parse(line[6:]));
                        pending = acc;
                    }
                }
            }
        }
        reply = acc.strip();
        if reply != "" {
            await add_message(current, "assistant", reply);
        }
        busy = False;
        await load();
        pending = "";
    }

    <div>
        <aside>
            <button onClick={lambda { startNew(); }}>New chat</button>
            <ul>
                {[
                    <li key={c.id}>
                        <button onClick={lambda { openChat(c.id); }}>{c.title}</button>
                    </li>
                    for c in chats
                ]}
            </ul>
        </aside>
        <main>
            <ul>
                {[
                    <li key={str(i)}><b>{messages[i].role}</b>: {messages[i].text}</li>
                    for i in range(len(messages))
                ]}
                {busy and <li><b>assistant</b>: {pending} <em>Replying...</em></li>}
            </ul>
            <form onSubmit={send}>
                <input
                    value={question}
                    placeholder="Ask a question"
                    onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                />
                <button type="submit">Send</button>
            </form>
        </main>
    </div>
}
